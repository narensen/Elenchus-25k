import Mathlib
set_option maxHeartbeats 1000000

open Polynomial

universe u_1 u_2

abbrev R' : Type u_1 := ULift.{u_1, 0} ℚ
abbrev B' : Type 0 := Polynomial ℚ
abbrev A' : Type u_2 := ULift.{u_2, 0} B'

attribute [local instance] ULift.algebra'

theorem not_fg_adjoin :
    ¬ (Algebra.adjoin R' ({ULift.up (Polynomial.X : B')} : Set A')).toSubmodule.FG := by
  intro hN
  let x : A' := ULift.up (Polynomial.X : B')
  obtain ⟨S, hS⟩ := hN
  have hb : LinearIndependent ℚ (fun n : ℕ => (Polynomial.X : B') ^ n) := by
    have h := (basisMonomials ℚ).linearIndependent
    simpa [Polynomial.coe_basisMonomials, Polynomial.X_pow_eq_monomial] using h
  have hliB : LinearIndependent R' (fun n : ℕ => (Polynomial.X : B') ^ n) := by
    rw [linearIndependent_iff'] at hb ⊢
    intro s g hg
    exact fun i hi => ULift.ext (hb s (fun j => (g j).down) (by simpa using hg) i hi)
  have hdown : ∀ n : ℕ, (ULift.moduleEquiv : A' ≃ₗ[R'] B') (x ^ n) = (Polynomial.X : B') ^ n := by
    intro n
    have h := (ULift.ringEquiv : A' ≃+* B').map_pow x n
    simpa [x] using h
  have hspan : Set.range (fun n : ℕ => (Polynomial.X : B') ^ n) ≤
      Submodule.span R' ((ULift.moduleEquiv : A' ≃ₗ[R'] B') '' (↑S : Set A')) := by
    rintro _ ⟨n, rfl⟩
    have hx : x ^ n ∈ Submodule.span R' (↑S : Set A') := by
      rw [hS]
      exact Subalgebra.pow_mem (Algebra.adjoin R' ({x} : Set A'))
        (Algebra.subset_adjoin (Set.mem_singleton x)) n
    have hmem : (ULift.moduleEquiv : A' ≃ₗ[R'] B') (x ^ n) ∈
        Submodule.map (ULift.moduleEquiv : A' ≃ₗ[R'] B').toLinearMap
          (Submodule.span R' (↑S : Set A')) :=
      Submodule.mem_map.mpr ⟨x ^ n, hx, rfl⟩
    rw [Submodule.map_span, hdown n] at hmem
    exact hmem
  haveI : Finite ((ULift.moduleEquiv : A' ≃ₗ[R'] B') '' (↑S : Set A')) :=
    S.finite_toSet.image _
  exact (inferInstance : Infinite ℕ).not_finite (hliB.finite_of_le_span_finite
    (fun n : ℕ => (Polynomial.X : B') ^ n) _ hspan)

theorem claim : ¬ (∀ {R : Type u_1} {A : Type u_2} [CommRing R] [CommRing A] [Algebra R A]
    {s : Set A}, s.Finite → (Algebra.adjoin R s).toSubmodule.FG) := by
  intro h
  haveI i1 : CommRing R' := inferInstance
  haveI i2 : CommRing A' := inferInstance
  haveI i3 : Algebra R' A' := ULift.algebra
  exact not_fg_adjoin (h (R := R') (A := A')
    (s := {ULift.up (Polynomial.X : B')}) (Set.finite_singleton _))

theorem joint : ∃ (R : Type u_1) (A : Type u_2) (_ : CommRing R) (_ : CommRing A)
    (_ : Algebra R A) (s : Set A), s.Finite ∧ ¬ (Algebra.adjoin R s).toSubmodule.FG ∧
    ¬ (∀ x ∈ s, IsIntegral R x) := by
  let x : A' := ULift.up (Polynomial.X : B')
  haveI i1 : CommRing R' := inferInstance
  haveI i2 : CommRing A' := inferInstance
  haveI i3 : Algebra R' A' := ULift.algebra
  refine ⟨R', A', i1, i2, i3, {x}, Set.finite_singleton x, not_fg_adjoin, ?_⟩
  intro his
  have hx : IsIntegral R' x := his x (Set.mem_singleton x)
  exact not_fg_adjoin (Module.Finite.iff_fg.mp (Algebra.finite_adjoin_simple_of_isIntegral hx))
