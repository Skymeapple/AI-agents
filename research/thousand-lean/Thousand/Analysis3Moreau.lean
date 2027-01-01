import Thousand.AnalysisFenchelMoreau
import Thousand.Analysis3Kachurovskii
import Mathlib.Analysis.InnerProductSpace.Calculus
import Mathlib.Analysis.InnerProductSpace.Dual
import Mathlib.Analysis.Calculus.Gradient.Basic

/-! # Moreau's theorem on the Moreau–Yosida regularization -/

open Filter Topology Set Thousand.FenchelMoreau
open scoped RealInnerProductSpace

namespace Thousand.Moreau

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]

/-- The subdifferential of an extended real function at a point where it is finite (empty at the other points). -/
def subdifferential (φ : H → EReal) (x : H) : Set H :=
  {p | ∃ r : ℝ, φ x = r ∧ ∀ y, ((r + ⟪p, y - x⟫ : ℝ) : EReal) ≤ φ y}

/-- The Moreau envelope `φ_α(x) = inf_y (‖y - x‖² / (2α) + φ(y))`. -/
noncomputable def envelope (φ : H → EReal) (α : ℝ) (x : H) : EReal :=
  ⨅ y, ((‖y - x‖ ^ 2 / (2 * α) : ℝ) : EReal) + φ y

/-- The subdifferential is a monotone relation. -/
lemma subdifferential_mono {φ : H → EReal} {x y p q : H} (hp : p ∈ subdifferential φ x) (hq : q ∈ subdifferential φ y) :
    0 ≤ ⟪p - q, x - y⟫ := by
  obtain ⟨r, hr, h1⟩ := hp
  obtain ⟨s, hs, h2⟩ := hq
  have h3 := h1 y
  have h4 := h2 x
  rw [hs, EReal.coe_le_coe_iff] at h3
  rw [hr, EReal.coe_le_coe_iff] at h4
  have h5 : ⟪p, y - x⟫ = -⟪p, x - y⟫ := by rw [← inner_neg_right, neg_sub]
  rw [inner_sub_left]; linarith

/-- The quadratic identity behind the strong convexity of `y ↦ ‖y - x‖²`. -/
lemma parallelogram (x y z : H) : ‖(1 / 2 : ℝ) • y + (1 / 2 : ℝ) • z - x‖ ^ 2 =
    ‖y - x‖ ^ 2 / 2 + ‖z - x‖ ^ 2 / 2 - ‖y - z‖ ^ 2 / 4 := by
  have h := parallelogram_law_with_norm ℝ (y - x) (z - x)
  have h1 : (1 / 2 : ℝ) • y + (1 / 2 : ℝ) • z - x = (1 / 2 : ℝ) • ((y - x) + (z - x)) := by module
  rw [h1, norm_smul, mul_pow]
  rw [sub_sub_sub_cancel_right] at h
  norm_num
  nlinarith

