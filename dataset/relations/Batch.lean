theorem rel001_cert : (∀ {α : Type} (r s : α → α → Prop), (∀ x, r x x) → (∀ x, s x x) → ∀ x, r x x ∧ s x x) := by
  intro α r s hr hs x
  exact ⟨hr x, hs x⟩
#print axioms rel001_cert

theorem rel002_cert : (∀ {α : Type} (r s : α → α → Prop), (∀ x y, r x y → r y x) → (∀ x y, s x y → s y x) → ∀ x y, (r x y ∧ s x y) → (r y x ∧ s y x)) := by
  intro α r s hr hs x y hxy
  rcases hxy with ⟨hrxy, hsxy⟩
  exact ⟨hr x y hrxy, hs x y hsxy⟩
#print axioms rel002_cert

theorem rel003_cert : (∀ {α : Type} (r s : α → α → Prop), (∀ x y z, r x y → r y z → r x z) → (∀ x y z, s x y → s y z → s x z) → ∀ x y z, (r x y ∧ s x y) → (r y z ∧ s y z) → (r x z ∧ s x z)) := by
  intro α r s hr hs x y z hxy hyz
  rcases hxy with ⟨hrxy, hsxy⟩
  rcases hyz with ⟨hryz, hysz⟩
  exact ⟨hr x y z hrxy hryz, hs x y z hsxy hysz⟩
#print axioms rel003_cert

theorem rel004_cert : (∀ {α : Type} (r s : α → α → Prop), (∀ x, r x x) → (∀ x, s x x) → ∀ x, r x x ∨ s x x) := by
  intro α r s hr hs x
  exact Or.inl (hr x)
#print axioms rel004_cert

theorem rel005_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → r y x) → ∀ x y, ¬ r x y → ¬ r y x) := by
  intro α r hr x y hnot hrxy
  exact hnot (hr y x hrxy)
#print axioms rel005_cert

theorem rel006_cert : (∀ {α : Type} (r : α → α → Prop), ((∀ x, r x x) ∧ (∀ x y, r x y → r y x) ∧ (∀ x y z, r x y → r y z → r x z)) → ((∀ x, r x x) ∧ (∀ x y, r y x → r x y) ∧ (∀ x y z, r y x → r z y → r z x))) := by
  intro α r h
  rcases h with ⟨hr, hs, ht⟩
  constructor
  · exact hr
  constructor
  · intro x y hyx
    exact hs y x hyx
  · intro x y z hyx hzy
    exact ht z y x hzy hyx
#print axioms rel006_cert

theorem rel007_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → (∀ x y z, r x y → r y z → r x z) → ∀ x y, r x y → r y x) := by
  intro h
  let r : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, r x x := by
    intro x
    cases x
    · exact Or.inl rfl
    · exact Or.inr rfl
  have ht : ∀ x y z : Bool, r x y → r y z → r x z := by
    intro x y z hxy hyz
    cases x <;> cases y <;> cases z <;> simp [r] at hxy hyz ⊢
  have hfalse : r false true := Or.inl rfl
  have hback : r true false := h r hr ht false true hfalse
  rcases hback with h1 | h2
  · cases h1
  · cases h2
#print axioms rel007_cert

theorem rel008_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, ¬ r x x) → (∀ x y z, r x y → r y z → r x z) → ∀ x y, r x y → ¬ r y x) := by
  intro α r hi ht x y hxy hyx
  exact hi x (ht x y x hxy hyx)
#print axioms rel008_cert

theorem rel009_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → ¬ r y x) → ∀ x, ¬ r x x) := by
  intro α r ha x hxx
  exact ha x x hxx hxx
#print axioms rel009_cert

theorem rel010_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → r y x) → ∀ x, ¬ r x x) := by
  intro h
  have hclaim := h (α := Unit) (fun _ _ => True) (fun _ _ _ => trivial) () trivial
  exact hclaim
#print axioms rel010_cert

theorem rel011_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → r y x) → (∀ x y, r x y → r y x → x = y) → ∀ x y, r x y → x = y) := by
  intro α r hs ha x y hxy
  exact ha x y hxy (hs x y hxy)
#print axioms rel011_cert

theorem rel012_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → (∀ x y, r x y → r y x) → (∀ x y z, r x y → r y z → r x z) → ∀ x y, r x y → r y x → x = y) := by
  intro h
  let r : Bool → Bool → Prop := fun _ _ => True
  have hr : ∀ x : Bool, r x x := fun _ => trivial
  have hs : ∀ x y : Bool, r x y → r y x := fun _ _ _ => trivial
  have ht : ∀ x y z : Bool, r x y → r y z → r x z := fun _ _ _ _ _ => trivial
  have heq : false = true := h r hr hs ht false true trivial trivial
  cases heq
#print axioms rel012_cert

theorem rel013_cert : ¬ (∀ {α : Type} (r s : α → α → Prop), ((∀ x, r x x) ∧ (∀ x y, r x y → r y x) ∧ (∀ x y z, r x y → r y z → r x z)) → ((∀ x, s x x) ∧ (∀ x y, s x y → s y x) ∧ (∀ x y z, s x y → s y z → s x z)) → ((∀ x, (r x x ∨ s x x)) ∧ (∀ x y, (r x y ∨ s x y) → (r y x ∨ s y x)) ∧ (∀ x y z, (r x y ∨ s x y) → (r y z ∨ s y z) → (r x z ∨ s x z)))) := by
  intro h
  let fR : Option Bool → Bool := fun x => match x with | none => false | some _ => true
  let fS : Option Bool → Bool := fun x => match x with | none => false | some b => b
  let r : Option Bool → Option Bool → Prop := fun x y => fR x = fR y
  let s : Option Bool → Option Bool → Prop := fun x y => fS x = fS y
  have hr : (∀ x, r x x) ∧ (∀ x y, r x y → r y x) ∧ (∀ x y z, r x y → r y z → r x z) := by
    exact ⟨fun x => rfl, fun x y hxy => hxy.symm, fun x y z hxy hyz => hxy.trans hyz⟩
  have hs : (∀ x, s x x) ∧ (∀ x y, s x y → s y x) ∧ (∀ x y z, s x y → s y z → s x z) := by
    exact ⟨fun x => rfl, fun x y hxy => hxy.symm, fun x y z hxy hyz => hxy.trans hyz⟩
  have hu := h r s hr hs
  have hbridge := hu.2.2 none (some false) (some true) (Or.inr (by decide)) (Or.inl (by decide))
  have hno : ¬ (r none (some true) ∨ s none (some true)) := by decide
  exact hno hbridge
#print axioms rel013_cert

theorem rel014_cert : (∀ {α : Type} (r s : α → α → Prop), ((∀ x, r x x) ∧ (∀ x y, r x y → r y x) ∧ (∀ x y z, r x y → r y z → r x z)) → ((∀ x, s x x) ∧ (∀ x y, s x y → s y x) ∧ (∀ x y z, s x y → s y z → s x z)) → ((∀ x, (r x x ∧ s x x)) ∧ (∀ x y, (r x y ∧ s x y) → (r y x ∧ s y x)) ∧ (∀ x y z, (r x y ∧ s x y) → (r y z ∧ s y z) → (r x z ∧ s x z)))) := by
  intro α r s hr hs
  rcases hr with ⟨hr1, hr2, hr3⟩
  rcases hs with ⟨hs1, hs2, hs3⟩
  constructor
  · intro x; exact ⟨hr1 x, hs1 x⟩
  constructor
  · intro x y hxy; rcases hxy with ⟨h1, h2⟩; exact ⟨hr2 x y h1, hs2 x y h2⟩
  · intro x y z hxy hyz
    rcases hxy with ⟨h1, h2⟩
    rcases hyz with ⟨h3, h4⟩
    exact ⟨hr3 x y z h1 h3, hs3 x y z h2 h4⟩
#print axioms rel014_cert

theorem rel015_cert : (∀ {α : Type} (r : α → α → Prop), ((∀ x, r x x) ∧ (∀ x y, r x y → r y x → x = y) ∧ (∀ x y z, r x y → r y z → r x z)) → ((∀ x, r x x) ∧ (∀ x y, r y x → r x y → x = y) ∧ (∀ x y z, r y x → r z y → r z x))) := by
  intro α r h
  rcases h with ⟨hr, ha, ht⟩
  constructor
  · exact hr
  · constructor
    · intro x y hyx hxy
      exact ha x y hxy hyx
    · intro x y z hyx hzy
      exact ht z y x hzy hyx
#print axioms rel015_cert

