import Mathlib.Topology.EMetricSpace.BoundedVariation
import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.Analysis.Convex.Topology
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic
import Mathlib.Analysis.SpecialFunctions.Complex.Arg
import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic

/-! # Barbier's theorem -/

namespace Thousand.Barbier

open Finset MeasureTheory

/-- The coordinate of the point `z` in the direction `θ`. -/
noncomputable def co (θ : ℝ) (z : ℂ) : ℝ := z.re * Real.cos θ + z.im * Real.sin θ

/-- The width of `K` in the direction `θ`: the distance of the two supporting lines that are orthogonal to this direction. -/
noncomputable def width (K : Set ℂ) (θ : ℝ) : ℝ := sSup (co θ '' K) - sInf (co θ '' K)

theorem co_sub (θ : ℝ) (z w : ℂ) : co θ (z - w) = co θ z - co θ w := by simp only [co, Complex.sub_re, Complex.sub_im]; ring

theorem co_continuous (θ : ℝ) : Continuous (co θ) := by unfold co; fun_prop

theorem co_eq (θ : ℝ) (z : ℂ) : co θ z = ‖z‖ * Real.cos (θ - z.arg) := by
  have h1 := Complex.norm_mul_cos_arg z; have h2 := Complex.norm_mul_sin_arg z
  rw [co, ← h1, ← h2, Real.cos_sub]; simp only [Complex.norm_mul_cos_arg, Complex.norm_mul_sin_arg]; rw [← h1, ← h2]; ring

theorem abs_co_le (θ : ℝ) (z : ℂ) : |co θ z| ≤ ‖z‖ := by
  rw [co_eq, abs_mul, abs_norm]; exact mul_le_of_le_one_right (norm_nonneg _) (Real.abs_cos_le_one _)

theorem integral_abs_cos : ∫ θ in (0 : ℝ)..(2 * Real.pi), |Real.cos θ| = 4 := by
  have hp : Function.Periodic (fun θ => |Real.cos θ|) Real.pi := fun θ => by simp only []; rw [Real.cos_add_pi, abs_neg]
  have hi : ∀ a b, IntervalIntegrable (fun θ => |Real.cos θ|) volume a b := fun a b => (Real.continuous_cos.abs).intervalIntegrable _ _
  have h1 : ∀ a, ∫ θ in a..(a + Real.pi), |Real.cos θ| = 2 := by
    intro a
    rw [hp.intervalIntegral_add_eq a (-(Real.pi / 2)), show -(Real.pi / 2) + Real.pi = Real.pi / 2 by ring]
    have : ∫ θ in (-(Real.pi / 2))..(Real.pi / 2), |Real.cos θ| = ∫ θ in (-(Real.pi / 2))..(Real.pi / 2), Real.cos θ := by
      refine intervalIntegral.integral_congr fun θ hθ => ?_
      rw [Set.uIcc_of_le (by linarith [Real.pi_pos])] at hθ
      exact abs_of_nonneg (Real.cos_nonneg_of_mem_Icc hθ)
    rw [this, integral_cos]; simp; norm_num
  have h2 := h1 0; have h3 := h1 Real.pi
  rw [zero_add] at h2
  rw [show 2 * Real.pi = Real.pi + Real.pi by ring, ← intervalIntegral.integral_add_adjacent_intervals (hi 0 Real.pi) (hi _ _), h2, h3]; norm_num

/-- The mean value of the lengths of the projections of a segment determines the length of the segment (Cauchy). -/
theorem integral_abs_co (z : ℂ) : ∫ θ in (0 : ℝ)..(2 * Real.pi), |co θ z| = 4 * ‖z‖ := by
  simp_rw [co_eq, abs_mul, abs_norm]
  rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_comp_sub_right (fun θ => |Real.cos θ|) z.arg]
  have hp : Function.Periodic (fun θ => |Real.cos θ|) (2 * Real.pi) := fun θ => by simp only []; rw [Real.cos_add_two_pi]
  rw [show 2 * Real.pi - z.arg = (0 - z.arg) + 2 * Real.pi by ring, hp.intervalIntegral_add_eq (0 - z.arg) 0, zero_add, integral_abs_cos]; ring

