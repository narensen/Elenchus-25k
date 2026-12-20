theorem orders001_cert : ∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P : α → Prop) (u v : α), ((∀ e, P e → le e u) ∧ (∀ k, (∀ e, P e → le e k) → le u k)) → ((∀ e, P e → le e v) ∧ (∀ k, (∀ e, P e → le e k) → le v k)) → u = v := by
  intro α le hr ht ha P u v hu hv
  exact ha u v (hu.2 v hv.1) (hv.2 u hu.1)
#print axioms orders001_cert

theorem orders002_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → ∀ (P : α → Prop) (u v : α), ((∀ e, P e → le e u) ∧ (∀ k, (∀ e, P e → le e k) → le u k)) → ((∀ e, P e → le e v) ∧ (∀ k, (∀ e, P e → le e k) → le v k)) → u = v) := by
  intro h
  let le : Bool → Bool → Prop := fun _ _ => True
  have hr : ∀ x : Bool, le x x := by intro x; trivial
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; trivial
  have hu : ((∀ x, (fun _ : Bool => True) x → le x false) ∧ (∀ w, (∀ x, (fun _ : Bool => True) x → le x w) → le false w)) := by
    constructor
    · intro x hx; trivial
    · intro w hw; trivial
  have hv : ((∀ x, (fun _ : Bool => True) x → le x true) ∧ (∀ w, (∀ x, (fun _ : Bool => True) x → le x w) → le true w)) := by
    constructor
    · intro x hx; trivial
    · intro w hw; trivial
  have heq : false = true := h le hr ht (fun _ : Bool => True) false true hu hv
  cases heq
#print axioms orders002_cert

theorem orders003_cert : ∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P Q : α → Prop) (u v : α), (∀ x, P x → Q x) → ((∀ e, P e → le e u) ∧ (∀ k, (∀ e, P e → le e k) → le u k)) → ((∀ e, Q e → le e v) ∧ (∀ k, (∀ e, Q e → le e k) → le v k)) → le u v := by
  intro α le hr ht ha P Q u v hsub hu hv
  exact hu.2 v (fun x hx => hv.1 x (hsub x hx))
#print axioms orders003_cert

theorem orders004_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P Q : α → Prop) (u v : α), ((∀ e, P e → le e u) ∧ (∀ k, (∀ e, P e → le e k) → le u k)) → ((∀ e, Q e → le e v) ∧ (∀ k, (∀ e, Q e → le e k) → le v k)) → le u v) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by
    intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by
    intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by
    intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hu : ((∀ x, (fun x : Bool => x = true) x → le x true) ∧ (∀ w, (∀ x, (fun x : Bool => x = true) x → le x w) → le true w)) := by
    constructor
    · intro x hx; subst hx; exact Or.inr rfl
    · intro w hw; exact hw true rfl
  have hv : ((∀ x, (fun x : Bool => x = false) x → le x false) ∧ (∀ w, (∀ x, (fun x : Bool => x = false) x → le x w) → le false w)) := by
    constructor
    · intro x hx; subst hx; exact Or.inl rfl
    · intro w hw; exact Or.inl rfl
  have hle : le true false := h le hr ht ha (fun x : Bool => x = true) (fun x : Bool => x = false) true false hu hv
  simp [le] at hle
#print axioms orders004_cert

theorem orders005_cert : ∀ {α : Type} (le : α → α → Prop) (P : α → Prop) (u v : α), ((∀ x, P x → le x u) ∧ (∀ w, (∀ x, P x → le x w) → le u w)) → (∀ x, P x → le x v) → le u v := by
  intro α le P u v hu hv
  exact hu.2 v hv
#print axioms orders005_cert

theorem orders006_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P : α → Prop) (u v : α), (∀ x, P x → le x u) → (∀ x, P x → le x v) → le u v ∨ le v u) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = y
  have hr : ∀ x : Bool, le x x := by intro x; rfl
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; exact hxy
  have hu : ∀ x : Bool, (fun _ : Bool => False) x → le x false := by intro x hx; cases hx
  have hv : ∀ x : Bool, (fun _ : Bool => False) x → le x true := by intro x hx; cases hx
  have hcomp := h le hr ht ha (fun _ : Bool => False) false true hu hv
  rcases hcomp with h1 | h2
  · simp [le] at h1
  · simp [le] at h2
#print axioms orders006_cert

theorem orders007_cert : ∀ {α : Type} (le : α → α → Prop) (u : α), ((∀ x, (fun _ : α => False) x → le x u) ∧ (∀ v, (∀ x, (fun _ : α => False) x → le x v) → le u v)) → ∀ x, le u x := by
  intro α le u hu x
  exact hu.2 x (fun z hz => False.elim hz)
#print axioms orders007_cert

theorem orders008_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P : α → Prop) (u : α), ((∀ e, P e → le e u) ∧ (∀ k, (∀ e, P e → le e k) → le u k)) → ∀ x, le u x) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hu : ((∀ x, (fun x : Bool => x = true) x → le x true) ∧ (∀ w, (∀ x, (fun x : Bool => x = true) x → le x w) → le true w)) := by
    constructor
    · intro x hx; subst hx; exact Or.inr rfl
    · intro w hw; exact hw true rfl
  have hle : le true false := h le hr ht ha (fun x : Bool => x = true) true hu false
  simp [le] at hle
#print axioms orders008_cert

theorem orders009_cert : ∀ {α : Type} (le : α → α → Prop) (P : α → Prop) (g : α), (P g ∧ ∀ y, P y → le y g) → (P g ∧ ∀ y, P y → le g y → le y g) := by
  intro α le P g hg
  exact ⟨hg.1, fun y hy hgy => hg.2 y hy⟩
#print axioms orders009_cert

theorem orders010_cert : ∀ {α : Type} (le : α → α → Prop) (P : α → Prop) (m : α), (∀ x y, le x y ∨ le y x) → (P m ∧ ∀ y, P y → le m y → le y m) → (P m ∧ ∀ y, P y → le y m) := by
  intro α le P m htot hm
  constructor
  · exact hm.1
  · intro y hy
    rcases htot m y with hmy | hym
    · exact hm.2 y hy hmy
    · exact hym
#print axioms orders010_cert

theorem orders011_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P : α → Prop) (m : α), (P m ∧ ∀ y, P y → le m y → le y m) → (P m ∧ ∀ y, P y → le y m)) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = y
  have hr : ∀ x : Bool, le x x := by intro x; rfl
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; exact hxy
  have hmax : ((fun _ : Bool => True) false ∧ ∀ y, (fun _ : Bool => True) y → le false y → le y false) := by
    constructor
    · trivial
    · intro y hy hfy; exact hfy.symm
  have hgreat := h le hr ht ha (fun _ : Bool => True) false hmax
  have hle : le true false := hgreat.2 true trivial
  simp [le] at hle
#print axioms orders011_cert

theorem orders012_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → ∀ (P : α → Prop) (g h : α), (P g ∧ ∀ y, P y → le y g) → (P h ∧ ∀ y, P y → le y h) → g = h) := by
  intro h
  let le : Bool → Bool → Prop := fun _ _ => True
  have hr : ∀ x : Bool, le x x := by intro x; trivial
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; trivial
  have hg : ((fun _ : Bool => True) false ∧ ∀ y, (fun _ : Bool => True) y → le y false) := by
    constructor
    · trivial
    · intro y hy; trivial
  have hh : ((fun _ : Bool => True) true ∧ ∀ y, (fun _ : Bool => True) y → le y true) := by
    constructor
    · trivial
    · intro y hy; trivial
  have heq : false = true := h le hr ht (fun _ : Bool => True) false true hg hh
  cases heq
#print axioms orders012_cert

theorem orders013_cert : ∀ {α : Type} (le : α → α → Prop) (P : α → Prop) (g : α), (P g ∧ ∀ y, P y → le y g) → ((∀ y, P y → le y g) ∧ (∀ v, (∀ y, P y → le y v) → le g v)) := by
  intro α le P g hg
  exact ⟨hg.2, fun v hv => hv g hg.1⟩
#print axioms orders013_cert

theorem orders014_cert : ∀ {α : Type} (le : α → α → Prop) (P : α → Prop) (m : α), (P m ∧ ∀ y, P y → le m y → le y m) → (∀ y, P y → le y m) → (P m ∧ ∀ y, P y → le y m) := by
  intro α le P m hm hub
  exact ⟨hm.1, hub⟩
#print axioms orders014_cert

theorem orders015_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P : α → Prop) (m : α), (P m ∧ ∀ y, P y → le m y → le y m) → ((∀ y, P y → le y m) ∧ (∀ v, (∀ y, P y → le y v) → le m v))) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = y
  have hr : ∀ x : Bool, le x x := by intro x; rfl
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; exact hxy
  have hmax : ((fun _ : Bool => True) false ∧ ∀ y, (fun _ : Bool => True) y → le false y → le y false) := by
    constructor
    · trivial
    · intro y hy hfy; exact hfy.symm
  have hlub := h le hr ht ha (fun _ : Bool => True) false hmax
  have hle : le true false := hlub.1 true trivial
  simp [le] at hle
#print axioms orders015_cert

theorem orders016_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P : α → Prop) (u : α), ((∀ e, P e → le e u) ∧ (∀ k, (∀ e, P e → le e k) → le u k)) → (P u ∧ (∀ y, P y → le u y → le y u))) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hlub : ((∀ x, (fun _ : Bool => False) x → le x false) ∧ (∀ v, (∀ x, (fun _ : Bool => False) x → le x v) → le false v)) := by
    constructor
    · intro x hx; cases hx
    · intro v hv; exact Or.inl rfl
  have hmax := h le hr ht ha (fun _ : Bool => False) false hlub
  exact hmax.1
#print axioms orders016_cert

theorem orders017_cert : ∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P : α → Prop) (u v : α), ((∀ e, P e → le u e) ∧ (∀ k, (∀ e, P e → le k e) → le k u)) → ((∀ e, P e → le v e) ∧ (∀ k, (∀ e, P e → le k e) → le k v)) → u = v := by
  intro α le hr ht ha P u v hu hv
  exact ha u v (hv.2 u hu.1) (hu.2 v hv.1)
#print axioms orders017_cert