theorem rel016_cert : ¬ (∀ {α : Type} (r s : α → α → Prop), ((∀ x, r x x) ∧ (∀ x y, r x y → r y x → x = y) ∧ (∀ x y z, r x y → r y z → r x z)) → ((∀ x, s x x) ∧ (∀ x y, s x y → s y x → x = y) ∧ (∀ x y z, s x y → s y z → s x z)) → ((∀ x, r x x ∨ s x x) ∧ (∀ x y, r x y ∨ s x y → r y x ∨ s y x → x = y) ∧ (∀ x y z, r x y ∨ s x y → r y z ∨ s y z → r x z ∨ s x z))) := by
  intro h
  let r : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  let s : Bool → Bool → Prop := fun x y => x = true ∨ y = false
  have hr : (∀ x : Bool, r x x) ∧ (∀ x y : Bool, r x y → r y x → x = y) ∧ (∀ x y z : Bool, r x y → r y z → r x z) := by
    constructor
    · intro x
      cases x
      · exact Or.inl rfl
      · exact Or.inr rfl
    constructor
    · intro x y hxy hyx
      cases x <;> cases y <;> simp [r] at hxy hyx ⊢
    · intro x y z hxy hyz
      cases x <;> cases y <;> cases z <;> simp [r] at hxy hyz ⊢
  have hs : (∀ x : Bool, s x x) ∧ (∀ x y : Bool, s x y → s y x → x = y) ∧ (∀ x y z : Bool, s x y → s y z → s x z) := by
    constructor
    · intro x
      cases x
      · exact Or.inr rfl
      · exact Or.inl rfl
    constructor
    · intro x y hxy hyx
      cases x <;> cases y <;> simp [s] at hxy hyx ⊢
    · intro x y z hxy hyz
      cases x <;> cases y <;> cases z <;> simp [s] at hxy hyz ⊢
  have hu := h r s hr hs
  have hneq : ¬ (false = true) := by decide
  exact hneq (hu.2.1 false true (Or.inl (Or.inl rfl)) (Or.inr (Or.inr rfl)))
#print axioms rel016_cert

theorem rel017_cert : (∀ {α : Type} (r s : α → α → Prop), ((∀ x, ¬ r x x) ∧ (∀ x y z, r x y → r y z → r x z)) → ((∀ x, ¬ s x x) ∧ (∀ x y z, s x y → s y z → s x z)) → ((∀ x, ¬ (r x x ∧ s x x)) ∧ (∀ x y z, (r x y ∧ s x y) → (r y z ∧ s y z) → (r x z ∧ s x z)))) := by
  intro α r s hr hs
  rcases hr with ⟨hri, hrt⟩
  rcases hs with ⟨hsi, hst⟩
  constructor
  · intro x hx
    exact hri x hx.1
  · intro x y z hxy hyz
    rcases hxy with ⟨h1, h2⟩
    rcases hyz with ⟨h3, h4⟩
    exact ⟨hrt x y z h1 h3, hst x y z h2 h4⟩
#print axioms rel017_cert

theorem rel018_cert : ¬ (∀ {α : Type} (r s : α → α → Prop), ((∀ x, ¬ r x x) ∧ (∀ x y z, r x y → r y z → r x z)) → ((∀ x, ¬ s x x) ∧ (∀ x y z, s x y → s y z → s x z)) → ((∀ x, ¬ (r x x ∨ s x x)) ∧ (∀ x y z, r x y ∨ s x y → r y z ∨ s y z → r x z ∨ s x z))) := by
  intro h
  let r : Nat → Nat → Prop := fun x y => x = 0 ∧ y = 1
  let s : Nat → Nat → Prop := fun x y => x = 1 ∧ y = 2
  have hri : ∀ x, ¬ r x x := by intro x hx; omega
  have hrt : ∀ x y z, r x y → r y z → r x z := by
    intro x y z h1 h2; rcases h1 with ⟨_, hy1⟩; rcases h2 with ⟨hy0, _⟩; omega
  have hsi : ∀ x, ¬ s x x := by intro x hx; omega
  have hst : ∀ x y z, s x y → s y z → s x z := by
    intro x y z h1 h2; rcases h1 with ⟨_, hy1⟩; rcases h2 with ⟨hy2, _⟩; omega
  have hu := h r s ⟨hri, hrt⟩ ⟨hsi, hst⟩
  have hstep := hu.2 0 1 2 (Or.inl ⟨rfl, rfl⟩) (Or.inr ⟨rfl, rfl⟩)
  rcases hstep with h02 | h02
  · rcases h02 with ⟨_, h⟩; omega
  · rcases h02 with ⟨h, _⟩; omega
#print axioms rel018_cert

theorem rel019_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → ¬ r y x) → ∀ x y, r y x → ¬ r x y) := by
  intro α r ha x y hyx hxy
  exact ha x y hxy hyx
#print axioms rel019_cert

theorem rel020_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → ∀ x, ¬ (¬ r x x)) := by
  intro α r hr x hnr
  exact hnr (hr x)
#print axioms rel020_cert

theorem rel021_cert : (∀ {α : Type} (r : α → α → Prop), (∀ y, r y y) → (∀ y, ¬ r y y) → ∀ _ : α, False) := by
  intro α r hr hi x
  exact hi x (hr x)
#print axioms rel021_cert

theorem rel022_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → (∀ x y z, r x y → r y z → r x z) → ((∀ x y, r x y → r y x → x = y) ↔ (∀ x y, (r x y ∧ r y x) ↔ x = y))) := by
  intro α r hr ht
  constructor
  · intro ha x y
    constructor
    · intro h
      exact ha x y h.1 h.2
    · intro h
      cases h
      exact ⟨hr x, hr x⟩
  · intro h x y hxy hyx
    exact (h x y).mp ⟨hxy, hyx⟩
#print axioms rel022_cert

theorem rel023_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → (∀ x y, r x y → r y x → x = y) → (∀ x y, r x y ∨ r y x) → ∀ x y, x ≠ y → (r x y ∧ ¬ r y x) ∨ (r y x ∧ ¬ r x y)) := by
  intro α r hr ha ht x y hne
  rcases ht x y with hxy | hyx
  · left
    exact ⟨hxy, fun hyx => hne (ha x y hxy hyx)⟩
  · right
    exact ⟨hyx, fun hxy => hne (ha x y hxy hyx)⟩
#print axioms rel023_cert

theorem rel024_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x y, x ≠ y → r x y ∨ r y x) → ∀ x, r x x) := by
  intro h
  let r : Bool → Bool → Prop := fun x y => x = false ∧ y = true
  have htot : ∀ x y : Bool, x ≠ y → r x y ∨ r y x := by
    intro x y hne
    cases x <;> cases y
    · exact False.elim (hne rfl)
    · exact Or.inl ⟨rfl, rfl⟩
    · exact Or.inr ⟨rfl, rfl⟩
    · exact False.elim (hne rfl)
  have hloop := h r htot false
  cases hloop.2
#print axioms rel024_cert

theorem rel025_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → (∀ x y z, r x y → r y z → r x z) → (∀ x y, r x y → r y x → x = y) → ∀ x y, r x y → x ≠ y → ¬ r y x) := by
  intro α r hr ht ha x y hxy hne hyx
  exact hne (ha x y hxy hyx)
#print axioms rel025_cert

theorem rel026_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → (∀ x y z, r x y → r y z → r x z) → (∀ x y, r x y → r y x → x = y) → ∀ x y z, r x y → r y z → x ≠ z) := by
  intro h
  have hne : (() : Unit) ≠ () := h (fun x y : Unit => x = y) (fun _ => rfl) (fun _ _ _ h1 _ => h1) (fun _ _ h1 _ => h1) () () () rfl rfl
  exact hne rfl
#print axioms rel026_cert

theorem rel027_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, ¬ r x x) → (∀ x y z, r x y → r y z → r x z) → ∀ x y z, r x y → r y z → r z x → False) := by
  intro α r hi ht x y z hxy hyz hzx
  have hxz := ht x y z hxy hyz
  have hxx := ht x z x hxz hzx
  exact hi x hxx
#print axioms rel027_cert

theorem rel028_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x y z, r x y → r y z → r x z) → ∀ x y, r x y → ¬ r y x) := by
  intro h
  have hc := h (α := Unit) (fun _ _ => True) (fun _ _ _ _ _ => trivial) () () trivial
  exact hc trivial
#print axioms rel028_cert

theorem rel029_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → (∀ x y z, r x y → r y z → r x z) → (∀ x y, r x y → r y x → x = y) → ((∀ x, ¬ (r x x ∧ x ≠ x)) ∧ (∀ x y z, (r x y ∧ x ≠ y) → (r y z ∧ y ≠ z) → (r x z ∧ x ≠ z)))) := by
  intro α r hr ht ha
  constructor
  · intro x hx
    exact hx.2 rfl
  · intro x y z h1 h2
    rcases h1 with ⟨hxy, hxne⟩
    rcases h2 with ⟨hyz, hyne⟩
    constructor
    · exact ht x y z hxy hyz
    · intro hxz
      have hyx : r y x := by rw [← hxz] at hyz; exact hyz
      exact hxne (ha x y hxy hyx)