/-- Minimization of `‖y - x‖² / (2α) + r` over a closed convex set of pairs `(y, r)`. -/
lemma exists_min [CompleteSpace H] {S : Set (H × ℝ)} (hS : Convex ℝ S) (hcl : IsClosed S) (hne : S.Nonempty) {α : ℝ}
    (hα : 0 < α) (x : H) {b : ℝ} (hb : ∀ p ∈ S, b ≤ ‖p.1 - x‖ ^ 2 / (2 * α) + p.2) :
    ∃ p ∈ S, ∀ q ∈ S, ‖p.1 - x‖ ^ 2 / (2 * α) + p.2 ≤ ‖q.1 - x‖ ^ 2 / (2 * α) + q.2 := by
  set G : H × ℝ → ℝ := fun p => ‖p.1 - x‖ ^ 2 / (2 * α) + p.2 with hG
  have hbd : BddBelow (G '' S) := ⟨b, by rintro _ ⟨p, hp, rfl⟩; exact hb p hp⟩
  set m := sInf (G '' S) with hm
  have hmle : ∀ p ∈ S, m ≤ G p := fun p hp => csInf_le hbd (mem_image_of_mem G hp)
  have hex : ∀ n : ℕ, ∃ p ∈ S, G p < m + 1 / ((n : ℝ) + 1) := by
    intro n
    obtain ⟨_, ⟨p, hp, rfl⟩, h⟩ := exists_lt_of_csInf_lt (hne.image G)
      (show sInf (G '' S) < m + 1 / ((n : ℝ) + 1) by rw [← hm]; linarith [show (0 : ℝ) < 1 / ((n : ℝ) + 1) by positivity])
    exact ⟨p, hp, h⟩
  choose p hpS hp using hex
  have hkey : ∀ n k, ‖(p n).1 - (p k).1‖ ^ 2 ≤ 4 * α * (1 / ((n : ℝ) + 1) + 1 / ((k : ℝ) + 1)) := by
    intro n k
    have h1 := hmle _ (hS (hpS n) (hpS k) (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num))
    have h2 : G ((1 / 2 : ℝ) • p n + (1 / 2 : ℝ) • p k) =
        G (p n) / 2 + G (p k) / 2 - ‖(p n).1 - (p k).1‖ ^ 2 / (8 * α) := by
      simp only [hG, Prod.fst_add, Prod.smul_fst, Prod.snd_add, Prod.smul_snd, parallelogram, smul_eq_mul]
      field_simp; ring
    rw [h2] at h1
    have h3 : ‖(p n).1 - (p k).1‖ ^ 2 / (8 * α) ≤ (1 / ((n : ℝ) + 1) + 1 / ((k : ℝ) + 1)) / 2 := by
      linarith [hp n, hp k]
    rw [div_le_iff₀ (by positivity)] at h3
    linarith
  have hlim0 : Tendsto (fun n : ℕ => 1 / ((n : ℝ) + 1)) atTop (𝓝 0) := tendsto_one_div_add_atTop_nhds_zero_nat
  have hcau : CauchySeq fun n => (p n).1 := by
    refine Metric.cauchySeq_iff'.2 fun ε hε => ?_
    obtain ⟨N, hN⟩ := eventually_atTop.1 (hlim0.eventually (gt_mem_nhds (show 0 < ε ^ 2 / (8 * α) by positivity)))
    refine ⟨N, fun n hn => ?_⟩
    rw [dist_eq_norm]
    refine lt_of_pow_lt_pow_left₀ 2 hε.le ((hkey n N).trans_lt ?_)
    have h1 := hN n hn
    have h2 := hN N le_rfl
    calc _ < 4 * α * (ε ^ 2 / (8 * α) + ε ^ 2 / (8 * α)) := by gcongr
      _ = _ := by field_simp; ring
  obtain ⟨y, hy⟩ := cauchySeq_tendsto_of_complete hcau
  have hGl : Tendsto (fun n => G (p n)) atTop (𝓝 m) := by
    refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds (h := fun n : ℕ => m + 1 / ((n : ℝ) + 1)) ?_
      (fun n => hmle _ (hpS n)) fun n => (hp n).le
    simpa using hlim0.const_add m
  have hq : Tendsto (fun n => ‖(p n).1 - x‖ ^ 2 / (2 * α)) atTop (𝓝 (‖y - x‖ ^ 2 / (2 * α))) :=
    (((hy.sub_const x).norm).pow 2).div_const _
  have hr : Tendsto (fun n => (p n).2) atTop (𝓝 (m - ‖y - x‖ ^ 2 / (2 * α))) :=
    (hGl.sub hq).congr fun n => by simp [hG]
  refine ⟨(y, m - ‖y - x‖ ^ 2 / (2 * α)), hcl.mem_of_tendsto (hy.prodMk_nhds hr) (Eventually.of_forall hpS), fun q hq => ?_⟩
  have := hmle q hq
  simp only [add_sub_cancel]; exact this

lemma isClosed_epigraph {φ : H → EReal} (hl : LowerSemicontinuous φ) : IsClosed (epigraph φ) :=
  hl.isClosed_epigraph.preimage (f := fun p : H × ℝ => (p.1, (p.2 : EReal)))
    (continuous_fst.prodMk (continuous_coe_real_ereal.comp continuous_snd))

/-- A proper convex lower semicontinuous function has a continuous affine minorant. -/
lemma exists_minorant [CompleteSpace H] {φ : H → EReal} (hp : IsProper φ) (hc : Convex ℝ (epigraph φ))
    (hl : LowerSemicontinuous φ) : ∃ (u : H) (c : ℝ), ∀ y, ((⟪u, y⟫ - c : ℝ) : EReal) ≤ φ y := by
  obtain ⟨x₀, hx₀⟩ := hp.2
  have h1 : ∃ a : ℝ, (a : EReal) < φ x₀ := by
    obtain ⟨a, -, ha⟩ := EReal.lt_iff_exists_real_btwn.1 (bot_lt_iff_ne_bot.2 (hp.1 x₀)); exact ⟨a, ha⟩
  obtain ⟨a, ha⟩ := h1
  obtain ⟨L, c, h, -⟩ := exists_affine_minorant hp hc hl ha
  refine ⟨(InnerProductSpace.toDual ℝ H).symm L, c, fun y => ?_⟩
  rw [InnerProductSpace.toDual_symm_apply]; exact h y