theorem orders018_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → ∀ (P : α → Prop) (u v : α), ((∀ e, P e → le u e) ∧ (∀ k, (∀ e, P e → le k e) → le k u)) → ((∀ e, P e → le v e) ∧ (∀ k, (∀ e, P e → le k e) → le k v)) → u = v) := by
  intro h
  let le : Bool → Bool → Prop := fun _ _ => True
  have hr : ∀ x : Bool, le x x := by intro x; trivial
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; trivial
  have hu : ((∀ x, (fun _ : Bool => True) x → le false x) ∧ (∀ w, (∀ x, (fun _ : Bool => True) x → le w x) → le w false)) := by
    constructor
    · intro x hx; trivial
    · intro w hw; trivial
  have hv : ((∀ x, (fun _ : Bool => True) x → le true x) ∧ (∀ w, (∀ x, (fun _ : Bool => True) x → le w x) → le w true)) := by
    constructor
    · intro x hx; trivial
    · intro w hw; trivial
  have heq : false = true := h le hr ht (fun _ : Bool => True) false true hu hv
  cases heq
#print axioms orders018_cert

theorem orders019_cert : ∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P Q : α → Prop) (u v : α), (∀ x, P x → Q x) → ((∀ e, P e → le u e) ∧ (∀ k, (∀ e, P e → le k e) → le k u)) → ((∀ e, Q e → le v e) ∧ (∀ k, (∀ e, Q e → le k e) → le k v)) → le v u := by
  intro α le hr ht ha P Q u v hsub hu hv
  exact hu.2 v (fun x hx => hv.1 x (hsub x hx))
#print axioms orders019_cert

theorem orders020_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P Q : α → Prop) (u v : α), ((∀ e, P e → le u e) ∧ (∀ k, (∀ e, P e → le k e) → le k u)) → ((∀ e, Q e → le v e) ∧ (∀ k, (∀ e, Q e → le k e) → le k v)) → le v u) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hu : ((∀ x, (fun x : Bool => x = false) x → le false x) ∧ (∀ w, (∀ x, (fun x : Bool => x = false) x → le w x) → le w false)) := by
    constructor
    · intro x hx; subst hx; exact Or.inl rfl
    · intro w hw; exact hw false rfl
  have hv : ((∀ x, (fun x : Bool => x = true) x → le true x) ∧ (∀ w, (∀ x, (fun x : Bool => x = true) x → le w x) → le w true)) := by
    constructor
    · intro x hx; subst hx; exact Or.inr rfl
    · intro w hw; exact Or.inr rfl
  have hle : le true false := h le hr ht ha (fun x : Bool => x = false) (fun x : Bool => x = true) false true hu hv
  simp [le] at hle
#print axioms orders020_cert

theorem orders021_cert : ∀ {α : Type} (le : α → α → Prop) (P : α → Prop) (l : α), (P l ∧ ∀ y, P y → le l y) → ((∀ y, P y → le l y) ∧ (∀ v, (∀ y, P y → le v y) → le v l)) := by
  intro α le P l hl
  exact ⟨hl.2, fun v hv => hv l hl.1⟩
#print axioms orders021_cert

theorem orders022_cert : ∀ {α : Type} (le : α → α → Prop) (P : α → Prop) (m : α), (P m ∧ ∀ y, P y → le y m → le m y) → (∀ y, P y → le m y) → (P m ∧ ∀ y, P y → le m y) := by
  intro α le P m hm hlb
  exact ⟨hm.1, hlb⟩
#print axioms orders022_cert

theorem orders023_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P : α → Prop) (m : α), (P m ∧ (∀ y, P y → le y m → le m y)) → (P m ∧ (∀ y, P y → le m y))) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = y
  have hr : ∀ x : Bool, le x x := by intro x; rfl
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; exact hxy
  have hmin : ((fun _ : Bool => True) false ∧ ∀ y, (fun _ : Bool => True) y → le y false → le false y) := by
    constructor
    · trivial
    · intro y hy hyf; exact hyf.symm
  have hleast := h le hr ht ha (fun _ : Bool => True) false hmin
  have hle : le false true := hleast.2 true trivial
  simp [le] at hle
#print axioms orders023_cert

theorem orders024_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P : α → Prop) (l : α), ((∀ e, P e → le l e) ∧ (∀ k, (∀ e, P e → le k e) → le k l)) → (P l ∧ (∀ y, P y → le y l → le l y))) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hlub : ((∀ x, (fun _ : Bool => False) x → le true x) ∧ (∀ w, (∀ x, (fun _ : Bool => False) x → le w x) → le w true)) := by
    constructor
    · intro x hx; cases hx
    · intro w hw; exact Or.inr rfl
  have hmin := h le hr ht ha (fun _ : Bool => False) true hlub
  exact hmin.1
#print axioms orders024_cert

theorem orders025_cert : ∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P : α → Prop) (l u : α), (∀ x, P x → le l x) → (∀ x, P x → le x u) → (∃ x, P x) → le l u := by
  intro α le hr ht ha P l u hl hu hex
  rcases hex with ⟨x, hx⟩
  exact ht l x u (hl x hx) (hu x hx)
#print axioms orders025_cert

theorem orders026_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P : α → Prop) (l u : α), (∀ x, P x → le l x) → (∀ x, P x → le x u) → le l u) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = y
  have hr : ∀ x : Bool, le x x := by intro x; rfl
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; exact hxy
  have hl : ∀ x : Bool, (fun _ : Bool => False) x → le false x := by intro x hx; cases hx
  have hu : ∀ x : Bool, (fun _ : Bool => False) x → le x true := by intro x hx; cases hx
  have hle := h le hr ht ha (fun _ : Bool => False) false true hl hu
  simp [le] at hle
#print axioms orders026_cert

theorem orders027_cert : ∀ {α : Type} (le : α → α → Prop) (P Q : α → Prop) (u v w : α), ((∀ e, P e → le e u) ∧ (∀ k, (∀ e, P e → le e k) → le u k)) → ((∀ e, Q e → le e v) ∧ (∀ k, (∀ e, Q e → le e k) → le v k)) → ((∀ e, (fun x => P x ∨ Q x) e → le e w) ∧ (∀ k, (∀ e, (fun x => P x ∨ Q x) e → le e k) → le w k)) → le u w ∧ le v w := by
  intro α le P Q u v w hu hv hw
  constructor
  · exact hu.2 w (fun x hx => hw.1 x (Or.inl hx))
  · exact hv.2 w (fun x hx => hw.1 x (Or.inr hx))
#print axioms orders027_cert

theorem orders028_cert : ¬ (∀ {α : Type} (le : α → α → Prop) (P Q : α → Prop) (w : α), (∀ x, P x → le x w) → (∀ x, Q x → le x w) → ((∀ e, (fun x => P x ∨ Q x) e → le e w) ∧ (∀ k, (∀ e, (fun x => P x ∨ Q x) e → le e k) → le w k))) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hu : ∀ x : Bool, (fun x : Bool => x = false) x → le x true := by
    intro x hx; subst hx; exact Or.inr rfl
  have hv : ∀ x : Bool, (fun x : Bool => x = false) x → le x true := by
    intro x hx; subst hx; exact Or.inr rfl
  have hw := h le (fun x : Bool => x = false) (fun x : Bool => x = false) true hu hv
  have hfalse : ∀ x : Bool, (fun x : Bool => x = false ∨ x = false) x → le x false := by
    intro x hx
    rcases hx with hx | hx <;> subst hx <;> exact Or.inl rfl
  have hle : le true false := hw.2 false hfalse
  simp [le] at hle
#print axioms orders028_cert

theorem orders029_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → (∀ x y, leA x y → leB (f x) (f y)) := by
  intro α β leA leB hrA htA haA hrB htB haB f g hgc x y hxy
  have hy : leA y (g (f y)) := (hgc y (f y)).mpr (hrB (f y))
  have hx : leA x (g (f y)) := htA x y (g (f y)) hxy hy
  exact (hgc x (f y)).mp hx
#print axioms orders029_cert

theorem orders030_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → (∀ x y, leA x y → leB (f x) (f y))) := by
  intro h
  let leA : Bool → Bool → Prop := fun x y => x = y
  let leB : Bool → Bool → Prop := fun x _ => x = true
  have hrA : ∀ x : Bool, leA x x := by intro x; rfl
  have htA : ∀ x y z : Bool, leA x y → leA y z → leA x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have haA : ∀ x y : Bool, leA x y → leA y x → x = y := by intro x y hxy hyx; exact hxy
  have htB : ∀ x y z : Bool, leB x y → leB y z → leB x z := by intro x y z hxy hyz; exact hxy
  have haB : ∀ x y : Bool, leB x y → leB y x → x = y := by intro x y hxy hyx; exact hxy.trans hyx.symm
  have hgc : ∀ a b, leA a ((fun _ : Bool => true) b) ↔ leB ((fun x : Bool => x) a) b := by
    intro a b; constructor <;> intro hh <;> exact hh
  have hmono := h leA leB hrA htA haA htB haB (fun x : Bool => x) (fun _ : Bool => true) hgc false false rfl
  simp [leB] at hmono
#print axioms orders030_cert

theorem orders031_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → (∀ x y, leB x y → leA (g x) (g y)) := by
  intro α β leA leB hrA htA haA hrB htB haB f g hgc x y hxy
  have hc : leB (f (g x)) x := (hgc (g x) x).mp (hrA (g x))
  have hfy : leB (f (g x)) y := htB (f (g x)) x y hc hxy
  exact (hgc (g x) y).mpr hfy
#print axioms orders031_cert

theorem orders032_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → (∀ x y, leB x y → leA (g x) (g y))) := by
  intro h
  let leA : Bool → Bool → Prop := fun _ y => y = false
  let leB : Bool → Bool → Prop := fun x y => x = y
  have htA : ∀ x y z : Bool, leA x y → leA y z → leA x z := by intro x y z hxy hyz; exact hyz
  have haA : ∀ x y : Bool, leA x y → leA y x → x = y := by intro x y hxy hyx; exact hyx.trans hxy.symm
  have hrB : ∀ x : Bool, leB x x := by intro x; rfl
  have htB : ∀ x y z : Bool, leB x y → leB y z → leB x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have haB : ∀ x y : Bool, leB x y → leB y x → x = y := by intro x y hxy hyx; exact hxy
  have hgc : ∀ a b, leA a ((fun x : Bool => x) b) ↔ leB ((fun _ : Bool => false) a) b := by
    intro a b; constructor <;> intro hh <;> exact hh.symm
  have hmono := h leA leB htA haA hrB htB haB (fun _ : Bool => false) (fun x : Bool => x) hgc true true rfl
  simp [leA] at hmono
