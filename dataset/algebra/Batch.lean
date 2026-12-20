theorem algebra001_cert : (∀ {α : Type} (op : α → α → α) (a b c d : α), (∀ x y z, op (op x y) z = op x (op y z)) → op (op (op a b) c) d = op a (op b (op c d))) := by
  intro α op a b c d h
  rw [h (op a b) c d, h a b (op c d)]
#print axioms algebra001_cert

theorem algebra002_cert : (∀ {α : Type} (op : α → α → α) (a b : α), (∀ x y z, op (op x y) z = op x (op y z)) → (fun x => op (op a b) x) = (fun x => op a (op b x))) := by
  intro α op a b h
  funext x
  exact h a b x
#print axioms algebra002_cert

theorem algebra003_cert : (∀ {α : Type} (op : α → α → α) (a b : α), (∀ x y z, op (op x y) z = op x (op y z)) → (fun x => op a (op x b)) = (fun x => op (op a x) b)) := by
  intro α op a b h
  funext x
  exact (h a x b).symm
#print axioms algebra003_cert

theorem algebra004_cert : (∀ {α : Type} (op : α → α → α), (∀ x y z, op (op x y) z = op x (op y z)) → ∀ x y z, op z (op y x) = op (op z y) x) := by
  intro α op h x y z
  exact (h z y x).symm
#print axioms algebra004_cert

theorem algebra005_cert : (∀ {α : Type} (op : α → α → α) (e f : α), (∀ x, op e x = x) → (∀ x, op x f = x) → e = f) := by
  intro α op e f hl hr
  calc
    e = op e f := (hr e).symm
    _ = f := hl f
#print axioms algebra005_cert

theorem algebra006_cert : (∀ {α : Type} (op : α → α → α) (e x y : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → op y x = e → (∃ z, op z y = e) → op x y = e) := by
  intro α op e x y hassoc hl hyx hzy
  rcases hzy with ⟨z, hzy⟩
  calc
    op x y = op e (op x y) := (hl (op x y)).symm
    _ = op (op z y) (op x y) := by rw [hzy]
    _ = op z (op y (op x y)) := hassoc z y (op x y)
    _ = op z (op (op y x) y) := by rw [← hassoc y x y]
    _ = op z (op e y) := by rw [hyx]
    _ = op z y := by rw [hl y]
    _ = e := hzy
#print axioms algebra006_cert

theorem algebra007_cert : (∀ {α : Type} (op : α → α → α) (e x y z : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ a, op a e = a) → (op y x = e ∧ op x y = e) → (op z x = e ∧ op x z = e) → y = z) := by
  intro α op e x y z hassoc hl hr hy hz
  rcases hy with ⟨hyx, hxy⟩
  rcases hz with ⟨hzx, hxz⟩
  calc
    y = op y e := (hr y).symm
    _ = op y (op x z) := by rw [hxz]
    _ = op (op y x) z := (hassoc y x z).symm
    _ = op e z := by rw [hyx]
    _ = z := hl z
#print axioms algebra007_cert

theorem algebra008_cert : (∀ {α : Type} (op : α → α → α) (e x y xi yi : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ a, op a e = a) → (op xi x = e ∧ op x xi = e) → (op yi y = e ∧ op y yi = e) → (op (op yi xi) (op x y) = e ∧ op (op x y) (op yi xi) = e)) := by
  intro α op e x y xi yi hassoc hl hr hx hy
  rcases hx with ⟨hxiL, hxiR⟩
  rcases hy with ⟨hyiL, hyiR⟩
  constructor
  · calc
      op (op yi xi) (op x y) = op yi (op xi (op x y)) := hassoc yi xi (op x y)
      _ = op yi (op (op xi x) y) := by rw [← hassoc xi x y]
      _ = op yi (op e y) := by rw [hxiL]
      _ = op yi y := by rw [hl y]
      _ = e := hyiL
  · calc
      op (op x y) (op yi xi) = op x (op y (op yi xi)) := hassoc x y (op yi xi)
      _ = op x (op (op y yi) xi) := by rw [← hassoc y yi xi]
      _ = op x (op e xi) := by rw [hyiR]
      _ = op x xi := by rw [hl xi]
      _ = e := hxiR
#print axioms algebra008_cert

theorem algebra009_cert : (∀ {α : Type} (op : α → α → α) (e x y z : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → op y x = e → op x z = op x y → z = y) := by
  intro α op e x y z hassoc hl hyx hxy
  calc
    z = op e z := (hl z).symm
    _ = op (op y x) z := by rw [hyx]
    _ = op y (op x z) := hassoc y x z
    _ = op y (op x y) := by rw [hxy]
    _ = op (op y x) y := (hassoc y x y).symm
    _ = op e y := by rw [hyx]
    _ = y := hl y
#print axioms algebra009_cert

theorem algebra010_cert : (∀ {α : Type} (op : α → α → α) (e x y z : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op a e = a) → op x y = e → op z x = op y x → z = y) := by
  intro α op e x y z hassoc hr hxy hzyx
  calc
    z = op z e := (hr z).symm
    _ = op z (op x y) := by rw [hxy]
    _ = op (op z x) y := (hassoc z x y).symm
    _ = op (op y x) y := by rw [hzyx]
    _ = op y (op x y) := hassoc y x y
    _ = op y e := by rw [hxy]
    _ = y := hr y
#print axioms algebra010_cert

theorem algebra011_cert : (∀ {α : Type} (op : α → α → α) (e : α), (∀ x, op e x = x) → (∀ x y, op x y = op y x) → ∀ x, op x e = x) := by
  intro α op e hl hc x
  rw [hc x e, hl x]
#print axioms algebra011_cert

theorem algebra012_cert : (∀ {α : Type} (op : α → α → α), (∀ x y, op x y = op y x) → (∀ x y z, op x y = op x z → y = z) → ∀ x y z, op y x = op z x → y = z) := by
  intro α op hc hlc x y z h
  apply hlc x
  rw [hc x y, hc x z]
  exact h
#print axioms algebra012_cert

theorem algebra013_cert : (∀ {α : Type} (op : α → α → α) (a b : α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x y, op x y = op y x) → op a a = a → op b b = b → op (op a b) (op a b) = op a b) := by
  intro α op a b hassoc hcomm ha hb
  calc
    op (op a b) (op a b) = op a (op b (op a b)) := hassoc a b (op a b)
    _ = op a (op (op b a) b) := by rw [← hassoc b a b]
    _ = op a (op (op a b) b) := by rw [hcomm b a]
    _ = op a (op a (op b b)) := by rw [hassoc a b b]
    _ = op (op a a) (op b b) := (hassoc a a (op b b)).symm
    _ = op a b := by rw [ha, hb]
#print axioms algebra013_cert

theorem algebra014_cert : (∀ {α : Type} (op : α → α → α) (a b c d : α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x y, op x y = op y x) → op (op a b) (op c d) = op (op a c) (op b d)) := by
  intro α op a b c d hassoc hcomm
  calc
    op (op a b) (op c d) = op a (op b (op c d)) := hassoc a b (op c d)
    _ = op a (op (op b c) d) := by rw [← hassoc b c d]
    _ = op a (op (op c b) d) := by rw [hcomm b c]
    _ = op a (op c (op b d)) := by rw [hassoc c b d]
    _ = op (op a c) (op b d) := (hassoc a c (op b d)).symm
#print axioms algebra014_cert

theorem algebra015_cert : (∀ {α : Type} (op : α → α → α) (e : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ a, op a e = a) → (∀ a, op a a = e) → ∀ x y, op x y = op y x) := by
  intro α op e hassoc hl hr hself x y
  have hselfxy : op (op x y) (op x y) = e := hself (op x y)
  have hyxR : op (op x y) (op y x) = e := by
    calc
      op (op x y) (op y x) = op x (op y (op y x)) := hassoc x y (op y x)
      _ = op x (op (op y y) x) := by rw [← hassoc y y x]
      _ = op x (op e x) := by rw [hself y]
      _ = op x x := by rw [hl x]
      _ = e := hself x
  calc
    op x y = op (op x y) e := (hr (op x y)).symm
    _ = op (op x y) (op (op x y) (op y x)) := by rw [hyxR]
    _ = op (op (op x y) (op x y)) (op y x) := (hassoc (op x y) (op x y) (op y x)).symm
    _ = op e (op y x) := by rw [hselfxy]
    _ = op y x := hl (op y x)
#print axioms algebra015_cert

theorem algebra016_cert : (∀ {α : Type} (op : α → α → α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op x x = x) → (∀ x y z, op x y = op x z → y = z) → ∀ x y, op x y = y) := by
  intro α op hassoc hidem hlc x y
  have h : op x (op x y) = op x y := by
    calc
      op x (op x y) = op (op x x) y := (hassoc x x y).symm
      _ = op x y := by rw [hidem x]
  exact hlc x (op x y) y h
#print axioms algebra016_cert

theorem algebra017_cert : (∀ {α : Type} (op : α → α → α), ∀ x y, (fun z : α => z) (op x y) = op ((fun z : α => z) x) ((fun z : α => z) y)) := by
  intro α op x y
  rfl
#print axioms algebra017_cert

theorem algebra018_cert : (∀ {α β γ : Type} (opA : α → α → α) (opB : β → β → β) (opC : γ → γ → γ) (f : α → β) (g : β → γ), (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ x y, g (opB x y) = opC (g x) (g y)) → ∀ x y, (g ∘ f) (opA x y) = opC ((g ∘ f) x) ((g ∘ f) y)) := by
  intro α β γ opA opB opC f g hf hg x y
  dsimp [Function.comp]
  rw [hf x y, hg (f x) (f y)]
#print axioms algebra018_cert

theorem algebra019_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (c : β), opB c c = c → ∀ x y, (fun _ : α => c) (opA x y) = opB ((fun _ : α => c) x) ((fun _ : α => c) y)) := by
  intro α β opA opB c hc x y
  exact hc.symm
#print axioms algebra019_cert

theorem algebra020_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β) (e : α), (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ x, opA e x = x) → (∀ x, opA x e = x) → ∀ x, opB (f e) (f x) = f x ∧ opB (f x) (f e) = f x) := by
  intro α β opA opB f e hf hl hr x
  constructor
  · calc
      opB (f e) (f x) = f (opA e x) := (hf e x).symm
      _ = f x := by rw [hl x]
  · calc
      opB (f x) (f e) = f (opA x e) := (hf x e).symm
      _ = f x := by rw [hr x]
