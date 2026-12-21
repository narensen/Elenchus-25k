import Mathlib

open Submodule

theorem base :
    ¬ (∀ {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
      {K : Submodule ℝ E} {u v : E}, v ∈ Kᗮ → inner ℝ v u = 0) := by
  intro h
  have h' := h (E := ℝ) (K := ⊥) (u := 1) (v := 1) (by simp)
  simp at h'

#print axioms base