#print axioms orders032_cert

theorem orders033_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → ∀ a, leA a (g (f a)) := by
  intro α β leA leB hrA htA haA hrB htB haB f g hgc a
  exact (hgc a (f a)).mpr (hrB (f a))
#print axioms orders033_cert

theorem orders034_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → ∀ b, leB (f (g b)) b := by
  intro α β leA leB hrA htA haA hrB htB haB f g hgc b
  exact (hgc (g b) b).mp (hrA (g b))
#print axioms orders034_cert

theorem orders035_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → ∀ a, leA a (g (f a))) := by
  intro h
  let leA : Bool → Bool → Prop := fun x y => x = y
  let leB : Bool → Bool → Prop := fun x _ => x = true
  have hrA : ∀ x : Bool, leA x x := by intro x; rfl
  have htA : ∀ x y z : Bool, leA x y → leA y z → leA x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have haA : ∀ x y : Bool, leA x y → leA y x → x = y := by intro x y hxy hyx; exact hxy
  have htB : ∀ x y z : Bool, leB x y → leB y z → leB x z := by intro x y z hxy hyz; exact hxy
  have haB : ∀ x y : Bool, leB x y → leB y x → x = y := by intro x y hxy hyx; exact hxy.trans hyx.symm
  have hgc : ∀ a b, leA a ((fun _ : Bool => true) b) ↔ leB ((fun x : Bool => x) a) b := by
    intro a b; constructor <;> intro hh <;> exact hh
  have hunit := h leA leB hrA htA haA htB haB (fun x : Bool => x) (fun _ : Bool => true) hgc false
  simp [leA] at hunit
#print axioms orders035_cert

theorem orders036_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → ∀ b, leB (f (g b)) b) := by
  intro h
  let leA : Bool → Bool → Prop := fun _ y => y = false
  let leB : Bool → Bool → Prop := fun x y => x = y
  have htA : ∀ x y z : Bool, leA x y → leA y z → leA x z := by intro x y z hxy hyz; exact hyz
  have haA : ∀ x y : Bool, leA x y → leA y x → x = y := by intro x y hxy hyx; exact hyx.trans hxy.symm
  have hrB : ∀ x : Bool, leB x x := by intro x; rfl
  have htB : ∀ x y z : Bool, leB x y → leB y z → leB x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have haB : ∀ x y : Bool, leB x y → leB y x → x = y := by intro x y hxy hyx; exact hxy
  have hgc : ∀ a b, leA a ((fun x : Bool => x) b) ↔ leB ((fun _ : Bool => false) a) b := by
    intro a b; constructor <;> intro hh <;> exact hh.symm
  have hc := h leA leB htA haA hrB htB haB (fun _ : Bool => false) (fun x : Bool => x) hgc true
  simp [leB] at hc
#print axioms orders036_cert

theorem orders037_cert : ∀ {α β γ : Type} (leA : α → α → Prop) (leB : β → β → Prop) (leC : γ → γ → Prop) (f1 : α → β) (g1 : β → α) (f2 : β → γ) (g2 : γ → β), (∀ a b, leA a (g1 b) ↔ leB (f1 a) b) → (∀ b c, leB b (g2 c) ↔ leC (f2 b) c) → ∀ a c, leA a (g1 (g2 c)) ↔ leC (f2 (f1 a)) c := by
  intro α β γ leA leB leC f1 g1 f2 g2 h1 h2 a c
  exact (h1 a (g2 c)).trans (h2 (f1 a) c)
#print axioms orders037_cert

theorem orders038_cert : ¬ (∀ {α β γ : Type} (leA : α → α → Prop) (leB : β → β → Prop) (leC : γ → γ → Prop) (f1 : α → β) (g1 : β → α) (f2 : β → γ) (g2 : γ → β), (∀ a b, leA a (g1 b) ↔ leB (f1 a) b) → ∀ a c, leA a (g1 (g2 c)) ↔ leC (f2 (f1 a)) c) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = y
  have h1 : ∀ a b : Bool, le a ((fun x : Bool => x) b) ↔ le ((fun x : Bool => x) a) b := by intro a b; rfl
  have hcomp := h le le le (fun x : Bool => x) (fun x : Bool => x) (fun _ : Bool => false) (fun _ : Bool => true) h1 false false
  have hlhs : false = true := hcomp.mpr rfl
  cases hlhs
#print axioms orders038_cert

theorem orders039_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → ∀ (P : α → Prop) (u : α), ((∀ e, P e → leA e u) ∧ (∀ k, (∀ e, P e → leA e k) → leA u k)) → ((∀ e, (fun b => ∃ a, P a ∧ f a = b) e → leB e (f u)) ∧ (∀ k, (∀ e, (fun b => ∃ a, P a ∧ f a = b) e → leB e k) → leB (f u) k)) := by
  intro α β leA leB hrA htA haA hrB htB haB f g hgc P u hu
  constructor
  · intro b hb
    rcases hb with ⟨a, haP, rfl⟩
    have hmono : leA a u := hu.1 a haP
    have hay : leA a (g (f u)) := htA a u (g (f u)) hmono ((hgc u (f u)).mpr (hrB (f u)))
    exact (hgc a (f u)).mp hay
  · intro v hv
    have hgu : leA u (g v) := hu.2 (g v) (fun a haP => (hgc a v).mpr (hv (f a) ⟨a, haP, rfl⟩))
    exact (hgc u v).mp hgu
#print axioms orders039_cert

theorem orders040_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β), (∀ x y, leA x y → leB (f x) (f y)) → ∀ (P : α → Prop) (u : α), ((∀ e, P e → leA e u) ∧ (∀ k, (∀ e, P e → leA e k) → leA u k)) → ((∀ e, (fun b => ∃ a, P a ∧ f a = b) e → leB e (f u)) ∧ (∀ k, (∀ e, (fun b => ∃ a, P a ∧ f a = b) e → leB e k) → leB (f u) k))) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hmono : ∀ x y : Bool, le x y → le ((fun _ : Bool => true) x) ((fun _ : Bool => true) y) := by intro x y hxy; exact Or.inr rfl
  have hlub : ((∀ x, (fun _ : Bool => False) x → le x false) ∧ (∀ q, (∀ x, (fun _ : Bool => False) x → le x q) → le false q)) := by
    constructor
    · intro x hx; cases hx
    · intro q hq; exact Or.inl rfl
  have hres := h le le hr ht ha hr ht ha (fun _ : Bool => true) hmono (fun _ : Bool => False) false hlub
  have hfalse : ∀ x : Bool, (fun _ : Bool => ∃ a, (fun _ : Bool => False) a ∧ (fun _ : Bool => true) a = x) x → le x false := by
    intro x hx; rcases hx with ⟨a, ha, _⟩; cases ha
  have hle : le true false := hres.2 false hfalse
  simp [le] at hle
#print axioms orders040_cert

theorem orders041_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g1 g2 : β → α), (∀ a b, leA a (g1 b) ↔ leB (f a) b) → (∀ a b, leA a (g2 b) ↔ leB (f a) b) → ∀ b, g1 b = g2 b := by
  intro α β leA leB hrA htA haA hrB htB haB f g1 g2 h1 h2 b
  apply haA
  · exact (h2 (g1 b) b).mpr ((h1 (g1 b) b).mp (hrA (g1 b)))
  · exact (h1 (g2 b) b).mpr ((h2 (g2 b) b).mp (hrA (g2 b)))
#print axioms orders041_cert

theorem orders042_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g1 g2 : β → α), (∀ a b, leA a (g1 b) ↔ leB (f a) b) → (∀ a b, leA a (g2 b) ↔ leB (f a) b) → ∀ b, g1 b = g2 b) := by
  intro h
  let leA : Bool → Bool → Prop := fun _ _ => True
  let leB : Unit → Unit → Prop := fun _ _ => True
  have hrA : ∀ x : Bool, leA x x := by intro x; trivial
  have htA : ∀ x y z : Bool, leA x y → leA y z → leA x z := by intro x y z hxy hyz; trivial
  have hrB : ∀ x : Unit, leB x x := by intro x; trivial
  have htB : ∀ x y z : Unit, leB x y → leB y z → leB x z := by intro x y z hxy hyz; trivial
  have haB : ∀ x y : Unit, leB x y → leB y x → x = y := by intro x y hxy hyx; cases x; cases y; rfl
  have hgc1 : ∀ a b, leA a ((fun _ : Unit => false) b) ↔ leB ((fun _ : Bool => ()) a) b := by intro a b; constructor <;> intro hh <;> trivial
  have hgc2 : ∀ a b, leA a ((fun _ : Unit => true) b) ↔ leB ((fun _ : Bool => ()) a) b := by intro a b; constructor <;> intro hh <;> trivial
  have heq : false = true := h leA leB hrA htA hrB htB haB (fun _ : Bool => ()) (fun _ : Unit => false) (fun _ : Unit => true) hgc1 hgc2 ()
  cases heq
#print axioms orders042_cert

theorem orders043_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → ∀ (Q : β → Prop) (v : β), ((∀ e, Q e → leB v e) ∧ (∀ k, (∀ e, Q e → leB k e) → leB k v)) → ((∀ e, (fun a => ∃ b, Q b ∧ a = g b) e → leA (g v) e) ∧ (∀ k, (∀ e, (fun a => ∃ b, Q b ∧ a = g b) e → leA k e) → leA k (g v))) := by
  intro α β leA leB hrA htA haA hrB htB haB f g hgc Q v hv
  constructor
  · intro a ha
    rcases ha with ⟨b, hbQ, rfl⟩
    have hc : leB (f (g v)) v := (hgc (g v) v).mp (hrA (g v))
    have hfv : leB (f (g v)) b := htB (f (g v)) v b hc (hv.1 b hbQ)
    exact (hgc (g v) b).mpr hfv
  · intro w hw
    have hfw : ∀ b, Q b → leB (f w) b := by
      intro b hbQ
      have hwb : leA w (g b) := hw (g b) ⟨b, hbQ, rfl⟩
      exact (hgc w b).mp hwb
    have hfv : leB (f w) v := hv.2 (f w) hfw
    exact (hgc w v).mpr hfv
