theorem lattices001_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x, m x x = x) := by
  intro α m j hmc hma hmabs hjc hja hjabs x
  calc m x x = m x (j x (m x x)) := by rw [hjabs x x]
    _ = x := hmabs x (m x x)
#print axioms lattices001_cert
theorem lattices002_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x, j x x = x) := by
  intro α m j hmc hma hmabs hjc hja hjabs x
  calc j x x = j x (m x (j x x)) := by rw [hmabs x x]
    _ = x := hjabs x (j x x)
#print axioms lattices002_cert
theorem lattices003_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, m (j x y) x = x) := by
  intro α m j hmc hma hmabs hjc hja hjabs x y
  rw [hmc (j x y) x, hmabs x y]
#print axioms lattices003_cert
theorem lattices004_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, j (m x y) x = x) := by
  intro α m j hmc hma hmabs hjc hja hjabs x y
  rw [hjc (m x y) x, hjabs x y]
#print axioms lattices004_cert
theorem lattices005_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x (j x y) = x) → (∀ x y, j x (m x y) = x) → ∀ x, m x x = x) := by
  intro α m j hmabs hjabs x
  calc m x x = m x (j x (m x x)) := by rw [hjabs x x]
    _ = x := hmabs x (m x x)
#print axioms lattices005_cert
theorem lattices006_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, m x y = x → j x y = x)) := by
  intro h
  have hB := h (m := fun a b : Bool => a && b) (j := fun a b : Bool => a || b)

    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : ¬ ((false || true) = false)) (hB false true (by decide))
#print axioms lattices006_cert
theorem lattices007_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, j x y = y → m x y = y)) := by
  intro h
  have hB := h (m := fun a b : Bool => a && b) (j := fun a b : Bool => a || b)

    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : ¬ ((false && true) = true)) (hB false true (by decide))
#print axioms lattices007_cert
theorem lattices008_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, m x y = x ∨ m x y = y)) := by
  intro h
  have hP := h (m := fun p q : Bool × Bool => (p.1 && q.1, p.2 && q.2))
    (j := fun p q : Bool × Bool => (p.1 || q.1, p.2 || q.2))
    (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide)
  exact (by decide : ¬ ((((false, false) : Bool × Bool) = ((true, false) : Bool × Bool)) ∨ (((false, false) : Bool × Bool) = ((false, true) : Bool × Bool)))) (hP (true, false) (false, true))
#print axioms lattices008_cert
theorem lattices009_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y z, m (j x y) (j x z) = x)) := by
  intro h
  have hB := h (m := fun a b : Bool => a && b) (j := fun a b : Bool => a || b)

    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : ¬ ((true && true) = false)) (hB false true true)
#print axioms lattices009_cert
theorem lattices010_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, m x (j y x) = y)) := by
  intro h
  have hB := h (m := fun a b : Bool => a && b) (j := fun a b : Bool => a || b)

    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : ¬ ((false && true) = true)) (hB false true)
#print axioms lattices010_cert
theorem lattices011_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, m x y = x ↔ j x y = y) := by
  intro α m j hmc hma hmabs hjc hja hjabs x y
  constructor
  · intro h
    calc j x y = j (m x y) y := by rw [h]
      _ = j y (m x y) := hjc (m x y) y
      _ = j y (m y x) := by rw [hmc x y]
      _ = y := hjabs y x
  · intro h
    calc m x y = m x (j x y) := by rw [h]
      _ = x := hmabs x y
#print axioms lattices011_cert
theorem lattices012_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y z, m x y = x → m y z = y → m x z = x) := by
  intro α m j hmc hma hmabs hjc hja hjabs x y z hxy hyz
  calc m x z = m (m x y) z := by rw [hxy]
    _ = m x (m y z) := hma x y z
    _ = m x y := by rw [hyz]
    _ = x := hxy
#print axioms lattices012_cert
theorem lattices013_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, m x y = x → m y x = y → x = y) := by
  intro α m j hmc hma hmabs hjc hja hjabs x y hxy hyx
  calc x = m x y := hxy.symm
    _ = m y x := hmc x y
    _ = y := hyx
#print axioms lattices013_cert
theorem lattices014_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y z, m x y = x → m (m x z) (m y z) = m x z) := by
  intro α m j hmc hma hmabs hjc hja hjabs x y z hxy
  have hid : ∀ w, m w w = w := by
    intro w
    calc m w w = m w (j w (m w w)) := by rw [hjabs w w]
      _ = w := hmabs w (m w w)
  have hxz : m x z = m x (m y z) := by
    calc m x z = m (m x y) z := by rw [hxy]
      _ = m x (m y z) := hma x y z
  rw [hxz]
  calc m (m x (m y z)) (m y z) = m x (m (m y z) (m y z)) := hma x (m y z) (m y z)
    _ = m x (m y z) := by rw [hid (m y z)]
#print axioms lattices014_cert
theorem lattices015_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y z, j x y = y → j (j x z) (j y z) = j y z) := by
  intro α m j hmc hma hmabs hjc hja hjabs x y z hxy
  have hid : ∀ w, j w w = w := by
    intro w
    calc j w w = j w (m w (j w w)) := by rw [hmabs w w]
      _ = w := hjabs w (j w w)
  have hW : j y z = j x (j y z) := by
    calc j y z = j (j x y) z := by rw [hxy]
      _ = j x (j y z) := hja x y z
  have hzj : j z (j y z) = j y z := by
    calc j z (j y z) = j (j y z) z := hjc z (j y z)
      _ = j y (j z z) := hja y z z
      _ = j y z := by rw [hid z]
  have hzW : j z (j x (j y z)) = j x (j y z) := by
    rw [← hW]
    exact hzj
  calc j (j x z) (j y z) = j (j x z) (j x (j y z)) := congrArg (fun t => j (j x z) t) hW
    _ = j x (j z (j x (j y z))) := hja x z (j x (j y z))
    _ = j x (j x (j y z)) := by rw [hzW]
    _ = j (j x x) (j y z) := (hja x x (j y z)).symm
    _ = j x (j y z) := by rw [hid x]
    _ = j y z := hW.symm
#print axioms lattices015_cert
theorem lattices016_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, m x y = x ↔ j x y = x)) := by
  intro h
  have hB := h (m := fun a b : Bool => a && b) (j := fun a b : Bool => a || b)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : ¬ (((false && true) = false) ↔ ((false || true) = false))) (hB false true)
#print axioms lattices016_cert
theorem lattices017_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, j x y = y → m x y = y)) := by
  intro h
  have hB := h (m := fun a b : Bool => a && b) (j := fun a b : Bool => a || b)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : ¬ ((false && true) = true)) (hB false true (by decide))
#print axioms lattices017_cert
theorem lattices018_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, m x y = x → m y x = y)) := by
  intro h
  have hB := h (m := fun a b : Bool => a && b) (j := fun a b : Bool => a || b)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : ¬ ((true && false) = true)) (hB false true (by decide))
#print axioms lattices018_cert
theorem lattices019_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y z, m x y = x → j (j x z) (j y z) = j x z)) := by
  intro h
  have hB := h (m := fun a b : Bool => a && b) (j := fun a b : Bool => a || b)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : ¬ ((true || false) = false)) (hB false true false (by decide))
#print axioms lattices019_cert
theorem lattices020_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, m (j x y) (j y x) = x)) := by
  intro h
  have hB := h (m := fun a b : Bool => a && b) (j := fun a b : Bool => a || b)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : ¬ ((true && true) = false)) (hB false true)
#print axioms lattices020_cert
theorem lattices021_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x (j y z) = j (m x y) (m x z)) → ∀ x y z, j x (m y z) = m (j x y) (j x z)) := by
  intro α m j hmc hma hmabs hjc hja hjabs hdist x y z
  symm
  calc m (j x y) (j x z) = j (m (j x z) x) (m (j x z) y) := by { rw [hmc (j x y) (j x z)]; exact hdist (j x z) x y }
    _ = j x (m (j x z) y) := by rw [hmc (j x z) x, hmabs x z]
    _ = j x (j (m y x) (m y z)) := by rw [hmc (j x z) y, hdist y x z]
    _ = j (j x (m y x)) (m y z) := (hja x (m y x) (m y z)).symm
    _ = j (j x (m x y)) (m y z) := by rw [hmc y x]
    _ = j x (m y z) := by rw [hjabs x y]
#print axioms lattices021_cert
theorem lattices022_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x (j y z) = j (m x y) (m x z)) → ∀ x y z, m x z = x → j x (m y z) = m (j x y) z) := by
  intro α m j hmc hma hmabs hjc hja hjabs hdist x y z hxz
  calc j x (m y z) = j (m x z) (m y z) := by rw [hxz]
    _ = j (m z x) (m z y) := by rw [hmc x z, hmc y z]
    _ = m z (j x y) := (hdist z x y).symm
    _ = m (j x y) z := hmc z (j x y)
#print axioms lattices022_cert
theorem lattices023_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x (j y z) = j (m x y) (m x z)) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → ∀ x y z, m x y = b → j x y = t → m x z = b → j x z = t → y = z) := by
  intro α m j hmc hma hmabs hjc hja hjabs hdist b t hb ht x y z hxy hyj hxz hzj
  have hjb : ∀ w, j b w = w := by
    intro w
    calc j b w = j w b := hjc b w
      _ = j w (m w b) := by rw [hmc w b, hb w]
      _ = w := hjabs w b
  have himt : ∀ w, m w t = w := by
    intro w
    calc m w t = m w (j w t) := by rw [hjc w t, ht w]
      _ = w := hmabs w t
  have hy : y = m y z := by
    calc y = m y t := (himt y).symm
      _ = m y (j x z) := by rw [hzj]
      _ = j (m y x) (m y z) := hdist y x z
      _ = j b (m y z) := by rw [hmc y x, hxy]
      _ = m y z := hjb (m y z)
  have hz : z = m y z := by
    calc z = m z t := (himt z).symm
      _ = m z (j x y) := by rw [hyj]
      _ = j (m z x) (m z y) := hdist z x y
      _ = j b (m z y) := by rw [hmc z x, hxz]
      _ = m z y := hjb (m z y)
      _ = m y z := hmc z y
  calc y = m y z := hy
    _ = z := hz.symm
