import Mathlib

universe u

-- ULift capability checks
#check (inferInstance : Zero (ULift.{u} ℤ))
#check (inferInstance : LinearOrder (ULift.{u} ℤ))
#check (inferInstance : NormedAddCommGroup (ULift.{u} ℝ))
#check (inferInstance : PartialOrder (ULift.{u} ℝ))
#check (inferInstance : IsOrderedAddMonoid (ULift.{u} ℝ))
#check (inferInstance : NormedSpace ℝ (ULift.{u} ℝ))
#check (inferInstance : MeasurableSpace (ULift.{u} Unit))

-- ID 5 style
example : List.signVariations ([ULift.up (0:ℤ), ULift.up (1:ℤ)] : List (ULift.{u} ℤ)) = 0 := by
  simp [List.signVariations]
example : (SignType.sign (ULift.up (0:ℤ)) : SignType) = 0 := by simp
example : (SignType.sign (ULift.up (1:ℤ)) : SignType) = 1 := by simp

-- ID 3 style
example : (⊥ : Ideal (ULift.{u} ℤ)) ≠ ⊤ := by
  rw [Ideal.ne_top_iff_one]
  simp

-- ID 4 style
example : ((ULift.up (1:ℤ) : ULift.{u} ℤ) ::ₘ ({ULift.up 1} : Multiset (ULift.{u} ℤ))).count (ULift.up 1) = 2 := by simp
