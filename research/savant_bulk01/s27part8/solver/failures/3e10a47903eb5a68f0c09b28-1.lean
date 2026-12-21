import Mathlib
universe u_1 u_2 u_4
open Module.End

noncomputable instance : NormedDivisionRing (ULift.{u_1} ℝ) where
  __ := ULift.divisionRing
  __ := ULift.normedRing (α := ℝ)
  norm_mul := fun a b => by
    simp only [ULift.norm_def]
    exact norm_mul a.down b.down

noncomputable instance : NormedField (ULift.{u_1} ℝ) where
  __ := ULift.field
  __ := ULift.normedRing (α := ℝ)
  norm_mul := fun a b => by
    simp only [ULift.norm_def]
    exact norm_mul a.down b.down

noncomputable instance : DenselyNormedField (ULift.{u_1} ℝ) where
  __ := (inferInstance : NormedField (ULift.{u_1} ℝ))
  lt_norm_lt := fun x y hx hxy =>
    ⟨ULift.up ((x + y) / 2), by
      have h1 : ‖((x + y) / 2 : ℝ)‖ = (x + y) / 2 := Real.norm_of_nonneg (by linarith)
      constructor
      · rw [ULift.norm_def, h1]; linarith
      · rw [ULift.norm_def, h1]; linarith⟩

noncomputable instance : RCLike (ULift.{u_1} ℝ) where
  __ := (inferInstance : DenselyNormedField (ULift.{u_1} ℝ))
  __ := ULift.instStarRing
  __ := instNormedAlgebraULift ℝ ℝ
  __ := ULift.instCompleteSpace
  re := { toFun := fun z => z.down, map_zero' := rfl, map_add' := fun a b => rfl }
  im := 0
  I := 0
  I_re_ax := rfl
  I_mul_I_ax := Or.inl rfl
  re_add_im_ax := by
    intro z
    cases z with | up r =>
      rw [ULift.algebraMap_eq]
      simp
  ofReal_re_ax := by intro r; simp
  ofReal_im_ax := by intro r; simp
  mul_re_ax := by intro z w; simp
  mul_im_ax := by intro z w; simp
  conj_re_ax := by intro z; simp
  conj_im_ax := by intro z; simp
  conj_I_ax := by simp
  norm_sq_eq_def_ax := by
    intro z
    rw [ULift.norm_def, Real.norm_eq_abs, sq_abs, pow_two]
    simp
  mul_im_I_ax := by intro z; simp
  toPartialOrder := inferInstance
  le_iff_re_im := by intro z w; simp
  toDecidableEq := inferInstance

abbrev E₀ : Type u_1 := EuclideanSpace (ULift.{u_1} ℝ) (Fin 2)
abbrev E : Type u_2 := ULift.{u_2} E₀

noncomputable instance : NormedAddCommGroup E := ULift.normedAddCommGroup
instance : Module (ULift.{u_1} ℝ) E := ULift.module

noncomputable instance : InnerProductSpace (ULift.{u_1} ℝ) E where
  inner x y := inner _ x.down y.down
  norm_sq_eq_re_inner x := by
    have h := InnerProductSpace.norm_sq_eq_re_inner (𝕜 := ULift.{u_1} ℝ) x.down
    rw [ULift.norm_def]
    exact h
  conj_inner_symm x y := by
    have h := InnerProductSpace.conj_inner_symm (𝕜 := ULift.{u_1} ℝ) x.down y.down
    simpa [E, E₀] using h
  add_left x y z := by
    have h := InnerProductSpace.add_left (𝕜 := ULift.{u_1} ℝ) x.down y.down z.down
    simpa [E, E₀] using h
  smul_left x y r := by
    cases r with | up r0 =>
      simpa [E, E₀, ULift.algebraMap_eq] using InnerProductSpace.smul_left (𝕜 := ULift.{u_1} ℝ) x.down y.down r0

noncomputable def S0 : E₀ →ₗ[ULift.{u_1} ℝ] E₀ := Matrix.toEuclideanLin !![1, 0; 0, -1]
noncomputable def S1 : E₀ →ₗ[ULift.{u_1} ℝ] E₀ := Matrix.toEuclideanLin !![0, 1; 1, 0]

#check @Matrix.isSymmetric_toEuclideanLin_iff
lemma hS0 : S0.IsSymmetric := Matrix.isSymmetric_toEuclideanLin_iff.mpr (by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [Matrix.conjTranspose_apply])

lemma hS1 : S1.IsSymmetric := Matrix.isSymmetric_toEuclideanLin_iff.mpr (by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [Matrix.conjTranspose_apply])
