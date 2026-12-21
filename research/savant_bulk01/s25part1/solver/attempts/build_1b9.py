import json
from pathlib import Path

root = Path('/home/naren/.t3/projects/elenchus')
shard = root / 'research/savant_bulk01/s25part1'
ID = '1b9df7634a2fce3f06eb1323-1'
row = next(json.loads(l) for l in (shard / 'manifest.jsonl').read_text().splitlines() if json.loads(l)['id'] == ID)
target = row['lean']['target']
code = (shard / 'solver/attempts' / (ID + '.lean')).read_text()

views = {
    'reasoning': r'''Kummer's theorem identifies the $p$-adic valuation of $\binom{n}{k}$ with the number of carries when $k$ and $n-k$ are added in base $p$; the right-hand side counts exactly those carries below the bound $b > \log_p n$. When $k \le n$ this is the source theorem. When $n < k$ the binomial coefficient is $0$, so its factorization is $0$. On the right, $n - k = 0$, and for every $i \ge 1$ we have $k \bmod p^i < p^i$; thus $p^i \le k \bmod p^i + 0$ is impossible and the filtered set is empty. Both sides vanish, so $k \le n$ is not needed for the identity itself.''',
    'method': r'''Split on $k \le n$. In the positive case apply `Nat.factorization_choose hp hkn hnb`. In the case $n < k$, rewrite $n \choose k$ to $0$ with `Nat.choose_eq_zero_of_lt`, show the filtered set is empty with `Finset.filter_eq_empty_iff`: given $i \in \mathrm{Ico}\,1\,b$, `Nat.mod_lt` gives $k \bmod p^i < p^i$ (as $p^i > 0$), and $n - k = 0$ gives $(n-k) \bmod p^i = 0$, so the inequality fails. Then both the cardinality and the factorization of $0$ are $0$.''',
    'hypothesis': r'''The hypothesis $k \le n$ serves the source proof: it lets one write $n = k + (n-k)$ and invoke the auxiliary identity `factorization_choose'` for $\binom{n+k}{k}$ with the genuine complement $n-k$. It also guarantees $\binom{n}{k} \ne 0$. Without it, the statement remains true but for a degenerate reason: the left side is zero and the right side counts an empty set. The inequality is thus a proof convenience, not a necessary condition for the formula.''',
    'intuition': r'''A remainder $a \bmod m$ is always strictly below $m$. If $k > n$, the complement $n-k$ is $0$, so the right-hand condition $p^i \le k \bmod p^i + (n-k) \bmod p^i$ reduces to $p^i \le k \bmod p^i$, which is impossible for $i \ge 1$. The left side is also $0$ because $\binom{n}{k} = 0$ when $k > n$. Two trivial zeros agree, so the original hypothesis is superfluous for the truth of the identity.''',
    'textbook': r'''For $k > n$ both sides vanish: $\binom{n}{k} = 0$ by convention and $0$ has empty factorization, while for $i \in [1,b)$ we have $p^i > k \bmod p^i = k \bmod p^i + (n-k) \bmod p^i$ since $n-k = 0$. For $k \le n$ the source theorem applies verbatim. Hence the identity holds for all $k$, and the hypothesis $k \le n$ is only used to make the carry-counting proof run in the nondegenerate case.''',
    'translation': 'Lean 4 proposition: ' + target,
    'conjecture': r'''Formulate a precise conjecture for investigation.
Let $p$ be prime and $n, k, b \in \mathbb{N}$ with $\log_p n < b$. Is the $p$-adic valuation of $\binom{n}{k}$ equal to the number of $i \in [1, b)$ such that $p^i \le k \bmod p^i + (n-k) \bmod p^i$, even when $k > n$?''',
    'extension': r'''Restoring $k \le n$ gives the source theorem. The proof shows more: the formula is valid without any relation between $k$ and $n$, the case $k > n$ being degenerate on both sides. The bound $b > \log_p n$ is still used in the nondegenerate case to make the carry count complete; in the degenerate case it is irrelevant because the set is empty regardless of $b$.''',
}

record = {'id': ID, 'verdict': 'PROVEN', 'target': target, 'code': code, 'views': views}
out = shard / 'solver/attempts' / (ID + '.draft.json')
out.write_text(json.dumps(record, ensure_ascii=False))

sources = f'''source: Mathlib/Data/Nat/Choose/Factorization.lean:130
repo revision: 3b556f815b813d7d43e156c4ffc2c07abb413ce0 (manifest source), installed 58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf
declaration: Nat.factorization_choose
signature: theorem factorization_choose {{p n k b : ℕ}} (hp : p.Prime) (hkn : k ≤ n) (hnb : log p n < b) :
    (choose n k).factorization p = #{{i ∈ Ico 1 b | p ^ i ≤ k % p ^ i + (n - k) % p ^ i}}
mutation: drop hkn (k ≤ n)
notes: case k ≤ n reduces to the source theorem; case n < k uses Nat.choose_eq_zero_of_lt, Nat.factorization_zero, Finset.filter_eq_empty_iff, Nat.mod_lt and n - k = 0.
'''
(shard / 'solver/sources' / (ID + '.txt')).write_text(sources)
print(out)
