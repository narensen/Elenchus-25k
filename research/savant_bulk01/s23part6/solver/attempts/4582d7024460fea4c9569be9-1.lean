import Mathlib

universe u

theorem claim : ¬ (∀ {α : Type u} [DecidableEq α] {m : Multiset α} {v : α}
    (x : (v ::ₘ m).ToType), x.fst = v → Multiset.consEquiv x = none) := by
  intro h
  let m : Multiset (ULift.{u} ℤ) := {ULift.up 1}
  let v : ULift.{u} ℤ := ULift.up 1
  let x : (v ::ₘ m).ToType := ⟨v, ⟨0, by simp [m, v]⟩⟩
  have hx : x.fst = v := rfl
  have h1 := h (m := m) (v := v) x hx
  have h2 : Multiset.consEquiv x ≠ none := by
    simp [Multiset.consEquiv, x, m, v]
  exact h2 h1

theorem joint : ∃ (α : Type u) (_ : DecidableEq α) (m : Multiset α) (v : α)
    (x : (v ::ₘ m).ToType),
    x.fst = v ∧ Multiset.consEquiv x ≠ none ∧ ¬ x.2 = m.count v := by
  refine ⟨ULift.{u} ℤ, inferInstance, {ULift.up 1}, ULift.up 1, ⟨ULift.up 1, ⟨0, by simp⟩⟩,
    rfl, ?_, ?_⟩
  · simp [Multiset.consEquiv]
  · simp