#print axioms lattices023_cert
theorem lattices024_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x (j y z) = j (m x y) (m x z)) → ∀ x y z, m x y = m x z → j x y = j x z → y = z) := by
  intro α m j hmc hma hmabs hjc hja hjabs hdist x y z hmyz hjyz
  have hrd : ∀ a b c, j a (m b c) = m (j a b) (j a c) := by
    intro a b c
    symm
    calc m (j a b) (j a c) = j (m (j a c) a) (m (j a c) b) := by { rw [hmc (j a b) (j a c)]; exact hdist (j a c) a b }
      _ = j a (m (j a c) b) := by rw [hmc (j a c) a, hmabs a c]
      _ = j a (j (m b a) (m b c)) := by rw [hmc (j a c) b, hdist b a c]
      _ = j (j a (m b a)) (m b c) := (hja a (m b a) (m b c)).symm
      _ = j (j a (m a b)) (m b c) := by rw [hmc b a]
      _ = j a (m b c) := by rw [hjabs a b]
  calc y = j y (m y x) := (hjabs y x).symm
    _ = j y (m x y) := by rw [hmc y x]
    _ = j y (m x z) := by rw [hmyz]
    _ = m (j y x) (j y z) := hrd y x z
    _ = m (j x y) (j y z) := by rw [hjc y x]
    _ = m (j x z) (j y z) := by rw [hjyz]
    _ = m (j z x) (j z y) := by rw [hjc x z, hjc y z]
    _ = j z (m x y) := (hrd z x y).symm
    _ = j z (m x z) := by rw [hmyz]
    _ = j z (m z x) := by rw [hmc x z]
    _ = z := hjabs z x
#print axioms lattices024_cert
theorem lattices025_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x (j y z) = j (m x y) (m x z)) → ∀ x y z, m (j x y) (j y z) = j y (m x z)) := by
  intro α m j hmc hma hmabs hjc hja hjabs hdist x y z
  calc m (j x y) (j y z) = j (m (j x y) y) (m (j x y) z) := hdist (j x y) y z
    _ = j y (m (j x y) z) := by rw [hmc (j x y) y, hjc x y, hmabs y x]
    _ = j y (m z (j x y)) := by rw [hmc (j x y) z]
    _ = j y (j (m z x) (m z y)) := by rw [hdist z x y]
    _ = j y (j (m z y) (m z x)) := by rw [hjc (m z x) (m z y)]
    _ = j (j y (m z y)) (m z x) := (hja y (m z y) (m z x)).symm
    _ = j y (m z x) := by rw [hmc z y, hjabs y z]
    _ = j y (m x z) := by rw [hmc z x]
#print axioms lattices025_cert
theorem lattices026_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y z, m x (j y z) = j (m x y) (m x z))) := by
  intro h
  let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 1 then b else if b = 1 then a else 0
  let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 1 ∨ b = 1 then 1 else if a = 0 then b else if b = 0 then a else 1
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : m 2 (j 3 4) ≠ j (m 2 3) (m 2 4)) (hcall 2 3 4)
#print axioms lattices026_cert
theorem lattices027_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x z = x → j x (m y z) = m (j x y) z) → ∀ x y z, m x (j y z) = j (m x y) (m x z))) := by
  intro h
  let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 1 then b else if b = 1 then a else 0
  let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 1 ∨ b = 1 then 1 else if a = 0 then b else if b = 0 then a else 1
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : m 2 (j 3 4) ≠ j (m 2 3) (m 2 4)) (hcall 2 3 4)
#print axioms lattices027_cert
theorem lattices028_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x (j y z) = j (m x y) (m x z)) → ∀ x y z, m (j x y) (j y z) = j x (m y z))) := by
  intro h
  have hB := h (m := fun a b : Bool => a && b) (j := fun a b : Bool => a || b)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : ¬ ((true && true) = (false || (true && false)))) (hB false true false)
#print axioms lattices028_cert
theorem lattices029_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x (j y z) = j (m x y) (m x z)) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → ∀ x, ∃ y, m x y = b ∧ j x y = t)) := by
  intro h
  let m : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then a else b
  let j : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then b else a
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) 0 2 (by decide) (by decide)
  exact (by decide : ¬ (∃ y : Fin 3, m 1 y = 0 ∧ j 1 y = 2)) (hcall 1)
#print axioms lattices029_cert
theorem lattices030_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x (j y z) = j (m x y) (m x z)) → ∀ x y z, j x y = j x z → y = z)) := by
  intro h
  let m : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then a else b
  let j : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then b else a
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : (0 : Fin 3) ≠ 1) (hcall 2 0 1 (by decide))
#print axioms lattices030_cert
theorem lattices031_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → (∀ x, j b x = x) ∧ (∀ x, m t x = x)) := by
  intro α m j hmc hma hmabs hjc hja hjabs b t hb ht
  constructor
  · intro x
    calc j b x = j x b := hjc b x
      _ = j x (m x b) := by rw [hmc x b, hb x]
      _ = x := hjabs x b
  · intro x
    calc m t x = m x t := hmc t x
      _ = m x (j x t) := by rw [hjc x t, ht x]
      _ = x := hmabs x t
#print axioms lattices031_cert
theorem lattices032_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → ∀ y, m b y = b → j b y = t → y = t) := by
  intro α m j hmc hma hmabs hjc hja hjabs b t hb ht y hby hjy
  have hjb : j b y = y := by
    calc j b y = j y b := hjc b y
      _ = j y (m y b) := by rw [hmc y b, hb y]
      _ = y := hjabs y b
  exact hjb.symm.trans hjy
#print axioms lattices032_cert
theorem lattices033_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → ∀ y, m t y = b → j t y = t → y = b) := by
  intro α m j hmc hma hmabs hjc hja hjabs b t hb ht y hmy hjy
  have hmt : m t y = y := by
    calc m t y = m y t := hmc t y
      _ = m y (j y t) := by rw [hjc y t, ht y]
      _ = y := hmabs y t
  exact hmt.symm.trans hmy
#print axioms lattices033_cert
theorem lattices034_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x (j y z) = j (m x y) (m x z)) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → ∀ x x' y y', m x x' = x → m x y = b → j x y = t → m x' y' = b → j x' y' = t → m y' y = y') := by
  intro α m j hmc hma hmabs hjc hja hjabs hdist b t hb ht x x' y y' hxx' hxy_b hxy_t hx'y'_b hx'y'_t
  have hjb : ∀ w, j b w = w := by
    intro w
    calc j b w = j w b := hjc b w
      _ = j w (m w b) := by rw [hmc w b, hb w]
      _ = w := hjabs w b
  have himt : ∀ w, m w t = w := by
    intro w
    calc m w t = m w (j w t) := by rw [hjc w t, ht w]
      _ = w := hmabs w t
  have hxy'b : m x y' = b := by
    calc m x y' = m (m x x') y' := by rw [hxx']
      _ = m x (m x' y') := hma x x' y'
      _ = m x b := by rw [hx'y'_b]
      _ = m b x := hmc x b
      _ = b := hb x
  calc m y' y = j b (m y' y) := (hjb (m y' y)).symm
    _ = j (m x y') (m y' y) := by rw [hxy'b]
    _ = j (m y' x) (m y' y) := by rw [hmc x y']
    _ = m y' (j x y) := (hdist y' x y).symm
    _ = m y' t := by rw [hxy_t]
    _ = y' := himt y'
#print axioms lattices034_cert
theorem lattices035_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x (j y z) = j (m x y) (m x z)) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → ∀ x z y w, m x y = b → j x y = t → m z w = b → j z w = t → m (m x z) (j y w) = b ∧ j (m x z) (j y w) = t) := by
  intro α m j hmc hma hmabs hjc hja hjabs hdist b t hb ht x z y w hxy_b hxy_t hzw_b hzw_t
  have hrd : ∀ a b c, j a (m b c) = m (j a b) (j a c) := by
    intro a b c
    symm
    calc m (j a b) (j a c) = j (m (j a c) a) (m (j a c) b) := by { rw [hmc (j a b) (j a c)]; exact hdist (j a c) a b }
      _ = j a (m (j a c) b) := by rw [hmc (j a c) a, hmabs a c]
      _ = j a (j (m b a) (m b c)) := by rw [hmc (j a c) b, hdist b a c]
      _ = j (j a (m b a)) (m b c) := (hja a (m b a) (m b c)).symm
      _ = j (j a (m a b)) (m b c) := by rw [hmc b a]
      _ = j a (m b c) := by rw [hjabs a b]
  have hjb : ∀ w, j b w = w := by
    intro w
    calc j b w = j w b := hjc b w
      _ = j w (m w b) := by rw [hmc w b, hb w]
      _ = w := hjabs w b
  have hmt : ∀ w, m w t = w := by
    intro w
    calc m w t = m w (j w t) := by rw [hjc w t, ht w]
      _ = w := hmabs w t
  constructor
  · calc m (m x z) (j y w) = j (m (m x z) y) (m (m x z) w) := hdist (m x z) y w
      _ = j (m (m z x) y) (m (m x z) w) := by rw [hmc x z]
      _ = j (m z (m x y)) (m (m x z) w) := by rw [hma z x y]
      _ = j (m z b) (m (m x z) w) := by rw [hxy_b]
      _ = j b (m (m x z) w) := by rw [hmc z b, hb z]
      _ = m (m x z) w := hjb (m (m x z) w)
      _ = m x (m z w) := hma x z w
      _ = m x b := by rw [hzw_b]
      _ = m b x := hmc x b
      _ = b := hb x
  · calc j (m x z) (j y w) = j (j y w) (m x z) := hjc (m x z) (j y w)
      _ = m (j (j y w) x) (j (j y w) z) := hrd (j y w) x z
      _ = m (j x (j y w)) (j z (j y w)) := by rw [hjc (j y w) x, hjc (j y w) z]
      _ = m (j (j x y) w) (j (j z w) y) := by rw [← hja x y w, hjc y w, ← hja z w y]
      _ = m t t := by rw [hxy_t, ht w, hzw_t, ht y]
      _ = t := hmt t
#print axioms lattices035_cert
theorem lattices036_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → ∀ x y z, m x y = b → j x y = t → m x z = b → j x z = t → y = z)) := by
  intro h
  let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 1 then b else if b = 1 then a else 0
  let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 1 ∨ b = 1 then 1 else if a = 0 then b else if b = 0 then a else 1
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (0 : Fin 5) (1 : Fin 5) (by decide) (by decide)
  exact (by decide : (3 : Fin 5) ≠ 4) (hcall 2 3 4 (by decide) (by decide) (by decide) (by decide))
