import Mathlib
open MeasureTheory

universe u

abbrev X : Type u := ULift.{u} Unit

theorem claim : ¬ (∀ {α : Type u} {m : MeasurableSpace α} {q : ℝ} {μ : Measure α}
    {f : α → ENNReal} {c : ENNReal},
    AEStronglyMeasurable f μ → eLpNorm' (fun x => c * f x) q μ = c * eLpNorm' f q μ) := by
  intro h
  have hf : AEStronglyMeasurable (fun _ : X => (1 : ENNReal)) (Measure.dirac (ULift.up ())) :=
    aestronglyMeasurable_const
  have h' := h (α := X) (q := 0) (μ := Measure.dirac (ULift.up ()))
    (f := fun _ => (1 : ENNReal)) (c := 2) hf
  have hL : eLpNorm' (fun _ : X => (2 : ENNReal) * 1) 0 (Measure.dirac (ULift.up ())) = 1 := by
    simp [eLpNorm']
  have hR : eLpNorm' (fun _ : X => (1 : ENNReal)) 0 (Measure.dirac (ULift.up ())) = 1 := by
    simp [eLpNorm']
  rw [hL, hR] at h'
  norm_num at h'

theorem joint : ∃ (α : Type u) (m : MeasurableSpace α) (q : ℝ) (μ : Measure α)
    (f : α → ENNReal) (c : ENNReal),
    AEStronglyMeasurable f μ ∧
    ¬ (eLpNorm' (fun x => c * f x) q μ = c * eLpNorm' f q μ) ∧ ¬ 0 < q := by
  refine ⟨X, inferInstance, 0, Measure.dirac (ULift.up ()), fun _ => (1 : ENNReal), 2,
    aestronglyMeasurable_const, ?_, ?_⟩
  · have hL : eLpNorm' (fun _ : X => (2 : ENNReal) * 1) 0 (Measure.dirac (ULift.up ())) = 1 := by
      simp [eLpNorm']
    have hR : eLpNorm' (fun _ : X => (1 : ENNReal)) 0 (Measure.dirac (ULift.up ())) = 1 := by
      simp [eLpNorm']
    rw [hL, hR]
    norm_num
  · norm_num
