import Mathlib

universe u_1

theorem claim : ¬ (∀ {α : Type u_1} [inst : DecidableEq α] {l : List α} (hl : l ≠ []) (d : α),
    l.nextOr (l.getLast hl) d = d) := by
  intro h
  have h1 := h (α := ULift.{u_1, 0} ℕ)
    (l := [ULift.up 1, ULift.up 2, ULift.up 1]) (by simp) (ULift.up 0)
  simp [List.nextOr] at h1
  have h2 : (2 : ℕ) = 0 := ULift.up_inj.mp h1
  norm_num at h2

theorem joint : ∃ (l : List ℕ) (hl : l ≠ []) (d : ℕ),
    l.nextOr (l.getLast hl) d ≠ d ∧ l.getLast hl ∈ l.dropLast := by
  refine ⟨[1, 2, 1], by simp, 0, ?_, ?_⟩
  · simp [List.nextOr]
  · simp

#print axioms claim
#print axioms joint