#print axioms rel029_cert

theorem rel030_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, ¬ r x x) → (∀ x y z, r x y → r y z → r x z) → ((∀ x, x = x ∨ r x x) ∧ (∀ x y, (x = y ∨ r x y) → (y = x ∨ r y x) → x = y) ∧ (∀ x y z, (x = y ∨ r x y) → (y = z ∨ r y z) → (x = z ∨ r x z)))) := by
  intro α r hi ht
  constructor
  · intro x
    exact Or.inl rfl
  · constructor
    · intro x y h1 h2
      rcases h1 with hEq | hxy
      · exact hEq
      · rcases h2 with hEq | hyx
        · exact hEq.symm
        · exact False.elim (hi x (ht x y x hxy hyx))
    · intro x y z h1 h2
      rcases h1 with hEq | hxy
      · cases hEq
        exact h2
      · rcases h2 with hEq | hyz
        · cases hEq
          exact Or.inr hxy
        · exact Or.inr (ht x y z hxy hyz)
#print axioms rel030_cert

theorem rel031_cert : ¬ (∀ {α : Type} (r : α → α → Prop), ∀ x y z, (x = y ∨ r x y) → (y = z ∨ r y z) → (x = z ∨ r x z)) := by
  intro h
  let r : Nat → Nat → Prop := fun x y => (x = 0 ∧ y = 1) ∨ (x = 1 ∧ y = 2)
  have hpath := h r 0 1 2 (Or.inr (Or.inl ⟨rfl, rfl⟩)) (Or.inr (Or.inr ⟨rfl, rfl⟩))
  rcases hpath with hEq | hEdge
  · omega
  · rcases hEdge with h01 | h12
    · omega
    · omega
#print axioms rel031_cert

theorem rel032_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x y z, r x y → r y z → r x z) → ∀ x y z, (x = y ∨ r x y) → (y = z ∨ r y z) → (x = z ∨ r x z)) := by
  intro α r ht x y z h1 h2
  rcases h1 with hEq | hxy
  · cases hEq
    exact h2
  · rcases h2 with hEq | hyz
    · cases hEq
      exact Or.inr hxy
    · exact Or.inr (ht x y z hxy hyz)
#print axioms rel032_cert

theorem rel033_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x y, (x = y ∨ r x y) ↔ r x y) ↔ (∀ x, r x x)) := by
  intro α r
  constructor
  · intro h x
    exact (h x x).mp (Or.inl rfl)
  · intro hr x y
    constructor
    · intro hxy
      rcases hxy with hEq | hrel
      · cases hEq
        exact hr x
      · exact hrel
    · intro hrel
      exact Or.inr hrel
#print axioms rel033_cert

theorem rel034_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x, ¬ r x x) → ∀ x, ¬ (x = x ∨ r x x)) := by
  intro h
  have hiri : ∀ x : Unit, ¬ (fun _ _ : Unit => False) x x := by
    intro x hx
    exact hx
  have hx := h (α := Unit) (fun _ _ => False) hiri ()
  exact hx (Or.inl rfl)
#print axioms rel034_cert

theorem rel035_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → r y x) → ∀ x y, (r x y ∨ r y x) ↔ r x y) := by
  intro α r hs x y
  constructor
  · intro h
    rcases h with hxy | hyx
    · exact hxy
    · exact hs y x hyx
  · intro hxy
    exact Or.inl hxy
#print axioms rel035_cert

theorem rel036_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x y z, r x y → r y z → r x z) → ∀ x y z, (r x y ∨ r y x) → (r y z ∨ r z y) → (r x z ∨ r z x)) := by
  intro h
  let r : Nat → Nat → Prop := fun x y => (x = 0 ∧ y = 1) ∨ (x = 2 ∧ y = 1)
  have ht : ∀ x y z, r x y → r y z → r x z := by
    intro x y z h1 h2
    rcases h1 with h1 | h1 <;> rcases h1 with ⟨h1a, h1b⟩
    · rcases h2 with ⟨h2a, h2b⟩ | ⟨h2a, h2b⟩ <;> omega
    · rcases h2 with ⟨h2a, h2b⟩ | ⟨h2a, h2b⟩ <;> omega
  have hpath := h r ht 0 1 2 (Or.inl (Or.inl ⟨rfl, rfl⟩)) (Or.inr (Or.inr ⟨rfl, rfl⟩))
  rcases hpath with h02 | h20
  · rcases h02 with h02 | h02 <;> rcases h02 with ⟨h1, h2⟩ <;> omega
  · rcases h20 with h20 | h20 <;> rcases h20 with ⟨h1, h2⟩ <;> omega
#print axioms rel036_cert

theorem rel037_cert : (∀ {α : Type} (r : α → α → Prop), ∀ x y, (r x y ∨ r y x) → (r y x ∨ r x y)) := by
  intro α r x y h
  rcases h with hxy | hyx
  · exact Or.inr hxy
  · exact Or.inl hyx
#print axioms rel037_cert

theorem rel038_cert : (∀ {α : Type} (r s : α → α → Prop), (∀ x y, s x y → s y x) → (∀ x y, r x y → s x y) → ∀ x y, (r x y ∨ r y x) → s x y) := by
  intro α r s hs hsub x y h
  rcases h with hxy | hyx
  · exact hsub x y hxy
  · exact hs y x (hsub y x hyx)
#print axioms rel038_cert

theorem rel039_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → r y x → x = y) → ∀ x y, (r x y ∨ r y x) → (r y x ∨ r x y) → x = y) := by
  intro h
  let r : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x y : Bool, r x y → r y x → x = y := by
    intro x y h1 h2
    cases x <;> cases y <;> simp [r] at h1 h2 ⊢
  have hanti := h r hr false true
    (Or.inl (Or.inr rfl)) (Or.inr (Or.inr rfl))
  cases hanti
#print axioms rel039_cert

theorem rel040_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → r y x) → (∀ x y z, r x y → r y z → r x z) → ((∀ x, x = x ∨ r x x) ∧ (∀ x y, (x = y ∨ r x y) → (y = x ∨ r y x)) ∧ (∀ x y z, (x = y ∨ r x y) → (y = z ∨ r y z) → (x = z ∨ r x z)))) := by
  intro α r hs ht
  constructor
  · intro x
    exact Or.inl rfl
  constructor
  · intro x y h
    rcases h with hEq | hxy
    · exact Or.inl hEq.symm
    · exact Or.inr (hs x y hxy)
  · intro x y z h1 h2
    rcases h1 with hEq1 | hxy
    · cases hEq1
      exact h2
    · rcases h2 with hEq2 | hyz
      · cases hEq2
        exact Or.inr hxy
      · exact Or.inr (ht x y z hxy hyz)
#print axioms rel040_cert

theorem rel041_cert : (∀ {α : Type} (r s : α → α → Prop), (∀ x y, r x y → s x y) → ∀ x y, Relation.TransGen r x y → Relation.TransGen s x y) := by
  intro α r s hsub x y h
  induction h with
  | single h => exact Relation.TransGen.single (hsub _ _ h)
  | tail _ hedge ih => exact Relation.TransGen.tail ih (hsub _ _ hedge)
#print axioms rel041_cert

theorem rel042_cert : (∀ {α : Type} (r : α → α → Prop) (x y z : α), Relation.TransGen r x y → Relation.TransGen r y z → Relation.TransGen r x z) := by
  intro α r x y z hxy hyz
  exact Relation.TransGen.trans hxy hyz
#print axioms rel042_cert

theorem rel043_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → r y x) → ∀ x y, Relation.TransGen r x y → Relation.TransGen r y x) := by
  intro α r hs x y h
  induction h with
  | single h => exact Relation.TransGen.single (hs _ _ h)
  | tail _ hedge ih => exact Relation.TransGen.trans (Relation.TransGen.single (hs _ _ hedge)) ih
#print axioms rel043_cert

theorem rel044_cert : ¬ (∀ {α : Type} (r : α → α → Prop), ∀ x : α, Relation.TransGen r x x) := by
  intro h
  let r : Unit → Unit → Prop := fun _ _ => False
  have ht := h r ()
  have hno : ∀ x y : Unit, Relation.TransGen r x y → False := by
    intro x y hxy
    induction hxy with
    | single hf => exact hf
    | tail _ hedge _ => exact hedge
  exact hno () () ht
#print axioms rel044_cert

