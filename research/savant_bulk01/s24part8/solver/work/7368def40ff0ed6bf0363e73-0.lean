import Mathlib

open Filter
open scoped Topology unitInterval

universe u_1 u_2

private theorem not_continuousAt_ulift_indicator :
    ¬ ContinuousAt (fun x : ULift.{u_1, 0} ℝ =>
      (ULift.up (if x.down = 0 then (1 : ℝ) else 0) : ULift.{u_2, 0} ℝ)) (ULift.up 0) := by
  intro h
  have hcu : ContinuousAt
      ((fun x : ULift.{u_1, 0} ℝ =>
        (ULift.up (if x.down = 0 then (1 : ℝ) else 0) : ULift.{u_2, 0} ℝ)) ∘ ULift.up) 0 :=
    h.comp continuous_uliftUp.continuousAt
  have hcomp : ContinuousAt (fun y : ℝ =>
      (ULift.up (if y = 0 then (1 : ℝ) else 0) : ULift.{u_2, 0} ℝ)) 0 :=
    hcu.congr (by
      filter_upwards with y
      simp [Function.comp_apply])
  have hdown : ContinuousAt (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) 0 :=
    (continuous_uliftDown.continuousAt.comp hcomp).congr (by
      filter_upwards with y
      simp [Function.comp_apply])
  have h1 : Tendsto (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) (𝓝[≠] 0) (𝓝 1) := by
    simpa using hdown.tendsto.mono_left nhdsWithin_le_nhds
  have he : (fun _ : ℝ => (0 : ℝ)) =ᶠ[𝓝[≠] 0] (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) := by
    filter_upwards [self_mem_nhdsWithin] with x hx
    simp only [Set.mem_compl_iff, Set.mem_singleton_iff] at hx
    simp [hx]
  have h2 : Tendsto (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) (𝓝[≠] 0) (𝓝 0) :=
    Tendsto.congr' he tendsto_const_nhds
  have h10 : (1 : ℝ) = 0 := tendsto_nhds_unique h1 h2
  norm_num at h10

theorem claim : ¬ (∀ {E : Type u_1} {F : Type u_2} [inst : NormedAddCommGroup E] [inst_1 : NormedSpace ℝ E] [inst_2 : NormedAddCommGroup F]
  [inst_3 : NormedSpace ℝ F] {k l : ℕ} {α : ↑unitInterval} {f : E → F} {a : E},
  l ≤ k → ContDiffPointwiseHolderAt l α f a) := by
  intro h
  have key := h (E := ULift.{u_1, 0} ℝ) (F := ULift.{u_2, 0} ℝ) (k := 0) (l := 0)
    (α := (0 : ↑unitInterval))
    (f := fun x => (ULift.up (if x.down = 0 then (1 : ℝ) else 0) : ULift.{u_2, 0} ℝ))
    (a := ULift.up 0) le_rfl
  have hcont : ContinuousAt (fun x : ULift.{u_1, 0} ℝ =>
      (ULift.up (if x.down = 0 then (1 : ℝ) else 0) : ULift.{u_2, 0} ℝ)) (ULift.up 0) :=
    key.contDiffAt.continuousAt
  exact not_continuousAt_ulift_indicator hcont

theorem joint : ∃ (E : Type u_1) (F : Type u_2) (_ : NormedAddCommGroup E) (_ : NormedSpace ℝ E)
    (_ : NormedAddCommGroup F) (_ : NormedSpace ℝ F) (k l : ℕ) (α : ↑unitInterval) (f : E → F)
    (a : E),
    l ≤ k ∧ ¬ ContDiffPointwiseHolderAt l α f a ∧ ¬ ContDiffPointwiseHolderAt k α f a := by
  refine ⟨ULift.{u_1, 0} ℝ, ULift.{u_2, 0} ℝ, inferInstance, inferInstance, inferInstance,
    inferInstance, 0, 0, (0 : ↑unitInterval),
    fun x => (ULift.up (if x.down = 0 then (1 : ℝ) else 0) : ULift.{u_2, 0} ℝ), ULift.up 0,
    le_rfl, ?_, ?_⟩
  · intro hh
    exact not_continuousAt_ulift_indicator hh.contDiffAt.continuousAt
  · intro hh
    exact not_continuousAt_ulift_indicator hh.contDiffAt.continuousAt