#print axioms lattices036_cert
theorem lattices037_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → ∀ x, ∃ y, m x y = b ∧ j x y = t)) := by
  intro h
  let m : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then a else b
  let j : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then b else a
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) 0 2 (by decide) (by decide)
  exact (by decide : ¬ (∃ y : Fin 3, m 1 y = 0 ∧ j 1 y = 2)) (hcall 1)
#print axioms lattices037_cert
theorem lattices038_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → (∀ x, ∃ y, m x y = b ∧ j x y = t) → ∀ x y z, m x (j y z) = j (m x y) (m x z))) := by
  intro h
  let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 1 then b else if b = 1 then a else 0
  let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 1 ∨ b = 1 then 1 else if a = 0 then b else if b = 0 then a else 1
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (0 : Fin 5) (1 : Fin 5) (by decide) (by decide) (by decide)
  exact (by decide : m 2 (j 3 4) ≠ j (m 2 3) (m 2 4)) (hcall 2 3 4)
#print axioms lattices038_cert
theorem lattices039_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x (j y z) = j (m x y) (m x z)) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → ∀ x y, m x y = b → j x y = t → x = b ∨ x = t)) := by
  intro h
  let m : Bool × Bool → Bool × Bool → Bool × Bool := fun p q : Bool × Bool => (p.1 && q.1, p.2 && q.2)
  let j : Bool × Bool → Bool × Bool → Bool × Bool := fun p q : Bool × Bool => (p.1 || q.1, p.2 || q.2)
  have hcall := h m j (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide) (false,false) (true,true) (by intro x; rcases x with ⟨a,b⟩; cases a <;> cases b <;> decide) (by intro x; rcases x with ⟨a,b⟩; cases a <;> cases b <;> decide)
  exact (by decide : ¬ ((((true, false) : Bool × Bool) = ((false, false) : Bool × Bool)) ∨ (((true, false) : Bool × Bool) = ((true, true) : Bool × Bool)))) (hcall (true,false) (false,true) (by decide) (by decide))
#print axioms lattices039_cert
theorem lattices040_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x (j y z) = j (m x y) (m x z)) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → ∀ x x' y y', m x x' = x → m x y = b → j x y = t → m x' y' = b → j x' y' = t → m y y' = y)) := by
  intro h
  let m : Bool × Bool → Bool × Bool → Bool × Bool := fun p q : Bool × Bool => (p.1 && q.1, p.2 && q.2)
  let j : Bool × Bool → Bool × Bool → Bool × Bool := fun p q : Bool × Bool => (p.1 || q.1, p.2 || q.2)
  have hcall := h m j (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide) (false,false) (true,true) (by intro x; rcases x with ⟨a,b⟩; cases a <;> cases b <;> decide) (by intro x; rcases x with ⟨a,b⟩; cases a <;> cases b <;> decide)
  exact (by decide : ¬ (m (true,true) (false,true) = (true,true))) (hcall (false,false) (true,false) (true,true) (false,true) (by decide) (by decide) (by decide) (by decide) (by decide))
#print axioms lattices040_cert
theorem lattices041_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x z = x → j x (m y z) = m (j x y) z) → ∀ a b c, j a c = a → m a (j b c) = j (m a b) c) := by
  intro α m j hmc hma hmabs hjc hja hjabs hmod a b c hac
  have hjca : j c a = a := by rw [hjc c a]; exact hac
  have hca : m c a = c := by
    calc m c a = m c (j c a) := by rw [hjca]
      _ = c := hmabs c a
  calc m a (j b c) = m a (j c b) := by rw [hjc b c]
    _ = m (j c b) a := hmc a (j c b)
    _ = j c (m b a) := (hmod c b a hca).symm
    _ = j (m b a) c := hjc c (m b a)
    _ = j (m a b) c := by rw [hmc b a]
#print axioms lattices041_cert
theorem lattices042_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x z = x → j x (m y z) = m (j x y) z) → ∀ x y z, j x z = z → m z (j x y) = j x (m z y)) := by
  intro α m j hmc hma hmabs hjc hja hjabs hmod x y z hjxz
  have hxz : m x z = x := by
    rw [← hjxz]
    exact hmabs x z
  calc m z (j x y) = m (j x y) z := hmc z (j x y)
    _ = j x (m y z) := (hmod x y z hxz).symm
    _ = j x (m z y) := by rw [hmc y z]
#print axioms lattices042_cert
theorem lattices043_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x z = x → j x (m y z) = m (j x y) z) → ∀ x y z, m x z = x → j x y = z → j x (m y z) = z) := by
  intro α m j hmc hma hmabs hjc hja hjabs hmod x y z hxz hjoin
  have hid : m z z = z := by
    calc m z z = m z (j z (m z z)) := by rw [hjabs z z]
      _ = z := hmabs z (m z z)
  rw [hmod x y z hxz, hjoin]
  exact hid
#print axioms lattices043_cert
theorem lattices044_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y z, m x z = x → j x (m y z) = m (j x y) z)) := by
  intro h
  let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 3 then (if b = 4 then 3 else 0) else if b = 3 then (if a = 4 then 3 else 0) else if a.val ≤ b.val then a else b
  let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 4 ∨ b = 4 then 4 else if a = 3 then (if b = 0 then 3 else 4) else if b = 3 then (if a = 0 then 3 else 4) else if a.val ≤ b.val then b else a
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : j 1 (m 3 2) ≠ m (j 1 3) 2) (hcall 1 3 2 (by decide))
#print axioms lattices044_cert
theorem lattices045_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x z = x → j x (m y z) = m (j x y) z) → ∀ x y z, m x z = z → j x (m y z) = m (j x y) z)) := by
  intro h
  let m : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then a else b
  let j : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then b else a
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : j 1 (m 1 0) ≠ m (j 1 1) 0) (hcall 1 1 0 (by decide))
#print axioms lattices045_cert
theorem lattices046_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x z = x → j x (m y z) = m (j x y) z) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → ∀ x, ∃ y, m x y = b ∧ j x y = t)) := by
  intro h
  let m : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then a else b
  let j : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then b else a
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) 0 2 (by decide) (by decide)
  exact (by decide : ¬ (∃ y : Fin 3, m 1 y = 0 ∧ j 1 y = 2)) (hcall 1)
#print axioms lattices046_cert
theorem lattices047_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x z = x → j x (m y z) = m (j x y) z) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → ∀ x y z, m x y = b → j x y = t → m x z = b → j x z = t → y = z)) := by
  intro h
  let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 1 then b else if b = 1 then a else 0
  let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 1 ∨ b = 1 then 1 else if a = 0 then b else if b = 0 then a else 1
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (0 : Fin 5) (1 : Fin 5) (by decide) (by decide)
  exact (by decide : (3 : Fin 5) ≠ 4) (hcall 2 3 4 (by decide) (by decide) (by decide) (by decide))
#print axioms lattices047_cert
theorem lattices048_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x z = x → j x (m y z) = m (j x y) z) → ∀ x y z, j x (m y z) = m (j x y) z)) := by
  intro h
  let m : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then a else b
  let j : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then b else a
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : j 1 (m 0 0) ≠ m (j 1 0) 0) (hcall 1 0 0)
#print axioms lattices048_cert
theorem lattices049_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y z, m x z = x → m y z = y → m (j x y) z = j x y) := by
  intro α m j hmc hma hmabs hjc hja hjabs x y z hxz hyz
  have jxz : j x z = z := by
    calc j x z = j (m x z) z := by rw [hxz]
      _ = j z (m x z) := hjc (m x z) z
      _ = j z (m z x) := by rw [hmc x z]
      _ = z := hjabs z x
  have jyz : j y z = z := by
    calc j y z = j (m y z) z := by rw [hyz]
      _ = j z (m y z) := hjc (m y z) z
      _ = j z (m z y) := by rw [hmc y z]
      _ = z := hjabs z y
  have jAz : j (j x y) z = z := by
    calc j (j x y) z = j x (j y z) := hja x y z
      _ = j x z := by rw [jyz]
      _ = z := jxz
  rw [← jAz]
  exact hmabs (j x y) z
#print axioms lattices049_cert
theorem lattices050_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x z = x → j x (m y z) = m (j x y) z) → ∀ x y z, m x z = x → m z (j x y) = z → j x (m y z) = z) := by
  intro α m j hmc hma hmabs hjc hja hjabs hmod x y z hxz hle
  calc j x (m y z) = m (j x y) z := hmod x y z hxz
    _ = m z (j x y) := hmc (j x y) z
    _ = z := hle
#print axioms lattices050_cert
theorem lattices051_cert : (∀ {α β : Type} (m j : α → α → α) (m' j' : β → β → β), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y, m' x y = m' y x) → (∀ x y z, m' (m' x y) z = m' x (m' y z)) → (∀ x y, m' x (j' x y) = x) → (∀ x y, j' x y = j' y x) → (∀ x y z, j' (j' x y) z = j' x (j' y z)) → (∀ x y, j' x (m' x y) = x) → ∀ (h : α → β), ((∀ x y : α, h (m x y) = m' (h x) (h y)) ∧ (∀ x y : α, h (j x y) = j' (h x) (h y))) → ∀ x y, m x y = x → m' (h x) (h y) = h x) := by
  intro α β m j m' j' hmc hma hmabs hjc hja hjabs hmc' hma' hmabs' hjc' hja' hjabs' h hhom x y hxy
  calc m' (h x) (h y) = h (m x y) := (hhom.1 x y).symm
    _ = h x := by rw [hxy]
