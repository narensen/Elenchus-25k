import Init
set_option linter.unusedVariables false

theorem matrices001_cert : (∀ a b c d : Int, a*d - b*c = a*d - c*b) := by intro a b c d; rw [Int.mul_comm b c]
#print axioms matrices001_cert

theorem matrices002_cert : (∀ a b c d : Int, c*b - d*a = -(a*d - b*c)) := by intro a b c d; grind
#print axioms matrices002_cert

theorem matrices003_cert : (∀ a b c d k : Int, (k*a)*d - (k*b)*c = k*(a*d - b*c)) := by intro a b c d k; grind
#print axioms matrices003_cert

theorem matrices004_cert : (∀ a b : Int, a*b - 0*0 = a*b) := by intro a b; simp
#print axioms matrices004_cert

theorem matrices005_cert : (∀ a b : Int, a*b - b*a = 0) := by intro a b; rw [Int.mul_comm a b]; simp
#print axioms matrices005_cert

theorem matrices006_refute : ¬ (∀ a b c d : Int, a*d - c*b = -(a*d - b*c)) := by intro h; have := h 1 0 0 1; omega
#print axioms matrices006_refute

theorem matrices007_refute : ¬ (∀ a b c d k : Int, (k*a)*(k*d) - (k*b)*(k*c) = k*(a*d - b*c)) := by intro h; have := h 1 0 0 1 2; omega
#print axioms matrices007_refute

theorem matrices008_refute : ¬ (∀ a b c d e f g h : Int, (a+e)*(d+h) - (b+f)*(c+g) = (a*d - b*c) + (e*h - f*g)) := by intro h; exact absurd (h 1 0 0 1 1 0 0 1) (by decide)
#print axioms matrices008_refute

theorem matrices009_refute : ¬ (∀ a b c d : Int, a*d - b*c = 0 → a = 0 ∧ b = 0 ∧ c = 0 ∧ d = 0) := by intro h; have := h 1 0 0 0 (by decide); omega
#print axioms matrices009_refute

theorem matrices010_refute : ¬ (∀ a b c d k : Int, (k*a)*d - b*c = a*d - b*c) := by intro h; have := h 1 0 0 1 2; omega
#print axioms matrices010_refute

theorem matrices011_cert : (∀ a b c d e f g h : Int, (a*e + b*g) * (c*f + d*h) - (a*f + b*h) * (c*e + d*g) = (a*d - b*c) * (e*h - f*g)) := by intro a b c d e f g h; grind
#print axioms matrices011_cert

theorem matrices012_cert : (∀ a b c d : Int, d*a - (-b)*(-c) = a*d - b*c) := by intro a b c d; grind
#print axioms matrices012_cert

theorem matrices013_cert : (∀ a b c d : Int, a*a + b*c + (-(a+d))*a + (a*d - b*c) = 0) := by intro a b c d; grind
#print axioms matrices013_cert

theorem matrices014_cert : (∀ a b c d : Int, a*b + b*d + (-(a+d))*b = 0) := by intro a b c d; grind
#print axioms matrices014_cert

theorem matrices015_cert : (∀ a b c d k : Int, a = k*c → b = k*d → a*d - b*c = 0) := by intro a b c d k h1 h2; grind
#print axioms matrices015_cert

theorem matrices016_refute : ¬ (∀ a b c d : Int, d*a - (-b)*(-c) = -(a*d - b*c)) := by intro h; have := h 1 0 0 1; omega
#print axioms matrices016_refute

theorem matrices017_refute : ¬ (∀ a b c d e f g h : Int, (a*e + b*g)*(c*f + d*h) - (a*f + b*h)*(c*e + d*g) = (a*d-b*c)+(e*h-f*g)) := by intro h; have := h 1 0 0 1 1 0 0 1; omega
#print axioms matrices017_refute

theorem matrices018_refute : ¬ (∀ a b c d : Int, a*(-b) + b*a = a*d - b*c) := by intro h; have := h 1 0 0 1; omega
#print axioms matrices018_refute

theorem matrices019_refute : ¬ (∀ a b c d : Int, a*a + b*c + (a+d)*a + (a*d - b*c) = 0) := by intro h; have := h 1 0 0 1; omega
#print axioms matrices019_refute

theorem matrices020_refute : ¬ (∀ a b c d : Int, (a*a + b*c)*(c*b + d*d) - (a*b + b*d)*(c*a + d*c) = a*d - b*c) := by intro h; exact absurd (h 2 0 0 2) (by decide)
#print axioms matrices020_refute

