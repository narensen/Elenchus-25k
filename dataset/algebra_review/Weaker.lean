theorem weaker : ∀ {α : Type} (op : α → α → α) (e x y z : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ a, op a e = a) → op y x = e → op x z = e → y = z := by
  intro α op e x y z hassoc hl hr hyx hxz
  calc
    y = op y e := (hr y).symm
    _ = op y (op x z) := by rw [hxz]
    _ = op (op y x) z := (hassoc y x z).symm
    _ = op e z := by rw [hyx]
    _ = z := hl z
#print axioms weaker
