import sys
from pathlib import Path
sys.path.insert(0, 'research/savant_bulk01/s24part8/solver/work')
from record_builder import build, write

I = 'f5ace675f30f716217e103ed-1'
code = Path(f'research/savant_bulk01/s24part8/solver/work/{I}.lean').read_text()

views = {
 'reasoning': r'''The deleted hypothesis is $h_2 : \forall i,\ i \in I \to \mathrm{Pi.mulSingle}\ i\ (x\ i) \in H$. The conclusion is $x \in H$. The retained hypothesis $h_1$ says $x\ i = 1$ for $i \notin I$. In the original proof the goal is reduced to the product decomposition $x = \prod_{i \in I} \mathrm{Pi.mulSingle}\ i\ (x\ i)$ (the outside coordinates are $1$ by $h_1$), and each factor lies in the submonoid $H$ by $h_2$; closure under multiplication then gives $x \in H$. Without $h_2$ the coordinates of $x$ on $I$ are arbitrary, and an arbitrary submonoid $H$ need not contain $x$.''',
 'method': r'''Take $\eta = \mathrm{ULift}\ \mathrm{Unit}$, $f$ constant equal to $\mathrm{ULift}\ \mathbb{N}$, and $S = \mathrm{ULift}\ \mathrm{Unit}$ equipped with the SetLike structure whose underlying set is the trivial submonoid $\{1\}$ (this is a valid SubmonoidClass). Let $H$ be the unique element of $S$, $I = \mathrm{univ}$ and $x$ the constant function $2$. Then $h_1$ is vacuous. But $x \notin H$, since the only element of the trivial submonoid is $1$ and $2 \ne 1$. Moreover $h_2$ fails: $\mathrm{Pi.mulSingle}\ i\ (x\ i) = x = 2 \notin H$ for the unique $i$. In Lean the witness type $S$ is a lifted unit type whose SetLike coercion is the set $\{y \mid y = 1\}$, so membership reduces definitionally to $y = 1$ and the contradiction is $2 = 1$.''',
 'hypothesis': r'''The hypothesis $h_2$ is what connects $x$ to $H$: it says every one-coordinate factor of $x$ lies in the submonoid. Together with $h_1$, which says the remaining coordinates are trivial, it exhibits $x$ as a finite product of elements of $H$. The assumption that $H$ is a submonoid supplies closure under multiplication, so the conclusion follows by induction on the Finset $I$. The retained hypothesis $h_1$ alone only fixes $x$ outside $I$; inside $I$ it says nothing, so no closure property can reach $x$.''',
 'intuition': r'''A submonoid is closed under multiplication and contains $1$. If a function is $1$ outside a finite set and each of its finitely many nontrivial coordinates is itself in the submonoid, then the function, being their product, is in the submonoid. The deleted hypothesis is exactly the statement that those finitely many coordinates are in $H$; without it the function can be wild on $I$, and a proper submonoid such as $\{1\}$ exposes the gap immediately.''',
 'textbook': r'''The statement after deletion is false. Let $\eta$ be a one-element type, let $f$ be constant at $\mathbb{N}$, and let $H$ be the trivial submonoid $\{1\}$ (viewed as an element of a lifted unit type $S$ carrying the corresponding SetLike and SubmonoidClass structures). Take $I$ to be the whole (singleton) Finset and $x$ the constant function $2$. For the only $i$, the hypothesis $i \notin I$ is false, so $h_1$ holds vacuously. But $x \notin H$ because $2 \ne 1$. The deleted hypothesis is also false: $\mathrm{Pi.mulSingle}\ i\ (x\ i) = x = 2 \notin H$. Hence the conclusion fails for a witness satisfying all retained assumptions.''',
 'translation': r'''Lean 4 proposition (the mutated target, exact):

∀ {η : Type u_1} {f : η → Type u_2} [inst : (i : η) → MulOneClass (f i)] {S : Type u_3}
  [inst_1 : SetLike S ((i : η) → f i)] [SubmonoidClass S ((i : η) → f i)] [DecidableEq η] (I : Finset η) {H : S}
  (x : (i : η) → f i), (∀ i ∉ I, x i = 1) → x ∈ H''',
 'conjecture': r'''Formulate a precise conjecture for investigation.
Let $\eta$ be a type, $f : \eta \to \mathrm{Type}$, $S$ a type of submonoids of $\prod_{i} f_i$, $H \in S$, $I$ a finite subset of $\eta$ and $x \in \prod_i f_i$ with $x\ i = 1$ for every $i \notin I$. Must $x$ belong to $H$?''',
 'extension': r'''The counterexample shows where the real content is. With $h_2$ restored the statement is the Finset induction saying that $x$ is the product of its one-coordinate factors over $I$ and that a submonoid is closed under finite products. Variants: if $H = \top$ the conclusion is automatic; if $I$ is empty, $h_1$ gives $x = 1$ and the conclusion holds for every $H$. If only the factors for $i$ in a subset $J \subseteq I$ are assumed in $H$ and $x\ i = 1$ for $i \in I \setminus J$, the same argument gives $x \in H$ provided the remaining coordinates are trivial. A useful positive strengthening assumes $h_2$ only on a generating set of coordinates of $x$.''',
}

write(I, build(I, 'BROKEN', code, views))