#print axioms algebra020_cert

theorem algebra021_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β) (e : α) (e' : β), (∀ x, opA e x = x) → (∀ x, opA x e = x) → (∀ y, opB e' y = y) → (∀ y, opB y e' = y) → (∀ x y, f (opA x y) = opB (f x) (f y)) → Function.Surjective f → f e = e') := by
  intro α β opA opB f e e' hle hre hle' hre' hf hsurj
  have hfe_left : ∀ y, opB (f e) y = y := by
    intro y
    rcases hsurj y with ⟨x, rfl⟩
    calc
      opB (f e) (f x) = f (opA e x) := (hf e x).symm
      _ = f x := by rw [hle x]
  calc
    f e = opB (f e) e' := (hre' (f e)).symm
    _ = e' := hfe_left e'
#print axioms algebra021_cert

theorem algebra022_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), (∀ x y z, opA (opA x y) z = opA x (opA y z)) → (∀ x y, f (opA x y) = opB (f x) (f y)) → Function.Surjective f → ∀ a b c, opB (opB a b) c = opB a (opB b c)) := by
  intro α β opA opB f hA hf hsurj a b c
  rcases hsurj a with ⟨x, rfl⟩
  rcases hsurj b with ⟨y, rfl⟩
  rcases hsurj c with ⟨z, rfl⟩
  rw [← hf x y, ← hf (opA x y) z, hA x y z, hf x (opA y z), hf y z]
#print axioms algebra022_cert

theorem algebra023_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), (∀ x y, opA x y = opA y x) → (∀ x y, f (opA x y) = opB (f x) (f y)) → Function.Surjective f → ∀ a b, opB a b = opB b a) := by
  intro α β opA opB f hcomm hf hsurj a b
  rcases hsurj a with ⟨x, rfl⟩
  rcases hsurj b with ⟨y, rfl⟩
  rw [← hf x y, ← hf y x, hcomm x y]
#print axioms algebra023_cert

theorem algebra024_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), Function.Injective f → (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ a b c, opB (opB a b) c = opB a (opB b c)) → ∀ x y z, opA (opA x y) z = opA x (opA y z)) := by
  intro α β opA opB f hinj hf hB x y z
  apply hinj
  calc
    f (opA (opA x y) z) = opB (f (opA x y)) (f z) := hf (opA x y) z
    _ = opB (opB (f x) (f y)) (f z) := by rw [hf x y]
    _ = opB (f x) (opB (f y) (f z)) := hB (f x) (f y) (f z)
    _ = opB (f x) (f (opA y z)) := by rw [hf y z]
    _ = f (opA x (opA y z)) := (hf x (opA y z)).symm
#print axioms algebra024_cert

theorem algebra025_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), Function.Injective f → (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ a b c, opB a b = opB a c → b = c) → ∀ x y z, opA x y = opA x z → y = z) := by
  intro α β opA opB f hinj hf hlc x y z hxy
  have h : opB (f x) (f y) = opB (f x) (f z) := by
    rw [← hf x y, ← hf x z, hxy]
  exact hinj (hlc (f x) (f y) (f z) h)
#print axioms algebra025_cert

theorem algebra026_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), Function.Injective f → (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ a b, opB a b = opB b a) → ∀ x y, opA x y = opA y x) := by
  intro α β opA opB f hinj hf hcomm x y
  apply hinj
  calc
    f (opA x y) = opB (f x) (f y) := hf x y
    _ = opB (f y) (f x) := hcomm (f x) (f y)
    _ = f (opA y x) := (hf y x).symm
#print axioms algebra026_cert

theorem algebra027_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β) (x : α), (∀ a b, f (opA a b) = opB (f a) (f b)) → opA x x = x → opB (f x) (f x) = f x) := by
  intro α β opA opB f x hf hidem
  calc
    opB (f x) (f x) = f (opA x x) := (hf x x).symm
    _ = f x := by rw [hidem]
#print axioms algebra027_cert

theorem algebra028_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β) (e : α) (e' : β) (x y : α), (∀ a b, f (opA a b) = opB (f a) (f b)) → f e = e' → opA y x = e → opA x y = e → opB (f y) (f x) = e' ∧ opB (f x) (f y) = e') := by
  intro α β opA opB f e e' x y hf hfe hyx hxy
  constructor
  · calc
      opB (f y) (f x) = f (opA y x) := (hf y x).symm
      _ = f e := by rw [hyx]
      _ = e' := hfe
  · calc
      opB (f x) (f y) = f (opA x y) := (hf x y).symm
      _ = f e := by rw [hxy]
      _ = e' := hfe
#print axioms algebra028_cert

theorem algebra029_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β) (e : α) (e' : β), (∀ a, opA e a = a) → (∀ a, opB e' a = a) → (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ a b c, opB a b = opB c b → a = c) → f e = e') := by
  intro α β opA opB f e e' hlA hlB hf hrc
  have hsquare : opB (f e) (f e) = f e := by
    calc
      opB (f e) (f e) = f (opA e e) := (hf e e).symm
      _ = f e := by rw [hlA e]
  have hmix : opB (f e) (f e) = opB e' (f e) := by
    rw [hsquare, hlB (f e)]
  exact hrc (f e) (f e) e' hmix
#print axioms algebra029_cert

theorem algebra030_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β) (g : β → α), (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ x, g (f x) = x) → (∀ y, f (g y) = y) → ∀ a b, g (opB a b) = opA (g a) (g b)) := by
  intro α β opA opB f g hf hgf hfg a b
  have hinj : Function.Injective f := by
    intro x y hxy
    calc
      x = g (f x) := (hgf x).symm
      _ = g (f y) := by rw [hxy]
      _ = y := hgf y
  apply hinj
  calc
    f (g (opB a b)) = opB a b := hfg (opB a b)
    _ = opB (f (g a)) (f (g b)) := by rw [hfg a, hfg b]
    _ = f (opA (g a) (g b)) := (hf (g a) (g b)).symm
#print axioms algebra030_cert

theorem algebra031_cert : (∀ {α β γ : Type} (opA : α → α → α) (opB : β → β → β) (opC : γ → γ → γ) (f : α → β) (g : β → γ), (∀ x y, f (opA x y) = opB (f y) (f x)) → (∀ x y, g (opB x y) = opC (g y) (g x)) → ∀ x y, (g ∘ f) (opA x y) = opC ((g ∘ f) x) ((g ∘ f) y)) := by
  intro α β γ opA opB opC f g hf hg x y
  dsimp [Function.comp]
  calc
    g (f (opA x y)) = g (opB (f y) (f x)) := by rw [hf x y]
    _ = opC (g (f x)) (g (f y)) := hg (f y) (f x)
    _ = opC (g (f x)) (g (f y)) := rfl