#print axioms lattices051_cert
theorem lattices052_cert : (∀ {α β : Type} (m j : α → α → α) (m' j' : β → β → β), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y, m' x y = m' y x) → (∀ x y z, m' (m' x y) z = m' x (m' y z)) → (∀ x y, m' x (j' x y) = x) → (∀ x y, j' x y = j' y x) → (∀ x y z, j' (j' x y) z = j' x (j' y z)) → (∀ x y, j' x (m' x y) = x) → ∀ c : β, ((∀ x y : α, (fun _ : α => c) (m x y) = m' ((fun _ : α => c) x) ((fun _ : α => c) y)) ∧ (∀ x y : α, (fun _ : α => c) (j x y) = j' ((fun _ : α => c) x) ((fun _ : α => c) y)))) := by
  intro α β m j m' j' hmc hma hmabs hjc hja hjabs hmc' hma' hmabs' hjc' hja' hjabs' c
  have hidm : ∀ w : β, m' w w = w := by
    intro w
    calc m' w w = m' w (j' w (m' w w)) := by rw [hjabs' w w]
      _ = w := hmabs' w (m' w w)
  have hidj : ∀ w : β, j' w w = w := by
    intro w
    calc j' w w = j' w (m' w (j' w w)) := by rw [hmabs' w w]
      _ = w := hjabs' w (j' w w)
  constructor
  · intro x y
    change c = m' c c
    exact (hidm c).symm
  · intro x y
    change c = j' c c
    exact (hidj c).symm
#print axioms lattices052_cert
theorem lattices053_cert : (∀ {α β : Type} (m j : α → α → α) (m' j' : β → β → β), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y, m' x y = m' y x) → (∀ x y z, m' (m' x y) z = m' x (m' y z)) → (∀ x y, m' x (j' x y) = x) → (∀ x y, j' x y = j' y x) → (∀ x y z, j' (j' x y) z = j' x (j' y z)) → (∀ x y, j' x (m' x y) = x) → ∀ (h : α → β), ((∀ x y : α, h (m x y) = m' (h x) (h y)) ∧ (∀ x y : α, h (j x y) = j' (h x) (h y))) → Function.Injective h → ∀ x y, m' (h x) (h y) = h x → m x y = x) := by
  intro α β m j m' j' hmc hma hmabs hjc hja hjabs hmc' hma' hmabs' hjc' hja' hjabs' h hhom hinj x y hle
  apply hinj
  calc h (m x y) = m' (h x) (h y) := hhom.1 x y
    _ = h x := hle
#print axioms lattices053_cert
theorem lattices054_cert : (∀ {α β : Type} (m j : α → α → α) (m' j' : β → β → β), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y, m' x y = m' y x) → (∀ x y z, m' (m' x y) z = m' x (m' y z)) → (∀ x y, m' x (j' x y) = x) → (∀ x y, j' x y = j' y x) → (∀ x y z, j' (j' x y) z = j' x (j' y z)) → (∀ x y, j' x (m' x y) = x) → ∀ (h : α → β), ((∀ x y : α, h (m x y) = m' (h x) (h y)) ∧ (∀ x y : α, h (j x y) = j' (h x) (h y))) → ∀ (g : β → α), (∀ x, g (h x) = x) → (∀ y, h (g y) = y) → ((∀ x y : β, g (m' x y) = m (g x) (g y)) ∧ (∀ x y : β, g (j' x y) = j (g x) (g y)))) := by
  intro α β m j m' j' hmc hma hmabs hjc hja hjabs hmc' hma' hmabs' hjc' hja' hjabs' h hhom g hgL hgR
  have hinj : Function.Injective h := by
    intro a b hab
    calc a = g (h a) := (hgL a).symm
      _ = g (h b) := by rw [hab]
      _ = b := hgL b
  constructor
  · intro x y
    apply hinj
    calc h (g (m' x y)) = m' x y := hgR (m' x y)
      _ = m' (h (g x)) (h (g y)) := by rw [hgR x, hgR y]
      _ = h (m (g x) (g y)) := (hhom.1 (g x) (g y)).symm
  · intro x y
    apply hinj
    calc h (g (j' x y)) = j' x y := hgR (j' x y)
      _ = j' (h (g x)) (h (g y)) := by rw [hgR x, hgR y]
      _ = h (j (g x) (g y)) := (hhom.2 (g x) (g y)).symm
#print axioms lattices054_cert
theorem lattices055_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (f g : α → α), ((∀ x y : α, f (m x y) = m (f x) (f y)) ∧ (∀ x y : α, f (j x y) = j (f x) (f y))) → ((∀ x y : α, g (m x y) = m (g x) (g y)) ∧ (∀ x y : α, g (j x y) = j (g x) (g y))) → ((∀ x y : α, (fun x => f (g x)) (m x y) = m ((fun x => f (g x)) x) ((fun x => f (g x)) y)) ∧ (∀ x y : α, (fun x => f (g x)) (j x y) = j ((fun x => f (g x)) x) ((fun x => f (g x)) y)))) := by
  intro α m j hmc hma hmabs hjc hja hjabs f g hf hg
  constructor
  · intro x y
    change f (g (m x y)) = m (f (g x)) (f (g y))
    rw [hg.1 x y, hf.1 (g x) (g y)]
  · intro x y
    change f (g (j x y)) = j (f (g x)) (f (g y))
    rw [hg.2 x y, hf.2 (g x) (g y)]
#print axioms lattices055_cert
theorem lattices056_cert : (¬ (∀ {α β : Type} (m j : α → α → α) (m' j' : β → β → β), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y, m' x y = m' y x) → (∀ x y z, m' (m' x y) z = m' x (m' y z)) → (∀ x y, m' x (j' x y) = x) → (∀ x y, j' x y = j' y x) → (∀ x y z, j' (j' x y) z = j' x (j' y z)) → (∀ x y, j' x (m' x y) = x) → ∀ (h : α → β), (∀ x y, m x y = x → m' (h x) (h y) = h x) → ∀ x y, h (m x y) = m' (h x) (h y))) := by
  intro hclaim
  let h : Bool × Bool → Bool := fun p => p.1 || p.2
  have hcall := hclaim (fun p q : Bool × Bool => (p.1 && q.1, p.2 && q.2))
    (fun p q : Bool × Bool => (p.1 || q.1, p.2 || q.2))
    (fun a b : Bool => a && b) (fun a b : Bool => a || b) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) h (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide)
  exact (by decide : ¬ (h ((true,false).1 && (false,true).1, (true,false).2 && (false,true).2) = ((true || false) && (false || true)))) (hcall (true,false) (false,true))
#print axioms lattices056_cert
theorem lattices057_cert : (¬ (∀ {α β : Type} (m j : α → α → α) (m' j' : β → β → β), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y, m' x y = m' y x) → (∀ x y z, m' (m' x y) z = m' x (m' y z)) → (∀ x y, m' x (j' x y) = x) → (∀ x y, j' x y = j' y x) → (∀ x y z, j' (j' x y) z = j' x (j' y z)) → (∀ x y, j' x (m' x y) = x) → ∀ (h : α → β), (∀ x y, h (m x y) = m' (h x) (h y)) → (∀ y, ∃ x, h x = y) → ∀ x y, h (j x y) = j' (h x) (h y))) := by
  intro hclaim
  let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 1 then b else if b = 1 then a else 0
  let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 1 ∨ b = 1 then 1 else if a = 0 then b else if b = 0 then a else 1
  let m' : Bool → Bool → Bool := fun a b => a && b
  let j' : Bool → Bool → Bool := fun a b => a || b
  let h : Fin 5 → Bool := fun a : Fin 5 => if a = 1 ∨ a = 2 then true else false
  have hcall := hclaim m j m' j' (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) h (by decide) (by decide)
  exact (by decide : ¬ (h (j 3 4) = (h 3 || h 4))) (hcall 3 4)
#print axioms lattices057_cert
theorem lattices058_cert : (¬ (∀ {α β : Type} (m j : α → α → α) (m' j' : β → β → β), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y, m' x y = m' y x) → (∀ x y z, m' (m' x y) z = m' x (m' y z)) → (∀ x y, m' x (j' x y) = x) → (∀ x y, j' x y = j' y x) → (∀ x y z, j' (j' x y) z = j' x (j' y z)) → (∀ x y, j' x (m' x y) = x) → ∀ (h : α → β), ((∀ x y : α, h (m x y) = m' (h x) (h y)) ∧ (∀ x y : α, h (j x y) = j' (h x) (h y))) → ∀ x y, m' (h x) (h y) = h x → m x y = x)) := by
  intro hclaim
  let h : Bool → Bool := fun _ => false
  have hcall := hclaim (fun a b : Bool => a && b) (fun a b : Bool => a || b)
    (fun a b : Bool => a && b) (fun a b : Bool => a || b)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) h (by decide)
  exact (by decide : ¬ ((true && false) = true)) (hcall true false (by decide))
#print axioms lattices058_cert
theorem lattices059_cert : (¬ (∀ {α β : Type} (m j : α → α → α) (m' j' : β → β → β), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y, m' x y = m' y x) → (∀ x y z, m' (m' x y) z = m' x (m' y z)) → (∀ x y, m' x (j' x y) = x) → (∀ x y, j' x y = j' y x) → (∀ x y z, j' (j' x y) z = j' x (j' y z)) → (∀ x y, j' x (m' x y) = x) → ∀ (h : α → β), ((∀ x y : α, h (m x y) = m' (h x) (h y)) ∧ (∀ x y : α, h (j x y) = j' (h x) (h y))) → Function.Injective h ∨ ∃ c, ∀ x, h x = c)) := by
  intro hclaim
  let m : Bool × Bool → Bool × Bool → Bool × Bool := fun p q => (p.1 && q.1, p.2 && q.2)
  let j : Bool × Bool → Bool × Bool → Bool × Bool := fun p q => (p.1 || q.1, p.2 || q.2)
  let m' : Bool → Bool → Bool := fun a b => a && b
  let j' : Bool → Bool → Bool := fun a b => a || b
  let h : Bool × Bool → Bool := fun p => p.1
  have hcall := hclaim m j m' j' (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) h (by constructor <;> (intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases b <;> cases c <;> cases d <;> decide))
  rcases hcall with hinj | ⟨c, hc⟩
  · have heq : h (true,false) = h (true,true) := by decide
    exact (by decide : ((true,false) : Bool × Bool) ≠ (true,true)) (hinj heq)
  · have h1 := hc (false,false)
    have h2 := hc (true,false)
    exact (by decide : ¬ (h (false,false) = h (true,false))) (h1.trans h2.symm)
