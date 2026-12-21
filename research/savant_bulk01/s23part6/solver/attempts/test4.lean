import Mathlib

universe u

-- ===== ID 3 =====
theorem claim3 : ¬ (∀ {α : Type u} [Semiring α] (I : Ideal α) (x y : α),
    y * x = 1 → I = ⊤) := by
  intro h
  have h' := h (α := ULift.{u} ℤ) (I := ⊥) (x := 1) (y := 1) (by simp)
  have hne : (⊥ : Ideal (ULift.{u} ℤ)) ≠ ⊤ := by
    rw [Ideal.ne_top_iff_one]
    simp
  exact hne h'

theorem joint3 : ∃ (α : Type u) (_ : Semiring α) (I : Ideal α) (x y : α),
    y * x = 1 ∧ I ≠ ⊤ ∧ x ∉ I := by
  refine ⟨ULift.{u} ℤ, inferInstance, ⊥, 1, 1, by simp, ?_, ?_⟩
  · rw [Ideal.ne_top_iff_one]; simp
  · simp

-- ===== ID 4 =====
theorem claim4 : ¬ (∀ {α : Type u} [DecidableEq α] {m : Multiset α} {v : α}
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

theorem joint4 : ∃ (α : Type u) (_ : DecidableEq α) (m : Multiset α) (v : α)
    (x : (v ::ₘ m).ToType),
    x.fst = v ∧ Multiset.consEquiv x ≠ none ∧ ¬ x.2 = m.count v := by
  refine ⟨ULift.{u} ℤ, inferInstance, {ULift.up 1}, ULift.up 1, ⟨ULift.up 1, ⟨0, by simp⟩⟩,
    rfl, ?_, ?_⟩
  · simp [Multiset.consEquiv]
  · simp

-- ===== ID 5 =====
lemma sign_ulift (z : ULift.{u} ℤ) : SignType.sign z = SignType.sign z.down := by
  cases z with
  | up a =>
    rw [sign_apply, sign_apply]
    have h1 : (0 : ULift.{u} ℤ) < ULift.up a ↔ (0 : ℤ) < a := by
      simpa using (ULift.down_lt (a := (0 : ULift.{u} ℤ)) (b := ULift.up a)).symm
    have h2 : ULift.up a < (0 : ULift.{u} ℤ) ↔ a < 0 := by
      simpa using (ULift.down_lt (a := ULift.up a) (b := (0 : ULift.{u} ℤ))).symm
    simp only [h1, h2]

theorem claim5 : ¬ (∀ {α : Type u} [Zero α] [LinearOrder α] {a b : α} (as : List α),
    b ≠ 0 → (a :: b :: as).signVariations =
      (b :: as).signVariations + (if SignType.sign a = SignType.sign b then 0 else 1)) := by
  intro h
  have hb : (ULift.up (1:ℤ) : ULift.{u} ℤ) ≠ 0 := one_ne_zero
  have h1 := h (α := ULift.{u} ℤ) (a := ULift.up 0) (b := ULift.up 1) [] hb
  have hL : List.signVariations ([ULift.up (0:ℤ), ULift.up (1:ℤ)] : List (ULift.{u} ℤ)) = 0 := by
    rw [show (ULift.up (0:ℤ) : ULift.{u} ℤ) = 0 from rfl, List.signVariations_zero_cons]
    simp
  have hR : List.signVariations ([ULift.up (1:ℤ)] : List (ULift.{u} ℤ)) = 0 := by simp
  have hs : (SignType.sign (ULift.up (0:ℤ)) : SignType) ≠ SignType.sign (ULift.up (1:ℤ)) := by
    rw [sign_ulift, sign_ulift]
    norm_num
  rw [hL, hR, ite_eq_right hs] at h1
  exact Nat.zero_ne_one h1

theorem joint5 : ∃ (α : Type u) (_ : Zero α) (_ : LinearOrder α) (a b : α) (as : List α),
    b ≠ 0 ∧ (a :: b :: as).signVariations ≠
      (b :: as).signVariations + (if SignType.sign a = SignType.sign b then 0 else 1) ∧
    ¬ a ≠ 0 := by
  refine ⟨ULift.{u} ℤ, inferInstance, inferInstance, ULift.up 0, ULift.up 1, [], ?_, ?_, ?_⟩
  · exact one_ne_zero
  · rw [show (ULift.up (0:ℤ) : ULift.{u} ℤ) = 0 from rfl, List.signVariations_zero_cons,
        sign_ulift, sign_ulift]
    norm_num
  · intro h
    exact h rfl
