import Mathlib

theorem claim : ¬ (∀ {m : ℤ} {n : ℕ}, m ∉ Set.Ico 0 ↑n →
    0 < ∏ k ∈ Finset.range n, (m - ↑k)) := by
  intro h
  have h' := h (m := -1) (n := 1) (by norm_num [Set.mem_Ico])
  norm_num at h'

theorem joint : ∃ (m : ℤ) (n : ℕ), m ∉ Set.Ico 0 ↑n ∧
    ¬ 0 < ∏ k ∈ Finset.range n, (m - ↑k) ∧ ¬ Even n := by
  refine ⟨-1, 1, ?_, ?_, ?_⟩
  · norm_num [Set.mem_Ico]
  · norm_num
  · norm_num