#print axioms orders043_cert

theorem orders044_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (g : β → α), (∀ x y, leB x y → leA (g x) (g y)) → ∀ (Q : β → Prop) (v : β), ((∀ e, Q e → leB v e) ∧ (∀ k, (∀ e, Q e → leB k e) → leB k v)) → ((∀ e, (fun a => ∃ b, Q b ∧ a = g b) e → leA (g v) e) ∧ (∀ k, (∀ e, (fun a => ∃ b, Q b ∧ a = g b) e → leA k e) → leA k (g v)))) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hmono : ∀ x y : Bool, le x y → le ((fun _ : Bool => false) x) ((fun _ : Bool => false) y) := by intro x y hxy; exact Or.inl rfl
  have hglb : ((∀ x, (fun _ : Bool => False) x → le true x) ∧ (∀ q, (∀ x, (fun _ : Bool => False) x → le q x) → le q true)) := by
    constructor
    · intro x hx; cases hx
    · intro q hq; exact Or.inr rfl
  have hres := h le le hr ht ha hr ht ha (fun _ : Bool => false) hmono (fun _ : Bool => False) true hglb
  have htrue : ∀ x : Bool, (fun _ : Bool => ∃ b, (fun _ : Bool => False) b ∧ x = (fun _ : Bool => false) b) x → le true x := by
    intro x hx; rcases hx with ⟨b, hb, _⟩; cases hb
  have hle : le true false := hres.2 true htrue
  simp [le] at hle
#print axioms orders044_cert

theorem orders045_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → ∀ a, g (f (g (f a))) = g (f a) := by
  intro α β leA leB hrA htA haA hrB htB haB f g hgc a
  have hunit : ∀ x, leA x (g (f x)) := by intro x; exact (hgc x (f x)).mpr (hrB (f x))
  have hcounit : ∀ y, leB (f (g y)) y := by intro y; exact (hgc (g y) y).mp (hrA (g y))
  have hgmono : ∀ y1 y2, leB y1 y2 → leA (g y1) (g y2) := by
    intro y1 y2 hy
    have h1 : leB (f (g y1)) y1 := hcounit y1
    have h2 : leB (f (g y1)) y2 := htB (f (g y1)) y1 y2 h1 hy
    exact (hgc (g y1) y2).mpr h2
  apply haA
  · exact hgmono (f (g (f a))) (f a) (hcounit (f a))
  · exact hunit (g (f a))
#print axioms orders045_cert

theorem orders046_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), ∀ a, g (f (g (f a))) = g (f a)) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have heq : Bool.not (Bool.not false) = Bool.not false := h le le hr ht ha hr ht ha (fun x : Bool => x) (fun x : Bool => Bool.not x) false
  cases heq
#print axioms orders046_cert

theorem orders047_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → ∀ x y, leA x y → leA (g (f x)) (g (f y)) := by
  intro α β leA leB hrA htA haA hrB htB haB f g hgc x y hxy
  have hmonof : ∀ x y, leA x y → leB (f x) (f y) := by
    intro x y hxy
    have hy : leA y (g (f y)) := (hgc y (f y)).mpr (hrB (f y))
    exact (hgc x (f y)).mp (htA x y (g (f y)) hxy hy)
  have hfx : leB (f x) (f y) := hmonof x y hxy
  have hmonog : ∀ b1 b2, leB b1 b2 → leA (g b1) (g b2) := by
    intro b1 b2 hb
    have hc : leB (f (g b1)) b1 := (hgc (g b1) b1).mp (hrA (g b1))
    exact (hgc (g b1) b2).mpr (htB (f (g b1)) b1 b2 hc hb)
  exact hmonog (f x) (f y) hfx
#print axioms orders047_cert

theorem orders048_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ x y, leA x y → leB (f x) (f y)) → (∀ x y, leB x y → leA (g x) (g y)) → ∀ a, leA a (g (f a))) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hf : ∀ x y : Bool, le x y → le ((fun _ : Bool => false) x) ((fun _ : Bool => false) y) := by intro x y hxy; exact Or.inl rfl
  have hg : ∀ x y : Bool, le x y → le ((fun x : Bool => x) x) ((fun x : Bool => x) y) := by intro x y hxy; exact hxy
  have hle : le true ((fun x : Bool => x) ((fun _ : Bool => false) true)) := h le le hr ht ha hr ht ha (fun _ : Bool => false) (fun x : Bool => x) hf hg true
  simp [le] at hle
#print axioms orders048_cert

theorem orders049_cert : ∀ {α β γ : Type} (leA : α → α → Prop) (leB : β → β → Prop) (leC : γ → γ → Prop) (f : α → β) (g : β → γ), (∀ x y, leA x y → leB (f x) (f y)) → (∀ x y, leB x y → leC (g x) (g y)) → ∀ x y, leA x y → leC (g (f x)) (g (f y)) := by
  intro α β γ leA leB leC f g hf hg x y hxy
  exact hg (f x) (f y) (hf x y hxy)
#print axioms orders049_cert

theorem orders050_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop) (f : α → β), (∀ x y, leA x y → leB (f x) (f y)) → ∀ (P : α → Prop) (u : α), (∀ x, P x → leA x u) → ∀ b, (∃ a, P a ∧ f a = b) → leB b (f u) := by
  intro α β leA leB f hf P u hu b hb
  rcases hb with ⟨a, ha, rfl⟩
  exact hf a u (hu a ha)
#print axioms orders050_cert

theorem orders051_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop) (f : α → β), (∀ x y, leA x y → leB (f x) (f y)) → ∀ (P : α → Prop) (l : α), (∀ x, P x → leA l x) → ∀ b, (∃ a, P a ∧ f a = b) → leB (f l) b := by
  intro α β leA leB f hf P l hl b hb
  rcases hb with ⟨a, ha, rfl⟩
  exact hf l a (hl a ha)
#print axioms orders051_cert

theorem orders052_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop) (f : α → β), ∀ (P : α → Prop) (u : α), (∀ x, P x → leA x u) → ∀ b, (∃ a, P a ∧ f a = b) → leB b (f u)) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hu : ∀ x : Bool, (fun _ : Bool => True) x → le x true := by intro x hx; exact Or.inr rfl
  have hub := h le le (fun x : Bool => Bool.not x) (fun _ : Bool => True) true hu true ⟨false, trivial, rfl⟩
  simp [le] at hub
#print axioms orders052_cert

theorem orders053_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop) (f : α → β) (g : β → α), (∀ x, g (f x) = x) → (∀ y, f (g y) = y) → (∀ x y, leA x y → leB (f x) (f y)) → (∀ x y, leB x y → leA (g x) (g y)) → ∀ (P : α → Prop) (u : α), ((∀ e, P e → leA e u) ∧ (∀ k, (∀ e, P e → leA e k) → leA u k)) → ((∀ e, (fun b => ∃ a, P a ∧ f a = b) e → leB e (f u)) ∧ (∀ k, (∀ e, (fun b => ∃ a, P a ∧ f a = b) e → leB e k) → leB (f u) k)) := by
  intro α β leA leB f g hgf hfg hmf hmg P u hu
  constructor
  · intro b hb
    rcases hb with ⟨a, ha, rfl⟩
    exact hmf a u (hu.1 a ha)
  · intro v hv
    have hug : leA u (g v) := hu.2 (g v) (fun a ha => by
      have hav : leB (f a) v := hv (f a) ⟨a, ha, rfl⟩
      have hgav : leA (g (f a)) (g v) := hmg (f a) v hav
      rw [hgf a] at hgav
      exact hgav)
    have hfgv : leB (f u) (f (g v)) := hmf u (g v) hug
    rw [hfg v] at hfgv
    exact hfgv
#print axioms orders053_cert

theorem orders054_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop) (f : α → β) (g : β → α), (∀ x, g (f x) = x) → (∀ y, f (g y) = y) → (∀ x y, leB x y → leA (g x) (g y)) → ∀ (P : α → Prop) (u : α), ((∀ e, P e → leA e u) ∧ (∀ k, (∀ e, P e → leA e k) → leA u k)) → ((∀ e, (fun b => ∃ a, P a ∧ f a = b) e → leB e (f u)) ∧ (∀ k, (∀ e, (fun b => ∃ a, P a ∧ f a = b) e → leB e k) → leB (f u) k))) := by
  intro h
  let leA : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  let leB : Bool → Bool → Prop := fun x y => x = y
  have hrA : ∀ x : Bool, leA x x := by intro x; cases x <;> simp [leA]
  have htA : ∀ x y z : Bool, leA x y → leA y z → leA x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [leA] at hxy hyz ⊢
  have haA : ∀ x y : Bool, leA x y → leA y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [leA] at hxy hyx ⊢
  have hrB : ∀ x : Bool, leB x x := by intro x; rfl
  have htB : ∀ x y z : Bool, leB x y → leB y z → leB x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have haB : ∀ x y : Bool, leB x y → leB y x → x = y := by intro x y hxy hyx; exact hxy
  have hgf : ∀ x : Bool, (fun x : Bool => x) ((fun x : Bool => x) x) = x := by intro x; rfl
  have hfg : ∀ y : Bool, (fun x : Bool => x) ((fun x : Bool => x) y) = y := by intro y; rfl
  have hmg : ∀ x y : Bool, leB x y → leA ((fun x : Bool => x) x) ((fun x : Bool => x) y) := by intro x y hxy; rw [hxy]; cases y <;> simp [leA]
  have hlub : ((∀ x, (fun _ : Bool => True) x → leA x true) ∧ (∀ q, (∀ x, (fun _ : Bool => True) x → leA x q) → leA true q)) := by
    constructor
    · intro x hx; exact Or.inr rfl
    · intro q hq; exact hq true trivial
  have hres := h leA leB (fun x : Bool => x) (fun x : Bool => x) hgf hfg hmg (fun _ : Bool => True) true hlub
  have hle : leB false true := hres.1 false ⟨false, trivial, rfl⟩
  simp [leB] at hle
