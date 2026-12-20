theorem topo_001_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  Topo → ∀ U V W, O U → O V → O W → O (fun x => U x ∧ V x ∧ W x)) := by
  intro α O
  dsimp only
  intro h U V W hU hV hW
  have h12 : O (fun x => U x ∧ V x) := h.2.2.1 U V hU hV
  have h123 : O (fun x => (fun y => U y ∧ V y) x ∧ W x) :=
    h.2.2.1 (fun x => U x ∧ V x) W h12 hW
  have heq : (fun x => (U x ∧ V x) ∧ W x) = (fun x => U x ∧ V x ∧ W x) := by
    funext x
    apply propext
    constructor
    · intro hx; exact ⟨hx.1.1, hx.1.2, hx.2⟩
    · intro hx; exact ⟨⟨hx.1, hx.2.1⟩, hx.2.2⟩
  rw [heq] at h123
  exact h123
#print axioms topo_001_cert

theorem topo_002_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  Topo → ∀ U V, O U → O V → O (fun x => U x ∨ V x)) := by
  intro α O
  dsimp only
  intro h U V hU hV
  have hb : ∀ b : Bool, O (if b then U else V) := by
    intro b
    cases b
    · exact hV
    · exact hU
  have hu : O (fun x => ∃ b : Bool, (if b then U else V) x) :=
    h.2.2.2 (F := fun b : Bool => if b then U else V) hb
  have heq : (fun x => ∃ b : Bool, (if b then U else V) x) = (fun x => U x ∨ V x) := by
    funext x
    apply propext
    constructor
    · intro hx
      rcases hx with ⟨b, hb⟩
      cases b
      · exact Or.inr hb
      · exact Or.inl hb
    · intro hx
      rcases hx with hUx | hVx
      · exact ⟨true, hUx⟩
      · exact ⟨false, hVx⟩
  rw [heq] at hu
  exact hu
#print axioms topo_002_cert

theorem topo_003_cert : (∀ {α : Type} (O O' : (α → Prop) → Prop),
  let Topo₀ : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Topo₁ : Prop := (O' (fun _ => False)) ∧
    (O' (fun _ => True)) ∧
    (∀ U V, O' U → O' V → O' (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O' (F i)) → O' (fun x => ∃ i, F i x));
  let P : (α → Prop) → Prop := fun U => O U ∧ O' U;
  let TopoP : Prop := (P (fun _ => False)) ∧
    (P (fun _ => True)) ∧
    (∀ U V, P U → P V → P (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, P (F i)) → P (fun x => ∃ i, F i x));
  Topo₀ → Topo₁ → TopoP) := by
  intro α O O'
  dsimp only
  intro h1 h2
  constructor
  · exact ⟨h1.1, h2.1⟩
  · constructor
    · exact ⟨h1.2.1, h2.2.1⟩
    · constructor
      · intro U V hU hV
        exact ⟨h1.2.2.1 U V hU.1 hV.1, h2.2.2.1 U V hU.2 hV.2⟩
      · intro ι F hF
        exact ⟨h1.2.2.2 (F := F) (fun i => (hF i).1),
               h2.2.2.2 (F := F) (fun i => (hF i).2)⟩
#print axioms topo_003_cert

theorem topo_004_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Closed : (α → Prop) → Prop := fun C => O (fun x => ¬ C x);
  Topo → ∀ C D, Closed C → Closed D → Closed (fun x => C x ∨ D x)) := by
  intro α O
  dsimp only
  intro h C D hC hD
  have heq : (fun x => ¬ (C x ∨ D x)) = (fun x => (fun y => ¬ C y) x ∧ (fun y => ¬ D y) x) := by
    funext x
    apply propext
    constructor
    · intro hx; exact ⟨fun hc => hx (Or.inl hc), fun hd => hx (Or.inr hd)⟩
    · intro hx hcd; rcases hcd with hc | hd
      · exact hx.1 hc
      · exact hx.2 hd
  rw [heq]
  exact h.2.2.1 (fun y => ¬ C y) (fun y => ¬ D y) hC hD
#print axioms topo_004_cert

theorem topo_005_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  Topo → ∀ U, O U → O (fun x => ¬ U x)) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  have hU : O (fun b : Bool => b = true) := Or.inl (by intro hb; cases hb)
  have hcomp := hh ⟨hE, hF, hI, hUn⟩ (fun b : Bool => b = true) hU
  rcases hcomp with hnf | hfull
  · exact hnf (fun h : false = true => by cases h)
  · exact hfull true rfl
#print axioms topo_005_cert

theorem topo_006_cert : ¬ (∀ {α : Type} (O O' : (α → Prop) → Prop),
  let Topo₀ : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Topo₁ : Prop := (O' (fun _ => False)) ∧
    (O' (fun _ => True)) ∧
    (∀ U V, O' U → O' V → O' (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O' (F i)) → O' (fun x => ∃ i, F i x));
  let P : (α → Prop) → Prop := fun U => O U ∨ O' U;
  let TopoP : Prop := (P (fun _ => False)) ∧
    (P (fun _ => True)) ∧
    (∀ U V, P U → P V → P (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, P (F i)) → P (fun x => ∃ i, F i x));
  Topo₀ → Topo₁ → TopoP) := by
  intro h
  let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 0 ∨ ∀ x, U x
  let O' : (Fin 3 → Prop) → Prop := fun U => ¬ U 1 ∨ ∀ x, U x
  let P : (Fin 3 → Prop) → Prop := fun U => O U ∨ O' U
  have hh := h (α := Fin 3) (O := O) (O' := O')
  dsimp only at hh
  have hE : O (fun _ : Fin 3 => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Fin 3 => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Fin 3 → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i 0
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  have hE2 : O' (fun _ : Fin 3 => False) := Or.inl (fun h => h)
  have hF2 : O' (fun _ : Fin 3 => True) := Or.inr (fun _ => trivial)
  have hI2 : ∀ U V, O' U → O' V → O' (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn2 : ∀ {ι : Type}, ∀ F : ι → Fin 3 → Prop, (∀ i, O' (F i)) → O' (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i 1
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  have hP := hh ⟨hE, hF, hI, hUn⟩ ⟨hE2, hF2, hI2, hUn2⟩
  have hUnP : ∀ {ι : Type}, ∀ F : ι → Fin 3 → Prop, (∀ i, P (F i)) → P (fun x => ∃ i, F i x) := hP.2.2.2
  let U : Fin 3 → Prop := fun x => x = 1
  let V : Fin 3 → Prop := fun x => x = 0
  have hOU : O U := Or.inl (by decide)
  have hOV : O' V := Or.inl (by decide)
  have hPU : P U := Or.inl hOU
  have hPV : P V := Or.inr hOV
  have hb : ∀ b : Bool, P (if b then V else U) := by
    intro b
    cases b
    · exact hPU
    · exact hPV
  have hUX0 : P (fun x => ∃ b : Bool, (if b then V else U) x) :=
    hUnP (F := fun b : Bool => if b then V else U) hb
  have heq : (fun x => ∃ b : Bool, (if b then V else U) x) = (fun x : Fin 3 => x = 0 ∨ x = 1) := by
    funext x
    apply propext
    constructor
    · intro hx
      rcases hx with ⟨b, hb⟩
      cases b
      · exact Or.inr hb
      · exact Or.inl hb
    · intro hx
      rcases hx with h0 | h1
      · exact ⟨true, h0⟩
      · exact ⟨false, h1⟩
  rw [heq] at hUX0
  rcases hUX0 with hOUX | hO'UX
  · rcases hOUX with hnot | hfull
    · exact hnot (Or.inl rfl)
    · rcases hfull 2 with h20 | h21
      · exact absurd h20 (by decide)
      · exact absurd h21 (by decide)
  · rcases hO'UX with hnot | hfull
    · exact hnot (Or.inr rfl)
    · rcases hfull 2 with h20 | h21
      · exact absurd h20 (by decide)
      · exact absurd h21 (by decide)
#print axioms topo_006_cert

theorem topo_007_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Closed : (α → Prop) → Prop := fun C => O (fun x => ¬ C x);
  Topo → ∀ U C, O U → Closed C → O (fun x => U x ∧ C x)) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  have hU : O (fun _ : Bool => True) := hF
  have hC : O (fun x : Bool => ¬ (x = false)) := Or.inl (fun h0 => h0 rfl)
  have hUC := hh ⟨hE, hF, hI, hUn⟩ (fun _ : Bool => True) (fun x : Bool => x = false) hU hC
  rcases hUC with hnf | hfull
  · exact hnf ⟨trivial, rfl⟩
  · cases (hfull true).2
#print axioms topo_007_cert

theorem topo_008_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Closed : (α → Prop) → Prop := fun C => O (fun x => ¬ C x);
  Topo → ∀ C D, Closed C → Closed D → Closed (fun x => C x ∧ D x)) := by
  intro α O
  dsimp only
  intro h C D hC hD
  have hbinary : ∀ U V, O U → O V → O (fun x => U x ∨ V x) := by
    intro U V hU hV
    have hb : ∀ b : Bool, O (if b then U else V) := by
      intro b
      cases b
      · exact hV
      · exact hU
    have hu : O (fun x => ∃ b : Bool, (if b then U else V) x) :=
      h.2.2.2 (F := fun b : Bool => if b then U else V) hb
    have heq : (fun x => ∃ b : Bool, (if b then U else V) x) = (fun x => U x ∨ V x) := by
      funext x
      apply propext
      constructor
      · intro hx; rcases hx with ⟨b, hb⟩; cases b
        · exact Or.inr hb
        · exact Or.inl hb
      · intro hx; rcases hx with hUx | hVx
        · exact ⟨true, hUx⟩
        · exact ⟨false, hVx⟩
    rw [heq] at hu
    exact hu
  have heq : (fun x => ¬ (C x ∧ D x)) = (fun x => (fun y => ¬ C y) x ∨ (fun y => ¬ D y) x) := by
    funext x
    apply propext
    constructor
    · intro hx
      by_cases hcx : C x
      · exact Or.inr (fun hdx => hx ⟨hcx, hdx⟩)
      · exact Or.inl hcx
    · intro hx hcd
      rcases hx with hnc | hnd
      · exact hnc hcd.1
      · exact hnd hcd.2
  rw [heq]
  exact hbinary (fun y => ¬ C y) (fun y => ¬ D y) hC hD
#print axioms topo_008_cert

theorem topo_009_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  ∀ A x, A x → Cl A x) := by
  intro α O
  dsimp only
  intro A x hx U hOU hUx
  exact ⟨x, hx, hUx⟩
#print axioms topo_009_cert

theorem topo_010_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  ∀ A B, (∀ x, A x → B x) → ∀ x, Cl A x → Cl B x) := by
  intro α O
  dsimp only
  intro A B hsub x hx U hOU hUx
  rcases hx U hOU hUx with ⟨y, hyA, hyU⟩
  exact ⟨y, hsub y hyA, hyU⟩
#print axioms topo_010_cert

theorem topo_011_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Closed : (α → Prop) → Prop := fun C => O (fun x => ¬ C x);
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  ∀ A x, Closed A → Cl A x → A x) := by
  intro α O
  dsimp only
  intro A x hC hcl
  exact Classical.byContradiction (fun hnotA => by
    have hcl2 := hcl (fun y => ¬ A y) hC hnotA
    rcases hcl2 with ⟨y, hyA, hyNotA⟩
    exact hyNotA hyA)
#print axioms topo_011_cert

theorem topo_012_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  ∀ A x, Cl A x ↔ Cl (fun y => Cl A y) x) := by
  intro α O
  dsimp only
  intro A x
  constructor
  · intro hx U hOU hUx
    rcases hx U hOU hUx with ⟨y, hyA, hyU⟩
    refine ⟨y, ?_, hyU⟩
    intro V hOV hVy
    exact ⟨y, hyA, hVy⟩
  · intro hx U hOU hUx
    rcases hx U hOU hUx with ⟨y, hyCl, hyU⟩
    rcases hyCl U hOU hyU with ⟨z, hzA, hzU⟩
    exact ⟨z, hzA, hzU⟩
#print axioms topo_012_cert