theorem matrices021_cert : (∀ a b c d e f g h : Int, (a+e)+(d+h) = (a+d)+(e+h)) := by intro a b c d e f g h; omega
#print axioms matrices021_cert

theorem matrices022_cert : (∀ a b c d k : Int, (k*a)+(k*d) = k*(a+d)) := by intro a b c d k; grind
#print axioms matrices022_cert

theorem matrices023_cert : (∀ a b c d e f g h : Int, (a*e+b*g)+(c*f+d*h) = (e*a+f*c)+(g*b+h*d)) := by intro a b c d e f g h; grind
#print axioms matrices023_cert

theorem matrices024_cert : (∀ a b c d e f g h : Int, ((a*e+b*g)-(e*a+f*c)) + ((c*f+d*h)-(g*b+h*d)) = 0) := by intro a b c d e f g h; grind
#print axioms matrices024_cert

theorem matrices025_cert : (∀ a b c d : Int, (a*a+b*c)+(c*b+d*d) = (a+d)*(a+d) - 2*(a*d-b*c)) := by intro a b c d; grind
#print axioms matrices025_cert

theorem matrices026_refute : ¬ (∀ a b c d e f g h : Int, (a*e+b*g)+(c*f+d*h) = (a+d)*(e+h)) := by intro h; exact absurd (h 1 0 0 0 0 0 0 1) (by decide)
#print axioms matrices026_refute

theorem matrices027_refute : ¬ (∀ a b c d e f g h : Int, (a*e+b*g)+(c*f+d*h) = (a+d)+(e+h)) := by intro h; exact absurd (h 1 0 0 1 1 0 0 1) (by decide)
#print axioms matrices027_refute

theorem matrices028_refute : ¬ (∀ a b c d : Int, (a*a+b*c)+(c*b+d*d) = (a+d)*(a+d)) := by intro h; have := h 1 0 0 1; omega
#print axioms matrices028_refute

theorem matrices029_refute : ¬ (∀ a b c d k : Int, (k*a)+(k*d) = k*k*(a+d)) := by intro h; have := h 1 0 0 1 2; omega
#print axioms matrices029_refute

theorem matrices030_refute : ¬ (∀ a b c d : Int, d + a = -(a+d)) := by intro h; have := h 1 0 0 1; omega
#print axioms matrices030_refute

theorem matrices031_cert : (∀ a b c d : Int, a*1 + b*0 = a ∧ a*0 + b*1 = b ∧ c*1 + d*0 = c ∧ c*0 + d*1 = d) := by intro a b c d; simp
#print axioms matrices031_cert

theorem matrices032_cert : (∀ a b c d e f g h p q r s : Int, (a*e + b*g)*p + (a*f + b*h)*r = a*(e*p + f*r) + b*(g*p + h*r)) := by intro a b c d e f g h p q r s; grind
#print axioms matrices032_cert

theorem matrices033_cert : (∀ a b c d e f g h : Int, a*e + b*g = e*a + g*b) := by intro a b c d e f g h; grind
#print axioms matrices033_cert

theorem matrices034_cert : (∀ a b c d e f g h p q r s : Int, c*(e+p) + d*(g+r) = (c*e + d*g) + (c*p + d*r)) := by intro a b c d e f g h p q r s; grind
#print axioms matrices034_cert

theorem matrices035_cert : (∀ a b d e f h : Int, (0:Int)*e + d*0 = 0) := by intro a b d e f h; simp
#print axioms matrices035_cert

theorem matrices036_refute : ¬ (∀ a b c d e f g h : Int, a*e + b*g = e*a + f*c) := by intro h; have := h 0 1 0 0 0 0 1 0; omega
#print axioms matrices036_refute

theorem matrices037_refute : ¬ (∀ a b c d e f g h : Int, a*e + b*g = a*e + c*f) := by intro h; have := h 0 1 0 0 0 0 1 0; omega
#print axioms matrices037_refute

theorem matrices038_refute : ¬ (∀ a b c d : Int, a*a+b*c=0 → a*b+b*d=0 → c*a+d*c=0 → c*b+d*d=0 → a=0 ∧ b=0 ∧ c=0 ∧ d=0) := by intro h; have hb := (h 0 1 0 0 (by decide) (by decide) (by decide) (by decide)).2.1; omega
#print axioms matrices038_refute

theorem matrices039_refute : ¬ (∀ a b c d : Int, a*a+b*c=1 → a*b+b*d=0 → c*a+d*c=0 → c*b+d*d=1 → a=1 ∧ b=0 ∧ c=0 ∧ d=1) := by intro h; have hd := (h 1 0 0 (-1) (by decide) (by decide) (by decide) (by decide)).2.2.2; omega
#print axioms matrices039_refute