/-- A closed polygon goes at least twice through the distance of two of its values. -/
theorem closed_sum {y : ℕ → ℝ} {N : ℕ} (hy : y N = y 0) {i j : ℕ} (hi : i ≤ N) (hj : j ≤ N) : 2 * (y i - y j) ≤ ∑ k ∈ range N, |y (k + 1) - y k| := by
  have key : ∀ i j, i ≤ j → j ≤ N → 2 * |y i - y j| ≤ ∑ k ∈ range N, |y (k + 1) - y k| := by
    intro i j hij hj
    have tri : ∀ a b, a ≤ b → |y b - y a| ≤ ∑ k ∈ Ico a b, |y (k + 1) - y k| := by
      intro a b hab
      rw [← sum_Ico_sub y hab]; exact abs_sum_le_sum_abs _ _
    have h1 := tri 0 i (Nat.zero_le _); have h2 := tri i j hij; have h3 := tri j N hj
    have h4 := sum_Ico_consecutive (fun k => |y (k + 1) - y k|) (Nat.zero_le i) hij
    have h5 := sum_Ico_consecutive (fun k => |y (k + 1) - y k|) (Nat.zero_le j) hj
    rw [range_eq_Ico]
    rw [hy] at h3
    have h6 : |y i - y j| ≤ |y i - y 0| + |y 0 - y j| := abs_sub_le _ _ _
    rw [abs_sub_comm (y j) (y i)] at h2
    linarith
  rcases le_total i j with h | h
  · have := key i j h hj; linarith [le_abs_self (y i - y j)]
  · have := key j i h hi; rw [abs_sub_comm] at this; linarith [le_abs_self (y i - y j)]

/-- A line that goes strictly between two parallel supporting lines meets the boundary of a convex body in at most two points. -/
theorem level_le_two {K : Set ℂ} (hc : Convex ℝ K) (hint : (interior K).Nonempty) {θ c : ℝ} {a b : ℂ} (ha : a ∈ K) (hb : b ∈ K) (hac : co θ a < c) (hcb : c < co θ b) {T : Finset ℂ}
    (hT : ∀ z ∈ T, z ∈ frontier K ∧ co θ z = c) (hK : IsClosed K) : T.card ≤ 2 := by
  by_contra hcon
  push Not at hcon
  -- the coordinate along the line
  let s : ℂ → ℝ := fun z => -z.re * Real.sin θ + z.im * Real.cos θ
  have hrec : ∀ z, co θ z = c → z = ⟨c * Real.cos θ - s z * Real.sin θ, c * Real.sin θ + s z * Real.cos θ⟩ := by
    intro z hz
    have h := Real.cos_sq_add_sin_sq θ
    apply Complex.ext <;> simp only [s, ← hz, co]
    · linear_combination (-z.re) * h
    · linear_combination (-z.im) * h
  have hinj : Set.InjOn s T := fun z hz w hw h => by rw [hrec z (hT z hz).2, hrec w (hT w hw).2, h]
  obtain ⟨p, hp, q, hq, r, hr, hpq, hqr⟩ : ∃ p ∈ T, ∃ q ∈ T, ∃ r ∈ T, s p < s q ∧ s q < s r := by
    have h3 : 3 ≤ (T.image s).card := by rw [card_image_of_injOn hinj]; exact hcon
    let g := (T.image s).orderEmbOfCardLe h3
    have hg : ∀ i, ∃ z ∈ T, s z = g i := fun i => mem_image.1 (orderEmbOfCardLe_mem _ h3 i)
    obtain ⟨p, hp, hp'⟩ := hg 0; obtain ⟨q, hq, hq'⟩ := hg 1; obtain ⟨r, hr, hr'⟩ := hg 2
    exact ⟨p, hp, q, hq, r, hr, by rw [hp', hq']; exact g.strictMono (by decide), by rw [hq', hr']; exact g.strictMono (by decide)⟩
  have hqi : q ∉ interior K := (hT q hq).1.2
  obtain ⟨g, hg⟩ := geometric_hahn_banach_open_point hc.interior isOpen_interior hqi
  have hgK : ∀ z ∈ K, g z ≤ g q := by
    intro z hz
    have : z ∈ closure (interior K) := by rw [hc.closure_interior_eq_closure_of_nonempty_interior hint]; exact subset_closure hz
    exact closure_minimal (fun z hz => (hg z hz).le) (isClosed_le g.continuous continuous_const) this
  have hfK : ∀ z ∈ T, z ∈ K := fun z hz => hK.frontier_subset (hT z hz).1
  -- `g` in coordinates
  have hgc : ∀ z : ℂ, g z = z.re * g 1 + z.im * g Complex.I := by
    intro z
    conv_lhs => rw [show z = z.re • (1 : ℂ) + z.im • Complex.I by apply Complex.ext <;> simp]
    rw [map_add, map_smul, map_smul]; rfl
  let A := g 1 * Real.cos θ + g Complex.I * Real.sin θ
  let B := -g 1 * Real.sin θ + g Complex.I * Real.cos θ
  have hgz : ∀ z, g z = co θ z * A + s z * B := by
    intro z
    rw [hgc]; simp only [co, s, A, B]
    linear_combination (-(z.re * g 1 + z.im * g Complex.I)) * Real.cos_sq_add_sin_sq θ
  have h1 := hgK p (hfK p hp); have h2 := hgK r (hfK r hr)
  rw [hgz, hgz q, (hT p hp).2, (hT q hq).2] at h1
  rw [hgz, hgz q, (hT r hr).2, (hT q hq).2] at h2
  have hB : B = 0 := by
    rcases lt_trichotomy B 0 with h | h | h
    · nlinarith
    · exact h
    · nlinarith
  have h3 := hgK a ha; have h4 := hgK b hb
  rw [hgz, hgz q, (hT q hq).2, hB] at h3 h4
  have hA : A = 0 := by
    rcases lt_trichotomy A 0 with h | h | h
    · nlinarith
    · exact h
    · nlinarith
  obtain ⟨z, hz⟩ := hint
  have := hg z hz
  rw [hgz, hgz q, hA, hB] at this; simp at this

