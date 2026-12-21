import Mathlib

universe u

theorem claim : ¬ (∀ {α : Type u} [Semiring α] (I : Ideal α) (x y : α),
    y * x = 1 → I = ⊤) := by
  intro h
  have h' := h (α := ULift.{u} ℤ) (I := ⊥) (x := 1) (y := 1) (by simp)
  have hne : (⊥ : Ideal (ULift.{u} ℤ)) ≠ ⊤ := by
    rw [Ideal.ne_top_iff_one]
    simp
  exact hne h'

theorem joint : ∃ (α : Type u) (_ : Semiring α) (I : Ideal α) (x y : α),
    y * x = 1 ∧ I ≠ ⊤ ∧ x ∉ I := by
  refine ⟨ULift.{u} ℤ, inferInstance, ⊥, 1, 1, by simp, ?_, ?_⟩
  · rw [Ideal.ne_top_iff_one]; simp
  · simp
