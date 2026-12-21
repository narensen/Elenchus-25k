import Mathlib

universe u_1 u_2 u_3

private abbrev MType := ULift.{u_1, 0} Unit → ULift.{u_2, 0} ℕ

private instance instSetLikeULiftUnit : SetLike (ULift.{u_3, 0} Unit) MType where
  coe _ := {y : MType | y = 1}
  coe_injective := by
    intro a b _
    exact Subsingleton.elim a b

private theorem mem_iff (s : ULift.{u_3, 0} Unit) (y : MType) : y ∈ s ↔ y = 1 := Iff.rfl

private instance instMulMemClassULiftUnit : MulMemClass (ULift.{u_3, 0} Unit) MType where
  mul_mem {s a b} ha hb := by
    rw [mem_iff] at ha hb ⊢
    rw [ha, hb, one_mul]

private instance instOneMemClassULiftUnit : OneMemClass (ULift.{u_3, 0} Unit) MType where
  one_mem s := by
    rw [mem_iff]

private instance instSubmonoidClassULiftUnit : SubmonoidClass (ULift.{u_3, 0} Unit) MType :=
  SubmonoidClass.mk

theorem claim : ¬ (∀ {η : Type u_1} {f : η → Type u_2} [inst : (i : η) → MulOneClass (f i)] {S : Type u_3}
  [inst_1 : SetLike S ((i : η) → f i)] [SubmonoidClass S ((i : η) → f i)] [DecidableEq η] (I : Finset η) {H : S}
  (x : (i : η) → f i), (∀ i ∉ I, x i = 1) → x ∈ H) := by
  intro h
  have key := h (η := ULift.{u_1, 0} Unit) (f := fun _ => ULift.{u_2, 0} ℕ)
    (S := ULift.{u_3, 0} Unit) (I := Finset.univ) (H := ULift.up Unit.unit)
    (x := fun _ => ULift.up (2 : ℕ)) (by intro i hi; exact (hi (Finset.mem_univ i)).elim)
  rw [mem_iff] at key
  have h2 := congrArg ULift.down (congrFun key (ULift.up Unit.unit))
  norm_num at h2

theorem joint : ∃ (η : Type u_1) (f : η → Type u_2) (_ : (i : η) → MulOneClass (f i)) (S : Type u_3)
    (_ : SetLike S ((i : η) → f i)) (_ : SubmonoidClass S ((i : η) → f i)) (_ : DecidableEq η)
    (I : Finset η) (H : S) (x : (i : η) → f i),
    (∀ i ∉ I, x i = 1) ∧ x ∉ H ∧ ¬ (∀ i ∈ I, Pi.mulSingle i (x i) ∈ H) := by
  refine ⟨ULift.{u_1, 0} Unit, fun _ => ULift.{u_2, 0} ℕ, inferInstance, ULift.{u_3, 0} Unit,
    inferInstance, inferInstance, inferInstance, Finset.univ, ULift.up Unit.unit,
    fun _ => ULift.up (2 : ℕ), ?_, ?_, ?_⟩
  · intro i hi
    exact (hi (Finset.mem_univ i)).elim
  · intro hmem
    rw [mem_iff] at hmem
    have h2 := congrArg ULift.down (congrFun hmem (ULift.up Unit.unit))
    norm_num at h2
  · intro h2
    have hmem := h2 (ULift.up Unit.unit) (Finset.mem_univ _)
    rw [mem_iff] at hmem
    have h4 := congrArg ULift.down (congrFun hmem (ULift.up Unit.unit))
    norm_num at h4
