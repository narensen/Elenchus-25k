import Mathlib

open Filter
open scoped Topology

universe u_3 u_4

-- probe: temperate growth of simple lifted functions
example : Function.HasTemperateGrowth (fun x : ULift.{u_3, 0} ℝ => (x.down : ℂ)) := by fun_prop
example : Function.HasTemperateGrowth (fun x : ULift.{u_3, 0} ℝ => ((x.down : ℝ) : ℂ) ^ 2) := by fun_prop
example : Function.HasTemperateGrowth (fun x : ULift.{u_3, 0} ℝ => (x.down : ℂ) ^ 2) := by fun_prop

example : (⊥ : ContinuousLinearMap ℂ (𝓢'(ULift.{u_3, 0} ℝ, ULift.{u_4, 0} ℂ)) (𝓢'(ULift.{u_3, 0} ℝ, ULift.{u_4, 0} ℂ))) = 0 := rfl
example : PointwiseConvergenceCLM.precomp (ULift.{u_4, 0} ℂ) (0 : 𝓢(ULift.{u_3, 0} ℝ, ℂ) →L[ℂ] 𝓢(ULift.{u_3, 0} ℝ, ℂ)) = 0 := by simp
