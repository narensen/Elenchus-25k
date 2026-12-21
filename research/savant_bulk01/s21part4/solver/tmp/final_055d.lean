import Mathlib
open MeasureTheory

universe u

theorem claim : ∀ {α : Type u} {mα : MeasurableSpace α} {f : ℕ → α → ENNReal} {F : α → ENNReal} {μ : Measure α},
    AEMeasurable F μ →
      Filter.Tendsto (fun i => ∫⁻ a, f i a ∂μ) Filter.atTop (nhds (∫⁻ a, F a ∂μ)) →
        (∀ᵐ a ∂μ, Monotone fun i => f i a) →
          (∀ᵐ a ∂μ, ∀ i, f i a ≤ F a) →
            ∫⁻ a, F a ∂μ ≠ ⊤ → ∀ᵐ a ∂μ, Filter.Tendsto (fun i => f i a) Filter.atTop (nhds (F a)) :=
  fun hF ht hm hb hi => tendsto_of_lintegral_tendsto_of_monotone hF ht hm hb hi
