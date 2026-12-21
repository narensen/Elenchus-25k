import Mathlib

open CategoryTheory Limits

universe u v

namespace ShortComplexCounterexample

inductive Obj : Type u where
  | T
  | Z

abbrev F : Obj.{u} → ModuleCat.{0} ℚ
  | .T => ModuleCat.of ℚ ℚ
  | .Z => ModuleCat.of ℚ PUnit

instance : Category.{v, u} Obj.{u} where
  Hom X Y := ULift.{v} (F X ⟶ F Y)
  id X := ULift.up (𝟙 (F X))
  comp f g := ULift.up (f.down ≫ g.down)
  id_comp := by intro X Y f; apply ULift.ext; simp
  comp_id := by intro X Y f; apply ULift.ext; simp
  assoc := by intro W X Y Z f g h; apply ULift.ext; simp [Category.assoc]

instance (X Y : Obj.{u}) : Zero (X ⟶ Y) := ⟨ULift.up 0⟩

instance : HasZeroMorphisms Obj.{u} where
  zero X Y := inferInstance
  comp_zero := by
    intro X Y f Z
    apply ULift.ext
    change f.down ≫ (0 : F Y ⟶ F Z) = 0
    simp
  zero_comp := by
    intro X Y Z f
    apply ULift.ext
    change (0 : F X ⟶ F Y) ≫ f.down = 0
    simp

abbrev t : Obj.{u} := .T

abbrev z : Obj.{u} := .Z

theorem subsingleton_hom_to_z (X : Obj.{u}) : Subsingleton (X ⟶ (z : Obj.{u})) := by
  constructor
  intro f g
  apply ULift.ext
  ext x

theorem subsingleton_moduleHom_to_zero (X : Obj.{u}) :
    Subsingleton (F X ⟶ F (z : Obj.{u})) := by
  constructor
  intro f g
  ext x

