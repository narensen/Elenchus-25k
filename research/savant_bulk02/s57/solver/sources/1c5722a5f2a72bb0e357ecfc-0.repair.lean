import Mathlib
universe u v u'

private def L₀ : FirstOrder.Language.{u, v} where
  Functions := fun _ => PUnit.{u+1}
  Relations := fun _ => PUnit.{v+1}

private lemma not_subset (L : FirstOrder.Language.{u, v}) (α : Type u') [Nontrivial α] :
    ¬ L.distinctConstantsTheory (Set.univ : Set α) ⊆ L.distinctConstantsTheory (∅ : Set α) := by
  intro h
  obtain ⟨a, b, hab⟩ := exists_pair_ne α
  have hmem : ((L.con a).term.equal (L.con b).term).not ∈
      L.distinctConstantsTheory (Set.univ : Set α) := by
    rw [FirstOrder.Language.distinctConstantsTheory]
    exact ⟨(a, b), by simp [Set.mem_diagonal_iff, hab], rfl⟩
  have hmem' := h hmem
  rw [FirstOrder.Language.distinctConstantsTheory] at hmem'
  simpa using hmem'

theorem claim : ¬ (∀ {L : FirstOrder.Language.{u, v}} {α : Type u'} {s t : Set α},
    L.distinctConstantsTheory s ⊆ L.distinctConstantsTheory t) := by
  intro H
  exact not_subset L₀ (ULift.{u'} Bool) (H (L := L₀) (s := Set.univ) (t := ∅))

theorem joint : ∃ (L : FirstOrder.Language.{u, v}) (α : Type u') (s t : Set α),
    ¬ L.distinctConstantsTheory s ⊆ L.distinctConstantsTheory t ∧ ¬ s ⊆ t := by
  refine ⟨L₀, ULift.{u'} Bool, Set.univ, ∅, ?_, ?_⟩
  · exact not_subset L₀ (ULift.{u'} Bool)
  · intro h
    have : (ULift.up true : ULift.{u'} Bool) ∈ (∅ : Set (ULift.{u'} Bool)) := h (Set.mem_univ _)
    exact this
