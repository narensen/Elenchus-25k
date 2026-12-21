import Mathlib

open Filter
open scoped Topology

universe u_1 u_2 u_3

private theorem not_continuousAt_indicator :
    ¬ ContinuousAt (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) 0 := by
  intro h
  have h1 : Tendsto (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) (𝓝[≠] 0) (𝓝 1) := by
    simpa using h.tendsto.mono_left nhdsWithin_le_nhds
  have he : (fun _ : ℝ => (0 : ℝ)) =ᶠ[𝓝[≠] 0] (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) := by
    filter_upwards [self_mem_nhdsWithin] with x hx
    simp only [Set.mem_compl_iff, Set.mem_singleton_iff] at hx
    simp [hx]
  have h2 : Tendsto (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) (𝓝[≠] 0) (𝓝 0) :=
    Tendsto.congr' he tendsto_const_nhds
  have h10 : (1 : ℝ) = 0 := tendsto_nhds_unique h1 h2
  norm_num at h10

private theorem not_continuousAt_ulift_indicator :
    ¬ ContinuousAt (fun x : ULift.{u_2, 0} ℝ => ULift.up (if x.down = 0 then (1 : ℝ) else 0))
      (ULift.up 0) := by
  intro h
  have hcu : ContinuousAt
      ((fun x : ULift.{u_2, 0} ℝ => ULift.up (if x.down = 0 then (1 : ℝ) else 0)) ∘ ULift.up)
      0 :=
    h.comp continuous_uliftUp.continuousAt
  have hcomp : ContinuousAt (fun y : ℝ => ULift.up (if y = 0 then (1 : ℝ) else 0)) 0 :=
    hcu.congr (by
      filter_upwards with y
      simp [Function.comp_apply])
  have hdown : ContinuousAt (fun x : ℝ => if x = 0 then (1 : ℝ) else 0) 0 :=
    (continuous_uliftDown.continuousAt.comp hcomp).congr (by
      filter_upwards with y
      simp [Function.comp_apply])
  exact not_continuousAt_indicator hdown

theorem claim : ¬ (∀ {α : Type u_1} {β : Type u_2} {F : Type u_3} [inst : NormedAddCommGroup F] [CompleteSpace F] {u : α → ℝ}
  [inst_2 : TopologicalSpace β] {f : α → β → F} {s : Set β},
  Summable u → (∀ (n : α), ∀ x ∈ s, ‖f n x‖ ≤ u n) → ContinuousOn (fun x => ∑' (n : α), f n x) s) := by
  intro h
  have key := h (α := ULift.{u_1, 0} ℕ) (β := ULift.{u_2, 0} ℝ) (F := ULift.{u_3, 0} ℝ)
    (u := fun n => ((1 : ℝ) / 2) ^ n.down)
    (f := fun n x => ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0))
    (s := Set.univ)
    (summable_geometric_two.comp_injective ULift.down_injective)
    (fun n x _ => by
      show ‖(ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0) :
          ULift.{u_3, 0} ℝ)‖ ≤ ((1 : ℝ) / 2) ^ n.down
      by_cases hn : n.down = 0
      · have h1 : ‖(if x.down = 0 then (1 : ℝ) else 0)‖ ≤ 1 := by
          split_ifs <;> simp
        simpa [hn] using h1
      · simp [hn])
  have hc : ContinuousAt
      (fun x : ULift.{u_2, 0} ℝ => ∑' n : ULift.{u_1, 0} ℕ,
        ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0))
      (ULift.up 0) :=
    key.continuousAt univ_mem
  have heq : (fun x : ULift.{u_2, 0} ℝ => ∑' n : ULift.{u_1, 0} ℕ,
        ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0))
      = fun x => ULift.up (if x.down = 0 then (1 : ℝ) else 0) := by
    funext x
    rw [tsum_eq_single (ULift.up 0) (fun n hn => by
      have hne : n.down ≠ 0 := fun h => hn (ULift.down_injective h)
      simp only [hne, ite_false]
      exact ULift.down_injective rfl)]
    simp
  rw [heq] at hc
  exact not_continuousAt_ulift_indicator hc

theorem joint : ∃ (α : Type u_1) (β : Type u_2) (F : Type u_3) (_ : NormedAddCommGroup F)
    (_ : CompleteSpace F) (u : α → ℝ) (_ : TopologicalSpace β) (f : α → β → F) (s : Set β),
    Summable u ∧ (∀ n x, x ∈ s → ‖f n x‖ ≤ u n) ∧
      ¬ ContinuousOn (fun x => ∑' n, f n x) s ∧ ¬ (∀ i, ContinuousOn (f i) s) := by
  refine ⟨ULift.{u_1, 0} ℕ, ULift.{u_2, 0} ℝ, ULift.{u_3, 0} ℝ, inferInstance, inferInstance,
    fun n => ((1 : ℝ) / 2) ^ n.down, inferInstance,
    fun n x => ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0),
    Set.univ, summable_geometric_two.comp_injective ULift.down_injective, ?_, ?_, ?_⟩
  · intro n x _
    show ‖(ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0) :
      ULift.{u_3, 0} ℝ)‖ ≤ ((1 : ℝ) / 2) ^ n.down
    by_cases hn : n.down = 0
    · have h1 : ‖(if x.down = 0 then (1 : ℝ) else 0)‖ ≤ 1 := by
        split_ifs <;> simp
      simpa [hn] using h1
    · simp [hn]
  · intro hcont
    have hc : ContinuousAt
        (fun x : ULift.{u_2, 0} ℝ => ∑' n : ULift.{u_1, 0} ℕ,
          ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0))
        (ULift.up 0) :=
      hcont.continuousAt univ_mem
    have heq : (fun x : ULift.{u_2, 0} ℝ => ∑' n : ULift.{u_1, 0} ℕ,
          ULift.up (if n.down = 0 then (if x.down = 0 then (1 : ℝ) else 0) else 0))
        = fun x => ULift.up (if x.down = 0 then (1 : ℝ) else 0) := by
      funext x
      rw [tsum_eq_single (ULift.up 0) (fun n hn => by
        have hne : n.down ≠ 0 := fun h => hn (ULift.down_injective h)
        simp only [hne, ite_false]
        exact ULift.down_injective rfl)]
      simp
    rw [heq] at hc
    exact not_continuousAt_ulift_indicator hc
  · intro hall
    have hc0 : ContinuousAt
        (fun x : ULift.{u_2, 0} ℝ => ULift.up (if x.down = 0 then (1 : ℝ) else 0))
        (ULift.up 0) :=
      (hall (ULift.up 0)).continuousAt univ_mem
    exact not_continuousAt_ulift_indicator hc0