theorem counterexample :
    (¬ (∀ {C : Type u} [Category.{v, u} C] [HasZeroMorphisms C]
      {S₁ S₂ : ShortComplex C} (φ : S₁ ⟶ S₂), Mono φ.τ₃ →
        ∀ [S₁.HasLeftHomology] [S₂.HasLeftHomology],
          IsIso (ShortComplex.cyclesMap φ))) ∧
    (∃ (A B : ShortComplex.{v, u} Obj.{u}) (ψ : A ⟶ B) (hA : A.HasLeftHomology)
      (hB : B.HasLeftHomology),
      Mono ψ.τ₃ ∧ ¬ IsIso ψ.τ₂ ∧
        ¬ IsIso (@ShortComplex.cyclesMap Obj.{u} _ _ A B hA hB ψ)) := by
  let A : ShortComplex.{v, u} Obj.{u} :=
    ShortComplex.mk (0 : (t : Obj.{u}) ⟶ (t : Obj.{u})) (0 : (t : Obj.{u}) ⟶ (z : Obj.{u}))
      (by simp)
  let B : ShortComplex.{v, u} Obj.{u} :=
    ShortComplex.mk (0 : (z : Obj.{u}) ⟶ (z : Obj.{u})) (0 : (z : Obj.{u}) ⟶ (z : Obj.{u}))
      (by simp)
  let ψ : A ⟶ B :=
    ShortComplex.homMk (S₁ := A) (S₂ := B) (0 : A.X₁ ⟶ B.X₁) (0 : A.X₂ ⟶ B.X₂)
      (0 : A.X₃ ⟶ B.X₃) (by simp only [zero_comp, comp_zero]) (by simp only [zero_comp, comp_zero])
  have hA : A.HasLeftHomology :=
    ShortComplex.HasLeftHomology.of_zeros (t : Obj.{u}) (t : Obj.{u}) (z : Obj.{u})
  have hB : B.HasLeftHomology :=
    ShortComplex.HasLeftHomology.of_zeros (z : Obj.{u}) (z : Obj.{u}) (z : Obj.{u})
  have hmono : Mono ψ.τ₃ := by
    constructor
    intro W g₁ g₂ _
    haveI : Subsingleton (W ⟶ A.X₃) := subsingleton_hom_to_z W
    exact Subsingleton.elim _ _
  have hψ2 : ¬ IsIso ψ.τ₂ := by
    intro hiso
    have hid := IsIso.hom_inv_id (ψ.τ₂)
    haveI : Subsingleton (F A.X₂ ⟶ F B.X₂) := subsingleton_moduleHom_to_zero A.X₂
    have h0 : (ψ.τ₂).down = (0 : F A.X₂ ⟶ F B.X₂) := Subsingleton.elim _ _
    have hzero : ψ.τ₂ ≫ inv (ψ.τ₂) = 0 := by
      apply ULift.ext
      change (ψ.τ₂).down ≫ (inv (ψ.τ₂)).down = 0
      rw [h0]
      simp
    rw [hzero] at hid
    have h1 : (𝟙 A.X₂ : A.X₂ ⟶ A.X₂) = ULift.up (𝟙 (F A.X₂)) := rfl
    rw [h1] at hid
    have h2 : (0 : F A.X₂ ⟶ F A.X₂) = 𝟙 (F A.X₂) := by
      have := congrArg ULift.down hid
      simpa using this
    have h3 : (𝟙 (F A.X₂) : F A.X₂ ⟶ F A.X₂) =
        ModuleCat.ofHom (LinearMap.id : ↥(F A.X₂) →ₗ[ℚ] ↥(F A.X₂)) := rfl
    rw [h3] at h2
    have h4 := congrArg (fun f : F A.X₂ ⟶ F A.X₂ => f.hom (1 : ℚ)) h2
    have h5 : (ModuleCat.ofHom (LinearMap.id : ↥(F A.X₂) →ₗ[ℚ] ↥(F A.X₂))).hom (1 : ℚ) = 1 :=
      rfl
    rw [h5] at h4
    exact zero_ne_one h4
  have hcyc : ¬ IsIso (ShortComplex.cyclesMap ψ) := by
    intro hiso
    let h₁ : A.LeftHomologyData := ShortComplex.LeftHomologyData.ofZeros A rfl rfl
    let h₂ : B.LeftHomologyData := ShortComplex.LeftHomologyData.ofZeros B rfl rfl
    let γ : ShortComplex.LeftHomologyMapData ψ h₁ h₂ :=
      ShortComplex.LeftHomologyMapData.ofZeros ψ rfl rfl rfl rfl
    have hcm : ShortComplex.cyclesMap ψ = h₁.cyclesIso.hom ≫ γ.φK ≫ h₂.cyclesIso.inv :=
      ShortComplex.LeftHomologyMapData.cyclesMap_eq γ
    have hiso' : IsIso (h₁.cyclesIso.hom ≫ γ.φK ≫ h₂.cyclesIso.inv) := hcm ▸ hiso
    have hisoK : IsIso γ.φK := by
      have h2 : IsIso (γ.φK ≫ h₂.cyclesIso.inv) :=
        IsIso.of_isIso_comp_left h₁.cyclesIso.hom (γ.φK ≫ h₂.cyclesIso.inv)
      exact IsIso.of_isIso_comp_right γ.φK h₂.cyclesIso.inv
    exact hψ2 hisoK
  refine ⟨?_, A, B, ψ, hA, hB, hmono, hψ2, ?_⟩
  · intro h
    haveI := hA
    haveI := hB
    exact hcyc (h ψ hmono)
  · haveI := hA
    haveI := hB
    exact hcyc

end ShortComplexCounterexample

open ShortComplexCounterexample in
theorem claim :
    ¬ (∀ {C : Type u} [inst : Category.{v, u} C] [inst_1 : HasZeroMorphisms C]
      {S₁ S₂ : ShortComplex C} (φ : S₁ ⟶ S₂), Mono φ.τ₃ →
        ∀ [S₁.HasLeftHomology] [S₂.HasLeftHomology], IsIso (ShortComplex.cyclesMap φ)) :=
  counterexample.1

open ShortComplexCounterexample in
theorem joint :
    ∃ (A B : ShortComplex.{v, u} Obj.{u}) (ψ : A ⟶ B) (hA : A.HasLeftHomology)
      (hB : B.HasLeftHomology),
      Mono ψ.τ₃ ∧ ¬ IsIso ψ.τ₂ ∧
        ¬ IsIso (@ShortComplex.cyclesMap Obj.{u} _ _ A B hA hB ψ) :=
  counterexample.2

#print axioms claim
#print axioms joint
