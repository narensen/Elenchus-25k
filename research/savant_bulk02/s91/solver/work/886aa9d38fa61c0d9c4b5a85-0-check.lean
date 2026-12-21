import Mathlib

universe u_1 u_2

theorem claim : ¬ (∀ {R : Type u_1} {A : Type u_2} [CommSemiring R] [AddCommMonoid A]
    [Module R A] [Module (Polynomial R) A]
    {D₁ D₂ : Derivation R (Polynomial R) A}, D₁ = D₂) := by
  intro h
  let R := ULift.{u_1} ℚ
  let A := ULift.{u_2} ℚ
  letI : CommSemiring R := inferInstance
  letI : AddCommMonoid A := inferInstance
  letI : Algebra R A := ULift.algebra' (R := ℚ) (A := A)
  letI : Module R A := inferInstance
  letI : Module (Polynomial R) A :=
    Module.AEval.instModulePolynomial (R := R) (A := A) (M := A) (a := 0)
  letI : IsScalarTower R (Polynomial R) A :=
    Module.AEval.instIsScalarTowerOrigPolynomial (R := R) (A := A) (M := A) (a := 0)
  let D₂ : Derivation R (Polynomial R) A := Polynomial.mkDerivation R (1 : A)
  have hD : (0 : Derivation R (Polynomial R) A) = D₂ := h (D₁ := 0) (D₂ := D₂)
  have hX := congrArg (fun D : Derivation R (Polynomial R) A => D Polynomial.X) hD
  simp [D₂] at hX

theorem joint : ∃ (R : Type u_1) (A : Type u_2) (_ : CommSemiring R) (_ : AddCommMonoid A)
    (_ : Module R A) (_ : Module (Polynomial R) A) (D₁ D₂ : Derivation R (Polynomial R) A),
    D₁ ≠ D₂ ∧ D₁ Polynomial.X ≠ D₂ Polynomial.X := by
  let R := ULift.{u_1} ℚ
  let A := ULift.{u_2} ℚ
  letI : CommSemiring R := inferInstance
  letI : AddCommMonoid A := inferInstance
  letI : Algebra R A := ULift.algebra' (R := ℚ) (A := A)
  letI : Module R A := inferInstance
  letI : Module (Polynomial R) A :=
    Module.AEval.instModulePolynomial (R := R) (A := A) (M := A) (a := 0)
  letI : IsScalarTower R (Polynomial R) A :=
    Module.AEval.instIsScalarTowerOrigPolynomial (R := R) (A := A) (M := A) (a := 0)
  let D₂ : Derivation R (Polynomial R) A := Polynomial.mkDerivation R (1 : A)
  refine ⟨R, A, inferInstance, inferInstance, inferInstance, inferInstance, 0, D₂, ?_, ?_⟩
  · intro hD
    have hX := congrArg (fun D : Derivation R (Polynomial R) A => D Polynomial.X) hD
    simp [D₂] at hX
  · simp [D₂]

open Lean Meta
run_meta do
  let src ← getConstInfo (Name.anonymous |>.str "Polynomial" |>.str "derivation_ext")
  let actual ← getConstInfo `claim
  forallTelescope src.type fun xs body => do
    let keep ← xs.filterM fun x => do
      return (← x.fvarId!.getUserName).toString != "h"
    unless keep.size + 1 == xs.size do throwError "missing premise"
    let expected ← mkForallFVars keep body
    unless ← isDefEq actual.type (mkNot expected) do throwError "target mismatch"
#print axioms claim
#print axioms joint
