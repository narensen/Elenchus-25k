import Mathlib

theorem claim : ¬ (∀ {a₁ a₂ : ℕ} (b : ℕ), Nat.pair a₁ b < Nat.pair a₂ b) := by
  intro h
  have := h (a₁ := 0) (a₂ := 0) 0
  simp at this

theorem joint : ∃ (a₁ a₂ : ℕ) (b : ℕ), ¬ (Nat.pair a₁ b < Nat.pair a₂ b) ∧ ¬ (a₁ < a₂) := by
  refine ⟨0, 0, 0, ?_, ?_⟩ <;> simp
