import Mathlib

universe u_1
open SimpleGraph

theorem claim : ¬ (∀ {V : Type u_1} {G : SimpleGraph V} {M : G.Subgraph} [Fintype V] [DecidableEq V]
    [DecidableRel G.Adj] (c : G.ConnectedComponent), Even (Fintype.card ↑c.supp)) := by
  intro h
  have hc := h (V := ULift.{u_1} PUnit) (G := ⊥) (M := ⊥) (c := default)
  haveI : Unique ↥(default : (⊥ : SimpleGraph (ULift.{u_1} PUnit)).ConnectedComponent).supp :=
    { default := ⟨default, by simp⟩
      uniq := fun a => Subtype.ext (Subsingleton.elim _ _) }
  have hcard : Fintype.card ↥(default : (⊥ : SimpleGraph (ULift.{u_1} PUnit)).ConnectedComponent).supp = 1 :=
    Fintype.card_unique
  rw [hcard] at hc
  exact (by decide : ¬ Even 1) hc

theorem joint : ∃ (V : Type u_1) (G : SimpleGraph V) (M : G.Subgraph) (_ : Fintype V) (_ : DecidableEq V)
    (_ : DecidableRel G.Adj) (c : G.ConnectedComponent),
    ¬ Even (Fintype.card ↑c.supp) ∧ ¬ M.IsPerfectMatching := by
  refine ⟨ULift.{u_1} PUnit, ⊥, ⊥, inferInstance, inferInstance, inferInstance, default, ?_, ?_⟩
  · haveI : Unique ↥(default : (⊥ : SimpleGraph (ULift.{u_1} PUnit)).ConnectedComponent).supp :=
      { default := ⟨default, by simp⟩
        uniq := fun a => Subtype.ext (Subsingleton.elim _ _) }
    have hcard : Fintype.card ↥(default : (⊥ : SimpleGraph (ULift.{u_1} PUnit)).ConnectedComponent).supp = 1 :=
      Fintype.card_unique
    rw [hcard]
    decide
  · rintro ⟨-, hspan⟩
    have := hspan.verts_eq_univ
    have hmem : default ∈ (⊥ : (⊥ : SimpleGraph (ULift.{u_1} PUnit)).Subgraph).verts := this ▸ Set.mem_univ _
    simp at hmem
