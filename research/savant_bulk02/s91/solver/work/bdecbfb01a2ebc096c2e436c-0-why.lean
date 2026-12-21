import Mathlib

-- The mutated statement is FALSE at u = v+1 (so it is not provable):
example : ¬ (∀ {α : Type (v+1)} {c : Cardinal.{v}}, Small.{v} α) := by
  intro h
  exact not_small_type (h (α := Type v) (c := 0))

-- When u <= v every α : Type u already lives in Type v (cumulativity), so
-- Small.{v} α holds by `small_self`; the statement is TRUE there.  Lean cannot
-- express a hypothesis `u <= v` on universe levels, and the replay keeps the
-- source's rigid universe parameters u v, so ¬(∀ ...) cannot be proved uniformly.