theorem matrices040_refute : ¬ (∀ a b c d e f g h : Int, (a+e)*(a+e) + (b+f)*(c+g) = (a*a+b*c) + (e*e+f*g)) := by intro h; have := h 1 0 0 1 1 0 0 1; omega
#print axioms matrices040_refute

theorem matrices041_cert : (∀ a b c d x y u v : Int, ((a*(x+u)+b*(y+v), c*(x+u)+d*(y+v)) : Int × Int) = (a*x+b*y + (a*u+b*v), c*x+d*y + (c*u+d*v))) := by intro a b c d x y u v; simp only [Prod.mk.injEq]; constructor <;> grind
#print axioms matrices041_cert

theorem matrices042_cert : (∀ a b c d k x y : Int, ((a*(k*x)+b*(k*y), c*(k*x)+d*(k*y)) : Int × Int) = (k*(a*x+b*y), k*(c*x+d*y))) := by intro a b c d k x y; simp only [Prod.mk.injEq]; constructor <;> grind
#print axioms matrices042_cert

theorem matrices043_cert : (∀ a b c d x y u v : Int, ((a*(x-u)+b*(y-v), c*(x-u)+d*(y-v)) : Int × Int) = (a*x+b*y - (a*u+b*v), c*x+d*y - (c*u+d*v))) := by intro a b c d x y u v; simp only [Prod.mk.injEq]; constructor <;> grind
#print axioms matrices043_cert

theorem matrices044_cert : (∀ a b c d : Int, ((a*0+b*0, c*0+d*0) : Int × Int) = (0,0)) := by intro a b c d; simp
#print axioms matrices044_cert

theorem matrices045_cert : (∀ a b c d e f g h x y : Int, a*(e*x+f*y)+b*(g*x+h*y) = (a*e+b*g)*x + (a*f+b*h)*y) := by intro a b c d e f g h x y; grind
#print axioms matrices045_cert

theorem matrices046_refute : ¬ (∀ a b c d e f g h x y : Int, a*(e*x+f*y)+b*(g*x+h*y) = e*(a*x+b*y)+f*(c*x+d*y)) := by intro h; have := h 0 1 0 0 0 0 1 0 1 0; omega
#print axioms matrices046_refute

theorem matrices047_refute : ¬ (∀ a b c d e f g h x y : Int, a*(e*x+f*y)+b*(g*x+h*y) = (a*e+b*h)*x + (a*f+b*g)*y) := by intro h; have := h 1 1 0 1 0 1 1 0 1 0; omega
#print axioms matrices047_refute

theorem matrices048_refute : ¬ (∀ a b c d x y u v : Int, a*x+b*y = a*u+b*v → c*x+d*y = c*u+d*v → x=u ∧ y=v) := by intro h; have := h 0 0 0 0 0 0 1 1 (by decide) (by decide); omega
#print axioms matrices048_refute

theorem matrices049_refute : ¬ (∀ a b c d p q : Int, ∃ x y : Int, a*x+b*y=p ∧ c*x+d*y=q) := by intro h; rcases h 0 0 0 0 1 0 with ⟨x, y, hx, hy⟩; omega
#print axioms matrices049_refute

theorem matrices050_refute : ¬ (∀ a b c d x y : Int, a*(2*x)+b*(2*y) = 4*(a*x+b*y)) := by intro h; have := h 1 0 0 1 1 0; omega
#print axioms matrices050_refute

theorem matrices051_cert : (∀ a b c d : Int, (∀ x y : Int, a*x+b*y=0 → c*x+d*y=0 → x=0 ∧ y=0) → ∀ x y u v : Int, a*x+b*y = a*u+b*v → c*x+d*y = c*u+d*v → x=u ∧ y=v) := by
  intro a b c d hk x y u v h1 h2
  have hdx : a*(x-u)+b*(y-v)=0 := by grind
  have hdy : c*(x-u)+d*(y-v)=0 := by grind
  have := hk (x-u) (y-v) hdx hdy
  constructor <;> omega
#print axioms matrices051_cert

theorem matrices052_cert : (∀ a b c d x y u v : Int, a*x+b*y=0 → c*x+d*y=0 → a*u+b*v=0 → c*u+d*v=0 → a*(x+u)+b*(y+v)=0 ∧ c*(x+u)+d*(y+v)=0) := by intro a b c d x y u v h1 h2 h3 h4; grind
#print axioms matrices052_cert

