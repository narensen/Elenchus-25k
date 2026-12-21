"""Optional research references. Never publish downloaded material as a draft."""
import hashlib
import http.client
import json
import os
from pathlib import Path
import re
from contextlib import closing
import sqlite3
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

from savant_capacity import DB
from savant_night import retry_after

MAX_BYTES = 4 * 1024 * 1024
RAW_HOST = 'raw.githubusercontent.com'
OUTPUT = Path.home()/'.local/share/opencode/tool-output'
BLOB = re.compile(r'https://github\.com/([\w.-]+)/([\w.-]+)/blob/([a-f0-9]{40})/([\w./-]+\.lean)(?:#L\d+(?:-L?\d+)?)?', re.ASCII)
ARXIV = re.compile(r'https?://arxiv\.org/(?:abs|pdf|html)/(\d{4}\.\d{4,5}(?:v\d+)?)\b')


def raw_path(link):
    match = BLOB.fullmatch(link)
    if not match:
        return None
    path = '/'.join(match.groups())
    if any(part in ('', '.', '..') for part in path.split('/')):
        return None
    return '/' + path


def digest(data):
    return hashlib.sha256(data).hexdigest()


def store(path, data):
    """Create once. Do not overwrite an earlier or conflicting reference."""
    if path.parent.resolve() != path.parent.absolute():
        raise ValueError('unexpected reference directory')
    path.parent.mkdir(exist_ok=True, parents=True)
    with tempfile.NamedTemporaryFile(dir=path.parent) as tmp:
        tmp.write(data)
        tmp.flush()
        os.fchmod(tmp.fileno(), 0o400)
        try:
            os.link(tmp.name, path)
        except FileExistsError:
            if path.is_symlink() or path.read_bytes() != data:
                raise ValueError('reference conflict')


def text_only(data):
    if not data or len(data) > MAX_BYTES or b'\0' in data:
        raise ValueError('invalid reference size or type')
    data.decode('utf-8')
    return data


class References:
    """One bounded prefetch lane for immutable Lean files on a fixed host."""
    def __init__(self, root):
        self.cache = root/'.sources'
        self.pool = ThreadPoolExecutor(max_workers=1)
        self.tasks = {}
        self.next_request = 0

    def _fetch(self, path):
        key = digest(path.encode())
        meta = self.cache/(key+'.json')
        if meta.is_file():
            record = json.loads(meta.read_bytes())
            if not isinstance(record, dict) or record.get('path') != path:
                raise ValueError('mismatched cache entry')
            return record['sha256']
        if self.next_request - time.monotonic() > 2:
            return None
        time.sleep(max(0, self.next_request - time.monotonic()))
        conn = http.client.HTTPSConnection(RAW_HOST, timeout=8)
        try:
            conn.request('GET', path, headers={'User-Agent':'Elenchus-research/1.0'})
            with conn.getresponse() as response:
                if response.status in (403, 429, 503) or response.getheader('Retry-After'):
                    delay = retry_after(response.getheader('Retry-After', ''))
                    self.next_request = time.monotonic()+max(300, delay)
                    return None
                if response.status != 200 or response.headers.get_content_type() != 'text/plain':
                    return None
                data = text_only(response.read(MAX_BYTES+1))
        finally:
            conn.close()
            self.next_request = max(self.next_request, time.monotonic()+1)
        sha = digest(data)
        store(self.cache/(sha+'.txt'), data)
        store(meta, json.dumps(dict(path=path,sha256=sha)).encode())
        return sha

    def warm(self, rows):
        for row in rows:
            if row['category'] != 'solved':
                continue
            for link in row['proof_links']:
                path = raw_path(link)
                if path and path not in self.tasks:
                    if sum(not f.done() for f in self.tasks.values()) >= 8:
                        return
                    self.tasks[path] = self.pool.submit(self._fetch, path)

    def stage(self, folder, job, rows, source):
        """Only attach already available references. A miss never stalls dispatch."""
        refs = []
        # Workers can list this directory even before their first large fetch.
        directory = folder/'references'/job
        if directory.resolve() != directory.absolute():
            raise ValueError('unexpected reference directory')
        directory.mkdir(parents=True, exist_ok=True)
        for row in rows:
            for link in row['proof_links']:
                path = raw_path(link)
                if not path:
                    continue
                ref = dict(id=row['id'], source=link, raw='https://'+RAW_HOST+path)
                task = self.tasks.get(path)
                try:
                    sha = task.result() if task and task.done() else None
                    if isinstance(sha, str) and re.fullmatch('[0-9a-f]{64}',sha):
                        data = text_only((self.cache/(sha+'.txt')).read_bytes())
                        if digest(data) == sha:
                            local = directory/(sha+'.txt')
                            store(local, data)
                            ref.update(local=str(local),sha256=sha)
                except (ValueError, KeyError, OSError, http.client.HTTPException) as exc:
                    print('reference unavailable',job,type(exc).__name__,flush=True)
                refs.append(ref)
        for key in sorted(set(ARXIV.findall(source))):
            refs.append(dict(module_citation='https://arxiv.org/abs/'+key,
                             html='https://arxiv.org/html/'+key))
        return refs


def copy_overflow(folder, job, event):
    """Only the exact public webfetch recorded by this OpenCode job can be copied."""
    part = event['part']
    if (part.get('tool') != 'webfetch' or part['state'].get('status') != 'completed'):
        return False
    meta = part['state'].get('metadata', {}).get('metadata', {})
    src = Path(meta.get('outputPath',''))
    if (not meta.get('truncated') or src.parent != OUTPUT
            or not re.fullmatch('tool_[a-zA-Z0-9]+', src.name)):
        return False
    url = part['state']['input']['url']
    if not url.startswith(('https://','http://')):
        return False
    # Do not trust paths in content, tool inputs or editable logs. Bind the
    # public fetch to the provider's recorded session, message and tool call.
    with closing(sqlite3.connect(DB.as_uri()+'?mode=ro',uri=True,timeout=1)) as db:
        found = db.execute("""
            SELECT 1 FROM session_part p JOIN session_v2 s ON p.session_id=s.id
            WHERE s.directory=? AND s.title=? AND s.id=? AND p.message_id=?
            AND json_extract(p.data,'$.id')=? AND json_extract(p.data,'$.name')='webfetch'
            AND json_extract(p.data,'$.state.status')='completed'
            AND json_extract(p.data,'$.state.input.url')=?
            AND json_extract(p.data,'$.state.metadata.outputPath')=?
        """,(str(Path.cwd()),job,event['sessionID'],part['messageID'],part['id'],url,str(src))).fetchone()
    if not found or src.is_symlink() or not src.is_file():
        return False
    with os.fdopen(os.open(src,os.O_RDONLY|os.O_NOFOLLOW),'rb') as f:
        data = text_only(f.read(MAX_BYTES+1))
    dst = folder/'references'/job/src.name
    store(dst.with_suffix('.txt'),data)
    store(dst.with_suffix('.json'),json.dumps(dict(url=url, sha256=digest(data),
          session=event['sessionID'], message=part['messageID'])).encode())
    return True
