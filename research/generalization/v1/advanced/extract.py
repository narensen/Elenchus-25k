"""Extract self-contained OpenStax examples from multiple collections under work/{calc,stats}.

Adapts ../extract_book.py to process all collections/*collection.xml per repo,
deduplicate modules per repo, preserve provenance metadata, and reject broken
asset references or unsupported MathML conversions.
"""
import argparse
import collections
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parent
WORK = ROOT / 'work'
DEFAULT_REPOS = ('calc', 'stats')

UNSUPPORTED_TAGS = {
    'footnote', 'link', 'figure', 'image', 'media', 'table',
    'sup', 'sub', 'mmultiscripts',
    'xref', 'cite', 'attachment', 'object', 'embed', 'video', 'audio', 'iframe',
    'merror', 'maction', 'reln', 'apply', 'cn', 'ci', 'lt',
}
ASSET_ATTRS = {'src', 'href', 'target-id', 'document', 'resource', 'url'}
ALLOWED_CONTENT_TAGS = {
    'problem', 'solution', 'title', 'label', 'para', 'equation',
    'list', 'item', 'newline', 'emphasis', 'term', 'code', 'note',
}
MATHML_NS = 'http://www.w3.org/1998/Math/MathML'


def tag(e):
    return e.tag.split('}')[-1]


def attr_name(k):
    return k.split('}')[-1]


def git_revision(repo_dir):
    return subprocess.check_output(
        ['git', '-C', str(repo_dir), 'rev-parse', 'HEAD'],
        text=True,
    ).strip()


def has_unsupported_or_asset(part):
    for e in part.iter():
        t = tag(e)
        if t in UNSUPPORTED_TAGS:
            return f'tag:{t}'
        for k in e.attrib:
            if attr_name(k).lower() in ASSET_ATTRS:
                return f'attr:{attr_name(k)}'
        if e.tag.startswith(f'{{{MATHML_NS}}}'):
            continue
        if t not in ALLOWED_CONTENT_TAGS:
            return f'unknown_tag:{t}'
    return None


def serialize_math(e):
    tail, e.tail = e.tail, None
    try:
        raw = ET.tostring(e, encoding='unicode')
    finally:
        e.tail = tail
    # Normalize ElementTree-generated namespace prefixes for pandoc HTML parser.
    raw = re.sub(r'xmlns:ns\d+="http://www\.w3\.org/1998/Math/MathML"', f'xmlns="{MATHML_NS}"', raw)
    raw = re.sub(r'<(/?)ns\d+:', r'<\1', raw)
    return raw


def _parse_math_block(block):
    if block.get('t') != 'Para':
        return None
    spans = block.get('c', [])
    if len(spans) == 1 and spans[0].get('t') == 'Math':
        tex = re.sub(r'\\mspace\{(-?[\d.]+mu)\}', r'\\mkern\1 ', spans[0]['c'][1])
        tex = re.sub(r'\s+', ' ', tex).strip()
        if tex:
            return tex
    return None


def convert_maths(maths, log_path):
    """Convert MathML elements to LaTeX via pandoc; return (converted_dict, log_text)."""
    if not maths:
        log_path.write_text('')
        return {}, ''

    items = list(maths.items())
    html = ''.join('<p>' + m + '</p>' for _, m in items)
    proc = subprocess.run(
        ['pandoc', '-f', 'html', '-t', 'json'],
        input=html.encode('utf-8'),
        capture_output=True,
        check=True,
    )
    blocks = json.loads(proc.stdout)['blocks']
    stderr_parts = []
    if proc.stderr:
        stderr_parts.append(proc.stderr.decode('utf-8', errors='replace'))

    converted = {}
    if len(blocks) == len(items):
        for (e, _), block in zip(items, blocks, strict=True):
            tex = _parse_math_block(block)
            if tex is not None:
                converted[e] = tex
    else:
        stderr_parts.append(
            f'Batch block count mismatch: expected {len(items)}, got {len(blocks)}; falling back per-element.\n'
        )
        for e, m in items:
            single = subprocess.run(
                ['pandoc', '-f', 'html', '-t', 'json'],
                input=('<p>' + m + '</p>').encode('utf-8'),
                capture_output=True,
                check=False,
            )
            if single.stderr:
                stderr_parts.append(single.stderr.decode('utf-8', errors='replace'))
            if single.returncode != 0:
                continue
            s_blocks = json.loads(single.stdout)['blocks']
            if len(s_blocks) == 1:
                tex = _parse_math_block(s_blocks[0])
                if tex is not None:
                    converted[e] = tex

    log_text = ''.join(stderr_parts)
    log_path.write_text(log_text)
    return converted, log_text


