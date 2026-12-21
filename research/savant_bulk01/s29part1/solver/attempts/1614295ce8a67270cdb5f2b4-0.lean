import Mathlib
universe u

/- Attempt to refute
  ∀ (K : Type u_1) [Field K] [CharZero K] [NumberField.IsCMField K] {φ ψ : K →+* ℂ}
    {σ τ : Gal(K/↥(NumberField.maximalRealSubfield K))}, IsConj ψ τ → σ = τ
at an arbitrary universe u.

The natural candidate is K = ULift.{u} ℂ, since it is a field at every universe.
The first obstacle is already CharZero, then IsCMField. -/

example : CharZero (ULift.{u} ℂ) := by
  infer_instance

example : NumberField.IsCMField (ULift.{u} ℂ) := by
  infer_instance

/- Even the totally-complex half is not available by instance search. -/
example : NumberField.IsTotallyComplex (ULift.{u} ℂ) := by
  infer_instance

/- The quadratic-extension half cannot hold for ℂ: maximalRealSubfield ℂ is not ℝ.
An automorphism of ℂ can send π to π + i (both are transcendental over ℚ and
ℚ(π) ≃ ℚ(π + i)), so π is outside the maximal real subfield, while π ∈ ℝ.
Hence [ℂ : maximalRealSubfield ℂ] ≥ [ℂ : ℝ] = 2 times [ℝ : M] ≥ 2, so it is not 2.
For genuine CM fields (number fields, hence living in Type 0) the ULift copy has
no IsCMField instance either. -/