#print axioms orders054_cert

theorem orders055_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop) (f : α → β) (g : β → α), (∀ x, g (f x) = x) → (∀ y, f (g y) = y) → (∀ x y, leA x y → leB (f x) (f y)) → (∀ x y, leB x y → leA (g x) (g y)) → ∀ (P : α → Prop) (u : α), ((∀ e, (fun b => ∃ a, P a ∧ f a = b) e → leB e (f u)) ∧ (∀ k, (∀ e, (fun b => ∃ a, P a ∧ f a = b) e → leB e k) → leB (f u) k)) → ((∀ e, P e → leA e u) ∧ (∀ k, (∀ e, P e → leA e k) → leA u k)) := by
  intro α β leA leB f g hgf hfg hmf hmg P u himg
  constructor
  · intro a ha
    have hfa : leB (f a) (f u) := himg.1 (f a) ⟨a, ha, rfl⟩
    have hga : leA (g (f a)) (g (f u)) := hmg (f a) (f u) hfa
    rw [hgf a, hgf u] at hga
    exact hga
  · intro v hv
    have hfv : ∀ b, (∃ a, P a ∧ f a = b) → leB b (f v) := by
      intro b hb
      rcases hb with ⟨a, ha, rfl⟩
      exact hmf a v (hv a ha)
    have hfu : leB (f u) (f v) := himg.2 (f v) hfv
    have hgu : leA (g (f u)) (g (f v)) := hmg (f u) (f v) hfu
    rw [hgf u, hgf v] at hgu
    exact hgu
#print axioms orders055_cert

theorem orders056_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop) (f : α → β) (g : β → α), (∀ x, g (f x) = x) → (∀ y, f (g y) = y) → (∀ x y, leA x y → leB (f x) (f y)) → ∀ (P : α → Prop) (u : α), ((∀ e, (fun b => ∃ a, P a ∧ f a = b) e → leB e (f u)) ∧ (∀ k, (∀ e, (fun b => ∃ a, P a ∧ f a = b) e → leB e k) → leB (f u) k)) → ((∀ e, P e → leA e u) ∧ (∀ k, (∀ e, P e → leA e k) → leA u k))) := by
  intro h
  let leA : Bool → Bool → Prop := fun x y => x = y
  let leB : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hrA : ∀ x : Bool, leA x x := by intro x; rfl
  have htA : ∀ x y z : Bool, leA x y → leA y z → leA x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have haA : ∀ x y : Bool, leA x y → leA y x → x = y := by intro x y hxy hyx; exact hxy
  have hrB : ∀ x : Bool, leB x x := by intro x; cases x <;> simp [leB]
  have htB : ∀ x y z : Bool, leB x y → leB y z → leB x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [leB] at hxy hyz ⊢
  have haB : ∀ x y : Bool, leB x y → leB y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [leB] at hxy hyx ⊢
  have hgf : ∀ x : Bool, (fun x : Bool => x) ((fun x : Bool => x) x) = x := by intro x; rfl
  have hfg : ∀ y : Bool, (fun x : Bool => x) ((fun x : Bool => x) y) = y := by intro y; rfl
  have hmf : ∀ x y : Bool, leA x y → leB ((fun x : Bool => x) x) ((fun x : Bool => x) y) := by intro x y hxy; rw [hxy]; cases y <;> simp [leB]
  have himg : ((∀ x : Bool, (fun b : Bool => ∃ a, False ∧ a = b) x → leB x false) ∧ (∀ q : Bool, (∀ x : Bool, (fun b : Bool => ∃ a, False ∧ a = b) x → leB x q) → leB false q)) := by
    constructor
    · intro b hb; rcases hb with ⟨a, ha, _⟩; cases ha
    · intro q hq; exact Or.inl rfl
  have hres := h leA leB (fun x : Bool => x) (fun x : Bool => x) hgf hfg hmf (fun _ : Bool => False) false himg
  have htrue : ∀ x : Bool, (fun _ : Bool => False) x → leA x true := by intro x hx; cases hx
  have hle : leA false true := hres.2 true htrue
  simp [leA] at hle
#print axioms orders056_cert

theorem orders057_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop) (f : α → β), (∀ x y, leA x y → leB (f x) (f y)) → ∀ (U : β → Prop), (∀ x y, U x → leB x y → U y) → (∀ x y, (fun a => U (f a)) x → leA x y → (fun a => U (f a)) y) := by
  intro α β leA leB f hm U hU x y hx hxy
  exact hU (f x) (f y) hx (hm x y hxy)
#print axioms orders057_cert

theorem orders058_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop) (f : α → β), ∀ (U : β → Prop), (∀ x y, U x → leB x y → U y) → (∀ x y, (fun a => U (f a)) x → leA x y → (fun a => U (f a)) y)) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hU : ∀ x y : Bool, (fun b : Bool => b = true) x → le x y → (fun b : Bool => b = true) y := by
    intro x y hx hxy
    subst hx
    rcases hxy with hxy | hxy
    · cases hxy
    · exact hxy
  have hres := h le le (fun x : Bool => Bool.not x) (fun b : Bool => b = true) hU
  have hcont := hres false true rfl (Or.inl rfl)
  cases hcont
#print axioms orders058_cert

theorem orders059_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop) (f : α → β), (∀ y : β, ∃ x : α, f x = y) → (∀ x y, leA x y → leB (f x) (f y)) → (∀ x y, leB (f x) (f y) → leA x y) → ∀ (U : α → Prop), (∀ x y, U x → leA x y → U y) → (∀ x y, (fun b => ∃ a, U a ∧ f a = b) x → leB x y → (fun b => ∃ a, U a ∧ f a = b) y) := by
  intro α β leA leB f hsurj hm href U hU x y hx hxy
  rcases hx with ⟨a, hUa, rfl⟩
  rcases hsurj y with ⟨c, rfl⟩
  have hac : leA a c := href a c hxy
  exact ⟨c, hU a c hUa hac, rfl⟩
#print axioms orders059_cert

theorem orders060_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop) (f : α → β), (∀ y : β, ∃ x : α, f x = y) → (∀ x y, leA x y → leB (f x) (f y)) → ∀ (U : α → Prop), (∀ x y, U x → leA x y → U y) → (∀ x y, (fun b => ∃ a, U a ∧ f a = b) x → leB x y → (fun b => ∃ a, U a ∧ f a = b) y)) := by
  intro h
  let leA : Bool → Bool → Prop := fun x y => x = y
  let leB : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hsurj : ∀ y : Bool, ∃ x : Bool, (fun x : Bool => x) x = y := by intro y; exact ⟨y, rfl⟩
  have hmono : ∀ x y : Bool, leA x y → leB ((fun x : Bool => x) x) ((fun x : Bool => x) y) := by intro x y hxy; rw [hxy]; cases y <;> simp [leB]
  have hU : ∀ x y : Bool, (fun x : Bool => x = false) x → leA x y → (fun x : Bool => x = false) y := by intro x y hx hxy; rw [← hxy]; exact hx
  have hres := h leA leB (fun x : Bool => x) hsurj hmono (fun x : Bool => x = false) hU
  have hx : (fun b : Bool => ∃ a, (fun x : Bool => x = false) a ∧ (fun x : Bool => x) a = b) false := ⟨false, rfl, rfl⟩
  have himg := hres false true hx (Or.inl rfl)
  rcases himg with ⟨a, haU, haf⟩
  rw [haU] at haf
  cases haf
#print axioms orders060_cert

theorem orders061_cert : ∀ {α : Type} (le : α → α → Prop) (U : α → Prop), (∀ x y, U x → le x y → U y) → ∀ x y, ¬ U x → le y x → ¬ U y := by
  intro α le U hU x y hnx hyx hUy
  exact hnx (hU y x hUy hyx)
#print axioms orders061_cert

theorem orders062_cert : ∀ {α : Type} (le : α → α → Prop) (L : α → Prop), (∀ x y, L x → le y x → L y) → ∀ x y, ¬ L x → le x y → ¬ L y := by
  intro α le L hL x y hnx hxy hLy
  exact hnx (hL y x hLy hxy)
#print axioms orders062_cert

theorem orders063_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop) (f : α → β), (∀ x y, leA x y → leB (f x) (f y)) → ∀ (L : β → Prop), (∀ x y, L x → leB y x → L y) → (∀ x y, (fun a => L (f a)) x → leA y x → (fun a => L (f a)) y) := by
  intro α β leA leB f hm L hL x y hx hyx
  exact hL (f x) (f y) hx (hm y x hyx)
#print axioms orders063_cert

theorem orders064_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop) (f : α → β), ∀ (L : β → Prop), (∀ x y, L x → leB y x → L y) → (∀ x y, (fun a => L (f a)) x → leA y x → (fun a => L (f a)) y)) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hL : ∀ x y : Bool, (fun b : Bool => b = false) x → le y x → (fun b : Bool => b = false) y := by
    intro x y hx hxy
    subst hx
    simp [le] at hxy
    exact hxy
  have hres := h le le (fun x : Bool => Bool.not x) (fun b : Bool => b = false) hL
  have hcont := hres true false rfl (Or.inl rfl)
  cases hcont
#print axioms orders064_cert

theorem orders065_cert : ∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y ∨ le y x) → ∀ (l : List α), l ≠ [] → ∃ m : α, (∀ x, x ∈ l → le x m) ∧ m ∈ l := by
  intro α le hr ht htot l
  induction l with
  | nil =>
    intro hnil
    exact False.elim (hnil rfl)
  | cons a t ih =>
    cases t with
    | nil =>
      intro hne
      refine ⟨a, ?_, ?_⟩
      · intro x hx
        simp at hx
        rw [hx]
        exact hr a
      · simp
    | cons b bs =>
      intro hne
      have htail : (b :: bs) ≠ [] := by simp
      rcases ih htail with ⟨m, hmall, hmin⟩
      have hmall' : ∀ x, x = b ∨ x ∈ bs → le x m := by
        intro x hx
        exact hmall x (by simp [hx])
      rcases htot a m with ham | hma
      · refine ⟨m, ?_, ?_⟩
        · intro x hx
          simp at hx
          rcases hx with hxa | hx
          · rw [hxa]; exact ham
          · exact hmall' x hx
        · simp [hmin]
      · refine ⟨a, ?_, ?_⟩
        · intro x hx
          simp at hx
          rcases hx with hxa | hx
          · rw [hxa]; exact hr a
          · have hxm : le x m := hmall' x hx
            exact ht x m a hxm hma
        · simp
