import json
from pathlib import Path

root = Path('/home/naren/.t3/projects/elenchus')
shard = root / 'research/savant_bulk01/s25part1'
ID = 'ccca4812636c4ede2b74a64e-1'
row = next(json.loads(l) for l in (shard / 'manifest.jsonl').read_text().splitlines() if json.loads(l)['id'] == ID)
target = row['lean']['target']
code = (shard / 'solver/attempts' / (ID + '.lean')).read_text()

views = {
    'reasoning': r'''$\mathrm{neLocus}$ records where two finitely supported functions differ. At a point $a$, the two functions $\mathrm{zipWith}\,F\,F_0\,f\,g_1$ and $\mathrm{zipWith}\,F\,F_0\,f\,g_2$ take the values $F\,(f\,a)\,(g_1\,a)$ and $F\,(f\,a)\,(g_2\,a)$. If for every fixed first argument the map $g \mapsto F\,(f\,a)\,g$ is injective, these values differ exactly when $g_1\,a \ne g_2\,a$, which is the source theorem. Without injectivity a difference $g_1\,a \ne g_2\,a$ can be merged by $F$, so the left-hand locus is strictly smaller. Making $F$ constant in its second argument collapses the left side to the empty set while the right side is the support of $g_1 - g_2$.''',
    'method': r'''Work with $\alpha = \mathrm{Unit}$, $M = N = P = \mathbb{N}$ (lifted to the displayed universes in the code), $F\,x\,y = 0$, $F_0 = \mathrm{rfl}$, $f = 0$, $g_1 = \mathrm{single}\,()\,1$ and $g_2 = 0$. Both $\mathrm{zipWith}$ terms are the zero function, so their $\mathrm{neLocus}$ is empty, whereas $g_1.\mathrm{neLocus}\,g_2 = \mathrm{support}\,(\mathrm{single}\,()\,1) = \{()\}$. The dropped hypothesis fails too: $g \mapsto F\,0\,g$ is constant, and $0 \ne 1$ in $\mathbb{N}$.''',
    'hypothesis': r'''The hypothesis $h_F : \forall f,\ \mathrm{Function.Injective}\,(fun g \mapsto F\,f\,g)$ says that $F$ loses no information in its second argument. The source proof uses it pointwise through $\mathrm{Injective.ne\_iff}$ to replace $F\,f\,g_1\,a \ne F\,f\,g_2\,a$ by $g_1\,a \ne g_2\,a$. Removing it allows $F\,f$ to identify distinct values, and the locus of differences of the images can shrink. In the witness it shrinks to nothing.''',
    'intuition': r'''A pair of functions is compared by the set where they disagree. Applying a map to both functions cannot create new disagreements, only merge existing ones. Injectivity is exactly the guarantee that nothing is merged. A constant map merges everything: the images agree everywhere even though the originals differ at a point.''',
    'textbook': r'''The statement is false. Over $\alpha = \mathrm{Unit}$ with values in $\mathbb{N}$, let $F\,x\,y = 0$, $f = 0$, $g_1 = \mathrm{single}\,()\,1$ and $g_2 = 0$. Then $\mathrm{zipWith}\,F\,F_0\,f\,g_1 = 0 = \mathrm{zipWith}\,F\,F_0\,f\,g_2$, so the left-hand $\mathrm{neLocus}$ is $\varnothing$, while $g_1.\mathrm{neLocus}\,g_2 = \{()\}$. In the source proof, injectivity of $g \mapsto F\,f\,g$ is used to commute $\mathrm{neLocus}$ past $\mathrm{zipWith}$; with a constant map that step is invalid.''',
    'translation': 'Lean 4 proposition: ' + target,
    'conjecture': r'''Formulate a precise conjecture for investigation.
For types $M, N, P$ with zero elements, a function $F : M \to N \to P$ with $F\,0\,0 = 0$, a finitely supported $f : \alpha \to_0 M$ and $g_1, g_2 : \alpha \to_0 N$, must $(\mathrm{zipWith}\,F\,F_0\,f\,g_1).\mathrm{neLocus}\,(\mathrm{zipWith}\,F\,F_0\,f\,g_2)$ equal $g_1.\mathrm{neLocus}\,g_2$?''',
    'extension': r'''Restoring $h_F$ gives the source theorem. The equality is also immediate when $g_1 = g_2$, or when $F\,f$ is injective on the union of the supports involved, a weaker condition than global injectivity. In general the left-hand locus is the image under $F\,f$ of the right-hand locus after merging equal values, so the failure is exactly the information lost in the fibers of $F\,f$; the constant map illustrates the extreme case.''',
}

record = {'id': ID, 'verdict': 'BROKEN', 'target': target, 'code': code, 'views': views}
out = shard / 'solver/attempts' / (ID + '.draft.json')
out.write_text(json.dumps(record, ensure_ascii=False))

sources = f'''source: Mathlib/Data/Finsupp/NeLocus.lean:84
repo revision: 3b556f815b813d7d43e156c4ffc2c07abb413ce0 (manifest source), installed 58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf
declaration: Finsupp.zipWith_neLocus_eq_left
signature: theorem zipWith_neLocus_eq_left [DecidableEq N] [Zero M] [DecidableEq P] [Zero P] [Zero N]
    {{F : M → N → P}} (F0 : F 0 0 = 0) (f : α →₀ M) (g₁ g₂ : α →₀ N)
    (hF : ∀ f, Function.Injective fun g => F f g) :
    (zipWith F F0 f g₁).neLocus (zipWith F F0 f g₂) = g₁.neLocus g₂
mutation: drop hF (∀ f, Function.Injective fun g => F f g)
notes: neLocus is defined at Mathlib/Data/Finsupp/NeLocus.lean:39; mem_neLocus; zipWith_apply (Defs.lean:489); source proof is ext; simpa only [mem_neLocus] using! (hF _).ne_iff.
witness: α = Unit, M = N = P = ℕ, F x y = 0, F0 = rfl, f = 0, g₁ = single () 1, g₂ = 0; both zipWith terms are 0, so LHS neLocus = ∅ while g₁.neLocus g₂ = support (single () 1) = {{()}}; hF fails since g ↦ F 0 g is constant and 0 ≠ 1 in ℕ.
'''
(shard / 'solver/sources' / (ID + '.txt')).write_text(sources)
print(out)
