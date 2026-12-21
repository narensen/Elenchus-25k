import Mathlib

theorem claim : ¬ (∀ {m n : ℤ}, m ∣ n → m.natAbs ≤ n.natAbs) := by
  intro h
  have h1 := h (m := 1) (n := 0) (one_dvd 0)
  norm_num at h1

theorem joint : ∃ (m n : ℤ), m ∣ n ∧ ¬ m.natAbs ≤ n.natAbs ∧ ¬ (n ≠ 0) := by
  refine ⟨1, 0, by norm_num, by norm_num, by norm_num⟩

#print axioms claim
#print axioms joint