theorem topo_013_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  Topo → ∀ x, ¬ Cl (fun _ => False) x) := by
  intro α O
  dsimp only
  intro h x hcl
  have hfull : O (fun _ : α => True) := h.2.1
  rcases hcl (fun _ : α => True) hfull trivial with ⟨y, hy, _⟩
  exact hy
#print axioms topo_013_cert

theorem topo_014_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  Topo → ∀ A B x, Cl (fun y => A y ∧ B y) x ↔ Cl A x ∧ Cl B x) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let A : Bool → Prop := fun b => b = true
  let B : Bool → Prop := fun b => b = false
  have hA : ∀ U, O U → U false → ∃ y, A y ∧ U y := by
    intro U hOU hUf
    rcases hOU with hnf | hfull
    · exact absurd hUf hnf
    · exact ⟨true, rfl, hfull true⟩
  have hB : ∀ U, O U → U false → ∃ y, B y ∧ U y := by
    intro U hOU hUf
    exact ⟨false, rfl, hUf⟩
  have heq := hh ⟨hE, hF, hI, hUn⟩ A B false
  have hAB : (∀ U, O U → U false → ∃ y, (fun z => A z ∧ B z) y ∧ U y) := heq.mpr ⟨hA, hB⟩
  rcases hAB (fun _ : Bool => True) hF trivial with ⟨y, hABy, _⟩
  rcases hABy with ⟨hyA, hyB⟩
  rw [hyA] at hyB
  cases hyB
#print axioms topo_014_cert

theorem topo_015_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  Topo → ∀ A x, Cl (fun y => ¬ A y) x ↔ ¬ Cl A x) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let A : Bool → Prop := fun b => b = false
  have hL : (∀ U, O U → U false → ∃ y, (fun z => ¬ A z) y ∧ U y) := by
    intro U hOU hUf
    rcases hOU with hnf | hfull
    · exact absurd hUf hnf
    · exact ⟨true, (by intro h0; cases h0), hfull true⟩
  have hclA : (∀ U, O U → U false → ∃ y, A y ∧ U y) := by
    intro U hOU hUf
    exact ⟨false, rfl, hUf⟩
  have heq := hh ⟨hE, hF, hI, hUn⟩ A false
  have hnot : ¬ (∀ U, O U → U false → ∃ y, A y ∧ U y) := heq.mp hL
  exact hnot hclA
#print axioms topo_015_cert

theorem topo_016_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  Topo → ∀ A, O A → O (fun x => Cl A x)) := by
  intro h
  let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x
  have hh := h (α := Fin 3) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Fin 3 => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Fin 3 => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Fin 3 → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i 2
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let A : Fin 3 → Prop := fun x => x = 0
  have hOA : O A := Or.inl (by decide)
  have hclopen := hh ⟨hE, hF, hI, hUn⟩ A hOA
  have hcl2 : (∀ U, O U → U 2 → ∃ y, A y ∧ U y) := by
    intro U hOU hU2
    rcases hOU with hnf | hfull
    · exact absurd hU2 hnf
    · exact ⟨0, rfl, hfull 0⟩
  have hnotcl1 : ¬ (∀ U, O U → U 1 → ∃ y, A y ∧ U y) := by
    intro hcl
    have hU : O (fun y : Fin 3 => y = 1) := Or.inl (by decide)
    rcases hcl (fun y : Fin 3 => y = 1) hU rfl with ⟨y, hyA, hyU⟩
    rw [hyA] at hyU
    exact absurd hyU (by decide)
  rcases hclopen with hnot2 | hfull
  · exact hnot2 hcl2
  · exact hnotcl1 (hfull 1)
#print axioms topo_016_cert

theorem topo_017_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  Topo → ∀ x y, Cl (fun z => z = x) y ↔ y = x) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun x h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun x h => hU x h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun x h => hV x h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, ∀ x, F i x
    · rcases h with ⟨i, hi⟩
      exact Or.inr (fun x => ⟨i, hi x⟩)
    · apply Or.inl
      intro x hx
      rcases hx with ⟨i, hi⟩
      apply h
      refine ⟨i, fun y => ?_⟩
      rcases hFam i with hni | hfull
      · exact absurd hi (hni x)
      · exact absurd ⟨i, hfull⟩ h
  have hcl : (∀ U, O U → U true → ∃ z, z = false ∧ U z) := by
    intro U hOU hUt
    rcases hOU with hnf | hfull
    · exact absurd hUt (hnf true)
    · exact ⟨false, rfl, hfull false⟩
  have heq := hh ⟨hE, hF, hI, hUn⟩ false true
  have hyx : true = false := heq.mp hcl
  cases hyx
#print axioms topo_017_cert

theorem topo_018_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  Topo → ∀ A B x, Cl (fun y => A y ∨ B y) x ↔ Cl A x ∨ Cl B x) := by
  intro α O
  dsimp only
  intro h A B x
  constructor
  · intro hx
    by_cases hA : (∀ U, O U → U x → ∃ y, A y ∧ U y)
    · exact Or.inl hA
    · right
      have hnA : ∃ UA, O UA ∧ UA x ∧ ∀ y, ¬ (A y ∧ UA y) := by
        apply Classical.byContradiction
        intro hno
        apply hA
        intro UA hOUA hUAx
        apply Classical.byContradiction
        intro hnone
        exact hno ⟨UA, hOUA, hUAx, fun y hy => hnone ⟨y, hy⟩⟩
      rcases hnA with ⟨UA, hOUA, hUAx, hdisjA⟩
      intro U hOU hUx
      have hI : O (fun y => U y ∧ UA y) := h.2.2.1 U UA hOU hOUA
      have hIx : (fun y => U y ∧ UA y) x := ⟨hUx, hUAx⟩
      rcases hx (fun y => U y ∧ UA y) hI hIx with ⟨y, hAB, hyU, hyUA⟩
      rcases hAB with hAy | hBy
      · exact absurd ⟨hAy, hyUA⟩ (hdisjA y)
      · exact ⟨y, hBy, hyU⟩
  · intro hx
    rcases hx with hA | hB
    · intro U hOU hUx
      rcases hA U hOU hUx with ⟨y, hyA, hyU⟩
      exact ⟨y, Or.inl hyA, hyU⟩
    · intro U hOU hUx
      rcases hB U hOU hUx with ⟨y, hyB, hyU⟩
      exact ⟨y, Or.inr hyB, hyU⟩
#print axioms topo_018_cert

theorem topo_019_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  ∀ A x, Int A x → A x) := by
  intro α O
  dsimp only
  intro A x hInt
  rcases hInt with ⟨U, hOU, hUx, hUA⟩
  exact hUA x hUx
#print axioms topo_019_cert

theorem topo_020_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  ∀ A B, (∀ x, A x → B x) → ∀ x, Int A x → Int B x) := by
  intro α O
  dsimp only
  intro A B hsub x hInt
  rcases hInt with ⟨U, hOU, hUx, hUA⟩
  exact ⟨U, hOU, hUx, fun y hy => hsub y (hUA y hy)⟩
#print axioms topo_020_cert

theorem topo_021_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  ∀ A x, O A → (Int A x ↔ A x)) := by
  intro α O
  dsimp only
  intro A x hOA
  constructor
  · intro hInt
    rcases hInt with ⟨U, hOU, hUx, hUA⟩
    exact hUA x hUx
  · intro hAx
    exact ⟨A, hOA, hAx, fun y hy => hy⟩
#print axioms topo_021_cert

theorem topo_022_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  ∀ A x, Int A x ↔ Int (fun y => Int A y) x) := by
  intro α O
  dsimp only
  intro A x
  constructor
  · intro hInt
    rcases hInt with ⟨U, hOU, hUx, hUA⟩
    refine ⟨U, hOU, hUx, ?_⟩
    intro y hy
    exact ⟨U, hOU, hy, hUA⟩
  · intro hII
    rcases hII with ⟨V, hOV, hVx, hVInt⟩
    exact hVInt x hVx
#print axioms topo_022_cert

theorem topo_023_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  ∀ A x, Int (fun y => ¬ A y) x ↔ ¬ Cl A x) := by
  intro α O
  dsimp only
  intro A x
  constructor
  · intro hInt hCl
    rcases hInt with ⟨U, hOU, hUx, hUA⟩
    rcases hCl U hOU hUx with ⟨y, hyA, hyU⟩
    exact hUA y hyU hyA
  · intro hnotCl
    apply Classical.byContradiction
    intro hno
    apply hnotCl
    intro U hOU hUx
    apply Classical.byContradiction
    intro hnone
    apply hno
    refine ⟨U, hOU, hUx, fun y hyU => ?_⟩
    intro hyA
    exact hnone ⟨y, hyA, hyU⟩
#print axioms topo_023_cert

theorem topo_024_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  Topo → ∀ A B x, Int (fun y => A y ∧ B y) x ↔ Int A x ∧ Int B x) := by
  intro α O
  dsimp only
  intro h A B x
  constructor
  · intro hInt
    rcases hInt with ⟨U, hOU, hUx, hUAB⟩
    exact ⟨⟨U, hOU, hUx, fun y hy => (hUAB y hy).1⟩,
           ⟨U, hOU, hUx, fun y hy => (hUAB y hy).2⟩⟩
  · intro hPair
    rcases hPair with ⟨hA, hB⟩
    rcases hA with ⟨U, hOU, hUx, hUA⟩
    rcases hB with ⟨V, hOV, hVx, hVB⟩
    refine ⟨fun y => U y ∧ V y, h.2.2.1 U V hOU hOV, ⟨hUx, hVx⟩, ?_⟩
    intro y hy
    exact ⟨hUA y hy.1, hVB y hy.2⟩
#print axioms topo_024_cert

theorem topo_025_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  Topo → ∀ A B x, Int (fun y => A y ∨ B y) x ↔ Int A x ∨ Int B x) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let A : Bool → Prop := fun b => b = true
  let B : Bool → Prop := fun b => b = false
  have hL : (∃ U, O U ∧ U false ∧ ∀ y, U y → A y ∨ B y) := by
    refine ⟨fun _ : Bool => True, hF, trivial, ?_⟩
    intro y hy
    cases y
    · exact Or.inr rfl
    · exact Or.inl rfl
  have hnotIA : ¬ (∃ U, O U ∧ U false ∧ ∀ y, U y → A y) := by
    intro hI
    rcases hI with ⟨U, hOU, hUf, hUA⟩
    rcases hOU with hnf | hfull
    · exact absurd hUf hnf
    · exact absurd (hUA false (hfull false)) (by intro h0; cases h0)
  have hnotIB : ¬ (∃ U, O U ∧ U false ∧ ∀ y, U y → B y) := by
    intro hI
    rcases hI with ⟨U, hOU, hUf, hUB⟩
    rcases hOU with hnf | hfull
    · exact absurd hUf hnf
    · exact absurd (hUB true (hfull true)) (by intro h0; cases h0)
  have heq := hh ⟨hE, hF, hI, hUn⟩ A B false
  rcases heq.mp hL with hA | hB
  · exact hnotIA hA
  · exact hnotIB hB
#print axioms topo_025_cert

theorem topo_026_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Closed : (α → Prop) → Prop := fun C => O (fun x => ¬ C x);
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  Topo → ∀ C, Closed C → Closed (fun x => Int C x)) := by
  intro h
  let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x
  have hh := h (α := Fin 3) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Fin 3 => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Fin 3 => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Fin 3 → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i 2
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let C : Fin 3 → Prop := fun x => x = 0 ∨ x = 2
  have hCclosed : O (fun x => ¬ C x) := Or.inl (by decide)
  have hIntClosed := hh ⟨hE, hF, hI, hUn⟩ C hCclosed
  rcases hIntClosed with hnotX2 | hfull
  · apply hnotX2
    intro hInt2
    rcases hInt2 with ⟨U, hOU, hU2, hUC⟩
    rcases hOU with hnf | hfullU
    · exact absurd hU2 hnf
    · exact absurd (hUC 1 (hfullU 1)) (by decide)
  · have hX0 := hfull 0
    apply hX0
    refine ⟨fun y : Fin 3 => y = 0, Or.inl (by decide), rfl, ?_⟩
    intro y hy
    rw [hy]
    exact Or.inl rfl
#print axioms topo_026_cert

