import Mathlib

universe u

theorem claim : ¬ (∀ {α : Type u} {s : Stream'.Seq α} {p : α → Prop},
    (∀ x ∈ s, p x) → ∀ {n : ℕ} {x : α}, p x) := by
  intro h
  have h1 := h (α := ULift.{u, 0} ℕ) (s := (Stream'.Seq.nil : Stream'.Seq (ULift.{u, 0} ℕ)))
    (p := fun x => x = ULift.up 0) (n := 0) (x := ULift.up 1) (by simp)
  exact absurd h1 (by simp)

theorem joint : ∃ (s : Stream'.Seq ℕ) (p : ℕ → Prop) (n : ℕ) (x : ℕ),
    (∀ y ∈ s, p y) ∧ ¬ p x ∧ x ∉ s.take n := by
  refine ⟨Stream'.Seq.nil, fun y => y = 0, 0, 1, ?_, ?_, ?_⟩
  · simp
  · norm_num
  · simp

#print axioms claim
#print axioms joint
