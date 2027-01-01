import Mathlib.LinearAlgebra.BilinearForm.Orthogonal
import Mathlib.LinearAlgebra.LinearPMap
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.Tactic

/-! # Witt's extension and cancellation theorems -/

open Module LinearMap

namespace Thousand.AlgebraWitt

variable {K V : Type*} [Field K] [AddCommGroup V] [Module K V] {b : LinearMap.BilinForm K V}

/-- A partially defined injective isometry. -/
def PartialIso (b : LinearMap.BilinForm K V) (f : V →ₗ.[K] V) : Prop :=
  (∀ x y : f.domain, b (f x) (f y) = b x y) ∧ ∀ x, f x = 0 → x = 0

/-- Extension of a partial isometry to one more vector `z ↦ z'`. -/
theorem extend_one {ε : K} (hε : ε * ε = 1) (hs : ∀ x y, b x y = ε * b y x) {f : V →ₗ.[K] V}
    (hf : PartialIso b f) {z z' : V} (hz : z ∉ f.domain) (hz' : ∀ x, f x ≠ z')
    (h1 : ∀ x : f.domain, b (f x) z' = b x z) (h2 : b z' z' = b z z) :
    ∃ g, PartialIso b g ∧ f ≤ g ∧ f.domain < g.domain := by
  have hdom (x : (f.supSpanSingleton z z' hz).domain) : ∃ (y : f.domain) (c : K),
      (x : V) = y + c • z ∧ f.supSpanSingleton z z' hz x = f y + c • z' := by
    obtain ⟨x, hx⟩ := x
    obtain ⟨y, hy, w, hw, rfl⟩ := Submodule.mem_sup.1 hx
    obtain ⟨c, rfl⟩ := Submodule.mem_span_singleton.1 hw
    exact ⟨⟨y, hy⟩, c, rfl, f.supSpanSingleton_apply_mk z z' hz y hy c⟩
  refine ⟨f.supSpanSingleton z z' hz, ⟨fun x y => ?_, fun x hx => ?_⟩, ?_, ?_⟩
  · obtain ⟨x', c, hx, hx'⟩ := hdom x
    obtain ⟨y', d, hy, hy'⟩ := hdom y
    rw [hx, hy, hx', hy']
    simp only [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply, smul_eq_mul, hf.1, h1, h2]
    rw [hs z' (f y'), h1, hs z y']
  · obtain ⟨x', c, hx1, hx'⟩ := hdom x
    rw [hx'] at hx
    have hc : c = 0 := by
      by_contra hc
      refine hz' (-c⁻¹ • x') ?_
      rw [LinearPMap.map_smul, eq_neg_of_add_eq_zero_left hx, neg_smul, smul_neg, neg_neg, smul_smul,
        inv_mul_cancel₀ hc, one_smul]
    rw [hc, zero_smul, add_zero] at hx hx1
    have := hf.2 _ hx
    exact Subtype.ext (by rw [hx1, this]; rfl)
  · refine ⟨le_sup_left, fun x y hxy => ?_⟩
    have := f.supSpanSingleton_apply_mk_of_mem z' hz x.2
    rw [← this]
    congr 1
    exact Subtype.ext hxy
  · refine lt_of_le_of_ne le_sup_left fun h => hz ?_
    rw [h]
    exact Submodule.mem_sup_right (Submodule.mem_span_singleton_self z)

/-- A partial isometry whose domain has a nonzero radical can be extended. -/
theorem extend_radical [FiniteDimensional K V] (h2 : (2 : K) ≠ 0) (hb : b.Nondegenerate) {ε : K}
    (hε : ε = 1 ∨ ε = -1) (hs : ∀ x y, b x y = ε * b y x) {f : V →ₗ.[K] V} (hf : PartialIso b f)
    {u : f.domain} (hu : u ≠ 0) (hrad : ∀ x : f.domain, b x u = 0) :
    ∃ g, PartialIso b g ∧ f ≤ g ∧ f.domain < g.domain := by
  have hεε : ε * ε = 1 := by rcases hε with rfl | rfl <;> simp
  have hrad' (x : f.domain) : b u x = 0 := by rw [hs, hrad, mul_zero]
  obtain ⟨z₁, hz₁⟩ : ∃ z, b u z ≠ 0 := by
    by_contra hc; push Not at hc; exact hu (Subtype.ext (hb.1 _ hc))
  set z := (b u z₁)⁻¹ • z₁
  have huz : b u z = 1 := by simp [z, hz₁]
  have hz : z ∉ f.domain := fun h => by
    have := hrad' ⟨z, h⟩
    rw [huz] at this
    exact one_ne_zero this
  obtain ⟨g, hg⟩ := LinearMap.exists_leftInverse_of_injective f.toFun
    (LinearMap.ker_eq_bot'.2 fun x hx => hf.2 x hx)
  let ψ : Module.Dual K V := (b.flip z) ∘ₗ f.domain.subtype ∘ₗ g
  have hψ (x : f.domain) : ψ (f x) = b x z := by
    have : g (f x) = x := LinearMap.congr_fun hg x
    simp [ψ, this]
  let w := (b.toDual hb).symm ψ
  have hw (x : V) : b w x = ψ x := LinearMap.BilinForm.apply_toDual_symm_apply _ _
  obtain ⟨z₂, hz₂⟩ : ∃ z₂, ∀ x : f.domain, b (f x) z₂ = b x z := by
    refine ⟨ε • w, fun x => ?_⟩
    rw [map_smul, smul_eq_mul, hs, ← mul_assoc, hεε, one_mul, hw, hψ]
  have hnr (x : f.domain) : f x ≠ z₂ := fun h => by
    have h3 := hz₂ u
    rw [← h, hf.1, hrad', huz] at h3
    exact zero_ne_one h3
  set t := (b z z - b z₂ z₂) / 2
  refine extend_one hεε hs hf (z := z) (z' := z₂ + t • f u) hz (fun x h => ?_) (fun x => ?_) ?_
  · refine hnr (x - t • u) ?_
    rw [LinearPMap.map_sub, LinearPMap.map_smul, h, add_sub_cancel_right]
  · rw [map_add, map_smul, hz₂, hf.1, hrad, smul_zero, add_zero]
  · have h3 : b (f u) z₂ = 1 := by rw [hz₂, huz]
    have h4 : b (f u) (f u) = 0 := by rw [hf.1, hrad]
    simp only [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply, smul_eq_mul, h3, h4,
      hs z₂ (f u)]
    rcases hε with rfl | rfl
    · simp only [t]; field_simp; ring
    · have h5 : 2 * b z z = 0 := by linear_combination hs z z
      have h6 : 2 * b z₂ z₂ = 0 := by linear_combination hs z₂ z₂
      rw [(mul_eq_zero.1 h5).resolve_left h2, (mul_eq_zero.1 h6).resolve_left h2]
      ring

/-- In the skew-symmetric case every partial isometry that is not total can be extended. -/
theorem extend_skew [FiniteDimensional K V] (h2 : (2 : K) ≠ 0) (hb : b.Nondegenerate)
    (hs : ∀ x y, b x y = -1 * b y x) {f : V →ₗ.[K] V} (hf : PartialIso b f) (hd : f.domain ≠ ⊤) :
    ∃ g, PartialIso b g ∧ f ≤ g ∧ f.domain < g.domain := by
  by_cases hrad : ∃ u : f.domain, u ≠ 0 ∧ ∀ x : f.domain, b x u = 0
  · obtain ⟨u, hu, h⟩ := hrad
    exact extend_radical h2 hb (Or.inr rfl) hs hf hu h
  push Not at hrad
  have hself (x : V) : b x x = 0 := by
    have h5 : 2 * b x x = 0 := by linear_combination hs x x
    exact (mul_eq_zero.1 h5).resolve_left h2
  have hex (W : Submodule K V) (hW : finrank K W < finrank K V) :
      ∃ v, v ≠ 0 ∧ ∀ x ∈ W, b x v = 0 := by
    have h3 := LinearMap.BilinForm.finrank_orthogonal hb W
    have h4 : b.orthogonal W ≠ ⊥ := by
      intro h; rw [h, finrank_bot] at h3; omega
    obtain ⟨v, hv, hv0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot h4
    exact ⟨v, hv0, hv⟩
  have hlt : finrank K f.domain < finrank K V := Submodule.finrank_lt hd
  obtain ⟨v, hv0, hv⟩ := hex _ hlt
  obtain ⟨v', hv0', hv'⟩ := hex (LinearMap.range f.toFun) (by
    rwa [LinearMap.finrank_range_of_inj (LinearMap.ker_eq_bot.1
      (LinearMap.ker_eq_bot'.2 fun x hx => hf.2 x hx))])
  refine extend_one (ε := -1) (by norm_num) hs hf (z := v) (z' := v') (fun h => ?_) (fun x h => ?_)
    (fun x => ?_) ?_
  · obtain ⟨x, hx⟩ := hrad ⟨v, h⟩ (fun h => hv0 (congrArg Subtype.val h))
    exact hx (hv _ x.2)
  · have hx0 : x ≠ 0 := by
      rintro rfl; rw [LinearPMap.map_zero] at h; exact hv0' h.symm
    obtain ⟨y, hy⟩ := hrad x hx0
    refine hy ?_
    rw [← hf.1, h]
    exact hv' _ ⟨y, rfl⟩
  · rw [hv _ x.2]; exact hv' _ ⟨x, rfl⟩
  · rw [hself, hself]

section Symmetric

variable (b) in
/-- The reflection `x ↦ x - 2 b(v, x) / b(v, v) • v`. -/
def reflFun (v : V) : V →ₗ[K] V where
  toFun x := x - (2 * b v x / b v v) • v
  map_add' x y := by
    rw [map_add, mul_add, add_div, add_smul]; abel
  map_smul' c x := by
    rw [map_smul, smul_eq_mul, RingHom.id_apply, smul_sub, smul_smul]
    congr 2; ring

theorem reflFun_apply (v x : V) : reflFun b v x = x - (2 * b v x / b v v) • v := rfl

/-- An isometry of the whole space. -/
def IsIso (b : LinearMap.BilinForm K V) (σ : V ≃ₗ[K] V) : Prop := ∀ x y, b (σ x) (σ y) = b x y

theorem exists_refl (hs : ∀ x y, b x y = b y x) {v : V} (hv : b v v ≠ 0) :
    ∃ σ : V ≃ₗ[K] V, IsIso b σ ∧ ∀ x, σ x = x - (2 * b v x / b v v) • v := by
  refine ⟨LinearEquiv.ofInvolutive (reflFun b v) fun x => ?_, fun x y => ?_, fun x => rfl⟩
  · simp only [reflFun_apply, map_sub, map_smul, smul_eq_mul]
    rw [show 2 * b v v / b v v = 2 by field_simp]
    module
  · change b (reflFun b v x) (reflFun b v y) = b x y
    simp only [reflFun_apply, map_sub, map_smul, LinearMap.sub_apply,
      LinearMap.smul_apply, smul_eq_mul]
    rw [hs x v]; field_simp; ring

/-- Two vectors of the same nonzero length are exchanged by an isometry that fixes all vectors
orthogonal to both. -/
theorem exists_move (h2 : (2 : K) ≠ 0) (hs : ∀ x y, b x y = b y x) {u w : V} (h : b u u = b w w)
    (hu : b u u ≠ 0) :
    ∃ σ : V ≃ₗ[K] V, IsIso b σ ∧ σ u = w ∧ ∀ x, b x u = 0 → b x w = 0 → σ x = x := by
  have key (w : V) (h : b u u = b w w) (hd : b (u - w) (u - w) ≠ 0) :
      ∃ σ : V ≃ₗ[K] V, IsIso b σ ∧ σ u = w ∧ ∀ x, b x u = 0 → b x w = 0 → σ x = x := by
    obtain ⟨σ, hσ, hσ'⟩ := exists_refl hs hd
    refine ⟨σ, hσ, ?_, fun x h3 h4 => ?_⟩
    · have h1 : b (u - w) (u - w) = 2 * b (u - w) u := by
        simp only [map_sub, LinearMap.sub_apply]; rw [hs u w, ← h]; ring
      rw [hσ', ← h1, div_self hd, one_smul, sub_sub_cancel]
    · have : b (u - w) x = 0 := by rw [hs, map_sub, h3, h4, sub_zero]
      rw [hσ', this]; simp
  by_cases hd : b (u - w) (u - w) = 0
  swap
  · exact key w h hd
  have hd' : b (u - -w) (u - -w) ≠ 0 := by
    intro h3
    simp only [map_sub, map_neg, LinearMap.sub_apply, LinearMap.neg_apply, ← h] at hd h3
    have : (2 * 2) * b u u = 0 := by linear_combination hd + h3
    exact hu ((mul_eq_zero.1 this).resolve_left (mul_ne_zero h2 h2))
  obtain ⟨σ, hσ, hσ1, hσ2⟩ := key (-w) (by simpa using h) hd'
  obtain ⟨τ, hτ, hτ'⟩ := exists_refl hs (v := w) (by rwa [← h])
  refine ⟨σ.trans τ, fun x y => ?_, ?_, fun x h3 h4 => ?_⟩
  · rw [LinearEquiv.trans_apply, LinearEquiv.trans_apply, hτ, hσ]
  · rw [LinearEquiv.trans_apply, hσ1, hτ']
    have : 2 * b w (-w) / b w w = -2 := by
      rw [map_neg]; rw [h] at hu; field_simp
    rw [this]; module
  · rw [LinearEquiv.trans_apply, hσ2 x h3 (by rw [map_neg, h4, neg_zero]), hτ', hs w x, h4]; simp

/-- Witt's theorem for a symmetric form and a subspace on which the form is nondegenerate. -/
theorem extend_nondegenerate [FiniteDimensional K V] (h2 : (2 : K) ≠ 0)
    (hs : ∀ x y, b x y = b y x) (n : ℕ) :
    ∀ (U : Submodule K V), finrank K U = n → (∀ u : U, (∀ x : U, b x u = 0) → u = 0) →
      ∀ f : U →ₗ[K] V, (∀ x y, b (f x) (f y) = b x y) →
      ∃ σ : V ≃ₗ[K] V, IsIso b σ ∧ ∀ x : U, σ x = f x := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro U hn hU f hf
  by_cases hex : ∃ u : U, b u u ≠ 0
  swap
  · push Not at hex
    have h0 (u : U) : u = 0 := hU u fun x => by
      have h3 := hex (x + u)
      simp only [Submodule.coe_add, map_add, LinearMap.add_apply, hex, hs u x] at h3
      have : 2 * b x u = 0 := by linear_combination h3
      exact (mul_eq_zero.1 this).resolve_left h2
    exact ⟨LinearEquiv.refl K V, fun x y => rfl, fun x => by rw [h0 x]; simp⟩
  obtain ⟨u, hu⟩ := hex
  let U₀ : Submodule K V := U ⊓ LinearMap.ker (b u)
  have hle : U₀ ≤ U := inf_le_left
  have hker (x : V) (hx : x ∈ U₀) : b u x = 0 := hx.2
  have hlt : finrank K U₀ < n := by
    rw [← hn]
    exact Submodule.finrank_lt_finrank_of_lt (lt_of_le_of_ne hle fun h => hu (hker u (h.ge u.2)))
  have hdec (y : U) : (y : V) - (b u y / b u u) • (u : V) ∈ U₀ :=
    ⟨U.sub_mem y.2 (U.smul_mem _ u.2), by simp [hu]⟩
  obtain ⟨σ₀, hσ₀, hσ₀'⟩ := ih _ hlt U₀ rfl (fun x hx => by
      have : (⟨x, hle x.2⟩ : U) = 0 := hU _ fun y => by
        have h3 := hx ⟨_, hdec y⟩
        simpa [hker x x.2] using h3
      exact Subtype.ext (show (x : V) = 0 from congrArg Subtype.val this))
    (f ∘ₗ Submodule.inclusion hle) (fun x y => hf _ _)
  set w := σ₀.symm (f u)
  have hσw : σ₀ w = f u := σ₀.apply_symm_apply _
  have hw : b u u = b w w := by rw [← hσ₀ w w, hσw, hf]
  obtain ⟨τ, hτ, hτu, hτ0⟩ := exists_move h2 hs hw hu
  refine ⟨τ.trans σ₀, fun x y => ?_, fun y => ?_⟩
  · rw [LinearEquiv.trans_apply, LinearEquiv.trans_apply, hσ₀, hτ]
  have h0 (x : V) (hx : x ∈ U₀) : σ₀ (τ x) = f ⟨x, hle hx⟩ := by
    rw [hτ0 x (by rw [hs]; exact hker x hx)]
    · exact hσ₀' ⟨x, hx⟩
    · rw [← hσ₀, hσw, hσ₀' ⟨x, hx⟩]
      change b (f ⟨x, hle hx⟩) (f u) = 0
      rw [hf, hs]; exact hker x hx
  have h4 : y = (⟨_, hle (hdec y)⟩ : U) + (b u y / b u u) • u := Subtype.ext (by simp)
  have h5 : (y : V) = ((y : V) - (b u y / b u u) • (u : V)) + (b u y / b u u) • (u : V) := by abel
  rw [LinearEquiv.trans_apply]
  calc σ₀ (τ y) = σ₀ (τ ((y : V) - (b u y / b u u) • (u : V))) + (b u y / b u u) • σ₀ (τ u) := by
        conv_lhs => rw [h5]
        rw [map_add, map_add, map_smul, map_smul]
    _ = f ⟨_, hle (hdec y)⟩ + (b u y / b u u) • f u := by rw [h0 _ (hdec y), hτu, hσw]
    _ = f y := by rw [← map_smul, ← map_add, ← h4]

end Symmetric

theorem exists_extension [FiniteDimensional K V] (h2 : (2 : K) ≠ 0) (hb : b.Nondegenerate)
    (hs : (∀ x y, b x y = b y x) ∨ ∀ x y, b x y = -b y x) (n : ℕ) :
    ∀ f : V →ₗ.[K] V, PartialIso b f → finrank K V - finrank K f.domain = n →
      ∃ σ : V ≃ₗ[K] V, IsIso b σ ∧ ∀ x : f.domain, σ x = f x := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro f hf hn
  have next (h : ∃ g, PartialIso b g ∧ f ≤ g ∧ f.domain < g.domain) :
      ∃ σ : V ≃ₗ[K] V, IsIso b σ ∧ ∀ x : f.domain, σ x = f x := by
    obtain ⟨g, hg, hfg, hlt⟩ := h
    have h3 := Submodule.finrank_lt_finrank_of_lt hlt
    have h4 := g.domain.finrank_le
    obtain ⟨σ, hσ, hσ'⟩ := ih _ (by omega) g hg rfl
    refine ⟨σ, hσ, fun x => ?_⟩
    rw [hfg.2 (y := ⟨x, hlt.le x.2⟩) rfl]
    exact hσ' ⟨x, hlt.le x.2⟩
  by_cases hd : f.domain = ⊤
  · let φ : V →ₗ[K] V := f.toFun ∘ₗ (LinearEquiv.ofTop f.domain hd).symm.toLinearMap
    have hφ (x : f.domain) : φ x = f x := rfl
    have hinj : Function.Injective φ := by
      refine (injective_iff_map_eq_zero φ).2 fun x hx => ?_
      exact congrArg Subtype.val (hf.2 ⟨x, hd ▸ Submodule.mem_top⟩ hx)
    refine ⟨LinearEquiv.ofInjectiveEndo φ hinj, fun x y => ?_, fun x => hφ x⟩
    exact hf.1 ⟨x, hd ▸ Submodule.mem_top⟩ ⟨y, hd ▸ Submodule.mem_top⟩
  rcases hs with hs | hs
  · by_cases hrad : ∃ u : f.domain, u ≠ 0 ∧ ∀ x : f.domain, b x u = 0
    · obtain ⟨u, hu, h⟩ := hrad
      exact next (extend_radical h2 hb (Or.inl rfl) (by simpa using hs) hf hu h)
    · push Not at hrad
      refine extend_nondegenerate h2 hs _ f.domain rfl (fun u h => ?_) f.toFun hf.1
      by_contra hu
      obtain ⟨x, hx⟩ := hrad u hu
      exact hx (h x)
  · exact next (extend_skew h2 hb (by simpa using hs) hf hd)

/-- Q8028529, **Witt's theorem** (extension theorem): let `V` be a finite-dimensional vector space over a
field of characteristic different from two with a nondegenerate symmetric or skew-symmetric bilinear form
`b`. Every injective linear map `f : U → V` on a subspace `U` that preserves `b` (an isometry of `U`
onto a subspace) extends to an isometry of `V` onto itself. -/
theorem witt [FiniteDimensional K V] (h2 : (2 : K) ≠ 0) (hb : b.Nondegenerate)
    (hs : (∀ x y, b x y = b y x) ∨ ∀ x y, b x y = -b y x) (U : Submodule K V) (f : U →ₗ[K] V)
    (hinj : Function.Injective f) (hf : ∀ x y, b (f x) (f y) = b x y) :
    ∃ σ : V ≃ₗ[K] V, (∀ x y, b (σ x) (σ y) = b x y) ∧ ∀ x : U, σ x = f x :=
  exists_extension h2 hb hs _ ⟨U, f⟩ ⟨hf, fun _ hx => (injective_iff_map_eq_zero f).1 hinj _ hx⟩ rfl

/-- Q8028529, **Witt's theorem** (cancellation): isometric subspaces of a nondegenerate symmetric or
skew-symmetric space have isometric orthogonal complements. -/
theorem witt_cancellation [FiniteDimensional K V] (h2 : (2 : K) ≠ 0) (hb : b.Nondegenerate)
    (hs : (∀ x y, b x y = b y x) ∨ ∀ x y, b x y = -b y x) (U U' : Submodule K V) (f : U ≃ₗ[K] U')
    (hf : ∀ x y, b (f x) (f y) = b x y) :
    ∃ g : b.orthogonal U ≃ₗ[K] b.orthogonal U', ∀ x y, b (g x) (g y) = b x y := by
  obtain ⟨σ, hσ, hσ'⟩ := witt h2 hb hs U (U'.subtype ∘ₗ f.toLinearMap)
    (U'.subtype_injective.comp f.injective) hf
  have hmap : (b.orthogonal U).map σ.toLinearMap = b.orthogonal U' := by
    ext y
    constructor
    · rintro ⟨x, hx, rfl⟩ z hz
      have h3 : σ (f.symm ⟨z, hz⟩) = z := by rw [hσ']; simp
      rw [← h3]
      change b (σ _) (σ x) = 0
      rw [hσ]; exact hx _ (f.symm ⟨z, hz⟩).2
    · intro hy
      refine ⟨σ.symm y, fun z hz => ?_, σ.apply_symm_apply y⟩
      change b z (σ.symm y) = 0
      rw [← hσ, σ.apply_symm_apply, hσ' ⟨z, hz⟩]
      exact hy _ (f ⟨z, hz⟩).2
  exact ⟨(σ.submoduleMap (b.orthogonal U)).trans (LinearEquiv.ofEq _ _ hmap), fun x y => hσ _ _⟩

end Thousand.AlgebraWitt