theorem topo_027_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  Topo → ∀ A x, Int (fun y => ¬ A y) x ↔ ¬ Int A x) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let A : Bool → Prop := fun b => b = true
  have hnotIA : ¬ (∃ U, O U ∧ U false ∧ ∀ y, U y → A y) := by
    intro hI
    rcases hI with ⟨U, hOU, hUf, hUA⟩
    rcases hOU with hnf | hfull
    · exact absurd hUf hnf
    · exact absurd (hUA false (hfull false)) (by intro h0; cases h0)
  have hnotComp : ¬ (∃ U, O U ∧ U false ∧ ∀ y, U y → ¬ A y) := by
    intro hI
    rcases hI with ⟨U, hOU, hUf, hUComp⟩
    rcases hOU with hnf | hfull
    · exact absurd hUf hnf
    · exact (hUComp true (hfull true)) rfl
  have heq := hh ⟨hE, hF, hI, hUn⟩ A false
  exact hnotComp (heq.mpr hnotIA)
#print axioms topo_027_cert

theorem topo_028_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  Topo → ∀ A x, Int (fun y => Cl A y) x ↔ Int A x) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let A : Bool → Prop := fun b => b = true
  have hclAll : ∀ y : Bool, ∀ U, O U → U y → ∃ z, A z ∧ U z := by
    intro y U hOU hUy
    cases y
    · rcases hOU with hnf | hfull
      · exact absurd hUy hnf
      · exact ⟨true, rfl, hfull true⟩
    · exact ⟨true, rfl, hUy⟩
  have hL : (∃ U, O U ∧ U false ∧ ∀ y, U y → ∀ V, O V → V y → ∃ z, A z ∧ V z) := by
    refine ⟨fun _ : Bool => True, hF, trivial, ?_⟩
    intro y hy
    exact hclAll y
  have hnotIA : ¬ (∃ U, O U ∧ U false ∧ ∀ y, U y → A y) := by
    intro hI
    rcases hI with ⟨U, hOU, hUf, hUA⟩
    rcases hOU with hnf | hfull
    · exact absurd hUf hnf
    · exact absurd (hUA false (hfull false)) (by intro h0; cases h0)
  have heq := hh ⟨hE, hF, hI, hUn⟩ A false
  exact hnotIA (heq.mp hL)
#print axioms topo_028_cert

theorem topo_029_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Nbhd : α → (α → Prop) → Prop := fun x U => ∃ W, O W ∧ W x ∧ ∀ y, W y → U y;
  ∀ x U, Nbhd x U → U x) := by
  intro α O
  dsimp only
  intro x U hN
  rcases hN with ⟨W, hOW, hWx, hWU⟩
  exact hWU x hWx
#print axioms topo_029_cert

theorem topo_030_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Nbhd : α → (α → Prop) → Prop := fun x U => ∃ W, O W ∧ W x ∧ ∀ y, W y → U y;
  ∀ U x, O U → U x → Nbhd x U) := by
  intro α O
  dsimp only
  intro U x hOU hUx
  exact ⟨U, hOU, hUx, fun y hy => hy⟩
#print axioms topo_030_cert

theorem topo_031_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Nbhd : α → (α → Prop) → Prop := fun x U => ∃ W, O W ∧ W x ∧ ∀ y, W y → U y;
  ∀ x U V, Nbhd x U → (∀ y, U y → V y) → Nbhd x V) := by
  intro α O
  dsimp only
  intro x U V hN hUV
  rcases hN with ⟨W, hOW, hWx, hWU⟩
  exact ⟨W, hOW, hWx, fun y hy => hUV y (hWU y hy)⟩
#print axioms topo_031_cert

theorem topo_032_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Nbhd : α → (α → Prop) → Prop := fun x U => ∃ W, O W ∧ W x ∧ ∀ y, W y → U y;
  Topo → ∀ x U V, Nbhd x U → Nbhd x V → Nbhd x (fun y => U y ∧ V y)) := by
  intro α O
  dsimp only
  intro h x U V hU hV
  rcases hU with ⟨W1, hO1, hx1, hW1U⟩
  rcases hV with ⟨W2, hO2, hx2, hW2V⟩
  refine ⟨fun y => W1 y ∧ W2 y, h.2.2.1 W1 W2 hO1 hO2, ⟨hx1, hx2⟩, ?_⟩
  intro y hy
  exact ⟨hW1U y hy.1, hW2V y hy.2⟩
#print axioms topo_032_cert

theorem topo_033_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  let Nbhd : α → (α → Prop) → Prop := fun x U => ∃ W, O W ∧ W x ∧ ∀ y, W y → U y;
  ∀ A x, Int A x ↔ ∃ U, Nbhd x U ∧ ∀ y, U y → A y) := by
  intro α O
  dsimp only
  intro A x
  constructor
  · intro hInt
    rcases hInt with ⟨U, hOU, hUx, hUA⟩
    exact ⟨U, ⟨U, hOU, hUx, fun y hy => hy⟩, hUA⟩
  · intro hEx
    rcases hEx with ⟨U, hN, hUA⟩
    rcases hN with ⟨W, hOW, hWx, hWU⟩
    exact ⟨W, hOW, hWx, fun y hy => hUA y (hWU y hy)⟩
#print axioms topo_033_cert

theorem topo_034_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  Topo → ∀ A, O A ↔ ∀ x, A x → Int A x) := by
  intro α O
  dsimp only
  intro h A
  constructor
  · intro hOA x hx
    exact ⟨A, hOA, hx, fun y hy => hy⟩
  · intro hAll
    classical
    let F : α → α → Prop := fun x =>
      if hx : A x then Classical.choose (hAll x hx) else fun _ => False
    have hFO : ∀ x, O (F x) := by
      intro x
      by_cases hx : A x
      · have hspec := Classical.choose_spec (hAll x hx)
        dsimp [F]
        rw [dif_pos hx]
        exact hspec.1
      · dsimp [F]
        rw [dif_neg hx]
        exact h.1
    have hu := h.2.2.2 (F := F) hFO
    have heq : (fun y => ∃ x, F x y) = A := by
      funext y
      apply propext
      constructor
      · intro hy
        rcases hy with ⟨x, hxy⟩
        by_cases hx : A x
        · have hsub := (Classical.choose_spec (hAll x hx)).2.2
          apply hsub y
          dsimp [F] at hxy
          rw [dif_pos hx] at hxy
          exact hxy
        · dsimp [F] at hxy
          rw [dif_neg hx] at hxy
          exact False.elim hxy
      · intro hy
        refine ⟨y, ?_⟩
        dsimp [F]
        rw [dif_pos hy]
        exact (Classical.choose_spec (hAll y hy)).2.1
    rw [heq] at hu
    exact hu
#print axioms topo_034_cert

theorem topo_035_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Nbhd : α → (α → Prop) → Prop := fun x U => ∃ W, O W ∧ W x ∧ ∀ y, W y → U y;
  ∀ x U, Nbhd x U → O U) := by
  intro h
  let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x
  have hh := h (α := Fin 3) (O := O)
  dsimp only at hh
  let W : Fin 3 → Prop := fun y => y = 0
  let U : Fin 3 → Prop := fun y => y = 0 ∨ y = 2
  have hOW : O W := Or.inl (by decide)
  have hsub : ∀ y, W y → U y := by
    intro y hy
    rw [hy]
    exact Or.inl rfl
  have hN : (∃ W, O W ∧ W 0 ∧ ∀ y, W y → U y) := ⟨W, hOW, rfl, hsub⟩
  have hOU := hh 0 U hN
  rcases hOU with hnf | hfull
  · exact hnf (Or.inr rfl)
  · rcases hfull 1 with h10 | h12
    · exact absurd h10 (by decide)
    · exact absurd h12 (by decide)
#print axioms topo_035_cert

theorem topo_036_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Nbhd : α → (α → Prop) → Prop := fun x U => ∃ W, O W ∧ W x ∧ ∀ y, W y → U y;
  ∀ x y U, Nbhd x U → U y → Nbhd y U) := by
  intro h
  let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x
  have hh := h (α := Fin 3) (O := O)
  dsimp only at hh
  let W : Fin 3 → Prop := fun z => z = 0
  let U : Fin 3 → Prop := fun z => z = 0 ∨ z = 2
  have hOW : O W := Or.inl (by decide)
  have hsub : ∀ z, W z → U z := by
    intro z hz
    rw [hz]
    exact Or.inl rfl
  have hN0 : (∃ W, O W ∧ W 0 ∧ ∀ z, W z → U z) := ⟨W, hOW, rfl, hsub⟩
  have hU2 : U 2 := Or.inr rfl
  have hN2 := hh 0 2 U hN0 hU2
  rcases hN2 with ⟨W2, hOW2, hW2, hsubW2⟩
  rcases hOW2 with hnf | hfull
  · exact hnf hW2
  · rcases hsubW2 1 (hfull 1) with h10 | h12
    · exact absurd h10 (by decide)
    · exact absurd h12 (by decide)
#print axioms topo_036_cert

theorem topo_037_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Nbhd : α → (α → Prop) → Prop := fun x U => ∃ W, O W ∧ W x ∧ ∀ y, W y → U y;
  Topo → ∀ U, O U → ∀ x, Nbhd x U) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let U : Bool → Prop := fun b => b = true
  have hOU : O U := Or.inl (by decide)
  have hNfalse := hh ⟨hE, hF, hI, hUn⟩ U hOU false
  rcases hNfalse with ⟨W, hOW, hWfalse, hWU⟩
  have hUfalse : U false := hWU false hWfalse
  cases hUfalse
#print axioms topo_037_cert

theorem topo_038_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Cont : Prop := ∀ U, O U → O (fun x => U x);
  Cont) := by
  intro α O
  dsimp only
  intro U hOU
  exact hOU
#print axioms topo_038_cert

theorem topo_039_cert : (∀ {α β γ : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop)
    (S : (γ → Prop) → Prop) (f : α → β) (g : β → γ),
  let Contf : Prop := ∀ U, T U → O (fun x => U (f x));
  let Contg : Prop := ∀ U, S U → T (fun y => U (g y));
  let ContComp : Prop := ∀ U, S U → O (fun x => U (g (f x)));
  Contf → Contg → ContComp) := by
  intro α β γ O T S f g
  dsimp only
  intro hf hg U hSU
  exact hf (fun y : β => U (g y)) (hg U hSU)
#print axioms topo_039_cert

theorem topo_040_cert : (∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (a : β),
  let TopoO : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let ContConst : Prop := ∀ U, T U → O (fun _ : α => U a);
  TopoO → ContConst) := by
  intro α β O T a
  dsimp only
  intro h U hTU
  by_cases hUa : U a
  · have heq : (fun _ : α => U a) = (fun _ : α => True) := by
      funext x
      apply propext
      constructor
      · intro _; trivial
      · intro _; exact hUa
    rw [heq]
    exact h.2.1
  · have heq : (fun _ : α => U a) = (fun _ : α => False) := by
      funext x
      apply propext
      constructor
      · intro hu; exact absurd hu hUa
      · intro hf; cases hf
    rw [heq]
    exact h.1
#print axioms topo_040_cert

theorem topo_041_cert : (∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (f : α → β),
  let ClosedO : (α → Prop) → Prop := fun C => O (fun x => ¬ C x);
  let ClosedT : (β → Prop) → Prop := fun C => T (fun y => ¬ C y);
  let Cont : Prop := ∀ U, T U → O (fun x => U (f x));
  Cont → ∀ C, ClosedT C → ClosedO (fun x => C (f x))) := by
  intro α β O T f
  dsimp only
  intro hf C hC
  exact hf (fun y : β => ¬ C y) hC
#print axioms topo_041_cert

theorem topo_042_cert : (∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (f : α → β),
  let ClO : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ z, A z ∧ U z;
  let ClT : (β → Prop) → β → Prop := fun B y => ∀ V, T V → V y → ∃ w, B w ∧ V w;
  let Cont : Prop := ∀ U, T U → O (fun x => U (f x));
  Cont → ∀ A x, ClO A x → ClT (fun y => ∃ z, A z ∧ f z = y) (f x)) := by
  intro α β O T f
  dsimp only
  intro hf A x hx V hTV hVfx
  have hpre : O (fun z : α => V (f z)) := hf V hTV
  have hprex : (fun z : α => V (f z)) x := hVfx
  rcases hx (fun z : α => V (f z)) hpre hprex with ⟨z, hAz, hVfz⟩
  exact ⟨f z, ⟨z, hAz, rfl⟩, hVfz⟩
