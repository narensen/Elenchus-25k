import Mathlib
open CategoryTheory Limits HomologicalComplex

universe u_1 v_1

theorem joint :
    ∃ (C : Type u_1) (_ : Category.{v_1, u_1} C) (_ : Abelian C)
      (K L : CochainComplex C ℤ) (f : K ⟶ L)
      (α : CochainComplex.HomComplex.Cochain K L (-1)) (n m : ℤ),
      n + 1 = m ∧ HomologicalComplex.ExactAt K m ∧ CategoryTheory.Injective (L.X m) ∧
        ¬ (∃ h : K.X (n + 2) ⟶ L.X (n + 1),
          (CochainComplex.HomComplex.δ (-1) 0
            (α + CochainComplex.HomComplex.Cochain.single h (-1))).EqUpTo
              (CochainComplex.HomComplex.Cochain.ofHom f) m) ∧
        ¬ (CochainComplex.HomComplex.δ (-1) 0 α).EqUpTo
              (CochainComplex.HomComplex.Cochain.ofHom f) n := by
  classical
  let D0 := FGModuleRepr.{0} ℚ
  let F0 : D0 → FGModuleCat.{0} ℚ := fun x => FGModuleCat.of ℚ x
  letI : Preadditive D0 := Preadditive.inducedCategory (C := FGModuleCat.{0} ℚ) (F := F0)
  letI : HasFiniteProducts D0 :=
    ⟨fun n => CategoryTheory.Adjunction.hasLimitsOfShape_of_equivalence (J := Discrete (Fin n))
      (E := FGModuleRepr.embed.{0,0} (R := ℚ))⟩
  letI : Abelian D0 := abelianOfEquivalence (FGModuleRepr.embed.{0,0} (R := ℚ))
  let C1 := AsSmall.{u_1} D0
  letI : Abelian C1 := AsSmall.abelian (C := D0)
  have hLoc : LocallySmall.{v_1} C1 := by
    refine ⟨fun X Y => ?_⟩
    change Small.{v_1} (ULift.{u_1} (ULift.down X ⟶ ULift.down Y))
    infer_instance
  letI : LocallySmall.{v_1} C1 := hLoc
  let C2 := ShrinkHoms C1
  letI : Abelian C2 := ShrinkHoms.abelian (C := C1)
  let K0 : D0 := FGModuleRepr.ofFinite ℚ (M := ℚ)
  let K1 : C1 := AsSmall.up.obj K0
  let X : C2 := ShrinkHoms.toShrinkHoms K1
  have hne : (𝟙 X : X ⟶ X) ≠ 0 := by
    intro h
    let F1 := ShrinkHoms.inverse C1
    have h1 : (𝟙 (F1.obj X) : F1.obj X ⟶ F1.obj X) = 0 := by
      have := congrArg (fun f : X ⟶ X => F1.map f) h
      simpa using this
    change (𝟙 K1 : K1 ⟶ K1) = 0 at h1
    let F2 := AsSmall.down (C := D0)
    have h2 : (𝟙 (F2.obj K1) : F2.obj K1 ⟶ F2.obj K1) = 0 := by
      have := congrArg (fun f : K1 ⟶ K1 => F2.map f) h1
      simpa using this
    change (𝟙 K0 : K0 ⟶ K0) = 0 at h2
    let F3 := inducedFunctor F0
    have h3 : (𝟙 (F3.obj K0) : F3.obj K0 ⟶ F3.obj K0) = 0 := by
      have := congrArg (fun f : K0 ⟶ K0 => F3.map f) h2
      have hmap0 : F3.map (0 : K0 ⟶ K0) = 0 := Functor.map_zero F3 K0 K0
      simpa [hmap0] using this
    let e := FGModuleRepr.ofFiniteEquiv ℚ ℚ
    let x : (FGModuleRepr.ofFinite ℚ (M := ℚ)).repr := e.symm (1 : ℚ)
    have hlin := congrArg (fun f : F3.obj K0 ⟶ F3.obj K0 => f.hom.hom) h3
    have hv := LinearMap.congr_fun hlin x
    simp [FGModuleCat.hom_hom_id] at hv
    have hx : e x = 1 := e.apply_symm_apply 1
    rw [hv, map_zero] at hx
    norm_num at hx
  let K : CochainComplex C2 ℤ := (HomologicalComplex.single C2 (ComplexShape.up ℤ) 0).obj X
  have hX0 : K.X 0 = X := HomologicalComplex.single_obj_X_self (ComplexShape.up ℤ) 0 X
  have hid : (𝟙 (K.X 0) : K.X 0 ⟶ K.X 0) ≠ 0 := by
    rw [hX0]
    exact hne
  have hpq0 : (0 : ℤ) + 0 = 0 := add_zero 0
  refine ⟨C2, inferInstance, inferInstance, K, K, 𝟙 K, 0, 0, 1, by norm_num, ?_, ?_, ?_, ?_⟩
  · exact HomologicalComplex.ExactAt.of_isZero
      (HomologicalComplex.isZero_single_obj_X (ComplexShape.up ℤ) 0 X 1 (by norm_num))
  · exact (HomologicalComplex.isZero_single_obj_X (ComplexShape.up ℤ) 0 X 1 (by norm_num)).injective
  · rintro ⟨h, hh⟩
    have h00 := hh 0 0 hpq0 (by norm_num : (0 : ℤ) ≤ 1)
    have hL : (CochainComplex.HomComplex.δ (-1) 0
        (0 + CochainComplex.HomComplex.Cochain.single h (-1))).v 0 0 hpq0 = 0 := by
      rw [zero_add, CochainComplex.HomComplex.Cochain.δ_single h (-1) 0 (by norm_num) 1 2
        (by norm_num) (by norm_num)]
      have h1 : (CochainComplex.HomComplex.Cochain.single (h ≫ K.d (0 + 1) 2) 0).v 0 0 hpq0 = 0 :=
        CochainComplex.HomComplex.Cochain.single_v_eq_zero _ _ _ _ _
          (by norm_num : (0 : ℤ) ≠ 2)
      have h2 : (CochainComplex.HomComplex.Cochain.single (K.d 1 (0 + 2) ≫ h) 0).v 0 0 hpq0 = 0 :=
        CochainComplex.HomComplex.Cochain.single_v_eq_zero _ _ _ _ _
          (by norm_num : (0 : ℤ) ≠ 1)
      rw [CochainComplex.HomComplex.Cochain.add_v, Int.negOnePow_zero, one_smul, h1, h2, add_zero]
    have hR : (CochainComplex.HomComplex.Cochain.ofHom (𝟙 K)).v 0 0 hpq0 = 𝟙 (K.X 0) := by
      rw [CochainComplex.HomComplex.Cochain.ofHom_v]
      rfl
    rw [hL, hR] at h00
    exact hid h00.symm
  · intro hh
    have h00 := hh 0 0 hpq0 (by norm_num : (0 : ℤ) ≤ 0)
    have hL : (CochainComplex.HomComplex.δ (-1) 0
        (0 : CochainComplex.HomComplex.Cochain K K (-1))).v 0 0 hpq0 = 0 := by simp
    have hR : (CochainComplex.HomComplex.Cochain.ofHom (𝟙 K)).v 0 0 hpq0 = 𝟙 (K.X 0) := by
      rw [CochainComplex.HomComplex.Cochain.ofHom_v]
      rfl
    rw [hL, hR] at h00
    exact hid h00.symm

theorem claim : ¬ (∀ {C : Type u_1} [inst : CategoryTheory.Category.{v_1, u_1} C]
    [inst_1 : CategoryTheory.Abelian C]
  {K L : CochainComplex C ℤ} (f : K ⟶ L) (α : CochainComplex.HomComplex.Cochain K L (-1)) (n m : ℤ),
  n + 1 = m →
    HomologicalComplex.ExactAt K m →
      ∀ [CategoryTheory.Injective (L.X m)],
        ∃ (h : K.X (n + 2) ⟶ L.X (n + 1)),
          (CochainComplex.HomComplex.δ (-1) 0 (α + CochainComplex.HomComplex.Cochain.single h (-1))).EqUpTo
            (CochainComplex.HomComplex.Cochain.ofHom f) m) := by
  intro H
  obtain ⟨C, cat, ab, K, L, f, α, n, m, hnm, hK, hinj, hconcl, -⟩ := joint
  letI : Category.{v_1, u_1} C := cat
  letI : Abelian C := ab
  exact hconcl (H f α n m hnm hK)