/-- An extreme value of a coordinate on `K` is attained on the boundary. -/
theorem exists_extreme {K : Set ℂ} (hK : IsCompact K) (hne : K.Nonempty) (θ : ℝ) :
    ∃ x ∈ frontier K, ∃ y ∈ frontier K, co θ x = sSup (co θ '' K) ∧ co θ y = sInf (co θ '' K) := by
  have hi := hK.image (co_continuous θ)
  have move : ∀ x ∈ interior K, ∀ σ : ℝ, σ ≠ 0 → ∃ z ∈ K, 0 < (co θ z - co θ x) * σ := by
    intro x hx σ hσ
    have hcont : ContinuousAt (fun t : ℝ => x + (⟨t * σ * Real.cos θ, t * σ * Real.sin θ⟩ : ℂ)) 0 := by
      have : Continuous (fun t : ℝ => x + (⟨t * σ * Real.cos θ, t * σ * Real.sin θ⟩ : ℂ)) := by
        refine continuous_const.add ?_
        have e : (fun t : ℝ => (⟨t * σ * Real.cos θ, t * σ * Real.sin θ⟩ : ℂ)) = fun t : ℝ => ((t * σ * Real.cos θ : ℝ) : ℂ) + ((t * σ * Real.sin θ : ℝ) : ℂ) * Complex.I := by
          funext t; exact Complex.mk_eq_add_mul_I _ _
        rw [e]; fun_prop
      exact this.continuousAt
    have h0 : x + (⟨(0 : ℝ) * σ * Real.cos θ, 0 * σ * Real.sin θ⟩ : ℂ) = x := by simp [Complex.ext_iff]
    have hev : ∀ᶠ t : ℝ in nhds 0, x + (⟨t * σ * Real.cos θ, t * σ * Real.sin θ⟩ : ℂ) ∈ K :=
      hcont.eventually (show ∀ᶠ y in nhds (x + (⟨(0 : ℝ) * σ * Real.cos θ, 0 * σ * Real.sin θ⟩ : ℂ)), y ∈ K by rw [h0]; exact mem_interior_iff_mem_nhds.1 hx)
    obtain ⟨ε, hε, h⟩ := Metric.eventually_nhds_iff.1 hev
    refine ⟨_, h (y := ε / 2) (by rw [Real.dist_eq, sub_zero, abs_of_pos (by positivity)]; linarith), ?_⟩
    have : co θ (x + (⟨ε / 2 * σ * Real.cos θ, ε / 2 * σ * Real.sin θ⟩ : ℂ)) - co θ x = ε / 2 * σ := by
      simp only [co, Complex.add_re, Complex.add_im]; linear_combination (ε / 2 * σ) * Real.cos_sq_add_sin_sq θ
    rw [this]
    have := mul_self_pos.2 hσ
    nlinarith
  obtain ⟨x, hx, hx'⟩ := hi.sSup_mem (hne.image _)
  obtain ⟨y, hy, hy'⟩ := hi.sInf_mem (hne.image _)
  have hfr : ∀ z ∈ K, z ∉ interior K → z ∈ frontier K := fun z hz h => ⟨subset_closure hz, h⟩
  refine ⟨x, hfr x hx fun h => ?_, y, hfr y hy fun h => ?_, hx', hy'⟩
  · obtain ⟨z, hz, h1⟩ := move x h 1 one_ne_zero
    have := le_csSup hi.bddAbove ⟨z, hz, rfl⟩; linarith
  · obtain ⟨z, hz, h1⟩ := move y h (-1) (by norm_num)
    have := csInf_le hi.bddBelow ⟨z, hz, rfl⟩; linarith

