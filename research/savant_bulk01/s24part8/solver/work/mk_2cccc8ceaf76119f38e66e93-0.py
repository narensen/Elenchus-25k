import sys
sys.path.insert(0, 'research/savant_bulk01/s24part8/solver/work')
from record_builder import build, write

I = '2cccc8ceaf76119f38e66e93-0'

code = r'''import Mathlib

open Filter
open scoped Topology

universe u_1 u_2 u_3

private theorem not_continuousAt_indicator :
    ¬ ContinuousAt (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) 0 := by
  intro h
  have h1 : Tendsto (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) (𝓝[≠] 0) (𝓝 1) := by
    simpa using h.tendsto.mono_left nhdsWithin_le_nhds
  have he : (fun _ : ℝ => (0 : ℝ)) =ᶠ[𝓝[≠] 0] (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) := by
    filter_upwards [self_mem_nhdsWithin] with x hx
    simp only [Set.mem_compl_iff, Set.mem_singleton_iff] at hx
    simp [hx]
  have h2 : Tendsto (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) (𝓝[≠] 0) (𝓝 0) :=
    Tendsto.congr' he tendsto_const_nhds
  have h10 : (1 : ℝ) = 0 := tendsto_nhds_unique h1 h2
  norm_num at h10

private theorem not_continuousAt_ulift_indicator :
    ¬ ContinuousAt (fun x : ULift.{u_2, 0} ℝ => ULift.up (if x.down = 0 then (1 : ℝ) else 0))
      (ULift.up 0) := by
  intro h
  have hcu : ContinuousAt
      ((fun x : ULift.{u_2, 0} ℝ => ULift.up (if x.down = 0 then (1 : ℝ) else 0)) ∘ ULift.up)
      0 :=
    h.comp continuous_uliftUp.continuousAt
  have hcomp : ContinuousAt (fun y : ℝ => ULift.up (if y = 0 then (1 : ℝ) else 0)) 0 :=
    hcu.congr (by
      filter_upwards with y
      simp [Function.comp_apply])
  have hdown : ContinuousAt (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) 0 :=
    (continuous_uliftDown.continuousAt.comp hcomp).congr (by
      filter_upwards with y
      simp [Function.comp_apply])
  exact not_continuousAt_indicator hdown

theorem claim : ¬ (∀ {α : Type u_1} {β : Type u_2} {F : Type u_3} [inst : NormedAddCommGroup F] [CompleteSpace F] {u : α → ℝ}
  [inst_2 : TopologicalSpace β] {f : α → β → F} {s : Set β},
  Summable u → (∀ (n : α), ∀ x ∈ s, ‖f n x‖ ≤ u n) → ContinuousOn (fun x => ∑' (n : α), f n x) s) := by
  intro h
  have key := h (α := ULift.{u_1, 0} ℕ) (β := ULift.{u_2, 0} ℝ) (F := ULift.{u_3, 0} ℝ)
    (u := fun n => ((1 : ℝ) / 2) ^ n.down)
    (f := fun n x => ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0))
    (s := Set.univ)
    (summable_geometric_two.comp_injective ULift.down_injective)
    (fun n x _ => by
      show ‖(ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0) :
          ULift.{u_3, 0} ℝ)‖ ≤ ((1 : ℝ) / 2) ^ n.down
      by_cases hn : n.down = 0
      · have h1 : ‖(if x.down = 0 then (1 : ℝ) else 0)‖ ≤ 1 := by
          split_ifs <;> simp
        simpa [hn] using h1
      · simp [hn])
  have hc : ContinuousAt
      (fun x : ULift.{u_2, 0} ℝ => ∑' n : ULift.{u_1, 0} ℕ,
        ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0))
      (ULift.up 0) :=
    key.continuousAt univ_mem
  have heq : (fun x : ULift.{u_2, 0} ℝ => ∑' n : ULift.{u_1, 0} ℕ,
        ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0))
      = fun x => ULift.up (if x.down = 0 then (1 : ℝ) else 0) := by
    funext x
    rw [tsum_eq_single (ULift.up 0) (fun n hn => by
      have hne : n.down ≠ 0 := fun h => hn (ULift.down_injective h)
      simp only [hne, ite_false]
      exact ULift.down_injective rfl)]
    simp
  rw [heq] at hc
  exact not_continuousAt_ulift_indicator hc

theorem joint : ∃ (α : Type u_1) (β : Type u_2) (F : Type u_3) (_ : NormedAddCommGroup F)
    (_ : CompleteSpace F) (u : α → ℝ) (_ : TopologicalSpace β) (f : α → β → F) (s : Set β),
    Summable u ∧ (∀ n x, x ∈ s → ‖f n x‖ ≤ u n) ∧
      ¬ ContinuousOn (fun x => ∑' n, f n x) s ∧ ¬ (∀ i, ContinuousOn (f i) s) := by
  refine ⟨ULift.{u_1, 0} ℕ, ULift.{u_2, 0} ℝ, ULift.{u_3, 0} ℝ, inferInstance, inferInstance,
    fun n => ((1 : ℝ) / 2) ^ n.down, inferInstance,
    fun n x => ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0),
    Set.univ, summable_geometric_two.comp_injective ULift.down_injective, ?_, ?_, ?_⟩
  · intro n x _
    show ‖(ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0) :
      ULift.{u_3, 0} ℝ)‖ ≤ ((1 : ℝ) / 2) ^ n.down
    by_cases hn : n.down = 0
    · have h1 : ‖(if x.down = 0 then (1 : ℝ) else 0)‖ ≤ 1 := by
        split_ifs <;> simp
      simpa [hn] using h1
    · simp [hn]
  · intro hcont
    have hc : ContinuousAt
        (fun x : ULift.{u_2, 0} ℝ => ∑' n : ULift.{u_1, 0} ℕ,
          ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0))
        (ULift.up 0) :=
      hcont.continuousAt univ_mem
    have heq : (fun x : ULift.{u_2, 0} ℝ => ∑' n : ULift.{u_1, 0} ℕ,
          ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0))
        = fun x => ULift.up (if x.down = 0 then (1 : ℝ) else 0) := by
      funext x
      rw [tsum_eq_single (ULift.up 0) (fun n hn => by
        have hne : n.down ≠ 0 := fun h => hn (ULift.down_injective h)
        simp only [hne, ite_false]
        exact ULift.down_injective rfl)]
      simp
    rw [heq] at hc
    exact not_continuousAt_ulift_indicator hc
  · intro hall
    have hc0 : ContinuousAt
        (fun x : ULift.{u_2, 0} ℝ => ULift.up (if x.down = 0 then (1 : ℝ) else 0))
        (ULift.up 0) :=
      (hall (ULift.up 0)).continuousAt univ_mem
    exact not_continuousAt_ulift_indicator hc0
'''

