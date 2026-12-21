import Mathlib

universe u_1 u_2 u_3 u_4

theorem claim : ¬ (∀ {α : Type u_1} {M : Type u_2} {N : Type u_3} {P : Type u_4}
    [inst : DecidableEq α] [inst_1 : DecidableEq N] [inst_2 : Zero M] [inst_3 : DecidableEq P]
    [inst_4 : Zero P] [inst_5 : Zero N]
    {F : M → N → P} (F0 : F 0 0 = 0) (f : α →₀ M) (g₁ g₂ : α →₀ N),
    (Finsupp.zipWith F F0 f g₁).neLocus (Finsupp.zipWith F F0 f g₂) = g₁.neLocus g₂) := by
  intro h
  have h1 := h (α := ULift.{u_1, 0} Unit) (M := ULift.{u_2, 0} ℕ) (N := ULift.{u_3, 0} ℕ)
    (P := ULift.{u_4, 0} ℕ) (F := fun _ _ => 0) rfl 0 (Finsupp.single (ULift.up ()) (ULift.up 1)) 0
  have hz : ∀ g : ULift.{u_1, 0} Unit →₀ ULift.{u_3, 0} ℕ,
      Finsupp.zipWith (fun _ _ => (0 : ULift.{u_4, 0} ℕ)) rfl
        (0 : ULift.{u_1, 0} Unit →₀ ULift.{u_2, 0} ℕ) g = 0 := by
    intro g
    ext a
    simp
  rw [hz, hz] at h1
  have hne : (ULift.up 1 : ULift.{u_3, 0} ℕ) ≠ 0 := by
    intro h0
    exact one_ne_zero (ULift.up_inj.mp h0)
  have h2 : (ULift.up () : ULift.{u_1, 0} Unit) ∈
      (Finsupp.single (ULift.up ()) (ULift.up 1)).neLocus 0 := by
    rw [Finsupp.mem_neLocus]
    simpa using hne
  rw [← h1] at h2
  simp at h2

theorem joint : ∃ (F : ℕ → ℕ → ℕ) (F0 : F 0 0 = 0) (f g₁ g₂ : Unit →₀ ℕ),
    ¬ (∀ f, Function.Injective fun g => F f g) ∧
      (Finsupp.zipWith F F0 f g₁).neLocus (Finsupp.zipWith F F0 f g₂) ≠ g₁.neLocus g₂ := by
  refine ⟨fun _ _ => 0, rfl, 0, Finsupp.single () 1, 0, ?_, ?_⟩
  · intro h
    have h2 : (0 : ℕ) = 1 := h 0 (a₁ := 0) (a₂ := 1) rfl
    norm_num at h2
  · intro h
    have hz : ∀ g : Unit →₀ ℕ, Finsupp.zipWith (fun _ _ => (0 : ℕ)) rfl (0 : Unit →₀ ℕ) g = 0 := by
      intro g
      ext a
      simp
    have h2 : () ∈ (Finsupp.single () 1).neLocus 0 := by simp
    rw [← h] at h2
    rw [hz, hz] at h2
    simp at h2

#print axioms claim
#print axioms joint