#print axioms lattices059_cert
theorem lattices060_cert : (¬ (∀ {α β : Type} (m j : α → α → α) (m' j' : β → β → β), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y, m' x y = m' y x) → (∀ x y z, m' (m' x y) z = m' x (m' y z)) → (∀ x y, m' x (j' x y) = x) → (∀ x y, j' x y = j' y x) → (∀ x y z, j' (j' x y) z = j' x (j' y z)) → (∀ x y, j' x (m' x y) = x) → ∀ (b t : α) (b' t' : β), (∀ x, m b x = b) → (∀ x, j t x = t) → (∀ x, m' b' x = b') → (∀ x, j' t' x = t') → ∀ (h : α → β), ((∀ x y : α, h (m x y) = m' (h x) (h y)) ∧ (∀ x y : α, h (j x y) = j' (h x) (h y))) → h b = b')) := by
  intro hclaim
  let h : Bool → Bool := fun _ => true
  have hcall := hclaim (fun a b : Bool => a && b) (fun a b : Bool => a || b)
    (fun a b : Bool => a && b) (fun a b : Bool => a || b)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) false true false true (by decide) (by decide) (by decide) (by decide) h (by decide)
  exact (by decide : ¬ (h false = false)) hcall
#print axioms lattices060_cert
theorem lattices061_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, m (m x y) (j x y) = m x y) := by
  intro α m j hmc hma hmabs hjc hja hjabs x y
  calc m (m x y) (j x y) = m (m y x) (j x y) := by rw [hmc x y]
    _ = m y (m x (j x y)) := hma y x (j x y)
    _ = m y x := by rw [hmabs x y]
    _ = m x y := hmc y x
#print axioms lattices061_cert
theorem lattices062_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, j (m x y) (j x y) = j x y) := by
  intro α m j hmc hma hmabs hjc hja hjabs x y
  calc j (m x y) (j x y) = j (j (m x y) x) y := (hja (m x y) x y).symm
    _ = j x y := by rw [hjc (m x y) x, hjabs x y]
#print axioms lattices062_cert
theorem lattices063_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, m (m x y) x = m x y ∧ m (m x y) y = m x y ∧ (∀ z, m z x = z → m z y = z → m z (m x y) = z)) := by
  intro α m j hmc hma hmabs hjc hja hjabs x y
  have hid : ∀ w, m w w = w := by
    intro w
    calc m w w = m w (j w (m w w)) := by rw [hjabs w w]
      _ = w := hmabs w (m w w)
  constructor
  · calc m (m x y) x = m (m y x) x := by rw [hmc x y]
      _ = m y (m x x) := hma y x x
      _ = m y x := by rw [hid x]
      _ = m x y := hmc y x
  · constructor
    · calc m (m x y) y = m x (m y y) := hma x y y
        _ = m x y := by rw [hid y]
    · intro z hzx hzy
      calc m z (m x y) = m (m z x) y := (hma z x y).symm
        _ = m z y := by rw [hzx]
        _ = z := hzy
#print axioms lattices063_cert
theorem lattices064_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y, j (j x y) x = j x y ∧ j (j x y) y = j x y ∧ (∀ z, j x z = z → j y z = z → j (j x y) z = z)) := by
  intro α m j hmc hma hmabs hjc hja hjabs x y
  have hid : ∀ w, j w w = w := by
    intro w
    calc j w w = j w (m w (j w w)) := by rw [hmabs w w]
      _ = w := hjabs w (j w w)
  constructor
  · calc j (j x y) x = j (j y x) x := by rw [hjc x y]
      _ = j y (j x x) := hja y x x
      _ = j y x := by rw [hid x]
      _ = j x y := hjc y x
  · constructor
    · calc j (j x y) y = j x (j y y) := hja x y y
        _ = j x y := by rw [hid y]
    · intro z hzx hzy
      calc j (j x y) z = j x (j y z) := hja x y z
        _ = j x z := by rw [hzy]
        _ = z := hzx
#print axioms lattices064_cert
theorem lattices065_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y z, j (m x y) (m x (j y z)) = m x (j y z)) := by
  intro α m j hmc hma hmabs hjc hja hjabs x y z
  have hid : ∀ w, m w w = w := by
    intro w
    calc m w w = m w (j w (m w w)) := by rw [hjabs w w]
      _ = w := hmabs w (m w w)
  have hWA : m (j y z) (m x y) = m x y := by
    calc m (j y z) (m x y) = m (m x y) (j y z) := hmc (j y z) (m x y)
      _ = m x (m y (j y z)) := hma x y (j y z)
      _ = m x y := by rw [hmabs y z]
  have hBA : m (m x (j y z)) (m x y) = m x y := by
    calc m (m x (j y z)) (m x y) = m x (m (j y z) (m x y)) := hma x (j y z) (m x y)
      _ = m x (m x y) := by rw [hWA]
      _ = m (m x x) y := (hma x x y).symm
      _ = m x y := by rw [hid x]
  rw [← hBA, hjc (m (m x (j y z)) (m x y)) (m x (j y z)), hjabs (m x (j y z)) (m x y)]
#print axioms lattices065_cert
theorem lattices066_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y z, m x y = m x z → y = z)) := by
  intro h
  let m : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then a else b
  let j : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then b else a
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : (1 : Fin 3) ≠ 2) (hcall 0 1 2 (by decide))
#print axioms lattices066_cert
theorem lattices067_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y z, j x y = j x z → y = z)) := by
  intro h
  let m : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then a else b
  let j : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then b else a
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : (0 : Fin 3) ≠ 1) (hcall 2 0 1 (by decide))
#print axioms lattices067_cert
theorem lattices068_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y z, m (j x y) (j y z) = j y (m x z))) := by
  intro h
  let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 1 then b else if b = 1 then a else 0
  let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 1 ∨ b = 1 then 1 else if a = 0 then b else if b = 0 then a else 1
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : m (j 2 3) (j 3 4) ≠ j 3 (m 2 4)) (hcall 2 3 4)
#print axioms lattices068_cert
theorem lattices069_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y z, m x (j y z) = j (m x y) (m x z)) → ∀ x y, m x y = x ∨ m x y = y)) := by
  intro h
  let m : Bool × Bool → Bool × Bool → Bool × Bool := fun p q : Bool × Bool => (p.1 && q.1, p.2 && q.2)
  let j : Bool × Bool → Bool × Bool → Bool × Bool := fun p q : Bool × Bool => (p.1 || q.1, p.2 || q.2)
  have hcall := h m j (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide) (by intro x y; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; cases a <;> cases c <;> cases b <;> cases d <;> decide) (by intro x y z; rcases x with ⟨a,b⟩; rcases y with ⟨c,d⟩; rcases z with ⟨e,f⟩; cases a <;> cases c <;> cases e <;> cases b <;> cases d <;> cases f <;> decide)
  exact (by decide : ¬ (m (true,false) (false,true) = (true,false) ∨ m (true,false) (false,true) = (false,true))) (hcall (true,false) (false,true))
#print axioms lattices069_cert
theorem lattices070_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ x y z, m x y = m y z → j x y = j y z → x = z)) := by
  intro h
  let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 1 then b else if b = 1 then a else 0
  let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 1 ∨ b = 1 then 1 else if a = 0 then b else if b = 0 then a else 1
  have hcall := h m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  exact (by decide : (3 : Fin 5) ≠ 4) (hcall 3 2 4 (by decide) (by decide))
#print axioms lattices070_cert
theorem lattices071_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ a : α, ((∃ x : α, (fun x => m a x = a) x) ∧ (∀ x y : α, (fun x => m a x = a) x → (fun x => m a x = a) y → (fun x => m a x = a) (m x y)) ∧ (∀ x y : α, (fun x => m a x = a) x → (fun x => m a x = a) (j x y)))) := by
  intro α m j hmc hma hmabs hjc hja hjabs a
  have hid : ∀ w, m w w = w := by
    intro w
    calc m w w = m w (j w (m w w)) := by rw [hjabs w w]
      _ = w := hmabs w (m w w)
  constructor
  · exact ⟨a, hid a⟩
  · constructor
    · intro x y hx hy
      calc m a (m x y) = m (m a x) y := (hma a x y).symm
        _ = m a y := by rw [hx]
        _ = a := hy
    · intro x y hx
      calc m a (j x y) = m (m a x) (j x y) := by rw [hx]
        _ = m a (m x (j x y)) := hma a x (j x y)
        _ = m a x := by rw [hmabs x y]
        _ = a := hx
#print axioms lattices071_cert
theorem lattices072_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ a : α, ((∃ x : α, (fun x => j a x = a) x) ∧ (∀ x y : α, (fun x => j a x = a) x → (fun x => j a x = a) y → (fun x => j a x = a) (j x y)) ∧ (∀ x y : α, (fun x => j a x = a) x → (fun x => j a x = a) (m x y)))) := by
  intro α m j hmc hma hmabs hjc hja hjabs a
  have hid : ∀ w, j w w = w := by
    intro w
    calc j w w = j w (m w (j w w)) := by rw [hmabs w w]
      _ = w := hjabs w (j w w)
  constructor
  · exact ⟨a, hid a⟩
  · constructor
    · intro x y hx hy
      calc j a (j x y) = j (j a x) y := (hja a x y).symm
        _ = j a y := by rw [hx]
        _ = a := hy
    · intro x y hx
      calc j a (m x y) = j (j a x) (m x y) := by rw [hx]
        _ = j a (j x (m x y)) := hja a x (m x y)
        _ = j a x := by rw [hjabs x y]
        _ = a := hx