#print axioms orders065_cert

theorem orders066_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → ∀ (l : List α), l ≠ [] → ∃ m : α, (∀ x, x ∈ l → le x m) ∧ m ∈ l) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = y
  have hr : ∀ x : Bool, le x x := by intro x; rfl
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have hres := h le hr ht [false, true] (by simp)
  rcases hres with ⟨m, hmall, hmin⟩
  have hf : le false m := hmall false (by simp)
  have htr : le true m := hmall true (by simp)
  cases hf
  cases htr
#print axioms orders066_cert

theorem orders067_cert : ∀ {α : Type} (le : α → α → Prop) (P : α → Prop) (g : α) (f : α → Nat), (P g ∧ ∀ y, P y → le y g) → (∀ x y, le x y → f x ≤ f y) → ∀ x, P x → f x ≤ f g := by
  intro α le P g f hg hm x hx
  exact hm x g (hg.2 x hx)
#print axioms orders067_cert

theorem orders068_cert : ¬ (∀ {α : Type} (le : α → α → Prop) (P : α → Prop) (g : α) (f : α → Nat), (P g ∧ ∀ y, P y → le y g) → ∀ x, P x → f x ≤ f g) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hgreat : ((fun _ : Bool => True) true ∧ ∀ y, (fun _ : Bool => True) y → le y true) := by
    constructor
    · trivial
    · intro y hy; exact Or.inr rfl
  have hle : (fun b : Bool => if b then 0 else 1) false ≤ (fun b : Bool => if b then 0 else 1) true := h le (fun _ : Bool => True) true (fun b : Bool => if b then 0 else 1) hgreat false trivial
  simp at hle
#print axioms orders068_cert

theorem orders069_cert : ∀ {α : Type} (le : α → α → Prop) (P : α → Prop) (g : α) (f : α → Nat), (P g ∧ ∀ y, P y → le y g) → (∀ x y, le x y → x ≠ y → f x < f y) → ∀ y, P y → y ≠ g → f y < f g := by
  intro α le P g f hg hs y hy hyg
  exact hs y g (hg.2 y hy) hyg
#print axioms orders069_cert

theorem orders070_cert : ¬ (∀ {α : Type} (le : α → α → Prop) (P : α → Prop) (g : α) (f : α → Nat), (P g ∧ ∀ y, P y → le y g) → (∀ x y, le x y → f x ≤ f y) → ∀ y, P y → y ≠ g → f y < f g) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hgreat : ((fun _ : Bool => True) true ∧ ∀ y, (fun _ : Bool => True) y → le y true) := by
    constructor
    · trivial
    · intro y hy; exact Or.inr rfl
  have hmono : ∀ x y : Bool, le x y → (fun _ : Bool => 0) x ≤ (fun _ : Bool => 0) y := by intro x y hxy; exact Nat.le_refl 0
  have hlt : (fun _ : Bool => 0) false < (fun _ : Bool => 0) true := h le (fun _ : Bool => True) true (fun _ : Bool => 0) hgreat hmono false trivial (by decide)
  simp at hlt
#print axioms orders070_cert

theorem orders071_cert : ∀ {α : Type} (P : α → Prop) (f : α → Nat) (v : Nat) (x : α), (∀ y, P y → f y ≤ v) → P x → f x = v → ∀ y, P y → f y ≤ f x := by
  intro α P f v x hub hx hfx y hy
  have hyv : f y ≤ v := hub y hy
  rw [hfx]
  exact hyv
#print axioms orders071_cert

theorem orders072_cert : ∀ {α : Type} (P : α → Prop) (f : α → Nat) (x z : α), (P x ∧ ∀ y, P y → f y ≤ f x) → (P z ∧ ∀ y, P y → f y ≤ f z) → f x = f z := by
  intro α P f x z hx hz
  exact Nat.le_antisymm (hz.2 x hx.1) (hx.2 z hz.1)
#print axioms orders072_cert

theorem orders073_cert : ¬ (∀ {α : Type} (P : α → Prop) (f : α → Nat) (v : Nat), (∀ y, P y → f y ≤ v) → ∀ z : α, (P z ∧ ∀ y, P y → f y ≤ f z) → f z = v) := by
  intro h
  have hub : ∀ y : Bool, (fun _ : Bool => True) y → (fun b : Bool => if b then 1 else 0) y ≤ 2 := by intro y hy; cases y <;> decide
  have hmax : ((fun _ : Bool => True) true ∧ ∀ y, (fun _ : Bool => True) y → (fun b : Bool => if b then 1 else 0) y ≤ (fun b : Bool => if b then 1 else 0) true) := by
    constructor
    · trivial
    · intro y hy; cases y <;> decide
  have heq := h (fun _ : Bool => True) (fun b : Bool => if b then 1 else 0) 2 hub true hmax
  simp at heq
#print axioms orders073_cert

theorem orders074_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → ∀ b, g (f (g b)) = g b := by
  intro α β leA leB hrA htA haA hrB htB haB f g hgc b
  have hcounit : ∀ y, leB (f (g y)) y := by intro y; exact (hgc (g y) y).mp (hrA (g y))
  have hgmono : ∀ y1 y2, leB y1 y2 → leA (g y1) (g y2) := by
    intro y1 y2 hy
    exact (hgc (g y1) y2).mpr (htB (f (g y1)) y1 y2 (hcounit y1) hy)
  apply haA
  · exact hgmono (f (g b)) b (hcounit b)
  · exact (hgc (g b) (f (g b))).mpr (hrB (f (g b)))
#print axioms orders074_cert

theorem orders075_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → ∀ b, g (f (g b)) = g b) := by
  intro h
  let leA : Bool → Bool → Prop := fun _ _ => True
  let leB : Bool → Bool → Prop := fun _ _ => True
  have hrA : ∀ x : Bool, leA x x := by intro x; trivial
  have htA : ∀ x y z : Bool, leA x y → leA y z → leA x z := by intro x y z hxy hyz; trivial
  have hrB : ∀ x : Bool, leB x x := by intro x; trivial
  have htB : ∀ x y z : Bool, leB x y → leB y z → leB x z := by intro x y z hxy hyz; trivial
  have hgc : ∀ a b, leA a ((fun x : Bool => x) b) ↔ leB ((fun _ : Bool => false) a) b := by intro a b; constructor <;> intro hh <;> trivial
  have heq : false = true := h leA leB hrA htA hrB htB (fun _ : Bool => false) (fun x : Bool => x) hgc true
  cases heq
#print axioms orders075_cert

theorem orders076_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β), (∀ x y, leA x y → leB (f x) (f y)) → (∀ x y, leB (f x) (f y) → leA x y) → ∀ x y, f x = f y → x = y := by
  intro α β leA leB hrA htA haA hrB htB haB f hm href x y hxy
  apply haA
  · exact href x y (by rw [hxy]; exact hrB (f y))
  · exact href y x (by rw [← hxy]; exact hrB (f x))
#print axioms orders076_cert

theorem orders077_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β), (∀ x y, leA x y → leB (f x) (f y)) → ∀ x y, f x = f y → x = y) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hmono : ∀ x y : Bool, le x y → le ((fun _ : Bool => false) x) ((fun _ : Bool => false) y) := by intro x y hxy; exact Or.inl rfl
  have heq : false = true := h le le hr ht ha hr ht ha (fun _ : Bool => false) hmono false true rfl
  cases heq
#print axioms orders077_cert

theorem orders078_cert : ∀ {α β γ : Type} (leA : α → α → Prop) (leB : β → β → Prop) (leC : γ → γ → Prop) (f : α → β) (g : β → γ), (∀ x y, leA x y → leB (f x) (f y)) → (∀ x y, leB (f x) (f y) → leA x y) → (∀ x y, leB x y → leC (g x) (g y)) → (∀ x y, leC (g x) (g y) → leB x y) → ∀ x y, leC (g (f x)) (g (f y)) → leA x y := by
  intro α β γ leA leB leC f g hmf href hmg hreg x y hxy
  exact href x y (hreg (f x) (f y) hxy)
#print axioms orders078_cert

theorem orders079_cert : ¬ (∀ {α β γ : Type} (leA : α → α → Prop) (leB : β → β → Prop) (leC : γ → γ → Prop) (f : α → β) (g : β → γ), (∀ x y, leA x y → leB (f x) (f y)) → (∀ x y, leB (f x) (f y) → leA x y) → (∀ x y, leB x y → leC (g x) (g y)) → ∀ x y, leC (g (f x)) (g (f y)) → leA x y) := by
  intro h
  let leEq : Bool → Bool → Prop := fun x y => x = y
  let leOrd : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hmf : ∀ x y : Bool, leEq x y → leEq ((fun x : Bool => x) x) ((fun x : Bool => x) y) := by intro x y hxy; exact hxy
  have href : ∀ x y : Bool, leEq ((fun x : Bool => x) x) ((fun x : Bool => x) y) → leEq x y := by intro x y hxy; exact hxy
  have hmg : ∀ x y : Bool, leEq x y → leOrd ((fun x : Bool => x) x) ((fun x : Bool => x) y) := by intro x y hxy; subst hxy; cases x <;> simp [leOrd]
  have hcont := h leEq leEq leOrd (fun x : Bool => x) (fun x : Bool => x) hmf href hmg false true (Or.inl rfl)
  simp [leEq] at hcont
#print axioms orders079_cert