#print axioms algebra031_cert

theorem algebra032_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β) (x y : α), (∀ a b, f (opA a b) = opB (f a) (f b)) → opA x y = opA y x → opB (f x) (f y) = opB (f y) (f x)) := by
  intro α β opA opB f x y hf hxy
  calc
    opB (f x) (f y) = f (opA x y) := (hf x y).symm
    _ = f (opA y x) := by rw [hxy]
    _ = opB (f y) (f x) := hf y x
#print axioms algebra032_cert

theorem algebra033_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β) (e : α) (e' : β), (∀ x y, f (opA x y) = opB (f x) (f y)) → f e = e' → Function.Surjective f → (∀ x, ∃ y, opA y x = e) → ∀ a, ∃ b, opB b a = e') := by
  intro α β opA opB f e e' hf hfe hsurj hleft a
  rcases hsurj a with ⟨x, rfl⟩
  rcases hleft x with ⟨y, hy⟩
  refine ⟨f y, ?_⟩
  rw [← hf y x, hy, hfe]
#print axioms algebra033_cert

theorem algebra034_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β) (e : α) (e' : β), Function.Injective f → (∀ x y, f (opA x y) = opB (f x) (f y)) → f e = e' → (∀ y, opB e' y = y) → (∀ y, opB y e' = y) → (∀ x, opA e x = x) ∧ (∀ x, opA x e = x)) := by
  intro α β opA opB f e e' hinj hf hfe hle hre
  constructor
  · intro x
    apply hinj
    calc
      f (opA e x) = opB (f e) (f x) := hf e x
      _ = opB e' (f x) := by rw [hfe]
      _ = f x := hle (f x)
  · intro x
    apply hinj
    calc
      f (opA x e) = opB (f x) (f e) := hf x e
      _ = opB (f x) e' := by rw [hfe]
      _ = f x := hre (f x)
#print axioms algebra034_cert

theorem algebra035_cert : (∀ {α β : Type} (opB : β → β → β), (∀ x y z, opB (opB x y) z = opB x (opB y z)) → ∀ (f g h : α → β), (fun x => opB (opB (f x) (g x)) (h x)) = (fun x => opB (f x) (opB (g x) (h x)))) := by
  intro α β opB hassoc f g h
  funext x
  exact hassoc (f x) (g x) (h x)
#print axioms algebra035_cert

theorem algebra036_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β), (∀ x y z, opA (opA x y) z = opA x (opA y z)) → (∀ x y z, opB (opB x y) z = opB x (opB y z)) → ∀ x y z : α × β, (fun p q : α × β => (opA p.1 q.1, opB p.2 q.2)) ((fun p q : α × β => (opA p.1 q.1, opB p.2 q.2)) x y) z = (fun p q : α × β => (opA p.1 q.1, opB p.2 q.2)) x ((fun p q : α × β => (opA p.1 q.1, opB p.2 q.2)) y z)) := by
  intro α β opA opB hA hB x y z
  apply Prod.ext
  · exact hA x.1 y.1 z.1
  · exact hB x.2 y.2 z.2
#print axioms algebra036_cert

theorem algebra037_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), Function.Injective f → (∀ x y, f (opA x y) = opB (f x) (f y)) → ∀ x, opB (f x) (f x) = f x → opA x x = x) := by
  intro α β opA opB f hinj hf x hx
  apply hinj
  rw [hf x x]
  exact hx
#print axioms algebra037_cert

theorem algebra038_cert : (∀ {α : Type} (op : α → α → α) (e : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ x, ∃ y, op y x = e) → ∀ x, op x e = x) := by
  intro α op e hassoc hl hinv x
  rcases hinv x with ⟨y, hyx⟩
  rcases hinv y with ⟨z, hzy⟩
  have hxy : op x y = e := by
    calc
      op x y = op e (op x y) := (hl (op x y)).symm
      _ = op (op z y) (op x y) := by rw [hzy]
      _ = op z (op y (op x y)) := hassoc z y (op x y)
      _ = op z (op (op y x) y) := by rw [← hassoc y x y]
      _ = op z (op e y) := by rw [hyx]
      _ = op z y := by rw [hl y]
      _ = e := hzy
  calc
    op x e = op x (op y x) := by rw [hyx]
    _ = op (op x y) x := (hassoc x y x).symm
    _ = op e x := by rw [hxy]
    _ = x := hl x
#print axioms algebra038_cert

theorem algebra039_cert : (∀ {α : Type} (op : α → α → α) (e x y z : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ a, op a e = a) → (op y x = e ∧ op x y = e) → (op z y = e ∧ op y z = e) → z = x) := by
  intro α op e x y z hassoc hl hr hy hz
  rcases hy with ⟨hyx, hxy⟩
  rcases hz with ⟨hzy, hyz⟩
  calc
    z = op z e := (hr z).symm
    _ = op z (op y x) := by rw [hyx]
    _ = op (op z y) x := (hassoc z y x).symm
    _ = op e x := by rw [hzy]
    _ = x := hl x
#print axioms algebra039_cert

theorem algebra040_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β) (S : α → Prop), (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ x y, S x → S y → S (opA x y)) → ∀ a b, (∃ x, S x ∧ f x = a) → (∃ y, S y ∧ f y = b) → ∃ z, S z ∧ f z = opB a b) := by
  intro α β opA opB f S hf hclosed a b ha hb
  rcases ha with ⟨x, hxS, hxa⟩
  rcases hb with ⟨y, hyS, hyb⟩
  refine ⟨opA x y, hclosed x y hxS hyS, ?_⟩
  rw [← hxa, ← hyb, hf x y]
#print axioms algebra040_cert

theorem algebra041_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), Function.Injective f → (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ x y z, opA x y = opA x z → y = z) → ∀ x y z, opB (f x) (f y) = opB (f x) (f z) → f y = f z) := by
  intro α β opA opB f hinj hf hlc x y z h
  have hA : opA x y = opA x z := by
    apply hinj
    rw [hf x y, hf x z]
    exact h
  exact congrArg f (hlc x y z hA)
#print axioms algebra041_cert

theorem algebra042_cert : (∀ {α : Type} (op : α → α → α) (e x y z : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ a, op a e = a) → op x y = e → op z x = e → y = z) := by
  intro α op e x y z hassoc hl hr hxy hzx
  calc
    y = op e y := (hl y).symm
    _ = op (op z x) y := by rw [hzx]
    _ = op z (op x y) := hassoc z x y
    _ = op z e := by rw [hxy]
    _ = z := hr z
#print axioms algebra042_cert

theorem algebra043_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), (∀ x y, f (opA x y) = opB (f x) (f y)) → ∀ x y, f ((fun u v => opA v u) x y) = (fun a b => opB b a) (f x) (f y)) := by
  intro α β opA opB f hf x y
  exact hf y x
#print axioms algebra043_cert

theorem algebra044_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (x y : α × β), Prod.fst ((fun p q : α × β => (opA p.1 q.1, opB p.2 q.2)) x y) = opA (Prod.fst x) (Prod.fst y) ∧ Prod.snd ((fun p q : α × β => (opA p.1 q.1, opB p.2 q.2)) x y) = opB (Prod.snd x) (Prod.snd y)) := by
  intro α β opA opB x y
  exact ⟨rfl, rfl⟩
#print axioms algebra044_cert

theorem algebra045_cert : (∀ {α β : Type} (opB : β → β → β) (e : β), (∀ y, opB e y = y) → (∀ y, opB y e = y) → ∀ (f : α → β), (fun x => opB e (f x)) = f ∧ (fun x => opB (f x) e) = f) := by
  intro α β opB e hl hr f
  constructor
  · funext x
    exact hl (f x)
  · funext x
    exact hr (f x)
#print axioms algebra045_cert

theorem algebra046_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ x y, opA x y = x) → ∀ x y, opB (f x) (f y) = f x) := by
  intro α β opA opB f hf hleft x y
  rw [← hf x y, hleft x y]
#print axioms algebra046_cert

theorem algebra047_cert : (∀ {α : Type} (op : α → α → α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op x x = x) → (∀ x y z, op y x = op z x → y = z) → ∀ x y, op x y = x) := by
  intro α op hassoc hidem hrc x y
  have h : op (op x y) y = op x y := by
    calc
      op (op x y) y = op x (op y y) := hassoc x y y
      _ = op x y := by rw [hidem y]
  exact hrc y (op x y) x h
#print axioms algebra047_cert

