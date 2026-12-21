import json
from pathlib import Path

root = Path('/home/naren/.t3/projects/elenchus')
shard = root / 'research/savant_bulk01/s25part1'
ID = 'ec1ee4630274fa42f9357fb1-1'
row = next(json.loads(l) for l in (shard / 'manifest.jsonl').read_text().splitlines() if json.loads(l)['id'] == ID)
target = row['lean']['target']
code = (shard / 'solver/attempts' / (ID + '.lean')).read_text()

views = {
    'reasoning': r'''`List.nextOr l x d` scans $l$ for an occurrence of $x$ and returns the element immediately after the first one; if $x$ never occurs it returns $d$. The deleted hypothesis $h$ says that the last element of $l$ does not occur in $l.\mathrm{dropLast}$, i.e. that its only occurrence is the final one. Without $h$ the last element may repeat earlier, and `nextOr` answers with the successor of that earlier occurrence instead of $d$. For $l = [1,2,1]$ and $x = \mathrm{getLast}\,l = 1$ the answer is $2$.''',
    'method': r'''Take $l = [1,2,1]$ and $d = 0$ over $\mathbb{N}$. The last element is $1$, and $[1,2,1].\mathrm{nextOr}\,1\,0 = 2 \ne 0$. Moreover $1 \in [1,2] = l.\mathrm{dropLast}$, so the deleted premise fails for the very same witness: the retained hypothesis $l \ne []$ holds, the conclusion is false and the removed hypothesis is violated.''',
    'hypothesis': r'''The hypothesis $h : l.\mathrm{getLast}\,h_l \notin l.\mathrm{dropLast}$ states that the final element occurs nowhere before the end. Since `nextOr` returns the element following the first occurrence of its argument, the only occurrence of the last element being the final one forces the default value. Dropping $h$ permits a duplicate of the last element in the initial segment, where `nextOr` finds it and returns a genuine successor.''',
    'intuition': r'''`nextOr` answers the question "what follows $x$ in this list?". If $x$ appears earlier, the answer is what follows that occurrence; if $x$ appears only at the very end, nothing follows it and the default is used. The hypothesis $h$ is exactly "only at the very end". A list whose last element repeats earlier breaks that guarantee.''',
    'textbook': r'''The statement is false. For $l = [1,2,1]$ over $\mathbb{N}$ and $d = 0$, the last element is $1$, which lies in $[1,2] = l.\mathrm{dropLast}$. Scanning $l$ from the left, the head $1$ matches, so `nextOr` returns the next entry $2$, and $2 \ne 0$. In the source proof $h$ is what rules out an earlier match, letting the recursive scan run to the end and return the default.''',
    'translation': 'Lean 4 proposition: ' + target,
    'conjecture': r'''Formulate a precise conjecture for investigation.
For a nonempty list $l$ over a type with decidable equality and a value $d$, must $l.\mathrm{nextOr}\,(l.\mathrm{getLast})\,d = d$?''',
    'extension': r'''Restoring $h$ gives the source theorem. The equality also holds under related conditions: if $l$ is `Nodup` then $h$ holds automatically, and if $d$ is chosen to be the successor of every occurrence of the last element the conclusion holds by construction. When the last element repeats, the returned value is the successor of its first occurrence, as the witness illustrates; the hypothesis cannot simply be dropped.''',
}

record = {'id': ID, 'verdict': 'BROKEN', 'target': target, 'code': code, 'views': views}
out = shard / 'solver/attempts' / (ID + '.draft.json')
out.write_text(json.dumps(record, ensure_ascii=False))

sources = f'''source: Mathlib/Data/List/Cycle.lean:261
repo revision: 3b556f815b813d7d43e156c4ffc2c07abb413ce0 (manifest source), installed 58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf
declaration: List.nextOr_getLast_of_notMem_dropLast
signature: theorem nextOr_getLast_of_notMem_dropLast {{l : List α}} (hl : l ≠ []) (h : l.getLast hl ∉ l.dropLast)
    (d : α) : l.nextOr (l.getLast hl) d = d
mutation: drop h (l.getLast hl ∉ l.dropLast)
notes: nextOr is defined at Mathlib/Data/List/Cycle.lean:39 by scanning from the left; nextOr_self_cons_cons returns the element after the first occurrence. nextOr_concat handles the case x ∉ xs.
witness: l = [1, 2, 1], d = 0 over ℕ; getLast = 1 ∈ dropLast = [1, 2], nextOr [1,2,1] 1 0 = 2 ≠ 0.
'''
(shard / 'solver/sources' / (ID + '.txt')).write_text(sources)
print(out)
