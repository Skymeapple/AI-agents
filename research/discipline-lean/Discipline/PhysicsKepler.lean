import Discipline.PhysicsCentral
import Undergrad.ODEAutonomous

/-! # Kepler's first and third laws

The motion takes place in a real inner product space `E`, for instance the plane or space. -/

namespace Discipline.Kepler

open Set Real Metric
open scoped InnerProductSpace

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- A solution `r`, with velocity `v`, of the inverse-square equation `r'' = -μ r / |r|³` on the open
interval `J` (attraction for `μ > 0`, repulsion for `μ < 0`); it does not meet the centre `0`, where the force is undefined. -/
structure Motion (μ : ℝ) (J : Set ℝ) (r v : ℝ → E) : Prop where
  isOpen : IsOpen J
  conn : J.OrdConnected
  ne_zero : ∀ t ∈ J, r t ≠ 0
  velocity : ∀ t ∈ J, HasDerivAt r (v t) t
  newton : ∀ t ∈ J, HasDerivAt v (-(μ / ‖r t‖ ^ 3) • r t) t

/-- Square of the angular momentum per unit mass, `|r|² |v|² - (r · v)²`. In space this is `|r × v|²`, see
`angSq_eq_cross`. -/
noncomputable def angSq (r v : E) : ℝ := ‖r‖ ^ 2 * ‖v‖ ^ 2 - ⟪r, v⟫_ℝ ^ 2

/-- Energy per unit mass `|v|² / 2 - μ / |r|`. -/
noncomputable def energy (μ : ℝ) (r v : E) : ℝ := ‖v‖ ^ 2 / 2 - μ / ‖r‖

/-- The eccentricity vector (Laplace-Runge-Lenz vector divided by `μ`). -/
noncomputable def eccVec (μ : ℝ) (r v : E) : E :=
  (1 / μ) • (‖v‖ ^ 2 • r - ⟪r, v⟫_ℝ • v) - ‖r‖⁻¹ • r

open Matrix in
theorem angSq_eq_cross (r v : EuclideanSpace ℝ (Fin 3)) :
    angSq r v = (r.ofLp ⨯₃ v.ofLp) ⬝ᵥ (r.ofLp ⨯₃ v.ofLp) := by
  rw [angSq, EuclideanSpace.norm_sq_eq, EuclideanSpace.norm_sq_eq, PiLp.inner_apply, cross_apply]
  simp [Fin.sum_univ_three, vec3_dotProduct]; ring

variable {μ : ℝ} {J : Set ℝ} {r v : ℝ → E}

theorem Motion.norm_pos (h : Motion μ J r v) {t : ℝ} (ht : t ∈ J) : 0 < ‖r t‖ :=
  norm_pos_iff.2 (h.ne_zero t ht)

