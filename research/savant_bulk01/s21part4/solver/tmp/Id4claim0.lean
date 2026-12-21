import Mathlib
open MeasureTheory
open scoped ENNReal

noncomputable def myμ : Measure ℕ := Measure.sum (fun n : ℕ => (2:ENNReal)⁻¹ ^ (n+1) • Measure.dirac n)

def myF (n : ℕ) : ℕ → ℝ := fun k => if k = n then (2:ℝ)^(n+1) else 0

lemma myμ_finite : IsFiniteMeasure myμ := by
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

lemma myF_integral (n : ℕ) : ∫ k, myF n k ∂myμ = 1 := by
  have hint := integral_sum_dirac (c := fun n : ℕ => (2:ENNReal)⁻¹ ^ (n+1))
    (x := fun n : ℕ => n) (f := myF n) (fun i => by simp)
  rw [myμ, hint]
  rw [tsum_eq_single n]
  · simp [myF, ENNReal.toReal_pow]
  · intro i hi
    simp [myF, hi]

lemma myF_aestrong (n : ℕ) : AEStronglyMeasurable (myF n) myμ :=
  (measurable_of_countable (myF n)).aestronglyMeasurable


lemma myμ_singleton (n : ℕ) : myμ {n} ≠ 0 := by
  rw [myμ, Measure.sum_apply _ (measurableSet_singleton n)]
  simp only [Measure.smul_apply, Measure.dirac_apply, Set.indicator, Pi.one_apply, smul_eq_mul]
  rw [tsum_eq_single n]
  · simp only [Set.mem_singleton_iff, ite_true, mul_one]
    exact ENNReal.pow_ne_zero (by norm_num) _
  · intro i hi
    simp [hi]

lemma myF_tendsto (k : ℕ) : Filter.Tendsto (fun n => myF n k) Filter.atTop (nhds 0) := by
  have hev : (fun n => myF n k) =ᶠ[Filter.atTop] (fun _ => (0:ℝ)) := by
    change ∀ᶠ n in Filter.atTop, myF n k = 0
    rw [Filter.eventually_atTop]
    exact ⟨k+1, fun n hn => by
      have hkn : ¬ k = n := by omega
      simp [myF, hkn]⟩
  exact Filter.Tendsto.congr' hev.symm tendsto_const_nhds

theorem claim : ¬ (∀ {α : Type} {G : Type} [inst : NormedAddCommGroup G] [inst_1 : NormedSpace ℝ G]
    {m : MeasurableSpace α} {μ : Measure α} {ι : Type} {l : Filter ι} [l.IsCountablyGenerated]
    {F : ι → α → G} [MeasureTheory.IsFiniteMeasure μ] {f : α → G},
    (∀ᶠ (n : ι) in l, MeasureTheory.AEStronglyMeasurable (F n) μ) →
      (∀ᵐ (ω : α) ∂μ, Filter.Tendsto (fun n => F n ω) l (nhds (f ω))) →
        Filter.Tendsto (fun n => ∫ (ω : α), F n ω ∂μ) l (nhds (∫ (ω : α), f ω ∂μ))) := by
  intro h
  haveI : IsFiniteMeasure myμ := myμ_finite
  have hmain := h (α := ℕ) (G := ℝ) (μ := myμ) (ι := ℕ) (l := Filter.atTop)
    (F := myF) (f := fun _ => (0:ℝ))
    (Filter.Eventually.of_forall myF_aestrong)
    (Filter.Eventually.of_forall myF_tendsto)
  have hfint : (∫ k, (fun _ => (0:ℝ)) k ∂myμ) = 0 := by simp
  rw [hfint] at hmain
  have hconst : Filter.Tendsto (fun _ : ℕ => (1:ℝ)) Filter.atTop (nhds 0) := by
    simpa [myF_integral] using hmain
  exact one_ne_zero (tendsto_const_nhds_iff.mp hconst)

theorem joint : ∃ (α G : Type) (mα : MeasurableSpace α) (instG : NormedAddCommGroup G)
    (instG' : NormedSpace ℝ G) (μ : Measure α) (ι : Type) (l : Filter ι)
    (_ : l.IsCountablyGenerated) (F : ι → α → G) (_ : IsFiniteMeasure μ) (f : α → G),
    (∀ᶠ n in l, AEStronglyMeasurable (F n) μ) ∧
    (∀ᵐ ω ∂μ, Filter.Tendsto (fun n => F n ω) l (nhds (f ω))) ∧
    ¬ Filter.Tendsto (fun n => ∫ ω, F n ω ∂μ) l (nhds (∫ ω, f ω ∂μ)) ∧
    ¬ (∃ C : ℝ, ∀ᶠ n in l, ∀ᵐ ω ∂μ, ‖F n ω‖ ≤ C) := by
  haveI : IsFiniteMeasure myμ := myμ_finite
  refine ⟨ℕ, ℝ, ⊤, inferInstance, inferInstance, myμ, ℕ, Filter.atTop, inferInstance, myF, myμ_finite, fun _ => 0, ?_, ?_, ?_, ?_⟩
  · exact Filter.Eventually.of_forall myF_aestrong
  · exact Filter.Eventually.of_forall myF_tendsto
  · intro hc
    have hfint : (∫ k, (fun _ => (0:ℝ)) k ∂myμ) = 0 := by simp
    rw [hfint] at hc
    have hconst : Filter.Tendsto (fun _ : ℕ => (1:ℝ)) Filter.atTop (nhds 0) := by
      simpa [myF_integral] using hc
    exact one_ne_zero (tendsto_const_nhds_iff.mp hconst)
  · rintro ⟨C, hC⟩
    obtain ⟨N, hN⟩ := Filter.eventually_atTop.mp hC
    obtain ⟨n0, hn0⟩ := exists_nat_gt (max C 0)
    let n := max N n0
    have hnN : N ≤ n := le_max_left _ _
    have hnC : C < (n : ℝ) := by
      have h1 : max C 0 < (n0 : ℝ) := hn0
      have h2 : (n0 : ℝ) ≤ (n : ℝ) := by exact_mod_cast le_max_right N n0
      have h3 : C ≤ max C 0 := le_max_left _ _
      linarith
    have hpow : C < (2:ℝ)^(n+1) := by
      have hlt : (n : ℝ) < (2:ℝ)^n := by exact_mod_cast Nat.lt_two_pow_self (n := n)
      have hle : (2:ℝ)^n ≤ (2:ℝ)^(n+1) := by
        rw [pow_succ]
        nlinarith [pow_pos (by norm_num : (0:ℝ)<2) n]
      linarith
    have hae := hN n hnN
    have hval : (2:ℝ)^(n+1) ≤ C := by
      by_contra hcon
      push_neg at hcon
      have hPn : ¬ ((fun ω => ‖myF n ω‖) n ≤ C) := by
        simpa [myF, abs_of_pos (pow_pos (by norm_num : (0:ℝ)<2) _)] using hcon
      have hsub : {n} ⊆ {a | ¬ ((fun ω => ‖myF n ω‖) a ≤ C)} := by
        intro a ha
        simp only [Set.mem_singleton_iff] at ha
        simpa [ha] using hPn
      have hzero : myμ {a | ¬ ((fun ω => ‖myF n ω‖) a ≤ C)} = 0 := ae_iff.mp hae
      have hpos := myμ_singleton n
      have : myμ {n} = 0 := le_antisymm (by rw [← hzero]; exact measure_mono hsub) (by simp)
      exact hpos this
    linarith
