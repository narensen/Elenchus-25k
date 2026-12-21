import Mathlib

universe u v w

open CategoryTheory

namespace S91

structure Obj : Type v

instance catObj : Category.{w, v} Obj where
  Hom _ _ := ULift.{w} ℕ
  id _ := ULift.up 1
  comp f g := f * g
  id_comp f := one_mul f
  comp_id f := mul_one f
  assoc f g h := mul_assoc f g h

instance monStruct : MonoidalCategoryStruct Obj where
  tensorObj _ _ := ⟨⟩
  whiskerLeft _ _ _ f := f
  whiskerRight f _ := f
  tensorUnit := ⟨⟩
  associator _ _ _ := Iso.refl _
  leftUnitor _ := Iso.refl _
  rightUnitor _ := Iso.refl _

instance : MonoidalCategory Obj := by
  letI : Category.{w, v} Obj := catObj
  letI : MonoidalCategoryStruct Obj := monStruct
  refine MonoidalCategory.ofTensorHom ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_
  · intro X₁ X₂
    let a : ULift.{w} ℕ := 1
    change (a * a : ULift.{w} ℕ) = a
    simp [a]
  · intro X Y₁ Y₂ f
    let a : ULift.{w} ℕ := 1
    let b : ULift.{w} ℕ := f
    change (a * b : ULift.{w} ℕ) = b
    simp [a, b]
  · intro X₁ X₂ f Y
    let a : ULift.{w} ℕ := f
    let b : ULift.{w} ℕ := 1
    change (a * b : ULift.{w} ℕ) = a
    simp [a, b]
  · intro X₁ Y₁ Z₁ X₂ Y₂ Z₂ f₁ f₂ g₁ g₂
    let a : ULift.{w} ℕ := f₁
    let b : ULift.{w} ℕ := f₂
    let c : ULift.{w} ℕ := g₁
    let d : ULift.{w} ℕ := g₂
    change ((a * b) * (c * d) : ULift.{w} ℕ) = ((a * c) * (b * d))
    apply ULift.ext
    ring
  · intro X₁ X₂ X₃ Y₁ Y₂ Y₃ f₁ f₂ f₃
    let a : ULift.{w} ℕ := f₁
    let b : ULift.{w} ℕ := f₂
    let c : ULift.{w} ℕ := f₃
    change (((a * b) * c) * 1 : ULift.{w} ℕ) = (1 * (a * (b * c)))
    ring
  · intro X Y f
    let a : ULift.{w} ℕ := f
    let b : ULift.{w} ℕ := 1
    change ((b * a) * b : ULift.{w} ℕ) = (b * a)
    simp [a, b]
  · intro X Y f
    let a : ULift.{w} ℕ := f
    let b : ULift.{w} ℕ := 1
    change ((a * b) * b : ULift.{w} ℕ) = (b * a)
    simp [a, b]
  · intro W X Y Z
    let a : ULift.{w} ℕ := 1
    change (((a * a) * a) * a : ULift.{w} ℕ) = (a * a)
    simp [a]
  · intro X Y
    let a : ULift.{w} ℕ := 1
    change (a * a : ULift.{w} ℕ) = a
    simp [a]

end S91

open S91