theorem matrices053_cert : (∀ a b c d x y : Int, a*x+b*y=0 → c*x+d*y=0 → a*(-x)+b*(-y)=0 ∧ c*(-x)+d*(-y)=0) := by intro a b c d x y h1 h2; grind
#print axioms matrices053_cert

theorem matrices054_cert : (∀ a b c d e f g h : Int, (∀ x y u v : Int, a*x+b*y=a*u+b*v → c*x+d*y=c*u+d*v → x=u ∧ y=v) → (∀ x y u v : Int, e*x+f*y=e*u+f*v → g*x+h*y=g*u+h*v → x=u ∧ y=v) → ∀ x y u v : Int, a*(e*x+f*y)+b*(g*x+h*y) = a*(e*u+f*v)+b*(g*u+h*v) → c*(e*x+f*y)+d*(g*x+h*y) = c*(e*u+f*v)+d*(g*u+h*v) → x=u ∧ y=v) := by
  intro a b c d e f g h hT hS x y u v h1 h2
  have hTpair := hT (e*x+f*y) (g*x+h*y) (e*u+f*v) (g*u+h*v) h1 h2
  exact hS x y u v hTpair.1 hTpair.2
#print axioms matrices054_cert

theorem matrices055_cert : (∀ a b c d : Int, a*d - b*c ≠ 0 → ∀ x y u v : Int, a*x+b*y = a*u+b*v → c*x+d*y = c*u+d*v → x=u ∧ y=v) := by
  intro a b c d hdet x y u v h1 h2
  have hdx : (a*d - b*c)*(x-u) = 0 := by grind
  have hdy : (a*d - b*c)*(y-v) = 0 := by grind
  have hxu : x-u = 0 := by
    rcases Int.mul_eq_zero.mp hdx with h | h
    · exact absurd h hdet
    · exact h
  have hyv : y-v = 0 := by
    rcases Int.mul_eq_zero.mp hdy with h | h
    · exact absurd h hdet
    · exact h
  constructor <;> omega
#print axioms matrices055_cert

theorem matrices056_refute : ¬ (∀ a b c d : Int, (∀ x y : Int, a*x+b*y=0 → c*x+d*y=0 → x=0 ∧ y=0) → ∀ p q : Int, ∃ x y : Int, a*x+b*y=p ∧ c*x+d*y=q) := by
  intro h
  have hinj : ∀ x y : Int, 2*x+0*y=0 → 0*x+2*y=0 → x=0 ∧ y=0 := by
    intro x y h1 h2; constructor <;> omega
  rcases h 2 0 0 2 hinj 1 0 with ⟨x, y, hx, hy⟩
  omega
#print axioms matrices056_refute

theorem matrices057_refute : ¬ (∀ a b c d : Int, a*d - b*c = 0 → ∀ x y : Int, a*x+b*y=0 ∧ c*x+d*y=0) := by intro h; have := (h 1 0 0 0 (by decide) 1 1).1; omega
#print axioms matrices057_refute

theorem matrices058_refute : ¬ (∀ a b c d : Int, (∀ x y u v : Int, a*x+b*y=a*u+b*v → c*x+d*y=c*u+d*v → x=u ∧ y=v) → a*d - b*c = 1 ∨ a*d - b*c = -1) := by
  intro h
  have hinj : ∀ x y u v : Int, 2*x+0*y=2*u+0*v → 0*x+2*y=0*u+2*v → x=u ∧ y=v := by
    intro x y u v h1 h2; constructor <;> omega
  have := h 2 0 0 2 hinj
  omega
#print axioms matrices058_refute

theorem matrices059_refute : ¬ (∀ a b c d : Int, ∃ x y : Int, a*x+b*y=0 ∧ c*x+d*y=0 ∧ (x ≠ 0 ∨ y ≠ 0)) := by
  intro h
  rcases h 1 0 0 1 with ⟨x, y, hx, hy, hnz⟩
  have hx0 : x = 0 := by omega
  have hy0 : y = 0 := by omega
  rcases hnz with h | h <;> omega
#print axioms matrices059_refute

theorem matrices060_refute : ¬ (∀ a b c d e f g h x y : Int, a*(e*x+f*y)+b*(g*x+h*y)=0 → e*x+f*y=0 ∧ a*x+b*y=0) := by intro h; have hw := h 0 1 0 0 1 0 0 1 1 0 (by decide); omega
#print axioms matrices060_refute

theorem matrices061_cert : (∀ a b c d : Int, a*d + b*(-c) = a*d - b*c ∧ a*(-b)+b*a = 0 ∧ c*d+d*(-c)=0 ∧ c*(-b)+d*a = a*d-b*c) := by intro a b c d; grind
#print axioms matrices061_cert

