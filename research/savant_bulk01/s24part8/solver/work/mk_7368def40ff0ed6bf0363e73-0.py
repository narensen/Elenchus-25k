import sys
from pathlib import Path
sys.path.insert(0, 'research/savant_bulk01/s24part8/solver/work')
from record_builder import build, write

I = '7368def40ff0ed6bf0363e73-0'
code = Path(f'research/savant_bulk01/s24part8/solver/work/{I}.lean').read_text()

views = {
 'reasoning': r'''The deleted hypothesis is $h_f : \mathrm{ContDiffPointwiseHolderAt}\ k\ \alpha\ f\ a$. The retained premise $l \le k$ compares two orders. The conclusion asserts $\mathrm{ContDiffPointwiseHolderAt}\ l\ \alpha\ f\ a$, which by definition contains $\mathrm{ContDiffAt}\ \mathbb{R}\ l\ f\ a$ and a big-$O$ estimate for the $l$-th iterated derivative. The original theorem derives the lower order from the higher one. Without $h_f$ there is no regularity assumption on $f$ at all, and the conclusion already fails at $l = 0$: it would assert continuity of $f$ at $a$, which an arbitrary function need not have.''',
 'method': r'''Take $k = l = 0$, $\alpha = 0$ and $a = 0$, with $E = F = \mathbb{R}$ (universe-lifted in the exact Lean statement) and $f$ the indicator of $\{0\}$. The comparison $0 \le 0$ holds. If $\mathrm{ContDiffPointwiseHolderAt}\ 0\ 0\ f\ 0$ held, its first field would give $\mathrm{ContDiffAt}\ \mathbb{R}\ 0\ f\ 0$, hence continuity of $f$ at $0$. But the indicator of $\{0\}$ is discontinuous at $0$: it equals $1$ there and $0$ on the punctured neighbourhood. In Lean the discontinuity is proved by comparing the limits of the indicator along $\{0\}^c$ (where it is identically zero) and along the full neighbourhood (where it tends to $1$), giving $1 = 0$. The joint statement repeats the same witness and falsifies both the conclusion and the deleted premise, since both are the same predicate at $l = k = 0$.''',
 'hypothesis': r'''The hypothesis $h_f$ is the entire mathematical input: it asserts both $C^k$ regularity and the Hölder estimate for the $k$-th derivative. The premise $l \le k$ can only weaken these assertions: lower differentiability order and a lower derivative. But weakening requires something to weaken. With no assumption, the conclusion is a strong regularity statement about an arbitrary function; even its order-zero part, continuity at $a$, is not automatic.''',
 'intuition': r'''Regularity classes are nested in the order: $C^{k+\alpha}$ implies $C^{l+\alpha}$ for $l \le k$. The deletion removes the top of the tower and asks whether the bottom still stands on its own. It does not: the bottom of the tower is continuity, and a jump function is not continuous. The exponent is irrelevant here because the failure already occurs at order zero.''',
 'textbook': r'''The statement after deletion is false. Let $E = F = \mathbb{R}$, $a = 0$, $k = l = 0$, $\alpha = 0$ and $f(x) = 1$ for $x = 0$, $f(x) = 0$ otherwise. Then $l \le k$ holds. Suppose $\mathrm{ContDiffPointwiseHolderAt}\ l\ \alpha\ f\ a$; by definition $f$ is $\mathrm{ContDiffAt}\ \mathbb{R}\ l\ f\ a$, and a $C^l$ function at a point is continuous there. But $f$ is not continuous at $0$: along the constant sequence $x_n = 1/n$ the values are $0$, while $f(0) = 1$. Contradiction. Hence the conclusion fails.''',
 'translation': r'''Lean 4 proposition (the mutated target, exact):

∀ {E : Type u_1} {F : Type u_2} [inst : NormedAddCommGroup E] [inst_1 : NormedSpace ℝ E] [inst_2 : NormedAddCommGroup F]
  [inst_3 : NormedSpace ℝ F] {k l : ℕ} {α : ↑unitInterval} {f : E → F} {a : E},
  l ≤ k → ContDiffPointwiseHolderAt l α f a''',
 'conjecture': r'''Formulate a precise conjecture for investigation.
Let $E$ and $F$ be normed spaces over $\mathbb{R}$, $k, l$ natural numbers with $l \le k$, $\alpha \in [0,1]$, and $f : E \to F$ an arbitrary function. Must $f$ be $C^{l+(\alpha)}$ at a point $a$, i.e. must $f$ be $C^l$ near $a$ with an $\alpha$-Hölder $l$-th derivative at $a$?''',
 'extension': r'''Several true variants frame the deletion. First, the original monotonicity: $C^{k+(\alpha)}$ at $a$ implies $C^{l+(\alpha)}$ at $a$ for $l \le k$. Second, monotonicity in the exponent: $C^{k+(\alpha)}$ implies $C^{k+(\beta)}$ for $\beta \le \alpha$. Third, the order-zero case has a useful characterization: $C^{0+(\alpha)}$ at $a$ is continuity at $a$ plus the big-$O$ estimate $f(x) - f(a) = O(\|x - a\|^\alpha)$. One may ask for the sharpest combined monotonicity statement in the lexicographic order on $(k, \alpha)$, which is exactly $\mathrm{of\_toLex\_le}$. The counterexample shows that any such statement must keep at least one regularity hypothesis; the comparison $l \le k$ alone has no content.''',
}

write(I, build(I, 'BROKEN', code, views))