theorem algebra048_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), Function.Injective f → Function.Surjective f → (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ x y z, opA x y = opA x z → y = z) → ∀ a b c, opB a b = opB a c → b = c) := by
  intro α β opA opB f hinj hsurj hf hlc a b c hab
  rcases hsurj a with ⟨x, rfl⟩
  rcases hsurj b with ⟨y, rfl⟩
  rcases hsurj c with ⟨z, rfl⟩
  have hA : opA x y = opA x z := by
    apply hinj
    rw [hf x y, hf x z]
    exact hab
  have hyz : y = z := hlc x y z hA
  rw [hyz]
#print axioms algebra048_cert

theorem algebra049_cert : (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β) (e : α), Function.Injective f → (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ x, opB (f e) (f x) = f x) → ∀ x, opA e x = x) := by
  intro α β opA opB f e hinj hf hleft x
  apply hinj
  calc
    f (opA e x) = opB (f e) (f x) := hf e x
    _ = f x := hleft x
#print axioms algebra049_cert

theorem algebra050_cert : (∀ {α β : Type} (opB : β → β → β), (∀ y z, opB y z = opB z y) → ∀ (f g : α → β), (fun x => opB (f x) (g x)) = (fun x => opB (g x) (f x))) := by
  intro α β opB hcomm f g
  funext x
  exact hcomm (f x) (g x)
#print axioms algebra050_cert

theorem algebra051_cert : (¬ (∀ {α : Type} (op : α → α → α), ∀ x y z, op (op x y) z = op x (op y z))) := by
  intro h
  let op : Bool → Bool → Bool := fun x y => (!x || y)
  have heq := h op false true false
  simp [op] at heq
#print axioms algebra051_cert

theorem algebra052_cert : (¬ (∀ {α : Type} (op : α → α → α), ∀ x y, op x y = op y x)) := by
  intro h
  let op : Bool → Bool → Bool := fun x y => (!x || y)
  have heq := h op false true
  simp [op] at heq
#print axioms algebra052_cert

theorem algebra053_cert : (¬ (∀ {α : Type} (op : α → α → α) (e f : α), (∀ x, op e x = x) → (∀ x, op f x = x) → e = f)) := by
  intro h
  let op : Bool → Bool → Bool := fun _ y => y
  have hl1 : ∀ x : Bool, op false x = x := fun _ => rfl
  have hl2 : ∀ x : Bool, op true x = x := fun _ => rfl
  have heq := h op false true hl1 hl2
  cases heq
#print axioms algebra053_cert

theorem algebra054_cert : (¬ (∀ {α : Type} (op : α → α → α) (e : α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op e x = x) → ∀ x, op x e = x)) := by
  intro h
  let op : Bool → Bool → Bool := fun _ y => y
  have hassoc : ∀ x y z : Bool, op (op x y) z = op x (op y z) := by intro x y z; rfl
  have hl : ∀ x : Bool, op false x = x := fun _ => rfl
  have hbad := h op false hassoc hl true
  simp [op] at hbad
#print axioms algebra054_cert

theorem algebra055_cert : (¬ (∀ {α : Type} (op : α → α → α) (e : α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op x e = x) → ∀ x, op e x = x)) := by
  intro h
  let op : Bool → Bool → Bool := fun x _ => x
  have hassoc : ∀ x y z : Bool, op (op x y) z = op x (op y z) := by intro x y z; rfl
  have hr : ∀ x : Bool, op x false = x := fun _ => rfl
  have hbad := h op false hassoc hr true
  simp [op] at hbad
#print axioms algebra055_cert

theorem algebra056_cert : (¬ (∀ {α : Type} (op : α → α → α) (e : α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op e x = x) → (∀ x y z, op x y = op x z → y = z) → ∀ x, ∃ y, op y x = e)) := by
  intro h
  let op : Bool → Bool → Bool := fun _ y => y
  have hassoc : ∀ x y z : Bool, op (op x y) z = op x (op y z) := by intro x y z; rfl
  have hl : ∀ x : Bool, op false x = x := fun _ => rfl
  have hlc : ∀ x y z : Bool, op x y = op x z → y = z := by intro x y z h; exact h
  have hx := h op false hassoc hl hlc true
  rcases hx with ⟨y, hy⟩
  simp [op] at hy
#print axioms algebra056_cert

theorem algebra057_cert : (¬ (∀ {α : Type} (op : α → α → α) (e x y z : α), (∀ a, op e a = a) → op y x = e → op x z = op x y → z = y)) := by
  intro h
  let op : Bool → Bool → Bool := fun a b => (!a && b)
  have hl : ∀ a : Bool, op false a = a := by intro a; cases a <;> rfl
  have hyx : op true true = false := rfl
  have hxy : op true false = op true true := rfl
  have heq := h op false true true false hl hyx hxy
  cases heq
#print axioms algebra057_cert

theorem algebra058_cert : (¬ (∀ {α : Type} (op : α → α → α), (∀ x y z, op x y = op x z → y = z) → ∀ x y z, op y x = op z x → y = z)) := by
  intro h
  let op : Bool → Bool → Bool := fun _ y => y
  have hlc : ∀ x y z : Bool, op x y = op x z → y = z := by intro x y z h; exact h
  have hrc := h op hlc
  have heq := hrc false false true rfl
  cases heq
#print axioms algebra058_cert

theorem algebra059_cert : (¬ (∀ {α : Type} (op : α → α → α) (e x : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∃ y, op y x = e) → ∃ z, op x z = e)) := by
  intro h
  let op : (Nat → Nat) → (Nat → Nat) → (Nat → Nat) := fun f g => f ∘ g
  have hassoc : ∀ a b c : Nat → Nat, op (op a b) c = op a (op b c) := by intro a b c; rfl
  have hl : ∀ a : Nat → Nat, op (fun x => x) a = a := by intro a; rfl
  have hleft : ∃ y, op y Nat.succ = (fun x => x) := ⟨Nat.pred, by funext n; exact Nat.pred_succ n⟩
  rcases h op (fun x => x) Nat.succ hassoc hl hleft with ⟨z, hz⟩
  have h0 := congrFun hz 0
  simp [op] at h0
#print axioms algebra059_cert

theorem algebra060_cert : (¬ (∀ {α : Type} (op : α → α → α) (e x y : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ a, op a e = a) → op x y = e → op y x = e)) := by
  intro h
  let op : (Nat → Nat) → (Nat → Nat) → (Nat → Nat) := fun f g => f ∘ g
  have hassoc : ∀ a b c : Nat → Nat, op (op a b) c = op a (op b c) := by intro a b c; rfl
  have hl : ∀ a : Nat → Nat, op (fun x => x) a = a := by intro a; rfl
  have hr : ∀ a : Nat → Nat, op a (fun x => x) = a := by intro a; rfl
  have hright : op Nat.pred Nat.succ = fun x => x := by funext n; exact Nat.pred_succ n
  have hback := h op (fun x => x) Nat.pred Nat.succ hassoc hl hr hright
  have h0 := congrFun hback 0
  simp [op] at h0
#print axioms algebra060_cert

theorem algebra061_cert : (¬ (∀ {α : Type} (op : α → α → α) (e x y xi yi : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ a, op a e = a) → (op xi x = e ∧ op x xi = e) → (op yi y = e ∧ op y yi = e) → op (op xi yi) (op x y) = e ∧ op (op x y) (op xi yi) = e)) := by
  intro h
  let β := Bool × Bool
  let op : (β → β) → (β → β) → (β → β) := fun f g => f ∘ g
  let p : β → β := fun z => (z.2, z.1)
  let q : β → β := fun z => (!z.1, z.2)
  have hp : op p p = (fun z : β => z) := by
    funext z
    rcases z with ⟨a, b⟩
    cases a <;> cases b <;> rfl
  have hq : op q q = (fun z : β => z) := by
    funext z
    rcases z with ⟨a, b⟩
    cases a <;> cases b <;> rfl
  have hassoc : ∀ a b c : β → β, op (op a b) c = op a (op b c) := by intro a b c; rfl
  have hl : ∀ a : β → β, op (fun z => z) a = a := by intro a; rfl
  have hr : ∀ a : β → β, op a (fun z => z) = a := by intro a; rfl
  have hinvx : op p p = (fun z : β => z) ∧ op p p = (fun z : β => z) := ⟨hp, hp⟩
  have hinvy : op q q = (fun z : β => z) ∧ op q q = (fun z : β => z) := ⟨hq, hq⟩
  have hbad := (h op (fun z => z) p q p q hassoc hl hr hinvx hinvy).1
  have h0 := congrFun hbad (false, false)
  simp [op, p, q, Function.comp] at h0
  cases h0
#print axioms algebra061_cert