#print axioms topo_042_cert

theorem topo_043_cert : (∀ {α β : Type} (O : (α → Prop) → Prop) (f : α → β),
  let TopoO : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Indis : (β → Prop) → Prop := fun U => (∀ y, ¬ U y) ∨ (∀ y, U y);
  let Cont : Prop := ∀ U, Indis U → O (fun x => U (f x));
  TopoO → Cont) := by
  intro α β O f
  dsimp only
  intro h U hU
  rcases hU with hnone | hall
  · have heq : (fun x : α => U (f x)) = (fun _ : α => False) := by
      funext x
      apply propext
      constructor
      · intro hu; exact hnone (f x) hu
      · intro hf; cases hf
    rw [heq]
    exact h.1
  · have heq : (fun x : α => U (f x)) = (fun _ : α => True) := by
      funext x
      apply propext
      constructor
      · intro _; trivial
      · intro _; exact hall (f x)
    rw [heq]
    exact h.2.1
#print axioms topo_043_cert

theorem topo_044_cert : (∀ {α β : Type} (O O' : (α → Prop) → Prop) (T : (β → Prop) → Prop)
    (f : α → β),
  let ContO : Prop := ∀ U, T U → O (fun x => U (f x));
  let ContO' : Prop := ∀ U, T U → O' (fun x => U (f x));
  (∀ U, O U → O' U) → ContO → ContO') := by
  intro α β O O' T f
  dsimp only
  intro hsub hc U hTU
  exact hsub (fun x => U (f x)) (hc U hTU)
#print axioms topo_044_cert

theorem topo_045_cert : (∀ {α β : Type} (O : (α → Prop) → Prop) (T T' : (β → Prop) → Prop)
    (f : α → β),
  let ContT : Prop := ∀ U, T U → O (fun x => U (f x));
  let ContT' : Prop := ∀ U, T' U → O (fun x => U (f x));
  (∀ U, T' U → T U) → ContT → ContT') := by
  intro α β O T T' f
  dsimp only
  intro hsub hc U hTU
  exact hc U (hsub U hTU)
#print axioms topo_045_cert

theorem topo_046_cert : ¬ (∀ {α β γ : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop)
    (S : (γ → Prop) → Prop) (f : α → β) (g : β → γ),
  let Contf : Prop := ∀ U, T U → O (fun x => U (f x));
  let Contg : Prop := ∀ U, S U → T (fun y => U (g y));
  let ContComp : Prop := ∀ U, S U → O (fun x => U (g (f x)));
  Contg → ContComp) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  let T : (Bool → Prop) → Prop := fun _ => True
  let S : (Bool → Prop) → Prop := fun _ => True
  have hh := h (α := Bool) (β := Bool) (γ := Bool) (O := O) (T := T) (S := S)
    (f := fun x : Bool => x) (g := fun x : Bool => x)
  dsimp only at hh
  have hcontg : ∀ U, S U → T (fun y : Bool => U y) := by
    intro U hU
    trivial
  have hcomp := hh hcontg
  have hbad := hcomp (fun b : Bool => b = true) trivial
  rcases hbad with hnf | hfull
  · exact hnf true rfl
  · exact absurd (hfull false) (by intro h0; cases h0)
#print axioms topo_046_cert

theorem topo_047_cert : ¬ (∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (f : α → β),
  let TopoO : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let TopoT : Prop := (T (fun _ => False)) ∧
    (T (fun _ => True)) ∧
    (∀ U V, T U → T V → T (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → β → Prop, (∀ i, T (F i)) → T (fun x => ∃ i, F i x));
  let Cont : Prop := ∀ U, T U → O (fun x => U (f x));
  TopoO → TopoT → Cont → ∀ U, O U → T (fun y => ∃ x, U x ∧ f x = y)) := by
  intro h
  let O : (Bool → Prop) → Prop := fun _ => True
  let T : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (β := Bool) (O := O) (T := T) (f := fun x : Bool => x)
  dsimp only at hh
  have hE : T (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : T (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, T U → T V → T (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, T (F i)) → T (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  have hcont : ∀ U, T U → O (fun x : Bool => U x) := by
    intro U hTU; trivial
  let U : Bool → Prop := fun b => b = false
  have hres := hh ⟨trivial, trivial, by intro U V hU hV; trivial, by intro ι F hF; trivial⟩
    ⟨hE, hF, hI, hUn⟩ hcont U trivial
  rcases hres with hnot | hfull
  · exact hnot ⟨false, rfl, rfl⟩
  · rcases hfull true with ⟨x, hx1, hx2⟩
    rw [hx1] at hx2
    exact absurd hx2 (by intro h0; cases h0)
#print axioms topo_047_cert

theorem topo_048_cert : ¬ (∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop)
    (f : α → β) (g : β → α),
  let Contf : Prop := ∀ U, T U → O (fun x => U (f x));
  let Contg : Prop := ∀ U, O U → T (fun y => U (g y));
  Contf → (∀ x, g (f x) = x) → (∀ y, f (g y) = y) → Contg) := by
  intro h
  let O : (Bool → Prop) → Prop := fun _ => True
  let T : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (β := Bool) (O := O) (T := T)
    (f := fun x : Bool => x) (g := fun y : Bool => y)
  dsimp only at hh
  have hcontf : ∀ U, T U → O (fun x : Bool => U x) := by
    intro U hTU; trivial
  have hg := hh hcontf (fun x : Bool => rfl) (fun y : Bool => rfl)
  have hbad := hg (fun b : Bool => b = false) trivial
  rcases hbad with hnf | hfull
  · exact hnf rfl
  · exact absurd (hfull true) (by intro h0; cases h0)
#print axioms topo_048_cert

theorem topo_049_cert : ¬ (∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (f : α → β),
  let TopoO : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let TopoT : Prop := (T (fun _ => False)) ∧
    (T (fun _ => True)) ∧
    (∀ U V, T U → T V → T (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → β → Prop, (∀ i, T (F i)) → T (fun x => ∃ i, F i x));
  TopoO → TopoT → ∀ U, T U → O (fun x => U (f x))) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  let T : (Bool → Prop) → Prop := fun _ => True
  have hh := h (α := Bool) (β := Bool) (O := O) (T := T) (f := fun x : Bool => x)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let U : Bool → Prop := fun b => b = false
  have hres := hh ⟨hE, hF, hI, hUn⟩
    ⟨trivial, trivial, by intro U V hU hV; trivial, by intro ι F hF; trivial⟩ U trivial
  rcases hres with hnot | hfull
  · exact hnot rfl
  · exact absurd (hfull true) (by intro h0; cases h0)
#print axioms topo_049_cert

theorem topo_050_cert : ¬ (∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (f : α → β),
  let TopoO : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let TopoT : Prop := (T (fun _ => False)) ∧
    (T (fun _ => True)) ∧
    (∀ U V, T U → T V → T (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → β → Prop, (∀ i, T (F i)) → T (fun x => ∃ i, F i x));
  let Cont : Prop := ∀ U, T U → O (fun x => U (f x));
  TopoO → TopoT → Cont → ∀ U, O (fun x => U (f x)) → T U) := by
  intro h
  let O : (Bool → Prop) → Prop := fun _ => True
  let T : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (β := Bool) (O := O) (T := T) (f := fun _ : Bool => false)
  dsimp only at hh
  have hE : T (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : T (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, T U → T V → T (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, T (F i)) → T (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  have hcont : ∀ U, T U → O (fun x : Bool => U false) := by
    intro U hTU; trivial
  let U : Bool → Prop := fun b => b = false
  have hres := hh ⟨trivial, trivial, by intro U V hU hV; trivial, by intro ι F hF; trivial⟩
    ⟨hE, hF, hI, hUn⟩ hcont U trivial
  rcases hres with hnot | hfull
  · exact hnot rfl
  · exact absurd (hfull true) (by intro h0; cases h0)
#print axioms topo_050_cert

theorem topo_051_cert : ¬ (∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (a : β),
  let ContConst : Prop := ∀ U, T U → O (fun _ : α => U a);
  ContConst) := by
  intro h
  let O : (Bool → Prop) → Prop := fun _ => False
  let T : (Bool → Prop) → Prop := fun _ => True
  have hh := h (α := Bool) (β := Bool) (O := O) (T := T) (a := true)
  dsimp only at hh
  have hbad := hh (fun _ : Bool => True) trivial
  exact hbad
#print axioms topo_051_cert

theorem topo_052_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let T1 : Prop := ∀ x y, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y;
  let T2 : Prop := ∀ x y, x ≠ y → ∃ U V, O U ∧ O V ∧ U x ∧ V y ∧ ∀ z, ¬ (U z ∧ V z);
  T2 → T1) := by
  intro α O
  dsimp only
  intro hT2 x y hne
  rcases hT2 x y hne with ⟨U, V, hOU, hOV, hUx, hVy, hdisj⟩
  refine ⟨U, hOU, hUx, ?_⟩
  intro hUy
  exact hdisj y ⟨hUy, hVy⟩
#print axioms topo_052_cert

theorem topo_053_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let T0 : Prop := ∀ x y, x ≠ y → (∃ U, O U ∧ U x ∧ ¬ U y) ∨ (∃ U, O U ∧ U y ∧ ¬ U x);
  let T1 : Prop := ∀ x y, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y;
  T1 → T0) := by
  intro α O
  dsimp only
  intro hT1 x y hne
  rcases hT1 x y hne with ⟨U, hOU, hUx, hnotUy⟩
  exact Or.inl ⟨U, hOU, hUx, hnotUy⟩
#print axioms topo_053_cert

theorem topo_054_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let T1 : Prop := ∀ x y, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y;
  T1 → ∀ x y, (∀ U, O U → U x → U y) → x = y) := by
  intro α O
  dsimp only
  intro hT1 x y hspec
  exact Classical.byContradiction (fun hne => by
    rcases hT1 x y hne with ⟨U, hOU, hUx, hnotUy⟩
    exact hnotUy (hspec U hOU hUx))
#print axioms topo_054_cert

theorem topo_055_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let T2 : Prop := ∀ x y, x ≠ y → ∃ U V, O U ∧ O V ∧ U x ∧ V y ∧ ∀ z, ¬ (U z ∧ V z);
  T2 → ∀ x y, (∀ U V, O U → O V → U x → V y → ∃ z, U z ∧ V z) → x = y) := by
  intro α O
  dsimp only
  intro hT2 x y hinter
  exact Classical.byContradiction (fun hne => by
    rcases hT2 x y hne with ⟨U, V, hOU, hOV, hUx, hVy, hdisj⟩
    rcases hinter U V hOU hOV hUx hVy with ⟨z, hUz, hVz⟩
    exact hdisj z ⟨hUz, hVz⟩)
#print axioms topo_055_cert

theorem topo_056_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let T0 : Prop := ∀ x y, x ≠ y → (∃ U, O U ∧ U x ∧ ¬ U y) ∨ (∃ U, O U ∧ U y ∧ ¬ U x);
  let Reg : Prop := ∀ (C : α → Prop) (x : α), O (fun z => ¬ C z) → ¬ C x → ∃ U V, O U ∧ O V ∧ U x ∧ (∀ z, C z → V z) ∧ (∀ z, ¬ (U z ∧ V z));
  let T2 : Prop := ∀ x y, x ≠ y → ∃ U V, O U ∧ O V ∧ U x ∧ V y ∧ ∀ z, ¬ (U z ∧ V z);
  T0 → Reg → T2) := by
  intro α O
  dsimp only
  intro hT0 hReg x y hne
  have key : ∀ a b U, O U → U a → ¬ U b → ∃ A B, O A ∧ O B ∧ A a ∧ B b ∧ ∀ z, ¬ (A z ∧ B z) := by
    intro a b U hOU hUa hnotUb
    let C : α → Prop := fun z => ¬ U z
    have hCopen : O (fun z => ¬ C z) := by
      have heq : (fun z : α => ¬ C z) = U := by
        funext z
        apply propext
        constructor
        · intro hnn
          exact Classical.byContradiction (fun hnu => hnn hnu)
        · intro hu hnu
          exact hnu hu
      rw [heq]
      exact hOU
    have hnotCa : ¬ C a := fun hca => hca hUa
    rcases hReg C a hCopen hnotCa with ⟨A, B, hOA, hOB, hAa, hCB, hdisj⟩
    refine ⟨A, B, hOA, hOB, hAa, ?_, hdisj⟩
    have hCb : C b := hnotUb
    exact hCB b hCb
  rcases hT0 x y hne with hxy | hyx
  · rcases hxy with ⟨U, hOU, hUx, hnotUy⟩
    rcases key x y U hOU hUx hnotUy with ⟨A, B, hOA, hOB, hAx, hBy, hdisj⟩
    exact ⟨A, B, hOA, hOB, hAx, hBy, hdisj⟩
  · rcases hyx with ⟨U, hOU, hUy, hnotUx⟩
    rcases key y x U hOU hUy hnotUx with ⟨A, B, hOA, hOB, hAy, hBx, hdisj⟩
    exact ⟨B, A, hOB, hOA, hBx, hAy, fun z hz => hdisj z ⟨hz.2, hz.1⟩⟩
#print axioms topo_056_cert

theorem topo_057_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let T2 : Prop := ∀ x y, x ≠ y → ∃ U V, O U ∧ O V ∧ U x ∧ V y ∧ ∀ z, ¬ (U z ∧ V z);
  (∀ U, O U) → T2) := by
  intro α O
  dsimp only
  intro hAll x y hne
  refine ⟨fun z => z = x, fun z => z = y, hAll (fun z => z = x), hAll (fun z => z = y), rfl, rfl, ?_⟩
  intro z hz
  exact hne (hz.1.symm.trans hz.2)
#print axioms topo_057_cert

theorem topo_058_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let T1 : Prop := ∀ x y, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y;
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  T1 → ∀ x y, Cl (fun z => z = x) y ↔ y = x) := by
  intro α O
  dsimp only
  intro hT1 x y
  constructor
  · intro hcl
    exact Classical.byContradiction (fun hne => by
      rcases hT1 y x hne with ⟨U, hOU, hUy, hnotUx⟩
      rcases hcl U hOU hUy with ⟨z, hzx, hzU⟩
      rw [hzx] at hzU
      exact hnotUx hzU)
  · intro hyx
    rw [hyx]
    intro U hOU hUx
    exact ⟨x, rfl, hUx⟩
#print axioms topo_058_cert

theorem topo_059_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let T0 : Prop := ∀ x y, x ≠ y → (∃ U, O U ∧ U x ∧ ¬ U y) ∨ (∃ U, O U ∧ U y ∧ ¬ U x);
  let T1 : Prop := ∀ x y, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y;
  T0 → T1) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  have hT0 : ∀ x y : Bool, x ≠ y → (∃ U, O U ∧ U x ∧ ¬ U y) ∨ (∃ U, O U ∧ U y ∧ ¬ U x) := by
    intro x y hne
    cases x <;> cases y
    · exact absurd rfl hne
    · exact Or.inr ⟨fun b : Bool => b = true, Or.inl (by decide), rfl, by decide⟩
    · exact Or.inl ⟨fun b : Bool => b = true, Or.inl (by decide), rfl, by decide⟩
    · exact absurd rfl hne
  have hT1 := hh hT0
  rcases hT1 false true (by decide) with ⟨U, hOU, hUfalse, hnotUtrue⟩
  rcases hOU with hnf | hfull
  · exact hnf hUfalse
  · exact hnotUtrue (hfull true)
#print axioms topo_059_cert

theorem topo_060_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let T0 : Prop := ∀ x y, x ≠ y → (∃ U, O U ∧ U x ∧ ¬ U y) ∨ (∃ U, O U ∧ U y ∧ ¬ U x);
  let T2 : Prop := ∀ x y, x ≠ y → ∃ U V, O U ∧ O V ∧ U x ∧ V y ∧ ∀ z, ¬ (U z ∧ V z);
  T0 → T2) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  have hT0 : ∀ x y : Bool, x ≠ y → (∃ U, O U ∧ U x ∧ ¬ U y) ∨ (∃ U, O U ∧ U y ∧ ¬ U x) := by
    intro x y hne
    cases x <;> cases y
    · exact absurd rfl hne
    · exact Or.inr ⟨fun b : Bool => b = true, Or.inl (by decide), rfl, by decide⟩
    · exact Or.inl ⟨fun b : Bool => b = true, Or.inl (by decide), rfl, by decide⟩
    · exact absurd rfl hne
  have hT2 := hh hT0
  rcases hT2 false true (by decide) with ⟨U, V, hOU, hOV, hUf, hVt, hdisj⟩
  rcases hOU with hnf | hfull
  · exact hnf hUf
  · exact hdisj true ⟨hfull true, hVt⟩
#print axioms topo_060_cert

theorem topo_061_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Reg : Prop := ∀ (C : α → Prop) (x : α), O (fun z => ¬ C z) → ¬ C x → ∃ U V, O U ∧ O V ∧ U x ∧ (∀ z, C z → V z) ∧ (∀ z, ¬ (U z ∧ V z));
  (∀ U, O U) → Reg) := by
  intro α O
  dsimp only
  intro hAll C x hC hnotCx
  refine ⟨fun z => z = x, C, hAll (fun z => z = x), hAll C, rfl, ?_, ?_⟩
  · intro z hz
    exact hz
  · intro z hz
    rw [hz.1] at hz
    exact hnotCx hz.2
#print axioms topo_061_cert

theorem topo_062_cert : (∀ {α : Type} (O : (α → Prop) → Prop),
  let Norm : Prop := ∀ (C D : α → Prop), O (fun z => ¬ C z) → O (fun z => ¬ D z) → (∀ z, ¬ (C z ∧ D z)) → ∃ U V, O U ∧ O V ∧ (∀ z, C z → U z) ∧ (∀ z, D z → V z) ∧ (∀ z, ¬ (U z ∧ V z));
  (∀ U, O U) → Norm) := by
  intro α O
  dsimp only
  intro hAll C D hC hD hdisj
  exact ⟨C, D, hAll C, hAll D, fun z hz => hz, fun z hz => hz, hdisj⟩
#print axioms topo_062_cert

theorem topo_063_cert : (∀ {α : Type} (p : α),
  let O : (α → Prop) → Prop := fun U => ¬ U p ∨ ∀ x, U x;
  let Norm : Prop := ∀ (C D : α → Prop), O (fun z => ¬ C z) → O (fun z => ¬ D z) → (∀ z, ¬ (C z ∧ D z)) → ∃ U V, O U ∧ O V ∧ (∀ z, C z → U z) ∧ (∀ z, D z → V z) ∧ (∀ z, ¬ (U z ∧ V z));
  Norm) := by
  intro α p
  dsimp only
  intro C D hOC hOD hdisj
  by_cases hCp : C p
  · have hDempty : ∀ z, ¬ D z := by
      rcases hOD with hnnD | hemptyD
      · have hDp : D p := Classical.byContradiction (fun hnp => hnnD hnp)
        exact False.elim (hdisj p ⟨hCp, hDp⟩)
      · exact hemptyD
    refine ⟨fun _ : α => True, fun _ : α => False, ?_, ?_, ?_, ?_, ?_⟩
    · exact Or.inr (fun _ => trivial)
    · exact Or.inl (fun h => h)
    · intro z hz; trivial
    · intro z hz; exact hDempty z hz
    · intro z hz; exact hz.2
  · have hCempty : ∀ z, ¬ C z := by
      rcases hOC with hnnC | hemptyC
      · exact False.elim (hnnC hCp)
      · exact hemptyC
    refine ⟨fun _ : α => False, fun _ : α => True, ?_, ?_, ?_, ?_, ?_⟩
    · exact Or.inl (fun h => h)
    · exact Or.inr (fun _ => trivial)
    · intro z hz; exact hCempty z hz
    · intro z hz; trivial
    · intro z hz; exact hz.1
#print axioms topo_063_cert

theorem topo_064_cert : (∀ {α : Type} (p : α),
  let O : (α → Prop) → Prop := fun U => ¬ U p ∨ ∀ x, U x;
  let T0 : Prop := ∀ x y, x ≠ y → (∃ U, O U ∧ U x ∧ ¬ U y) ∨ (∃ U, O U ∧ U y ∧ ¬ U x);
  T0) := by
  intro α p
  dsimp only
  intro x y hne
  by_cases hxp : x = p
  · have hyp : ¬ y = p := by
      intro hyp
      exact hne (hxp.trans hyp.symm)
    refine Or.inr ⟨fun z => z = y, ?_, rfl, ?_⟩
    · exact Or.inl (fun h => hyp h.symm)
    · intro hxy
      exact hne hxy
  · refine Or.inl ⟨fun z => z = x, ?_, rfl, ?_⟩
    · exact Or.inl (fun h => hxp h.symm)
    · intro hyx
      exact hne hyx.symm
#print axioms topo_064_cert

theorem topo_065_cert : (∀ {α : Type} (p : α),
  let O : (α → Prop) → Prop := fun U => U p ∨ ∀ x, ¬ U x;
  let T0 : Prop := ∀ x y, x ≠ y → (∃ U, O U ∧ U x ∧ ¬ U y) ∨ (∃ U, O U ∧ U y ∧ ¬ U x);
  T0) := by
  intro α p
  dsimp only
  intro x y hne
  by_cases hxp : x = p
  · refine Or.inl ⟨fun z => z = p, Or.inl rfl, hxp, ?_⟩
    intro hyp
    exact hne (hxp.trans hyp.symm)
  · by_cases hyp : y = p
    · exact Or.inr ⟨fun z => z = p, Or.inl rfl, hyp, hxp⟩
    · refine Or.inl ⟨fun z => z = p ∨ z = x, Or.inl (Or.inl rfl), Or.inr rfl, ?_⟩
      intro h
      rcases h with hpy | hyx
      · exact hyp hpy
      · exact hne hyx.symm
#print axioms topo_065_cert

theorem topo_066_cert : (∀ {α : Type} (p : α),
  let O : (α → Prop) → Prop := fun U => ¬ U p ∨ ∀ x, U x;
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  Topo) := by
  intro α p
  dsimp only
  refine ⟨Or.inl (fun h => h), Or.inr (fun _ => trivial), ?_, ?_⟩
  · intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  · intro ι F hFam
    by_cases h : ∃ i, F i p
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
#print axioms topo_066_cert

theorem topo_067_cert : (∀ {α : Type} (p : α),
  let O : (α → Prop) → Prop := fun U => U p ∨ ∀ x, ¬ U x;
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  Topo) := by
  intro α p
  dsimp only
  refine ⟨Or.inr (fun x h => h), Or.inl trivial, ?_, ?_⟩
  · intro U V hU hV
    rcases hU with hUp | hUe
    · rcases hV with hVp | hVe
      · exact Or.inl ⟨hUp, hVp⟩
      · exact Or.inr (fun x hx => hVe x hx.2)
    · exact Or.inr (fun x hx => hUe x hx.1)
  · intro ι F hFam
    by_cases h : ∃ i, F i p
    · exact Or.inl h
    · refine Or.inr ?_
      intro x hx
      rcases hx with ⟨i, hi⟩
      rcases hFam i with hip | hempty
      · exact h ⟨i, hip⟩
      · exact hempty x hi
#print axioms topo_067_cert

theorem topo_068_cert : (∀ {α : Type},
  let O : (α → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x);
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  Topo) := by
  intro α
  dsimp only
  refine ⟨Or.inl (fun x h => h), Or.inr (fun _ => trivial), ?_, ?_⟩
  · intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun x hx => hU x hx.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun x hx => hV x hx.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  · intro ι F hFam
    by_cases h : ∃ i, ∀ x, F i x
    · rcases h with ⟨i, hi⟩
      exact Or.inr (fun x => ⟨i, hi x⟩)
    · refine Or.inl ?_
      intro x hx
      rcases hx with ⟨i, hi⟩
      apply h
      refine ⟨i, fun y => ?_⟩
      rcases hFam i with hni | hfull
      · exact absurd hi (hni x)
      · exact absurd ⟨i, hfull⟩ h
#print axioms topo_068_cert

theorem topo_069_cert : (∀ (O : (Bool → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let T1 : Prop := ∀ x y, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y;
  Topo → T1 → ∀ U, O U) := by
  intro O
  dsimp only
  intro hTop hT1 U
  have hOpenFalse : O (fun z : Bool => z = false) := by
    rcases hT1 false true (by decide) with ⟨W, hOW, hWf, hnotWt⟩
    have heq : (fun z : Bool => z = false) = W := by
      funext z
      apply propext
      constructor
      · intro hz
        rw [hz]
        exact hWf
      · intro hWz
        cases z
        · rfl
        · exact absurd hWz hnotWt
    rw [heq]
    exact hOW
  have hOpenTrue : O (fun z : Bool => z = true) := by
    rcases hT1 true false (by decide) with ⟨W, hOW, hWt, hnotWf⟩
    have heq : (fun z : Bool => z = true) = W := by
      funext z
      apply propext
      constructor
      · intro hz
        rw [hz]
        exact hWt
      · intro hWz
        cases z
        · exact absurd hWz hnotWf
        · rfl
    rw [heq]
    exact hOW
  by_cases hf : U false
  · by_cases ht : U true
    · have heq : U = (fun _ : Bool => True) := by
        funext z
        apply propext
        cases z
        · exact ⟨fun _ => trivial, fun _ => hf⟩
        · exact ⟨fun _ => trivial, fun _ => ht⟩
      rw [heq]
      exact hTop.2.1
    · have heq : U = (fun z : Bool => z = false) := by
        funext z
        apply propext
        cases z
        · exact ⟨fun _ => rfl, fun _ => hf⟩
        · exact ⟨fun hu => absurd hu ht, fun hz => absurd hz (by decide)⟩
      rw [heq]
      exact hOpenFalse
  · by_cases ht : U true
    · have heq : U = (fun z : Bool => z = true) := by
        funext z
        apply propext
        cases z
        · exact ⟨fun hu => absurd hu hf, fun hz => absurd hz (by decide)⟩
        · exact ⟨fun _ => rfl, fun _ => ht⟩
      rw [heq]
      exact hOpenTrue
    · have heq : U = (fun _ : Bool => False) := by
        funext z
        apply propext
        cases z
        · exact ⟨fun hu => absurd hu hf, fun hf0 => False.elim hf0⟩
        · exact ⟨fun hu => absurd hu ht, fun hf0 => False.elim hf0⟩
      rw [heq]
      exact hTop.1
#print axioms topo_069_cert

theorem topo_070_cert : (∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (f : α → β),
  let TopoT : Prop := (T (fun _ => False)) ∧
    (T (fun _ => True)) ∧
    (∀ U V, T U → T V → T (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → β → Prop, (∀ i, T (F i)) → T (fun x => ∃ i, F i x));
  let Cont : Prop := ∀ U, T U → O (fun x => U (f x));
  TopoT → Cont → ∀ U V, T U → T V → O (fun x => U (f x) ∧ V (f x))) := by
  intro α β O T f
  dsimp only
  intro hT hCont U V hU hV
  exact hCont (fun y : β => U y ∧ V y) (hT.2.2.1 U V hU hV)
#print axioms topo_070_cert

theorem topo_071_cert : (∀ {α : Type} {ι : Type} (O : (α → Prop) → Prop) (F : ι → α → Prop) (i : ι) (x : α),
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  Cl (F i) x → Cl (fun y => ∃ j, F j y) x) := by
  intro α ι O F i x
  dsimp only
  intro hx U hOU hUx
  rcases hx U hOU hUx with ⟨y, hyF, hyU⟩
  exact ⟨y, ⟨i, hyF⟩, hyU⟩
#print axioms topo_071_cert

theorem topo_072_cert : (∀ {α : Type},
  let O : (α → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x);
  let Norm : Prop := ∀ (C D : α → Prop), O (fun z => ¬ C z) → O (fun z => ¬ D z) → (∀ z, ¬ (C z ∧ D z)) → ∃ U V, O U ∧ O V ∧ (∀ z, C z → U z) ∧ (∀ z, D z → V z) ∧ (∀ z, ¬ (U z ∧ V z));
  Norm) := by
  intro α
  dsimp only
  intro C D hOC hOD hdisj
  rcases hOC with hnnC | hCempty
  · have hCfull : ∀ z, C z := fun z => Classical.byContradiction (fun hz => hnnC z hz)
    have hDempty : ∀ z, ¬ D z := fun z hDz => hdisj z ⟨hCfull z, hDz⟩
    refine ⟨fun _ : α => True, fun _ : α => False, ?_, ?_, ?_, ?_, ?_⟩
    · exact Or.inr (fun _ => trivial)
    · exact Or.inl (fun x h => h)
    · intro z hz; trivial
    · intro z hz; exact hDempty z hz
    · intro z hz; exact hz.2
  · refine ⟨fun _ : α => False, fun _ : α => True, ?_, ?_, ?_, ?_, ?_⟩
    · exact Or.inl (fun x h => h)
    · exact Or.inr (fun _ => trivial)
    · intro z hz; exact hCempty z hz
    · intro z hz; trivial
    · intro z hz; exact hz.1
#print axioms topo_072_cert

theorem topo_073_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Reg : Prop := ∀ (C : α → Prop) (x : α), O (fun z => ¬ C z) → ¬ C x → ∃ U V, O U ∧ O V ∧ U x ∧ (∀ z, C z → V z) ∧ (∀ z, ¬ (U z ∧ V z));
  let T2 : Prop := ∀ x y, x ≠ y → ∃ U V, O U ∧ O V ∧ U x ∧ V y ∧ ∀ z, ¬ (U z ∧ V z);
  Reg → T2) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hReg : ∀ (C : Bool → Prop) (x : Bool), O (fun z => ¬ C z) → ¬ C x →
      ∃ U V, O U ∧ O V ∧ U x ∧ (∀ z, C z → V z) ∧ (∀ z, ¬ (U z ∧ V z)) := by
    intro C x hOC hnotCx
    rcases hOC with hnnC | hCempty
    · exact False.elim (hnnC x hnotCx)
    · refine ⟨fun _ : Bool => True, fun _ : Bool => False, ?_, ?_, ?_, ?_, ?_⟩
      · exact Or.inr (fun _ => trivial)
      · exact Or.inl (fun z h => h)
      · trivial
      · intro z hz; exact hCempty z hz
      · intro z hz; exact hz.2
  have hT2 := hh hReg
  rcases hT2 false true (by decide) with ⟨U, V, hOU, hOV, hUf, hVt, hdisj⟩
  rcases hOU with hnf | hfull
  · exact hnf false hUf
  · exact hdisj true ⟨hfull true, hVt⟩
#print axioms topo_073_cert

theorem topo_074_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Norm : Prop := ∀ (C D : α → Prop), O (fun z => ¬ C z) → O (fun z => ¬ D z) → (∀ z, ¬ (C z ∧ D z)) → ∃ U V, O U ∧ O V ∧ (∀ z, C z → U z) ∧ (∀ z, D z → V z) ∧ (∀ z, ¬ (U z ∧ V z));
  let T1 : Prop := ∀ x y, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y;
  Norm → T1) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hNorm : ∀ (C D : Bool → Prop), O (fun z => ¬ C z) → O (fun z => ¬ D z) →
      (∀ z, ¬ (C z ∧ D z)) → ∃ U V, O U ∧ O V ∧ (∀ z, C z → U z) ∧ (∀ z, D z → V z) ∧ (∀ z, ¬ (U z ∧ V z)) := by
    intro C D hOC hOD hdisj
    rcases hOC with hnnC | hCempty
    · have hCfull : ∀ z, C z := fun z => Classical.byContradiction (fun hz => hnnC z hz)
      have hDempty : ∀ z, ¬ D z := fun z hDz => hdisj z ⟨hCfull z, hDz⟩
      refine ⟨fun _ : Bool => True, fun _ : Bool => False, ?_, ?_, ?_, ?_, ?_⟩
      · exact Or.inr (fun _ => trivial)
      · exact Or.inl (fun z h => h)
      · intro z hz; trivial
      · intro z hz; exact hDempty z hz
      · intro z hz; exact hz.2
    · refine ⟨fun _ : Bool => False, fun _ : Bool => True, ?_, ?_, ?_, ?_, ?_⟩
      · exact Or.inl (fun z h => h)
      · exact Or.inr (fun _ => trivial)
      · intro z hz; exact hCempty z hz
      · intro z hz; trivial
      · intro z hz; exact hz.1
  have hT1 := hh hNorm
  rcases hT1 false true (by decide) with ⟨U, hOU, hUfalse, hnotUtrue⟩
  rcases hOU with hnf | hfull
  · exact hnf false hUfalse
  · exact hnotUtrue (hfull true)
#print axioms topo_074_cert

theorem topo_075_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Norm : Prop := ∀ (C D : α → Prop), O (fun z => ¬ C z) → O (fun z => ¬ D z) → (∀ z, ¬ (C z ∧ D z)) → ∃ U V, O U ∧ O V ∧ (∀ z, C z → U z) ∧ (∀ z, D z → V z) ∧ (∀ z, ¬ (U z ∧ V z));
  let Reg : Prop := ∀ (C : α → Prop) (x : α), O (fun z => ¬ C z) → ¬ C x → ∃ U V, O U ∧ O V ∧ U x ∧ (∀ z, C z → V z) ∧ (∀ z, ¬ (U z ∧ V z));
  Norm → Reg) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hNorm : ∀ (C D : Bool → Prop), O (fun z => ¬ C z) → O (fun z => ¬ D z) →
      (∀ z, ¬ (C z ∧ D z)) → ∃ U V, O U ∧ O V ∧ (∀ z, C z → U z) ∧ (∀ z, D z → V z) ∧ (∀ z, ¬ (U z ∧ V z)) := by
    intro C D hOC hOD hdisj
    rcases hOC with hnnCf | hCempty
    · have hCfalse : C false := Classical.byContradiction (fun hnc => hnnCf hnc)
      rcases hOD with hnnDf | hDempty
      · have hDfalse : D false := Classical.byContradiction (fun hnd => hnnDf hnd)
        exact False.elim (hdisj false ⟨hCfalse, hDfalse⟩)
      · refine ⟨fun _ : Bool => True, fun _ : Bool => False, ?_, ?_, ?_, ?_, ?_⟩
        · exact Or.inr (fun _ => trivial)
        · exact Or.inl (fun h => h)
        · intro z hz; trivial
        · intro z hz; exact hDempty z hz
        · intro z hz; exact hz.2
    · refine ⟨fun _ : Bool => False, fun _ : Bool => True, ?_, ?_, ?_, ?_, ?_⟩
      · exact Or.inl (fun h => h)
      · exact Or.inr (fun _ => trivial)
      · intro z hz; exact hCempty z hz
      · intro z hz; trivial
      · intro z hz; exact hz.1
  have hReg := hh hNorm
  let C : Bool → Prop := fun z => z = false
  have hCclosed : O (fun z => ¬ C z) := Or.inl (fun h0 => h0 rfl)
  have hnotCtrue : ¬ C true := by decide
  rcases hReg C true hCclosed hnotCtrue with ⟨U, V, hOU, hOV, hUtrue, hCV, hdisj⟩
  have hVfalse : V false := hCV false rfl
  rcases hOV with hnfV | hfullV
  · exact hnfV hVfalse
  · exact hdisj true ⟨hUtrue, hfullV true⟩
#print axioms topo_075_cert

theorem topo_076_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Reg : Prop := ∀ (C : α → Prop) (x : α), O (fun z => ¬ C z) → ¬ C x → ∃ U V, O U ∧ O V ∧ U x ∧ (∀ z, C z → V z) ∧ (∀ z, ¬ (U z ∧ V z));
  let T0 : Prop := ∀ x y, x ≠ y → (∃ U, O U ∧ U x ∧ ¬ U y) ∨ (∃ U, O U ∧ U y ∧ ¬ U x);
  Reg → T0) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hReg : ∀ (C : Bool → Prop) (x : Bool), O (fun z => ¬ C z) → ¬ C x →
      ∃ U V, O U ∧ O V ∧ U x ∧ (∀ z, C z → V z) ∧ (∀ z, ¬ (U z ∧ V z)) := by
    intro C x hOC hnotCx
    rcases hOC with hnnC | hCempty
    · exact False.elim (hnnC x hnotCx)
    · refine ⟨fun _ : Bool => True, fun _ : Bool => False, ?_, ?_, ?_, ?_, ?_⟩
      · exact Or.inr (fun _ => trivial)
      · exact Or.inl (fun z h => h)
      · trivial
      · intro z hz; exact hCempty z hz
      · intro z hz; exact hz.2
  have hT0 := hh hReg
  rcases hT0 false true (by decide) with hxy | hyx
  · rcases hxy with ⟨U, hOU, hUf, hnotUt⟩
    rcases hOU with hnf | hfull
    · exact hnf false hUf
    · exact hnotUt (hfull true)
  · rcases hyx with ⟨U, hOU, hUt, hnotUf⟩
    rcases hOU with hnf | hfull
    · exact hnf true hUt
    · exact hnotUf (hfull false)
#print axioms topo_076_cert

theorem topo_077_cert : ¬ (let O : (Fin 3 → Prop) → Prop := fun U => U 0 ∨ ∀ x, ¬ U x;
  let T1 : Prop := ∀ x y, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y;
  T1) := by
  intro h
  dsimp only at h
  rcases h 1 0 (by decide) with ⟨U, hOU, hU1, hnotU0⟩
  rcases hOU with hU0 | hUempty
  · exact hnotU0 hU0
  · exact hUempty 1 hU1
#print axioms topo_077_cert

theorem topo_078_cert : ¬ (let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x;
  let T2 : Prop := ∀ x y, x ≠ y → ∃ U V, O U ∧ O V ∧ U x ∧ V y ∧ ∀ z, ¬ (U z ∧ V z);
  T2) := by
  intro h
  dsimp only at h
  rcases h 2 0 (by decide) with ⟨U, V, hOU, hOV, hU2, hV0, hdisj⟩
  rcases hOU with hnf | hfull
  · exact hnf hU2
  · exact hdisj 0 ⟨hfull 0, hV0⟩
#print axioms topo_078_cert

theorem topo_079_cert : ¬ (let O : (Fin 3 → Prop) → Prop := fun U => U 0 ∨ ∀ x, ¬ U x;
  let Reg : Prop := ∀ (C : Fin 3 → Prop) (x : Fin 3), O (fun z => ¬ C z) → ¬ C x → ∃ U V, O U ∧ O V ∧ U x ∧ (∀ z, C z → V z) ∧ (∀ z, ¬ (U z ∧ V z));
  Reg) := by
  intro h
  dsimp only at h
  let C : Fin 3 → Prop := fun z => z = 1
  have hCclosed : (fun U : Fin 3 → Prop => U 0 ∨ ∀ x, ¬ U x) (fun z => ¬ C z) := Or.inl (by decide)
  have hnotC0 : ¬ C 0 := by decide
  rcases h C 0 hCclosed hnotC0 with ⟨U, V, hOU, hOV, hU0, hCV, hdisj⟩
  have hV1 : V 1 := hCV 1 rfl
  rcases hOV with hV0 | hVempty
  · exact hdisj 0 ⟨hU0, hV0⟩
  · exact hVempty 1 hV1
#print axioms topo_079_cert

theorem topo_080_cert : ¬ (let O : (Fin 3 → Prop) → Prop := fun U => U 0 ∨ ∀ x, ¬ U x;
  let Norm : Prop := ∀ (C D : Fin 3 → Prop), O (fun z => ¬ C z) → O (fun z => ¬ D z) → (∀ z, ¬ (C z ∧ D z)) → ∃ U V, O U ∧ O V ∧ (∀ z, C z → U z) ∧ (∀ z, D z → V z) ∧ (∀ z, ¬ (U z ∧ V z));
  Norm) := by
  intro h
  dsimp only at h
  let C : Fin 3 → Prop := fun z => z = 1
  let D : Fin 3 → Prop := fun z => z = 2
  have hCclosed : (fun U : Fin 3 → Prop => U 0 ∨ ∀ x, ¬ U x) (fun z => ¬ C z) := Or.inl (by decide)
  have hDclosed : (fun U : Fin 3 → Prop => U 0 ∨ ∀ x, ¬ U x) (fun z => ¬ D z) := Or.inl (by decide)
  have hdisj : ∀ z : Fin 3, ¬ (C z ∧ D z) := by
    intro z hz
    rw [hz.1] at hz
    exact absurd hz.2 (by decide)
  rcases h C D hCclosed hDclosed hdisj with ⟨U, V, hOU, hOV, hCU, hDV, hsepd⟩
  have hU1 : U 1 := hCU 1 rfl
  have hV2 : V 2 := hDV 2 rfl
  have hU0 : U 0 := by
    rcases hOU with hU0 | hUempty
    · exact hU0
    · exact False.elim (hUempty 1 hU1)
  have hV0 : V 0 := by
    rcases hOV with hV0 | hVempty
    · exact hV0
    · exact False.elim (hVempty 2 hV2)
  exact hsepd 0 ⟨hU0, hV0⟩
#print axioms topo_080_cert

theorem topo_081_cert : ¬ (∀ U : Fin 3 → Prop, ¬ U 2 ∨ ∀ x, U x) := by
  intro h
  have hbad := h (fun x : Fin 3 => x = 2)
  rcases hbad with hnf | hfull
  · exact hnf rfl
  · exact absurd (hfull 0) (by decide)
#print axioms topo_081_cert

theorem topo_082_cert : ¬ (let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x);
  let T0 : Prop := ∀ x y, x ≠ y → (∃ U, O U ∧ U x ∧ ¬ U y) ∨ (∃ U, O U ∧ U y ∧ ¬ U x);
  T0) := by
  intro h
  dsimp only at h
  rcases h false true (by decide) with hxy | hyx
  · rcases hxy with ⟨U, hOU, hUf, hnotUt⟩
    rcases hOU with hnf | hfull
    · exact hnf false hUf
    · exact hnotUt (hfull true)
  · rcases hyx with ⟨U, hOU, hUt, hnotUf⟩
    rcases hOU with hnf | hfull
    · exact hnf true hUt
    · exact hnotUf (hfull false)