theorem matrices062_cert : (∀ a b c d : Int, a*d-b*c=1 → a*d + b*(-c) = 1 ∧ a*(-b)+b*a = 0 ∧ c*d+d*(-c)=0 ∧ c*(-b)+d*a = 1) := by intro a b c d h; grind
#print axioms matrices062_cert

theorem matrices063_cert : (∀ a b c d : Int, a*d-b*c = -1 → a*(-d) + b*c = 1 ∧ a*b + b*(-a) = 0 ∧ c*(-d) + d*c = 0 ∧ c*b + d*(-a) = 1) := by intro a b c d h; grind
#print axioms matrices063_cert

theorem matrices064_cert : (∀ a b c d : Int, a*d-b*c=1 → d*a - (-b)*(-c) = 1) := by intro a b c d h; grind
#print axioms matrices064_cert

theorem matrices065_cert : (∀ a b c d x y : Int, a*d-b*c=1 → a*(d*x+(-b)*y)+b*((-c)*x+a*y) = x) := by intro a b c d x y h; grind
#print axioms matrices065_cert

theorem matrices066_refute : ¬ (∀ a b c d : Int, a*d - b*c ≠ 0 → ∃ e f g h : Int, a*e+b*g=1 ∧ a*f+b*h=0 ∧ c*e+d*g=0 ∧ c*f+d*h=1) := by intro h; rcases h 2 0 0 2 (by decide) with ⟨e, f, g, hh, h1, h2, h3, h4⟩; omega
#print axioms matrices066_refute

theorem matrices067_refute : ¬ (∀ a b c d : Int, (∃ e f g h : Int, a*e+b*g=1 ∧ a*f+b*h=0 ∧ c*e+d*g=0 ∧ c*f+d*h=1) → a*d-b*c=1) := by
  intro h
  have hdet := h 0 1 1 0 ⟨0, 1, 1, 0, by decide, by decide, by decide, by decide⟩
  omega
#print axioms matrices067_refute

theorem matrices068_refute : ¬ (∀ a b c d : Int, a*d-b*c = -1 → a*d + b*(-c) = 1 ∧ a*(-b)+b*a = 0 ∧ c*d+d*(-c)=0 ∧ c*(-b)+d*a = 1) := by intro h; have := (h 0 1 1 0 (by decide)).1; omega
#print axioms matrices068_refute

theorem matrices069_refute : ¬ (∀ a b c d : Int, a*d-b*c=1 → a=d ∧ b=-b ∧ c=-c ∧ d=a) := by intro h; have hb := (h 1 1 0 1 (by decide)).2.1; omega
#print axioms matrices069_refute

theorem matrices070_refute : ¬ (∀ a b c d : Int, a*d-b*c=1 → -b = -c) := by intro h; have := h 1 1 0 1 (by decide); omega
#print axioms matrices070_refute

theorem matrices071_cert : (let mul : (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) := fun A B i j => A i 0 * B 0 j + A i 1 * B 1 j; let S : Fin 2 → Fin 2 → Int := (fun i j : Fin 2 => if i = 0 then (if j = 0 then 1 else 1) else (if j = 0 then 0 else 1)); ∀ i j : Fin 2, mul S S i j = (if i = 0 then (if j = 0 then 1 else 2) else (if j = 0 then 0 else 1))) := by decide
#print axioms matrices071_cert

theorem matrices072_cert : (let mul : (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) := fun A B i j => A i 0 * B 0 j + A i 1 * B 1 j; let R : Fin 2 → Fin 2 → Int := (fun i j : Fin 2 => if i = 0 then (if j = 0 then 1 else 0) else (if j = 0 then 0 else -1)); ∀ i j : Fin 2, mul R R i j = (if i = j then 1 else 0)) := by decide
#print axioms matrices072_cert

theorem matrices073_cert : (let mul : (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) := fun A B i j => A i 0 * B 0 j + A i 1 * B 1 j; let J : Fin 2 → Fin 2 → Int := (fun i j : Fin 2 => if i = 0 then (if j = 0 then 0 else -1) else (if j = 0 then 1 else 0)); ∀ i j : Fin 2, mul J J i j = (if i = j then -1 else 0)) := by decide
#print axioms matrices073_cert

theorem matrices074_cert : (let mul : (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) := fun A B i j => A i 0 * B 0 j + A i 1 * B 1 j; let N : Fin 2 → Fin 2 → Int := (fun i j : Fin 2 => if i = 0 then (if j = 0 then 0 else 1) else (if j = 0 then 0 else 0)); ∀ i j : Fin 2, mul N N i j = 0) := by decide
#print axioms matrices074_cert