theorem algebra062_cert : (¬ (∀ {α : Type} (op : α → α → α) (e : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ a, op a e = a) → (∀ a b, op a b = op b a) → (∀ a b c, op a b = op a c → b = c) → ∀ x, ∃ y, op x y = e)) := by
  intro h
  let op : Nat → Nat → Nat := fun a b => a + b
  have hassoc : ∀ a b c : Nat, op (op a b) c = op a (op b c) := by intro a b c; exact Nat.add_assoc a b c
  have hl : ∀ a : Nat, op 0 a = a := by intro a; exact Nat.zero_add a
  have hr : ∀ a : Nat, op a 0 = a := by intro a; exact Nat.add_zero a
  have hcomm : ∀ a b : Nat, op a b = op b a := by intro a b; exact Nat.add_comm a b
  have hlc : ∀ a b c : Nat, op a b = op a c → b = c := by
    intro a b c hbc
    exact Nat.add_left_cancel hbc
  have hex := h op 0 hassoc hl hr hcomm hlc 1
  rcases hex with ⟨y, hy⟩
  simp [op] at hy
#print axioms algebra062_cert

theorem algebra063_cert : (¬ (∀ {α : Type} (op : α → α → α) (e x : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ a, op a e = a) → op x x = x → x = e)) := by
  intro h
  let op : Bool → Bool → Bool := fun a b => a && b
  have hassoc : ∀ a b c : Bool, op (op a b) c = op a (op b c) := by intro a b c; cases a <;> cases b <;> cases c <;> rfl
  have hl : ∀ a : Bool, op true a = a := by intro a; cases a <;> rfl
  have hr : ∀ a : Bool, op a true = a := by intro a; cases a <;> rfl
  have hbad := h op true false hassoc hl hr rfl
  cases hbad
#print axioms algebra063_cert

theorem algebra064_cert : (¬ (∀ {α : Type} (op : α → α → α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op x x = x) → ∀ x y, op x y = op y x)) := by
  intro h
  let op : Bool → Bool → Bool := fun x _ => x
  have hassoc : ∀ x y z : Bool, op (op x y) z = op x (op y z) := by intro x y z; rfl
  have hidem : ∀ x : Bool, op x x = x := by intro x; rfl
  have hbad := h op hassoc hidem false true
  cases hbad
#print axioms algebra064_cert

theorem algebra065_cert : (¬ (∀ {α : Type} (op : α → α → α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op x x = x) → (∀ x y z, op x y = op x z → y = z) → ∀ x y, op x y = op y x)) := by
  intro h
  let op : Bool → Bool → Bool := fun _ y => y
  have hassoc : ∀ x y z : Bool, op (op x y) z = op x (op y z) := by intro x y z; rfl
  have hidem : ∀ x : Bool, op x x = x := by intro x; rfl
  have hlc : ∀ x y z : Bool, op x y = op x z → y = z := by intro x y z hxy; exact hxy
  have hbad := h op hassoc hidem hlc false true
  cases hbad
#print axioms algebra065_cert

theorem algebra066_cert : (¬ (∀ {α : Type} (op : α → α → α) (e : α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op x e = x) → (∀ x y z, op y x = op z x → y = z) → ∀ x, op e x = x)) := by
  intro h
  let op : Bool → Bool → Bool := fun x _ => x
  have hassoc : ∀ x y z : Bool, op (op x y) z = op x (op y z) := by intro x y z; rfl
  have hr : ∀ x : Bool, op x false = x := fun _ => rfl
  have hrc : ∀ x y z : Bool, op y x = op z x → y = z := by intro x y z h; exact h
  have hbad := h op false hassoc hr hrc true
  simp [op] at hbad
#print axioms algebra066_cert

theorem algebra067_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (e : α) (e' : β) (f : α → β), (∀ a b c, opA (opA a b) c = opA a (opA b c)) → (∀ a, opA e a = a) → (∀ a, opA a e = a) → (∀ a b c, opB (opB a b) c = opB a (opB b c)) → (∀ a, opB e' a = a) → (∀ a, opB a e' = a) → (∀ x y, f (opA x y) = opB (f x) (f y)) → f e = e')) := by
  intro h
  let opA : Unit → Unit → Unit := fun _ _ => ()
  let opB : Bool → Bool → Bool := fun a b => a && b
  let f : Unit → Bool := fun _ => false
  have hAA : ∀ a b c : Unit, opA (opA a b) c = opA a (opA b c) := by intro a b c; rfl
  have hAL : ∀ a : Unit, opA () a = a := by intro a; rfl
  have hAR : ∀ a : Unit, opA a () = a := by intro a; rfl
  have hBA : ∀ a b c : Bool, opB (opB a b) c = opB a (opB b c) := by intro a b c; cases a <;> cases b <;> cases c <;> rfl
  have hBL : ∀ a : Bool, opB true a = a := by intro a; cases a <;> rfl
  have hBR : ∀ a : Bool, opB a true = a := by intro a; cases a <;> rfl
  have hhom : ∀ x y : Unit, f (opA x y) = opB (f x) (f y) := by intro x y; rfl
  have hbad := h opA opB () true f hAA hAL hAR hBA hBL hBR hhom
  cases hbad
#print axioms algebra067_cert

theorem algebra068_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (e : α) (e' : β) (f : α → β), Function.Injective f → (∀ a b c, opA (opA a b) c = opA a (opA b c)) → (∀ a, opA e a = a) → (∀ a, opA a e = a) → (∀ a b c, opB (opB a b) c = opB a (opB b c)) → (∀ a, opB e' a = a) → (∀ a, opB a e' = a) → (∀ x y, f (opA x y) = opB (f x) (f y)) → f e = e')) := by
  intro h
  let opA : Unit → Unit → Unit := fun _ _ => ()
  let opB : Bool → Bool → Bool := fun a b => a && b
  let f : Unit → Bool := fun _ => false
  have hAA : ∀ a b c : Unit, opA (opA a b) c = opA a (opA b c) := by intro a b c; rfl
  have hAL : ∀ a : Unit, opA () a = a := by intro a; rfl
  have hAR : ∀ a : Unit, opA a () = a := by intro a; rfl
  have hBA : ∀ a b c : Bool, opB (opB a b) c = opB a (opB b c) := by intro a b c; cases a <;> cases b <;> cases c <;> rfl
  have hBL : ∀ a : Bool, opB true a = a := by intro a; cases a <;> rfl
  have hBR : ∀ a : Bool, opB a true = a := by intro a; cases a <;> rfl
  have hhom : ∀ x y : Unit, f (opA x y) = opB (f x) (f y) := by intro x y; rfl
  have hinj : Function.Injective f := by intro x y _; cases x; cases y; rfl
  have hbad := h opA opB () true f hinj hAA hAL hAR hBA hBL hBR hhom
  cases hbad
#print axioms algebra068_cert

theorem algebra069_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (e : α) (e' : β) (f : α → β) (x y : α), (∀ a, opA e a = a) → (∀ a, opA a e = a) → (∀ a, opB e' a = a) → (∀ a, opB a e' = a) → (∀ a b, f (opA a b) = opB (f a) (f b)) → opA y x = e → opA x y = e → opB (f y) (f x) = e')) := by
  intro h
  let opA : Bool → Bool → Bool := fun a b => xor a b
  let opB : Bool → Bool → Bool := fun a b => a && b
  let f : Bool → Bool := fun _ => false
  have hAL : ∀ a : Bool, opA false a = a := by intro a; cases a <;> rfl
  have hAR : ∀ a : Bool, opA a false = a := by intro a; cases a <;> rfl
  have hBL : ∀ a : Bool, opB true a = a := by intro a; cases a <;> rfl
  have hBR : ∀ a : Bool, opB a true = a := by intro a; cases a <;> rfl
  have hhom : ∀ a b : Bool, f (opA a b) = opB (f a) (f b) := by intro a b; rfl
  have hbad := h opA opB false true f true true hAL hAR hBL hBR hhom (by rfl) (by rfl)
  cases hbad
#print axioms algebra069_cert

theorem algebra070_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β) (e : α), (∀ x, opA e x = x) → (∀ x y, f (opA x y) = opB (f x) (f y)) → ∀ y, opB (f e) y = y)) := by
  intro h
  let opA : Unit → Unit → Unit := fun _ _ => ()
  let opB : Bool → Bool → Bool := fun a b => a && b
  let f : Unit → Bool := fun _ => false
  have hl : ∀ x : Unit, opA () x = x := by intro x; rfl
  have hhom : ∀ x y : Unit, f (opA x y) = opB (f x) (f y) := by intro x y; rfl
  have hbad := h opA opB f () hl hhom true
  simp [opB, f] at hbad
#print axioms algebra070_cert