theorem Motion.hasDerivAt_norm (h : Motion μ J r v) {t : ℝ} (ht : t ∈ J) :
    HasDerivAt (fun t => ‖r t‖) (⟪r t, v t⟫_ℝ / ‖r t‖) t := by
  have h1 := (h.velocity t ht).norm_sq.sqrt (pow_ne_zero 2 (h.norm_pos ht).ne')
  have h2 : (fun t => ‖r t‖) = fun t => √((‖r ·‖ ^ 2) t) := by
    funext t; simp
  rw [h2]
  refine h1.congr_deriv ?_
  have := h.norm_pos ht
  simp only [Pi.pow_apply, sqrt_sq this.le]; field_simp

theorem Motion.hasDerivAt_inner (h : Motion μ J r v) {t : ℝ} (ht : t ∈ J) :
    HasDerivAt (fun t => ⟪r t, v t⟫_ℝ) (‖v t‖ ^ 2 - μ / ‖r t‖) t := by
  refine ((h.velocity t ht).inner ℝ (h.newton t ht)).congr_deriv ?_
  have := h.norm_pos ht
  rw [inner_smul_right, real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq]; field_simp; ring

theorem Motion.hasDerivAt_speed (h : Motion μ J r v) {t : ℝ} (ht : t ∈ J) :
    HasDerivAt (fun t => ‖v t‖ ^ 2) (-(2 * μ / ‖r t‖ ^ 3) * ⟪r t, v t⟫_ℝ) t := by
  refine (h.newton t ht).norm_sq.congr_deriv ?_
  rw [inner_smul_right, real_inner_comm]; ring

theorem Motion.angSq_const (h : Motion μ J r v) {t t' : ℝ} (ht : t ∈ J) (ht' : t' ∈ J) :
    angSq (r t) (v t) = angSq (r t') (v t') := by
  refine Central.const_on h.isOpen h.conn (f := fun t => angSq (r t) (v t)) (fun t ht => ?_) ht ht'
  refine ((((h.hasDerivAt_norm ht).fun_pow 2).fun_mul (h.hasDerivAt_speed ht)).fun_sub
    ((h.hasDerivAt_inner ht).fun_pow 2)).congr_deriv ?_
  have := h.norm_pos ht
  field_simp; push_cast; ring

theorem Motion.energy_const (h : Motion μ J r v) {t t' : ℝ} (ht : t ∈ J) (ht' : t' ∈ J) :
    energy μ (r t) (v t) = energy μ (r t') (v t') := by
  refine Central.const_on h.isOpen h.conn (f := fun t => energy μ (r t) (v t)) (fun t ht => ?_) ht ht'
  have := h.norm_pos ht
  refine (((h.hasDerivAt_speed ht).div_const 2).fun_sub
    ((hasDerivAt_const t μ).fun_div (h.hasDerivAt_norm ht) this.ne')).congr_deriv ?_
  field_simp; ring

theorem Motion.eccVec_const (hμ : μ ≠ 0) (h : Motion μ J r v) {t t' : ℝ} (ht : t ∈ J) (ht' : t' ∈ J) :
    eccVec μ (r t) (v t) = eccVec μ (r t') (v t') := by
  refine Central.const_on h.isOpen h.conn (f := fun t => eccVec μ (r t) (v t)) (fun t ht => ?_) ht ht'
  have hp := h.norm_pos ht
  have hr := h.velocity t ht
  have hv := h.newton t ht
  refine ((((h.hasDerivAt_speed ht).fun_smul hr).fun_sub ((h.hasDerivAt_inner ht).fun_smul hv)
    ).const_smul (1 / μ) |>.fun_sub (((h.hasDerivAt_norm ht).fun_inv hp.ne').fun_smul hr)).congr_deriv ?_
  match_scalars <;> field_simp <;> ring

/-- The motion stays in the plane spanned by the position and the velocity at one time. -/
theorem Motion.mem_plane (h : Motion μ J r v) {t t₀ : ℝ} (ht : t ∈ J) (ht₀ : t₀ ∈ J)
    (hℓ : angSq (r t₀) (v t₀) ≠ 0) : r t ∈ Submodule.span ℝ {r t₀, v t₀} := by
  -- the bivector `r ∧ v`, applied to a fixed vector `x`, is constant
  have hbi : ∀ x : E, ⟪r t, x⟫_ℝ • v t - ⟪v t, x⟫_ℝ • r t = ⟪r t₀, x⟫_ℝ • v t₀ - ⟪v t₀, x⟫_ℝ • r t₀ :=
    fun x => by
      refine Central.const_on h.isOpen h.conn
        (f := fun t => ⟪r t, x⟫_ℝ • v t - ⟪v t, x⟫_ℝ • r t) (fun t ht => ?_) ht ht₀
      have h1 := (h.velocity t ht).inner ℝ (hasDerivAt_const t x)
      have h2 := (h.newton t ht).inner ℝ (hasDerivAt_const t x)
      refine ((h1.fun_smul (h.newton t ht)).fun_sub (h2.fun_smul (h.velocity t ht))).congr_deriv ?_
      simp only [inner_zero_right, zero_add, inner_smul_left]
      simp only [conj_trivial]
      module
  have h1 := hbi (⟪r t, v t⟫_ℝ • r t - ‖r t‖ ^ 2 • v t)
  have e1 : ⟪r t, ⟪r t, v t⟫_ℝ • r t - ‖r t‖ ^ 2 • v t⟫_ℝ = 0 := by
    rw [inner_sub_right, inner_smul_right, inner_smul_right, real_inner_self_eq_norm_sq]; ring
  have e2 : ⟪v t, ⟪r t, v t⟫_ℝ • r t - ‖r t‖ ^ 2 • v t⟫_ℝ = -angSq (r t₀) (v t₀) := by
    rw [inner_sub_right, inner_smul_right, inner_smul_right, real_inner_self_eq_norm_sq,
      real_inner_comm (r t) (v t), ← h.angSq_const ht ht₀, angSq]; ring
  rw [e1, e2, zero_smul, zero_sub, neg_smul, neg_neg] at h1
  have h2 : angSq (r t₀) (v t₀) • r t ∈ Submodule.span ℝ {r t₀, v t₀} := by
    rw [h1]
    exact Submodule.sub_mem _ (Submodule.smul_mem _ _ (Submodule.subset_span (by simp)))
      (Submodule.smul_mem _ _ (Submodule.subset_span (by simp)))
  exact (Submodule.smul_mem_iff _ hℓ).1 h2

theorem angSq_indep {x y : E} (hℓ : angSq x y ≠ 0) {c d : ℝ} (h : c • x + d • y = 0) :
    c = 0 ∧ d = 0 := by
  have h1 : ⟪c • x + d • y, ‖y‖ ^ 2 • x - ⟪x, y⟫_ℝ • y⟫_ℝ = c * angSq x y := by
    simp only [inner_add_left, inner_sub_right, inner_smul_left, inner_smul_right, conj_trivial,
      real_inner_self_eq_norm_sq, real_inner_comm x y, angSq]; ring
  have h2 : ⟪c • x + d • y, ‖x‖ ^ 2 • y - ⟪x, y⟫_ℝ • x⟫_ℝ = d * angSq x y := by
    simp only [inner_add_left, inner_sub_right, inner_smul_left, inner_smul_right, conj_trivial,
      real_inner_self_eq_norm_sq, real_inner_comm x y, angSq]; ring
  rw [h, inner_zero_left] at h1 h2
  exact ⟨(mul_eq_zero.1 h1.symm).resolve_right hℓ, (mul_eq_zero.1 h2.symm).resolve_right hℓ⟩

theorem angSq_pos {x y : E} (hℓ : angSq x y ≠ 0) : 0 < angSq x y := by
  refine lt_of_le_of_ne ?_ (Ne.symm hℓ)
  have := real_inner_mul_inner_self_le x y
  rw [real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq] at this
  rw [angSq]; nlinarith

theorem finrank_plane {x y : E} (hℓ : angSq x y ≠ 0) :
    Module.finrank ℝ (Submodule.span ℝ {x, y}) = 2 := by
  have h : LinearIndependent ℝ ![x, y] := LinearIndependent.pair_iff.2 fun _ _ h => angSq_indep hℓ h
  have e : range ![x, y] = {x, y} := by
    ext z; simp [Fin.exists_fin_two, eq_comm, or_comm]
  rw [← e, finrank_span_eq_card h]; simp

theorem norm_eccVec_sq (hμ : μ ≠ 0) {x y : E} (hx : x ≠ 0) :
    ‖eccVec μ x y‖ ^ 2 = 1 + 2 * energy μ x y * angSq x y / μ ^ 2 := by
  have hp : 0 < ‖x‖ := norm_pos_iff.2 hx
  rw [← real_inner_self_eq_norm_sq, eccVec]
  simp only [inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right, conj_trivial,
    real_inner_self_eq_norm_sq, real_inner_comm x y, angSq, energy]
  field_simp; ring

theorem inner_eccVec (hμ : μ ≠ 0) {x y : E} (hx : x ≠ 0) :
    ⟪eccVec μ x y, x⟫_ℝ = angSq x y / μ - ‖x‖ := by
  have hp : 0 < ‖x‖ := norm_pos_iff.2 hx
  rw [eccVec]
  simp only [inner_sub_left, inner_smul_left, conj_trivial, real_inner_self_eq_norm_sq,
    real_inner_comm x y, angSq]
  field_simp

/-- The distance, inside the plane `P`, from a point to the line `⟪e, x⟫ = p`, where `e ∈ P`. -/
theorem infDist_line {P : Submodule ℝ E} {e : E} (he : e ∈ P) (he0 : e ≠ 0) (p : ℝ) {x : E}
    (hx : x ∈ P) : ‖e‖ * infDist x {y | y ∈ P ∧ ⟪e, y⟫_ℝ = p} = |p - ⟪e, x⟫_ℝ| := by
  have hn : 0 < ‖e‖ := norm_pos_iff.2 he0
  have hmem : x + ((p - ⟪e, x⟫_ℝ) / ‖e‖ ^ 2) • e ∈ {y | y ∈ P ∧ ⟪e, y⟫_ℝ = p} := by
    refine ⟨P.add_mem hx (P.smul_mem _ he), ?_⟩
    rw [inner_add_right, inner_smul_right, real_inner_self_eq_norm_sq]; field_simp; ring
  refine le_antisymm ?_ ?_
  · have h1 := infDist_le_dist_of_mem (x := x) hmem
    rw [dist_self_add_right, norm_smul, norm_div, norm_pow, norm_norm, Real.norm_eq_abs] at h1
    calc ‖e‖ * _ ≤ ‖e‖ * (|p - ⟪e, x⟫_ℝ| / ‖e‖ ^ 2 * ‖e‖) := by gcongr
      _ = _ := by field_simp
  · rw [← div_le_iff₀' hn]
    refine (le_infDist ⟨_, hmem⟩).2 fun y hy => ?_
    rw [div_le_iff₀' hn, ← hy.2, ← inner_sub_right, dist_comm, dist_eq_norm]
    exact abs_real_inner_le_norm _ _

/-- Entry 2, **Kepler's first law**. Let `r` solve the inverse-square equation `r'' = -μ r / |r|³` on an
interval `J` with nonzero angular momentum `ℓ`, and let `E` be its energy (per unit mass). Then the orbit
lies in a plane `P` through the centre and on a conic of that plane with a focus at the centre and
eccentricity `ε = √(1 + 2 E ℓ² / μ²)`: if `ε = 0` it is the circle of radius `ℓ² / μ` about the centre, and if
`ε ≠ 0` there is a line `D` of `P` (the directrix, which misses the focus) such that the distance to the centre is
`ε` times the distance to `D`. The force may be attractive (`μ > 0`) or repulsive (`μ < 0`); in the
repulsive case `ε > 1`, see `one_lt_eccentricity`. -/
theorem kepler_first (hμ : μ ≠ 0) (h : Motion μ J r v) {t₀ : ℝ} (ht₀ : t₀ ∈ J)
    (hℓ : angSq (r t₀) (v t₀) ≠ 0) :
    ∃ (P : Submodule ℝ E) (ε : ℝ), Module.finrank ℝ P = 2 ∧
      ε = √(1 + 2 * energy μ (r t₀) (v t₀) * angSq (r t₀) (v t₀) / μ ^ 2) ∧
      (∀ t ∈ J, r t ∈ P) ∧
      (ε = 0 → ∀ t ∈ J, dist (r t) 0 = angSq (r t₀) (v t₀) / μ) ∧
      (ε ≠ 0 → ∃ e ∈ P, e ≠ 0 ∧ ∃ p ≠ 0, ∀ t ∈ J,
        dist (r t) 0 = ε * infDist (r t) {y | y ∈ P ∧ ⟪e, y⟫_ℝ = p}) := by
  set e := eccVec μ (r t₀) (v t₀) with he
  have hr0 := h.ne_zero t₀ ht₀
  have hε : ‖e‖ = √(1 + 2 * energy μ (r t₀) (v t₀) * angSq (r t₀) (v t₀) / μ ^ 2) := by
    rw [← norm_eccVec_sq hμ hr0, sqrt_sq (norm_nonneg _)]
  have hpolar : ∀ t ∈ J, ‖r t‖ = angSq (r t₀) (v t₀) / μ - ⟪e, r t⟫_ℝ := fun t ht => by
    rw [he, h.eccVec_const hμ ht₀ ht, inner_eccVec hμ (h.ne_zero t ht), h.angSq_const ht ht₀]; ring
  have hplane : ∀ t ∈ J, r t ∈ Submodule.span ℝ {r t₀, v t₀} := fun t ht => h.mem_plane ht ht₀ hℓ
  have heP : e ∈ Submodule.span ℝ {r t₀, v t₀} := by
    have h1 : r t₀ ∈ Submodule.span ℝ {r t₀, v t₀} := Submodule.subset_span (by simp)
    have h2 : v t₀ ∈ Submodule.span ℝ {r t₀, v t₀} := Submodule.subset_span (by simp)
    exact Submodule.sub_mem _ (Submodule.smul_mem _ _ (Submodule.sub_mem _ (Submodule.smul_mem _ _ h1)
      (Submodule.smul_mem _ _ h2))) (Submodule.smul_mem _ _ h1)
  refine ⟨_, ‖e‖, finrank_plane hℓ, hε, hplane, fun h0 t ht => ?_, fun h0 => ?_⟩
  · rw [dist_zero_right, hpolar t ht, norm_eq_zero.1 h0, inner_zero_left, sub_zero]
  · refine ⟨e, heP, norm_ne_zero_iff.1 h0, angSq (r t₀) (v t₀) / μ, div_ne_zero hℓ hμ,
      fun t ht => ?_⟩
    rw [infDist_line heP (norm_ne_zero_iff.1 h0) _ (hplane t ht), ← hpolar t ht, abs_norm,
      dist_zero_right]

/-- Entry 2, in a repulsive inverse-square field the orbits with nonzero angular momentum are hyperbolic:
the eccentricity is larger than `1`. -/
theorem one_lt_eccentricity (hμ : μ < 0) {x y : E} (hx : x ≠ 0) (hℓ : angSq x y ≠ 0) :
    1 < √(1 + 2 * energy μ x y * angSq x y / μ ^ 2) := by
  have hE : 0 < energy μ x y := by
    have h1 : μ / ‖x‖ < 0 := div_neg_of_neg_of_pos hμ (norm_pos_iff.2 hx)
    have h2 := sq_nonneg ‖y‖
    rw [energy]; linarith
  have h3 := angSq_pos hℓ
  have h4 : 0 < 2 * energy μ x y * angSq x y / μ ^ 2 := by
    have := hμ.ne
    positivity
  rw [lt_sqrt zero_le_one]; linarith

/-- The semi-major axis `a = -μ / (2 E)` of an orbit of negative energy. -/
noncomputable def semiMajor (μ : ℝ) (r v : E) : ℝ := -μ / (2 * energy μ r v)

theorem energy_eq (hμ : 0 < μ) {x y : E} (hE : energy μ x y < 0) :
    0 < semiMajor μ x y ∧ 2 * energy μ x y = -(μ / semiMajor μ x y) := by
  have h1 : 2 * energy μ x y < 0 := by linarith
  refine ⟨div_pos_of_neg_of_neg (by linarith) h1, ?_⟩
  rw [semiMajor]; field_simp

theorem Motion.norm_le (hμ : 0 < μ) (h : Motion μ J r v) {t₀ : ℝ} (ht₀ : t₀ ∈ J)
    (hE : energy μ (r t₀) (v t₀) < 0) {t : ℝ} (ht : t ∈ J) :
    ‖r t‖ ≤ 2 * semiMajor μ (r t₀) (v t₀) := by
  obtain ⟨ha, hE2⟩ := energy_eq hμ hE
  have hp := h.norm_pos ht
  have h1 := h.energy_const ht ht₀
  have h2 : 0 ≤ ‖v t‖ ^ 2 := sq_nonneg _
  have h3 : μ / (2 * semiMajor μ (r t₀) (v t₀)) ≤ μ / ‖r t‖ := by
    have : μ / (2 * semiMajor μ (r t₀) (v t₀)) = μ / semiMajor μ (r t₀) (v t₀) / 2 := by
      field_simp
    have h4 : energy μ (r t) (v t) = ‖v t‖ ^ 2 / 2 - μ / ‖r t‖ := rfl
    rw [this]; linarith
  rwa [div_le_div_iff_of_pos_left hμ (by linarith) hp] at h3

/-- Entry 3, **bounded orbits are those of negative energy**: in an attractive inverse-square field a
solution on the whole time axis is bounded if and only if its energy is negative. -/
theorem bounded_iff (hμ : 0 < μ) (h : Motion μ univ r v) :
    (∃ M, ∀ t, ‖r t‖ ≤ M) ↔ energy μ (r 0) (v 0) < 0 := by
  refine ⟨fun ⟨M, hM⟩ => ?_, fun hE => ⟨_, fun t => h.norm_le hμ (mem_univ 0) hE (mem_univ t)⟩⟩
  by_contra hE
  push Not at hE
  have hM0 : 0 < M := (h.norm_pos (mem_univ 0)).trans_le (hM 0)
  have hc : 0 < μ / M := by positivity
  -- virial identity: `(r · v)' = 2 E + μ / |r| ≥ μ / M`
  have h1 : ∀ t, μ / M ≤ ‖v t‖ ^ 2 - μ / ‖r t‖ := fun t => by
    have e1 := h.energy_const (mem_univ t) (mem_univ 0)
    have e2 : energy μ (r t) (v t) = ‖v t‖ ^ 2 / 2 - μ / ‖r t‖ := rfl
    have e3 : μ / M ≤ μ / ‖r t‖ := div_le_div_of_nonneg_left hμ.le (h.norm_pos (mem_univ t)) (hM t)
    linarith
  set f0 := ⟪r 0, v 0⟫_ℝ with hf0
  have h2 : ∀ t, 0 ≤ t → f0 + μ / M * t ≤ ⟪r t, v t⟫_ℝ := fun t ht => by
    have hd : ∀ t, HasDerivAt (fun t => ⟪r t, v t⟫_ℝ - μ / M * t) (‖v t‖ ^ 2 - μ / ‖r t‖ - μ / M) t :=
      fun t => by
        simpa using (h.hasDerivAt_inner (mem_univ t)).fun_sub ((hasDerivAt_id t).const_mul (μ / M))
    have hm := monotone_of_deriv_nonneg (fun t => (hd t).differentiableAt) (fun t => by
      rw [(hd t).deriv]; linarith [h1 t]) ht
    simp only [mul_zero, sub_zero, ← hf0] at hm; linarith
  have h3 : ∀ t, 0 ≤ t → 2 * f0 * t + μ / M * t ^ 2 ≤ M ^ 2 := fun t ht => by
    have hd : ∀ t, HasDerivAt (fun t => ‖r t‖ ^ 2 - (2 * f0 * t + μ / M * t ^ 2))
        (2 * ⟪r t, v t⟫_ℝ - (2 * f0 + μ / M * (2 * t))) t := fun t => by
      refine ((h.velocity t (mem_univ t)).norm_sq.fun_sub (((hasDerivAt_id t).const_mul (2 * f0)).fun_add
        (((hasDerivAt_id t).fun_pow 2).const_mul (μ / M)))).congr_deriv ?_
      simp
    have hm : MonotoneOn (fun t => ‖r t‖ ^ 2 - (2 * f0 * t + μ / M * t ^ 2)) (Ici 0) := by
      refine monotoneOn_of_deriv_nonneg (convex_Ici 0)
        (fun t _ => (hd t).continuousAt.continuousWithinAt)
        (fun t _ => (hd t).differentiableAt.differentiableWithinAt) fun t ht => ?_
      rw [interior_Ici] at ht
      rw [(hd t).deriv]; linarith [h2 t (le_of_lt ht)]
    have h4 := hm (mem_Ici.2 le_rfl) (mem_Ici.2 ht) ht
    have h5 : ‖r t‖ ^ 2 ≤ M ^ 2 := pow_le_pow_left₀ (norm_nonneg _) (hM t) 2
    have h6 := sq_nonneg ‖r 0‖
    simp only at h4; linarith
  obtain ⟨t, ht⟩ : ∃ t, t = (M ^ 2 + 1 + 2 * |f0|) / (μ / M) + 1 := ⟨_, rfl⟩
  have ht1 : 1 ≤ t := by
    have : 0 ≤ (M ^ 2 + 1 + 2 * |f0|) / (μ / M) := by positivity
    linarith
  have h7 : M ^ 2 + 1 ≤ 2 * f0 + μ / M * t := by
    have e1 : μ / M * t = M ^ 2 + 1 + 2 * |f0| + μ / M := by rw [ht]; field_simp
    linarith [neg_abs_le f0]
  have h8 := h3 t (by linarith)
  nlinarith [sq_nonneg M]

/-- Entries 2 and 3, for negative energy and nonzero angular momentum the orbit lies on the **ellipse** with
foci at the centre and at `-2 a e` (`e` the eccentricity vector, `|e| < 1`), with semi-major axis
`a = -μ / (2 E)`: the sum of the distances to the foci is `2 a`, and the distance of the foci is `2 a |e|`. -/
theorem orbit_ellipse (hμ : 0 < μ) (h : Motion μ J r v) {t₀ : ℝ} (ht₀ : t₀ ∈ J)
    (hℓ : angSq (r t₀) (v t₀) ≠ 0) (hE : energy μ (r t₀) (v t₀) < 0) :
    ‖eccVec μ (r t₀) (v t₀)‖ < 1 ∧ ∀ t ∈ J,
      dist (r t) 0 + dist (r t) (-(2 * semiMajor μ (r t₀) (v t₀)) • eccVec μ (r t₀) (v t₀)) =
        2 * semiMajor μ (r t₀) (v t₀) := by
  obtain ⟨ha, hE2⟩ := energy_eq hμ hE
  have hle := fun t ht => h.norm_le hμ ht₀ hE (t := t) ht
  set a := semiMajor μ (r t₀) (v t₀)
  have hr0 := h.ne_zero t₀ ht₀
  have hsq := norm_eccVec_sq hμ.ne' (y := v t₀) hr0
  have hℓ0 := angSq_pos hℓ
  rw [hE2] at hsq
  have hs2 : ‖eccVec μ (r t₀) (v t₀)‖ ^ 2 = 1 - angSq (r t₀) (v t₀) / (μ * a) := by
    rw [hsq]; field_simp; ring
  refine ⟨?_, fun t ht => ?_⟩
  · have : 0 < angSq (r t₀) (v t₀) / (μ * a) := by positivity
    have h1 : ‖eccVec μ (r t₀) (v t₀)‖ ^ 2 < 1 ^ 2 := by linarith
    exact lt_of_pow_lt_pow_left₀ 2 zero_le_one h1
  · have hin : ⟪eccVec μ (r t₀) (v t₀), r t⟫_ℝ = angSq (r t₀) (v t₀) / μ - ‖r t‖ := by
      rw [h.eccVec_const hμ.ne' ht₀ ht, inner_eccVec hμ.ne' (h.ne_zero t ht), h.angSq_const ht ht₀]
    have h2 : dist (r t) (-(2 * a) • eccVec μ (r t₀) (v t₀)) = 2 * a - ‖r t‖ := by
      rw [← sq_eq_sq₀ dist_nonneg (by linarith [hle t ht]), dist_eq_norm, neg_smul, sub_neg_eq_add,
        norm_add_sq_real, inner_smul_right, real_inner_comm, hin, norm_smul, mul_pow, hs2,
        Real.norm_eq_abs, sq_abs]
      field_simp; ring
    rw [h2, dist_zero_right]; ring

/-- Solution of the rotation equation `z' = k σ w`, `w' = -k σ z`, where `S' = σ`, `S(0) = 0`. -/
theorem rotation {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] {S σ : ℝ → ℝ} {k : ℝ}
    {z w : ℝ → F} (hS : ∀ t, HasDerivAt S (σ t) t) (hS0 : S 0 = 0)
    (hz : ∀ t, HasDerivAt z ((k * σ t) • w t) t) (hw : ∀ t, HasDerivAt w (-(k * σ t) • z t) t) (t : ℝ) :
    z t = cos (k * S t) • z 0 + sin (k * S t) • w 0 := by
  have hc : ∀ t, HasDerivAt (fun t => cos (k * S t)) (-(k * σ t) * sin (k * S t)) t := fun t =>
    (((hS t).const_mul k).cos).congr_deriv (by ring)
  have hs : ∀ t, HasDerivAt (fun t => sin (k * S t)) ((k * σ t) * cos (k * S t)) t := fun t =>
    (((hS t).const_mul k).sin).congr_deriv (by ring)
  have h1 := Central.const_on isOpen_univ ordConnected_univ
    (f := fun t => cos (k * S t) • z t - sin (k * S t) • w t) (fun t _ =>
      (((hc t).fun_smul (hz t)).fun_sub ((hs t).fun_smul (hw t))).congr_deriv (by module))
    (mem_univ t) (mem_univ 0)
  have h2 := Central.const_on isOpen_univ ordConnected_univ
    (f := fun t => sin (k * S t) • z t + cos (k * S t) • w t) (fun t _ =>
      (((hs t).fun_smul (hz t)).fun_add ((hc t).fun_smul (hw t))).congr_deriv (by module))
    (mem_univ t) (mem_univ 0)
  simp only [hS0, mul_zero, cos_zero, sin_zero, one_smul, zero_smul, sub_zero, zero_add] at h1 h2
  have h3 : z t = (cos (k * S t) ^ 2 + sin (k * S t) ^ 2) • z t := by
    rw [cos_sq_add_sin_sq, one_smul]
  rw [← h1, ← h2, h3]
  simp only [cos_sq_add_sin_sq, one_smul]
  calc z t = (cos (k * S t) ^ 2 + sin (k * S t) ^ 2) • z t := h3
    _ = _ := by module

/-- Entry 3, **Kepler's third law**. Let `r` be a solution on the whole time axis of the inverse-square
equation with negative energy and nonzero angular momentum (a bound orbit, see `orbit_ellipse`, which also
says that `a` is the semi-major axis). Here `μ > 0` (attraction); by `bounded_iff` negative energy means
that the orbit is bounded. Then `r` is periodic, and its smallest positive period `T` satisfies
`T² = 4 π² a³ / μ`. Bound solutions do exist on the whole axis by `bound_global`. -/
theorem kepler_third (hμ : 0 < μ) (h : Motion μ univ r v) (hℓ : angSq (r 0) (v 0) ≠ 0)
    (hE : energy μ (r 0) (v 0) < 0) :
    ∃ T > 0, Function.Periodic r T ∧ (∀ T' > 0, Function.Periodic r T' → T ≤ T') ∧
      T ^ 2 = 4 * π ^ 2 * semiMajor μ (r 0) (v 0) ^ 3 / μ := by
  obtain ⟨ha, hE2⟩ := energy_eq hμ hE
  have hle := fun t => h.norm_le hμ (mem_univ 0) hE (t := t) (mem_univ t)
  set a := semiMajor μ (r 0) (v 0)
  have hρ := fun t => h.norm_pos (mem_univ t)
  have hen : ∀ t, ‖v t‖ ^ 2 = 2 * μ / ‖r t‖ - μ / a := fun t => by
    have h1 := h.energy_const (mem_univ t) (mem_univ 0)
    have h2 : energy μ (r t) (v t) = ‖v t‖ ^ 2 / 2 - μ / ‖r t‖ := rfl
    have h3 : 2 * μ / ‖r t‖ = 2 * (μ / ‖r t‖) := by ring
    rw [h3]; linarith
  set k := √(μ / a) with hk
  have hk0 : 0 < k := sqrt_pos.2 (by positivity)
  have hk2 : k ^ 2 = μ / a := sq_sqrt (by positivity)
  have hμk : μ = k ^ 2 * a := by rw [hk2]; field_simp
  have hrc : Continuous r := continuous_iff_continuousAt.2 fun t =>
    (h.velocity t (mem_univ t)).continuousAt
  have hσc : Continuous fun t => ‖r t‖⁻¹ := hrc.norm.inv₀ fun t => (hρ t).ne'
  -- the regularised time `S`, with `dS/dt = 1 / |r|`
  set S : ℝ → ℝ := fun t => ∫ u in (0 : ℝ)..t, ‖r u‖⁻¹ with hSd
  have hS : ∀ t, HasDerivAt S ‖r t‖⁻¹ t := fun t =>
    intervalIntegral.integral_hasDerivAt_right (hσc.intervalIntegrable _ _)
      (hσc.stronglyMeasurableAtFilter _ _) hσc.continuousAt
  have hS0 : S 0 = 0 := by simp [hSd]
  have hScont : Continuous S := continuous_iff_continuousAt.2 fun t => (hS t).continuousAt
  have hSmono : StrictMono S := strictMono_of_deriv_pos fun t => by
    rw [(hS t).deriv]; exact inv_pos.2 (hρ t)
  have hSsurj : Function.Surjective S := by
    have hm : Monotone fun t => S t - (2 * a)⁻¹ * t := by
      have hd : ∀ t, HasDerivAt (fun t => S t - (2 * a)⁻¹ * t) (‖r t‖⁻¹ - (2 * a)⁻¹) t := fun t => by
        simpa using (hS t).fun_sub ((hasDerivAt_id t).const_mul (2 * a)⁻¹)
      refine monotone_of_deriv_nonneg (fun t => (hd t).differentiableAt) fun t => ?_
      rw [(hd t).deriv, sub_nonneg]
      exact inv_anti₀ (hρ t) (hle t)
    have h2a : 0 < (2 * a)⁻¹ := by positivity
    refine hScont.surjective ?_ ?_
    · refine Filter.tendsto_atTop_mono' _ ?_ (Filter.tendsto_id.const_mul_atTop h2a)
      filter_upwards [Filter.eventually_ge_atTop 0] with t ht
      have := hm ht
      simp only [hS0, mul_zero, sub_zero, id] at this ⊢; linarith
    · refine Filter.tendsto_atBot_mono' _ ?_ (Filter.tendsto_id.const_mul_atBot h2a)
      filter_upwards [Filter.eventually_le_atBot 0] with t ht
      have := hm ht
      simp only [hS0, mul_zero, sub_zero, id] at this ⊢; linarith
  -- in the time `S` the position turns uniformly about the centre of the ellipse
  set e := eccVec μ (r 0) (v 0) with he
  have hvec := rotation (k := k) (z := fun t => r t + a • e) (w := fun t => (‖r t‖ / k) • v t) hS hS0
    (fun t => ((h.velocity t (mem_univ t)).add_const _).congr_deriv (by
      have := (hρ t).ne'
      match_scalars; field_simp))
    (fun t => by
      have hp := hρ t
      refine (((h.hasDerivAt_norm (mem_univ t)).div_const k).fun_smul
        (h.newton t (mem_univ t))).congr_deriv ?_
      rw [he, h.eccVec_const hμ.ne' (mem_univ 0) (mem_univ t), eccVec, hen, hμk]
      match_scalars <;> field_simp <;> ring)
  have hnorm := rotation (F := ℝ) (k := k) (z := fun t => ‖r t‖ - a) (w := fun t => ⟪r t, v t⟫_ℝ / k)
    hS hS0
    (fun t => ((h.hasDerivAt_norm (mem_univ t)).sub_const _).congr_deriv (by
      have := (hρ t).ne'
      rw [smul_eq_mul]; field_simp))
    (fun t => ((h.hasDerivAt_inner (mem_univ t)).div_const k).congr_deriv (by
      have := (hρ t).ne'
      rw [hen, hμk, smul_eq_mul]; field_simp; ring))
  simp only [smul_eq_mul] at hnorm
  set α := ‖r 0‖ - a
  set β := ⟪r 0, v 0⟫_ℝ / k
  -- Kepler's equation: the time as a function of `S`
  have hkep : ∀ t, t = a * S t + (sin (k * S t) * α - cos (k * S t) * β) / k + β / k := fun t => by
    have h1 := Central.const_on isOpen_univ ordConnected_univ
      (f := fun t => t - (a * S t + (sin (k * S t) * α - cos (k * S t) * β) / k)) (fun t _ => by
        have hl := (hS t).const_mul k
        refine ((hasDerivAt_id t).fun_sub (((hS t).const_mul a).fun_add
          (((hl.sin.mul_const α).fun_sub (hl.cos.mul_const β)).div_const k))).congr_deriv ?_
        have h2 : ‖r t‖ = a + cos (k * S t) * α + sin (k * S t) * β := by linarith [hnorm t]
        have h3 := (hρ t).ne'
        field_simp
        linear_combination h2) (mem_univ t) (mem_univ 0)
    simp only [hS0, mul_zero, sin_zero, cos_zero, zero_mul, one_mul, zero_sub, zero_add] at h1
    linear_combination h1
  have hT0 : 0 < 2 * π * a / k := by positivity
  have hshift : ∀ t, S (t + 2 * π * a / k) = S t + 2 * π / k := fun t => by
    obtain ⟨t', ht'⟩ := hSsurj (S t + 2 * π / k)
    have e1 : k * S t' = k * S t + 2 * π := by rw [ht']; field_simp
    have h1 := hkep t'
    rw [e1, sin_add_two_pi, cos_add_two_pi, ht'] at h1
    have h2 : t' = t + 2 * π * a / k := by
      conv_rhs => rw [hkep t]
      rw [h1]; ring
    rw [← h2, ht']
  refine ⟨2 * π * a / k, hT0, fun t => ?_, fun T' hT' hper => ?_, ?_⟩
  · have h1 := hvec (t + 2 * π * a / k)
    have e1 : k * (S t + 2 * π / k) = k * S t + 2 * π := by field_simp
    rw [hshift, e1, sin_add_two_pi, cos_add_two_pi, ← hvec t] at h1
    exact add_right_cancel h1
  · by_contra hlt
    push Not at hlt
    have h1 := hvec T'
    have hr : r T' = r 0 := by simpa using hper 0
    have h2 : 0 < S T' := by rw [← hS0]; exact hSmono hT'
    have h3 : k * S T' < 2 * π := by
      have := hSmono hlt
      have h4 := hshift 0
      rw [zero_add, hS0, zero_add] at h4
      rw [h4, lt_div_iff₀ hk0] at this; linarith
    have hp := hρ 0
    have h5 : ((cos (k * S T') - 1) * (a / ‖r 0‖)) • r 0 + (sin (k * S T') * (‖r 0‖ / k) -
        (cos (k * S T') - 1) * (a * ⟪r 0, v 0⟫_ℝ / μ)) • v 0 = 0 := by
      simp only [hr] at h1
      have h6 : r 0 + a • e = (a / ‖r 0‖) • r 0 - (a * ⟪r 0, v 0⟫_ℝ / μ) • v 0 := by
        rw [he, eccVec, hen]
        match_scalars <;> field_simp <;> ring
      rw [h6] at h1
      have h7 := sub_eq_zero.2 h1.symm
      refine Eq.trans ?_ h7
      module
    have h7 := (angSq_indep hℓ h5).1
    have h8 : cos (k * S T') = 1 := by
      have : a / ‖r 0‖ ≠ 0 := by positivity
      linarith [(mul_eq_zero.1 h7).resolve_right this]
    have h9 := (cos_eq_one_iff_of_lt_of_lt (by linarith [mul_pos hk0 h2, pi_pos]) h3).1 h8
    exact (mul_pos hk0 h2).ne' h9
  · rw [div_pow, hk2]; field_simp; ring

/-- Entry 3, **bound orbits exist for all times**: for initial values with negative energy and nonzero
angular momentum the inverse-square equation has a solution on the whole time axis. -/
theorem bound_global [FiniteDimensional ℝ E] (hμ : 0 < μ) {x y : E} (hx : x ≠ 0) (hℓ : angSq x y ≠ 0)
    (hE : energy μ x y < 0) : ∃ r v : ℝ → E, Motion μ univ r v ∧ r 0 = x ∧ v 0 = y := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  haveI : ProperSpace E := FiniteDimensional.proper ℝ E
  set f : E × E → E × E := fun p => (p.2, -(μ / ‖p.1‖ ^ 3) • p.1)
  set Ω : Set (E × E) := {p | p.1 ≠ 0}
  have hΩ : IsOpen Ω := isOpen_ne_fun continuous_fst continuous_const
  have hf : ContDiffOn ℝ 1 f Ω := by
    refine contDiffOn_snd.prodMk (ContDiffOn.smul ?_ contDiffOn_fst)
    have hn : ContDiffOn ℝ 1 (fun p : E × E => ‖p.1‖) Ω := fun p hp =>
      (contDiffAt_fst.norm ℝ hp).contDiffWithinAt
    exact (contDiffOn_const.div (hn.pow 3) fun p hp => pow_ne_zero 3 (norm_ne_zero_iff.2 hp)).neg
  have hv := Undergrad.ODE.Field.of_contDiffOn hΩ hf
  obtain ⟨J, γ, hm⟩ := Undergrad.ODE.exists_maximal (t₀ := 0) (x₀ := (x, y)) hv ⟨mem_univ _, hx⟩
  have hs := hm.1
  have hmot : Motion μ J (fun t => (γ t).1) fun t => (γ t).2 :=
    ⟨hs.isOpen, hs.conn, fun t ht => (hs.graph t ht).2, fun t ht =>
      (ContinuousLinearMap.fst ℝ E E).hasFDerivAt.comp_hasDerivAt t (hs.deriv t ht), fun t ht =>
      (ContinuousLinearMap.snd ℝ E E).hasFDerivAt.comp_hasDerivAt t (hs.deriv t ht)⟩
  have hi : γ 0 = (x, y) := hs.init
  have hℓ' : angSq (γ 0).1 (γ 0).2 ≠ 0 := by rw [hi]; exact hℓ
  have hE' : energy μ (γ 0).1 (γ 0).2 < 0 := by rw [hi]; exact hE
  -- the solution stays in a compact subset of the phase space
  set m := angSq (γ 0).1 (γ 0).2 / μ / (1 + ‖eccVec μ (γ 0).1 (γ 0).2‖)
  have hm0 : 0 < m := by have := angSq_pos hℓ'; positivity
  set K : Set (E × E) := {p | m ≤ ‖p.1‖} ∩
    closedBall 0 (2 * semiMajor μ (γ 0).1 (γ 0).2) ×ˢ closedBall 0 √(2 * μ / m)
  have hK : IsCompact K := ((isCompact_closedBall _ _).prod (isCompact_closedBall _ _)).inter_left
    (isClosed_le continuous_const continuous_fst.norm)
  have hKΩ : K ⊆ Ω := fun p hp => norm_pos_iff.1 (hm0.trans_le hp.1)
  have hstay : ∀ t ∈ J, γ t ∈ K := fun t ht => by
    have hp := hmot.norm_pos ht
    have h1 : m ≤ ‖(γ t).1‖ := by
      have h2 : ⟪eccVec μ (γ 0).1 (γ 0).2, (γ t).1⟫_ℝ = angSq (γ 0).1 (γ 0).2 / μ - ‖(γ t).1‖ := by
        rw [hmot.eccVec_const hμ.ne' hs.mem ht, inner_eccVec hμ.ne' (hmot.ne_zero t ht),
          hmot.angSq_const ht hs.mem]
      have h3 := (abs_le.1 (abs_real_inner_le_norm (eccVec μ (γ 0).1 (γ 0).2) (γ t).1)).2
      rw [div_le_iff₀ (by positivity)]; linarith
    refine ⟨h1, mem_closedBall_zero_iff.2 (hmot.norm_le hμ hs.mem hE' ht), mem_closedBall_zero_iff.2 ?_⟩
    refine le_sqrt_of_sq_le ?_
    have h4 : energy μ (γ t).1 (γ t).2 = ‖(γ t).2‖ ^ 2 / 2 - μ / ‖(γ t).1‖ := rfl
    have h5 := hmot.energy_const ht hs.mem
    have h6 : μ / ‖(γ t).1‖ ≤ μ / m := div_le_div_of_nonneg_left hμ.le hm0 h1
    have h7 : 2 * μ / m = 2 * (μ / m) := by ring
    rw [h7]; linarith
  have hcl : IsClosed J := by
    refine isClosed_of_closure_subset fun b hb => ?_
    by_contra hbJ
    have h1 := Undergrad.ODE.exit_compact hv hm hb hbJ ((isCompact_closedBall b 1).prod hK)
      (prod_mono (subset_univ _) hKΩ)
    haveI := mem_closure_iff_nhdsWithin_neBot.1 hb
    obtain ⟨t, h2, h3, h4⟩ := (h1.and ((Filter.Eventually.filter_mono nhdsWithin_le_nhds
      (closedBall_mem_nhds b one_pos)).and self_mem_nhdsWithin)).exists
    exact h2 ⟨h3, hstay t h4⟩
  have hJ : J = univ := IsClopen.eq_univ ⟨hcl, hs.isOpen⟩ ⟨0, hs.mem⟩
  rw [hJ] at hmot
  exact ⟨_, _, hmot, by rw [hi], by rw [hi]⟩

end Discipline.Kepler
