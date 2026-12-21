import Mathlib

universe u v

open CategoryTheory Limits

namespace SavantID5

abbrev InjEndo : Type := { f : ℕ → ℕ // Function.Injective f }

-- One-object category whose endomorphisms are the injective endomaps of ℕ.
instance : Category.{v, u} PUnit where
  Hom := fun _ _ => ULift.{v} InjEndo
  id := fun _ => ⟨⟨id, fun _ _ h => h⟩⟩
  comp := fun f g => ⟨⟨f.down.1 ∘ g.down.1, f.down.2.comp g.down.2⟩⟩
  id_comp := fun f => rfl
  comp_id := fun f => rfl
  assoc := fun f g k => rfl

-- Two morphisms with a common section are equal, and equal morphisms have an
-- obvious coequalizer (the identity), so reflexive coequalizers exist.
instance : HasReflexiveCoequalizers PUnit where
  has_coeq := by
    intro A B f g _
    obtain ⟨s, hs1, hs2⟩ := IsReflexivePair.common_section f g
    have h1 : f.down.1 ∘ s.down.1 = id :=
      congrArg (fun k : PUnit.unit ⟶ PUnit.unit => k.down.1) hs1
    have h2 : g.down.1 ∘ s.down.1 = id :=
      congrArg (fun k : PUnit.unit ⟶ PUnit.unit => k.down.1) hs2
    have h1' : ∀ y, f.down.1 (s.down.1 y) = y := fun y => congrFun h1 y
    have h2' : ∀ y, g.down.1 (s.down.1 y) = y := fun y => congrFun h2 y
    have hfg : f = g := by
      have hfun : f.down.1 = g.down.1 := by
        funext x
        have hx2 : s.down.1 (g.down.1 x) = x := g.down.2 (h2' (g.down.1 x))
        calc f.down.1 x = f.down.1 (s.down.1 (g.down.1 x)) := by rw [hx2]
          _ = g.down.1 x := h1' (g.down.1 x)
      exact ULift.ext _ _ (Subtype.ext hfun)
    subst hfg
    exact ⟨⟨Cofork.ofπ (𝟙 B) rfl,
      Cofork.IsColimit.mk _ (fun s => s.π)
        (fun s j => by
          cases j with
          | zero => exact (s.app_zero_eq_comp_π_left).symm
          | one => exact Category.id_comp _)
        (fun s m hm => by simpa using hm WalkingParallelPair.one)⟩⟩

theorem claim : ¬ (∀ (C : Type u) [inst : Category.{v, u} C] [HasReflexiveCoequalizers C] {A B : C}
  {f g : A ⟶ B} (r : B ⟶ A),
  CategoryTheory.CategoryStruct.comp r g = CategoryTheory.CategoryStruct.id B → CategoryTheory.Limits.HasCoequalizer f g) := by
  intro H
  have hH := H (C := PUnit) (A := PUnit.unit) (B := PUnit.unit)
    (f := (⟨⟨Nat.succ, Nat.succ_injective⟩⟩ : PUnit.unit ⟶ PUnit.unit))
    (g := (⟨⟨id, fun _ _ h => h⟩⟩ : PUnit.unit ⟶ PUnit.unit))
    (r := (⟨⟨id, fun _ _ h => h⟩⟩ : PUnit.unit ⟶ PUnit.unit)) rfl
  haveI := hH
  have hc := coequalizer.condition
    (f := (⟨⟨Nat.succ, Nat.succ_injective⟩⟩ : PUnit.unit ⟶ PUnit.unit))
    (g := (⟨⟨id, fun _ _ h => h⟩⟩ : PUnit.unit ⟶ PUnit.unit))
  have hc' := congrArg (fun k : PUnit.unit ⟶ PUnit.unit => k.down.1) hc
  have hc0 : coequalizer.π (⟨⟨Nat.succ, Nat.succ_injective⟩⟩ : PUnit.unit ⟶ PUnit.unit)
      (⟨⟨id, fun _ _ h => h⟩⟩ : PUnit.unit ⟶ PUnit.unit) 1 =
      coequalizer.π (⟨⟨Nat.succ, Nat.succ_injective⟩⟩ : PUnit.unit ⟶ PUnit.unit)
      (⟨⟨id, fun _ _ h => h⟩⟩ : PUnit.unit ⟶ PUnit.unit) 0 := by
    have := congrFun hc' 0
    simpa using this
  exact Nat.one_ne_zero (coequalizer.π (⟨⟨Nat.succ, Nat.succ_injective⟩⟩ : PUnit.unit ⟶ PUnit.unit)
    (⟨⟨id, fun _ _ h => h⟩⟩ : PUnit.unit ⟶ PUnit.unit)).down.2 hc0)

theorem joint : ∃ (A B : PUnit) (f g : A ⟶ B) (r : B ⟶ A),
    r ≫ g = 𝟙 B ∧ ¬ HasCoequalizer f g ∧ ¬ (r ≫ f = 𝟙 B) := by
  refine ⟨PUnit.unit, PUnit.unit,
    (⟨⟨Nat.succ, Nat.succ_injective⟩⟩ : PUnit.unit ⟶ PUnit.unit),
    (⟨⟨id, fun _ _ h => h⟩⟩ : PUnit.unit ⟶ PUnit.unit),
    (⟨⟨id, fun _ _ h => h⟩⟩ : PUnit.unit ⟶ PUnit.unit), rfl, ?_, ?_⟩
  · intro h
    haveI := h
    have hc := coequalizer.condition
      (f := (⟨⟨Nat.succ, Nat.succ_injective⟩⟩ : PUnit.unit ⟶ PUnit.unit))
      (g := (⟨⟨id, fun _ _ h => h⟩⟩ : PUnit.unit ⟶ PUnit.unit))
    have hc' := congrArg (fun k : PUnit.unit ⟶ PUnit.unit => k.down.1) hc
    have hc0 : coequalizer.π (⟨⟨Nat.succ, Nat.succ_injective⟩⟩ : PUnit.unit ⟶ PUnit.unit)
        (⟨⟨id, fun _ _ h => h⟩⟩ : PUnit.unit ⟶ PUnit.unit) 1 =
        coequalizer.π (⟨⟨Nat.succ, Nat.succ_injective⟩⟩ : PUnit.unit ⟶ PUnit.unit)
        (⟨⟨id, fun _ _ h => h⟩⟩ : PUnit.unit ⟶ PUnit.unit) 0 := by
      have := congrFun hc' 0
      simpa using this
    exact Nat.one_ne_zero (coequalizer.π (⟨⟨Nat.succ, Nat.succ_injective⟩⟩ : PUnit.unit ⟶ PUnit.unit)
      (⟨⟨id, fun _ _ h => h⟩⟩ : PUnit.unit ⟶ PUnit.unit)).down.2 hc0)
  · intro h
    have h1 := congrArg (fun k : PUnit.unit ⟶ PUnit.unit => k.down.1) h
    have := congrFun h1 0
    simp at this

end SavantID5
