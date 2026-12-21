import Mathlib

universe u

-- check names
#check @sign_apply
#check @SignType.sign_apply

lemma sign_ulift (z : ULift.{u} ℤ) : SignType.sign z = SignType.sign z.down := by
  rw [sign_apply, sign_apply]
  simp

example : (ULift.up (1:ℤ) : ULift.{u} ℤ) ≠ 0 := by
  intro hz
  have h := congrArg ULift.down hz
  norm_num at h

example : (1 : ULift.{u} ℤ) ∉ (⊥ : Ideal (ULift.{u} ℤ)) := by
  intro hx
  have h : (1 : ULift.{u} ℤ) = 0 := by simpa using hx
  have h' := congrArg ULift.down h
  norm_num at h'

example : List.signVariations ([ULift.up (0:ℤ), ULift.up (1:ℤ)] : List (ULift.{u} ℤ)) = 0 := by
  rw [show (ULift.up (0:ℤ) : ULift.{u} ℤ) = 0 from rfl, List.signVariations_zero_cons]
  simp

example : ¬ ((List.signVariations ([ULift.up (0:ℤ), ULift.up (1:ℤ)] : List (ULift.{u} ℤ))) =
      (List.signVariations ([ULift.up (1:ℤ)] : List (ULift.{u} ℤ)) +
        (if SignType.sign (ULift.up (0:ℤ)) = SignType.sign (ULift.up (1:ℤ)) then 0 else 1))) := by
  rw [show (ULift.up (0:ℤ) : ULift.{u} ℤ) = 0 from rfl,
      List.signVariations_zero_cons, sign_ulift, sign_ulift]
  norm_num