def extract_repo(repo_key, work_dir=WORK):
    repo_dir = work_dir / repo_key
    if not repo_dir.is_dir():
        raise FileNotFoundError(f'Missing repo checkout: {repo_dir}')
    collections_dir = repo_dir / 'collections'
    col_paths = sorted(collections_dir.glob('*collection.xml'))
    if not col_paths:
        raise FileNotFoundError(f'No *collection.xml files under {collections_dir}')

    rev = git_revision(repo_dir)
    counts = collections.Counter()
    reject_reasons = collections.Counter()
    seen_modules = set()
    seen_ids = set()
    collection_stats = {}
    pairs = []
    maths = {}

    for col_path in col_paths:
        col_name = col_path.name.removesuffix('.collection.xml')
        col_mods = 0
        col_new = 0
        col_dups = 0
        for module in ET.parse(col_path).iterfind('.//{*}module'):
            mid = module.attrib.get('document', '').strip()
            col_mods += 1
            if not mid:
                counts['missing_module_id'] += 1
                continue
            if mid in seen_modules:
                counts['duplicate_module_ref'] += 1
                col_dups += 1
                continue
            seen_modules.add(mid)
            col_new += 1

            path = repo_dir / 'modules' / mid / 'index.cnxml'
            if not path.is_file():
                counts['missing_module_file'] += 1
                continue

            raw_bytes = path.read_bytes()
            digest = hashlib.sha256(raw_bytes).hexdigest()
            doc = ET.fromstring(raw_bytes)
            topic = (doc.findtext('{*}title') or '').strip()

            for ex_wrap in doc.iterfind('.//{*}example'):
                exercises = ex_wrap.findall('{*}exercise')
                if not exercises:
                    counts['example_without_exercise'] += 1
                    continue
                for ex in exercises:
                    counts['seen_exercises'] += 1
                    q, a = ex.find('{*}problem'), ex.find('{*}solution')
                    if q is None or a is None:
                        counts['incomplete'] += 1
                        continue
                    bad = has_unsupported_or_asset(q) or has_unsupported_or_asset(a)
                    if bad:
                        counts['asset_or_unsupported'] += 1
                        reject_reasons[bad] += 1
                        continue
                    ex_maths = []
                    bad_math = False
                    for part in (q, a):
                        for e in part.iterfind('.//{*}math'):
                            if not e.tag.startswith(f'{{{MATHML_NS}}}'):
                                bad_math = True
                                reject_reasons[f'math_ns:{e.tag}'] += 1
                                break
                            raw_m = serialize_math(e)
                            if re.search(r'</?ns\d+:', raw_m):
                                bad_math = True
                                reject_reasons['math_foreign_prefix'] += 1
                                break
                            ex_maths.append((e, raw_m))
                        if bad_math:
                            break
                    if bad_math:
                        counts['asset_or_unsupported'] += 1
                        continue
                    for e, raw_m in ex_maths:
                        maths[e] = raw_m
                    key = (ex.get('id') or '').strip()
                    method = (q.findtext('{*}title') or ex_wrap.findtext('{*}title') or topic).strip()
                    pairs.append((col_name, mid, topic, method, key, q, a, digest))
        collection_stats[col_name] = {'module_refs': col_mods, 'unique_added': col_new, 'duplicates_skipped': col_dups}

    pandoc_log = work_dir / f'{repo_key}_pandoc.log'
    converted, log_text = convert_maths(maths, pandoc_log)

    def render(e):
        if tag(e) == 'math':
            return r' \(' + converted[e] + r'\) '
        if tag(e) == 'title':
            return ''
        s = (e.text or '') + ''.join(render(c) + (c.tail or '') for c in e)
        return s + '\n' if tag(e) in {'para', 'equation', 'item', 'newline', 'note'} else s

    out_path = work_dir / f'{repo_key}.jsonl'
    with out_path.open('w', encoding='utf-8') as f:
        for col_name, mid, topic, method, key, q, a, digest in pairs:
            try:
                question, solution = [re.sub(r'\s+', ' ', render(x)).strip() for x in (q, a)]
            except KeyError:
                counts['unsupported_math'] += 1
                continue
            if not key or not question or len(solution) < 90:
                counts['short_or_no_id'] += 1
                continue
            row_id = f'{repo_key}-{mid}-{key}'
            if row_id in seen_ids:
                counts['duplicate_exercise_id'] += 1
                continue
            seen_ids.add(row_id)
            row = {
                'id': row_id,
                'module': mid,
                'exercise_id': key,
                'collection': col_name,
                'topic': topic,
                'method': method,
                'question': question,
                'solution': solution,
                'raw_sha256': digest,
                'git_revision': rev,
            }
            f.write(json.dumps(row, ensure_ascii=False) + '\n')
            counts['pool'] += 1

    return {
        'repo': repo_key,
        'git_revision': rev,
        'output': str(out_path),
        'pandoc_log': str(pandoc_log),
        'pandoc_warning_lines': len([ln for ln in log_text.splitlines() if ln.strip()]),
        'collections': collection_stats,
        'unique_modules': len(seen_modules),
        'counts': dict(counts),
        'reject_reasons': dict(reject_reasons.most_common()),
        'total_math_elements': len(maths),
        'converted_math_elements': len(converted),
    }


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('repos', nargs='*', default=list(DEFAULT_REPOS))
    args = parser.parse_args()
    reports = []
    for repo_key in args.repos:
        reports.append(extract_repo(repo_key))
    print(json.dumps(reports, indent=2))


if __name__ == '__main__':
    sys.exit(main())