theorem matrices075_cert : (let mul : (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) := fun A B i j => A i 0 * B 0 j + A i 1 * B 1 j; let P : Fin 2 → Fin 2 → Int := (fun i j : Fin 2 => if i = 0 then (if j = 0 then 1 else 0) else (if j = 0 then 0 else 0)); let Q : Fin 2 → Fin 2 → Int := (fun i j : Fin 2 => if i = 0 then (if j = 0 then 0 else 0) else (if j = 0 then 0 else 1)); (∀ i j : Fin 2, mul P Q i j = 0) ∧ (∀ i j : Fin 2, P i j + Q i j = (if i = j then 1 else 0))) := by decide
#print axioms matrices075_cert

theorem matrices076_refute : ¬ (let mul : (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) := fun A B i j => A i 0 * B 0 j + A i 1 * B 1 j; let A : Fin 2 → Fin 2 → Int := (fun i j : Fin 2 => if i = 0 then (if j = 0 then 0 else 1) else (if j = 0 then 0 else 0)); let B : Fin 2 → Fin 2 → Int := (fun i j : Fin 2 => if i = 0 then (if j = 0 then 0 else 0) else (if j = 0 then 1 else 0)); ∀ i j : Fin 2, mul A B i j = mul B A i j) := by decide
#print axioms matrices076_refute

theorem matrices077_refute : ¬ (let mul : (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) := fun A B i j => A i 0 * B 0 j + A i 1 * B 1 j; let S : Fin 2 → Fin 2 → Int := (fun i j : Fin 2 => if i = 0 then (if j = 0 then 1 else 1) else (if j = 0 then 0 else 1)); ∀ i j : Fin 2, mul S S i j = (if i = j then 1 else 0)) := by decide
#print axioms matrices077_refute

theorem matrices078_refute : ¬ (let mul : (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) := fun A B i j => A i 0 * B 0 j + A i 1 * B 1 j; let J : Fin 2 → Fin 2 → Int := (fun i j : Fin 2 => if i = 0 then (if j = 0 then 0 else -1) else (if j = 0 then 1 else 0)); ∀ i j : Fin 2, mul (mul J J) J i j = (if i = j then 1 else 0)) := by decide
#print axioms matrices078_refute

theorem matrices079_refute : ¬ (let mul : (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) → (Fin 2 → Fin 2 → Int) := fun A B i j => A i 0 * B 0 j + A i 1 * B 1 j; let N : Fin 2 → Fin 2 → Int := (fun i j : Fin 2 => if i = 0 then (if j = 0 then 0 else 1) else (if j = 0 then 0 else 0)); ∀ i j : Fin 2, mul N N i j = N i j) := by decide
#print axioms matrices079_refute

theorem matrices080_refute : ¬ (let det : (Fin 2 → Fin 2 → Int) → Int := fun A => A 0 0 * A 1 1 - A 0 1 * A 1 0; let A : Fin 2 → Fin 2 → Int := (fun i j : Fin 2 => if i = 0 then (if j = 0 then 0 else 1) else (if j = 0 then 1 else 0)); det A = 1) := by decide
#print axioms matrices080_refute

theorem matrices081_cert : (let det : (Fin 3 → Fin 3 → Int) → Int := fun M => M 0 0 * (M 1 1 * M 2 2 - M 1 2 * M 2 1) - M 0 1 * (M 1 0 * M 2 2 - M 1 2 * M 2 0) + M 0 2 * (M 1 0 * M 2 1 - M 1 1 * M 2 0); let tr : (Fin 3 → Fin 3 → Int) → Int := fun M => M 0 0 + M 1 1 + M 2 2; let I3 : Fin 3 → Fin 3 → Int := (fun i j : Fin 3 => if i = 0 then (if j = 0 then 1 else if j = 1 then 0 else 0) else if i = 1 then (if j = 0 then 0 else if j = 1 then 1 else 0) else (if j = 0 then 0 else if j = 1 then 0 else 1)); det I3 = 1 ∧ tr I3 = 3) := by decide
#print axioms matrices081_cert

theorem matrices082_cert : (∀ k : Int, (fun M : Fin 3 → Fin 3 → Int => M 0 0 + M 1 1 + M 2 2) (fun i j : Fin 3 => if i = j then k else 0) = 3*k) := by intro k; simp; omega
#print axioms matrices082_cert

