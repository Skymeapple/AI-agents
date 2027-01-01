import Mathlib.LinearAlgebra.BilinearForm.Orthogonal
import Mathlib.LinearAlgebra.Transvection.Basic
import Mathlib.LinearAlgebra.Eigenspace.Zero
import Mathlib.LinearAlgebra.Charpoly.Basic
import Mathlib.Tactic

/-! # The Cartan-Dieudonné theorem -/

open Module LinearMap

namespace Thousand.AlgebraCartanDieudonne

section Basics

variable {K V : Type*} [Field K] [AddCommGroup V] [Module K V] (b : LinearMap.BilinForm K V)

/-- The reflection `x ↦ x - 2 b(v, x) / b(v, v) • v` in the hyperplane orthogonal to `v`. -/
def refl (v : V) : V →ₗ[K] V where
  toFun x := x - (2 * b v x / b v v) • v
  map_add' x y := by
    rw [map_add, mul_add, add_div, add_smul]; abel
  map_smul' c x := by
    rw [map_smul, smul_eq_mul, RingHom.id_apply, smul_sub, smul_smul]
    congr 2; ring

theorem refl_apply (v x : V) : refl b v x = x - (2 * b v x / b v v) • v := rfl

/-- A linear map that preserves the form `b`. -/
def IsIsometry (σ : V →ₗ[K] V) : Prop := ∀ x y, b (σ x) (σ y) = b x y

variable {b} (hs : ∀ x y, b x y = b y x)
include hs

theorem refl_isometry {v : V} (hv : b v v ≠ 0) : IsIsometry b (refl b v) := by
  intro x y
  simp only [refl_apply, map_sub, map_smul, LinearMap.sub_apply, LinearMap.smul_apply, smul_eq_mul]
  rw [hs x v]; field_simp; ring

omit hs in
theorem refl_refl {v : V} (hv : b v v ≠ 0) (x : V) : refl b v (refl b v x) = x := by
  simp only [refl_apply, map_sub, map_smul, smul_eq_mul]
  rw [show 2 * b v v / b v v = 2 by field_simp]
  module

omit hs in
theorem refl_fix {v x : V} (h : b v x = 0) : refl b v x = x := by simp [refl_apply, h]

/-- The reflection in `u - w` maps `u` to `w` if `u` and `w` have the same length. -/
theorem refl_sub {u w : V} (h : b u u = b w w) (hv : b (u - w) (u - w) ≠ 0) :
    refl b (u - w) u = w := by
  have h1 : b (u - w) (u - w) = 2 * b (u - w) u := by
    simp only [map_sub, LinearMap.sub_apply]; rw [hs u w, ← h]; ring
  rw [refl_apply, ← h1, div_self hv, one_smul, sub_sub_cancel]

/-- Polarization: a symmetric form with `b x x = 0` on a subspace vanishes there. -/
theorem polarize (h2 : (2 : K) ≠ 0) {U : Submodule K V} (h : ∀ x ∈ U, b x x = 0) {x y : V}
    (hx : x ∈ U) (hy : y ∈ U) : b x y = 0 := by
  have h3 := h _ (U.add_mem hx hy)
  simp only [map_add, LinearMap.add_apply, h x hx, h y hy, hs y x] at h3
  have : 2 * b x y = 0 := by linear_combination h3
  exact (mul_eq_zero.1 this).resolve_left h2

omit hs in
theorem det_refl [FiniteDimensional K V] {v : V} (hv : b v v ≠ 0) :
    LinearMap.det (refl b v) = -1 := by
  have : refl b v = LinearMap.transvection (-(2 / b v v) • b v) v := by
    ext x
    rw [refl_apply, LinearMap.transvection.apply, LinearMap.smul_apply, smul_eq_mul, sub_eq_add_neg,
      ← neg_smul]
    congr 2; ring
  rw [this, LinearMap.transvection.det, LinearMap.smul_apply, smul_eq_mul]
  field_simp; ring