theorem claim : ¬ (∀ {B : Type u} [CategoryTheory.Bicategory B] {c d : B} {l₁ l₂ : c ⟶ d} {r₁ r₂ : d ⟶ c}
    (adj₁ : CategoryTheory.Bicategory.Adjunction l₁ r₁) (adj₂ : CategoryTheory.Bicategory.Adjunction l₂ r₂) {α : l₂ ⟶ l₁} {β : l₁ ⟶ l₂},
    CategoryTheory.Bicategory.conjugateEquiv adj₁ adj₂ α ≫
      CategoryTheory.Bicategory.conjugateEquiv adj₂ adj₁ β = 𝟙 _) := by
  intro h
  let F : ULift.{u} Unit → CategoryTheory.MonoidalSingleObj Obj := fun _ => CategoryTheory.MonoidalSingleObj.star Obj
  let B := CategoryTheory.Bicategory.InducedBicategory (CategoryTheory.MonoidalSingleObj Obj) F
  let c : B := ULift.up ⟨⟩
  let adj : CategoryTheory.Bicategory.Adjunction (𝟙 c : c ⟶ c) (𝟙 c) := CategoryTheory.Bicategory.Adjunction.id c
  let zero : (𝟙 c : c ⟶ c) ⟶ 𝟙 c :=
    CategoryTheory.Bicategory.InducedBicategory.mkHom₂ (f := 𝟙 (F c)) (g := 𝟙 (F c)) (ULift.up (0 : ℕ))
  have hcomm := h (c := c) (d := c) (l₁ := 𝟙 c) (r₁ := 𝟙 c) (l₂ := 𝟙 c) (r₂ := 𝟙 c)
    (adj₁ := adj) (adj₂ := adj) (α := zero) (β := zero)
  rw [CategoryTheory.Bicategory.conjugateEquiv_comp] at hcomm
  have h1 : zero ≫ zero = 𝟙 _ :=
    (CategoryTheory.Bicategory.conjugateEquiv adj adj).injective (by rw [hcomm, CategoryTheory.Bicategory.conjugateEquiv_id])
  have h2 := congrArg CategoryTheory.Bicategory.InducedBicategory.Hom₂.hom h1
  set_option pp.all true in
  trace_state
  exact absurd h2 (by intro h3; exact Nat.zero_ne_one (ULift.down_injective h3))

theorem joint : ∃ (B : Type u) (_ : CategoryTheory.Bicategory B) (c d : B) (l₁ l₂ : c ⟶ d) (r₁ r₂ : d ⟶ c)
    (adj₁ : CategoryTheory.Bicategory.Adjunction l₁ r₁) (adj₂ : CategoryTheory.Bicategory.Adjunction l₂ r₂) (α : l₂ ⟶ l₁) (β : l₁ ⟶ l₂),
    (CategoryTheory.Bicategory.conjugateEquiv adj₁ adj₂ α ≫
      CategoryTheory.Bicategory.conjugateEquiv adj₂ adj₁ β ≠ 𝟙 _) ∧ β ≫ α ≠ 𝟙 _ := by
  let F : ULift.{u} Unit → CategoryTheory.MonoidalSingleObj Obj := fun _ => CategoryTheory.MonoidalSingleObj.star Obj
  let B := CategoryTheory.Bicategory.InducedBicategory (CategoryTheory.MonoidalSingleObj Obj) F
  let c : B := ULift.up ⟨⟩
  let adj : CategoryTheory.Bicategory.Adjunction (𝟙 c : c ⟶ c) (𝟙 c) := CategoryTheory.Bicategory.Adjunction.id c
  let zero : (𝟙 c : c ⟶ c) ⟶ 𝟙 c :=
    CategoryTheory.Bicategory.InducedBicategory.mkHom₂ (f := 𝟙 (F c)) (g := 𝟙 (F c)) (ULift.up (0 : ℕ))
  refine ⟨B, inferInstance, c, c, 𝟙 c, 𝟙 c, 𝟙 c, 𝟙 c, adj, adj, zero, zero, ?_, ?_⟩
  · intro hc
    rw [CategoryTheory.Bicategory.conjugateEquiv_comp] at hc
    have h1 : zero ≫ zero = 𝟙 _ :=
      (CategoryTheory.Bicategory.conjugateEquiv adj adj).injective (by rw [hc, CategoryTheory.Bicategory.conjugateEquiv_id])
    have h2 := congrArg CategoryTheory.Bicategory.InducedBicategory.Hom₂.hom h1
    exact absurd h2 (by
      simp only [CategoryTheory.Bicategory.InducedBicategory.Hom.category_comp_hom,
        CategoryTheory.Bicategory.InducedBicategory.Hom.category_id_hom]
      intro h3
      have h4 := ULift.down_injective h3
      exact Nat.zero_ne_one h4)
  · intro hc
    have h2 := congrArg CategoryTheory.Bicategory.InducedBicategory.Hom₂.hom hc
    exact absurd h2 (by
      simp only [CategoryTheory.Bicategory.InducedBicategory.Hom.category_comp_hom,
        CategoryTheory.Bicategory.InducedBicategory.Hom.category_id_hom]
      intro h3
      have h4 := ULift.down_injective h3
      exact Nat.zero_ne_one h4)
