import Mathlib
open MeasureTheory

universe u

theorem claim : ∀ {α : Type u} {m m0 : MeasurableSpace α} {μ : Measure α} {s : Set α},
    m ≤ m0 → ∀ {f g : α → ℝ}, IntegrableOn f s μ → StronglyMeasurable[m] g →
      IntegrableOn g s μ →
      (∀ t, MeasurableSet[m] t → μ t < ⊤ → ∫ x in t, g x ∂μ = ∫ x in t, f x ∂μ) →
      MeasurableSet[m] s → μ s ≠ ⊤ → (∫⁻ x in s, ‖g x‖ₑ ∂μ) ≤ ∫⁻ x in s, ‖f x‖ₑ ∂μ := by
  intro α m m0 μ s hm f g hfi hg hgi hgf hs hμs
  let μ' : Measure α := μ.restrict s
  have hself : μ'.restrict s = μ' := Measure.restrict_restrict_of_subset (Set.Subset.refl s)
  have hfm : AEStronglyMeasurable f μ' := hfi.aestronglyMeasurable
  have hfi' : IntegrableOn (hfm.mk f) s μ' := by
    simpa [IntegrableOn, hself] using hfi.congr hfm.ae_eq_mk
  have hgi' : IntegrableOn g s μ' := by
    simpa [IntegrableOn, hself] using hgi
  have hgf' : ∀ t, MeasurableSet[m] t → μ' t < ⊤ →
      ∫ x in t, g x ∂μ' = ∫ x in t, hfm.mk f x ∂μ' := by
    intro t ht hμt
    have hts : MeasurableSet[m] (t ∩ s) := ht.inter hs
    have hμts : μ (t ∩ s) < ⊤ :=
      (measure_mono Set.inter_subset_right).trans_lt (lt_top_iff_ne_top.mpr hμs)
    have hae : ∀ᵐ x ∂(μ.restrict (t ∩ s)), f x = hfm.mk f x := by
      exact Filter.Eventually.filter_mono (ae_mono (Measure.restrict_mono Set.inter_subset_right (le_refl μ)))
        hfm.ae_eq_mk
    calc ∫ x in t, g x ∂μ'
        = ∫ x in t ∩ s, g x ∂μ := by
          rw [show ∫ x in t, g x ∂μ' = ∫ x, g x ∂(μ'.restrict t) by rfl,
            Measure.restrict_restrict (hm t ht), Set.inter_comm]
      _ = ∫ x in t ∩ s, f x ∂μ := hgf (t ∩ s) hts hμts
      _ = ∫ x in t ∩ s, hfm.mk f x ∂μ := integral_congr_ae hae
      _ = ∫ x in t, hfm.mk f x ∂μ' := by
          rw [show ∫ x in t, hfm.mk f x ∂μ' = ∫ x, hfm.mk f x ∂(μ'.restrict t) by rfl,
            Measure.restrict_restrict (hm t ht), Set.inter_comm]
  have hmain := lintegral_eNorm_le_of_forall_fin_meas_integral_eq hm
    hfm.stronglyMeasurable_mk hfi' hg hgi' hgf' hs (by simpa [μ'] using hμs)
  have heq : (∫⁻ x in s, ‖hfm.mk f x‖ₑ ∂μ') = ∫⁻ x in s, ‖f x‖ₑ ∂μ := by
    rw [show (∫⁻ x in s, ‖hfm.mk f x‖ₑ ∂μ') = ∫⁻ x, ‖hfm.mk f x‖ₑ ∂(μ'.restrict s) by rfl,
      hself]
    apply lintegral_congr_ae
    filter_upwards [hfm.ae_eq_mk] with x hx
    rw [hx]
  have hg_eq : (∫⁻ x in s, ‖g x‖ₑ ∂μ') = ∫⁻ x in s, ‖g x‖ₑ ∂μ := by
    rw [show (∫⁻ x in s, ‖g x‖ₑ ∂μ') = ∫⁻ x, ‖g x‖ₑ ∂(μ'.restrict s) by rfl, hself]
  rwa [hg_eq, heq] at hmain