theorem orders080_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop) (f : α → β) (top : α), (∀ x, leA x top) → (∀ x y, leA x y → leB (f x) (f y)) → ((∀ b, (fun b : β => ∃ a : α, f a = b) b → leB b (f top)) ∧ (∀ v, (∀ b, (fun b : β => ∃ a : α, f a = b) b → leB b v) → leB (f top) v)) := by
  intro α β leA leB f top htop hm
  constructor
  · intro b hb
    rcases hb with ⟨a, rfl⟩
    exact hm a top (htop a)
  · intro v hv
    exact hv (f top) ⟨top, rfl⟩
#print axioms orders080_cert

theorem orders081_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (topA : α) (topB : β), (∀ x y, leA x y → leB (f x) (f y)) → (∀ x, leA x topA) → (∀ y, leB y topB) → f topA = topB) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hmono : ∀ x y : Bool, le x y → le ((fun _ : Bool => false) x) ((fun _ : Bool => false) y) := by intro x y hxy; exact Or.inl rfl
  have htopA : ∀ x : Bool, le x true := by intro x; exact Or.inr rfl
  have htopB : ∀ y : Bool, le y true := by intro y; exact Or.inr rfl
  have heq : (fun _ : Bool => false) true = true := h le le hr ht ha hr ht ha (fun _ : Bool => false) true true hmono htopA htopB
  simp at heq
#print axioms orders081_cert

theorem orders082_cert : ∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → (∀ x y, le x y ∨ le y x) → ∀ x y : α, ∃ u : α, ((∀ e, (fun z => z = x ∨ z = y) e → le e u) ∧ (∀ k, (∀ e, (fun z => z = x ∨ z = y) e → le e k) → le u k)) := by
  intro α le hr ht ha htot x y
  rcases htot x y with hxy | hyx
  · refine ⟨y, ?_⟩
    constructor
    · intro z hz
      rcases hz with hzx | hzy
      · cases hzx; exact hxy
      · cases hzy; exact hr y
    · intro v hv
      exact hv y (Or.inr rfl)
  · refine ⟨x, ?_⟩
    constructor
    · intro z hz
      rcases hz with hzx | hzy
      · cases hzx; exact hr x
      · cases hzy; exact hyx
    · intro v hv
      exact hv x (Or.inl rfl)
#print axioms orders082_cert

theorem orders083_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ x y : α, ∃ u : α, ((∀ e, (fun z => z = x ∨ z = y) e → le e u) ∧ (∀ k, (∀ e, (fun z => z = x ∨ z = y) e → le e k) → le u k))) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = y
  have hr : ∀ x : Bool, le x x := by intro x; rfl
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; exact hxy
  have hres := h le hr ht ha false true
  rcases hres with ⟨u, hu⟩
  have hf : le false u := hu.1 false (Or.inl rfl)
  have htr : le true u := hu.1 true (Or.inr rfl)
  have heq : false = u := hf
  have heq2 : true = u := htr
  rw [← heq] at heq2
  cases heq2
#print axioms orders083_cert

theorem orders084_cert : ∀ {α : Type} (P Q : α → Prop) (f : α → Nat) (x : α), P x → (∀ y, P y → Q y) → (Q x ∧ ∀ y, Q y → f y ≤ f x) → ∀ y, P y → f y ≤ f x := by
  intro α P Q f x hPx hsub hmax y hy
  exact hmax.2 y (hsub y hy)
#print axioms orders084_cert

theorem orders085_cert : ¬ (∀ {α : Type} (P Q : α → Prop) (f : α → Nat) (x : α), P x → (Q x ∧ ∀ y, Q y → f y ≤ f x) → ∀ y, P y → f y ≤ f x) := by
  intro h
  have hmax : ((fun b : Bool => b = false) false ∧ ∀ y : Bool, (fun b : Bool => b = false) y → (fun b : Bool => if b then 1 else 0) y ≤ (fun b : Bool => if b then 1 else 0) false) := by
    constructor
    · rfl
    · intro y hy; rw [hy]; simp
  have hle := h (fun _ : Bool => True) (fun b : Bool => b = false) (fun b : Bool => if b then 1 else 0) false trivial hmax true trivial
  simp at hle
#print axioms orders085_cert

theorem orders086_cert : ∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P Q : α → Prop) (u v : α), (∀ p, P p → ∃ q, Q q ∧ le p q) → ((∀ e, P e → le e u) ∧ (∀ k, (∀ e, P e → le e k) → le u k)) → ((∀ e, Q e → le e v) ∧ (∀ k, (∀ e, Q e → le e k) → le v k)) → le u v := by
  intro α le hr ht ha P Q u v hdom hu hv
  apply hu.2 v
  intro p hp
  rcases hdom p hp with ⟨q, hq, hpq⟩
  exact ht p q v hpq (hv.1 q hq)
#print axioms orders086_cert

theorem orders087_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (P : α → Prop) (x : α), (∀ x y, leA x y → leB (f x) (f y)) → (∀ a b, leB (f a) (f b) → leA a b) → (P x ∧ (∀ y, P y → leA x y → leA y x)) → ((fun b => ∃ a, P a ∧ f a = b) (f x) ∧ (∀ y, (fun b => ∃ a, P a ∧ f a = b) y → leB (f x) y → leB y (f x))) := by
  intro α β leA leB hrA htA haA hrB htB haB f P x hm href hx
  constructor
  · exact ⟨x, hx.1, rfl⟩
  · intro b hb hxb
    rcases hb with ⟨y, hyP, rfl⟩
    have hxy : leA x y := href x y hxb
    have hyx : leA y x := hx.2 y hyP hxy
    exact hm y x hyx
#print axioms orders087_cert

theorem orders088_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (P : α → Prop) (x : α), (∀ x y, leA x y → leB (f x) (f y)) → (P x ∧ (∀ y, P y → leA x y → leA y x)) → ((fun b => ∃ a, P a ∧ f a = b) (f x) ∧ (∀ y, (fun b => ∃ a, P a ∧ f a = b) y → leB (f x) y → leB y (f x)))) := by
  intro h
  let leA : Bool → Bool → Prop := fun x y => x = y
  let leB : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hrA : ∀ x : Bool, leA x x := by intro x; rfl
  have htA : ∀ x y z : Bool, leA x y → leA y z → leA x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have haA : ∀ x y : Bool, leA x y → leA y x → x = y := by intro x y hxy hyx; exact hxy
  have hrB : ∀ x : Bool, leB x x := by intro x; cases x <;> simp [leB]
  have htB : ∀ x y z : Bool, leB x y → leB y z → leB x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [leB] at hxy hyz ⊢
  have haB : ∀ x y : Bool, leB x y → leB y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [leB] at hxy hyx ⊢
  have hm : ∀ x y : Bool, leA x y → leB ((fun x : Bool => x) x) ((fun x : Bool => x) y) := by intro x y hxy; rw [hxy]; cases y <;> simp [leB]
  have hmaxx : ((fun _ : Bool => True) false ∧ ∀ y, (fun _ : Bool => True) y → leA false y → leA y false) := by
    constructor
    · trivial
    · intro y hy hfy; exact hfy.symm
  have hmaximg := h leA leB hrA htA haA hrB htB haB (fun x : Bool => x) (fun _ : Bool => True) false hm hmaxx
  have hle : leB true false := hmaximg.2 true ⟨true, trivial, rfl⟩ (Or.inl rfl)
  simp [leB] at hle
#print axioms orders088_cert

theorem orders089_cert : ∀ {α : Type} (le : α → α → Prop) (P : α → Prop) (g : α) (f : α → Nat), (P g ∧ ∀ y, P y → le y g) → (∀ x y, le x y → x ≠ y → f x < f y) → ∀ z : α, (P z ∧ ∀ y, P y → f y ≤ f z) → z = g := by
  intro α le P g f hg hs z hz
  by_cases hzg : z = g
  · exact hzg
  · exfalso
    have hle : f g ≤ f z := hz.2 g hg.1
    have hlt : f z < f g := hs z g (hg.2 z hz.1) hzg
    omega
#print axioms orders089_cert

theorem orders090_cert : ¬ (∀ {α : Type} (le : α → α → Prop) (P : α → Prop) (g : α) (f : α → Nat), (P g ∧ ∀ y, P y → le y g) → (∀ x y, le x y → f x ≤ f y) → ∀ z : α, (P z ∧ ∀ y, P y → f y ≤ f z) → z = g) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hgreat : ((fun _ : Bool => True) true ∧ ∀ y, (fun _ : Bool => True) y → le y true) := by
    constructor
    · trivial
    · intro y hy; exact Or.inr rfl
  have hmono : ∀ x y : Bool, le x y → (fun _ : Bool => 0) x ≤ (fun _ : Bool => 0) y := by intro x y hxy; exact Nat.le_refl 0
  have hmaxz : ((fun _ : Bool => True) false ∧ ∀ y, (fun _ : Bool => True) y → (fun _ : Bool => 0) y ≤ (fun _ : Bool => 0) false) := by
    constructor
    · trivial
    · intro y hy; exact Nat.le_refl 0
  have heq : false = true := h le (fun _ : Bool => True) true (fun _ : Bool => 0) hgreat hmono false hmaxz
  cases heq
#print axioms orders090_cert

theorem orders091_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P : α → Prop) (u : α), (∀ x, P x → le x u) → ((∀ e, P e → le e u) ∧ (∀ k, (∀ e, P e → le e k) → le u k))) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hu : ∀ x : Bool, (fun x : Bool => x = false) x → le x true := by intro x hx; rw [hx]; exact Or.inl rfl
  have hlub := h le hr ht ha (fun x : Bool => x = false) true hu
  have hleast := hlub.2 false (fun x hx => by rw [hx]; exact Or.inl rfl)
  simp [le] at hleast
#print axioms orders091_cert