#print axioms topo_082_cert

theorem topo_083_cert : ¬ (let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x;
  let Reg : Prop := ∀ (C : Fin 3 → Prop) (x : Fin 3), O (fun z => ¬ C z) → ¬ C x → ∃ U V, O U ∧ O V ∧ U x ∧ (∀ z, C z → V z) ∧ (∀ z, ¬ (U z ∧ V z));
  Reg) := by
  intro h
  dsimp only at h
  let C : Fin 3 → Prop := fun z => z = 2
  have hCclosed : (fun U : Fin 3 → Prop => ¬ U 2 ∨ ∀ x, U x) (fun z => ¬ C z) := by
    refine Or.inl ?_
    intro h0
    exact h0 rfl
  have hnotC0 : ¬ C 0 := by decide
  rcases h C 0 hCclosed hnotC0 with ⟨U, V, hOU, hOV, hU0, hCV, hdisj⟩
  have hV2 : V 2 := hCV 2 rfl
  rcases hOV with hnfV | hfullV
  · exact hnfV hV2
  · exact hdisj 0 ⟨hU0, hfullV 0⟩
#print axioms topo_083_cert

theorem topo_084_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Closed : (α → Prop) → Prop := fun C => O (fun x => ¬ C x);
  Topo → ∀ C, Closed C → O C) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let C : Bool → Prop := fun x => x = false
  have hC : O (fun x => ¬ C x) := Or.inl (fun h0 => h0 rfl)
  have hOC := hh ⟨hE, hF, hI, hUn⟩ C hC
  rcases hOC with hnf | hfull
  · exact hnf rfl
  · exact absurd (hfull true) (by intro h0; cases h0)
