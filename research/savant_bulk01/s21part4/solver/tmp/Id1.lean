import Mathlib
open WittVector

universe u

theorem claim : ¬ (∀ (p : ℕ) [hp : Fact (Nat.Prime p)] {k : Type u} [inst : Field k] [inst_1 : IsAlgClosed k]
    {a₁ a₂ : WittVector p k}, a₂.coeff 0 ≠ 0 → WittVector.RecursionBase.solution p a₁ a₂ ≠ 0) := by
  intro h
  haveI : Fact (Nat.Prime 2) := ⟨by norm_num⟩
  let k := AlgebraicClosure (ULift.{u} ℚ)
  have hne := h 2 (k := k) (a₁ := 0) (a₂ := 1)
    (by rw [WittVector.one_coeff_zero]; exact one_ne_zero)
  have hzero : WittVector.RecursionBase.solution 2 (0 : WittVector 2 k) 1 = 0 := by
    have hspec := WittVector.RecursionBase.solution_spec 2 (0 : WittVector 2 k) 1
    simp [WittVector.zero_coeff, WittVector.one_coeff_zero] at hspec
    simpa using hspec
  exact hne hzero
