import Mathlib

open MeasureTheory Polynomial

-- range bridging
example (q : ℚ) : algebraMap ℚ ℝ q = (q : ℝ) := rfl
example : Set.range (algebraMap ℚ ℝ) = Set.range ((↑) : ℚ → ℝ) := rfl

-- ===== ID 1 (Type-0 claim) =====
theorem claim1 : ¬ (∀ {F : Type} {E : Type} {K : Type} [Field F] [Field E] [Field K]
    {f : F →+* E} {g : E →+* K},
    f.IsPurelyInseparable → (g.comp f).IsPurelyInseparable) := by
  intro h
  have hf : (RingHom.id ℚ).IsPurelyInseparable := RingHom.IsPurelyInseparable.id ℚ
  have hg := h (f := RingHom.id ℚ) (g := algebraMap ℚ ℝ) hf
  have hnc : ¬ (algebraMap ℚ ℝ).IsPurelyInseparable := by
    rw [RingHom.IsPurelyInseparable, toAlgebra_algebraMap]
    intro hp
    have hint : IsIntegral ℚ (Real.sqrt 2) :=
      ⟨X ^ 2 - C 2, monic_X_pow_sub_C (2:ℚ) (by norm_num), by simp [Real.sq_sqrt]⟩
    have hsep : IsSeparable ℚ (Real.sqrt 2) := IsSeparable.of_isIntegral hint
    have hmem := hp.inseparable' (Real.sqrt 2) hsep
    apply irrational_sqrt_two
    simpa using hmem
  exact hnc (by simpa using hg)

-- ===== ID 2 (Type-0 claim) =====
theorem claim2 : ¬ (∀ {α : Type} {m : MeasurableSpace α} {μ : Measure α}
    {G' : Type} {G'' : Type}
    [NormedAddCommGroup G'] [PartialOrder G'] [IsOrderedAddMonoid G'] [NormedSpace ℝ G']
    [NormedAddCommGroup G''] [PartialOrder G''] [NormedSpace ℝ G''] {T : Set α → G'' →L[ℝ] G'},
    (∀ s, MeasurableSet s → μ s = 0 → T s = 0) → FinMeasAdditive μ T →
    ∀ {f : α →₁ₛ[μ] G''}, 0 ≤ f → 0 ≤ MeasureTheory.L1.SimpleFunc.setToL1S T f) := by
  classical
  intro h
  let T : Set Unit → ℝ →L[ℝ] ℝ :=
    fun s => if () ∈ s then -ContinuousLinearMap.id ℝ ℝ else 0
  have hzero : ∀ s, MeasurableSet s → (Measure.dirac () : Measure Unit) s = 0 → T s = 0 := by
    intro s _ hμ
    have hnot : () ∉ s := by
      intro hmem
      rw [Measure.dirac_apply_of_mem hmem] at hμ
      exact one_ne_zero hμ
    simp [T, hnot]
  have hadd : FinMeasAdditive (Measure.dirac ()) T := by
    intro s t _ _ _ _ hdisj
    by_cases hs : () ∈ s <;> by_cases ht : () ∈ t
    · exact (hdisj.le_bot ⟨hs, ht⟩).elim
    · simp [T, hs, ht, Set.mem_union]
    · simp [T, hs, ht, Set.mem_union]
    · simp [T, hs, ht, Set.mem_union]
  have hf : 0 ≤ Lp.simpleFunc.indicatorConst 1 MeasurableSet.univ
      (measure_ne_top (Measure.dirac ()) Set.univ) (1:ℝ) := by
    rw [← Lp.simpleFunc.coeFn_nonneg]
    rw [Lp.simpleFunc.coe_indicatorConst]
    filter_upwards [MeasureTheory.indicatorConstLp_coeFn (p := 1) (μ := Measure.dirac ())
      (hs := MeasurableSet.univ) (hμs := measure_ne_top _ _) (c := (1:ℝ))] with x hx
    rw [hx]
    simp
  have hmain := h (T := T) hzero hadd (f := Lp.simpleFunc.indicatorConst 1 MeasurableSet.univ
      (measure_ne_top (Measure.dirac ()) Set.univ) (1:ℝ)) hf
  rw [MeasureTheory.L1.SimpleFunc.setToL1S_const hzero hadd (1:ℝ)] at hmain
  simp [T] at hmain
  exact absurd hmain (by norm_num)