theorem rel045_cert : (∀ {α : Type} (r s : α → α → Prop), (∀ x y z, s x y → s y z → s x z) → (∀ x y, r x y → s x y) → ∀ x y, Relation.TransGen r x y → s x y) := by
  intro α r s hst hsub x y h
  induction h with
  | single h => exact hsub _ _ h
  | tail _ hedge ih => exact hst _ _ _ ih (hsub _ _ hedge)
#print axioms rel045_cert

theorem rel046_cert : ¬ (∀ {α : Type} (r : α → α → Prop) (x y : α), Relation.TransGen r x y → r x y) := by
  intro h
  let r : Nat → Nat → Prop := fun x y => (x = 0 ∧ y = 1) ∨ (x = 1 ∧ y = 2)
  have hpath : Relation.TransGen r 0 2 := Relation.TransGen.tail (Relation.TransGen.single (Or.inl ⟨rfl, rfl⟩)) (Or.inr ⟨rfl, rfl⟩)
  have hback := h r 0 2 hpath
  rcases hback with h1 | h2
  · rcases h1 with ⟨_, h⟩; omega
  · rcases h2 with ⟨h, _⟩; omega
#print axioms rel046_cert

theorem rel047_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, ¬ r x x) → (∀ x y z, r x y → r y z → r x z) → ∀ x : α, ¬ Relation.TransGen r x x) := by
  intro α r hi ht x hcycle
  have hsub : ∀ x y, Relation.TransGen r x y → r x y := by
    intro a b hab
    induction hab with
    | single h => exact h
    | tail _ hedge ih => exact ht _ _ _ ih hedge
  exact hi x (hsub x x hcycle)
#print axioms rel047_cert

theorem rel048_cert : (∀ {α : Type} (r : α → α → Prop) (x y z : α), (x = y ∨ Relation.TransGen r x y) → (y = z ∨ Relation.TransGen r y z) → (x = z ∨ Relation.TransGen r x z)) := by
  intro α r x y z h1 h2
  rcases h1 with hEq1 | hxy
  · rcases h2 with hEq2 | hyz
    · exact Or.inl (hEq1.trans hEq2)
    · cases hEq1
      exact Or.inr hyz
  · rcases h2 with hEq2 | hyz
    · cases hEq2
      exact Or.inr hxy
    · exact Or.inr (Relation.TransGen.trans hxy hyz)
#print axioms rel048_cert

theorem rel049_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → (∀ x y z, r x y → r y z → r x z) → ∀ x y, (x = y ∨ Relation.TransGen r x y) ↔ r x y) := by
  intro α r hr ht x y
  constructor
  · intro h
    rcases h with hEq | htg
    · cases hEq
      exact hr x
    · induction htg with
      | single h => exact h
      | tail _ hedge ih => exact ht _ _ _ ih hedge
  · intro hxy
    exact Or.inr (Relation.TransGen.single hxy)
#print axioms rel049_cert

theorem rel050_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → r y x) → ∀ x y, (x = y ∨ Relation.TransGen r x y) → (y = x ∨ Relation.TransGen r y x) → x = y) := by
  intro h
  have hs : ∀ x y : Bool, (fun _ _ : Bool => True) x y → (fun _ _ : Bool => True) y x := fun _ _ _ => trivial
  have heq := h (α := Bool) (fun _ _ => True) hs false true
    (Or.inr (Relation.TransGen.single trivial)) (Or.inr (Relation.TransGen.single trivial))
  cases heq
#print axioms rel050_cert

theorem rel051_cert : (∀ {α : Type} (r s : α → α → Prop), (∀ x, s x x) → (∀ x y z, s x y → s y z → s x z) → (∀ x y, r x y → s x y) → ∀ x y, (x = y ∨ Relation.TransGen r x y) → s x y) := by
  intro α r s hsr hst hsub x y h
  rcases h with hEq | htg
  · cases hEq
    exact hsr x
  · induction htg with
    | single h => exact hsub _ _ h
    | tail _ hedge ih => exact hst _ _ _ ih (hsub _ _ hedge)
#print axioms rel051_cert

theorem rel052_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x y z, r x y → r y z → r x z) → ∀ x y, (x = y ∨ r x y) → r x y) := by
  intro h
  let r : Unit → Unit → Prop := fun _ _ => False
  have ht : ∀ x y z, r x y → r y z → r x z := by
    intro x y z h1 h2
    exact h1
  have hfalse := h r ht () () (Or.inl rfl)
  exact hfalse
#print axioms rel052_cert

theorem rel053_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → r y x) → ∀ x y, (x = y ∨ Relation.TransGen r x y) → (y = x ∨ Relation.TransGen r y x)) := by
  intro α r hs x y h
  rcases h with hEq | htg
  · exact Or.inl hEq.symm
  · right
    induction htg with
    | single h => exact Relation.TransGen.single (hs _ _ h)
    | tail _ hedge ih => exact Relation.TransGen.trans (Relation.TransGen.single (hs _ _ hedge)) ih
#print axioms rel053_cert

theorem rel054_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, x = x ∨ Relation.TransGen (fun a b => r a b ∨ r b a) x x) ∧ (∀ x y, (x = y ∨ Relation.TransGen (fun a b => r a b ∨ r b a) x y) → (y = x ∨ Relation.TransGen (fun a b => r a b ∨ r b a) y x)) ∧ (∀ x y z, (x = y ∨ Relation.TransGen (fun a b => r a b ∨ r b a) x y) → (y = z ∨ Relation.TransGen (fun a b => r a b ∨ r b a) y z) → (x = z ∨ Relation.TransGen (fun a b => r a b ∨ r b a) x z))) := by
  intro α r
  have hTG : ∀ x y, Relation.TransGen (fun a b => r a b ∨ r b a) x y → Relation.TransGen (fun a b => r a b ∨ r b a) y x := by
    intro x y h
    induction h with
    | single h => exact Relation.TransGen.single (Or.symm h)
    | tail _ hedge ih => exact Relation.TransGen.trans (Relation.TransGen.single (Or.symm hedge)) ih
  constructor
  · intro x
    exact Or.inl rfl
  · constructor
    · intro x y h
      rcases h with hEq | htg
      · exact Or.inl hEq.symm
      · exact Or.inr (hTG x y htg)
    · intro x y z h1 h2
      rcases h1 with hEq1 | hxy
      · rcases h2 with hEq2 | hyz
        · exact Or.inl (hEq1.trans hEq2)
        · cases hEq1
          exact Or.inr hyz
      · rcases h2 with hEq2 | hyz
        · cases hEq2
          exact Or.inr hxy
        · exact Or.inr (Relation.TransGen.trans hxy hyz)
#print axioms rel054_cert

theorem rel055_cert : (∀ {α : Type} (r e : α → α → Prop), (∀ x, e x x) → (∀ x y, e x y → e y x) → (∀ x y z, e x y → e y z → e x z) → (∀ x y, r x y → e x y) → ∀ x y, (x = y ∨ Relation.TransGen (fun a b => r a b ∨ r b a) x y) → e x y) := by
  intro α r e hre hsy htr hsub x y h
  rcases h with hEq | htg
  · cases hEq
    exact hre x
  · have hbase : ∀ a b, r a b ∨ r b a → e a b := by
      intro a b hb
      rcases hb with hr | hr
      · exact hsub a b hr
      · exact hsy b a (hsub b a hr)
    induction htg with
    | single h => exact hbase _ _ h
    | tail _ hedge ih => exact htr _ _ _ ih (hbase _ _ hedge)
#print axioms rel055_cert

theorem rel056_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → r y x) → ∀ x y z, (x = y ∨ r x y) → (y = z ∨ r y z) → (x = z ∨ r x z)) := by
  intro h
  let r : Nat → Nat → Prop := fun x y => (x = 0 ∧ y = 1) ∨ (x = 1 ∧ y = 0) ∨ (x = 1 ∧ y = 2) ∨ (x = 2 ∧ y = 1)
  have hs : ∀ x y, r x y → r y x := by
    intro x y hxy
    rcases hxy with h | h | h | h <;> rcases h with ⟨rfl, rfl⟩ <;> simp [r]
  have hpath := h r hs 0 1 2 (Or.inr (Or.inl ⟨rfl, rfl⟩)) (Or.inr (Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩))))
  rcases hpath with hEq | hrel
  · omega
  · rcases hrel with h | h | h | h <;> rcases h with ⟨h1, h2⟩ <;> omega
#print axioms rel056_cert

theorem rel057_cert : (∀ {α : Type} (r : α → α → Prop) (x y : α), Relation.TransGen (fun a b => r b a) x y ↔ Relation.TransGen r y x) := by
  intro α r x y
  constructor
  · intro h
    induction h with
    | single h => exact Relation.TransGen.single h
    | tail _ hedge ih => exact Relation.TransGen.trans (Relation.TransGen.single hedge) ih
  · intro h
    induction h with
    | single h => exact Relation.TransGen.single h
    | tail _ hedge ih => exact Relation.TransGen.trans (Relation.TransGen.single hedge) ih
