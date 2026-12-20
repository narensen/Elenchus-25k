import Mathlib
universe v
theorem propCase : ∀ {α : Prop} {β : Sort v} [Nonempty α] {f : α → β} {g : β → α},
    Function.Injective f → Function.invFun f = g := by
  intros
  exact Subsingleton.elim _ _
theorem typeCase : ¬ (∀ {α : Type} {β : Type} [Nonempty α] {f : α → β} {g : β → α},
    Function.Injective f → Function.invFun f = g) := by
  intro h
  have e := h (α := Bool) (β := Bool) (f := id) (g := fun _ => false) Function.injective_id
  have eq := congrFun e true
  have hi : Function.invFun (id : Bool → Bool) true = true := Function.leftInverse_invFun Function.injective_id true
  exact Bool.noConfusion (hi.symm.trans eq)
#print axioms propCase
#print axioms typeCase