theorem matrices083_cert : (let det : (Fin 3 → Fin 3 → Int) → Int := fun M => M 0 0 * (M 1 1 * M 2 2 - M 1 2 * M 2 1) - M 0 1 * (M 1 0 * M 2 2 - M 1 2 * M 2 0) + M 0 2 * (M 1 0 * M 2 1 - M 1 1 * M 2 0); let U : Fin 3 → Fin 3 → Int := (fun i j : Fin 3 => if i = 0 then (if j = 0 then 1 else if j = 1 then 1 else 1) else if i = 1 then (if j = 0 then 0 else if j = 1 then 1 else 1) else (if j = 0 then 0 else if j = 1 then 0 else 1)); det U = 1) := by decide
#print axioms matrices083_cert

theorem matrices084_cert : (let mul : (Fin 3 → Fin 3 → Int) → (Fin 3 → Fin 3 → Int) → (Fin 3 → Fin 3 → Int) := fun A B i j => A i 0 * B 0 j + A i 1 * B 1 j + A i 2 * B 2 j; let N3 : Fin 3 → Fin 3 → Int := (fun i j : Fin 3 => if i = 0 then (if j = 0 then 0 else if j = 1 then 1 else 0) else if i = 1 then (if j = 0 then 0 else if j = 1 then 0 else 1) else (if j = 0 then 0 else if j = 1 then 0 else 0)); ∀ i j : Fin 3, mul (mul N3 N3) N3 i j = 0) := by decide
#print axioms matrices084_cert

theorem matrices085_cert : (let mul : (Fin 3 → Fin 3 → Int) → (Fin 3 → Fin 3 → Int) → (Fin 3 → Fin 3 → Int) := fun A B i j => A i 0 * B 0 j + A i 1 * B 1 j + A i 2 * B 2 j; let det : (Fin 3 → Fin 3 → Int) → Int := fun M => M 0 0 * (M 1 1 * M 2 2 - M 1 2 * M 2 1) - M 0 1 * (M 1 0 * M 2 2 - M 1 2 * M 2 0) + M 0 2 * (M 1 0 * M 2 1 - M 1 1 * M 2 0); let C : Fin 3 → Fin 3 → Int := (fun i j : Fin 3 => if i = 0 then (if j = 0 then 0 else if j = 1 then 1 else 0) else if i = 1 then (if j = 0 then 0 else if j = 1 then 0 else 1) else (if j = 0 then 1 else if j = 1 then 0 else 0)); (∀ i j : Fin 3, mul (mul C C) C i j = (if i = j then 1 else 0)) ∧ det C = 1) := by decide
#print axioms matrices085_cert

theorem matrices086_refute : ¬ (let mul : (Fin 3 → Fin 3 → Int) → (Fin 3 → Fin 3 → Int) → (Fin 3 → Fin 3 → Int) := fun A B i j => A i 0 * B 0 j + A i 1 * B 1 j + A i 2 * B 2 j; let N3 : Fin 3 → Fin 3 → Int := (fun i j : Fin 3 => if i = 0 then (if j = 0 then 0 else if j = 1 then 1 else 0) else if i = 1 then (if j = 0 then 0 else if j = 1 then 0 else 1) else (if j = 0 then 0 else if j = 1 then 0 else 0)); ∀ i j : Fin 3, mul N3 N3 i j = 0) := by decide
#print axioms matrices086_refute

theorem matrices087_refute : ¬ (let det : (Fin 3 → Fin 3 → Int) → Int := fun M => M 0 0 * (M 1 1 * M 2 2 - M 1 2 * M 2 1) - M 0 1 * (M 1 0 * M 2 2 - M 1 2 * M 2 0) + M 0 2 * (M 1 0 * M 2 1 - M 1 1 * M 2 0); let C : Fin 3 → Fin 3 → Int := (fun i j : Fin 3 => if i = 0 then (if j = 0 then 0 else if j = 1 then 1 else 0) else if i = 1 then (if j = 0 then 0 else if j = 1 then 0 else 1) else (if j = 0 then 1 else if j = 1 then 0 else 0)); det C = -1) := by decide
#print axioms matrices087_refute

theorem matrices088_refute : ¬ (let mul : (Fin 3 → Fin 3 → Int) → (Fin 3 → Fin 3 → Int) → (Fin 3 → Fin 3 → Int) := fun A B i j => A i 0 * B 0 j + A i 1 * B 1 j + A i 2 * B 2 j; let U : Fin 3 → Fin 3 → Int := (fun i j : Fin 3 => if i = 0 then (if j = 0 then 1 else if j = 1 then 1 else 1) else if i = 1 then (if j = 0 then 0 else if j = 1 then 1 else 1) else (if j = 0 then 0 else if j = 1 then 0 else 1)); ∀ i j : Fin 3, mul U U i j = (if i = j then 1 else 0)) := by decide
#print axioms matrices088_refute