theorem algebra071_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), (∀ x y, f (opA x y) = opB (f x) (f y)) → Function.Surjective f → (∀ a b c, opB a b = opB a c → b = c) → ∀ x y z, opA x y = opA x z → y = z)) := by
  intro h
  let opA : Bool → Bool → Bool := fun a b => a && b
  let opB : Unit → Unit → Unit := fun _ _ => ()
  let f : Bool → Unit := fun _ => ()
  have hhom : ∀ x y : Bool, f (opA x y) = opB (f x) (f y) := by intro x y; rfl
  have hsurj : Function.Surjective f := by intro y; cases y; exact ⟨false, rfl⟩
  have hlcB : ∀ a b c : Unit, opB a b = opB a c → b = c := by intro a b c _; cases a; cases b; cases c; rfl
  have hbad := h opA opB f hhom hsurj hlcB false true false rfl
  cases hbad
#print axioms algebra071_cert

theorem algebra072_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), Function.Injective f → (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ x y, opA x y = opA y x) → ∀ a b, opB a b = opB b a)) := by
  intro h
  let opA : Unit → Unit → Unit := fun _ _ => ()
  let opB : (Bool → Bool) → (Bool → Bool) → (Bool → Bool) := fun f g => f ∘ g
  let f : Unit → (Bool → Bool) := fun _ => (fun b : Bool => b)
  have hhom : ∀ x y : Unit, f (opA x y) = opB (f x) (f y) := by intro x y; rfl
  have hinj : Function.Injective f := by intro x y _; cases x; cases y; rfl
  have hcommA : ∀ x y : Unit, opA x y = opA y x := by intro x y; rfl
  have hbad := h opA opB f hinj hhom hcommA (fun _ : Bool => true) (fun b : Bool => !b)
  have h0 := congrFun hbad true
  simp [opB, Function.comp] at h0
#print axioms algebra072_cert

theorem algebra073_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), (∀ x y, f (opA x y) = opB (f x) (f y)) → Function.Surjective f → (∀ a b, opB a b = opB b a) → ∀ x y, opA x y = opA y x)) := by
  intro h
  let opA : (Bool → Bool) → (Bool → Bool) → (Bool → Bool) := fun f g => f ∘ g
  let opB : Unit → Unit → Unit := fun _ _ => ()
  let f : (Bool → Bool) → Unit := fun _ => ()
  have hhom : ∀ x y : Bool → Bool, f (opA x y) = opB (f x) (f y) := by intro x y; rfl
  have hsurj : Function.Surjective f := by intro y; cases y; exact ⟨fun b : Bool => b, rfl⟩
  have hcommB : ∀ a b : Unit, opB a b = opB b a := by intro a b; rfl
  have hbad := h opA opB f hhom hsurj hcommB (fun _ : Bool => true) (fun b : Bool => !b)
  have h0 := congrFun hbad true
  simp [opA, Function.comp] at h0
#print axioms algebra073_cert

theorem algebra074_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ a b c, opB (opB a b) c = opB a (opB b c)) → ∀ x y z, opA (opA x y) z = opA x (opA y z))) := by
  intro h
  let opA : Bool → Bool → Bool := fun x y => (!x || y)
  let opB : Unit → Unit → Unit := fun _ _ => ()
  let f : Bool → Unit := fun _ => ()
  have hhom : ∀ x y : Bool, f (opA x y) = opB (f x) (f y) := by intro x y; rfl
  have hassocB : ∀ a b c : Unit, opB (opB a b) c = opB a (opB b c) := by intro a b c; rfl
  have hbad := h opA opB f hhom hassocB false true false
  simp [opA] at hbad
#print axioms algebra074_cert

theorem algebra075_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), (∀ x y z, opA (opA x y) z = opA x (opA y z)) → (∀ x y, f (opA x y) = opB (f x) (f y)) → ∀ a b c, opB (opB a b) c = opB a (opB b c))) := by
  intro h
  let opA : Unit → Unit → Unit := fun _ _ => ()
  let opB : Bool → Bool → Bool := fun x y => (!x || y)
  let f : Unit → Bool := fun _ => true
  have hassocA : ∀ x y z : Unit, opA (opA x y) z = opA x (opA y z) := by intro x y z; rfl
  have hhom : ∀ x y : Unit, f (opA x y) = opB (f x) (f y) := by intro x y; rfl
  have hbad := h opA opB f hassocA hhom false true false
  simp [opB] at hbad
#print axioms algebra075_cert

theorem algebra076_cert : (¬ (∀ {α β γ : Type} (opA : α → α → α) (opB : β → β → β) (opC : γ → γ → γ) (f : α → β) (g : β → γ), (∀ x y, f (opA x y) = opB (f y) (f x)) → (∀ x y, g (opB x y) = opC (g y) (g x)) → ∀ x y, (g ∘ f) (opA x y) = opC ((g ∘ f) y) ((g ∘ f) x))) := by
  intro h
  let T := Bool → Bool
  let comp : T → T → T := fun f g => f ∘ g
  let opp : T → T → T := fun f g => comp g f
  have hanti1 : ∀ x y : T, (fun z : T => z) (opp x y) = comp ((fun z : T => z) y) ((fun z : T => z) x) := by intro x y; rfl
  have hanti2 : ∀ x y : T, (fun z : T => z) (comp x y) = opp ((fun z : T => z) y) ((fun z : T => z) x) := by intro x y; rfl
  have hbad := h opp comp opp (fun z : T => z) (fun z : T => z) hanti1 hanti2 (fun _ : Bool => true) (fun b : Bool => !b)
  have h0 := congrFun hbad true
  simp [opp, comp, Function.comp] at h0
#print axioms algebra076_cert

theorem algebra077_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (c : β), ∀ x y, (fun _ : α => c) (opA x y) = opB ((fun _ : α => c) x) ((fun _ : α => c) y))) := by
  intro h
  have heq := h (α := Unit) (β := Bool) (fun _ _ => ()) (fun a b => !(a && b)) true () ()
  simp at heq
#print axioms algebra077_cert

theorem algebra078_cert : (¬ (∀ {α : Type} (opA : α → α → α) (opB : α → α → α), ∀ x y, (fun z : α => z) (opA x y) = opB ((fun z : α => z) x) ((fun z : α => z) y))) := by
  intro h
  have heq := h (α := Bool) (fun a b => a || b) (fun a b => a && b) true false
  simp at heq
#print axioms algebra078_cert

theorem algebra079_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ x y, opB (f x) (f y) = opB (f y) (f x)) → ∀ x y, opA x y = opA y x)) := by
  intro h
  let opA : (Bool → Bool) → (Bool → Bool) → (Bool → Bool) := fun f g => f ∘ g
  let opB : Unit → Unit → Unit := fun _ _ => ()
  let f : (Bool → Bool) → Unit := fun _ => ()
  have hhom : ∀ x y : Bool → Bool, f (opA x y) = opB (f x) (f y) := by intro x y; rfl
  have hcomm : ∀ x y : Bool → Bool, opB (f x) (f y) = opB (f y) (f x) := by intro x y; rfl
  have hbad := h opA opB f hhom hcomm (fun _ : Bool => true) (fun b : Bool => !b)
  have h0 := congrFun hbad true
  simp [opA, Function.comp] at h0
#print axioms algebra079_cert

theorem algebra080_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), Function.Injective f → (∀ x y, f (opA x y) = opB (f x) (f y)) → (∀ x y z, opA x y = opA x z → y = z) → ∀ a b c, opB a b = opB a c → b = c)) := by
  intro h
  let opA : Unit → Unit → Unit := fun _ _ => ()
  let opB : Bool → Bool → Bool := fun a b => a && b
  let f : Unit → Bool := fun _ => false
  have hhom : ∀ x y : Unit, f (opA x y) = opB (f x) (f y) := by intro x y; rfl
  have hinj : Function.Injective f := by intro x y _; cases x; cases y; rfl
  have hlcA : ∀ x y z : Unit, opA x y = opA x z → y = z := by intro x y z _; cases x; cases y; cases z; rfl
  have hbad := h opA opB f hinj hhom hlcA false true false rfl
  cases hbad
#print axioms algebra080_cert

theorem algebra081_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), (∀ x y, f (opA x y) = opB (f x) (f y)) → ∀ x y, f (opA x y) = opB (f y) (f x))) := by
  intro h
  let T := Bool → Bool
  let op : T → T → T := fun f g => f ∘ g
  have hhom : ∀ x y : T, (fun z : T => z) (op x y) = op ((fun z : T => z) x) ((fun z : T => z) y) := by intro x y; rfl
  have hbad := h op op (fun z : T => z) hhom (fun _ : Bool => true) (fun b : Bool => !b)
  have h0 := congrFun hbad true
  simp [op, Function.comp] at h0