theorem orders092_cert : ¬ (∀ {α : Type} (le : α → α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → ∀ (P : α → Prop) (l : α), (∀ x, P x → le l x) → ((∀ e, P e → le l e) ∧ (∀ k, (∀ e, P e → le k e) → le k l))) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hl : ∀ x : Bool, (fun x : Bool => x = true) x → le false x := by intro x hx; rw [hx]; exact Or.inl rfl
  have hglb := h le hr ht ha (fun x : Bool => x = true) false hl
  have hgreat := hglb.2 true (fun x hx => by rw [hx]; exact Or.inr rfl)
  simp [le] at hgreat
#print axioms orders092_cert

theorem orders093_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β), (∀ x y, leA x y → leB (f x) (f y)) → (∀ x y, leB (f x) (f y) → leA x y) → ∀ (L : α → Prop), (∀ x y, L x → leA y x → L y) → (∀ x y, (fun b => ∃ a, L a ∧ f a = b) x → leB y x → (fun b => ∃ a, L a ∧ f a = b) y)) := by
  intro h
  let leA : Unit → Unit → Prop := fun _ _ => True
  let leB : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hrA : ∀ x : Unit, leA x x := by intro x; trivial
  have htA : ∀ x y z : Unit, leA x y → leA y z → leA x z := by intro x y z hxy hyz; trivial
  have haA : ∀ x y : Unit, leA x y → leA y x → x = y := by intro x y hxy hyx; cases x; cases y; rfl
  have hrB : ∀ x : Bool, leB x x := by intro x; cases x <;> simp [leB]
  have htB : ∀ x y z : Bool, leB x y → leB y z → leB x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [leB] at hxy hyz ⊢
  have haB : ∀ x y : Bool, leB x y → leB y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [leB] at hxy hyx ⊢
  have hmono : ∀ x y : Unit, leA x y → leB ((fun _ : Unit => true) x) ((fun _ : Unit => true) y) := by intro x y hxy; cases x; cases y; exact Or.inr rfl
  have href : ∀ x y : Unit, leB ((fun _ : Unit => true) x) ((fun _ : Unit => true) y) → leA x y := by intro x y hxy; trivial
  have hL : ∀ x y : Unit, (fun _ : Unit => True) x → leA y x → (fun _ : Unit => True) y := by intro x y hx hyx; trivial
  have hres := h leA leB hrA htA haA hrB htB haB (fun _ : Unit => true) hmono href (fun _ : Unit => True) hL
  have hx : (fun b : Bool => ∃ a : Unit, (fun _ : Unit => True) a ∧ (fun _ : Unit => true) a = b) true := ⟨(), trivial, rfl⟩
  have himg := hres true false hx (Or.inl rfl)
  rcases himg with ⟨a, ha, haf⟩
  simp at haf
#print axioms orders093_cert

theorem orders094_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → ∀ (Q : α → Prop) (v : α), ((∀ e, Q e → leA v e) ∧ (∀ k, (∀ e, Q e → leA k e) → leA k v)) → ((∀ e, (fun b => ∃ a, Q a ∧ f a = b) e → leB (f v) e) ∧ (∀ k, (∀ e, (fun b => ∃ a, Q a ∧ f a = b) e → leB k e) → leB k (f v)))) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hgc : ∀ a b : Bool, le a ((fun _ : Bool => true) b) ↔ le ((fun _ : Bool => false) a) b := by
    intro a b; constructor
    · intro hh; exact Or.inl rfl
    · intro hh; exact Or.inr rfl
  have hglb : ((∀ x : Bool, (fun _ : Bool => False) x → le true x) ∧ (∀ q : Bool, (∀ x : Bool, (fun _ : Bool => False) x → le q x) → le q true)) := by
    constructor
    · intro x hx; cases hx
    · intro q hq; exact Or.inr rfl
  have hres := h le le hr ht ha hr ht ha (fun _ : Bool => false) (fun _ : Bool => true) hgc (fun _ : Bool => False) true hglb
  have hlb : ∀ b : Bool, (fun b : Bool => ∃ a : Bool, (fun _ : Bool => False) a ∧ (fun _ : Bool => false) a = b) b → le true b := by
    intro b hb; rcases hb with ⟨a, ha, _⟩; cases ha
  have hle : le true false := hres.2 true hlb
  simp [le] at hle
#print axioms orders094_cert

theorem orders095_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → ∀ (Q : β → Prop) (v : β), ((∀ e, Q e → leB e v) ∧ (∀ k, (∀ e, Q e → leB e k) → leB v k)) → ((∀ e, (fun a => ∃ b, Q b ∧ a = g b) e → leA e (g v)) ∧ (∀ k, (∀ e, (fun a => ∃ b, Q b ∧ a = g b) e → leA e k) → leA (g v) k))) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hr : ∀ x : Bool, le x x := by intro x; cases x <;> simp [le]
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; cases x <;> cases y <;> cases z <;> simp [le] at hxy hyz ⊢
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; cases x <;> cases y <;> simp [le] at hxy hyx ⊢
  have hgc : ∀ a b : Bool, le a ((fun _ : Bool => true) b) ↔ le ((fun _ : Bool => false) a) b := by
    intro a b; constructor
    · intro hh; exact Or.inl rfl
    · intro hh; exact Or.inr rfl
  have hlub : ((∀ x : Bool, (fun _ : Bool => False) x → le x false) ∧ (∀ q : Bool, (∀ x : Bool, (fun _ : Bool => False) x → le x q) → le false q)) := by
    constructor
    · intro x hx; cases hx
    · intro q hq; exact Or.inl rfl
  have hres := h le le hr ht ha hr ht ha (fun _ : Bool => false) (fun _ : Bool => true) hgc (fun _ : Bool => False) false hlub
  have hub : ∀ a : Bool, (fun a : Bool => ∃ b : Bool, (fun _ : Bool => False) b ∧ a = (fun _ : Bool => true) b) a → le a false := by
    intro a ha; rcases ha with ⟨b, hb, _⟩; cases hb
  have hle := hres.2 false hub
  simp [le] at hle
#print axioms orders095_cert

theorem orders096_cert : ∀ {α : Type} (le : α → α → Prop) (U : α → Prop) (P : α → Prop) (l : α), (∀ x y, U x → le x y → U y) → U l → (∀ x, P x → le l x) → ∀ x, P x → U x := by
  intro α le U P l hU hl hlb x hx
  exact hU l x hl (hlb x hx)
#print axioms orders096_cert

theorem orders097_cert : ¬ (∀ {α : Type} (le : α → α → Prop) (U : α → Prop) (P : α → Prop) (l : α), (∀ x y, U x → le x y → U y) → U l → ∀ x, P x → U x) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = false ∨ y = true
  have hU : ∀ x y : Bool, (fun b : Bool => b = true) x → le x y → (fun b : Bool => b = true) y := by
    intro x y hx hxy
    rw [hx] at hxy
    rcases hxy with hbad | hy
    · cases hbad
    · exact hy
  have hcont := h le (fun b : Bool => b = true) (fun _ : Bool => True) true hU rfl false trivial
  simp at hcont
#print axioms orders097_cert

theorem orders098_cert : ∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x y, leA x y → leA y x → x = y) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → (∀ x y, leB x y → leB y x → x = y) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → ∀ a, f (g (f a)) = f a := by
  intro α β leA leB hrA htA haA hrB htB haB f g hgc a
  have hunit : ∀ x, leA x (g (f x)) := by intro x; exact (hgc x (f x)).mpr (hrB (f x))
  have hcounit : ∀ y, leB (f (g y)) y := by intro y; exact (hgc (g y) y).mp (hrA (g y))
  have hfmono : ∀ x1 x2, leA x1 x2 → leB (f x1) (f x2) := by
    intro x1 x2 hx
    have hx2 : leA x1 (g (f x2)) := htA x1 x2 (g (f x2)) hx (hunit x2)
    exact (hgc x1 (f x2)).mp hx2
  apply haB
  · exact hcounit (f a)
  · exact hfmono a (g (f a)) (hunit a)
#print axioms orders098_cert

theorem orders099_cert : ¬ (∀ {α β : Type} (leA : α → α → Prop) (leB : β → β → Prop), (∀ x, leA x x) → (∀ x y z, leA x y → leA y z → leA x z) → (∀ x, leB x x) → (∀ x y z, leB x y → leB y z → leB x z) → ∀ (f : α → β) (g : β → α), (∀ a b, leA a (g b) ↔ leB (f a) b) → ∀ a, f (g (f a)) = f a) := by
  intro h
  let leA : Bool → Bool → Prop := fun _ _ => True
  let leB : Bool → Bool → Prop := fun _ _ => True
  have hrA : ∀ x : Bool, leA x x := by intro x; trivial
  have htA : ∀ x y z : Bool, leA x y → leA y z → leA x z := by intro x y z hxy hyz; trivial
  have hrB : ∀ x : Bool, leB x x := by intro x; trivial
  have htB : ∀ x y z : Bool, leB x y → leB y z → leB x z := by intro x y z hxy hyz; trivial
  have hgc : ∀ a b, leA a ((fun _ : Bool => false) b) ↔ leB ((fun x : Bool => x) a) b := by intro a b; constructor <;> intro hh <;> trivial
  have heq : false = true := h leA leB hrA htA hrB htB (fun x : Bool => x) (fun _ : Bool => false) hgc true
  cases heq
#print axioms orders099_cert

theorem orders100_cert : ¬ (∀ {α : Type} (le : α → α → Prop) (P : α → Prop), (∀ x, le x x) → (∀ x y z, le x y → le y z → le x z) → (∀ x y, le x y → le y x → x = y) → (∀ m, P m → (P m ∧ (∀ y, P y → le m y → le y m))) → (∃ m, P m) → ∃ g, (P g ∧ (∀ y, P y → le y g))) := by
  intro h
  let le : Bool → Bool → Prop := fun x y => x = y
  have hr : ∀ x : Bool, le x x := by intro x; rfl
  have ht : ∀ x y z : Bool, le x y → le y z → le x z := by intro x y z hxy hyz; rw [hxy, hyz]
  have ha : ∀ x y : Bool, le x y → le y x → x = y := by intro x y hxy hyx; exact hxy
  have hmaxall : ∀ m : Bool, (fun _ : Bool => True) m → (fun _ : Bool => True) m ∧ ∀ y, (fun _ : Bool => True) y → le m y → le y m := by
    intro m hm
    constructor
    · trivial
    · intro y hy hmy; exact hmy.symm
  have hres := h le (fun _ : Bool => True) hr ht ha hmaxall ⟨false, trivial⟩
  rcases hres with ⟨g, hg⟩
  have hf : false = g := hg.2 false trivial
  have htr : true = g := hg.2 true trivial
  have hcont : true = false := htr.trans hf.symm
  cases hcont
#print axioms orders100_cert