#print axioms topo_084_cert

theorem topo_085_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Closed : (α → Prop) → Prop := fun C => O (fun x => ¬ C x);
  Topo → ∀ U V, O U → O V → Closed (fun x => U x ∨ V x)) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let U : Bool → Prop := fun z => z = true
  let V : Bool → Prop := fun z => False
  have hOU : O U := Or.inl (by decide)
  have hOV : O V := Or.inl (fun h0 => h0)
  have hClosed := hh ⟨hE, hF, hI, hUn⟩ U V hOU hOV
  rcases hClosed with hnf | hfull
  · apply hnf
    intro h0
    rcases h0 with h1 | h2
    · cases h1
    · exact h2
  · exact (hfull true) (Or.inl rfl)
#print axioms topo_085_cert

theorem topo_086_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  Topo → ∀ U V, O U → O V → O (fun x => U x ∧ ¬ V x)) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let U : Bool → Prop := fun _ => True
  let V : Bool → Prop := fun z => z = true
  have hOU : O U := Or.inr (fun _ => trivial)
  have hOV : O V := Or.inl (by decide)
  have hDiff := hh ⟨hE, hF, hI, hUn⟩ U V hOU hOV
  rcases hDiff with hnf | hfull
  · apply hnf
    exact ⟨trivial, (fun h0 : false = true => by cases h0)⟩
  · exact (hfull true).2 rfl
