import Mathlib

open Polynomial

-- ===== ID 1 (Type-0 claim) =====
theorem claim : ¬ (∀ {F : Type} {E : Type} {K : Type} [Field F] [Field E] [Field K]
    {f : F →+* E} {g : E →+* K},
    f.IsPurelyInseparable → (g.comp f).IsPurelyInseparable) := by
  intro h
  have hf : (RingHom.id ℚ).IsPurelyInseparable := RingHom.IsPurelyInseparable.id ℚ
  have hg := h (f := RingHom.id ℚ) (g := algebraMap ℚ ℝ) hf
  have hnc : ¬ (algebraMap ℚ ℝ).IsPurelyInseparable := by
    rw [RingHom.IsPurelyInseparable, toAlgebra_algebraMap]
    intro hp
    have hint : IsIntegral ℚ (Real.sqrt 2) :=
      ⟨X ^ 2 - C 2, monic_X_pow_sub_C (2:ℚ) (by norm_num), by simp [Real.sq_sqrt]⟩
    have hsep : IsSeparable ℚ (Real.sqrt 2) := IsSeparable.of_isIntegral hint
    have hmem := hp.inseparable' (Real.sqrt 2) hsep
    apply irrational_sqrt_two
    simpa using hmem
  exact hnc (by simpa using hg)
