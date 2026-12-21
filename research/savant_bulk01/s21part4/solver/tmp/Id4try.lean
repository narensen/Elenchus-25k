import Mathlib
open MeasureTheory
open scoped ENNReal

noncomputable def myμ : Measure ℕ := Measure.sum (fun n : ℕ => (2:ENNReal)⁻¹ ^ (n+1) • Measure.dirac n)

def myF (n : ℕ) : ℕ → ℝ := fun k => if k = n then (2:ℝ)^(n+1) else 0

example : IsFiniteMeasure myμ := by
  constructor
  rw [myμ, Measure.sum_apply _ MeasurableSet.univ]
  simp only [Measure.smul_apply, Measure.dirac_apply_of_mem (Set.mem_univ _), smul_eq_mul, mul_one]
  rw [ENNReal.tsum_geometric_add_one]
  have : (2:ENNReal)⁻¹ * (1 - (2:ENNReal)⁻¹)⁻¹ = 1 := by
    rw [show (1 - (2:ENNReal)⁻¹) = (2:ENNReal)⁻¹ by norm_num]
    rw [inv_inv]
    exact ENNReal.inv_mul_cancel (by norm_num) (by norm_num)
  rw [this]
  exact ENNReal.one_lt_top

example (n : ℕ) : ∫ k, myF n k ∂myμ = 1 := by
  have hint := integral_sum_dirac (c := fun n : ℕ => (2:ENNReal)⁻¹ ^ (n+1))
    (x := fun n : ℕ => n) (f := myF n) (fun i => by simp)
  rw [myμ, hint]
  rw [tsum_eq_single n]
  · simp [myF, ENNReal.toReal_pow]
  · intro i hi
    simp [myF, hi]

example : ∀ᶠ n in Filter.atTop, AEStronglyMeasurable (myF n) myμ := by
  apply Filter.Eventually.of_forall
  intro n
  exact (measurable_of_countable (myF n)).aestronglyMeasurable

example (k : ℕ) : Filter.Tendsto (fun n => myF n k) Filter.atTop (nhds 0) := by
  have hev : (fun n => myF n k) =ᶠ[Filter.atTop] (fun _ => (0:ℝ)) := by
    change ∀ᶠ n in Filter.atTop, myF n k = 0
    rw [Filter.eventually_atTop]
    exact ⟨k+1, fun n hn => by
      have hkn : ¬ k = n := by omega
      simp [myF, hkn]⟩
  exact Filter.Tendsto.congr' hev.symm tendsto_const_nhds