#print axioms topo_086_cert

theorem topo_087_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Closed : (α → Prop) → Prop := fun C => O (fun x => ¬ C x);
  Topo → ∀ U V, O U → O V → Closed (fun x => U x ∧ V x)) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let U : Bool → Prop := fun _ => True
  let V : Bool → Prop := fun z => z = true
  have hOU : O U := Or.inr (fun _ => trivial)
  have hOV : O V := Or.inl (by decide)
  have hClosed := hh ⟨hE, hF, hI, hUn⟩ U V hOU hOV
  rcases hClosed with hnf | hfull
  · apply hnf
    intro h0
    cases h0.2
  · exact (hfull true) ⟨trivial, rfl⟩
#print axioms topo_087_cert

theorem topo_088_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Closed : (α → Prop) → Prop := fun C => O (fun x => ¬ C x);
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  Topo → ∀ A, Closed (fun x => Int A x)) := by
  intro h
  let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x
  have hh := h (α := Fin 3) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Fin 3 => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Fin 3 => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Fin 3 → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i 2
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let A : Fin 3 → Prop := fun x => x = 0 ∨ x = 2
  have hIntClosed := hh ⟨hE, hF, hI, hUn⟩ A
  rcases hIntClosed with hnotX2 | hfull
  · apply hnotX2
    intro hInt2
    rcases hInt2 with ⟨U, hOU, hU2, hUC⟩
    rcases hOU with hnf | hfullU
    · exact absurd hU2 hnf
    · exact absurd (hUC 1 (hfullU 1)) (by decide)
  · have hX0 := hfull 0
    apply hX0
    refine ⟨fun y : Fin 3 => y = 0, Or.inl (by decide), rfl, ?_⟩
    intro y hy
    rw [hy]
    exact Or.inl rfl
#print axioms topo_088_cert

theorem topo_089_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  Topo → ∀ A, O (fun x => Cl A x)) := by
  intro h
  let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x
  have hh := h (α := Fin 3) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Fin 3 => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Fin 3 => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Fin 3 → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i 2
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let A : Fin 3 → Prop := fun x => x = 0
  have hclopen := hh ⟨hE, hF, hI, hUn⟩ A
  have hcl2 : (∀ U, O U → U 2 → ∃ y, A y ∧ U y) := by
    intro U hOU hU2
    rcases hOU with hnf | hfull
    · exact absurd hU2 hnf
    · exact ⟨0, rfl, hfull 0⟩
  have hnotcl1 : ¬ (∀ U, O U → U 1 → ∃ y, A y ∧ U y) := by
    intro hcl
    have hU : O (fun y : Fin 3 => y = 1) := Or.inl (by decide)
    rcases hcl (fun y : Fin 3 => y = 1) hU rfl with ⟨y, hyA, hyU⟩
    rw [hyA] at hyU
    exact absurd hyU (by decide)
  rcases hclopen with hnot2 | hfull
  · exact hnot2 hcl2
  · exact hnotcl1 (hfull 1)
#print axioms topo_089_cert