#print axioms rel057_cert

theorem rel058_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → r y x → x = y) → ∀ x y, (x = y ∨ Relation.TransGen (fun a b => r a b ∨ r b a) x y) → (y = x ∨ Relation.TransGen (fun a b => r a b ∨ r b a) y x) → x = y) := by
  intro h
  let r : Bool → Bool → Prop := fun x y => x = false ∧ y = true
  have ha : ∀ x y : Bool, r x y → r y x → x = y := by
    intro x y h1 h2
    rcases h1 with ⟨hx, hy⟩
    rcases h2 with ⟨hx', hy'⟩
    cases hx
    cases hy'
  have hq1 : false = true ∨ Relation.TransGen (fun a b => r a b ∨ r b a) false true := Or.inr (Relation.TransGen.single (Or.inl ⟨rfl, rfl⟩))
  have hq2 : true = false ∨ Relation.TransGen (fun a b => r a b ∨ r b a) true false := Or.inr (Relation.TransGen.single (Or.inr ⟨rfl, rfl⟩))
  have heq := h r ha false true hq1 hq2
  cases heq
#print axioms rel058_cert

theorem rel059_cert : (∀ {α : Type} (r s : α → α → Prop) (x z : α), (∃ y, r z y ∧ s y x) ↔ (∃ y, s y x ∧ r z y)) := by
  intro α r s x z
  constructor
  · intro h
    rcases h with ⟨y, h1, h2⟩
    exact ⟨y, h2, h1⟩
  · intro h
    rcases h with ⟨y, h1, h2⟩
    exact ⟨y, h2, h1⟩
#print axioms rel059_cert

theorem rel060_cert : (∀ {α : Type} (r s : α → α → Prop), (∀ x, r x x) → (∀ x, s x x) → ∀ x, ∃ y, r x y ∧ s y x) := by
  intro α r s hr hs x
  exact ⟨x, hr x, hs x⟩
#print axioms rel060_cert

theorem rel061_cert : ¬ (∀ {α : Type} (r s : α → α → Prop), (∀ x y, r x y → r y x) → (∀ x y, s x y → s y x) → ∀ x z, (∃ y, r x y ∧ s y z) → ∃ y, r z y ∧ s y x) := by
  intro h
  let r : Nat → Nat → Prop := fun x y => (x = 0 ∧ y = 1) ∨ (x = 1 ∧ y = 0)
  let s : Nat → Nat → Prop := fun x y => (x = 1 ∧ y = 2) ∨ (x = 2 ∧ y = 1)
  have hr : ∀ x y, r x y → r y x := by
    intro x y hxy
    rcases hxy with h | h <;> rcases h with ⟨rfl, rfl⟩ <;> simp [r]
  have hs : ∀ x y, s x y → s y x := by
    intro x y hxy
    rcases hxy with h | h <;> rcases h with ⟨rfl, rfl⟩ <;> simp [s]
  have hcomp := h r s hr hs 0 2 ⟨1, Or.inl ⟨rfl, rfl⟩, Or.inl ⟨rfl, rfl⟩⟩
  rcases hcomp with ⟨y, hry, hsy⟩
  rcases hry with h | h <;> rcases h with ⟨h1, h2⟩ <;> omega
#print axioms rel061_cert

theorem rel062_cert : (∀ {α : Type} (r s t : α → α → Prop) (x w : α), (∃ y, (∃ z, r x z ∧ s z y) ∧ t y w) ↔ (∃ y, r x y ∧ (∃ z, s y z ∧ t z w))) := by
  intro α r s t x w
  constructor
  · intro h
    rcases h with ⟨b, hinner, tbw⟩
    rcases hinner with ⟨a, rxa, sba⟩
    exact ⟨a, rxa, ⟨b, sba, tbw⟩⟩
  · intro h
    rcases h with ⟨a, rxa, hinner⟩
    rcases hinner with ⟨b, sba, tbw⟩
    exact ⟨b, ⟨a, rxa, sba⟩, tbw⟩
#print axioms rel062_cert

theorem rel063_cert : (∀ {α β : Type} (f : α → β) (r : β → β → Prop), ((∀ x, r x x) ∧ (∀ x y, r x y → r y x) ∧ (∀ x y z, r x y → r y z → r x z)) → ((∀ x, r (f x) (f x)) ∧ (∀ x y, r (f x) (f y) → r (f y) (f x)) ∧ (∀ x y z, r (f x) (f y) → r (f y) (f z) → r (f x) (f z)))) := by
  intro α β f r hr
  rcases hr with ⟨h1, h2, h3⟩
  constructor
  · intro x
    exact h1 (f x)
  · constructor
    · intro x y hxy
      exact h2 (f x) (f y) hxy
    · intro x y z hxy hyz
      exact h3 (f x) (f y) (f z) hxy hyz
#print axioms rel063_cert

theorem rel064_cert : ¬ (∀ {α β : Type} (f : α → β) (r : β → β → Prop), (∀ x y, r x y → r y x → x = y) → ∀ x y, r (f x) (f y) → r (f y) (f x) → x = y) := by
  intro h
  have hr : ∀ x y : Unit, x = y → y = x → x = y := by
    intro x y h1 h2
    exact h1
  have hanti := h (α := Bool) (β := Unit) (fun _ => ()) (fun x y : Unit => x = y) hr false true
  have hff : (fun x y : Unit => x = y) ((fun _ : Bool => ()) false) ((fun _ : Bool => ()) true) := rfl
  have hft : (fun x y : Unit => x = y) ((fun _ : Bool => ()) true) ((fun _ : Bool => ()) false) := rfl
  have heq := hanti hff hft
  cases heq
#print axioms rel064_cert

theorem rel065_cert : (∀ {α β : Type} (f : α → β) (r : β → β → Prop), Function.Injective f → ((∀ x, r x x) ∧ (∀ x y, r x y → r y x → x = y) ∧ (∀ x y z, r x y → r y z → r x z)) → ((∀ x, r (f x) (f x)) ∧ (∀ x y, r (f x) (f y) → r (f y) (f x) → x = y) ∧ (∀ x y z, r (f x) (f y) → r (f y) (f z) → r (f x) (f z)))) := by
  intro α β f r hf hr
  rcases hr with ⟨h1, h2, h3⟩
  constructor
  · intro x
    exact h1 (f x)
  · constructor
    · intro x y hxy hyx
      exact hf (h2 (f x) (f y) hxy hyx)
    · intro x y z hxy hyz
      exact h3 (f x) (f y) (f z) hxy hyz
#print axioms rel065_cert

theorem rel066_cert : (∀ {α β : Type} (f : α → β) (r : β → β → Prop), Function.Injective f → (∀ u v, u ≠ v → r u v ∨ r v u) → ∀ x y, x ≠ y → r (f x) (f y) ∨ r (f y) (f x)) := by
  intro α β f r hf htot x y hne
  exact htot (f x) (f y) (fun hEq => hne (hf hEq))
#print axioms rel066_cert

theorem rel067_cert : ¬ (∀ {α β : Type} (f : α → β) (r : β → β → Prop), (∀ u v, u ≠ v → r u v ∨ r v u) → ∀ x y, x ≠ y → r (f x) (f y) ∨ r (f y) (f x)) := by
  intro h
  have htot : ∀ u v : Unit, u ≠ v → (fun _ _ : Unit => False) u v ∨ (fun _ _ : Unit => False) v u := by
    intro u v hne
    exact False.elim (hne (by cases u; cases v; rfl))
  have hbad := h (α := Bool) (β := Unit) (fun _ : Bool => ()) (fun _ _ : Unit => False) htot false true (by decide)
  rcases hbad with h1 | h2
  · exact h1
  · exact h2
#print axioms rel067_cert

