import Undergrad.ODELinear

/-! # Phase portraits of planar linear systems (80) -/

namespace Undergrad.ODE

open Set

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- `e₁, e₂` are real eigenvectors of `A` (nodes, saddles; lines of equilibria if an eigenvalue is
zero). -/
def IsDiag (A : E →L[ℝ] E) (a b : ℝ) (e₁ e₂ : E) : Prop := A e₁ = a • e₁ ∧ A e₂ = b • e₂

/-- `A` is a Jordan block in `e₁, e₂` (degenerate nodes, or parallel lines if `a = 0`). -/
def IsJordan (A : E →L[ℝ] E) (a : ℝ) (e₁ e₂ : E) : Prop := A e₁ = a • e₁ ∧ A e₂ = a • e₂ + e₁

/-- `A` is a scaled rotation in `e₁, e₂`, with eigenvalues `a ± i b` (foci, centres). -/
def IsRot (A : E →L[ℝ] E) (a b : ℝ) (e₁ e₂ : E) : Prop :=
  A e₁ = a • e₁ + b • e₂ ∧ A e₂ = a • e₂ - b • e₁

/-- Every endomorphism of a plane has one of three normal forms in a suitable basis. -/
theorem planar_normal_form (h2 : Module.finrank ℝ E = 2) (A : E →L[ℝ] E) :
    ∃ e₁ e₂ : E, LinearIndependent ℝ ![e₁, e₂] ∧
      ((∃ a b, IsDiag A a b e₁ e₂) ∨ (∃ a, IsJordan A a e₁ e₂) ∨ ∃ a b, 0 < b ∧ IsRot A a b e₁ e₂) := by
  haveI : FiniteDimensional ℝ E := FiniteDimensional.of_finrank_pos (by omega)
  haveI : Nontrivial E := Module.nontrivial_of_finrank_pos (R := ℝ) (by omega)
  -- Cayley-Hamilton in the plane
  obtain ⟨p, q, hCH⟩ : ∃ p q : ℝ, ∀ x, A (A x) = -(p • A x) - q • x := by
    have h1 := LinearMap.aeval_self_charpoly (A : E →ₗ[ℝ] E)
    have hdeg : (A : E →ₗ[ℝ] E).charpoly.natDegree = 2 := by
      rw [LinearMap.charpoly_natDegree, h2]
    have hlead : (A : E →ₗ[ℝ] E).charpoly.coeff 2 = 1 := by
      have := (LinearMap.charpoly_monic (A : E →ₗ[ℝ] E)).coeff_natDegree
      rwa [hdeg] at this
    rw [Polynomial.aeval_eq_sum_range, hdeg] at h1
    refine ⟨(A : E →ₗ[ℝ] E).charpoly.coeff 1, (A : E →ₗ[ℝ] E).charpoly.coeff 0, fun x => ?_⟩
    have h3 := LinearMap.congr_fun h1 x
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, hlead, zero_add, pow_zero, pow_one,
      one_smul, LinearMap.add_apply, LinearMap.smul_apply, LinearMap.zero_apply] at h3
    have h4 : ((A : E →ₗ[ℝ] E) ^ 2) x = A (A x) := by rw [pow_two]; rfl
    rw [h4] at h3
    change (A : E →ₗ[ℝ] E).charpoly.coeff 0 • x + (A : E →ₗ[ℝ] E).charpoly.coeff 1 • A x +
      A (A x) = 0 at h3
    rw [← sub_eq_zero, ← h3]; module
  rcases lt_or_ge (p ^ 2 - 4 * q) 0 with hD | hD
  · -- complex eigenvalues
    obtain ⟨w, hw⟩ := exists_ne (0 : E)
    set b := √(4 * q - p ^ 2) / 2 with hb
    have hb0 : 0 < b := by have := Real.sqrt_pos.2 (by linarith : 0 < 4 * q - p ^ 2); positivity
    have hq : q = (p / 2) ^ 2 + b ^ 2 := by
      rw [hb, div_pow √_, Real.sq_sqrt (by linarith)]; ring
    set u := b⁻¹ • (A w + (p / 2) • w) with hu
    have h3 : A w = (-(p / 2)) • w + b • u := by
      rw [hu, smul_inv_smul₀ hb0.ne']; module
    have h4 : A u = (-(p / 2)) • u - b • w := by
      have h5 : A u = b⁻¹ • (-(p / 2) • A w - q • w) := by
        rw [hu, map_smul, map_add, map_smul, hCH]; congr 1; module
      have h6 : b • w = b⁻¹ • ((b ^ 2) • w) := by
        rw [smul_smul]; congr 1; field_simp
      rw [h5, h6, hu, smul_comm (-(p / 2)) b⁻¹, ← smul_sub, hq]; congr 1; module
    refine ⟨w, u, ?_, Or.inr (Or.inr ⟨_, b, hb0, h3, h4⟩)⟩
    rw [LinearIndependent.pair_iff]
    intro s t hst
    have h5 : s • u - t • w = 0 := by
      have h6 : b • (s • u - t • w) = A (s • w + t • u) + (p / 2) • (s • w + t • u) := by
        rw [map_add, map_smul, map_smul, h3, h4]; module
      rw [hst, map_zero, smul_zero, add_zero] at h6
      exact (smul_eq_zero.1 h6).resolve_left hb0.ne'
    have h6 : (s ^ 2 + t ^ 2) • w = 0 := by
      have : (s ^ 2 + t ^ 2) • w = s • (s • w + t • u) - t • (s • u - t • w) := by module
      rw [this, hst, h5]; simp
    have h7 := (smul_eq_zero.1 h6).resolve_right hw
    constructor <;> nlinarith [sq_nonneg s, sq_nonneg t]
  · -- real eigenvalues `a`, `b`
    obtain ⟨a, b, hab, hprod⟩ : ∃ a b : ℝ, a + b = -p ∧ a * b = q := by
      refine ⟨(-p + √(p ^ 2 - 4 * q)) / 2, (-p - √(p ^ 2 - 4 * q)) / 2, by ring, ?_⟩
      have := Real.sq_sqrt hD
      linear_combination (-1 / 4) * this
    have hfac : ∀ x, A (A x - b • x) = a • (A x - b • x) := fun x => by
      rw [map_sub, map_smul, hCH, ← hprod, show p = -(a + b) by linarith]; module
    have hfac' : ∀ x, A (A x - a • x) = b • (A x - a • x) := fun x => by
      rw [map_sub, map_smul, hCH, ← hprod, show p = -(a + b) by linarith]; module
    -- a scalar endomorphism is diagonal in any basis
    have hscal : ∀ c : ℝ, (∀ x, A x = c • x) → ∃ e₁ e₂ : E, LinearIndependent ℝ ![e₁, e₂] ∧
        ∃ a b, IsDiag A a b e₁ e₂ := fun c hc => by
      let B := Module.finBasisOfFinrankEq ℝ E h2
      refine ⟨B 0, B 1, ?_, c, c, hc _, hc _⟩
      convert B.linearIndependent using 1
      funext i; fin_cases i <;> rfl
    by_cases h1 : ∀ x, A x = b • x
    · obtain ⟨e₁, e₂, hi, h⟩ := hscal b h1; exact ⟨e₁, e₂, hi, Or.inl h⟩
    by_cases h1' : ∀ x, A x = a • x
    · obtain ⟨e₁, e₂, hi, h⟩ := hscal a h1'; exact ⟨e₁, e₂, hi, Or.inl h⟩
    push Not at h1 h1'
    obtain ⟨w, hw⟩ := h1
    obtain ⟨w', hw'⟩ := h1'
    have hv : A w - b • w ≠ 0 := sub_ne_zero.2 hw
    have hv' : A w' - a • w' ≠ 0 := sub_ne_zero.2 hw'
    by_cases hne : a = b
    · subst hne
      refine ⟨A w - a • w, w, ?_, Or.inr (Or.inl ⟨a, hfac w, by module⟩)⟩
      rw [LinearIndependent.pair_iff]
      intro s t hst
      have h3 : t • (A w - a • w) = 0 := by
        have h4 : t • (A w - a • w) = A (s • (A w - a • w) + t • w) -
            a • (s • (A w - a • w) + t • w) := by
          rw [map_add, map_smul, map_smul, hfac w]; module
        rw [h4, hst]; simp
      have ht := (smul_eq_zero.1 h3).resolve_right hv
      rw [ht, zero_smul, add_zero] at hst
      exact ⟨(smul_eq_zero.1 hst).resolve_right hv, ht⟩
    · refine ⟨A w - b • w, A w' - a • w', ?_, Or.inl ⟨a, b, hfac w, hfac' w'⟩⟩
      rw [LinearIndependent.pair_iff]
      intro s t hst
      have h3 : (s * (a - b)) • (A w - b • w) = 0 := by
        have h4 : (s * (a - b)) • (A w - b • w) =
            A (s • (A w - b • w) + t • (A w' - a • w')) -
            b • (s • (A w - b • w) + t • (A w' - a • w')) := by
          rw [map_add, map_smul, map_smul, hfac w, hfac' w']; module
        rw [h4, hst]; simp
      have hs : s = 0 := ((mul_eq_zero.1 ((smul_eq_zero.1 h3).resolve_right hv)).resolve_right
        (sub_ne_zero.2 hne))
      rw [hs, zero_smul, zero_add] at hst
      exact ⟨hs, (smul_eq_zero.1 hst).resolve_right hv'⟩

/-- Entry 80, **phase portraits of planar linear systems** `x' = A x`. In a suitable basis `e₁, e₂` the
orbits are, for all solutions at once:
* `x e^{at} e₁ + y e^{bt} e₂` (node if `a b > 0`, saddle if `a b < 0`, degenerate if `a b = 0`),
* `e^{at} ((x + t y) e₁ + y e₂)` (degenerate node, or parallel lines if `a = 0`), or
* `e^{at} ((x cos bt - y sin bt) e₁ + (x sin bt + y cos bt) e₂)` with `b > 0` (focus, or centre if
  `a = 0`). -/
theorem planar_phase_portraits (h2 : Module.finrank ℝ E = 2) (A : E →L[ℝ] E) :
    ∃ e₁ e₂ : E, LinearIndependent ℝ ![e₁, e₂] ∧
      ((∃ a b, IsDiag A a b e₁ e₂ ∧ ∀ γ : ℝ → E, (∀ t, HasDerivAt γ (A (γ t)) t) ↔ ∃ x y : ℝ, ∀ t,
          γ t = (x * Real.exp (a * t)) • e₁ + (y * Real.exp (b * t)) • e₂) ∨
       (∃ a, IsJordan A a e₁ e₂ ∧ ∀ γ : ℝ → E, (∀ t, HasDerivAt γ (A (γ t)) t) ↔ ∃ x y : ℝ, ∀ t,
          γ t = (Real.exp (a * t) * (x + t * y)) • e₁ + (Real.exp (a * t) * y) • e₂) ∨
       ∃ a b, 0 < b ∧ IsRot A a b e₁ e₂ ∧ ∀ γ : ℝ → E, (∀ t, HasDerivAt γ (A (γ t)) t) ↔
          ∃ x y : ℝ, ∀ t,
          γ t = (Real.exp (a * t) * (x * Real.cos (b * t) - y * Real.sin (b * t))) • e₁ +
            (Real.exp (a * t) * (x * Real.sin (b * t) + y * Real.cos (b * t))) • e₂) := by
  obtain ⟨e₁, e₂, hi, h⟩ := planar_normal_form h2 A
  have hspan : ∀ v : E, ∃ x y : ℝ, v = x • e₁ + y • e₂ := fun v => by
    have h3 := hi.span_eq_top_of_card_eq_finrank (by simp [h2])
    have h4 : v ∈ Submodule.span ℝ (Set.range ![e₁, e₂]) := h3 ▸ Submodule.mem_top
    rw [Matrix.range_cons_cons_empty, Submodule.mem_span_pair] at h4
    obtain ⟨x, y, h⟩ := h4
    exact ⟨x, y, h.symm⟩
  -- a family of solutions that realises all initial values contains all solutions
  have key : ∀ s : ℝ → ℝ → ℝ → E, (∀ x y t, HasDerivAt (s x y) (A (s x y t)) t) →
      (∀ x y, s x y 0 = x • e₁ + y • e₂) → ∀ γ : ℝ → E, (∀ t, HasDerivAt γ (A (γ t)) t) ↔
        ∃ x y : ℝ, ∀ t, γ t = s x y t := fun s hs hs0 γ => by
    constructor
    · intro hγ
      obtain ⟨x, y, hxy⟩ := hspan (γ 0)
      refine ⟨x, y, fun t => ?_⟩
      exact linear_unique (A := fun _ => A) (b := fun _ => 0) isOpen_univ ordConnected_univ
        continuousOn_const continuousOn_const (mem_univ 0) (fun t _ => by simpa using hγ t)
        (fun t _ => by simpa using hs x y t) (by rw [hxy, hs0]) (mem_univ t)
    · rintro ⟨x, y, h⟩ t
      rw [show γ = s x y from funext h]; exact hs x y t
  have hexp : ∀ a t : ℝ, HasDerivAt (fun t => Real.exp (a * t)) (a * Real.exp (a * t)) t :=
    fun a t => by
      have := ((hasDerivAt_id t).const_mul a).exp
      refine this.congr_deriv ?_
      simp [mul_comm]
  refine ⟨e₁, e₂, hi, ?_⟩
  rcases h with ⟨a, b, h⟩ | ⟨a, h⟩ | ⟨a, b, hb, h⟩
  · refine Or.inl ⟨a, b, h, key _ (fun x y t => ?_) (fun x y => by simp)⟩
    refine ((((hexp a t).const_mul x).smul_const e₁).add
      (((hexp b t).const_mul y).smul_const e₂)).congr_deriv ?_
    rw [map_add, map_smul, map_smul, h.1, h.2]; module
  · refine Or.inr (Or.inl ⟨a, h, key _ (fun x y t => ?_) (fun x y => by simp)⟩)
    refine ((((hexp a t).mul (((hasDerivAt_id t).mul_const y).const_add x)).smul_const e₁).add
      (((hexp a t).mul_const y).smul_const e₂)).congr_deriv ?_
    rw [map_add, map_smul, map_smul, h.1, h.2]; simp only [id]; module
  · refine Or.inr (Or.inr ⟨a, b, hb, h, key _ (fun x y t => ?_) (fun x y => by simp)⟩)
    have hlin : HasDerivAt (fun t : ℝ => b * t) b t := by
      simpa using (hasDerivAt_id t).const_mul b
    have hc := hlin.cos
    have hs := hlin.sin
    refine ((((hexp a t).mul ((hc.const_mul x).sub (hs.const_mul y))).smul_const e₁).add
      (((hexp a t).mul ((hs.const_mul x).add (hc.const_mul y))).smul_const e₂)).congr_deriv ?_
    rw [map_add, map_smul, map_smul, h.1, h.2]; simp only [Pi.sub_apply, Pi.add_apply]; module

end Undergrad.ODE
