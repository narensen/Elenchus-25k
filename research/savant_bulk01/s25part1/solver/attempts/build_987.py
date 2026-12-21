import json
from pathlib import Path

root = Path('/home/naren/.t3/projects/elenchus')
shard = root / 'research/savant_bulk01/s25part1'
ID = '987ea2edd9909d4261cf5c36-1'
row = next(json.loads(l) for l in (shard / 'manifest.jsonl').read_text().splitlines() if json.loads(l)['id'] == ID)
target = row['lean']['target']
code = (shard / 'solver/attempts' / (ID + '.lean')).read_text()

views = {
    'reasoning': r'''$\mathrm{natAbs}$ is the absolute value of an integer, as a natural number. If $m \mid n$ with $n \ne 0$, then $m \ne 0$ and $n = m q$ with $q \ne 0$, so $|n| = |m| \cdot |q| \ge |m|$ because $|q| \ge 1$. The deleted hypothesis $n \ne 0$ is essential: every integer divides $0$, while $|0| = 0$, so the claimed inequality would bound every divisor by $0$. Taking $m = 1$ refutes it.''',
    'method': r'''Take $m = 1$ and $n = 0$. Then $1 \mid 0$, but $|1| = 1 > 0 = |0|$, and $n = 0$ violates the removed hypothesis. The same witness satisfies the retained assumption, falsifies the conclusion and negates the dropped premise.''',
    'hypothesis': r'''The hypothesis $n \ne 0$ forces the divisor to be nonzero as well ($m = 0$ would imply $n = 0$) and makes the cofactor $q = n/m$ nonzero. Then $|n| = |m|\,|q| \ge |m|$. Without the hypothesis the cofactor can be $0$, the product collapses to $0$, and no bound on $|m|$ remains. In the source proof the assumption is used precisely to rule out $|n| < |m|$ via the lemma that a divisor of smaller absolute value must be zero.''',
    'intuition': r'''Divisibility of $0$ is universal: everything divides it. So if $n = 0$ the hypothesis $m \mid n$ carries no information about $m$, while the conclusion still claims $|m| \le 0$. The nonzero assumption is what turns divisibility into a genuine size constraint, because a nonzero multiple of $m$ is at least as large in absolute value as $m$.''',
    'textbook': r'''The statement is false. For $m = 1$, $n = 0$ we have $1 \mid 0$ but $|1| = 1 \nleq 0 = |0|$. In the source proof, $n \ne 0$ gives $m \ne 0$; writing $n = mq$ with $q \ne 0$ yields $\mathrm{natAbs}\,n = \mathrm{natAbs}\,m \cdot \mathrm{natAbs}\,q$ with $\mathrm{natAbs}\,q \ge 1$, hence the bound. At $n = 0$ the cofactor is zero and the argument gives $|m| \le 0$, which fails for every nonzero $m$.''',
    'translation': 'Lean 4 proposition: ' + target,
    'conjecture': r'''Formulate a precise conjecture for investigation.
For integers $m$ and $n$, if $m \mid n$, must $m.\mathrm{natAbs} \le n.\mathrm{natAbs}$?''',
    'extension': r'''Restoring $n \ne 0$ gives the source lemma. The conclusion also holds when $m = 0$ (then $n = 0$ and both absolute values vanish) and in general whenever $n \ne 0$. The counterexamples are exactly pairs with $n = 0$ and $m \ne 0$: divisibility holds vacuously in the multiple, but the right-hand absolute value is $0$. Replacing the deleted hypothesis by $m \ne 0$ alone would not suffice, since $(m,n) = (1,0)$ still refutes it; only a condition excluding $n = 0$ repairs the statement.''',
}

record = {'id': ID, 'verdict': 'BROKEN', 'target': target, 'code': code, 'views': views}
out = shard / 'solver/attempts' / (ID + '.draft.json')
out.write_text(json.dumps(record, ensure_ascii=False))

sources = f'''source: Mathlib/Data/Int/Basic.lean:86
repo revision: 3b556f815b813d7d43e156c4ffc2c07abb413ce0 (manifest source), installed 58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf
declaration: Int.natAbs_le_of_dvd_ne_zero
signature: lemma natAbs_le_of_dvd_ne_zero (hmn : m ∣ n) (hn : n ≠ 0) : natAbs m ≤ natAbs n
mutation: drop hn (n ≠ 0)
notes: source proof is not_lt.mp (mt (eq_zero_of_dvd_of_natAbs_lt_natAbs hmn) hn); it needs n ≠ 0 to exclude n = 0.
witness: m = 1, n = 0; 1 ∣ 0, natAbs 1 = 1 > 0 = natAbs 0, and n = 0.
'''
(shard / 'solver/sources' / (ID + '.txt')).write_text(sources)
print(out)
