import Mathlib

open CategoryTheory CategoryTheory.Limits

noncomputable section

theorem base :
    ¬ IsIso (ShortComplex.homologyMap (C := ModuleCat ℚ)
      (ShortComplex.homMk (0 : ModuleCat.of ℚ ℚ ⟶ ModuleCat.of ℚ ℚ) (𝟙 _)
        (𝟙 (ModuleCat.of ℚ ℚ)) (by simp) (by simp) :
      ShortComplex.mk (0 : ModuleCat.of ℚ ℚ ⟶ ModuleCat.of ℚ ℚ)
          (0 : ModuleCat.of ℚ ℚ ⟶ ModuleCat.of ℚ ℚ) (zero := zero_comp) ⟶
      ShortComplex.mk (𝟙 (ModuleCat.of ℚ ℚ))
          (0 : ModuleCat.of ℚ ℚ ⟶ ModuleCat.of ℚ ℚ) (zero := id_comp))) := by
  let X : ModuleCat ℚ := ModuleCat.of ℚ ℚ
  let S₁ : ShortComplex (ModuleCat ℚ) := ShortComplex.mk (0 : X ⟶ X) (0 : X ⟶ X)
  let S₂ : ShortComplex (ModuleCat ℚ) := ShortComplex.mk (𝟙 X) (0 : X ⟶ X)
  let φ : S₁ ⟶ S₂ := ShortComplex.homMk 0 (𝟙 X) (𝟙 X) (by simp [S₁, S₂]) (by simp [S₁, S₂])
  change ¬ IsIso (ShortComplex.homologyMap φ)
  have hS₂ : S₂.Exact :=
    (ShortComplex.exact_iff_epi S₂ (by rfl : S₂.g = 0)).mpr (by infer_instance)
  have hS₁ : ¬ S₁.Exact := by
    intro h
    rw [ShortComplex.exact_iff_mono S₁ (by rfl : S₁.f = 0)] at h
    have h1 : (𝟙 X) = 0 := (cancel_mono (0 : X ⟶ X)).mp (by simp)
    have hne : (𝟙 X) ≠ 0 := by
      intro h0
      have := congrArg (fun f : X ⟶ X => (ModuleCat.Hom.hom f) 1) h0
      simp at this
    exact hne h1
  intro hiso
  haveI : ShortComplex.QuasiIso φ := (ShortComplex.quasiIso_iff φ).mpr hiso
  have heq := ShortComplex.QuasiIso.exact_iff φ
  exact hS₁ (heq.mpr hS₂)