#print axioms lattices072_cert
theorem lattices073_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (F G : α → Prop), ((∃ x : α, F x) ∧ (∀ x y : α, F x → F y → F (m x y)) ∧ (∀ x y : α, F x → F (j x y))) → ((∃ x : α, G x) ∧ (∀ x y : α, G x → G y → G (m x y)) ∧ (∀ x y : α, G x → G (j x y))) → ((∃ x : α, (fun x => F x ∧ G x) x) ∧ (∀ x y : α, (fun x => F x ∧ G x) x → (fun x => F x ∧ G x) y → (fun x => F x ∧ G x) (m x y)) ∧ (∀ x y : α, (fun x => F x ∧ G x) x → (fun x => F x ∧ G x) (j x y)))) := by
  intro α m j hmc hma hmabs hjc hja hjabs F G hF hG
  rcases hF with ⟨⟨xF, hxF⟩, hFm, hFu⟩
  rcases hG with ⟨⟨xG, hxG⟩, hGm, hGu⟩
  constructor
  · refine ⟨j xF xG, hFu xF xG hxF, ?_⟩
    rw [hjc xF xG]
    exact hGu xG xF hxG
  · constructor
    · intro x y hx hy
      exact ⟨hFm x y hx.1 hy.1, hGm x y hx.2 hy.2⟩
    · intro x y hx
      exact ⟨hFu x y hx.1, hGu x y hx.2⟩
#print axioms lattices073_cert
theorem lattices074_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ a b x : α, (m a x = a ∧ m b x = b) ↔ m (j a b) x = j a b) := by
  intro α m j hmc hma hmabs hjc hja hjabs a b x
  constructor
  · intro h
    rcases h with ⟨ha, hb⟩
    have jax : j a x = x := by
      calc j a x = j (m a x) x := by rw [ha]
        _ = j x (m a x) := hjc (m a x) x
        _ = j x (m x a) := by rw [hmc a x]
        _ = x := hjabs x a
    have jbx : j b x = x := by
      calc j b x = j (m b x) x := by rw [hb]
        _ = j x (m b x) := hjc (m b x) x
        _ = j x (m x b) := by rw [hmc b x]
        _ = x := hjabs x b
    have jAx : j (j a b) x = x := by
      calc j (j a b) x = j a (j b x) := hja a b x
        _ = j a x := by rw [jbx]
        _ = x := jax
    rw [← jAx]
    exact hmabs (j a b) x
  · intro h
    constructor
    · calc m a x = m (m a (j a b)) x := by rw [hmabs a b]
        _ = m a (m (j a b) x) := hma a (j a b) x
        _ = m a (j a b) := by rw [h]
        _ = a := hmabs a b
    · calc m b x = m (m b (j a b)) x := by rw [hjc a b, hmabs b a]
        _ = m b (m (j a b) x) := hma b (j a b) x
        _ = m b (j a b) := by rw [h]
        _ = b := by rw [hjc a b, hmabs b a]
#print axioms lattices074_cert
theorem lattices075_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ a b x : α, (j a x = a ∧ j b x = b) ↔ j (m a b) x = m a b) := by
  intro α m j hmc hma hmabs hjc hja hjabs a b x
  constructor
  · intro h
    rcases h with ⟨ha, hb⟩
    have max : m a x = x := by
      calc m a x = m (j a x) x := by rw [ha]
        _ = x := by rw [hmc (j a x) x, hjc a x, hmabs x a]
    have mbx : m b x = x := by
      calc m b x = m (j b x) x := by rw [hb]
        _ = x := by rw [hmc (j b x) x, hjc b x, hmabs x b]
    have hAx : m (m a b) x = x := by
      calc m (m a b) x = m a (m b x) := hma a b x
        _ = m a x := by rw [mbx]
        _ = x := max
    rw [← hAx]
    exact hjabs (m a b) x
  · intro h
    constructor
    · calc j a x = j (j a (m a b)) x := by rw [hjabs a b]
        _ = j a (j (m a b) x) := hja a (m a b) x
        _ = j a (m a b) := by rw [h]
        _ = a := hjabs a b
    · calc j b x = j (j b (m a b)) x := by rw [hmc a b, hjabs b a]
        _ = j b (j (m a b) x) := hja b (m a b) x
        _ = j b (m a b) := by rw [h]
        _ = b := by rw [hmc a b, hjabs b a]
#print axioms lattices075_cert
theorem lattices076_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (F G : α → Prop), ((∃ x : α, F x) ∧ (∀ x y : α, F x → F y → F (m x y)) ∧ (∀ x y : α, F x → F (j x y))) → ((∃ x : α, G x) ∧ (∀ x y : α, G x → G y → G (m x y)) ∧ (∀ x y : α, G x → G (j x y))) → ((∃ x : α, (fun x => F x ∨ G x) x) ∧ (∀ x y : α, (fun x => F x ∨ G x) x → (fun x => F x ∨ G x) y → (fun x => F x ∨ G x) (m x y)) ∧ (∀ x y : α, (fun x => F x ∨ G x) x → (fun x => F x ∨ G x) (j x y))))) := by
  intro hclaim
  let m : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 3 then b else if b = 3 then a else 0
  let j : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 3 ∨ b = 3 then 3 else if a = 0 then b else if b = 0 then a else 3
  let F : Fin 4 → Prop := fun x => m 1 x = 1
  let G : Fin 4 → Prop := fun x => m 2 x = 2
  have hF : ((∃ x : Fin 4, F x) ∧ (∀ x y : Fin 4, F x → F y → F (m x y)) ∧ (∀ x y : Fin 4, F x → F (j x y))) := by decide
  have hG : ((∃ x : Fin 4, G x) ∧ (∀ x y : Fin 4, G x → G y → G (m x y)) ∧ (∀ x y : Fin 4, G x → G (j x y))) := by decide
  have hcall := hclaim m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) F G hF hG
  rcases hcall with ⟨_, hmeet, _⟩
  have hx : (fun x => F x ∨ G x) 1 := by decide
  have hy : (fun x => F x ∨ G x) 2 := by decide
  exact (by decide : ¬ ((fun x => F x ∨ G x) (m 1 2))) (hmeet 1 2 hx hy)
#print axioms lattices076_cert
theorem lattices077_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (I J : α → Prop), ((∃ x : α, I x) ∧ (∀ x y : α, I x → I y → I (j x y)) ∧ (∀ x y : α, I x → I (m x y))) → ((∃ x : α, J x) ∧ (∀ x y : α, J x → J y → J (j x y)) ∧ (∀ x y : α, J x → J (m x y))) → ((∃ x : α, (fun x => I x ∨ J x) x) ∧ (∀ x y : α, (fun x => I x ∨ J x) x → (fun x => I x ∨ J x) y → (fun x => I x ∨ J x) (j x y)) ∧ (∀ x y : α, (fun x => I x ∨ J x) x → (fun x => I x ∨ J x) (m x y))))) := by
  intro hclaim
  let m : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 3 then b else if b = 3 then a else 0
  let j : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 3 ∨ b = 3 then 3 else if a = 0 then b else if b = 0 then a else 3
  let I : Fin 4 → Prop := fun x => j 1 x = 1
  let J : Fin 4 → Prop := fun x => j 2 x = 2
  have hI : ((∃ x : Fin 4, I x) ∧ (∀ x y : Fin 4, I x → I y → I (j x y)) ∧ (∀ x y : Fin 4, I x → I (m x y))) := by decide
  have hJ : ((∃ x : Fin 4, J x) ∧ (∀ x y : Fin 4, J x → J y → J (j x y)) ∧ (∀ x y : Fin 4, J x → J (m x y))) := by decide
  have hcall := hclaim m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) I J hI hJ
  rcases hcall with ⟨_, hjoin, _⟩
  have hx : (fun x => I x ∨ J x) 1 := by decide
  have hy : (fun x => I x ∨ J x) 2 := by decide
  exact (by decide : ¬ ((fun x => I x ∨ J x) (j 1 2))) (hjoin 1 2 hx hy)
#print axioms lattices077_cert
theorem lattices078_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (F : α → Prop), ((∃ x : α, F x) ∧ (∀ x y : α, F x → F y → F (m x y)) ∧ (∀ x y : α, F x → F (j x y))) → ((∃ x : α, (fun x => ¬ F x) x) ∧ (∀ x y : α, (fun x => ¬ F x) x → (fun x => ¬ F x) y → (fun x => ¬ F x) (m x y)) ∧ (∀ x y : α, (fun x => ¬ F x) x → (fun x => ¬ F x) (j x y))))) := by
  intro hclaim
  let m : Bool → Bool → Bool := fun a b => a && b
  let j : Bool → Bool → Bool := fun a b => a || b
  let F : Bool → Prop := fun x => m true x = true
  have hF : ((∃ x : Bool, F x) ∧ (∀ x y : Bool, F x → F y → F (m x y)) ∧ (∀ x y : Bool, F x → F (j x y))) := by decide
  have hcall := hclaim m j
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) F hF
  rcases hcall with ⟨_, hmeet, hup⟩
  have hx : (fun x : Bool => ¬ F x) false := by decide
  exact (by decide : ¬ ((fun x : Bool => ¬ F x) (j false true))) (hup false true hx)
#print axioms lattices078_cert
theorem lattices079_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ a : α, ∃ b : α, ∀ x : α, (m a x = a) ↔ (j b x = b))) := by
  intro hclaim
  let m : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 3 then b else if b = 3 then a else 0
  let j : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 3 ∨ b = 3 then 3 else if a = 0 then b else if b = 0 then a else 3
  have hcall := hclaim m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) 1
  exact (by decide : ¬ (∃ b : Fin 4, ∀ x : Fin 4, (m 1 x = 1) ↔ (j b x = b))) hcall
#print axioms lattices079_cert
theorem lattices080_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ a b x : α, (m a x = a ∨ m b x = b) ↔ m (m a b) x = m a b)) := by
  intro hclaim
  let m : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 3 then b else if b = 3 then a else 0
  let j : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 3 ∨ b = 3 then 3 else if a = 0 then b else if b = 0 then a else 3
  have hcall := hclaim m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) 1 2 0
  exact (by decide : ¬ ((m 1 0 = 1 ∨ m 2 0 = 2) ↔ m (m 1 2) 0 = m 1 2)) hcall