/-- On every polygon inscribed to the boundary curve, a coordinate has at most the variation `2` times the width. -/
theorem variation_co {K : Set ℂ} (hK : IsCompact K) (hc : Convex ℝ K) (hint : (interior K).Nonempty) {γ : ℝ → ℂ} (hγ : ContinuousOn γ (Set.Icc 0 1)) (hinj : Set.InjOn γ (Set.Ico 0 1))
    (him : γ '' Set.Icc 0 1 = frontier K) (θ : ℝ) (n : ℕ) {t : ℕ → ℝ} (ht : Monotone t) (ht' : ∀ i, t i ∈ Set.Icc (0 : ℝ) 1) :
    ∑ i ∈ range n, |co θ (γ (t (i + 1))) - co θ (γ (t i))| ≤ 2 * width K θ := by
  classical
  have hne : K.Nonempty := hint.mono interior_subset
  have hi := hK.image (co_continuous θ)
  set m := sInf (co θ '' K) with hm
  set M := sSup (co θ '' K) with hM
  have hmM : m ≤ M := csInf_le_csSup (hne.image _) hi.bddBelow hi.bddAbove
  have hγK : ∀ s ∈ Set.Icc (0 : ℝ) 1, γ s ∈ K := fun s hs => hK.isClosed.frontier_subset (him ▸ Set.mem_image_of_mem _ hs)
  have hb : ∀ s ∈ Set.Icc (0 : ℝ) 1, co θ (γ s) ∈ Set.Icc m M := fun s hs => ⟨csInf_le hi.bddBelow ⟨_, hγK s hs, rfl⟩, le_csSup hi.bddAbove ⟨_, hγK s hs, rfl⟩⟩
  let y : ℕ → ℝ := fun i => co θ (γ (t i))
  have hy : ∀ i, y i ∈ Set.Icc m M := fun i => hb _ (ht' i)
  let J : ℕ → Set ℝ := fun i => Set.Ioo (min (y i) (y (i + 1))) (max (y i) (y (i + 1)))
  have hJ : ∀ i, J i ⊆ Set.Ioo m M := fun i => Set.Ioo_subset_Ioo (le_min (hy i).1 (hy _).1) (max_le (hy i).2 (hy _).2)
  have hint1 : ∀ i, ∫ c in Set.Ioo m M, (J i).indicator (fun _ => (1 : ℝ)) c = |y (i + 1) - y i| := by
    intro i
    rw [setIntegral_indicator measurableSet_Ioo, Set.inter_eq_right.2 (hJ i), setIntegral_const, smul_eq_mul, mul_one, Real.volume_real_Ioo_of_le min_le_max, max_sub_min_eq_abs]
  have count : ∀ c ∈ Set.Ioo m M, ∑ i ∈ range n, (J i).indicator (fun _ => (1 : ℝ)) c ≤ 2 := by
    intro c hcc
    have e : ∑ i ∈ range n, (J i).indicator (fun _ => (1 : ℝ)) c = ((range n).filter fun i => c ∈ J i).card := by
      rw [card_filter]; push_cast; exact sum_congr rfl fun i _ => by rw [Set.indicator_apply]
    rw [e]
    have hcross : ∀ i, c ∈ J i → ∃ s ∈ Set.Ioo (t i) (t (i + 1)), co θ (γ s) = c := by
      intro i hci
      have hle : t i ≤ t (i + 1) := ht i.le_succ
      have hcont : ContinuousOn (fun s => co θ (γ s)) (Set.Icc (t i) (t (i + 1))) :=
        (co_continuous θ).comp_continuousOn (hγ.mono (Set.Icc_subset_Icc (ht' i).1 (ht' _).2))
      rcases le_total (y i) (y (i + 1)) with h | h
      · simp only [J, min_eq_left h, max_eq_right h] at hci
        exact intermediate_value_Ioo hle hcont hci
      · simp only [J, min_eq_right h, max_eq_left h] at hci
        exact intermediate_value_Ioo' hle hcont hci
    choose! s hs1 hs2 using hcross
    set I := (range n).filter fun i => c ∈ J i
    have hI : ∀ i ∈ I, c ∈ J i := fun i hi => (mem_filter.1 hi).2
    have hs01 : ∀ i ∈ I, s i ∈ Set.Ico (0 : ℝ) 1 := fun i hi => ⟨(ht' i).1.trans (hs1 i (hI i hi)).1.le, (hs1 i (hI i hi)).2.trans_le (ht' _).2⟩
    have hsm : ∀ i ∈ I, ∀ j ∈ I, i < j → s i < s j := fun i hi j hj hij => (hs1 i (hI i hi)).2.trans_le ((ht hij).trans (hs1 j (hI j hj)).1.le)
    have hinj' : Set.InjOn (fun i => γ (s i)) I := by
      intro i hi j hj h
      have h' := hinj (hs01 i hi) (hs01 j hj) h
      rcases lt_trichotomy i j with h1 | h1 | h1
      · exact absurd h' (hsm i hi j hj h1).ne
      · exact h1
      · exact absurd h' (hsm j hj i hi h1).ne'
    obtain ⟨a, ha, ha'⟩ := hi.sInf_mem (hne.image _)
    obtain ⟨b, hb, hb'⟩ := hi.sSup_mem (hne.image _)
    have := level_le_two hc hint ha hb (by rw [ha']; exact hcc.1) (by rw [hb']; exact hcc.2) (T := I.image fun i => γ (s i)) (fun z hz => by
      obtain ⟨i, hi, rfl⟩ := mem_image.1 hz
      exact ⟨him ▸ Set.mem_image_of_mem _ (Set.Ico_subset_Icc_self (hs01 i hi)), hs2 i (hI i hi)⟩) hK.isClosed
    rw [card_image_of_injOn hinj'] at this
    exact_mod_cast this
  have hint2 : ∀ i, IntegrableOn ((J i).indicator fun _ => (1 : ℝ)) (Set.Ioo m M) := fun i => (integrableOn_const (by simp)).indicator measurableSet_Ioo
  calc ∑ i ∈ range n, |co θ (γ (t (i + 1))) - co θ (γ (t i))| = ∑ i ∈ range n, ∫ c in Set.Ioo m M, (J i).indicator (fun _ => (1 : ℝ)) c := sum_congr rfl fun i _ => (hint1 i).symm
    _ = ∫ c in Set.Ioo m M, ∑ i ∈ range n, (J i).indicator (fun _ => (1 : ℝ)) c := (integral_finsetSum _ fun i _ => hint2 i).symm
    _ ≤ ∫ _c in Set.Ioo m M, (2 : ℝ) := setIntegral_mono_on (integrable_finsetSum _ fun i _ => hint2 i) (integrableOn_const (by simp)) measurableSet_Ioo count
    _ = 2 * width K θ := by rw [setIntegral_const, Real.volume_real_Ioo_of_le hmM, smul_eq_mul, width]; ring

/-- Q1188048, **Barbier's theorem**: let `K` be a convex body in the plane with the constant width `w`: the distance of two parallel supporting lines is `w` in every direction. Then the length of its boundary is `π w`, like for a circle with the diameter `w`. The boundary is given as a closed curve `γ` without double points,
and its length is the supremum of the lengths of inscribed polygons (the variation of `γ`). -/
theorem barbier {K : Set ℂ} (hK : IsCompact K) (hc : Convex ℝ K) (hint : (interior K).Nonempty) {w : ℝ} (hw : ∀ θ, width K θ = w) {γ : ℝ → ℂ} (hγ : ContinuousOn γ (Set.Icc 0 1))
    (hinj : Set.InjOn γ (Set.Ico 0 1)) (hclosed : γ 0 = γ 1) (him : γ '' Set.Icc 0 1 = frontier K) : eVariationOn γ (Set.Icc 0 1) = ENNReal.ofReal (Real.pi * w) := by
  have hne : K.Nonempty := hint.mono interior_subset
  have hpi := Real.pi_pos
  have hci : ∀ z : ℂ, IntervalIntegrable (fun θ => |co θ z|) volume 0 (2 * Real.pi) := fun z => (Continuous.abs (by unfold co; fun_prop)).intervalIntegrable _ _
  have len : ∀ (n : ℕ) (t : ℕ → ℝ), ∑ i ∈ range n, ‖γ (t (i + 1)) - γ (t i)‖ = (∫ θ in (0 : ℝ)..(2 * Real.pi), ∑ i ∈ range n, |co θ (γ (t (i + 1))) - co θ (γ (t i))|) / 4 := by
    intro n t
    simp_rw [← co_sub]
    rw [intervalIntegral.integral_finsetSum fun i _ => hci _]
    simp_rw [integral_abs_co]; rw [← mul_sum]; ring
  have hci2 : ∀ (n : ℕ) (t : ℕ → ℝ), IntervalIntegrable (fun θ => ∑ i ∈ range n, |co θ (γ (t (i + 1))) - co θ (γ (t i))|) volume 0 (2 * Real.pi) := by
    intro n t; refine Continuous.intervalIntegrable ?_ _ _; unfold co; fun_prop
  have ed : ∀ (n : ℕ) (t : ℕ → ℝ), ∑ i ∈ range n, edist (γ (t (i + 1))) (γ (t i)) = ENNReal.ofReal (∑ i ∈ range n, ‖γ (t (i + 1)) - γ (t i)‖) := by
    intro n t
    rw [ENNReal.ofReal_sum_of_nonneg fun _ _ => norm_nonneg _]
    exact sum_congr rfl fun i _ => by rw [edist_dist, dist_eq_norm]
  refine le_antisymm (iSup_le ?_) ?_
  · rintro ⟨n, t, ht, ht'⟩
    simp only []
    rw [ed]
    refine ENNReal.ofReal_le_ofReal ?_
    rw [len]
    have := intervalIntegral.integral_mono_on (by positivity) (hci2 n t) (intervalIntegrable_const (c := 2 * w)) fun θ _ => by
      have := variation_co hK hc hint hγ hinj him θ n ht ht'; rwa [hw] at this
    rw [intervalIntegral.integral_const, smul_eq_mul] at this
    linarith
  · refine ENNReal.le_of_forall_pos_le_add fun ε hε _ => ?_
    have hε' : (0 : ℝ) < ε := by exact_mod_cast hε
    obtain ⟨δ, hδ, hu⟩ := Metric.uniformContinuousOn_iff.1 (isCompact_Icc.uniformContinuousOn_of_continuous hγ) (ε / 8) (by positivity)
    obtain ⟨N, hN⟩ := exists_nat_one_div_lt hδ
    let t : ℕ → ℝ := fun i => min (i / (N + 1 : ℕ)) 1
    have hN1 : (0 : ℝ) < (N + 1 : ℕ) := by positivity
    have ht : Monotone t := fun i j h => min_le_min_right _ (by have : (i : ℝ) ≤ j := by exact_mod_cast h
                                                                gcongr)
    have ht' : ∀ i, t i ∈ Set.Icc (0 : ℝ) 1 := fun i => ⟨le_min (by positivity) zero_le_one, min_le_right _ _⟩
    have near : ∀ x ∈ frontier K, ∃ i ≤ N + 1, ‖x - γ (t i)‖ ≤ ε / 8 := by
      intro x hx
      obtain ⟨s, hs, rfl⟩ := him ▸ hx
      have h1 : ⌊s * (N + 1 : ℕ)⌋₊ ≤ N + 1 := Nat.floor_le_of_le (mul_le_of_le_one_left hN1.le hs.2)
      refine ⟨⌊s * (N + 1 : ℕ)⌋₊, h1, ?_⟩
      have h2 := Nat.floor_le (show 0 ≤ s * (N + 1 : ℕ) from mul_nonneg hs.1 hN1.le)
      have h3 := Nat.lt_floor_add_one (s * (N + 1 : ℕ))
      have h4 : t ⌊s * (N + 1 : ℕ)⌋₊ = (⌊s * (N + 1 : ℕ)⌋₊ : ℝ) / (N + 1 : ℕ) := min_eq_left ((div_le_one hN1).2 (by exact_mod_cast h1))
      have h5 := hu s hs _ (ht' ⌊s * (N + 1 : ℕ)⌋₊) (by
        rw [h4, Real.dist_eq, abs_lt]
        have e : s - (⌊s * (N + 1 : ℕ)⌋₊ : ℝ) / (N + 1 : ℕ) = (s * (N + 1 : ℕ) - ⌊s * (N + 1 : ℕ)⌋₊) / (N + 1 : ℕ) := by field_simp
        rw [e]
        have h6 : (s * (N + 1 : ℕ) - ⌊s * (N + 1 : ℕ)⌋₊) / (N + 1 : ℕ) < 1 / (N + 1 : ℕ) := by gcongr; linarith
        push_cast at h6 hN ⊢
        have h7 : 0 ≤ (s * (N + 1) - (⌊s * (N + 1)⌋₊ : ℝ)) / (N + 1) := div_nonneg (by push_cast at h2; linarith) (by positivity)
        constructor <;> linarith)
      rw [dist_eq_norm] at h5; exact h5.le
    have low : ∀ θ, 2 * w - ε / 2 ≤ ∑ i ∈ range (N + 1), |co θ (γ (t (i + 1))) - co θ (γ (t i))| := by
      intro θ
      obtain ⟨x, hx, y, hy, hx', hy'⟩ := exists_extreme hK hne θ
      obtain ⟨i, hi, hxi⟩ := near x hx; obtain ⟨j, hj, hyj⟩ := near y hy
      have hend : co θ (γ (t (N + 1))) = co θ (γ (t 0)) := by
        have e1 : t (N + 1) = 1 := by simp only [t]; rw [div_self hN1.ne', min_self]
        have e0 : t 0 = 0 := by simp [t]
        rw [e1, e0, hclosed]
      have h1 := closed_sum (y := fun i => co θ (γ (t i))) hend hi hj
      have h2 := abs_le.1 ((abs_co_le θ _).trans hxi); have h3 := abs_le.1 ((abs_co_le θ _).trans hyj)
      rw [co_sub] at h2 h3
      have h4 := hw θ
      rw [width, ← hx', ← hy'] at h4
      beta_reduce at h1
      linarith [h2.1, h2.2, h3.1, h3.2]
    have hlow := intervalIntegral.integral_mono_on (by positivity) (intervalIntegrable_const (c := 2 * w - ε / 2)) (hci2 (N + 1) t) fun θ _ => low θ
    rw [intervalIntegral.integral_const, smul_eq_mul] at hlow
    have hsum := eVariationOn.sum_le (f := γ) (s := Set.Icc 0 1) (n := N + 1) ht ht'
    rw [ed, len] at hsum
    have h5 : Real.pi * w ≤ (∫ θ in (0 : ℝ)..(2 * Real.pi), ∑ i ∈ range (N + 1), |co θ (γ (t (i + 1))) - co θ (γ (t i))|) / 4 + ε := by
      have : Real.pi ≤ 4 := Real.pi_le_four
      nlinarith
    refine (ENNReal.ofReal_le_ofReal h5).trans (ENNReal.ofReal_add_le.trans ?_)
    rw [ENNReal.ofReal_coe_nnreal]
    gcongr

end Thousand.Barbier