omit hs in
theorem comp_isometry {σ τ : V →ₗ[K] V} (h1 : IsIsometry b σ) (h2 : IsIsometry b τ) :
    IsIsometry b (σ * τ) := fun x y => by
  rw [Module.End.mul_apply, Module.End.mul_apply, h1, h2]

/-- If `σ` is an isometry that moves every anisotropic vector `x`, always by an isotropic vector
`σ x - x`, then the difference `σ y - y` is isotropic for all `y`. -/
theorem isotropic_diff (h2 : (2 : K) ≠ 0) (hb : b.Nondegenerate) {σ : V →ₗ[K] V}
    (hσ : IsIsometry b σ) (h : ∀ x, b x x ≠ 0 → b (σ x - x) (σ x - x) = 0) (y : V) :
    b (σ y - y) (σ y - y) = 0 := by
  by_cases hy : b y y = 0
  swap
  · exact h y hy
  have key (x : V) (h3 : b (y + x) (y + x) ≠ 0) (h4 : b (y - x) (y - x) ≠ 0) :
      b (σ y - y) (σ x - x) = 0 ∧
        b (σ y - y) (σ y - y) + b (σ x - x) (σ x - x) = 0 := by
    have h5 := h _ h3
    have h6 := h _ h4
    have e1 : σ (y + x) - (y + x) = (σ y - y) + (σ x - x) := by rw [map_add]; abel
    have e2 : σ (y - x) - (y - x) = (σ y - y) - (σ x - x) := by rw [map_sub]; abel
    rw [e1] at h5
    rw [e2] at h6
    generalize σ y - y = D at *
    generalize σ x - x = E at *
    simp only [map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply, hs E D] at h5 h6
    constructor
    · have : (2 * 2) * b D E = 0 := by linear_combination h5 - h6
      exact (mul_eq_zero.1 this).resolve_left (mul_ne_zero h2 h2)
    · have : 2 * (b D D + b E E) = 0 := by linear_combination h5 + h6
      exact (mul_eq_zero.1 this).resolve_left h2
  by_cases hex : ∃ x, b y x = 0 ∧ b x x ≠ 0
  · obtain ⟨x, hx, hxx⟩ := hex
    have h3 : b (y + x) (y + x) = b x x := by
      simp only [map_add, LinearMap.add_apply, hs x y, hx, hy]; ring
    have h4 : b (y - x) (y - x) = b x x := by
      simp only [map_sub, LinearMap.sub_apply, hs x y, hx, hy]; ring
    obtain ⟨-, h5⟩ := key x (by rwa [h3]) (by rwa [h4])
    rwa [h x hxx, add_zero] at h5
  push Not at hex
  by_cases hy0 : y = 0
  · simp [hy0]
  -- now `y` and some `z` span a hyperbolic plane, and this plane is the whole space
  obtain ⟨z₁, hz₁⟩ : ∃ z, b y z ≠ 0 := by
    by_contra hc; push Not at hc; exact hy0 (hb.1 y hc)
  obtain ⟨z, hyz, hzz⟩ : ∃ z, b y z = 1 ∧ b z z = 0 := by
    let z₀ := (b y z₁)⁻¹ • z₁
    have h0 : b y z₀ = 1 := by simp [z₀, hz₁]
    refine ⟨z₀ - (b z₀ z₀ / 2) • y, ?_, ?_⟩
    · simp [h0, hy]
    · simp only [map_sub, map_smul, LinearMap.sub_apply, LinearMap.smul_apply, smul_eq_mul, hs z₀ y, h0,
        hy]
      field_simp; ring
  have hker (u t : V) (hu : b y u = 0) (ht : b y t = 0) : b u t = 0 :=
    polarize hs h2 (U := LinearMap.ker (b y)) (fun x hx => hex x hx) hu ht
  have hdec (w : V) : w = b z w • y + b y w • z := by
    rw [← sub_eq_zero]
    refine hb.1 _ fun t => ?_
    have h3 : b y (w - (b z w • y + b y w • z)) = 0 := by simp [hyz, hy]
    have h4 : b (w - (b z w • y + b y w • z)) z = 0 := by simp [hs w z, hyz, hzz]
    have h5 := hker _ (t - b y t • z) h3 (by simp [hyz])
    rw [map_sub, map_smul, h4, smul_zero, sub_zero] at h5
    exact h5
  obtain ⟨h5, h6⟩ := key z (by simp [hy, hzz, hs z y, hyz]; exact fun h => h2 (by rw [← h]; norm_num))
    (by simp [hy, hzz, hs z y, hyz]; exact fun h => h2 (by linear_combination -h))
  set α := b z (σ y)
  set β := b y (σ y)
  set γ := b z (σ z)
  set δ := b y (σ z)
  have hy' : σ y = α • y + β • z := hdec _
  have hz' : σ z = γ • y + δ • z := hdec _
  have e1 := hσ y y
  have e3 := hσ y z
  have hzy : b z y = 1 := by rw [hs, hyz]
  have hyy : b (σ y - y) (σ y - y) = -2 * β := by
    simp only [map_sub, LinearMap.sub_apply, hs (σ y) y, e1, hy]; ring
  simp only [map_sub, LinearMap.sub_apply, e3, hs (σ y) z, hyz] at h5
  change 1 - δ - (α - 1) = 0 at h5
  rw [hy'] at e1 e3
  rw [hz'] at e3
  simp only [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply, smul_eq_mul, hy, hyz, hzy, hzz]
    at e1 e3
  have h7 : 2 * (α * β) = 0 := by linear_combination e1
  rw [hyy]
  rcases mul_eq_zero.1 ((mul_eq_zero.1 h7).resolve_left h2) with h8 | h8
  · -- `α = 0` and then `δ = 2`
    have h9 : δ = 2 := by rw [h8] at h5; linear_combination -h5
    have e2 := hσ z z
    rw [hz'] at e2
    simp only [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply, smul_eq_mul, hy, hyz, hzy,
      hzz] at e2
    have h10 : γ = 0 := by
      have : (2 * 2) * γ = 0 := by rw [h9] at e2; linear_combination e2
      exact (mul_eq_zero.1 this).resolve_left (mul_ne_zero h2 h2)
    rw [h8, h10] at e3
    exact absurd e3 (by simp)
  · rw [h8, mul_zero]

/-- The exceptional case of the Cartan-Dieudonné theorem: an isometry that moves every anisotropic vector
by an isotropic one has determinant one, and the dimension is even. -/
theorem exceptional [FiniteDimensional K V] (h2 : (2 : K) ≠ 0) (hb : b.Nondegenerate) {σ : V →ₗ[K] V}
    (hσ : IsIsometry b σ) (h1 : ∀ x, b x x ≠ 0 → σ x ≠ x)
    (h : ∀ x, b x x ≠ 0 → b (σ x - x) (σ x - x) = 0) :
    LinearMap.det σ = 1 ∧ Even (finrank K V) := by
  have hrefl : b.IsRefl := fun x y hxy => by rw [hs, hxy]
  let N : V →ₗ[K] V := σ - LinearMap.id
  have hN (x : V) : N x = σ x - x := rfl
  let W : Submodule K V := LinearMap.range N
  have hW0 : ∀ x ∈ W, b x x = 0 := by
    rintro _ ⟨y, rfl⟩; exact isotropic_diff hs h2 hb hσ h y
  have hfix (x : V) (hx : x ∈ b.orthogonal W) : σ x = x := by
    rw [← sub_eq_zero]
    refine hb.1 _ fun y => ?_
    have h3 : b (σ x - x) (σ y - y) = 0 := polarize hs h2 hW0 ⟨x, rfl⟩ ⟨y, rfl⟩
    have h4 : b (σ y - y) x = 0 := hx _ ⟨y, rfl⟩
    rw [hs] at h4
    simp only [map_sub, LinearMap.sub_apply, hσ x y] at h3 h4 ⊢
    linear_combination -h4 - h3
  have hWW : W ≤ b.orthogonal W := fun x hx y hy => polarize hs h2 hW0 hy hx
  have hWW' : b.orthogonal W ≤ W := by
    intro x hx
    rw [← LinearMap.BilinForm.orthogonal_orthogonal hb hrefl W]
    intro y hy
    refine polarize hs h2 (fun z hz => ?_) hy hx
    by_contra hc
    exact h1 z hc (hfix z hz)
  have heq : b.orthogonal W = W := le_antisymm hWW' hWW
  constructor
  · have hnil : IsNilpotent (-N) := by
      refine ⟨2, LinearMap.ext fun x => ?_⟩
      have h3 : N (N x) = 0 := by
        rw [hN (N x), sub_eq_zero]; exact hfix _ (hWW ⟨x, rfl⟩)
      rw [pow_two, Module.End.mul_apply, LinearMap.neg_apply, LinearMap.neg_apply, map_neg, h3]
      simp
    have h3 := LinearMap.eval_charpoly (-N) (1 : K)
    rw [hnil.charpoly_eq_X_pow_finrank] at h3
    have h4 : (algebraMap K (Module.End K V)) 1 - -N = σ := by
      ext x; simp [hN]
    rw [h4] at h3
    simpa using h3.symm
  · have h3 := LinearMap.BilinForm.finrank_orthogonal hb W
    have h4 := W.finrank_le
    rw [heq] at h3
    exact ⟨finrank K W, by omega⟩

end Basics

section Main

variable {K : Type*} [Field K]

/-- `σ` is a product of at most `n` reflections. -/
def IsProd {V : Type*} [AddCommGroup V] [Module K V] (b : LinearMap.BilinForm K V) (σ : V →ₗ[K] V)
    (n : ℕ) : Prop :=
  ∃ l : List V, l.length ≤ n ∧ (∀ v ∈ l, b v v ≠ 0) ∧ σ = (l.map (refl b)).prod

universe u

theorem step_fix {n : ℕ}
    (ih : ∀ m < n, ∀ (V : Type u) [AddCommGroup V] [Module K V] [FiniteDimensional K V],
      finrank K V = m → ∀ b : LinearMap.BilinForm K V, b.Nondegenerate → (∀ x y, b x y = b y x) →
      ∀ σ, IsIsometry b σ → IsProd b σ m)
    (V : Type u) [AddCommGroup V] [Module K V] [FiniteDimensional K V] (hn : finrank K V = n)
    (b : LinearMap.BilinForm K V) (hb : b.Nondegenerate) (hs : ∀ x y, b x y = b y x) (σ : V →ₗ[K] V)
    (hσ : IsIsometry b σ) (x : V) (hx : b x x ≠ 0) (hfix : σ x = x) :
    ∃ m, m + 1 ≤ n ∧ IsProd b σ m := by
  let U : Submodule K V := LinearMap.ker (b x)
  have hU (y : V) : y ∈ U ↔ b x y = 0 := LinearMap.mem_ker
  have hlt : finrank K U < n := by
    rw [← hn]
    refine Submodule.finrank_lt fun h => hx ?_
    exact (hU x).1 (h ▸ Submodule.mem_top)
  have hmap : ∀ y ∈ U, σ y ∈ U := fun y hy => by
    rw [hU, ← hfix, hσ]; exact (hU y).1 hy
  have hb' : (b.restrict U).Nondegenerate := by
    have hleft : ∀ u : U, (∀ w : U, b u w = 0) → u = 0 := by
      intro u h
      refine Subtype.ext (hb.1 _ fun y => ?_)
      have h3 : y - (b x y / b x x) • x ∈ U := by rw [hU]; simp [hx]
      have h4 := h ⟨_, h3⟩
      have h5 : b u x = 0 := by rw [hs]; exact (hU _).1 u.2
      simpa [h5] using h4
    exact ⟨fun u h => hleft u h, fun u h => hleft u fun w => by rw [hs]; exact h w⟩
  obtain ⟨l, hl, hl0, hl1⟩ := ih _ hlt U rfl (b.restrict U) hb' (fun u w => hs _ _) (σ.restrict hmap)
    (fun u w => hσ _ _)
  refine ⟨_, hlt, l.map (↑), by simpa using hl, ?_, ?_⟩
  · intro v hv
    obtain ⟨w, hw, rfl⟩ := List.mem_map.1 hv
    exact hl0 w hw
  have hlift (l : List U) (u : U) :
      (((l.map (refl (b.restrict U))).prod u : U) : V) = ((l.map ((↑) : U → V)).map (refl b)).prod u := by
    induction l with
    | nil => rfl
    | cons a l ih =>
      simp only [List.map_cons, List.prod_cons, Module.End.mul_apply]
      rw [← ih]; rfl
  have hxl (l : List U) : ((l.map ((↑) : U → V)).map (refl b)).prod x = x := by
    induction l with
    | nil => rfl
    | cons a l ih =>
      simp only [List.map_cons, List.prod_cons, Module.End.mul_apply]
      rw [ih]; exact refl_fix (by rw [hs]; exact a.2)
  ext y
  have h3 : y - (b x y / b x x) • x ∈ U := by rw [hU]; simp [hx]
  have h4 : y = (y - (b x y / b x x) • x) + (b x y / b x x) • x := by abel
  rw [h4, map_add, map_add, map_smul, map_smul, hxl, hfix]
  congr 1
  rw [← hlift l ⟨_, h3⟩, ← hl1]; rfl

theorem isProd_of_finrank (h2 : (2 : K) ≠ 0) (n : ℕ) :
    ∀ (V : Type u) [AddCommGroup V] [Module K V] [FiniteDimensional K V],
      finrank K V = n → ∀ b : LinearMap.BilinForm K V, b.Nondegenerate → (∀ x y, b x y = b y x) →
      ∀ σ, IsIsometry b σ → IsProd b σ n := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro V _ _ _ hn b hb hs
  -- the cases where some anisotropic vector is fixed or moved by an anisotropic vector
  have good (σ : V →ₗ[K] V) (hσ : IsIsometry b σ)
      (h : (∃ x, b x x ≠ 0 ∧ σ x = x) ∨ ∃ x, b x x ≠ 0 ∧ b (σ x - x) (σ x - x) ≠ 0) :
      IsProd b σ n := by
    rcases h with ⟨x, hx, hfix⟩ | ⟨x, hx, hd⟩
    · obtain ⟨m, hm, l, hl, hl'⟩ := step_fix ih V hn b hb hs σ hσ x hx hfix
      exact ⟨l, by omega, hl'⟩
    · have h3 : refl b (σ x - x) (σ x) = x := refl_sub hs (hσ x x) hd
      obtain ⟨m, hm, l, hl, hl0, hl1⟩ := step_fix ih V hn b hb hs (refl b (σ x - x) * σ)
        (comp_isometry (refl_isometry hs hd) hσ) x hx h3
      refine ⟨(σ x - x) :: l, by simp; omega, List.forall_mem_cons.2 ⟨hd, hl0⟩, ?_⟩
      rw [List.map_cons, List.prod_cons, ← hl1]
      ext y; exact (refl_refl hd _).symm
  intro σ hσ
  by_cases h : (∃ x, b x x ≠ 0 ∧ σ x = x) ∨ ∃ x, b x x ≠ 0 ∧ b (σ x - x) (σ x - x) ≠ 0
  · exact good σ hσ h
  push Not at h
  obtain ⟨hdet, heven⟩ := exceptional hs h2 hb hσ h.1 h.2
  by_cases hv : ∃ v, b v v ≠ 0
  swap
  · push Not at hv
    refine ⟨[], Nat.zero_le _, by simp, LinearMap.ext fun x => ?_⟩
    have : x = 0 := hb.1 x fun y =>
      polarize hs h2 (U := ⊤) (fun z _ => hv z) Submodule.mem_top Submodule.mem_top
    simp [this]
  obtain ⟨v, hv⟩ := hv
  have hτ := comp_isometry (refl_isometry hs hv) hσ
  obtain ⟨l, hl, hl0, hl1⟩ := good (refl b v * σ) hτ (by
    by_contra hc
    push Not at hc
    have h3 := (exceptional hs h2 hb hτ hc.1 hc.2).1
    rw [map_mul, det_refl hv, hdet, mul_one] at h3
    exact h2 (by linear_combination -h3))
  have hprod : σ = ((v :: l).map (refl b)).prod := by
    rw [List.map_cons, List.prod_cons, ← hl1]
    ext y; exact (refl_refl hv _).symm
  have hdetl : ∀ l : List V, (∀ v ∈ l, b v v ≠ 0) →
      LinearMap.det (l.map (refl b)).prod = (-1) ^ l.length := by
    intro l
    induction l with
    | nil => intro _; simp
    | cons a l ih =>
      intro h
      rw [List.map_cons, List.prod_cons, map_mul, det_refl (h a (by simp)),
        ih fun w hw => h w (by simp [hw]), List.length_cons, pow_succ']
  have hall : ∀ w ∈ v :: l, b w w ≠ 0 := by simpa [hv] using hl0
  refine ⟨v :: l, ?_, hall, hprod⟩
  have h3 := hdetl _ hall
  rw [← hprod, hdet] at h3
  have h4 : Even (v :: l).length := by
    by_contra hc
    rw [(Nat.not_even_iff_odd.1 hc).neg_one_pow] at h3
    exact h2 (by linear_combination h3)
  rw [hn] at heven
  rw [List.length_cons] at h4 ⊢
  obtain ⟨p, hp⟩ := h4
  obtain ⟨q, hq⟩ := heven
  omega

/-- Q2540738, **Cartan-Dieudonné theorem**: let `V` be a vector space of finite dimension `n` over a field
of characteristic different from two, with a nondegenerate symmetric bilinear form `b`. Then every linear
map that preserves `b` is a composition of at most `n` reflections
`x ↦ x - 2 b(v, x) / b(v, v) • v` with `b(v, v) ≠ 0`. -/
theorem cartan_dieudonne {V : Type*} [AddCommGroup V] [Module K V] [FiniteDimensional K V]
    (h2 : (2 : K) ≠ 0) (b : LinearMap.BilinForm K V) (hb : b.Nondegenerate) (hs : b.IsSymm)
    (σ : V →ₗ[K] V) (hσ : ∀ x y, b (σ x) (σ y) = b x y) :
    ∃ l : List V, l.length ≤ finrank K V ∧ (∀ v ∈ l, b v v ≠ 0) ∧ σ = (l.map (refl b)).prod :=
  isProd_of_finrank h2 _ V rfl b hb (fun x y => hs.eq x y) σ hσ

/-- Conversely every product of reflections preserves `b`. -/
theorem prod_isometry {V : Type*} [AddCommGroup V] [Module K V] (b : LinearMap.BilinForm K V)
    (hs : b.IsSymm) (l : List V) (hl : ∀ v ∈ l, b v v ≠ 0) : IsIsometry b (l.map (refl b)).prod := by
  induction l with
  | nil => intro x y; rfl
  | cons a l ih =>
    rw [List.map_cons, List.prod_cons]
    exact comp_isometry (refl_isometry (fun x y => hs.eq x y) (hl a (by simp)))
      (ih fun w hw => hl w (by simp [hw]))

end Main

end Thousand.AlgebraCartanDieudonne
