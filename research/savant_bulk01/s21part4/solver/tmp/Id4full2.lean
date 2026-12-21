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

lemma myF_tendsto (k : ℕ) : Filter.Tendsto (fun n => myF n k) Filter.atTop (nhds 0) := by
  have hev : (fun n => myF n k) =ᶠ[Filter.atTop] (fun _ => (0:ℝ)) := by
    change ∀ᶠ n in Filter.atTop, myF n k = 0
    rw [Filter.eventually_atTop]
    exact ⟨k+1, fun n hn => by
      have hkn : ¬ k = n := by omega
      simp [myF, hkn]⟩
  exact Filter.Tendsto.congr' hev.symm tendsto_const_nhds

universe u_1 u_3 u_4

theorem claim : ¬ (∀ {α : Type u_1} {G : Type u_3} [inst : NormedAddCommGroup G] [inst_1 : NormedSpace ℝ G]
    {m : MeasurableSpace α} {μ : Measure α} {ι : Type u_4} {l : Filter ι} [l.IsCountablyGenerated]
    {F : ι → α → G} [MeasureTheory.IsFiniteMeasure μ] {f : α → G},
    (∀ᶠ (n : ι) in l, MeasureTheory.AEStronglyMeasurable (F n) μ) →
      (∀ᵐ (ω : α) ∂μ, Filter.Tendsto (fun n => F n ω) l (nhds (f ω))) →
        Filter.Tendsto (fun n => ∫ (ω : α), F n ω ∂μ) l (nhds (∫ (ω : α), f ω ∂μ))) := by
  intro h
  haveI : IsFiniteMeasure myμ := myμ_finite
  let e : ULift.{u_1} ℕ ≃ ℕ := Equiv.ulift
  let μ' : Measure (ULift.{u_1} ℕ) := Measure.map e.symm myμ
  haveI : IsFiniteMeasure μ' := inferInstance
  let G := ULift.{u_3} ℝ
  let Lm : G →ₗ[ℝ] ℝ := (ULift.moduleEquiv (R := ℝ)).toLinearMap
  haveI hNAG : NormedAddCommGroup G :=
    NormedAddCommGroup.induced G ℝ Lm (fun a b h => ULift.ext h)
  letI : SeminormedAddCommGroup G := hNAG.toSeminormedAddCommGroup
  haveI hNS : NormedSpace ℝ G := NormedSpace.induced ℝ G ℝ Lm
  let F : ULift.{u_4} ℕ → ULift.{u_1} ℕ → G := fun i k => ULift.up (myF i.down k.down)
  let f : ULift.{u_1} ℕ → G := 0
  have hF : ∀ᶠ n in Filter.atTop, AEStronglyMeasurable (F n) μ' := by
    apply Filter.Eventually.of_forall
    intro n
    exact (measurable_of_countable (F n)).aestronglyMeasurable
  have hlim : ∀ᵐ ω ∂μ', Filter.Tendsto (fun n => F n ω) Filter.atTop (nhds (f ω)) := by
    apply Filter.Eventually.of_forall
    intro k
    have hev : (fun i : ULift.{u_4} ℕ => F i k) =ᶠ[Filter.atTop] (fun _ => (0:G)) := by
      change ∀ᶠ i in Filter.atTop, F i k = 0
      rw [Filter.eventually_atTop]
      refine ⟨ULift.up (k.down + 1), fun i hi => ?_⟩
      have hle : k.down + 1 ≤ i.down := hi
      have hkn : ¬ k.down = i.down := by omega
      have hzero : myF i.down k.down = 0 := by simp [myF, hkn]
      change ULift.up (myF i.down k.down) = (0 : ULift.{u_3} ℝ)
      rw [hzero]
      rfl
    exact Filter.Tendsto.congr' hev.symm tendsto_const_nhds
  have hmain := h (α := ULift.{u_1} ℕ) (G := G)
    (inst := hNAG) (inst_1 := hNS) (μ := μ') (ι := ULift.{u_4} ℕ) (l := Filter.atTop)
    (F := F) (f := f) hF hlim
  have hfint : (∫ k, f k ∂μ') = 0 := by simp [f]
  rw [hfint] at hmain
  have hint : ∀ i : ULift.{u_4} ℕ, (∫ k, F i k ∂μ') = ULift.up 1 := by
    intro i
    set n : ℕ := i.down
    let L : ULift.{u_3} ℝ →ₗᵢ[ℝ] ℝ :=
      { toFun := ULift.down
        map_add' := by intro a b; rfl
        map_smul' := by intro c a; rfl
        norm_map' := by intro a; rfl }
    have hstep1 : (∫ k, F i k ∂μ') = ∫ k, ULift.up (myF n k) ∂myμ := by
      rw [μ', integral_map e.measurable.aemeasurable (f := F i)]
      · simp [F, e, n]
      · exact (measurable_of_countable (F i)).aestronglyMeasurable
    have hstep2 : (∫ k, ULift.up (myF n k) ∂myμ) = ULift.up 1 := by
      have hL := L.integral_comp_comm (fun k => ULift.up (myF n k))
      simp only [L, ULift.down_up] at hL
      rw [myF_integral n] at hL
      exact ULift.ext (by simpa using hL.symm)
    rw [hstep1, hstep2]
  have hnot : ¬ Filter.Tendsto (fun i => (∫ k, F i k ∂μ')) Filter.atTop (nhds (0:G)) := by
    simp_rw [hint]
    intro hc
    have h1 : (ULift.up 1 : G) = 0 := (tendsto_const_nhds_iff.mp hc)
    have h2 : (1:ℝ) = 0 := congrArg ULift.down h1
    exact one_ne_zero h2
  exact hnot hmain
