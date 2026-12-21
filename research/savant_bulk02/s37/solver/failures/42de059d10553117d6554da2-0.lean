import Mathlib

open AlgebraicClosure Polynomial

universe u

private instance uliftCharZero : CharZero (ULift.{u} ℚ) :=
  ⟨fun a b h => Nat.cast_injective (R := ℚ) (by
    have h' := congrArg ULift.down h
    simpa using h')⟩

private lemma coeff_eq :
    (subProdXSubC (⟨Polynomial.X, Polynomial.monic_X⟩ : Monics (ULift.{u} ℚ))).coeff 0
      = MvPolynomial.X (R := ULift.{u} ℚ)
        (⟨⟨Polynomial.X, Polynomial.monic_X⟩, ⟨0, by simp⟩⟩ : Vars (ULift.{u} ℚ)) := by
  have hdeg : (⟨Polynomial.X, Polynomial.monic_X⟩ : Monics (ULift.{u} ℚ)).val.natDegree = 1 := by simp
  have hsingle : (Finset.univ : Finset (Fin (⟨Polynomial.X, Polynomial.monic_X⟩ : Monics (ULift.{u} ℚ)).val.natDegree))
      = {⟨0, by simp⟩} := by
    apply Finset.eq_singleton_iff_unique_mem.2
    constructor
    · simp
    · intro x _
      apply Fin.ext
      have hx := x.isLt
      omega
  simp only [subProdXSubC]
  rw [hsingle, Finset.prod_singleton]
  simp [Polynomial.coeff_sub, Polynomial.coeff_X_zero, Polynomial.coeff_C]

private lemma value : toSplittingField (∅ : Finset (Monics (ULift.{u} ℚ)))
    (MvPolynomial.X (R := ULift.{u} ℚ)
      (⟨⟨Polynomial.X, Polynomial.monic_X⟩, ⟨0, by simp⟩⟩ : Vars (ULift.{u} ℚ))) = 37 := by
  rw [toSplittingField]
  rw [MvPolynomial.aeval_X (R := ULift.{u} ℚ)
    (S₁ := SplittingField (∏ f ∈ (∅ : Finset (Monics (ULift.{u} ℚ))), f.val))]
  simp
  norm_num

private lemma h37 :
    (37 : SplittingField (∏ f ∈ (∅ : Finset (Monics (ULift.{u} ℚ))), f.val)) ≠ 0 := by
  norm_num

theorem claim : ¬ (∀ {k : Type u} [Field k] {s : Finset (Monics k)} {f : Monics k} (n : ℕ),
    (toSplittingField s) ((subProdXSubC f).coeff n) = 0) := by
  intro h
  have h1 := h (k := ULift.{u} ℚ) (s := ∅) (f := ⟨Polynomial.X, Polynomial.monic_X⟩) 0
  rw [coeff_eq, value] at h1
  exact h37 h1

theorem joint : ∃ (k : Type u) (inst : Field k) (s : Finset (Monics k)) (f : Monics k) (n : ℕ),
    (toSplittingField s) ((subProdXSubC f).coeff n) ≠ 0 ∧ f ∉ s := by
  have hmain : (toSplittingField (∅ : Finset (Monics (ULift.{u} ℚ)))
      ((subProdXSubC (⟨Polynomial.X, Polynomial.monic_X⟩ : Monics (ULift.{u} ℚ))).coeff 0)) ≠ 0 := by
    rw [coeff_eq, value]
    exact h37
  exact ⟨ULift.{u} ℚ, inferInstance, (∅ : Finset (Monics (ULift.{u} ℚ))),
    (⟨Polynomial.X, Polynomial.monic_X⟩ : Monics (ULift.{u} ℚ)), 0, hmain, Finset.notMem_empty _⟩
