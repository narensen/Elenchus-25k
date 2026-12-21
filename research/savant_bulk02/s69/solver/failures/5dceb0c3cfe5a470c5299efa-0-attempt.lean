import Mathlib
universe u

noncomputable example : NontriviallyNormedField (ULift.{u} ℝ) := by
  haveI hNR : NormedCommRing (ULift.{u} ℝ) := ULift.normedCommRing (α := ℝ)
  haveI : NormedField (ULift.{u} ℝ) :=
  { toNorm := ULift.norm
    toField := inferInstance
    toMetricSpace := hNR.toMetricSpace
    dist_eq := fun x y => hNR.dist_eq x y
    norm_mul := fun a b => by
      change ‖a.down * b.down‖ = ‖a.down‖ * ‖b.down‖
      exact norm_mul _ _ }
  exact
  { (inferInstance : NormedField (ULift.{u} ℝ)) with
    non_trivial := ⟨(2 : ULift.{u} ℝ), by
      rw [ULift.norm_def]
      norm_num⟩ }
