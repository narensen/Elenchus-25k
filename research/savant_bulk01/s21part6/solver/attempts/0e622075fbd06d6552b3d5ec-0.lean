-- GENUINE FAILED ATTEMPT for 0e622075fbd06d6552b3d5ec-0 (UNSOLVED).
-- One-object preadditive category with object universe u and endomorphism ring ULift.{v} ℤ.
-- All examples up to the nullHomotopicMap computation check; the final application of the
-- target statement fails on the index universe (ι must be ULift.{u_1} ℕ for the transport).

import Mathlib
open CategoryTheory Limits

universe u v

/-- A one-object category whose endomorphism ring is `ULift.{v} ℤ`, living in
object universe `u`. -/
inductive OneObj : Type u where
  | star

namespace OneObj

instance : Category.{v, u} OneObj where
  Hom _ _ := ULift.{v} ℤ
  id _ := ULift.up 1
  comp f g := ULift.up (g.down * f.down)
  id_comp f := by apply ULift.ext; simp
  comp_id f := by apply ULift.ext; simp
  assoc f g h := by apply ULift.ext; simp [mul_assoc]

instance : Preadditive OneObj where
  homGroup _ _ := ULift.addCommGroup
  add_comp _ _ _ f f' g := by
    apply ULift.ext
    change g.down * (f.down + f'.down) = g.down * f.down + g.down * f'.down
    ring
  comp_add _ _ _ f g g' := by
    apply ULift.ext
    change (g.down + g'.down) * f.down = g.down * f.down + g'.down * f.down
    ring

@[simp] lemma comp_eq (f g : star ⟶ star) : f ≫ g = ULift.up (g.down * f.down) := rfl
@[simp] lemma id_eq : 𝟙 (star : OneObj) = ULift.up (1 : ℤ) := rfl

end OneObj

open OneObj

noncomputable def Cex : ChainComplex OneObj ℕ :=
  ChainComplex.of (fun _ => OneObj.star) (fun n => if n = 0 then ULift.up (1 : ℤ) else 0) (by
    intro n
    rcases n with _ | n
    · simp
    · simp)

noncomputable def homEx : ∀ i j, Cex.X i ⟶ Cex.X j :=
  fun i j => if i = 0 ∧ j = 1 then ULift.up (1 : ℤ) else 0

example : Cex.d 1 0 = ULift.up (1 : ℤ) := by
  have h := ChainComplex.of_d (X := fun _ => OneObj.star)
    (d := fun n => if n = 0 then ULift.up (1 : ℤ) else 0) 0
  simpa [Cex] using h

example : homEx 0 1 = ULift.up (1 : ℤ) := by
  simp [homEx]

example : homEx 1 2 = 0 := by simp [homEx]

example : (Homotopy.nullHomotopicMap homEx).f 1 = ULift.up (1 : ℤ) := by
  rw [Homotopy.nullHomotopicMap_f (k₂ := 2) (k₁ := 1) (k₀ := 0)
    (r₂₁ := by simp) (r₁₀ := by simp)]
  have hd10 : Cex.d 1 0 = ULift.up (1 : ℤ) := by
    have h := ChainComplex.of_d (X := fun _ => OneObj.star)
      (d := fun n => if n = 0 then ULift.up (1 : ℤ) else 0) 0
    simpa [Cex] using h
  have hh01 : homEx 0 1 = ULift.up (1 : ℤ) := by simp [homEx]
  have hh12 : homEx 1 2 = 0 := by simp [homEx]
  rw [hd10, hh01, hh12]
  simp

theorem claim5 : ¬ (∀ {ι : Type*} {V : Type u} [Category.{v, u} V] [Preadditive V]
    {c : ComplexShape ι} {C D : HomologicalComplex V c} {k₁ k₀ : ι}, c.Rel k₁ k₀ →
    ∀ (hom : (i j : ι) → C.X i ⟶ D.X j),
      (Homotopy.nullHomotopicMap hom).f k₀ = hom k₀ k₁ ≫ D.d k₁ k₀) := by
  intro h
  have hh := h (V := OneObj) (C := Cex) (D := Cex)
    (k₁ := 2) (k₀ := 1) (by show (ComplexShape.down ℕ).Rel 2 1; decide) homEx
  have hd10 : Cex.d 1 0 = ULift.up (1 : ℤ) := by
    have h := ChainComplex.of_d (X := fun _ => OneObj.star)
      (d := fun n => if n = 0 then ULift.up (1 : ℤ) else 0) 0
    simpa [Cex] using h
  have hh01 : homEx 0 1 = ULift.up (1 : ℤ) := by simp [homEx]
  have hh12 : homEx 1 2 = 0 := by simp [homEx]
  have hleft : (Homotopy.nullHomotopicMap homEx).f 1 = ULift.up (1 : ℤ) := by
    rw [Homotopy.nullHomotopicMap_f (k₂ := 2) (k₁ := 1) (k₀ := 0)
      (r₂₁ := by simp) (r₁₀ := by simp)]
    rw [hd10, hh01, hh12]
    simp
  have hright : homEx 1 2 ≫ Cex.d 2 1 = 0 := by
    rw [hh12]
    simp
  rw [hleft, hright] at hh
  have h1 := congrArg (fun f => f.down) hh
  exact one_ne_zero h1