lemma quad_lower (u x y : H) {α : ℝ} (hα : 0 < α) :
    ⟪u, x⟫ - α * ‖u‖ ^ 2 / 2 ≤ ‖y - x‖ ^ 2 / (2 * α) + ⟪u, y⟫ := by
  have h1 : 0 ≤ ‖(y - x) + α • u‖ ^ 2 := by positivity
  rw [norm_add_sq_real, norm_smul, mul_pow, inner_smul_right, Real.norm_eq_abs, sq_abs, real_inner_comm,
    inner_sub_right] at h1
  have h2 : ‖y - x‖ ^ 2 / (2 * α) + ⟪u, y⟫ - (⟪u, x⟫ - α * ‖u‖ ^ 2 / 2) =
      (‖y - x‖ ^ 2 + 2 * (α * (⟪u, y⟫ - ⟪u, x⟫)) + α ^ 2 * ‖u‖ ^ 2) / (2 * α) := by field_simp; ring
  have h3 := div_nonneg h1 (show 0 ≤ 2 * α by positivity)
  rw [← h2] at h3; linarith

/-- The resolvent point: the minimizer of the Moreau envelope, with its optimality condition. -/
lemma exists_prox [CompleteSpace H] {φ : H → EReal} (hp : IsProper φ) (hc : Convex ℝ (epigraph φ))
    (hl : LowerSemicontinuous φ) {α : ℝ} (hα : 0 < α) (x : H) :
    ∃ (y : H) (r : ℝ), φ y = r ∧ (1 / α) • (x - y) ∈ subdifferential φ y ∧
      envelope φ α x = ((‖y - x‖ ^ 2 / (2 * α) + r : ℝ) : EReal) := by
  obtain ⟨u, c, hu⟩ := exists_minorant hp hc hl
  obtain ⟨x₀, hx₀⟩ := hp.2
  have hfin : ∀ y, φ y ≠ ⊤ → ∃ r : ℝ, φ y = r := fun y hy => ⟨(φ y).toReal, (EReal.coe_toReal hy (hp.1 y)).symm⟩
  obtain ⟨r₀, hr₀⟩ := hfin x₀ hx₀
  obtain ⟨⟨y, r⟩, hyr, hmin⟩ := exists_min hc (isClosed_epigraph hl) ⟨(x₀, r₀), hr₀.le⟩ hα x
    (b := ⟪u, x⟫ - α * ‖u‖ ^ 2 / 2 - c) fun p hp => by
      have h1 : ((⟪u, p.1⟫ - c : ℝ) : EReal) ≤ (p.2 : EReal) := (hu p.1).trans hp
      rw [EReal.coe_le_coe_iff] at h1
      linarith [quad_lower u x p.1 hα]
  have hyr' : φ y ≤ r := hyr
  obtain ⟨s, hs⟩ := hfin y (ne_top_of_le_ne_top (EReal.coe_ne_top r) hyr')
  have hsr : s = r := by
    refine le_antisymm (by rw [hs, EReal.coe_le_coe_iff] at hyr'; exact hyr') ?_
    have := hmin (y, s) (show φ y ≤ s from hs.le)
    simpa using this
  subst hsr
  have hsub : ∀ z : H, ∀ t : ℝ, φ z ≤ t → s + ⟪(1 / α) • (x - y), z - y⟫ ≤ t := by
    intro z t hzt
    -- compare with the points of the segment from `(y, s)` to `(z, t)`
    have h1 : ∀ θ ∈ Ioc (0 : ℝ) 1, 0 ≤ (⟪y - x, z - y⟫ / α + (t - s)) + θ * (‖z - y‖ ^ 2 / (2 * α)) := by
      intro θ hθ
      have h2 := hmin _ (hc hyr (show (z, t) ∈ epigraph φ from hzt) (sub_nonneg.2 hθ.2) hθ.1.le (by ring))
      simp only [Prod.fst_add, Prod.smul_fst, Prod.snd_add, Prod.smul_snd, smul_eq_mul] at h2
      rw [show (1 - θ) • y + θ • z - x = (y - x) + θ • (z - y) by module, norm_add_sq_real, norm_smul, mul_pow,
        inner_smul_right, Real.norm_eq_abs, sq_abs] at h2
      have h3 : (‖y - x‖ ^ 2 + 2 * (θ * ⟪y - x, z - y⟫) + θ ^ 2 * ‖z - y‖ ^ 2) / (2 * α) + ((1 - θ) * s + θ * t) -
          (‖y - x‖ ^ 2 / (2 * α) + s) = θ * ((⟪y - x, z - y⟫ / α + (t - s)) + θ * (‖z - y‖ ^ 2 / (2 * α))) := by
        field_simp; ring
      exact nonneg_of_mul_nonneg_right (by rw [← h3]; linarith) hθ.1
    have h2 : 0 ≤ ⟪y - x, z - y⟫ / α + (t - s) := by
      have h3 : Tendsto (fun θ : ℝ => (⟪y - x, z - y⟫ / α + (t - s)) + θ * (‖z - y‖ ^ 2 / (2 * α))) (𝓝[>] 0)
          (𝓝 (⟪y - x, z - y⟫ / α + (t - s))) := by
        have : Continuous fun θ : ℝ => (⟪y - x, z - y⟫ / α + (t - s)) + θ * (‖z - y‖ ^ 2 / (2 * α)) := by fun_prop
        simpa using (this.tendsto 0).mono_left nhdsWithin_le_nhds
      refine ge_of_tendsto h3 ?_
      filter_upwards [Ioc_mem_nhdsGT (one_pos : (0 : ℝ) < 1)] with θ hθ using h1 θ hθ
    have h4 : ⟪(1 / α) • (x - y), z - y⟫ = -(⟪y - x, z - y⟫ / α) := by
      rw [real_inner_smul_left, ← neg_sub y x, inner_neg_left]; ring
    rw [h4]; linarith
  refine ⟨y, s, hs, ⟨s, hs, fun z => ?_⟩, le_antisymm ?_ (le_iInf fun z => ?_)⟩
  · by_cases hz : φ z = ⊤
    · rw [hz]; exact le_top
    · obtain ⟨t, ht⟩ := hfin z hz
      rw [ht, EReal.coe_le_coe_iff]; exact hsub z t ht.le
  · refine (iInf_le _ y).trans ?_
    rw [hs, EReal.coe_add]
  · by_cases hz : φ z = ⊤
    · rw [hz, EReal.add_top_of_ne_bot (EReal.coe_ne_bot _)]; exact le_top
    · obtain ⟨t, ht⟩ := hfin z hz
      rw [ht, ← EReal.coe_add, EReal.coe_le_coe_iff]
      exact hmin (z, t) ht.le

/-- Q6911202, **Moreau's theorem**: let `φ : H → ℝ ∪ {+∞}` be a proper convex lower semicontinuous function on a real
Hilbert space and let `∂φ` be its subdifferential. For `α > 0` there is a unique resolvent map `J = (I + α ∂φ)⁻¹`,
everywhere defined; let `A = (x - J x) / α` be the Yosida approximation of `∂φ`. Then the Moreau envelope
`φ_α(x) = inf_y (‖y - x‖² / (2α) + φ(y))` is finite, `φ_α(x) = (α / 2) ‖A x‖² + φ(J x)`, and `φ_α` is convex and Fréchet
differentiable with gradient `A`. -/
theorem moreau [CompleteSpace H] {φ : H → EReal} (hp : IsProper φ) (hc : Convex ℝ (epigraph φ))
    (hl : LowerSemicontinuous φ) {α : ℝ} (hα : 0 < α) :
    ∃! J : H → H, (∀ x y, (1 / α) • (x - y) ∈ subdifferential φ y ↔ y = J x) ∧
      (∀ x, envelope φ α x = ((α / 2 * ‖(1 / α) • (x - J x)‖ ^ 2 : ℝ) : EReal) + φ (J x)) ∧
      ∃ e : H → ℝ, (∀ x, envelope φ α x = e x) ∧ ConvexOn ℝ univ e ∧
        ∀ x, HasGradientAt e ((1 / α) • (x - J x)) x := by
  choose J r hJ hJs hJe using exists_prox hp hc hl hα
  have hmono : ∀ x z y w, (1 / α) • (x - y) ∈ subdifferential φ y → (1 / α) • (z - w) ∈ subdifferential φ w →
      ‖y - w‖ ^ 2 ≤ ⟪x - z, y - w⟫ := by
    intro x z y w h1 h2
    have h3 := subdifferential_mono h1 h2
    rw [← smul_sub, real_inner_smul_left, show x - y - (z - w) = (x - z) - (y - w) by abel, inner_sub_left,
      real_inner_self_eq_norm_sq] at h3
    have h4 := nonneg_of_mul_nonneg_right h3 (by positivity : 0 < 1 / α)
    linarith
  have huniq : ∀ x y, (1 / α) • (x - y) ∈ subdifferential φ y ↔ y = J x := by
    refine fun x y => ⟨fun h => ?_, fun h => h ▸ hJs x⟩
    have h1 := hmono x x y (J x) h (hJs x)
    rw [sub_self, inner_zero_left] at h1
    exact sub_eq_zero.1 (norm_eq_zero.1 (pow_eq_zero_iff two_ne_zero |>.1 (le_antisymm h1 (by positivity))))
  refine ⟨J, ⟨huniq, fun x => ?_, fun x => ‖J x - x‖ ^ 2 / (2 * α) + r x, hJe, ?_⟩, fun J' h => ?_⟩
  · rw [hJe, hJ, ← EReal.coe_add, norm_smul, mul_pow, norm_sub_rev x, Real.norm_eq_abs, sq_abs]
    congr 2; field_simp
  · set e : H → ℝ := fun x => ‖J x - x‖ ^ 2 / (2 * α) + r x with he
    set A : H → H := fun x => (1 / α) • (x - J x) with hA
    have hup : ∀ x z, e z ≤ e x + ⟪A x, z - x⟫ + ‖z - x‖ ^ 2 / (2 * α) := by
      intro x z
      have h1 : envelope φ α z ≤ ((‖J x - z‖ ^ 2 / (2 * α) + r x : ℝ) : EReal) := by
        refine (iInf_le _ (J x)).trans ?_
        rw [hJ, EReal.coe_add]
      rw [hJe, EReal.coe_le_coe_iff] at h1
      refine h1.trans (le_of_eq ?_)
      simp only [he, hA]
      rw [show J x - z = (J x - x) - (z - x) by abel, norm_sub_sq_real, real_inner_smul_left, ← neg_sub (J x) x,
        inner_neg_left]
      field_simp; ring
    have hJl : ∀ x z, ‖J x - J z‖ ≤ ‖x - z‖ := by
      intro x z
      have h1 := (hmono x z (J x) (J z) (hJs x) (hJs z)).trans (real_inner_le_norm _ _)
      by_contra h
      push Not at h
      nlinarith [norm_nonneg (x - z)]
    have hAm : ∀ x z, 0 ≤ ⟪A x - A z, x - z⟫ := by
      intro x z
      have h1 : A x - A z = (1 / α) • ((x - z) - (J x - J z)) := by simp only [hA]; rw [← smul_sub]; congr 1; abel
      rw [h1, real_inner_smul_left, inner_sub_left, real_inner_self_eq_norm_sq]
      have h2 := real_inner_le_norm (J x - J z) (x - z)
      have h3 := mul_le_mul_of_nonneg_right (hJl x z) (norm_nonneg (x - z))
      refine mul_nonneg (by positivity) ?_
      nlinarith
    have hlow : ∀ x z, e x + ⟪A x, z - x⟫ - ‖z - x‖ ^ 2 / (2 * α) ≤ e z := by
      intro x z
      have h1 := hup z x
      have h2 := hAm z x
      rw [inner_sub_left] at h2
      rw [norm_sub_rev x z, ← neg_sub z x, inner_neg_right] at h1
      linarith
    have hgrad : ∀ x, HasGradientAt e (A x) x := by
      intro x
      rw [hasGradientAt_iff_isLittleO]
      have h1 : (fun z => e z - e x - ⟪A x, z - x⟫) =O[𝓝 x] fun z => ‖z - x‖ ^ 2 := by
        refine Asymptotics.IsBigO.of_bound (1 / (2 * α)) (Eventually.of_forall fun z => ?_)
        rw [Real.norm_eq_abs, Real.norm_of_nonneg (by positivity), abs_le]
        have h2 := hup x z
        have h3 := hlow x z
        have h4 : 1 / (2 * α) * ‖z - x‖ ^ 2 = ‖z - x‖ ^ 2 / (2 * α) := by ring
        rw [h4]; constructor <;> linarith
      refine h1.trans_isLittleO ?_
      have h2 : Tendsto (fun z => z - x) (𝓝 x) (𝓝 0) := by
        have : Continuous fun z : H => z - x := by fun_prop
        simpa using this.tendsto x
      exact (Asymptotics.isLittleO_norm_pow_id one_lt_two).comp_tendsto h2
    refine ⟨?_, hgrad⟩
    refine ((Kachurovskii.kachurovskii convex_univ (f := e) (f' := fun x => InnerProductSpace.toDual ℝ H (A x))
      fun x _ => (hgrad x).hasFDerivAt.hasFDerivWithinAt).out 1 3).2 fun x _ y _ => ?_
    change 0 ≤ (InnerProductSpace.toDual ℝ H (A x)) (x - y) - (InnerProductSpace.toDual ℝ H (A y)) (x - y)
    rw [InnerProductSpace.toDual_apply_apply, InnerProductSpace.toDual_apply_apply, ← inner_sub_left]
    exact hAm x y
  · funext x
    exact (huniq x _).1 ((h.1 x _).2 rfl)

/-- **Moreau's theorem, convergence**: the Moreau envelopes `φ_α` increase to `φ` pointwise as `α` decreases to `0`. -/
theorem envelope_tendsto [CompleteSpace H] {φ : H → EReal} (hp : IsProper φ) (hc : Convex ℝ (epigraph φ))
    (hl : LowerSemicontinuous φ) (x : H) :
    (∀ α β, 0 < α → α ≤ β → envelope φ β x ≤ envelope φ α x) ∧ (∀ α, envelope φ α x ≤ φ x) ∧
      Tendsto (fun α => envelope φ α x) (𝓝[>] 0) (𝓝 (φ x)) := by
  have hle : ∀ α, envelope φ α x ≤ φ x := fun α => (iInf_le _ x).trans (by simp)
  refine ⟨fun α β hα hαβ => iInf_mono fun y => ?_, hle, ?_⟩
  · gcongr
  refine tendsto_order.2 ⟨fun a ha => ?_, fun a ha => Eventually.of_forall fun α => (hle α).trans_lt ha⟩
  obtain ⟨b, hab, hb⟩ := EReal.lt_iff_exists_real_btwn.1 ha
  obtain ⟨u, c, hu⟩ := exists_minorant hp hc hl
  obtain ⟨δ, hδ, hball⟩ := Metric.eventually_nhds_iff.1 (hl x _ hb)
  set K : ℝ := ‖u‖ + (|b| + |⟪u, x⟫ - c|) / δ with hK
  have hK0 : 0 ≤ K := by positivity
  have hev : ∀ᶠ α : ℝ in 𝓝[>] 0, 0 < α ∧ 2 * α * K ≤ δ := by
    have h1 : Tendsto (fun α : ℝ => 2 * α * K) (𝓝[>] 0) (𝓝 0) := by
      have : Continuous fun α : ℝ => 2 * α * K := by fun_prop
      simpa using (this.tendsto 0).mono_left nhdsWithin_le_nhds
    filter_upwards [self_mem_nhdsWithin, h1.eventually (gt_mem_nhds hδ)] with α h2 h3 using ⟨h2, h3.le⟩
  filter_upwards [hev] with α ⟨hα, hαK⟩
  refine hab.trans_le (le_iInf fun y => ?_)
  by_cases hy : dist y x < δ
  · refine (hball hy).le.trans ?_
    have h0 : (0 : EReal) ≤ ((‖y - x‖ ^ 2 / (2 * α) : ℝ) : EReal) := by
      rw [← EReal.coe_zero, EReal.coe_le_coe_iff]; positivity
    simpa using add_le_add_left h0 (φ y)
  · rw [not_lt, dist_eq_norm] at hy
    refine le_trans ?_ (add_le_add_right (hu y) _)
    rw [← EReal.coe_add, EReal.coe_le_coe_iff]
    have h1 : K * ‖y - x‖ ≤ ‖y - x‖ ^ 2 / (2 * α) := by
      rw [le_div_iff₀ (by positivity)]
      have := mul_le_mul_of_nonneg_right (hαK.trans hy) (norm_nonneg (y - x))
      nlinarith
    have h2 : |b| + |⟪u, x⟫ - c| ≤ (|b| + |⟪u, x⟫ - c|) / δ * ‖y - x‖ := by
      rw [div_mul_eq_mul_div, le_div_iff₀ hδ]; gcongr
    have h3 : -(‖u‖ * ‖y - x‖) ≤ ⟪u, y - x⟫ := (abs_le.1 (abs_real_inner_le_norm u (y - x))).1
    rw [inner_sub_right] at h3
    have h4 := le_abs_self b
    have h5 := neg_abs_le (⟪u, x⟫ - c)
    rw [hK, add_mul] at h1
    linarith

end Thousand.Moreau