#print axioms lattices080_cert
theorem lattices081_cert : (let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 1 then b else if b = 1 then a else 0; let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 1 ∨ b = 1 then 1 else if a = 0 then b else if b = 0 then a else 1; ((∀ x y, m x y = m y x) ∧ (∀ x y z, m (m x y) z = m x (m y z)) ∧ (∀ x y, m x (j x y) = x) ∧ (∀ x y, j x y = j y x) ∧ (∀ x y z, j (j x y) z = j x (j y z)) ∧ (∀ x y, j x (m x y) = x)) ∧ (∀ x y z, m x z = x → j x (m y z) = m (j x y) z) ∧ ¬ (∀ x y z, m x (j y z) = j (m x y) (m x z))) := by decide
#print axioms lattices081_cert
theorem lattices082_cert : (let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 3 then (if b = 4 then 3 else 0) else if b = 3 then (if a = 4 then 3 else 0) else if a.val ≤ b.val then a else b; let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 4 ∨ b = 4 then 4 else if a = 3 then (if b = 0 then 3 else 4) else if b = 3 then (if a = 0 then 3 else 4) else if a.val ≤ b.val then b else a; ((∀ x y, m x y = m y x) ∧ (∀ x y z, m (m x y) z = m x (m y z)) ∧ (∀ x y, m x (j x y) = x) ∧ (∀ x y, j x y = j y x) ∧ (∀ x y z, j (j x y) z = j x (j y z)) ∧ (∀ x y, j x (m x y) = x)) ∧ ¬ (∀ x y z, m x z = x → j x (m y z) = m (j x y) z)) := by decide
#print axioms lattices082_cert
theorem lattices083_cert : (let m : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 3 then b else if b = 3 then a else 0; let j : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 3 ∨ b = 3 then 3 else if a = 0 then b else if b = 0 then a else 3; ((∀ x y, m x y = m y x) ∧ (∀ x y z, m (m x y) z = m x (m y z)) ∧ (∀ x y, m x (j x y) = x) ∧ (∀ x y, j x y = j y x) ∧ (∀ x y z, j (j x y) z = j x (j y z)) ∧ (∀ x y, j x (m x y) = x)) ∧ (∀ x y z, m x (j y z) = j (m x y) (m x z)) ∧ (∀ x : Fin 4, ∃ y : Fin 4, m x y = 0 ∧ j x y = 3)) := by decide
#print axioms lattices083_cert
theorem lattices084_cert : (let m : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then a else b; let j : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then b else a; ((∀ x y, m x y = m y x) ∧ (∀ x y z, m (m x y) z = m x (m y z)) ∧ (∀ x y, m x (j x y) = x) ∧ (∀ x y, j x y = j y x) ∧ (∀ x y z, j (j x y) z = j x (j y z)) ∧ (∀ x y, j x (m x y) = x)) ∧ (∀ x y z, m x (j y z) = j (m x y) (m x z)) ∧ ¬ (∀ x : Fin 3, ∃ y : Fin 3, m x y = 0 ∧ j x y = 2)) := by decide
#print axioms lattices084_cert
theorem lattices085_cert : (let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 1 then b else if b = 1 then a else 0; let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 1 ∨ b = 1 then 1 else if a = 0 then b else if b = 0 then a else 1; ((∀ x y, m x y = m y x) ∧ (∀ x y z, m (m x y) z = m x (m y z)) ∧ (∀ x y, m x (j x y) = x) ∧ (∀ x y, j x y = j y x) ∧ (∀ x y z, j (j x y) z = j x (j y z)) ∧ (∀ x y, j x (m x y) = x)) ∧ (∀ x : Fin 5, ∃ y : Fin 5, m x y = 0 ∧ j x y = 1)) := by decide
#print axioms lattices085_cert
theorem lattices086_cert : (¬ (let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 3 then (if b = 4 then 3 else 0) else if b = 3 then (if a = 4 then 3 else 0) else if a.val ≤ b.val then a else b; let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 4 ∨ b = 4 then 4 else if a = 3 then (if b = 0 then 3 else 4) else if b = 3 then (if a = 0 then 3 else 4) else if a.val ≤ b.val then b else a; ((∀ x y, m x y = m y x) ∧ (∀ x y z, m (m x y) z = m x (m y z)) ∧ (∀ x y, m x (j x y) = x) ∧ (∀ x y, j x y = j y x) ∧ (∀ x y z, j (j x y) z = j x (j y z)) ∧ (∀ x y, j x (m x y) = x)) ∧ (∀ x y z, m x z = x → j x (m y z) = m (j x y) z))) := by decide
#print axioms lattices086_cert
theorem lattices087_cert : (¬ (let m : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then a else b; let j : Fin 3 → Fin 3 → Fin 3 := fun a b : Fin 3 => if a.val ≤ b.val then b else a; ((∀ x y, m x y = m y x) ∧ (∀ x y z, m (m x y) z = m x (m y z)) ∧ (∀ x y, m x (j x y) = x) ∧ (∀ x y, j x y = j y x) ∧ (∀ x y z, j (j x y) z = j x (j y z)) ∧ (∀ x y, j x (m x y) = x)) ∧ (∀ x : Fin 3, ∃ y : Fin 3, m x y = 0 ∧ j x y = 2))) := by decide
#print axioms lattices087_cert
theorem lattices088_cert : (¬ (let m : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 3 then b else if b = 3 then a else 0; let j : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 3 ∨ b = 3 then 3 else if a = 0 then b else if b = 0 then a else 3; ((∀ x y, m x y = m y x) ∧ (∀ x y z, m (m x y) z = m x (m y z)) ∧ (∀ x y, m x (j x y) = x) ∧ (∀ x y, j x y = j y x) ∧ (∀ x y z, j (j x y) z = j x (j y z)) ∧ (∀ x y, j x (m x y) = x)) ∧ (∀ x y : Fin 4, m x y = x ∨ m x y = y))) := by decide
#print axioms lattices088_cert
theorem lattices089_cert : (¬ (let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 1 then b else if b = 1 then a else 0; let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 1 ∨ b = 1 then 1 else if a = 0 then b else if b = 0 then a else 1; ((∀ x y, m x y = m y x) ∧ (∀ x y z, m (m x y) z = m x (m y z)) ∧ (∀ x y, m x (j x y) = x) ∧ (∀ x y, j x y = j y x) ∧ (∀ x y z, j (j x y) z = j x (j y z)) ∧ (∀ x y, j x (m x y) = x)) ∧ (∀ x y z : Fin 5, m x y = 0 → j x y = 1 → m x z = 0 → j x z = 1 → y = z))) := by decide
#print axioms lattices089_cert
theorem lattices090_cert : (¬ (let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 3 then (if b = 4 then 3 else 0) else if b = 3 then (if a = 4 then 3 else 0) else if a.val ≤ b.val then a else b; let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 4 ∨ b = 4 then 4 else if a = 3 then (if b = 0 then 3 else 4) else if b = 3 then (if a = 0 then 3 else 4) else if a.val ≤ b.val then b else a; ((∀ x y, m x y = m y x) ∧ (∀ x y z, m (m x y) z = m x (m y z)) ∧ (∀ x y, m x (j x y) = x) ∧ (∀ x y, j x y = j y x) ∧ (∀ x y z, j (j x y) z = j x (j y z)) ∧ (∀ x y, j x (m x y) = x)) ∧ (∀ x y z : Fin 5, m x y = 0 → j x y = 4 → m x z = 0 → j x z = 4 → y = z))) := by decide
#print axioms lattices090_cert
theorem lattices091_cert : (∀ {α β : Type} (m j : α → α → α) (m' j' : β → β → β), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y, m' x y = m' y x) → (∀ x y z, m' (m' x y) z = m' x (m' y z)) → (∀ x y, m' x (j' x y) = x) → (∀ x y, j' x y = j' y x) → (∀ x y z, j' (j' x y) z = j' x (j' y z)) → (∀ x y, j' x (m' x y) = x) → let mP : α × β → α × β → α × β := fun p q => (m p.1 q.1, m' p.2 q.2); let jP : α × β → α × β → α × β := fun p q => (j p.1 q.1, j' p.2 q.2); ((∀ x y, mP x y = mP y x) ∧ (∀ x y z, mP (mP x y) z = mP x (mP y z)) ∧ (∀ x y, mP x (jP x y) = x) ∧ (∀ x y, jP x y = jP y x) ∧ (∀ x y z, jP (jP x y) z = jP x (jP y z)) ∧ (∀ x y, jP x (mP x y) = x))) := by
  intro α β m j m' j' hmc hma hmabs hjc hja hjabs hmc' hma' hmabs' hjc' hja' hjabs'
  dsimp only
  constructor
  · intro p q; apply Prod.ext <;> simp [hmc, hmc']
  · constructor
    · intro p q r; apply Prod.ext <;> simp [hma, hma']
    · constructor
      · intro p q; apply Prod.ext <;> simp [hmabs, hmabs']
      · constructor
        · intro p q; apply Prod.ext <;> simp [hjc, hjc']
        · constructor
          · intro p q r; apply Prod.ext <;> simp [hja, hja']
          · intro p q; apply Prod.ext <;> simp [hjabs, hjabs']
#print axioms lattices091_cert
theorem lattices092_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (S T : α → Prop), (∀ x y, S x → S y → S (m x y)) → (∀ x y, S x → S y → S (j x y)) → (∀ x y, T x → T y → T (m x y)) → (∀ x y, T x → T y → T (j x y)) → (∀ x y, S x ∧ T x → S y ∧ T y → S (m x y) ∧ T (m x y)) ∧ (∀ x y, S x ∧ T x → S y ∧ T y → S (j x y) ∧ T (j x y))) := by
  intro α m j hmc hma hmabs hjc hja hjabs S T hSm hSj hTm hTj
  constructor
  · intro x y hx hy
    exact ⟨hSm x y hx.1 hy.1, hTm x y hx.2 hy.2⟩
  · intro x y hx hy
    exact ⟨hSj x y hx.1 hy.1, hTj x y hx.2 hy.2⟩
#print axioms lattices092_cert
theorem lattices093_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → let mP : α × α → α × α → α × α := fun p q => (m p.1 q.1, m p.2 q.2); let jP : α × α → α × α → α × α := fun p q => (j p.1 q.1, j p.2 q.2); let d : α → α × α := fun x => (x, x); (∀ x y, d (m x y) = mP (d x) (d y)) ∧ (∀ x y, d (j x y) = jP (d x) (d y)) ∧ Function.Injective d) := by
  intro α m j hmc hma hmabs hjc hja hjabs
  dsimp only
  constructor
  · intro x y; rfl
  · constructor
    · intro x y; rfl
    · intro a b h; exact congrArg Prod.fst h
#print axioms lattices093_cert
theorem lattices094_cert : (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (S : α → Prop) (hSm : ∀ x y, S x → S y → S (m x y)) (hSj : ∀ x y, S x → S y → S (j x y)), let mS : {x // S x} → {x // S x} → {x // S x} := fun p q => ⟨m p.1 q.1, hSm p.1 q.1 p.2 q.2⟩; let jS : {x // S x} → {x // S x} → {x // S x} := fun p q => ⟨j p.1 q.1, hSj p.1 q.1 p.2 q.2⟩; ((∀ x y, mS x y = mS y x) ∧ (∀ x y z, mS (mS x y) z = mS x (mS y z)) ∧ (∀ x y, mS x (jS x y) = x) ∧ (∀ x y, jS x y = jS y x) ∧ (∀ x y z, jS (jS x y) z = jS x (jS y z)) ∧ (∀ x y, jS x (mS x y) = x))) := by
  intro α m j hmc hma hmabs hjc hja hjabs S hSm hSj
  dsimp only
  constructor
  · intro p q; apply Subtype.ext; exact hmc p.1 q.1
  · constructor
    · intro p q r; apply Subtype.ext; exact hma p.1 q.1 r.1
    · constructor
      · intro p q; apply Subtype.ext; exact hmabs p.1 q.1
      · constructor
        · intro p q; apply Subtype.ext; exact hjc p.1 q.1
        · constructor
          · intro p q r; apply Subtype.ext; exact hja p.1 q.1 r.1
          · intro p q; apply Subtype.ext; exact hjabs p.1 q.1
#print axioms lattices094_cert
theorem lattices095_cert : (∀ {α β : Type} (m j : α → α → α) (m' j' : β → β → β), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y, m' x y = m' y x) → (∀ x y z, m' (m' x y) z = m' x (m' y z)) → (∀ x y, m' x (j' x y) = x) → (∀ x y, j' x y = j' y x) → (∀ x y z, j' (j' x y) z = j' x (j' y z)) → (∀ x y, j' x (m' x y) = x) → ∀ (h : α → β), ((∀ x y : α, h (m x y) = m' (h x) (h y)) ∧ (∀ x y : α, h (j x y) = j' (h x) (h y))) → (∀ y z : β, (∃ x : α, h x = y) → (∃ x : α, h x = z) → ∃ u : α, h u = m' y z) ∧ (∀ y z : β, (∃ x : α, h x = y) → (∃ x : α, h x = z) → ∃ u : α, h u = j' y z)) := by
  intro α β m j m' j' hmc hma hmabs hjc hja hjabs hmc' hma' hmabs' hjc' hja' hjabs' h hhom
  constructor
  · rintro y z ⟨a, rfl⟩ ⟨b, rfl⟩
    exact ⟨m a b, hhom.1 a b⟩
  · rintro y z ⟨a, rfl⟩ ⟨b, rfl⟩
    exact ⟨j a b, hhom.2 a b⟩