theorem rel068_cert : ¬ (∀ {α : Type} (r s : α → α → Prop), (∀ x y z, r x y → r y z → r x z) → (∀ x y z, s x y → s y z → s x z) → ∀ x y z, (∃ a, r x a ∧ s a y) → (∃ b, r y b ∧ s b z) → ∃ c, r x c ∧ s c z) := by
  intro h
  let r : Nat → Nat → Prop := fun x y => (x = 0 ∧ y = 1) ∨ (x = 2 ∧ y = 3)
  let s : Nat → Nat → Prop := fun x y => (x = 1 ∧ y = 2) ∨ (x = 3 ∧ y = 4)
  have hr : ∀ x y z, r x y → r y z → r x z := by
    intro x y z h1 h2
    rcases h1 with ⟨hx, hy⟩ | ⟨hx, hy⟩ <;> rcases h2 with ⟨hy', hz⟩ | ⟨hy', hz⟩ <;> omega
  have hs : ∀ x y z, s x y → s y z → s x z := by
    intro x y z h1 h2
    rcases h1 with ⟨hx, hy⟩ | ⟨hx, hy⟩ <;> rcases h2 with ⟨hy', hz⟩ | ⟨hy', hz⟩ <;> omega
  have h1 : ∃ a, r 0 a ∧ s a 2 := ⟨1, Or.inl ⟨rfl, rfl⟩, Or.inl ⟨rfl, rfl⟩⟩
  have h2 : ∃ b, r 2 b ∧ s b 4 := ⟨3, Or.inr ⟨rfl, rfl⟩, Or.inr ⟨rfl, rfl⟩⟩
  have hbad := h r s hr hs 0 2 4 h1 h2
  rcases hbad with ⟨c, hrc, hsc⟩
  rcases hrc with ⟨h1c, hc1⟩ | ⟨h2c, hc3⟩ <;> rcases hsc with ⟨hc1', hc2'⟩ | ⟨hc3', hc4'⟩ <;> omega
#print axioms rel068_cert

theorem rel069_cert : ¬ (∀ {α : Type} (r s : α → α → Prop), (∀ x y, r x y ∨ r y x) → (∀ x y, s x y ∨ s y x) → ∀ x y, (r x y ∧ s x y) ∨ (r y x ∧ s y x)) := by
  intro h
  let r : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  let s : Bool → Bool → Prop := fun x y => x = true ∨ y = false
  have hrt : ∀ x y : Bool, r x y ∨ r y x := by
    intro x y
    cases x <;> cases y <;> simp [r]
  have hst : ∀ x y : Bool, s x y ∨ s y x := by
    intro x y
    cases x <;> cases y <;> simp [s]
  have hbad := h r s hrt hst false true
  have hno : ¬ ((r false true ∧ s false true) ∨ (r true false ∧ s true false)) := by decide
  exact hno hbad
#print axioms rel069_cert

theorem rel070_cert : (∀ {α : Type} (r s : α → α → Prop), (∀ x y, r x y → ¬ r y x) → (∀ x y, s x y → ¬ s y x) → ∀ x y, (r x y ∧ s x y) → ¬ (r y x ∧ s y x)) := by
  intro α r s hr hs x y hxy hrev
  exact hr x y hxy.1 hrev.1
#print axioms rel070_cert

theorem rel071_cert : ¬ (∀ {α : Type} (r s : α → α → Prop), (∀ x y, r x y → ¬ r y x) → (∀ x y, s x y → ¬ s y x) → ∀ x y, (r x y ∨ s x y) → ¬ (r y x ∨ s y x)) := by
  intro h
  let r : Bool → Bool → Prop := fun x y => x = false ∧ y = true
  let s : Bool → Bool → Prop := fun x y => x = true ∧ y = false
  have hr : ∀ x y, r x y → ¬ r y x := by
    intro x y hxy hyx
    rcases hxy with ⟨rfl, rfl⟩
    rcases hyx with ⟨h, _⟩
    cases h
  have hs : ∀ x y, s x y → ¬ s y x := by
    intro x y hxy hyx
    rcases hxy with ⟨rfl, rfl⟩
    rcases hyx with ⟨h, _⟩
    cases h
  have hbad := h r s hr hs false true (Or.inl ⟨rfl, rfl⟩)
  exact hbad (Or.inr ⟨rfl, rfl⟩)
#print axioms rel071_cert

theorem rel072_cert : (∀ {α : Type} (r s : α → α → Prop), (∀ x, ¬ r x x) → (∀ x, ¬ s x x) → ∀ x, ¬ (r x x ∨ s x x)) := by
  intro α r s hr hs x hx
  rcases hx with h1 | h2
  · exact hr x h1
  · exact hs x h2
#print axioms rel072_cert

theorem rel073_cert : (∀ {α β : Type} (f : α → β), (∀ x, f x = f x) ∧ (∀ x y, f x = f y → f y = f x) ∧ (∀ x y z, f x = f y → f y = f z → f x = f z)) := by
  intro α β f
  exact ⟨fun x => rfl, fun x y h => h.symm, fun x y z h1 h2 => h1.trans h2⟩
#print axioms rel073_cert

theorem rel074_cert : ¬ (∀ {α : Type} (r : α → α → Prop), ((∀ x, r x x) ∧ (∀ x y, r x y → r y x) ∧ (∀ x y z, r x y → r y z → r x z)) → ∃ f : α → α, Function.Injective f ∧ ∀ x y, r x y ↔ f x = f y) := by
  intro h
  let r : Bool → Bool → Prop := fun _ _ => True
  have he : (∀ x, r x x) ∧ (∀ x y, r x y → r y x) ∧ (∀ x y z, r x y → r y z → r x z) := ⟨fun _ => trivial, fun _ _ _ => trivial, fun _ _ _ _ _ => trivial⟩
  have hres := h r he
  rcases hres with ⟨f, hf, hker⟩
  have heq : f false = f true := (hker false true).mp trivial
  have hneq : false = true := hf heq
  cases hneq
#print axioms rel074_cert

theorem rel075_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → ((∀ x y, r x y → r y x → x = y) ↔ (∀ x y, (r x y ∧ x ≠ y) → ¬ (r y x ∧ y ≠ x)))) := by
  intro α r hr
  constructor
  · intro ha x y hxy hrev
    exact hxy.2 (ha x y hxy.1 hrev.1)
  · intro hasym x y hxy hyx
    exact Classical.byContradiction (fun hne => hasym x y ⟨hxy, hne⟩ ⟨hyx, fun hyxEq => hne hyxEq.symm⟩)
#print axioms rel075_cert

theorem rel076_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x, ¬ r x x) → (∀ x y z, r x y → r y z → r x z) → ∀ x y, x ≠ y → r x y ∨ r y x) := by
  intro h
  let r : Bool → Bool → Prop := fun _ _ => False
  have hi : ∀ x : Bool, ¬ r x x := fun x hx => hx
  have ht : ∀ x y z : Bool, r x y → r y z → r x z := fun _ _ _ h1 _ => h1
  have hbad := h r hi ht false true (by decide)
  rcases hbad with h1 | h2
  · exact h1
  · exact h2
#print axioms rel076_cert

theorem rel077_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, ¬ r x x) → (∀ x y z, r x y → r y z → r x z) → (∀ x y, x ≠ y → r x y ∨ r y x) → ∀ x y, x ≠ y → (r x y ∧ ¬ r y x) ∨ (r y x ∧ ¬ r x y)) := by
  intro α r hi ht htot x y hne
  rcases htot x y hne with hxy | hyx
  · left
    exact ⟨hxy, fun hyx => hi x (ht x y x hxy hyx)⟩
  · right
    exact ⟨hyx, fun hxy => hi y (ht y x y hyx hxy)⟩
#print axioms rel077_cert

theorem rel078_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → (∀ x y z, r x y → r y z → r x z) → ((∀ x, r x x ∧ r x x) ∧ (∀ x y, (r x y ∧ r y x) → (r y x ∧ r x y)) ∧ (∀ x y z, (r x y ∧ r y x) → (r y z ∧ r z y) → (r x z ∧ r z x)))) := by
  intro α r hr ht
  constructor
  · intro x
    exact ⟨hr x, hr x⟩
  · constructor
    · intro x y hxy
      exact ⟨hxy.2, hxy.1⟩
    · intro x y z h1 h2
      constructor
      · exact ht x y z h1.1 h2.1
      · exact ht z y x h2.2 h1.2
#print axioms rel078_cert

theorem rel079_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → (∀ x y z, r x y → r y z → r x z) → ∀ x y z, (r x y ∧ x ≠ y) → (r y z ∧ y ≠ z) → (r x z ∧ x ≠ z)) := by
  intro h
  let r : Bool → Bool → Prop := fun _ _ => True
  have hr : ∀ x : Bool, r x x := fun _ => trivial
  have ht : ∀ x y z : Bool, r x y → r y z → r x z := fun _ _ _ _ _ => trivial
  have hbad := h r hr ht false true false ⟨trivial, by decide⟩ ⟨trivial, by decide⟩
  exact hbad.2 rfl
#print axioms rel079_cert

theorem rel080_cert : (∀ {α : Type} (r e : α → α → Prop), (∀ x, r x x) → (∀ x y z, r x y → r y z → r x z) → (∀ x y, r x y → r y x → x = y) → (∀ x, e x x) → (∀ x y, e x y → e y x) → (∀ x y z, e x y → e y z → e x z) → (∀ x y, e x y → r x y) → ∀ x y, e x y → x = y) := by
  intro α r e hrR htR haR heR heS heT hsub x y hxy
  exact haR x y (hsub x y hxy) (hsub y x (heS x y hxy))
