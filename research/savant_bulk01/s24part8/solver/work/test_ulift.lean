import Mathlib

open Filter
open scoped Topology

universe u_1 u_2 u_3

example : NormedAddCommGroup (ULift.{u_3, 0} ℝ) := inferInstance
example : CompleteSpace (ULift.{u_3, 0} ℝ) := inferInstance
example : TopologicalSpace (ULift.{u_2, 0} ℝ) := inferInstance
example : NormedAddCommGroup (ULift.{u_3} ℝ) := inferInstance
example : CompleteSpace (ULift.{u_3} ℝ) := inferInstance

private theorem not_continuousAt_indicator :
    ¬ ContinuousAt (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) 0 := by
  intro h
  have h1 : Tendsto (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) (𝓝[≠] 0) (𝓝 1) :=
    h.tendsto.mono_left nhdsWithin_le_nhds
  have he : (fun _ : ℝ => (0 : ℝ)) =ᶠ[𝓝[≠] 0] (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) := by
    filter_upwards [self_mem_nhdsWithin] with x hx
    simp [hx]
  have h2 : Tendsto (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) (𝓝[≠] 0) (𝓝 0) :=
    Tendsto.congr' he tendsto_const_nhds
  have h10 : (1 : ℝ) = 0 := tendsto_nhds_unique h1 h2
  norm_num at h10

example : ∃ (α : Type u_1) (β : Type u_2) (F : Type u_3) (_ : NormedAddCommGroup F)
    (_ : CompleteSpace F) (u : α → ℝ) (_ : TopologicalSpace β) (f : α → β → F) (s : Set β),
    Summable u ∧ (∀ n x, x ∈ s → ‖f n x‖ ≤ u n) ∧
      ¬ ContinuousOn (fun x => ∑' n, f n x) s ∧ ¬ (∀ i, ContinuousOn (f i) s) := by
  refine ⟨ULift.{u_1, 0} ℕ, ULift.{u_2, 0} ℝ, ULift.{u_3, 0} ℝ, inferInstance, inferInstance,
    fun n => ((1 : ℝ) / 2) ^ n.down, inferInstance,
    fun n x => ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0),
    Set.univ, summable_geometric_two.comp_injective ULift.down_injective, ?_, ?_, ?_⟩
  · intro n x _
    by_cases hn : n.down = 0
    · have h1 : ‖(if x.down = 0 then (1 : ℝ) else 0)‖ ≤ 1 := by
        split_ifs <;> simp
      rw [hn]
      simpa using h1
    · simp [hn, pow_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2) n.down]
  · intro hcont
    have hc : ContinuousAt
        (fun x : ULift.{u_2, 0} ℝ => ∑' n : ULift.{u_1, 0} ℕ,
          (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0)) (ULift.up 0) :=
      hcont.continuousAt (by simp)
    have hcomp : ContinuousAt
        (fun x : ℝ => ∑' n : ULift.{u_1, 0} ℕ,
          (if n.down = 0 then (if x = 0 then (1 : ℝ) else 0) else 0)) 0 := by
      have := hc.comp (ULift.continuous_up : Continuous fun x : ℝ => ULift.up x)
      simpa [ULift.down_up] using this
    have heq : (fun x : ℝ => ∑' n : ULift.{u_1, 0} ℕ,
        (if n.down = 0 then (if x = 0 then (1 : ℝ) else 0) else 0))
        = fun x => if x = 0 then (1 : ℝ) else 0 := by
      funext x
      exact tsum_eq_single (ULift.up 0) (fun n hn => by
        have : n.down ≠ 0 := fun h => hn (ULift.ext _ _ h)
        simp [this])
    rw [heq] at hcomp
    exact not_continuousAt_indicator hcomp
  · intro hall
    have hc0 : ContinuousAt
        (fun x : ULift.{u_2, 0} ℝ =>
          ULift.up (if x.down = 0 then (1 : ℝ) else 0)) (ULift.up 0) :=
      (hall (ULift.up 0)).continuousAt (by simp)
    have hcomp : ContinuousAt (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) 0 := by
      have := hc0.comp (ULift.continuous_up : Continuous fun x : ℝ => ULift.up x)
      simpa [ULift.down_up] using this
    exact not_continuousAt_indicator hcomp
