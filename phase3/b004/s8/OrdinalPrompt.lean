import Mathlib
universe u
def promptCheck : Prop := ∀ {a b c : Ordinal.{u}}, b + a = a → Order.IsSuccLimit c → (a + b) * c = a * c
universe  u_4

theorem claim : ∀ {a b c : Ordinal.{u_4}}, b + a = a → Order.IsSuccLimit c → (a + b) * c = a * c := by
  intro a b c ba l
  exact Ordinal.add_mul_of_isSuccLimit ba l

example : promptCheck := claim