#print axioms rel080_cert

theorem rel081_cert : (∀ {α : Type} (r : α → α → Prop) (x z : α), (∃ y, r x y ∧ r z y) → (∃ y, r z y ∧ r x y)) := by
  intro α r x z h
  rcases h with ⟨y, h1, h2⟩
  exact ⟨y, h2, h1⟩
#print axioms rel081_cert

theorem rel082_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x y z, r x y → r y z → r x z) → ∀ x z : α, (∃ y, r x y ∧ r y z) → r x z) := by
  intro α r ht x z h
  rcases h with ⟨y, h1, h2⟩
  exact ht x y z h1 h2
#print axioms rel082_cert

theorem rel083_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → r y x) → ∀ x z : α, (∃ y, r x y ∧ r y z) → ∃ y, r z y ∧ r y x) := by
  intro α r hs x z h
  rcases h with ⟨y, hxy, hyz⟩
  exact ⟨y, hs y z hyz, hs x y hxy⟩
#print axioms rel083_cert

theorem rel084_cert : ¬ (∀ {α : Type} (r s : α → α → Prop), (∀ x y, r x y → ¬ r y x) → (∀ x y, s x y → ¬ s y x) → ∀ x z : α, (∃ y, r x y ∧ s y z) → ¬ ∃ y, r z y ∧ s y x) := by
  intro h
  let r : Bool → Bool → Prop := fun x y => x = false ∧ y = true
  let s : Bool → Bool → Prop := fun x y => x = true ∧ y = false
  have hr : ∀ x y, r x y → ¬ r y x := by
    intro x y hxy hyx
    rcases hxy with ⟨rfl, rfl⟩
    rcases hyx with ⟨h, _⟩
    cases h
  have hs : ∀ x y, s x y → ¬ s y x := by
    intro x y hxy hyx
    rcases hxy with ⟨rfl, rfl⟩
    rcases hyx with ⟨h, _⟩
    cases h
  have hself : ∃ y : Bool, r false y ∧ s y false := ⟨true, ⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩
  have hbad : ¬ ∃ y : Bool, r false y ∧ s y false := h r s hr hs false false hself
  exact hbad hself
#print axioms rel084_cert

theorem rel085_cert : ¬ (∀ {α : Type} (r s : α → α → Prop), (∀ x, ¬ r x x) → (∀ x, ¬ s x x) → ∀ x, ¬ (∃ y, r x y ∧ s y x)) := by
  intro h
  let r : Bool → Bool → Prop := fun x y => x = false ∧ y = true
  let s : Bool → Bool → Prop := fun x y => x = true ∧ y = false
  have hr : ∀ x : Bool, ¬ r x x := by
    intro x hx
    rcases hx with ⟨h1, h2⟩
    cases h1
    cases h2
  have hs : ∀ x : Bool, ¬ s x x := by
    intro x hx
    rcases hx with ⟨h1, h2⟩
    cases h1
    cases h2
  have hloop : ∃ y : Bool, r false y ∧ s y false := ⟨true, ⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩
  exact h r s hr hs false hloop
#print axioms rel085_cert

theorem rel086_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → r y x) → (∀ x y z, r x y → r y z → r x z) → ∀ x, r x x) := by
  intro h
  let r : Bool → Bool → Prop := fun x y => x = true ∧ y = true
  have hs : ∀ x y, r x y → r y x := by
    intro x y hxy
    exact ⟨hxy.2, hxy.1⟩
  have ht : ∀ x y z, r x y → r y z → r x z := by
    intro x y z h1 h2
    exact ⟨h1.1, h2.2⟩
  have hloop := h r hs ht false
  cases hloop.1
#print axioms rel086_cert

theorem rel087_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → (∀ x y, r x y → r y x) → (∀ x y z, r x y → r y z → r x z)) := by
  intro h
  let r : Nat → Nat → Prop := fun x y => x = y ∨ (x = 0 ∧ y = 1) ∨ (x = 1 ∧ y = 0) ∨ (x = 1 ∧ y = 2) ∨ (x = 2 ∧ y = 1)
  have hr : ∀ x : Nat, r x x := fun x => Or.inl rfl
  have hs : ∀ x y : Nat, r x y → r y x := by
    intro x y hxy
    rcases hxy with rfl | h | h | h | h
    · exact Or.inl rfl
    · rcases h with ⟨rfl, rfl⟩; simp [r]
    · rcases h with ⟨rfl, rfl⟩; simp [r]
    · rcases h with ⟨rfl, rfl⟩; simp [r]
    · rcases h with ⟨rfl, rfl⟩; simp [r]
  have h01 : r 0 1 := by simp [r]
  have h12 : r 1 2 := by simp [r]
  have hbad := h r hr hs 0 1 2 h01 h12
  simp [r] at hbad
#print axioms rel087_cert

theorem rel088_cert : (∀ {α : Type} (r : α → α → Prop), (((∀ x, r x x) ∧ (∀ x y, r x y → r y x) ∧ (∀ x y z, r x y → r y z → r x z)) ∧ ((∀ x, r x x) ∧ (∀ x y, r x y → r y x → x = y) ∧ (∀ x y z, r x y → r y z → r x z))) ↔ (∀ x y, r x y ↔ x = y)) := by
  intro α r
  constructor
  · intro h
    rcases h with ⟨heq, hpo⟩
    intro x y
    constructor
    · intro hxy
      exact hpo.2.1 x y hxy (heq.2.1 x y hxy)
    · intro hEq
      cases hEq
      exact hpo.1 x
  · intro hEqRel
    constructor
    · constructor
      · intro x
        exact (hEqRel x x).mpr rfl
      · constructor
        · intro x y hxy
          have h1 : x = y := (hEqRel x y).mp hxy
          exact (hEqRel y x).mpr h1.symm
        · intro x y z hxy hyz
          have h1 : x = y := (hEqRel x y).mp hxy
          have h2 : y = z := (hEqRel y z).mp hyz
          exact (hEqRel x z).mpr (h1.trans h2)
    · constructor
      · intro x
        exact (hEqRel x x).mpr rfl
      · constructor
        · intro x y hxy hyx
          exact (hEqRel x y).mp hxy
        · intro x y z hxy hyz
          have h1 : x = y := (hEqRel x y).mp hxy
          have h2 : y = z := (hEqRel y z).mp hyz
          exact (hEqRel x z).mpr (h1.trans h2)
#print axioms rel088_cert

theorem rel089_cert : ¬ (∀ {α : Type} (r s : α → α → Prop), ((∀ x, r x x) ∧ (∀ x y, r x y → r y x) ∧ (∀ x y z, r x y → r y z → r x z)) → ((∀ x, s x x) ∧ (∀ x y, s x y → s y x) ∧ (∀ x y z, s x y → s y z → s x z)) → ∀ x y z, (∃ a, r x a ∧ s a y) → (∃ b, r y b ∧ s b z) → ∃ c, r x c ∧ s c z) := by
  intro h
  let fR : Option Bool → Bool := fun x => match x with | none => false | some _ => true
  let fS : Option Bool → Bool := fun x => match x with | none => false | some b => b
  let r : Option Bool → Option Bool → Prop := fun x y => fR x = fR y
  let s : Option Bool → Option Bool → Prop := fun x y => fS x = fS y
  have hr : (∀ x, r x x) ∧ (∀ x y, r x y → r y x) ∧ (∀ x y z, r x y → r y z → r x z) := by
    exact ⟨fun x => rfl, fun x y hxy => hxy.symm, fun x y z hxy hyz => hxy.trans hyz⟩
  have hs : (∀ x, s x x) ∧ (∀ x y, s x y → s y x) ∧ (∀ x y z, s x y → s y z → s x z) := by
    exact ⟨fun x => rfl, fun x y hxy => hxy.symm, fun x y z hxy hyz => hxy.trans hyz⟩
  have h1 : ∃ a, r none a ∧ s a (some false) := ⟨none, by decide, by decide⟩
  have h2 : ∃ b, r (some false) b ∧ s b (some true) := ⟨some true, by decide, by decide⟩
  have hbad := h r s hr hs none (some false) (some true) h1 h2
  rcases hbad with ⟨c, hrc, hsc⟩
  cases c with
  | none => simp [s, fS] at hsc
  | some b =>
      cases b
      · simp [s, fS] at hsc
      · simp [r, fR] at hrc
#print axioms rel089_cert

theorem rel090_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x y z, r x y → r y z → r x z) → ∀ x y z, ¬ r x y → ¬ r y z → ¬ r x z) := by
  intro h
  let r : Bool → Bool → Prop := fun x y => x = y
  have ht : ∀ x y z, r x y → r y z → r x z := by
    intro x y z h1 h2
    exact h1.trans h2
  have hbad := h r ht false true false (by decide) (by decide)
  exact hbad rfl
