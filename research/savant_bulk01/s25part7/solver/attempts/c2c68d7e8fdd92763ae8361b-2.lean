import Mathlib

open MeasureTheory
open scoped ENNReal

noncomputable def mu : SignedMeasure Bool := (-2 : ℝ) • (Measure.dirac true).toSignedMeasure

example : mu ≤[Set.univ] 0 := by
  rw [VectorMeasure.restrict_le_restrict_iff _ _ MeasurableSet.univ]
  intro j hj hji
  rcases MeasurableSpace.measurableSet_bot_iff.mp hj with rfl | rfl
  · simp [mu]
  · simp [mu]

example (hi : mu ≤[Set.univ] 0) :
    (mu.toMeasureOfLEZero Set.univ MeasurableSet.univ hi) Set.univ = 2 := by
  rw [SignedMeasure.toMeasureOfLEZero_apply hi MeasurableSet.univ MeasurableSet.univ]
  have h : (-mu) Set.univ = 2 := by
    simp [mu]
  rw [h]
  norm_num

example : ‖mu (Set.univ ∩ {false})‖ₑ = 0 := by
  have h : ¬ MeasurableSet ({false} : Set Bool) := by
    simp [MeasurableSpace.measurableSet_bot_iff]
  rw [Set.univ_inter, VectorMeasure.not_measurable mu h]
  simp
