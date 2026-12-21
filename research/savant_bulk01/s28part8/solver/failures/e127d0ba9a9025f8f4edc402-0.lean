import Mathlib

/-!
Partial attempt at `research/savant_bulk01/s28part8` item `e127d0ba9a9025f8f4edc402-0`:
`depth_eq_depth_of_support_eq` with `smul_lt : I • (⊤ : Submodule R M) < ⊤` deleted.

The first reduction is elementary: the only way `smul_lt` can fail is `I • ⊤ = ⊤`.
The remaining argument would need to show that then both depths are `⊤`:
`Supp M` is disjoint from `V(I)` by Nakayama, so every `Ext N M i` localizes to zero
at every prime (its support lies in `Supp N ∩ Supp M = ∅`).  Mathlib has no ready-made
support/Ext localization lemma, so the proof was not completed within the item budget.
-/

universe u v

example {R : Type u} [CommRing R] (I : Ideal R) (M : ModuleCat.{v} R)
    (h : ¬ I • (⊤ : Submodule R M) < ⊤) : I • (⊤ : Submodule R M) = ⊤ := by
  rwa [lt_top_iff_ne_top, not_not] at h
