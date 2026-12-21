import Mathlib

theorem claim : ¬ (∀ {a₁ a₂ : ℕ} (b : ℕ), Nat.pair a₁ b < Nat.pair a₂ b) := by
  intro h
  have := h (a₁ := 0) (a₂ := 0) 0
  simp at this

theorem joint : ∃ (a₁ a₂ : ℕ) (b : ℕ), ¬ (Nat.pair a₁ b < Nat.pair a₂ b) ∧ ¬ (a₁ < a₂) := by
  refine ⟨0, 0, 0, ?_, ?_⟩ <;> simp

open Lean Meta
run_meta do
  let src ← getConstInfo (Name.anonymous |>.str "Nat" |>.str "pair_lt_pair_left")
  let actual ← getConstInfo `claim
  forallTelescope src.type fun xs body => do
    let keep ← xs.filterM fun x => do
      return (← x.fvarId!.getUserName).toString != "h"
    unless keep.size + 1 == xs.size do throwError "missing premise"
    let expected ← mkForallFVars keep body
    unless ← isDefEq actual.type (mkNot expected) do throwError "target mismatch"
#print axioms claim
#print axioms joint
