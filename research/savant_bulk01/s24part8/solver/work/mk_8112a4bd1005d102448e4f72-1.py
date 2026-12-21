import sys, json
sys.path.insert(0, 'research/savant_bulk01/s24part8/solver/work')
from record_builder import build, write

I = '8112a4bd1005d102448e4f72-1'

code = r'''import Mathlib

theorem claim : ¬ (∀ {a b : ℝ} {f : ℝ → ℝ} {f' : ℝ → ℝ}, a ≤ b → ∀ {m : ℝ}, f' a < m → m < f' b → m ∈ f' '' Set.Ioo a b) := by
  intro h
  have key := h (a := 0) (b := 2) (f := fun _ => 0) (f' := fun x => if x < 1 then 0 else 2)
    (m := 1) (by norm_num) (by norm_num) (by norm_num)
  rcases key with ⟨x, hx, hx'⟩
  dsimp at hx'
  split_ifs at hx' <;> linarith [hx.1, hx.2]

theorem joint : ∃ (a b : ℝ) (f f' : ℝ → ℝ) (m : ℝ),
    a ≤ b ∧ f' a < m ∧ m < f' b ∧ m ∉ f' '' Set.Ioo a b ∧
      ¬ (∀ x ∈ Set.Icc a b, HasDerivWithinAt f (f' x) (Set.Icc a b) x) := by
  refine ⟨0, 2, fun _ => 0, fun x => if x < 1 then 0 else 2, 1, by norm_num, by norm_num,
    by norm_num, ?_, ?_⟩
  · rintro ⟨x, hx, hx'⟩
    dsimp at hx'
    split_ifs at hx' <;> linarith [hx.1, hx.2]
  · intro h
    have h1 : HasDerivWithinAt (fun _ : ℝ => (0 : ℝ)) 2 (Set.Icc 0 2) 1 := by
      simpa using h 1 (by norm_num)
    have h0 : HasDerivWithinAt (fun _ : ℝ => (0 : ℝ)) 0 (Set.Icc 0 2) 1 :=
      hasDerivWithinAt_const ..
    have hu : UniqueDiffWithinAt ℝ (Set.Icc (0 : ℝ) 2) 1 :=
      (uniqueDiffOn_Icc (by norm_num)) 1 (by norm_num)
    have h20 : (2 : ℝ) = 0 := hu.eq_deriv _ h1 h0
    norm_num at h20
'''

views = {
 'reasoning': r'''The deleted hypothesis is $h_f : \forall x \in [a,b],\ \mathrm{HasDerivWithinAt}\ f\ (f'(x))\ [a,b]\ x$, i.e. $f'$ is the derivative of $f$ on the interval. Darboux's theorem is a theorem about derivatives, not about arbitrary functions: the intermediate value property for $f'$ comes entirely from $f'$ being a derivative. After deletion, $f'$ is an arbitrary real function and the remaining hypotheses only relate its values at the two endpoints $a$ and $b$ to $m$. Two endpoint comparisons cannot control the values of $f'$ on the interior. The counterexample is the step function $f'(x) = 0$ for $x < 1$ and $f'(x) = 2$ for $x \ge 1$ on $[0,2]$ with $m = 1$: the endpoint inequalities read $0 < 1 < 2$, but the image of $(0,2)$ is $\{0,2\}$, which misses $1$.''',
 'method': r'''Take $a = 0$, $b = 2$, $f$ the constant function $0$, $f'(x) = 0$ for $x < 1$ and $f'(x) = 2$ for $x \ge 1$, and $m = 1$. Then $f'(a) = 0 < 1 < 2 = f'(b)$, so all retained hypotheses hold. If $x \in (0,2)$, then either $x < 1$ and $f'(x) = 0$, or $x \ge 1$ and $f'(x) = 2$; in both cases $f'(x) \ne 1$. Hence $1 \notin f' '' (0,2)$. The deleted hypothesis fails at the interior point $x = 1$: the constant function has derivative $0$ there, while $f'(1) = 2$; derivatives within $[0,2]$ are unique at $1$ because $[0,2]$ is uniquely differentiable at every interior point. In Lean the negation of the target is proved directly, and the joint existential packages the same witness with the falsified deleted premise.''',
 'hypothesis': r'''The hypothesis $h_f$ is the only link between $f$ and $f'$. It has two consequences that the remaining assumptions do not supply: $f$ is continuous on $[a,b]$, and $f'$ inherits the Darboux property on $[a,b]$. The retained assumptions $a \le b$, $f'(a) < m$ and $m < f'(b)$ are purely numerical conditions at the endpoints; they hold for many functions that are not derivatives. In the original proof $h_f$ is used to differentiate $g(x) = f(x) - mx$ and to locate a minimum via the tangent cone, which is where the intermediate value is produced. Without it there is no function $f$ to minimise and no tangent cone to use, so the argument has no content left.''',
 'intuition': r'''A derivative cannot jump over a value: even when $f'$ is discontinuous, it still satisfies the intermediate value property (Darboux). The statement without $h_f$ asserts this property for a completely arbitrary function, merely knowing that $m$ lies between the endpoint values. A step function is the simplest thing that violates the intermediate value property, and it is exactly what one is allowed to take once the derivative hypothesis is gone. The remaining hypotheses are local to the endpoints, so the interior can be anything.''',
 'textbook': r'''The statement after deletion is false. Counterexample: let $a = 0$, $b = 2$, $f(x) = 0$, $m = 1$ and
$$f'(x) = \begin{cases} 0 & x < 1,\\ 2 & x \ge 1.\end{cases}$$
Then $a \le b$, $f'(a) = 0 < 1 = m$ and $m = 1 < 2 = f'(b)$, so all retained hypotheses hold. For $x \in (0,2)$ we have $f'(x) \in \{0,2\}$, hence $m = 1 \notin f' '' (0,2)$, and the conclusion fails. Moreover the deleted hypothesis is genuinely false for this witness: at $x = 1 \in [0,2]$ the constant function $f = 0$ has derivative $0$, so $\mathrm{HasDerivWithinAt}\ f\ 2\ [0,2]\ 1$ would contradict uniqueness of the derivative within $[0,2]$ at the interior point $1$.''',
 'translation': r'''Lean 4 proposition (the mutated target, exact):

∀ {a b : ℝ} {f : ℝ → ℝ} {f' : ℝ → ℝ}, a ≤ b → ∀ {m : ℝ}, f' a < m → m < f' b → m ∈ f' '' Set.Ioo a b''',
 'conjecture': r'''Formulate a precise conjecture for investigation.
Let $a \le b$ be real numbers, $f' : \mathbb{R} \to \mathbb{R}$ an arbitrary function and $m$ a real number with $f'(a) < m < f'(b)$. Must $m$ lie in the image $f'((a,b))$?''',
 'extension': r'''The counterexample isolates exactly what the derivative hypothesis contributes. If instead $f'$ is assumed continuous, the conclusion follows from the ordinary intermediate value theorem on $[a,b]$, with no derivative hypothesis at all. If $f'$ is assumed to have the Darboux property (equivalently, to map intervals to intervals), the conclusion also follows. The interesting refinement of the original theorem is that derivatives have the Darboux property even without continuity, which is what the deleted hypothesis provides. One may also ask whether the conclusion survives when $h_f$ is weakened to $f$ differentiable on the open interval $(a,b)$ only, or to $f'$ being the derivative of some function on a subinterval; the endpoint behaviour in the present counterexample shows that any such weakening must still force $f'$ to be a derivative near the interior jump.''',
}

write(I, build(I, 'BROKEN', code, views))
