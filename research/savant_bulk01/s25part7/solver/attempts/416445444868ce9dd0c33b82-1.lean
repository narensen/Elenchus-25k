import Mathlib

open MeasureTheory
open scoped ENNReal

theorem claim : ¬ (∀ {α : Type} {m m0 : MeasurableSpace α} {μ : Measure α} (hm : m ≤ m0)
    {f : α → ℝ≥0∞}, essSup f (μ.trim hm) = essSup f μ) := by
  intro h
  have h1 := h (α := Bool) (m := ⊥) (m0 := ⊤) (μ := Measure.dirac true) bot_le
    (f := fun b : Bool => if b then 0 else 1)
  have h2 : @essSup Bool ℝ≥0∞ _ ⊤ (fun b : Bool => if b then 0 else 1) (Measure.dirac true) = 0 := by
    rw [@essSup_eq_sInf Bool ℝ≥0∞ _ ⊤ (Measure.dirac true) (fun b : Bool => if b then 0 else 1)]
    have hset : {a : ℝ≥0∞ | (Measure.dirac true : Measure Bool) {x | a < (if x then 0 else 1)} = 0} = Set.univ := by
      ext a
      simp only [Set.mem_setOf_eq, Set.mem_univ, iff_true]
      by_cases ha : a < 1
      · have hs : {x : Bool | a < (if x then 0 else 1)} = {false} := by
          ext x; cases x <;> simp [ha]
        rw [hs, Measure.dirac_apply' _ (measurableSet_top)]
        simp
      · have hs : {x : Bool | a < (if x then 0 else 1)} = ∅ := by
          ext x; cases x <;> simp
          · exact not_lt_bot
          · exact not_lt_of_ge (le_of_not_gt ha)
        rw [hs, measure_empty]
    rw [hset, sInf_univ]
    rfl
  have hν : (Measure.dirac true).trim bot_le = (Measure.dirac false : @Measure Bool ⊥) := by
    refine @Measure.ext _ ⊥ _ _ (fun s hs => ?_)
    rcases MeasurableSpace.measurableSet_bot_iff.mp hs with rfl | rfl
    · rw [trim_measurableSet_eq bot_le (show @MeasurableSet Bool ⊥ ∅ from MeasurableSet.empty)]
      simp
    · rw [trim_measurableSet_eq bot_le (show @MeasurableSet Bool ⊥ Set.univ from MeasurableSet.univ)]
      simp
  have h3 : @essSup Bool ℝ≥0∞ _ ⊥ (fun b : Bool => if b then 0 else 1) ((Measure.dirac true).trim bot_le) = 1 := by
    rw [hν]
    rw [@essSup_eq_sInf Bool ℝ≥0∞ _ ⊥ (Measure.dirac false) (fun b : Bool => if b then 0 else 1)]
    have hset : {a : ℝ≥0∞ | (Measure.dirac false : @Measure Bool ⊥) {x | a < (if x then 0 else 1)} = 0} = Set.Ici 1 := by
      ext a
      constructor
      · intro ha
        by_contra hlt
        have hlt' : a < 1 := lt_of_not_ge hlt
        have hs : {x : Bool | a < (if x then 0 else 1)} = {false} := by
          ext x; cases x <;> simp [hlt']
        have : (Measure.dirac false : @Measure Bool ⊥) {x | a < (if x then 0 else 1)} = 1 := by
          rw [hs]
          exact Measure.dirac_apply_of_mem (by simp)
        rw [this] at ha
        exact one_ne_zero ha
      · intro ha
        have hs : {x : Bool | a < (if x then 0 else 1)} = ∅ := by
          ext x; cases x <;> simp
          · exact not_lt_bot
          · exact not_lt_of_ge ha
        rw [hs, measure_empty]
    rw [hset]
    exact csInf_Ici
  rw [h2, h3] at h1
  exact one_ne_zero h1
