import Mathlib

open Polynomial

universe u_1

theorem claim : ¬ (∀ {R : Type u_1} [inst : CommRing R] {a b : R} {q : Polynomial R},
    (Polynomial.aeval (QuadraticAlgebra.omega : QuadraticAlgebra R a b)) q = 0 → q = 0) := by
  intro h
  let RR := ULift.{u_1} ℤ
  let aa : RR := ULift.up 1
  let bb : RR := ULift.up 1
  let qq : Polynomial RR := X ^ 2 - C bb * X - C aa
  have hq : (Polynomial.aeval (QuadraticAlgebra.omega : QuadraticAlgebra RR aa bb)) qq = 0 := by
    simp [qq, aa, bb, map_sub, map_mul, map_pow, aeval_X, aeval_C,
      QuadraticAlgebra.omega_pow_two_eq_add, Algebra.smul_def]
  have hne : qq ≠ 0 := by
    intro h0
    have h1 := congrArg (fun p : Polynomial RR => p.coeff 2) h0
    simp [qq] at h1
  exact hne (h (a := aa) (b := bb) hq)

theorem joint : ∃ (R : Type u_1) (_ : CommRing R) (a b : R) (q : Polynomial R),
    (Polynomial.aeval (QuadraticAlgebra.omega : QuadraticAlgebra R a b)) q = 0 ∧ q ≠ 0 ∧
    ¬ q.natDegree ≤ 1 := by
  let RR := ULift.{u_1} ℤ
  let aa : RR := ULift.up 1
  let bb : RR := ULift.up 1
  let qq : Polynomial RR := X ^ 2 - C bb * X - C aa
  have hq : (Polynomial.aeval (QuadraticAlgebra.omega : QuadraticAlgebra RR aa bb)) qq = 0 := by
    simp [qq, aa, bb, map_sub, map_mul, map_pow, aeval_X, aeval_C,
      QuadraticAlgebra.omega_pow_two_eq_add, Algebra.smul_def]
  have hne : qq ≠ 0 := by
    intro h0
    have h1 := congrArg (fun p : Polynomial RR => p.coeff 2) h0
    simp [qq] at h1
  have hc2 : qq.coeff 2 = 1 := by
    simp [qq]
  have hdeg : qq.natDegree = 2 := by
    apply natDegree_eq_of_le_of_coeff_ne_zero
    · change (X ^ 2 - C bb * X - C aa : Polynomial RR).natDegree ≤ 2
      compute_degree
    · rw [hc2]
      norm_num
  exact ⟨RR, inferInstance, aa, bb, qq, hq, hne, by rw [hdeg]; norm_num⟩
