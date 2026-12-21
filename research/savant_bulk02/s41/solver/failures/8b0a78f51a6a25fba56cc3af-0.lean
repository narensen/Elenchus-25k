import Mathlib
open AddChar

private lemma isPrim3 : IsPrimitiveRoot (2 : ZMod 7) 3 := by
  rw [IsPrimitiveRoot.iff_orderOf]
  haveI : Fact (Nat.Prime 3) := ⟨by norm_num⟩
  exact orderOf_eq_prime (by decide) (by decide)

/-- Concrete Type-0 counterexample: the identity fails for n = 3, A = ZMod 3,
R = ZMod 7, ζ = 2, 𝓟 = ⊥, x = 2, and ζ - 1 = 1 ∉ ⊥. -/
example :
    ¬ ((Ideal.Quotient.mk (⊥ : Ideal (ZMod 7))) ((AddChar.traceChar (ZMod 3) isPrim3) (2 : ZMod 3)) =
      1 + ((Algebra.trace (ZMod 3) (ZMod 3)) (2 : ZMod 3)).val •
        (Ideal.Quotient.mk (⊥ : Ideal (ZMod 7))) ((2 : ZMod 7) - 1)) := by
  intro heq
  have hq := congrArg (RingEquiv.quotientBot (ZMod 7)) heq
  simp only [map_add, map_one, map_nsmul, map_sub, RingEquiv.quotientBot_mk] at hq
  simp [AddChar.traceChar_apply] at hq
  exact absurd hq (by decide)