#print axioms lattices095_cert
theorem lattices096_cert : (¬ (∀ {α β : Type} (m j : α → α → α) (m' j' : β → β → β), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y, m' x y = m' y x) → (∀ x y z, m' (m' x y) z = m' x (m' y z)) → (∀ x y, m' x (j' x y) = x) → (∀ x y, j' x y = j' y x) → (∀ x y z, j' (j' x y) z = j' x (j' y z)) → (∀ x y, j' x (m' x y) = x) → ∀ p q : α × β, (m p.1 q.1 = p.1 ∧ m' p.2 q.2 = p.2) ∨ (m p.1 q.1 = q.1 ∧ m' p.2 q.2 = q.2))) := by
  intro hclaim
  have hcall := hclaim (m := fun a b : Bool => a && b) (j := fun a b : Bool => a || b)
    (m' := fun a b : Bool => a && b) (j' := fun a b : Bool => a || b)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
    (true, false) (false, true)
  exact (by decide : ¬ (((true && false) = true ∧ (false && true) = false) ∨ ((true && false) = false ∧ (false && true) = true))) hcall
#print axioms lattices096_cert
theorem lattices097_cert : (¬ (∀ {α β : Type} (m j : α → α → α) (m' j' : β → β → β), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y, m' x y = m' y x) → (∀ x y z, m' (m' x y) z = m' x (m' y z)) → (∀ x y, m' x (j' x y) = x) → (∀ x y, j' x y = j' y x) → (∀ x y z, j' (j' x y) z = j' x (j' y z)) → (∀ x y, j' x (m' x y) = x) → ∀ (h : α → β), ((∀ x y : α, h (m x y) = m' (h x) (h y)) ∧ (∀ x y : α, h (j x y) = j' (h x) (h y))) → Function.Injective h → Function.Surjective h)) := by
  intro hclaim
  let h : Bool → Fin 3 := fun b => if b then 1 else 0
  have hcall := hclaim (m := fun a b : Bool => a && b) (j := fun a b : Bool => a || b)
    (m' := fun a b : Fin 3 => if a.val ≤ b.val then a else b) (j' := fun a b : Fin 3 => if a.val ≤ b.val then b else a)
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) h
    (by decide)
    (by intro a b hab; cases a <;> cases b <;> first | rfl | exact absurd hab (by decide : ¬ (h false = h true)) | exact absurd hab (by decide : ¬ (h true = h false)))
  rcases hcall 2 with ⟨x, hx⟩
  cases x
  · exact (by decide : ¬ (h false = 2)) hx
  · exact (by decide : ¬ (h true = 2)) hx
#print axioms lattices097_cert
theorem lattices098_cert : (¬ (∀ {α β : Type} (m j : α → α → α) (m' j' : β → β → β), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → (∀ x y, m' x y = m' y x) → (∀ x y z, m' (m' x y) z = m' x (m' y z)) → (∀ x y, m' x (j' x y) = x) → (∀ x y, j' x y = j' y x) → (∀ x y z, j' (j' x y) z = j' x (j' y z)) → (∀ x y, j' x (m' x y) = x) → ∀ (h : α → β), (∀ x y : α, m x y = x → m' (h x) (h y) = h x) → Function.Injective h → (∀ x y : α, h (m x y) = m' (h x) (h y)) ∧ (∀ x y : α, h (j x y) = j' (h x) (h y)))) := by
  intro hclaim
  let m : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 3 then b else if b = 3 then a else 0
  let j : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 3 ∨ b = 3 then 3 else if a = 0 then b else if b = 0 then a else 3
  let m' : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a.val ≤ b.val then a else b
  let j' : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a.val ≤ b.val then b else a
  let h : Fin 4 → Fin 4 := fun x => x
  have hcall := hclaim m j m' j' (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) h (by decide) (by intro a b hab; exact hab)
  exact (by decide : ¬ (h (m 1 2) = m' (h 1) (h 2))) (hcall.1 1 2)
#print axioms lattices098_cert
theorem lattices099_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (S : α → Prop), (∀ x y, S x → S y → S (m x y)) → (∀ x y, S x → S y → S (j x y)) → ∀ (b t : α), (∀ x, m b x = b) → (∀ x, j t x = t) → (∀ x, ∃ y, m x y = b ∧ j x y = t) → S b → S t → ∀ x, S x → ∃ y, S y ∧ m x y = b ∧ j x y = t)) := by
  intro hclaim
  let m : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 3 then b else if b = 3 then a else 0
  let j : Fin 4 → Fin 4 → Fin 4 := fun a b : Fin 4 => if a = b then a else if a = 3 ∨ b = 3 then 3 else if a = 0 then b else if b = 0 then a else 3
  let S : Fin 4 → Prop := fun x => x = 0 ∨ x = 1 ∨ x = 3
  have hcall := hclaim m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) S (by decide) (by decide) 0 3 (by decide) (by decide) (by decide) (by decide) (by decide) 1 (by decide)
  exact (by decide : ¬ (∃ y : Fin 4, S y ∧ m 1 y = 0 ∧ j 1 y = 3)) hcall
#print axioms lattices099_cert
theorem lattices100_cert : (¬ (∀ {α : Type} (m j : α → α → α), (∀ x y, m x y = m y x) → (∀ x y z, m (m x y) z = m x (m y z)) → (∀ x y, m x (j x y) = x) → (∀ x y, j x y = j y x) → (∀ x y z, j (j x y) z = j x (j y z)) → (∀ x y, j x (m x y) = x) → ∀ (S : α → Prop), (∀ x y, S x → S y → S (m x y)) → (∀ x y, S x → S y → S (j x y)) → ¬ ((∀ x y z, m x (j y z) = j (m x y) (m x z))) → ¬ (∀ x y z, S x → S y → S z → m x (j y z) = j (m x y) (m x z)))) := by
  intro hclaim
  let m : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 0 ∨ b = 0 then 0 else if a = 1 then b else if b = 1 then a else 0
  let j : Fin 5 → Fin 5 → Fin 5 := fun a b : Fin 5 => if a = b then a else if a = 1 ∨ b = 1 then 1 else if a = 0 then b else if b = 0 then a else 1
  let S : Fin 5 → Prop := fun x => x = 0 ∨ x = 1 ∨ x = 2
  have hSm : ∀ x y, S x → S y → S (m x y) := by decide
  have hSj : ∀ x y, S x → S y → S (j x y) := by decide
  have hnd : ¬ ((∀ x y z, m x (j y z) = j (m x y) (m x z))) := by decide
  have hSd : ∀ x y z, S x → S y → S z → m x (j y z) = j (m x y) (m x z) := by decide
  exact hclaim m j (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) S hSm hSj hnd hSd
#print axioms lattices100_cert
