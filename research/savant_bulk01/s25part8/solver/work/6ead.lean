import Mathlib

open MvPolynomial

universe u v w t

theorem claim : ∀ {R : Type u} {S : Type v} {ι : Type w} {σ : Type t} [CommRing R] [CommRing S]
    [Algebra R S] (P : Algebra.PreSubmersivePresentation R S ι σ) [Finite σ],
    Submodule.span S (Set.range fun j i =>
      (MvPolynomial.aeval P.val) ((MvPolynomial.pderiv (P.map i)) (P.relation j))) = ⊤ →
    IsUnit P.jacobian := by
  intro R S ι σ _ _ _ P _ hsp
  classical
  haveI : Fintype σ := Fintype.ofFinite σ
  rw [P.isUnit_jacobian_iff_aevalDifferential_bijective]
  apply OrzechProperty.bijective_of_surjective_endomorphism
  rw [← LinearMap.range_eq_top]
  have hle : Submodule.span S (Set.range fun j i =>
      (MvPolynomial.aeval P.val) ((MvPolynomial.pderiv (P.map i)) (P.relation j))) ≤
      P.aevalDifferential.range := by
    apply Submodule.span_le.mpr
    rintro _ ⟨j, rfl⟩
    refine ⟨Pi.single j 1, ?_⟩
    funext i
    rw [← LinearMap.toMatrix'_apply P.aevalDifferential i j,
      P.aevalDifferential_toMatrix'_eq_mapMatrix_jacobiMatrix]
    simp [Algebra.PreSubmersivePresentation.jacobiMatrix_apply]
  rw [hsp] at hle
  exact top_le_iff.mp hle