theorem topo_090_cert : ¬ (∀ {α β γ : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop)
    (S : (γ → Prop) → Prop) (f : α → β) (g : β → γ),
  let Contf : Prop := ∀ U, T U → O (fun x => U (f x));
  let ContComp : Prop := ∀ U, S U → O (fun x => U (g (f x)));
  Contf → ContComp) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  let T : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  let S : (Bool → Prop) → Prop := fun _ => True
  have hh := h (α := Bool) (β := Bool) (γ := Bool) (O := O) (T := T) (S := S)
    (f := fun x : Bool => x) (g := fun x : Bool => x)
  dsimp only at hh
  have hcontf : ∀ U, T U → O (fun x : Bool => U x) := by
    intro U hU
    exact hU
  have hcomp := hh hcontf
  have hbad := hcomp (fun b : Bool => b = false) trivial
  rcases hbad with hnf | hfull
  · exact hnf rfl
  · exact absurd (hfull true) (by intro h0; cases h0)
#print axioms topo_090_cert

theorem topo_091_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  Topo → ∀ A x, Cl A x → ∀ U, O U → U x → ∃ y, A y ∧ U y ∧ y ≠ x) := by
  intro h
  let O : (Bool → Prop) → Prop := fun _ => True
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  let A : Bool → Prop := fun z => z = false
  have hcl : (∀ U, O U → U false → ∃ y, A y ∧ U y) := by
    intro U hOU hUf
    exact ⟨false, rfl, hUf⟩
  have hTop : O (fun _ : Bool => False) ∧ O (fun _ : Bool => True) ∧
      (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
      (∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x)) := by
    refine ⟨trivial, trivial, ?_, ?_⟩
    · intro U V hU hV; trivial
    · intro ι F hF; trivial
  have hbad := hh hTop A false hcl (fun z : Bool => z = false) trivial rfl
  rcases hbad with ⟨y, hyA, hyU, hyne⟩
  exact hyne hyA
#print axioms topo_091_cert

theorem topo_092_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  Topo → ∀ (A : α → Prop) (x : α), ¬ A x → ∃ U, O U ∧ U x ∧ ∀ y, A y → ¬ U y) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let A : Bool → Prop := fun z => z = true
  have hnotAfalse : ¬ A false := by decide
  have hsep := hh ⟨hE, hF, hI, hUn⟩ A false hnotAfalse
  rcases hsep with ⟨U, hOU, hUfalse, hdisj⟩
  rcases hOU with hnf | hfull
  · exact hnf hUfalse
  · exact hdisj true rfl (hfull true)
#print axioms topo_092_cert

theorem topo_093_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  Topo → ∀ A B, (∀ x, Cl A x) → (∀ x, Cl B x) → ∀ x, Cl (fun y => A y ∧ B y) x) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun x h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun x h => hU x h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun x h => hV x h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, ∀ x, F i x
    · rcases h with ⟨i, hi⟩
      exact Or.inr (fun x => ⟨i, hi x⟩)
    · apply Or.inl
      intro x hx
      rcases hx with ⟨i, hi⟩
      apply h
      refine ⟨i, fun y => ?_⟩
      rcases hFam i with hni | hfull
      · exact absurd hi (hni x)
      · exact absurd ⟨i, hfull⟩ h
  let A : Bool → Prop := fun z => z = false
  let B : Bool → Prop := fun z => z = true
  have hA : ∀ x : Bool, ∀ U, O U → U x → ∃ y, A y ∧ U y := by
    intro x U hOU hUx
    rcases hOU with hnf | hfull
    · exact False.elim (hnf x hUx)
    · exact ⟨false, rfl, hfull false⟩
  have hB : ∀ x : Bool, ∀ U, O U → U x → ∃ y, B y ∧ U y := by
    intro x U hOU hUx
    rcases hOU with hnf | hfull
    · exact False.elim (hnf x hUx)
    · exact ⟨true, rfl, hfull true⟩
  have hbad := hh ⟨hE, hF, hI, hUn⟩ A B hA hB false
  rcases hbad (fun _ : Bool => True) hF trivial with ⟨y, hAB, _⟩
  rcases hAB with ⟨hyA, hyB⟩
  rw [hyA] at hyB
  exact absurd hyB (by intro h0; cases h0)
#print axioms topo_093_cert

theorem topo_094_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  Topo → ∀ A, (∃ x, A x) → ∃ x, Int A x) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let A : Bool → Prop := fun z => z = false
  have hnonempty : ∃ x : Bool, A x := ⟨false, rfl⟩
  have hbad := hh ⟨hE, hF, hI, hUn⟩ A hnonempty
  rcases hbad with ⟨x, hInt⟩
  rcases hInt with ⟨U, hOU, hUx, hUA⟩
  cases x
  · rcases hOU with hnf | hfull
    · exact absurd hUx hnf
    · exact absurd (hUA true (hfull true)) (by intro h0; cases h0)
  · exact absurd (hUA true hUx) (by intro h0; cases h0)
#print axioms topo_094_cert

theorem topo_095_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  Topo → ∀ A x, Cl (fun y => Int A y) x ↔ Cl A x) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let A : Bool → Prop := fun z => z = false
  have hClA : (∀ U, O U → U false → ∃ y, A y ∧ U y) := by
    intro U hOU hUf
    exact ⟨false, rfl, hUf⟩
  have hNotClInt : ¬ (∀ U, O U → U false → ∃ y, (fun z => ∃ W, O W ∧ W z ∧ ∀ w, W w → A w) y ∧ U y) := by
    intro hcl
    rcases hcl (fun _ : Bool => True) hF trivial with ⟨y, hIntY, _⟩
    rcases hIntY with ⟨W, hOW, hWy, hWA⟩
    cases y
    · rcases hOW with hnf | hfullW
      · exact absurd hWy hnf
      · exact absurd (hWA true (hfullW true)) (by intro h0; cases h0)
    · exact absurd (hWA true hWy) (by intro h0; cases h0)
  have heq := hh ⟨hE, hF, hI, hUn⟩ A false
  exact hNotClInt (heq.mpr hClA)
#print axioms topo_095_cert

theorem topo_096_cert : ¬ (∀ {α : Type} (O O' : (α → Prop) → Prop),
  let TopoO : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let TopoO' : Prop := (O' (fun _ => False)) ∧
    (O' (fun _ => True)) ∧
    (∀ U V, O' U → O' V → O' (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O' (F i)) → O' (fun x => ∃ i, F i x));
  let T1O : Prop := ∀ x y, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y;
  let T1O' : Prop := ∀ x y, x ≠ y → ∃ U, O' U ∧ U x ∧ ¬ U y;
  TopoO → TopoO' → T1O → (∀ U, O' U → O U) → T1O') := by
  intro h
  let O : (Bool → Prop) → Prop := fun _ => True
  let O' : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  have hh := h (α := Bool) (O := O) (O' := O')
  dsimp only at hh
  have hE : O' (fun _ : Bool => False) := Or.inl (fun x h => h)
  have hF : O' (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O' U → O' V → O' (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun x h => hU x h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun x h => hV x h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O' (F i)) → O' (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, ∀ x, F i x
    · rcases h with ⟨i, hi⟩
      exact Or.inr (fun x => ⟨i, hi x⟩)
    · apply Or.inl
      intro x hx
      rcases hx with ⟨i, hi⟩
      apply h
      refine ⟨i, fun y => ?_⟩
      rcases hFam i with hni | hfull
      · exact absurd hi (hni x)
      · exact absurd ⟨i, hfull⟩ h
  have hT1 : ∀ x y : Bool, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y := by
    intro x y hne
    exact ⟨fun z : Bool => z = x, trivial, rfl, fun hyx => hne hyx.symm⟩
  have hsub : ∀ U, O' U → O U := by
    intro U hU
    trivial
  have hT1' := hh ⟨trivial, trivial, by intro U V hU hV; trivial, by intro ι F hF; trivial⟩
    ⟨hE, hF, hI, hUn⟩ hT1 hsub
  rcases hT1' false true (by decide) with ⟨U, hOU, hUf, hnotUt⟩
  rcases hOU with hnf | hfull
  · exact hnf false hUf
  · exact hnotUt (hfull true)
#print axioms topo_096_cert

theorem topo_097_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;
  Topo → ∀ (A : α → Prop) (x : α), A x → Int (fun y => Cl A y) x) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let A : Bool → Prop := fun z => z = false
  have hInt := hh ⟨hE, hF, hI, hUn⟩ A false rfl
  rcases hInt with ⟨U, hOU, hUf, hUsub⟩
  rcases hOU with hnf | hfull
  · exact hnf hUf
  · have hClTrue : (∀ V, O V → V true → ∃ y, A y ∧ V y) := hUsub true (hfull true)
    have hnotCl : ¬ (∀ V, O V → V true → ∃ y, A y ∧ V y) := by
      intro hcl
      have hOV : O (fun z : Bool => z = true) := Or.inl (by decide)
      rcases hcl (fun z : Bool => z = true) hOV rfl with ⟨y, hyA, hyV⟩
      rw [hyA] at hyV
      exact absurd hyV (by decide)
    exact hnotCl hClTrue
#print axioms topo_097_cert

theorem topo_098_cert : ¬ (∀ {α β : Type} (O : (α → Prop) → Prop) (T T' : (β → Prop) → Prop)
    (f : α → β),
  let ContT : Prop := ∀ U, T U → O (fun x => U (f x));
  let ContT' : Prop := ∀ U, T' U → O (fun x => U (f x));
  ContT → (∀ U, T U → T' U) → ContT') := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  let T : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  let T' : (Bool → Prop) → Prop := fun _ => True
  have hh := h (α := Bool) (β := Bool) (O := O) (T := T) (T' := T') (f := fun x : Bool => x)
  dsimp only at hh
  have hcontT : ∀ U, T U → O (fun x : Bool => U x) := by
    intro U hU
    exact hU
  have hsub : ∀ U, T U → T' U := by
    intro U hU
    trivial
  have hcontT' := hh hcontT hsub
  have hbad := hcontT' (fun b : Bool => b = true) trivial
  rcases hbad with hnf | hfull
  · exact hnf true rfl
  · exact absurd (hfull false) (by intro h0; cases h0)
#print axioms topo_098_cert

theorem topo_099_cert : ¬ (∀ {α β : Type} (O O' : (α → Prop) → Prop) (T : (β → Prop) → Prop)
    (f : α → β),
  let ContO : Prop := ∀ U, T U → O (fun x => U (f x));
  let ContO' : Prop := ∀ U, T U → O' (fun x => U (f x));
  ContO → (∀ U, O' U → O U) → ContO') := by
  intro h
  let O : (Bool → Prop) → Prop := fun _ => True
  let O' : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  let T : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (β := Bool) (O := O) (O' := O') (T := T) (f := fun x : Bool => x)
  dsimp only at hh
  have hcontO : ∀ U, T U → O (fun x : Bool => U x) := by
    intro U hU
    trivial
  have hsub : ∀ U, O' U → O U := by
    intro U hU
    trivial
  have hcontO' := hh hcontO hsub
  have hTU : T (fun b : Bool => b = true) := Or.inl (by decide)
  have hbad := hcontO' (fun b : Bool => b = true) hTU
  rcases hbad with hnf | hfull
  · exact hnf true rfl
  · exact absurd (hfull false) (by intro h0; cases h0)
#print axioms topo_099_cert

theorem topo_100_cert : ¬ (∀ {α : Type} (O : (α → Prop) → Prop),
  let Topo : Prop := (O (fun _ => False)) ∧
    (O (fun _ => True)) ∧
    (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
    (∀ {ι : Type}, ∀ F : ι → α → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x));
  let Closed : (α → Prop) → Prop := fun C => O (fun x => ¬ C x);
  Topo → ∀ C, Closed C → Closed (fun x => ¬ C x)) := by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hE : O (fun _ : Bool => False) := Or.inl (fun h => h)
  have hF : O (fun _ : Bool => True) := Or.inr (fun _ => trivial)
  have hI : ∀ U V, O U → O V → O (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn : ∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i false
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))
  let C : Bool → Prop := fun x => x = false
  have hC : O (fun x => ¬ C x) := Or.inl (fun h0 => h0 rfl)
  have hClosedComp := hh ⟨hE, hF, hI, hUn⟩ C hC
  rcases hClosedComp with hnf | hfull
  · exact hnf (fun h0 => h0 rfl)
  · exact (hfull true) (fun h0 : true = false => by cases h0)
#print axioms topo_100_cert
