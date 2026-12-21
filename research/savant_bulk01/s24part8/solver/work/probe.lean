import Mathlib

open Filter
open scoped Topology

universe u_2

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