#print axioms algebra081_cert

theorem algebra082_cert : (¬ (∀ {α : Type} (op : α → α → α), (∀ x y z, op (op x y) z = op x (op y z)) → ∀ a b c d, op (op a b) (op c d) = op (op a c) (op b d))) := by
  intro h
  let T := Bool → Bool
  let op : T → T → T := fun f g => f ∘ g
  have hassoc : ∀ x y z : T, op (op x y) z = op x (op y z) := by intro x y z; rfl
  have hbad := h op hassoc (fun b : Bool => b) (fun _ : Bool => false) (fun b : Bool => !b) (fun _ : Bool => false)
  have h0 := congrFun hbad true
  simp [op, Function.comp] at h0
#print axioms algebra082_cert

theorem algebra083_cert : (¬ (∀ {α : Type} (op : α → α → α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x y, op x y = op y x) → ∀ x y z, op x y = op x z → y = z)) := by
  intro h
  let op : Bool → Bool → Bool := fun a b => a && b
  have hassoc : ∀ x y z : Bool, op (op x y) z = op x (op y z) := by intro x y z; cases x <;> cases y <;> cases z <;> rfl
  have hcomm : ∀ x y : Bool, op x y = op y x := by intro x y; cases x <;> cases y <;> rfl
  have hlc := h op hassoc hcomm
  have heq := hlc false true false rfl
  cases heq
#print axioms algebra083_cert

theorem algebra084_cert : (¬ (∀ {α : Type} (op : α → α → α) (e f : α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op e x = x) → (∀ x, op f x = x) → e = f)) := by
  intro h
  let op : Bool → Bool → Bool := fun _ y => y
  have hassoc : ∀ x y z : Bool, op (op x y) z = op x (op y z) := by intro x y z; rfl
  have hl1 : ∀ x : Bool, op false x = x := fun _ => rfl
  have hl2 : ∀ x : Bool, op true x = x := fun _ => rfl
  have heq := h op false true hassoc hl1 hl2
  cases heq
#print axioms algebra084_cert

theorem algebra085_cert : (¬ (∀ {α : Type} (op : α → α → α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op x x = x) → ∃ e, (∀ x, op e x = x) ∧ (∀ x, op x e = x))) := by
  intro h
  let op : Bool → Bool → Bool := fun x _ => x
  have hassoc : ∀ x y z : Bool, op (op x y) z = op x (op y z) := by intro x y z; rfl
  have hidem : ∀ x : Bool, op x x = x := by intro x; rfl
  rcases h op hassoc hidem with ⟨e, hle, hre⟩
  have htrue := hle true
  simp [op] at htrue
  have hfalse := hle false
  simp [op] at hfalse
  rw [htrue] at hfalse
  cases hfalse
#print axioms algebra085_cert

theorem algebra086_cert : (¬ (∀ {α : Type} (op : α → α → α) (e x y z : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ a, op a e = a) → op y x = e → op z x = e → y = z)) := by
  intro h
  let op : (Nat → Nat) → (Nat → Nat) → (Nat → Nat) := fun f g => f ∘ g
  let y : Nat → Nat := Nat.pred
  let z : Nat → Nat := fun n => match n with | 0 => 1 | k + 1 => k
  have hassoc : ∀ a b c : Nat → Nat, op (op a b) c = op a (op b c) := by intro a b c; rfl
  have hl : ∀ a : Nat → Nat, op (fun n => n) a = a := by intro a; rfl
  have hr : ∀ a : Nat → Nat, op a (fun n => n) = a := by intro a; rfl
  have hy : op y Nat.succ = fun n => n := by
    funext n
    exact Nat.pred_succ n
  have hz : op z Nat.succ = fun n => n := by
    funext n
    rfl
  have heq := h op (fun n => n) Nat.succ y z hassoc hl hr hy hz
  have h0 := congrFun heq 0
  simp [y, z, Nat.pred] at h0
#print axioms algebra086_cert

theorem algebra087_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), (∀ x y, f (opA x y) = opB (f x) (f y)) → Function.Surjective f → ∀ x, opB (f x) (f x) = f x → opA x x = x)) := by
  intro h
  let opA : Nat → Nat → Nat := fun a b => a + b
  let opB : Unit → Unit → Unit := fun _ _ => ()
  let f : Nat → Unit := fun _ => ()
  have hhom : ∀ x y : Nat, f (opA x y) = opB (f x) (f y) := by intro x y; rfl
  have hsurj : Function.Surjective f := by intro y; cases y; exact ⟨0, rfl⟩
  have hidem : ∀ x : Nat, opB (f x) (f x) = f x := by intro x; rfl
  have hbad := h opA opB f hhom hsurj 1 (hidem 1)
  simp [opA] at hbad
#print axioms algebra087_cert

theorem algebra088_cert : (¬ (∀ {α : Type} (op : α → α → α) (S T : α → Prop), (∀ x y, S x → S y → S (op x y)) → (∀ x y, T x → T y → T (op x y)) → ∀ x y, (S x ∨ T x) → (S y ∨ T y) → S (op x y) ∨ T (op x y))) := by
  intro h
  let op : Nat → Nat → Nat := fun a b => a + b
  let S : Nat → Prop := fun n => ∃ k, n = 2 * k
  let T : Nat → Prop := fun n => ∃ k, n = 3 * k
  have hS : ∀ x y : Nat, S x → S y → S (op x y) := by
    intro x y hx hy
    rcases hx with ⟨a, rfl⟩
    rcases hy with ⟨b, rfl⟩
    refine ⟨a + b, ?_⟩
    simp [op]
    omega
  have hT : ∀ x y : Nat, T x → T y → T (op x y) := by
    intro x y hx hy
    rcases hx with ⟨a, rfl⟩
    rcases hy with ⟨b, rfl⟩
    refine ⟨a + b, ?_⟩
    simp [op]
    omega
  have hbad := h op S T hS hT 2 3 (Or.inl ⟨1, by decide⟩) (Or.inr ⟨1, by decide⟩)
  rcases hbad with ⟨k, hk⟩ | ⟨k, hk⟩
  · simp [op, S] at hk
    omega
  · simp [op, T] at hk
    omega
#print axioms algebra088_cert

theorem algebra089_cert : (¬ (∀ {α : Type} (op : α → α → α) (e : α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op e x = x) → (∀ x, ∃ y, op x y = e) → ∀ x, op x e = x)) := by
  intro h
  let op : Bool → Bool → Bool := fun _ y => y
  have hassoc : ∀ x y z : Bool, op (op x y) z = op x (op y z) := by intro x y z; rfl
  have hl : ∀ x : Bool, op false x = x := fun _ => rfl
  have hinv : ∀ x : Bool, ∃ y, op x y = false := by intro x; exact ⟨false, rfl⟩
  have hbad := h op false hassoc hl hinv true
  simp [op] at hbad
#print axioms algebra089_cert

theorem algebra090_cert : (¬ (∀ {α : Type} (op : α → α → α) (e : α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op x e = x) → (∀ x, ∃ y, op y x = e) → ∀ x, op e x = x)) := by
  intro h
  let op : Bool → Bool → Bool := fun x _ => x
  have hassoc : ∀ x y z : Bool, op (op x y) z = op x (op y z) := by intro x y z; rfl
  have hr : ∀ x : Bool, op x false = x := fun _ => rfl
  have hinv : ∀ x : Bool, ∃ y, op y x = false := by intro x; exact ⟨false, rfl⟩
  have hbad := h op false hassoc hr hinv true
  simp [op] at hbad
#print axioms algebra090_cert

theorem algebra091_cert : (¬ (∀ {α : Type} (op : α → α → α) (e : α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op e x = x) → (∀ x y z, op x y = op x z → y = z) → ∀ x, op x e = x)) := by
  intro h
  let op : Bool → Bool → Bool := fun _ y => y
  have hassoc : ∀ x y z : Bool, op (op x y) z = op x (op y z) := by intro x y z; rfl
  have hl : ∀ x : Bool, op false x = x := fun _ => rfl
  have hlc : ∀ x y z : Bool, op x y = op x z → y = z := by intro x y z hxy; exact hxy
  have hbad := h op false hassoc hl hlc true
  simp [op] at hbad
#print axioms algebra091_cert