views = {
 'reasoning': r'''The deleted hypothesis is $h_f : \forall i,\ \mathrm{ContinuousOn}\ (f_i)\ s$. The conclusion is that the pointwise sum $x \mapsto \sum'_n f_n(x)$ is continuous on $s$. The classical proof is the Weierstrass $M$-test: the domination $h_{fu}$ and summability of $u$ give uniform convergence of the series on $s$, and a uniform limit of continuous functions is continuous. The domination hypothesis controls only the magnitude of each $f_n$, not its oscillation, so it cannot replace $h_f$. If a single summand is discontinuous, the sum can be discontinuous even when all summands are dominated by a summable sequence.''',
 'method': r'''Take $\alpha = \mathbb{N}$, $\beta = \mathbb{R}$, $F = \mathbb{R}$ (in the record each type is lifted with $\mathrm{ULift}$ to the prescribed universe), $s = \mathbb{R}$, $u_n = (1/2)^n$ and $f_0(x) = 1$ if $x = 0$ and $0$ otherwise, $f_n = 0$ for $n \ne 0$. The sequence $u$ is summable (geometric series) and $\|f_n(x)\| \le (1/2)^n$ for all $n$ and $x$: for $n = 0$ the left side is at most $1$, otherwise it is $0$. The series $\sum'_n f_n(x)$ reduces to its single nonzero term $f_0(x)$, which is the indicator of $\{0\}$, a function that is not continuous at $0$. Hence the conclusion fails. The deleted premise fails as well, since $f_0$ is not continuous on $\mathbb{R}$. The Lean proof of the negation reduces the displaced statement to the same set of ULift'ed types and derives a contradiction from continuity of the indicator at zero, proved by comparing the limit along the punctured neighbourhood $\{0\}^c$ with the limit along $\mathbb{N}$.''',
 'hypothesis': r'''The hypothesis $h_f$ supplies continuity of every summand. Together with $h_{fu}$ it gives, for each $n$, the bound $\|f_n\|_\infty \le u_n$ together with continuity, and summability of $u$ then yields normal convergence of $\sum_n f_n$. Normal convergence implies uniform convergence, and continuity passes to uniform limits. Without $h_f$, the domination only says that the series converges absolutely and uniformly to some function; that limit need not be continuous because the approximants are not. Note that $h_{fu}$ is also vacuous for a discontinuous summand concentrated at one point: a function can be discontinuous and still bounded by any summable majorant.''',
 'intuition': r'''The domination condition is a size estimate; continuity is an oscillation estimate. Size cannot control oscillation: the indicator of a point is as small as one likes in sup norm on the scale of a summable majorant, yet it jumps by one. The continuous summands hypothesis is exactly what lets the uniform limit theorem see the oscillation of each term and transfer it to the sum.''',
 'textbook': r'''The statement after deletion is false. Let $\alpha = \mathbb{N}$, $\beta = F = \mathbb{R}$, $s = \mathbb{R}$, $u_n = 2^{-n}$ and
$$f_n(x) = \begin{cases} 1 & n = 0,\ x = 0,\\ 0 & \text{otherwise.}\end{cases}$$
The geometric series $\sum_n 2^{-n}$ converges. For every $n$ and $x$ we have $|f_n(x)| \le 2^{-n}$: for $n = 0$ the left side is at most $1$, otherwise it is $0$. But $\sum'_n f_n(x) = f_0(x)$ equals $1$ at $x = 0$ and $0$ elsewhere, which is not continuous at $0$. So the conclusion fails, while the deleted hypothesis also fails because $f_0$ is not continuous. In the exact Lean statement the three types are universe-lifted copies of $\mathbb{N}$, $\mathbb{R}$ and $\mathbb{R}$, and the argument is transported along the homeomorphism given by $\mathrm{ULift}$.''',
 'translation': r'''Lean 4 proposition (the mutated target, exact):

∀ {α : Type u_1} {β : Type u_2} {F : Type u_3} [inst : NormedAddCommGroup F] [CompleteSpace F] {u : α → ℝ}
  [inst_2 : TopologicalSpace β] {f : α → β → F} {s : Set β},
  Summable u → (∀ (n : α), ∀ x ∈ s, ‖f n x‖ ≤ u n) → ContinuousOn (fun x => ∑' (n : α), f n x) s''',
 'conjecture': r'''Formulate a precise conjecture for investigation.
Let $u : \alpha \to \mathbb{R}$ be summable, $s$ a set of points of a topological space $\beta$, and $f : \alpha \to \beta \to F$ a family of functions with $\|f_n(x)\| \le u_n$ for all $n$ and all $x \in s$. Must the function $x \mapsto \sum'_n f_n(x)$ be continuous on $s$?''',
 'extension': r'''The counterexample shows that the correct hypothesis for the conclusion is continuity of each summand; with $h_f$ restored, the Weierstrass $M$-test gives uniform convergence and the uniform limit theorem applies. Variants worth investigating: continuity of all but finitely many summands, or of the sum of the discontinuous part; equicontinuity of the family $\{f_n\}$ on $s$; or assuming the series converges locally uniformly while each partial sum is continuous. Another direction is the sharpness of the domination: pointwise convergence plus domination by a summable $u$ gives continuity of the sum for nets if the index is a directed set and the summands are continuous (dominated convergence for nets). Without any continuity the sum can be an arbitrary bounded function, since one can encode any bounded $g$ as $f_0 = g$ with $u_0 = \sup |g|$.''',
}

write(I, build(I, 'BROKEN', code, views))
