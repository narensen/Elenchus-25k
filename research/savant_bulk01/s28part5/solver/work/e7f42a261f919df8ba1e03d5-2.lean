import Mathlib
open Polynomial UniqueFactorizationMonoid EuclideanDomain

universe u_1

theorem claim : ∀ {k : Type u_1} [inst : Field k] [inst_1 : DecidableEq k] {a b c w : Polynomial k} {hw : w ≠ 0},
    w = a.wronskian b →
      a ≠ 0 →
        c ≠ 0 →
          EuclideanDomain.divRadical (a * b * c) ∣ w →
            c.natDegree + 1 ≤ (UniqueFactorizationMonoid.radical (a * b * c)).natDegree := by
  intro k inst inst_1 a b c w hw wab ha hc hdv
  have hb : b ≠ 0 := by
    rintro rfl
    rw [wab] at hw
    simp at hw
  have ab_nz := mul_ne_zero ha hb
  have abc_nz := mul_ne_zero ab_nz hc
  set abc_dr := divRadical (a * b * c)
  have abc_dr_ndeg_lt : abc_dr.natDegree < a.natDegree + b.natDegree := by
    calc
      abc_dr.natDegree ≤ w.natDegree := Polynomial.natDegree_le_of_dvd hdv hw
      _ < a.natDegree + b.natDegree := by rw [wab] at hw ⊢; exact natDegree_wronskian_lt_add hw
  set abc_r := radical (a * b * c)
  apply Nat.lt_of_add_lt_add_left
  calc
    a.natDegree + b.natDegree + c.natDegree = (a * b * c).natDegree := by
      rw [Polynomial.natDegree_mul ab_nz hc, Polynomial.natDegree_mul ha hb]
    _ = ((divRadical (a * b * c)) * (radical (a * b * c))).natDegree := by
      rw [mul_comm _ (radical _), radical_mul_divRadical]
    _ = abc_dr.natDegree + abc_r.natDegree := by
      rw [← Polynomial.natDegree_mul (divRadical_ne_zero abc_nz) radical_ne_zero]
    _ < a.natDegree + b.natDegree + abc_r.natDegree :=
      Nat.add_lt_add_right abc_dr_ndeg_lt _

