import Mathlib

open MeasureTheory

theorem cyl_bot_unit (S : Set (Unit → Bool)) :
    S ∈ @measurableCylinders Unit (fun _ => Bool) (fun _ => ⊥) → S = ∅ ∨ S = Set.univ := by
  intro hS
  obtain ⟨s, T, hT, rfl⟩ := (@mem_measurableCylinders Unit (fun _ => Bool) (fun _ => ⊥) S).mp hS
  have hPi : @MeasurableSpace.pi (↑s) (fun _ => Bool) (fun _ => ⊥) = ⊥ := by
    rw [MeasurableSpace.pi_eq_generateFrom_projections]
    apply le_antisymm
    · apply MeasurableSpace.generateFrom_le
      rintro B ⟨i, A, hA, rfl⟩
      rcases MeasurableSpace.measurableSet_bot_iff.mp hA with rfl | rfl
      · simp
      · have h : Function.eval i ⁻¹' ({false, true} : Set Bool) = (Set.univ : Set (↥s → Bool)) := by
          ext b; simp
        rw [h]
        exact MeasurableSet.univ
    · exact bot_le
  rw [hPi] at hT
  rcases MeasurableSpace.measurableSet_bot_iff.mp hT with rfl | rfl
  · exact Or.inl (cylinder_empty s)
  · exact Or.inr (cylinder_univ s)

theorem joint : ∃ (ι : Type) (α : ι → Type) (inst : (i : ι) → MeasurableSpace (α i))
    (s t : Set ((i : ι) → α i)),
    s ∈ measurableCylinders α ∧ ¬ t ∈ measurableCylinders α ∧ ¬ s \ t ∈ measurableCylinders α := by
  refine ⟨Unit, fun _ => Bool, fun _ => ⊥, Set.univ, {x : Unit → Bool | x () = false}ᶜ, ?_, ?_, ?_⟩
  · rw [@mem_measurableCylinders Unit (fun _ => Bool) (fun _ => ⊥) Set.univ]
    exact ⟨∅, Set.univ, MeasurableSet.univ, (cylinder_univ ∅).symm⟩
  · intro hT
    have hne : ({x : Unit → Bool | x () = false}ᶜ : Set (Unit → Bool)) ≠ ∅ := by
      intro h
      have h1 : (fun _ : Unit => true) ∈ (∅ : Set (Unit → Bool)) := by
        rw [← h]; simp
      exact h1
    have hnu : ({x : Unit → Bool | x () = false}ᶜ : Set (Unit → Bool)) ≠ Set.univ := by
      intro h
      have h1 : (fun _ : Unit => false) ∉ ({x : Unit → Bool | x () = false}ᶜ : Set (Unit → Bool)) := by
        simp
      rw [h] at h1
      exact h1 trivial
    rcases cyl_bot_unit _ hT with h | h
    · exact hne h
    · exact hnu h
  · have hEq : Set.univ \ {x : Unit → Bool | x () = false}ᶜ = {x : Unit → Bool | x () = false} := by
      ext x; simp
    rw [hEq]
    intro hT
    have hne : ({x : Unit → Bool | x () = false} : Set (Unit → Bool)) ≠ ∅ := by
      intro h
      have h1 : (fun _ : Unit => false) ∈ (∅ : Set (Unit → Bool)) := by
        rw [← h]; simp
      exact h1
    have hnu : ({x : Unit → Bool | x () = false} : Set (Unit → Bool)) ≠ Set.univ := by
      intro h
      have h1 : (fun _ : Unit => true) ∉ ({x : Unit → Bool | x () = false} : Set (Unit → Bool)) := by
        simp
      rw [h] at h1
      exact h1 trivial
    rcases cyl_bot_unit _ hT with h | h
    · exact hne h
    · exact hnu h

theorem claim : ¬ (∀ {ι : Type} {α : ι → Type} [inst : (i : ι) → MeasurableSpace (α i)]
    {s t : Set ((i : ι) → α i)}, s ∈ measurableCylinders α → s \ t ∈ measurableCylinders α) := by
  intro h
  obtain ⟨ι, α, inst, s, t, hs, ht, hst⟩ := joint
  exact hst (@h ι α inst s t hs)