theorem algebra092_cert : (¬ (∀ {α : Type} (op : α → α → α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x y, op x y = op y x) → ∃ e, ∀ x, op e x = x)) := by
  intro h
  let op : Nat → Nat → Nat := fun a b => a + b + 1
  have hassoc : ∀ x y z : Nat, op (op x y) z = op x (op y z) := by intro x y z; simp [op]; omega
  have hcomm : ∀ x y : Nat, op x y = op y x := by intro x y; simp [op]; omega
  rcases h op hassoc hcomm with ⟨e, he⟩
  have hbad := he 0
  simp [op] at hbad
#print axioms algebra092_cert

theorem algebra093_cert : (¬ (∀ {α : Type} (op : α → α → α), (∀ x y z, op (op x y) z = op x (op y z)) → ∃ e, ∀ x, op e x = x)) := by
  intro h
  let op : Bool → Bool → Bool := fun x _ => x
  have hassoc : ∀ x y z : Bool, op (op x y) z = op x (op y z) := by intro x y z; rfl
  rcases h op hassoc with ⟨e, he⟩
  have hbad := he true
  simp [op] at hbad
  have htrue : e = true := by simpa [op] using hbad
  have hfalse := he false
  simp [op, htrue] at hfalse
#print axioms algebra093_cert

theorem algebra094_cert : (¬ (∀ {α : Type} (op : α → α → α) (e x y : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ a, op a e = a) → op x y = e → ∀ z w, op x z = op x w → z = w)) := by
  intro h
  let op : (Nat → Nat) → (Nat → Nat) → (Nat → Nat) := fun f g => f ∘ g
  have hassoc : ∀ a b c : Nat → Nat, op (op a b) c = op a (op b c) := by intro a b c; rfl
  have hl : ∀ a : Nat → Nat, op (fun n => n) a = a := by intro a; rfl
  have hr : ∀ a : Nat → Nat, op a (fun n => n) = a := by intro a; rfl
  have hright : op Nat.pred Nat.succ = fun n => n := by funext n; exact Nat.pred_succ n
  let z : Nat → Nat := fun _ => 0
  let w : Nat → Nat := fun _ => 1
  have heq : op Nat.pred z = op Nat.pred w := by rfl
  have hzw := h op (fun n => n) Nat.pred Nat.succ hassoc hl hr hright z w heq
  have h0 := congrFun hzw 0
  simp [z, w] at h0
#print axioms algebra094_cert

theorem algebra095_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), (∀ x y, f (opA x y) = opB (f x) (f y)) → ∀ x y, opA x x = x → opA y y = y → f x = f y → x = y)) := by
  intro h
  let opA : Bool → Bool → Bool := fun a b => a || b
  let opB : Unit → Unit → Unit := fun _ _ => ()
  let f : Bool → Unit := fun _ => ()
  have hhom : ∀ x y : Bool, f (opA x y) = opB (f x) (f y) := by intro x y; rfl
  have hx : opA false false = false := rfl
  have hy : opA true true = true := rfl
  have hbad := h opA opB f hhom false true hx hy rfl
  cases hbad
#print axioms algebra095_cert

theorem algebra096_cert : (¬ (∀ {α β : Type} (opA : α → α → α) (opB : β → β → β) (f : α → β), (∀ x y, f (opA x y) = opB (f x) (f y)) → Function.Surjective f → (∀ x y z, opA y x = opA z x → y = z) → ∀ a b c, opB b a = opB c a → b = c)) := by
  intro h
  let opA : Nat → Nat → Nat := fun a b => a + b
  let opB : Bool → Bool → Bool := fun a b => a || b
  let f : Nat → Bool := fun n => decide (n > 0)
  have hhom : ∀ x y : Nat, f (opA x y) = opB (f x) (f y) := by
    intro x y
    by_cases hx : x = 0
    · subst x
      simp [f, opA, opB]
    · have hxpos : x > 0 := Nat.pos_of_ne_zero hx
      have hsumpos : x + y > 0 := Nat.lt_of_lt_of_le hxpos (Nat.le_add_right x y)
      simp [f, opA, opB, hx, hxpos, hsumpos]
  have hsurj : Function.Surjective f := by
    intro y
    cases y
    · exact ⟨0, by decide⟩
    · exact ⟨1, by decide⟩
  have hrcA : ∀ x y z : Nat, opA y x = opA z x → y = z := by
    intro x y z hyz
    exact Nat.add_right_cancel hyz
  have hbad := h opA opB f hhom hsurj hrcA true true false rfl
  cases hbad
#print axioms algebra096_cert

theorem algebra097_cert : (¬ (∀ {α : Type} (op : α → α → α) (e x y : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ a, op a e = a) → op y x = e → op x y = e)) := by
  intro h
  let op : (Nat → Nat) → (Nat → Nat) → (Nat → Nat) := fun f g => f ∘ g
  have hassoc : ∀ a b c : Nat → Nat, op (op a b) c = op a (op b c) := by intro a b c; rfl
  have hl : ∀ a : Nat → Nat, op (fun n => n) a = a := by intro a; rfl
  have hr : ∀ a : Nat → Nat, op a (fun n => n) = a := by intro a; rfl
  have hleft : op Nat.pred Nat.succ = fun n => n := by funext n; exact Nat.pred_succ n
  have hbad := h op (fun n => n) Nat.succ Nat.pred hassoc hl hr hleft
  have h0 := congrFun hbad 0
  simp [op] at h0
#print axioms algebra097_cert

theorem algebra098_cert : (¬ (∀ {α : Type} (op : α → α → α) (e x y z : α), (∀ a b c, op (op a b) c = op a (op b c)) → (∀ a, op e a = a) → (∀ a, op a e = a) → op x y = e → op x z = e → y = z)) := by
  intro h
  let op : (Nat → Nat) → (Nat → Nat) → (Nat → Nat) := fun f g => f ∘ g
  let y : Nat → Nat := Nat.succ
  let z : Nat → Nat := fun n => if n = 0 then 0 else n + 1
  have hassoc : ∀ a b c : Nat → Nat, op (op a b) c = op a (op b c) := by intro a b c; rfl
  have hl : ∀ a : Nat → Nat, op (fun n => n) a = a := by intro a; rfl
  have hr : ∀ a : Nat → Nat, op a (fun n => n) = a := by intro a; rfl
  have hy : op Nat.pred y = fun n => n := by
    funext n
    exact Nat.pred_succ n
  have hz : op Nat.pred z = fun n => n := by
    funext n
    by_cases hn : n = 0
    · simp [op, z, hn, Nat.pred]
    · have hpos : n ≠ 0 := hn
      have : n + 1 ≠ 0 := by omega
      simp [op, z, hn, this, Nat.pred]
  have heq := h op (fun n => n) Nat.pred y z hassoc hl hr hy hz
  have h0 := congrFun heq 0
  simp [y, z] at h0
#print axioms algebra098_cert

theorem algebra099_cert : (¬ (∀ {α : Type} (op : α → α → α) (e : α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op e x = x) → (∀ x, op x e = x) → (∀ x, op x x = x) → ∀ x y, op x y = op y x)) := by
  intro h
  let op : Option Bool → Option Bool → Option Bool := fun x y =>
    match x, y with
    | none, _ => y
    | _, none => x
    | some a, some _ => some a
  have hassoc : ∀ x y z : Option Bool, op (op x y) z = op x (op y z) := by
    intro x y z
    rcases x with _ | a <;> rcases y with _ | b <;> rcases z with _ | c <;>
      first | rfl | (cases a <;> cases b <;> cases c <;> rfl)
  have hl : ∀ x : Option Bool, op none x = x := by intro x; cases x <;> rfl
  have hr : ∀ x : Option Bool, op x none = x := by intro x; cases x <;> rfl
  have hidem : ∀ x : Option Bool, op x x = x := by intro x; cases x <;> rfl
  have hbad := h op none hassoc hl hr hidem (some false) (some true)
  cases hbad
#print axioms algebra099_cert

theorem algebra100_cert : (¬ (∀ {α : Type} (op : α → α → α) (e : α), (∀ x y z, op (op x y) z = op x (op y z)) → (∀ x, op x e = x) → (∀ x y z, op y x = op z x → y = z) → ∀ x, ∃ y, op x y = e)) := by
  intro h
  let op : Nat → Nat → Nat := fun a b => a + b
  have hassoc : ∀ x y z : Nat, op (op x y) z = op x (op y z) := by intro x y z; exact Nat.add_assoc x y z
  have hr : ∀ x : Nat, op x 0 = x := by intro x; exact Nat.add_zero x
  have hrc : ∀ x y z : Nat, op y x = op z x → y = z := by
    intro x y z h
    exact Nat.add_right_cancel h
  rcases h op 0 hassoc hr hrc 1 with ⟨y, hy⟩
  simp [op] at hy
#print axioms algebra100_cert

