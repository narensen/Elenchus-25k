import json
from pathlib import Path

root = Path('/home/naren/.t3/projects/elenchus')
shard = root / 'research/savant_bulk01/s25part1'
ID = '2fa4147040145b0466789f02-1'
row = next(json.loads(l) for l in (shard / 'manifest.jsonl').read_text().splitlines() if json.loads(l)['id'] == ID)
target = row['lean']['target']
code = (shard / 'solver/attempts' / (ID + '.lean')).read_text()

views = {
    'reasoning': r'''The source theorem `take_all` states that every element of a finite prefix $s.\mathrm{take}\,n$ of a sequence $s$ satisfies any predicate $p$ that holds on all of $s$. The deleted hypothesis $h_x : x \in s.\mathrm{take}\,n$ is exactly what places $x$ inside that prefix. Without it, $x$ is an arbitrary element of the ambient type and the premise $\forall x \in s,\ p\,x$ says nothing about it. The empty sequence makes the premise vacuous, so any $x$ violating $p$ is a counterexample.''',
    'method': r'''Take $\alpha = \mathbb{N}$, the empty sequence $s = \mathrm{nil}$, the predicate $p\,x := (x = 0)$, $n = 0$ and $x = 1$. The premise $\forall x \in \mathrm{nil},\ x = 0$ is vacuous, while $p\,1$ is false. Since $\mathrm{take}\,0\,\mathrm{nil} = [\,]$, the deleted premise $1 \in \mathrm{nil}.\mathrm{take}\,0$ also fails, so the same witness satisfies the retained assumption, falsifies the conclusion and violates the removed hypothesis.''',
    'hypothesis': r'''The hypothesis $h_{\mathrm{all}} : \forall x \in s,\ p\,x$ constrains only the elements occurring in $s$. The deleted hypothesis $h_x : x \in s.\mathrm{take}\,n$ is the bridge that identifies the arbitrary $x$ as one of those elements: every element of a taken prefix is an element of $s$. Removing the bridge leaves $x$ unconstrained, and the implication becomes the false claim that a predicate holding on a subset holds everywhere.''',
    'intuition': r'''A universal statement over a subset only speaks about that subset. Membership is what connects an arbitrary element to the subset; once it is dropped, the premise can be satisfied by an empty or small sequence while the conclusion ranges over the whole type. Emptiness makes the failure sharpest: the premise costs nothing and the conclusion is as strong as ever.''',
    'textbook': r'''The statement is false. Let $s$ be the empty sequence over $\mathbb{N}$, let $p$ be the predicate "equals $0$", let $n = 0$ and $x = 1$. Every element of $s$ satisfies $p$ (there are none), yet $1 \ne 0$. In the source proof, $h_x$ is what allows $x$ to be located in $s$ (or in the head of a nonempty prefix), after which $h_{\mathrm{all}}$ applies. With no membership assumption there is nothing to locate and the argument cannot start.''',
    'translation': 'Lean 4 proposition: ' + target,
    'conjecture': r'''Formulate a precise conjecture for investigation.
For a sequence $s$ over a type $\alpha$, a predicate $p : \alpha \to \mathrm{Prop}$ and a natural number $n$, if every element of $s$ satisfies $p$, must an arbitrary element $x : \alpha$ satisfy $p$?''',
    'extension': r'''Restoring $h_x$ gives the true source theorem. The conclusion also holds under weaker bridges: it suffices that $x \in s$, since $s.\mathrm{take}\,n \subseteq s$, or that $p$ holds on all of $\alpha$. The counterexample shows that no such bridge can be omitted entirely, and that the statement fails already for the empty sequence, where the premise is vacuous.''',
}

record = {'id': ID, 'verdict': 'BROKEN', 'target': target, 'code': code, 'views': views}
out = shard / 'solver/attempts' / (ID + '.draft.json')
out.write_text(json.dumps(record, ensure_ascii=False))

sources = f'''source: Mathlib/Data/Seq/Basic.lean:784
repo revision: 3b556f815b813d7d43e156c4ffc2c07abb413ce0 (manifest source), installed 58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf
declaration: Stream'.Seq.take_all
signature: theorem take_all {{s : Seq α}} {{p : α → Prop}} (h_all : ∀ x ∈ s, p x) {{n : ℕ}} {{x : α}}
    (hx : x ∈ s.take n) : p x
mutation: drop hx (x ∈ s.take n)
notes: take_succ_cons and mem_cons_iff locate x in the prefix; take_nil/take_zero show the prefix is empty for the empty sequence.
witness: α = ℕ, s = nil, p x := x = 0, n = 0, x = 1; h_all vacuous, p 1 false, and 1 ∉ nil.take 0 = [].
'''
(shard / 'solver/sources' / (ID + '.txt')).write_text(sources)
print(out)