theorem matrices089_refute : ¬ (let det : (Fin 3 → Fin 3 → Int) → Int := fun M => M 0 0 * (M 1 1 * M 2 2 - M 1 2 * M 2 1) - M 0 1 * (M 1 0 * M 2 2 - M 1 2 * M 2 0) + M 0 2 * (M 1 0 * M 2 1 - M 1 1 * M 2 0); let D : Fin 3 → Fin 3 → Int := (fun i j : Fin 3 => if i = 0 then (if j = 0 then 1 else if j = 1 then 0 else 0) else if i = 1 then (if j = 0 then 0 else if j = 1 then 2 else 0) else (if j = 0 then 0 else if j = 1 then 0 else 3)); det D = 1) := by decide
#print axioms matrices089_refute

theorem matrices090_refute : ¬ (let det : (Fin 3 → Fin 3 → Int) → Int := fun M => M 0 0 * (M 1 1 * M 2 2 - M 1 2 * M 2 1) - M 0 1 * (M 1 0 * M 2 2 - M 1 2 * M 2 0) + M 0 2 * (M 1 0 * M 2 1 - M 1 1 * M 2 0); let A : Fin 3 → Fin 3 → Int := (fun i j : Fin 3 => if i = 0 then (if j = 0 then 1 else if j = 1 then 1 else 1) else if i = 1 then (if j = 0 then 1 else if j = 1 then 1 else 1) else (if j = 0 then 1 else if j = 1 then 1 else 1)); det A = 1) := by decide
#print axioms matrices090_refute

theorem matrices091_cert : (∀ x y : Int, ((fun p : Int × Int => (p.2, p.1)) ((fun p : Int × Int => (p.2, p.1)) (x, y)) : Int × Int) = (x, y)) := by intro x y; rfl
#print axioms matrices091_cert

theorem matrices092_cert : (∀ x y : Int, ((fun p : Int × Int => (p.1 + p.2, p.2)) ((fun p : Int × Int => (p.1 - p.2, p.2)) (x, y)) : Int × Int) = (x, y)) := by intro x y; grind
#print axioms matrices092_cert

theorem matrices093_cert : (∀ x y : Int, ((fun p : Int × Int => (p.1, 0)) ((fun p : Int × Int => (p.1, 0)) (x, y)) : Int × Int) = (x, 0)) := by intro x y; rfl
#print axioms matrices093_cert

theorem matrices094_cert : (∀ x y : Int, ((fun p : Int × Int => (p.2, 0)) ((fun p : Int × Int => (p.2, 0)) (x, y)) : Int × Int) = (0, 0)) := by intro x y; rfl
#print axioms matrices094_cert

theorem matrices095_cert : (∀ x y : Int, ((fun p : Int × Int => (-p.2, p.1)) ((fun p : Int × Int => (-p.2, p.1)) (x, y)) : Int × Int) = (-x, -y)) := by intro x y; rfl
#print axioms matrices095_cert

theorem matrices096_refute : ¬ (∃ x y : Int, ((-y, x) : Int × Int) = (x, y) ∧ (x ≠ 0 ∨ y ≠ 0)) := by
  intro h
  rcases h with ⟨x, y, hxy, hnz⟩
  have h1 : -y = x := by simpa using congrArg Prod.fst hxy
  have h2 : x = y := by simpa using congrArg Prod.snd hxy
  omega
#print axioms matrices096_refute

theorem matrices097_refute : ¬ (∀ x y : Int, x + y = x) := by intro h; have := h 0 1; omega
#print axioms matrices097_refute

theorem matrices098_refute : ¬ (∀ x y u v : Int, ((x, 0) : Int × Int) = (u, 0) → x = u ∧ y = v) := by intro h; have := h 0 0 0 1 (by decide); omega
#print axioms matrices098_refute

theorem matrices099_refute : ¬ (∀ x y : Int, ((y, 0) : Int × Int) = (0, 0)) := by intro h; have := h 0 1; simp only [Prod.mk.injEq] at this; omega
#print axioms matrices099_refute

theorem matrices100_refute : ¬ (∀ x y : Int, ((fun p : Int × Int => (-p.2, p.1)) ((fun p : Int × Int => (-p.2, p.1)) (x, y)) : Int × Int) = (x, y)) := by intro h; have := h 1 0; simp only [Prod.mk.injEq] at this; omega
#print axioms matrices100_refute

