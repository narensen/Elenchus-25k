import Mathlib

universe u v w

namespace S91

abbrev Obj : Type v := ULift.{v} PUnit

instance : Category.{w, v} Obj where
  Hom _ _ := ULift.{w} ℕ
  id _ := ULift.up 1
  comp f g := f * g
  id_comp f := one_mul f
  comp_id f := mul_one f
  assoc f g h := mul_assoc f g h

instance : MonoidalCategoryStruct Obj where
  tensorObj _ _ := ⟨⟩
  whiskerLeft _ _ _ f := f
  whiskerRight f _ := f
  tensorUnit := ⟨⟩
  associator _ _ _ := Iso.refl _
  leftUnitor _ := Iso.refl _
  rightUnitor _ := Iso.refl _

instance : MonoidalCategory Obj :=
  MonoidalCategory.ofTensorHom
    (id_tensorHom_id := by intros; apply ULift.ext; simp [MonoidalCategoryStruct.tensorHom])
    (id_tensorHom := by intros; apply ULift.ext; simp [MonoidalCategoryStruct.tensorHom])
    (tensorHom_id := by intros; apply ULift.ext; simp [MonoidalCategoryStruct.tensorHom])
    (tensorHom_comp_tensorHom := by
      intros; apply ULift.ext; simp [MonoidalCategoryStruct.tensorHom, mul_assoc, mul_comm, mul_left_comm])
    (associator_naturality := by intros; apply ULift.ext; simp [MonoidalCategoryStruct.tensorHom])
    (leftUnitor_naturality := by intros; apply ULift.ext; simp [MonoidalCategoryStruct.tensorHom])
    (rightUnitor_naturality := by intros; apply ULift.ext; simp [MonoidalCategoryStruct.tensorHom])
    (pentagon := by intros; apply ULift.ext; simp [MonoidalCategoryStruct.tensorHom])
    (triangle := by intros; apply ULift.ext; simp [MonoidalCategoryStruct.tensorHom])

instance : Strict Obj where
  associator_eqToIso _ _ _ := rfl
  leftUnitor_eqToIso _ := rfl
  rightUnitor_eqToIso _ := rfl

end S91
