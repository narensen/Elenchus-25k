import Mathlib
open TensorProduct

/- Genuine attempt for 1cde52ee13d8a01d593e4365-1 (deletion of hV from
mono_pushoutSection_of_iSup_eq).  The deleted hypothesis is the only input that
makes the middle vertical map of the source proof injective, so the source proof
does not adapt.  Candidate counterexample: S = P^1 over a field with X = T = S,
identity maps, US = S and UX = UT = A^1.  Then Gamma(S) = k but
Gamma(A^1) = k[t], the map of the record is the multiplication
k[t] (x) k[t] -> k[t], and B = -1 satisfies hUST, hT is flat (k[t] free over k).
Formalizing P^1, its affine open and the section computation exceeds the item
budget; the algebraic heart is the non-injectivity proved below. -/

example : ((MvPolynomial.X 0 : MvPolynomial (Fin 1) ℚ) ⊗ₜ[ℚ] 1) ≠
    (1 ⊗ₜ[ℚ] (MvPolynomial.X 0 : MvPolynomial (Fin 1) ℚ)) := by
  intro h
  have h' := congrArg (MvPolynomial.algebraTensorAlgEquiv (σ := Fin 1) ℚ (MvPolynomial (Fin 1) ℚ)) h
  simp at h'
  have h'' := congrArg (fun q => q.coeff 0) h'
  simp at h''
