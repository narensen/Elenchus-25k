import Mathlib

universe v
theorem claim : ¬ (∀ {α : Type (v+1)} {c : Cardinal.{v}}, Small.{v} α) := by
  intro h
  exact not_small_type (h (α := Type v) (c := 0))

open Lean Meta
run_meta do
  let src ← getConstInfo (Name.anonymous |>.str "Cardinal" |>.str "small_of_lift_mk_le_lift")
  logInfo m!"src universeParams: {toString src.levelParams}"
  logInfo m!"src.type: {src.type}"
  let actual ← getConstInfo `claim
  logInfo m!"actual.type: {actual.type}"
  forallTelescope src.type fun xs body => do
    let keep ← xs.filterM fun x => do
      return (← x.fvarId!.getUserName).toString != "hα"
    unless keep.size + 1 == xs.size do throwError "missing premise"
    let expected ← mkForallFVars keep body
    logInfo m!"expected: {expected}"
    unless ← isDefEq actual.type (mkNot expected) do throwError "target mismatch"