#print axioms rel090_cert

theorem rel091_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → r y x → x = y) → ∀ x y, ¬ r x y → ¬ r y x → x = y) := by
  intro h
  let r : Bool → Bool → Prop := fun x y => x = y
  have ha : ∀ x y, r x y → r y x → x = y := by
    intro x y h1 h2
    exact h1
  have hbad := h r ha false true (by decide) (by decide)
  cases hbad
#print axioms rel091_cert

theorem rel092_cert : ¬ (∀ {α : Type} (r e : α → α → Prop), ((∀ x, r x x) ∧ (∀ x y, r x y → r y x) ∧ (∀ x y z, r x y → r y z → r x z)) → ((∀ x, e x x) ∧ (∀ x y, e x y → e y x → x = y) ∧ (∀ x y z, e x y → e y z → e x z)) → ∀ x y, (r x y ∧ e x y) ↔ x = y) := by
  intro h
  let r : Bool → Bool → Prop := fun _ _ => True
  let e : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : (∀ x : Bool, r x x) ∧ (∀ x y : Bool, r x y → r y x) ∧ (∀ x y z : Bool, r x y → r y z → r x z) := ⟨fun _ => trivial, fun _ _ _ => trivial, fun _ _ _ _ _ => trivial⟩
  have he : (∀ x : Bool, e x x) ∧ (∀ x y : Bool, e x y → e y x → x = y) ∧ (∀ x y z : Bool, e x y → e y z → e x z) := by
    constructor
    · intro x
      cases x
      · exact Or.inl rfl
      · exact Or.inr rfl
    constructor
    · intro x y h1 h2
      cases x <;> cases y <;> simp [e] at h1 h2 ⊢
    · intro x y z h1 h2
      cases x <;> cases y <;> cases z <;> simp [e] at h1 h2 ⊢
  have hiff := h r e hr he false true
  have hentry : r false true ∧ e false true := ⟨trivial, Or.inl rfl⟩
  have hneq : false = true := (hiff.mp hentry)
  cases hneq
#print axioms rel092_cert

theorem rel093_cert : ¬ (∀ {α : Type} (r s : α → α → Prop), ((∀ x, r x x) ∧ (∀ x y, r x y → r y x → x = y) ∧ (∀ x y z, r x y → r y z → r x z)) → ((∀ x, s x x) ∧ (∀ x y, s x y → s y x → x = y) ∧ (∀ x y z, s x y → s y z → s x z)) → ∀ x y, (∃ a, r x a ∧ s a y) → (∃ b, r y b ∧ s b x) → x = y) := by
  intro h
  let r : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  let s : Bool → Bool → Prop := fun x y => x = true ∨ y = false
  have hr : (∀ x : Bool, r x x) ∧ (∀ x y : Bool, r x y → r y x → x = y) ∧ (∀ x y z : Bool, r x y → r y z → r x z) := by
    constructor
    · intro x
      cases x
      · exact Or.inl rfl
      · exact Or.inr rfl
    constructor
    · intro x y h1 h2
      cases x <;> cases y <;> simp [r] at h1 h2 ⊢
    · intro x y z h1 h2
      cases x <;> cases y <;> cases z <;> simp [r] at h1 h2 ⊢
  have hs : (∀ x : Bool, s x x) ∧ (∀ x y : Bool, s x y → s y x → x = y) ∧ (∀ x y z : Bool, s x y → s y z → s x z) := by
    constructor
    · intro x
      cases x
      · exact Or.inr rfl
      · exact Or.inl rfl
    constructor
    · intro x y h1 h2
      cases x <;> cases y <;> simp [s] at h1 h2 ⊢
    · intro x y z h1 h2
      cases x <;> cases y <;> cases z <;> simp [s] at h1 h2 ⊢
  have qft : ∃ a, r false a ∧ s a true := ⟨true, Or.inl rfl, Or.inl rfl⟩
  have qtf : ∃ b, r true b ∧ s b false := ⟨true, Or.inr rfl, Or.inl rfl⟩
  have hbad := h r s hr hs false true qft qtf
  cases hbad
#print axioms rel093_cert

theorem rel094_cert : (∀ {α : Type} (r s : α → α → Prop), (∀ x y, r x y ∨ r y x) → (∀ y, s y y) → ∀ x y, (∃ z, r x z ∧ s z y) ∨ (∃ z, r y z ∧ s z x)) := by
  intro α r s htot hs x y
  rcases htot x y with hxy | hyx
  · left
    exact ⟨y, hxy, hs y⟩
  · right
    exact ⟨x, hyx, hs x⟩
#print axioms rel094_cert

theorem rel095_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → (∀ x y, r x y → r y x → x = y) → (∀ x y z, r x y → r y z → r x z) → ((∀ x y, r x y ∨ r y x) ↔ (∀ x y, x ≠ y → (r x y ∧ x ≠ y) ∨ (r y x ∧ y ≠ x)))) := by
  intro α r hr ha ht
  constructor
  · intro hlin x y hne
    rcases hlin x y with hxy | hyx
    · left
      exact ⟨hxy, hne⟩
    · right
      exact ⟨hyx, fun hyxEq => hne hyxEq.symm⟩
  · intro hs x y
    rcases Classical.em (x = y) with hEq | hne
    · cases hEq
      exact Or.inl (hr x)
    · rcases hs x y hne with hxy | hyx
      · exact Or.inl hxy.1
      · exact Or.inr hyx.1
#print axioms rel095_cert

theorem rel096_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → ¬ r y x) ↔ ((∀ x, ¬ r x x) ∧ (∀ x y, (x = y ∨ r x y) → (y = x ∨ r y x) → x = y))) := by
  intro α r
  constructor
  · intro ha
    constructor
    · intro x hxx
      exact ha x x hxx hxx
    · intro x y h1 h2
      rcases h1 with hEq | hxy
      · exact hEq
      · rcases h2 with hEq2 | hyx
        · exact hEq2.symm
        · exact False.elim (ha x y hxy hyx)
  · intro h
    intro x y hxy hyx
    have heq : x = y := h.2 x y (Or.inr hxy) (Or.inr hyx)
    rw [heq] at hxy
    exact h.1 y hxy
#print axioms rel096_cert

theorem rel097_cert : (∀ {α : Type} (r : α → α → Prop), ((∀ x, ¬ r x x) ∧ (∀ x y z, r x y → r y z → r x z)) ↔ ((∀ x y, r x y → ¬ r y x) ∧ (∀ x y z, r x y → r y z → r x z))) := by
  intro α r
  constructor
  · intro h
    rcases h with ⟨hi, ht⟩
    constructor
    · intro x y hxy hyx
      exact hi x (ht x y x hxy hyx)
    · exact ht
  · intro h
    rcases h with ⟨ha, ht⟩
    constructor
    · intro x hxx
      exact ha x x hxx hxx
    · exact ht
#print axioms rel097_cert

theorem rel098_cert : ¬ (∀ {α : Type} (r : α → α → Prop), (∀ x y, r x y → ¬ r y x) → ∀ x y, (x = y ∨ r x y) → ¬ (y = x ∨ r y x)) := by
  intro h
  let r : Unit → Unit → Prop := fun _ _ => False
  have ha : ∀ x y : Unit, r x y → ¬ r y x := fun x y h1 h2 => h1
  have hbad := h r ha () () (Or.inl rfl)
  exact hbad (Or.inl rfl)
#print axioms rel098_cert

theorem rel099_cert : (∀ {α : Type} (r : α → α → Prop) (x y : α), (r x y ∧ r y x) → (r y x ∧ r x y)) := by
  intro α r x y h
  rcases h with ⟨h1, h2⟩
  exact ⟨h2, h1⟩
#print axioms rel099_cert

theorem rel100_cert : (∀ {α : Type} (r : α → α → Prop), (∀ x, r x x) → (∀ x y z, r x y → r y z → r x z) → (∀ x y, r x y → r y x → x = y) → ((∀ x y, (r x y ∧ ¬ r y x) → ¬ (r y x ∧ ¬ r x y)) ∧ (∀ x y z, (r x y ∧ ¬ r y x) → (r y z ∧ ¬ r z y) → (r x z ∧ ¬ r z x)))) := by
  intro α r hr ht ha
  constructor
  · intro x y hxy hrev
    exact hrev.2 hxy.1
  · intro x y z h1 h2
    rcases h1 with ⟨hxy, hnyx⟩
    rcases h2 with ⟨hyz, hnzy⟩
    constructor
    · exact ht x y z hxy hyz
    · intro hzx
      have hzy : r z y := ht z x y hzx hxy
      exact hnzy hzy
#print axioms rel100_cert
