import Mathlib.Probability.Distributions.Poisson.Basic
import Mathlib.Probability.Independence.Process.Basic
import Mathlib.Probability.Independence.Process.HasIndepIncrements.Basic
import Mathlib.Probability.Independence.InfinitePi
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Analysis.Normed.Group.Tannery

/-!
# Burke's theorem

In a stationary M/M/1 queue with arrival rate `l` the departures form a Poisson process with rate `l`, and the number of customers at time `t` is
independent of the departures before `t`.

The queue length is a Markov process with the birth rate `l` and the death rate `m`, and the departures are its downward jumps. The proof looks at the
queue at the times `s + j h`. The weight `z ^ (number of downward steps)` turns the transition matrix into a matrix `K` for which the stationary
distribution `π` is, up to an error `o(h)`, a left eigenvector with eigenvalue `exp (l h (z - 1))`.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Filter Topology Set
open scoped ENNReal NNReal

namespace Thousand.Burke

/-! ### Paths -/

/-- `u` is a departure time of the path `f`: the value at `u` is smaller than the limit from the left. -/
def IsDeparture (f : ℝ≥0 → ℕ) (u : ℝ≥0) : Prop := ∃ m, f u < m ∧ Tendsto f (𝓝[<] u) (𝓝 m)

/-- The number of departures in `(a, b]`. -/
noncomputable def dep (f : ℝ≥0 → ℕ) (a b : ℝ≥0) : ℕ := {u ∈ Ioc a b | IsDeparture f u}.ncard

/-- The path `f` is right-continuous and has limits from the left. -/
structure IsCadlag (f : ℝ≥0 → ℕ) : Prop where
  right : ∀ u, ContinuousWithinAt f (Ioi u) u
  left : ∀ u, ∃ m, Tendsto f (𝓝[<] u) (𝓝 m)

theorem not_isDeparture {f : ℝ≥0 → ℕ} {a v : ℝ≥0} {k : ℕ} (hav : a < v) (h : ∀ w ∈ Ioc a v, f w = k) : ¬IsDeparture f v := by
  rintro ⟨m, h1, h2⟩
  haveI : (𝓝[<] v).NeBot := nhdsLT_neBot_of_exists_lt ⟨a, hav⟩
  have h3 : Tendsto f (𝓝[<] v) (𝓝 k) := by
    refine tendsto_const_nhds.congr' ?_
    filter_upwards [Ioo_mem_nhdsLT hav] with w hw using (h w ⟨hw.1, hw.2.le⟩).symm
  have h4 := tendsto_nhds_unique h2 h3
  rw [h v ⟨hav, le_rfl⟩] at h1
  omega

theorem local_count {f : ℝ≥0 → ℕ} (hf : IsCadlag f) (u : ℝ≥0) : ∃ δ > 0, ∀ a b, a ≤ b → a ∈ Metric.ball u δ → b ∈ Metric.ball u δ →
    {v ∈ Ioc a b | IsDeparture f v}.Finite ∧ dep f a b = if f b < f a then 1 else 0 := by
  obtain ⟨m, hm⟩ := hf.left u
  have h1 : ∀ᶠ v in 𝓝 u, v < u → f v = m := by
    rw [nhds_discrete, tendsto_pure] at hm
    exact eventually_nhdsWithin_iff.1 hm
  have h2 : ∀ᶠ v in 𝓝 u, u < v → f v = f u := by
    have := hf.right u
    rw [ContinuousWithinAt, nhds_discrete ℕ, tendsto_pure] at this
    exact eventually_nhdsWithin_iff.1 this
  obtain ⟨δ, hδ, h3⟩ := Metric.eventually_nhds_iff_ball.1 (h1.and h2)
  refine ⟨δ, hδ, fun a b hab ha hb => ?_⟩
  have hbet {v : ℝ≥0} (hv : v ∈ Icc a b) : v ∈ Metric.ball u δ := by
    rw [Metric.mem_ball, NNReal.dist_eq, abs_lt] at *
    have e1 : (a : ℝ) ≤ v := hv.1
    have e2 : (v : ℝ) ≤ b := hv.2
    constructor <;> linarith [ha.1, hb.2]
  have hr {v : ℝ≥0} (hv : v ∈ Icc a b) (huv : u ≤ v) : f v = f u := by
    rcases huv.eq_or_lt with h | h
    · rw [h]
    · exact (h3 v (hbet hv)).2 h
  have hl {v : ℝ≥0} (hv : v ∈ Icc a b) (huv : v < u) : f v = m := (h3 v (hbet hv)).1 huv
  have hempty (h : ∀ v ∈ Ioc a b, ¬IsDeparture f v) (hfab : ¬f b < f a) :
      {v ∈ Ioc a b | IsDeparture f v}.Finite ∧ dep f a b = if f b < f a then 1 else 0 := by
    have h4 : {v ∈ Ioc a b | IsDeparture f v} = ∅ := eq_empty_of_forall_notMem fun v hv => h v hv.1 hv.2
    rw [dep, h4, if_neg hfab]; simp
  rcases le_or_gt u a with h | h
  · refine hempty (fun v hv => not_isDeparture (k := f u) hv.1 fun w hw => hr ⟨hw.1.le, hw.2.trans hv.2⟩ (h.trans hw.1.le)) ?_
    rw [hr ⟨hab, le_rfl⟩ (h.trans hab), hr ⟨le_rfl, hab⟩ h]; exact lt_irrefl _
  rcases lt_or_ge b u with h' | h'
  · refine hempty (fun v hv => not_isDeparture (k := m) hv.1 fun w hw => hl ⟨hw.1.le, hw.2.trans hv.2⟩ ((hw.2.trans hv.2).trans_lt h')) ?_
    rw [hl ⟨hab, le_rfl⟩ h', hl ⟨le_rfl, hab⟩ h]; exact lt_irrefl _
  have h5 (v : ℝ≥0) (hv : v ∈ Ioc a b) (hd : IsDeparture f v) : v = u := by
    rcases lt_trichotomy v u with h6 | h6 | h6
    · exact absurd hd (not_isDeparture (k := m) hv.1 fun w hw => hl ⟨hw.1.le, hw.2.trans hv.2⟩ (hw.2.trans_lt h6))
    · exact h6
    · exact absurd hd (not_isDeparture (k := f u) h6 fun w hw => hr ⟨(h.trans hw.1).le, hw.2.trans hv.2⟩ hw.1.le)
  have ea : f a = m := hl ⟨le_rfl, hab⟩ h
  have eb : f b = f u := hr ⟨hab, le_rfl⟩ h'
  by_cases h6 : f b < f a
  · have h7 : {v ∈ Ioc a b | IsDeparture f v} = {u} := by
      refine Subset.antisymm (fun v hv => h5 v hv.1 hv.2) ?_
      rintro v rfl
      exact ⟨⟨h, h'⟩, m, by rw [← eb, ← ea]; exact h6, hm⟩
    rw [dep, h7, if_pos h6]; simp
  · refine hempty (fun v hv hd => ?_) h6
    have h7 := h5 v hv hd
    subst h7
    obtain ⟨m', h8, h9⟩ := hd
    haveI : (𝓝[<] v).NeBot := nhdsLT_neBot_of_exists_lt ⟨a, h⟩
    rw [tendsto_nhds_unique h9 hm, ← ea, ← eb] at h8
    exact h6 h8

/-- On short intervals inside `[s, t]` the number of departures can be read off from the end points. -/
theorem uniform_count {f : ℝ≥0 → ℕ} (hf : IsCadlag f) (s t : ℝ≥0) : ∃ δ > 0, ∀ a b, a ≤ b → a ∈ Icc s t → dist b a < δ →
    {v ∈ Ioc a b | IsDeparture f v}.Finite ∧ dep f a b = if f b < f a then 1 else 0 := by
  choose δ hδ h using local_count hf
  obtain ⟨ε, hε, h1⟩ := lebesgue_number_lemma_of_metric (isCompact_Icc (a := s) (b := t)) (c := fun u => Metric.ball u (δ u))
    (fun u => Metric.isOpen_ball) (fun u _ => mem_iUnion.2 ⟨u, Metric.mem_ball_self (hδ u)⟩)
  refine ⟨ε, hε, fun a b hab ha hd => ?_⟩
  obtain ⟨u, hu⟩ := h1 a ha
  exact h u a b hab (hu (Metric.mem_ball_self hε)) (hu hd)

theorem dep_add {f : ℝ≥0 → ℕ} {a b c : ℝ≥0} (hab : a ≤ b) (hbc : b ≤ c) (h1 : {v ∈ Ioc a b | IsDeparture f v}.Finite)
    (h2 : {v ∈ Ioc b c | IsDeparture f v}.Finite) :
    {v ∈ Ioc a c | IsDeparture f v}.Finite ∧ dep f a c = dep f a b + dep f b c := by
  have h3 : {v ∈ Ioc a c | IsDeparture f v} = {v ∈ Ioc a b | IsDeparture f v} ∪ {v ∈ Ioc b c | IsDeparture f v} := by
    ext v
    have := Ioc_union_Ioc_eq_Ioc hab hbc
    simp only [mem_ofPred_eq, mem_union, ← this]; tauto
  refine ⟨h3 ▸ h1.union h2, ?_⟩
  rw [dep, h3, ncard_union_eq ?_ h1 h2]; · rfl
  exact disjoint_left.2 fun v hv hv' => (hv.1.2.trans_lt hv'.1.1).false

/-- The number of downward steps of `f` along `s, s + h, …, s + j h`. -/
def steps (f : ℝ≥0 → ℕ) (s h : ℝ≥0) (j : ℕ) : ℕ := ∑ i ∈ Finset.range j, if f (s + (i + 1 : ℕ) * h) < f (s + i * h) then 1 else 0

theorem eventually_steps {f : ℝ≥0 → ℕ} (hf : IsCadlag f) (s t : ℝ≥0) :
    {v ∈ Ioc s (s + t) | IsDeparture f v}.Finite ∧ ∀ᶠ n : ℕ in atTop, steps f s (t / n) n = dep f s (s + t) := by
  obtain ⟨δ, hδ, h⟩ := uniform_count hf s (s + t)
  have hlim : Tendsto (fun n : ℕ => (t : ℝ) / n) atTop (𝓝 0) := tendsto_const_div_atTop_nhds_zero_nat _
  have key : ∀ᶠ n : ℕ in atTop, {v ∈ Ioc s (s + t) | IsDeparture f v}.Finite ∧ steps f s (t / n) n = dep f s (s + t) := by
    filter_upwards [hlim.eventually (gt_mem_nhds hδ), eventually_gt_atTop 0] with n hn hn0
    have hn' : (n : ℝ≥0) ≠ 0 := by exact_mod_cast hn0.ne'
    obtain ⟨e, he⟩ : ∃ e : ℝ≥0, e = t / n := ⟨_, rfl⟩
    have hne : (n : ℝ≥0) * e = t := by rw [he]; exact mul_div_cancel₀ _ hn'
    have heδ : (e : ℝ) < δ := by rw [he]; exact_mod_cast hn
    rw [← he]
    clear hn he hlim
    have hmain : ∀ j ≤ n, {v ∈ Ioc s (s + j * e) | IsDeparture f v}.Finite ∧ steps f s e j = dep f s (s + j * e) := by
      intro j
      induction j with
      | zero => intro _; simp [steps, dep]
      | succ j ih =>
        intro hj
        obtain ⟨h1, h2⟩ := ih (by omega)
        have hle : s + j * e ≤ s + (j + 1 : ℕ) * e := by gcongr; omega
        have h3 := h (s + j * e) (s + (j + 1 : ℕ) * e) hle ⟨le_self_add, by
          rw [← hne]
          gcongr; omega⟩ (by
          rw [NNReal.dist_eq]; push_cast
          rw [show (s : ℝ) + (j + 1) * e - (s + j * e) = e by ring, NNReal.abs_eq]; exact heδ)
        obtain ⟨h4, h5⟩ := dep_add le_self_add hle h1 h3.1
        refine ⟨h4, ?_⟩
        rw [h5, ← h2, h3.2, steps, Finset.sum_range_succ]; rfl
    have := hmain n le_rfl
    rwa [hne] at this
  obtain ⟨n, hn⟩ := key.exists
  exact ⟨hn.1, key.mono fun n hn => hn.2⟩

/-! ### Two facts about series -/

theorem l1_bound {f b : ℕ → ℝ} {K : ℕ → ℕ → ℝ} (hK : ∀ x, Summable fun y => |K x y|) (hb : ∀ x, ∑' y, |K x y| ≤ b x)
    (hfb : Summable fun x => |f x| * b x) :
    (∀ y, Summable fun x => f x * K x y) ∧ (Summable fun y => |∑' x, f x * K x y|) ∧ ∑' y, |∑' x, f x * K x y| ≤ ∑' x, |f x| * b x := by
  have h1 : Summable fun p : ℕ × ℕ => |f p.1| * |K p.1 p.2| := by
    have h0 : 0 ≤ fun p : ℕ × ℕ => |f p.1| * |K p.1 p.2| := fun p => mul_nonneg (abs_nonneg _) (abs_nonneg _)
    refine (summable_prod_of_nonneg h0).2 ⟨fun x => Summable.mul_left |f x| (hK x), ?_⟩
    change Summable fun x => ∑' y, |f x| * |K x y|
    refine Summable.of_nonneg_of_le (fun x => tsum_nonneg fun y => by positivity) (fun x => ?_) hfb
    rw [tsum_mul_left]; exact mul_le_mul_of_nonneg_left (hb x) (abs_nonneg _)
  have h2 : Summable fun p : ℕ × ℕ => |f p.2| * |K p.2 p.1| := h1.prod_symm
  have h3 (y : ℕ) : Summable fun x => |f x| * |K x y| := h2.prod_factor y
  have h4 (y : ℕ) : |∑' x, f x * K x y| ≤ ∑' x, |f x| * |K x y| := by
    have := norm_tsum_le_tsum_norm (f := fun x => f x * K x y) (by simpa [abs_mul] using h3 y)
    simpa [abs_mul] using this
  have h5 : Summable fun y => ∑' x, |f x| * |K x y| := h2.prod
  have h6 := Summable.of_nonneg_of_le (fun y => abs_nonneg _) h4 h5
  refine ⟨fun y => Summable.of_norm (by simpa [abs_mul] using h3 y), h6, (h6.tsum_le_tsum h4 h5).trans ?_⟩
  have h7 : ∑' y, ∑' x, |f x| * |K x y| = ∑' x, ∑' y, |f x| * |K x y| := Summable.tsum_comm h1
  rw [h7]
  refine h1.prod.tsum_le_tsum (fun x => ?_) hfb
  rw [tsum_mul_left]; exact mul_le_mul_of_nonneg_left (hb x) (abs_nonneg _)

/-- A probability generating function determines the coefficients. -/
theorem coeff_eq {a b : ℕ → ℝ} (ha : Summable fun k => |a k|) (hb : Summable fun k => |b k|)
    (h : ∀ z ∈ Ioo (0 : ℝ) 1, ∑' k, a k * z ^ k = ∑' k, b k * z ^ k) : a = b := by
  let d : ℕ → ℝ := fun k => a k - b k
  have hd : Summable fun k => |d k| := Summable.of_nonneg_of_le (fun _ => abs_nonneg _) (fun k => abs_sub _ _) (ha.add hb)
  have hs {c : ℕ → ℝ} (hc : Summable fun k => |c k|) {z : ℝ} (hz : z ∈ Ioo (0 : ℝ) 1) : Summable fun k => c k * z ^ k := by
    refine Summable.of_norm_bounded hc fun k => ?_
    rw [norm_mul, norm_pow, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_pos hz.1]
    exact mul_le_of_le_one_right (abs_nonneg _) (pow_le_one₀ hz.1.le hz.2.le)
  have h0 : ∀ z ∈ Ioo (0 : ℝ) 1, ∑' k, d k * z ^ k = 0 := fun z hz => by
    simp only [d, sub_mul]; rw [(hs ha hz).tsum_sub (hs hb hz), h z hz, sub_self]
  have hmain : ∀ k, d k = 0 := by
    intro k
    induction k using Nat.strong_induction_on with
    | _ k ih =>
      have h1 : ∀ z ∈ Ioo (0 : ℝ) 1, |d k| ≤ z * ∑' j, |d j| := by
        intro z hz
        have h2 := (hs hd hz).sum_add_tsum_nat_add (k + 1)
        rw [h0 z hz, Finset.sum_range_succ, Finset.sum_eq_zero fun j hj => by rw [ih j (Finset.mem_range.1 hj), zero_mul], zero_add] at h2
        have h3 : ∑' j, d (j + (k + 1)) * z ^ (j + (k + 1)) = z ^ (k + 1) * ∑' j, d (j + (k + 1)) * z ^ j := by
          rw [← tsum_mul_left]; exact tsum_congr fun j => by rw [pow_add]; ring
        have h4 : d k = -(z * ∑' j, d (j + (k + 1)) * z ^ j) := by
          have hzk : z ^ k ≠ 0 := (pow_pos hz.1 k).ne'
          rw [h3, pow_succ] at h2
          apply mul_right_cancel₀ hzk; linarith
        have h5 : Summable fun j => |d (j + (k + 1))| := (summable_nat_add_iff (f := fun j => |d j|) (k + 1)).2 hd
        have h6 : |∑' j, d (j + (k + 1)) * z ^ j| ≤ ∑' j, |d j| := by
          refine (tsum_of_norm_bounded (f := fun j => d (j + (k + 1)) * z ^ j) h5.hasSum fun j => ?_).trans ?_
          · rw [norm_mul, norm_pow, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_pos hz.1]
            exact mul_le_of_le_one_right (abs_nonneg _) (pow_le_one₀ hz.1.le hz.2.le)
          · rw [← hd.sum_add_tsum_nat_add (k + 1)]
            exact le_add_of_nonneg_left (Finset.sum_nonneg fun _ _ => abs_nonneg _)
        rw [h4, abs_neg, abs_mul, abs_of_pos hz.1]
        exact mul_le_mul_of_nonneg_left h6 hz.1.le
      have h2 : Tendsto (fun z : ℝ => z * ∑' j, |d j|) (𝓝[>] 0) (𝓝 (0 * ∑' j, |d j|)) :=
        ((continuous_id.mul continuous_const).tendsto 0).mono_left nhdsWithin_le_nhds
      rw [zero_mul] at h2
      have h3 : |d k| ≤ 0 := ge_of_tendsto h2 (by filter_upwards [Ioo_mem_nhdsGT (one_pos : (0 : ℝ) < 1)] with z hz using h1 z hz)
      exact abs_eq_zero.1 (le_antisymm h3 (abs_nonneg _))
  exact funext fun k => sub_eq_zero.1 (hmain k)

/-! ### The transition function -/

/-- `p t x y` is the transition function of a Markov process on `ℕ` which jumps from `x` to `x + 1` with rate `l` and from `x + 1` to `x` with
rate `m`, and has no other jumps: `p h x (x + 1) = l h + o(h)`, `p h (x + 1) x = m h + o(h)`, `p h 0 0 = 1 - l h + o(h)` and
`p h x x = 1 - (l + m) h + o(h)` for `x > 0`. -/
structure IsTransition (p : ℝ≥0 → ℕ → ℕ → ℝ) (l m : ℝ) : Prop where
  nonneg : ∀ t x y, 0 ≤ p t x y
  hasSum_one : ∀ t x, HasSum (p t x) 1
  chapman_kolmogorov : ∀ s t x z, HasSum (fun y => p s x y * p t y z) (p (s + t) x z)
  birth : ∀ x, Tendsto (fun h : ℝ≥0 => p h x (x + 1) / h) (𝓝[>] 0) (𝓝 l)
  death : ∀ x, Tendsto (fun h : ℝ≥0 => p h (x + 1) x / h) (𝓝[>] 0) (𝓝 m)
  stay_zero : Tendsto (fun h : ℝ≥0 => (1 - p h 0 0) / h) (𝓝[>] 0) (𝓝 l)
  stay : ∀ x, Tendsto (fun h : ℝ≥0 => (1 - p h (x + 1) (x + 1)) / h) (𝓝[>] 0) (𝓝 (l + m))

section
variable {p : ℝ≥0 → ℕ → ℕ → ℝ} {l m : ℝ}

theorem tendsto_div_nat {t : ℝ≥0} (ht : 0 < t) : Tendsto (fun n : ℕ => t / (n + 1 : ℕ)) atTop (𝓝[>] (0 : ℝ≥0)) := by
  refine tendsto_nhdsWithin_iff.2 ⟨?_, .of_forall fun n => by rw [mem_Ioi]; positivity⟩
  rw [← NNReal.tendsto_coe]
  have := (tendsto_const_div_atTop_nhds_zero_nat (t : ℝ)).comp (tendsto_add_atTop_nat 1)
  exact this.congr fun n => by simp

theorem IsTransition.pow_le (hp : IsTransition p l m) (e : ℝ≥0) (x n : ℕ) : p e x x ^ (n + 1) ≤ p ((n + 1 : ℕ) * e) x x := by
  induction n with
  | zero => simp
  | succ n ih =>
    have h1 := hp.chapman_kolmogorov ((n + 1 : ℕ) * e) e x x
    have h2 := h1.summable.le_tsum x fun y _ => mul_nonneg (hp.nonneg _ _ _) (hp.nonneg _ _ _)
    rw [h1.tsum_eq] at h2
    have h3 : ((n + 1 : ℕ) : ℝ≥0) * e + e = (n + 1 + 1 : ℕ) * e := by push_cast; ring
    rw [h3] at h2
    rw [pow_succ]
    exact (mul_le_mul_of_nonneg_right ih (hp.nonneg _ _ _)).trans h2

theorem IsTransition.le_one (hp : IsTransition p l m) (t : ℝ≥0) (x y : ℕ) : p t x y ≤ 1 := by
  have h := (hp.hasSum_one t x).summable.le_tsum y fun y _ => hp.nonneg _ _ _
  rwa [(hp.hasSum_one t x).tsum_eq] at h

theorem IsTransition.stay_le (hp : IsTransition p l m) (hm : 0 ≤ m) {h : ℝ≥0} (hh : 0 < h) (x : ℕ) : 1 - p h x x ≤ (l + m) * h := by
  have h1 (n : ℕ) : 1 - p h x x ≤ h * ((1 - p (h / (n + 1 : ℕ)) x x) / (h / (n + 1 : ℕ) : ℝ≥0)) := by
    have h2 := hp.pow_le (h / (n + 1 : ℕ)) x n
    have h3 : ((n + 1 : ℕ) : ℝ≥0) * (h / (n + 1 : ℕ)) = h := mul_div_cancel₀ _ (by positivity)
    rw [h3] at h2
    have h4 := one_add_mul_le_pow (a := p (h / (n + 1 : ℕ)) x x - 1) (by linarith [hp.nonneg (h / (n + 1 : ℕ)) x x]) (n + 1)
    rw [add_sub_cancel] at h4
    have h5 : (h : ℝ) ≠ 0 := by exact_mod_cast hh.ne'
    have h6 : h * ((1 - p (h / (n + 1 : ℕ)) x x) / (h / (n + 1 : ℕ) : ℝ≥0)) = (n + 1 : ℕ) * (1 - p (h / (n + 1 : ℕ)) x x) := by
      push_cast; field_simp
    rw [h6]; linarith
  cases x with
  | zero =>
    have h2 := (hp.stay_zero.comp (tendsto_div_nat hh)).const_mul (h : ℝ)
    have h3 := ge_of_tendsto' h2 h1
    have h4 : 0 ≤ m * h := by positivity
    linarith
  | succ x =>
    have h2 := ge_of_tendsto' ((hp.stay x).comp (tendsto_div_nat hh) |>.const_mul (h : ℝ)) h1
    linarith

theorem IsTransition.sum_le (hp : IsTransition p l m) (t : ℝ≥0) (x : ℕ) (F : Finset ℕ) : ∑ y ∈ F, p t x y ≤ 1 := by
  have h := (hp.hasSum_one t x).summable.sum_le_tsum F fun y _ => hp.nonneg _ _ _
  rwa [(hp.hasSum_one t x).tsum_eq] at h

/-- The jump rates. -/
def rate (l m : ℝ) (x y : ℕ) : ℝ :=
  if x = y then (if x = 0 then -l else -(l + m)) else if y = x + 1 then l else if x = y + 1 then m else 0

theorem IsTransition.tendsto_rate (hp : IsTransition p l m) (x y : ℕ) :
    Tendsto (fun h : ℝ≥0 => (p h x y - if x = y then 1 else 0) / h) (𝓝[>] 0) (𝓝 (rate l m x y)) := by
  rw [rate]
  by_cases h1 : x = y
  · subst h1
    simp only [if_true]
    cases x with
    | zero => exact hp.stay_zero.neg.congr fun h => by ring
    | succ x => rw [if_neg (by omega)]; exact (hp.stay x).neg.congr fun h => by ring
  simp only [if_neg h1, sub_zero]
  by_cases h2 : y = x + 1
  · rw [if_pos h2, h2]; exact hp.birth x
  by_cases h3 : x = y + 1
  · rw [if_neg h2, if_pos h3, h3]; exact hp.death y
  rw [if_neg h2, if_neg h3]
  have h0 : ∀ h : ℝ≥0, 0 ≤ p h x y / h := fun h => div_nonneg (hp.nonneg _ _ _) h.2
  cases x with
  | zero =>
    have h4 : Tendsto (fun h : ℝ≥0 => (1 - p h 0 0) / h - p h 0 (0 + 1) / h) (𝓝[>] 0) (𝓝 (l - l)) := hp.stay_zero.sub (hp.birth 0)
    rw [sub_self] at h4
    refine squeeze_zero h0 (fun h => ?_) h4
    have h5 := hp.sum_le h 0 {0, 0 + 1, y}
    rw [Finset.sum_insert (by simp; omega), Finset.sum_insert (by simp; omega), Finset.sum_singleton] at h5
    rw [← sub_div]; exact div_le_div_of_nonneg_right (by linarith) h.2
  | succ x =>
    have h4 : Tendsto (fun h : ℝ≥0 => (1 - p h (x + 1) (x + 1)) / h - p h (x + 1) (x + 1 + 1) / h - p h (x + 1) x / h) (𝓝[>] 0)
        (𝓝 (l + m - l - m)) := ((hp.stay x).sub (hp.birth (x + 1))).sub (hp.death x)
    rw [show l + m - l - m = 0 by ring] at h4
    refine squeeze_zero h0 (fun h => ?_) h4
    have h5 := hp.sum_le h (x + 1) {x + 1, x + 1 + 1, x, y}
    rw [Finset.sum_insert (by simp; omega), Finset.sum_insert (by simp; omega), Finset.sum_insert (by simp; omega), Finset.sum_singleton] at h5
    rw [← sub_div, ← sub_div]; exact div_le_div_of_nonneg_right (by linarith) h.2

/-- `q` is a stationary distribution. -/
structure IsStationary (p : ℝ≥0 → ℕ → ℕ → ℝ) (q : ℕ → ℝ) : Prop where
  nonneg : ∀ x, 0 ≤ q x
  hasSum_one : HasSum q 1
  invariant : ∀ h y, HasSum (fun x => q x * p h x y) (q y)

variable {q : ℕ → ℝ}

/-- The stationary distribution satisfies the detailed balance equations. -/
theorem IsTransition.balance (hp : IsTransition p l m) (hl : 0 ≤ l) (hm : 0 ≤ m) (hq : IsStationary p q) (y : ℕ) : l * q y = m * q (y + 1) := by
  have key (y : ℕ) : ∑' x, q x * rate l m x y = 0 := by
    have h1 : Tendsto (fun h : ℝ≥0 => ∑' x, q x * ((p h x y - if x = y then 1 else 0) / h)) (𝓝[>] 0) (𝓝 (∑' x, q x * rate l m x y)) := by
      refine tendsto_tsum_of_dominated_convergence (bound := fun x => q x * (l + m)) (hq.hasSum_one.summable.mul_right _)
        (fun x => (hp.tendsto_rate x y).const_mul _) ?_
      filter_upwards [self_mem_nhdsWithin] with h hh x
      have hh' : (0 : ℝ) < h := hh
      rw [norm_mul, Real.norm_of_nonneg (hq.nonneg x), norm_div, Real.norm_of_nonneg hh'.le]
      refine mul_le_mul_of_nonneg_left ((div_le_iff₀ hh').2 (le_trans ?_ (hp.stay_le hm hh x))) (hq.nonneg x)
      by_cases hxy : x = y
      · subst hxy
        rw [if_pos rfl, norm_sub_rev, Real.norm_of_nonneg (by linarith [hp.le_one h x x])]
      · rw [if_neg hxy, sub_zero, Real.norm_of_nonneg (hp.nonneg _ _ _)]
        have h5 := hp.sum_le h x {x, y}
        rw [Finset.sum_pair hxy] at h5; linarith
    refine tendsto_nhds_unique h1 (tendsto_const_nhds.congr fun h => ?_)
    have h2 : HasSum (fun x => q x * if x = y then (1 : ℝ) else 0) (q y) := by
      refine (hasSum_ite_eq y (q y)).congr_fun fun x => ?_
      by_cases hxy : x = y <;> simp [hxy]
    have h3 := ((hq.invariant h y).sub h2).div_const (h : ℝ)
    rw [sub_self, zero_div] at h3
    exact (Eq.trans (tsum_congr fun x => by ring) h3.tsum_eq).symm
  induction y with
  | zero =>
    have h1 := key 0
    rw [tsum_eq_sum (s := {0, 1}) fun x hx => by
      have : x ≠ 0 ∧ x ≠ 1 := by simpa using hx
      rw [rate, if_neg this.1, if_neg (by omega), if_neg (by omega), mul_zero], Finset.sum_pair (by decide)] at h1
    simp [rate] at h1
    linarith
  | succ y ih =>
    have h1 := key (y + 1)
    rw [tsum_eq_sum (s := {y, y + 1, y + 1 + 1}) fun x hx => by
      have : x ≠ y ∧ x ≠ y + 1 ∧ x ≠ y + 1 + 1 := by simpa using hx
      rw [rate, if_neg this.2.1, if_neg (by omega), if_neg this.2.2, mul_zero], Finset.sum_insert (by simp; omega), Finset.sum_pair (by simp)] at h1
    simp [rate] at h1
    linarith

/-! ### One step -/

/-- The part of the transition matrix below the diagonal, without its main term. -/
noncomputable def low (p : ℝ≥0 → ℕ → ℕ → ℝ) (m : ℝ) (h : ℝ≥0) (x y : ℕ) : ℝ := (if y < x then p h x y else 0) - if x = y + 1 then m * h else 0

/-- A bound for the rows of `low`. -/
noncomputable def lowBd (p : ℝ≥0 → ℕ → ℕ → ℝ) (m : ℝ) (h : ℝ≥0) : ℕ → ℝ
  | 0 => 0
  | k + 1 => |p h (k + 1) k - m * h| + (1 - p h (k + 1) (k + 1) - p h (k + 1) (k + 1 + 1) - p h (k + 1) k)

theorem IsTransition.low_le (hp : IsTransition p l m) (h : ℝ≥0) (x : ℕ) :
    (Summable fun y => |low p m h x y|) ∧ ∑' y, |low p m h x y| ≤ lowBd p m h x := by
  cases x with
  | zero => simp [low, lowBd]
  | succ k =>
    have h1 := (hasSum_ite_eq k (|p h (k + 1) k - m * h|)).add ((((hp.hasSum_one h (k + 1)).sub
      (hasSum_ite_eq (k + 1) (p h (k + 1) (k + 1)))).sub (hasSum_ite_eq (k + 1 + 1) (p h (k + 1) (k + 1 + 1)))).sub
      (hasSum_ite_eq k (p h (k + 1) k)))
    have h2 (y : ℕ) : |low p m h (k + 1) y| ≤ (if y = k then |p h (k + 1) k - m * h| else 0) + (p h (k + 1) y -
        (if y = k + 1 then p h (k + 1) (k + 1) else 0) - (if y = k + 1 + 1 then p h (k + 1) (k + 1 + 1) else 0) -
        (if y = k then p h (k + 1) k else 0)) := by
      have h3 := hp.nonneg h (k + 1) y
      rw [low]
      rcases lt_trichotomy y k with h4 | h4 | h4
      · rw [if_pos (by omega), if_neg (by omega), if_neg (by omega), if_neg (by omega), if_neg (by omega), if_neg (by omega)]
        simp [abs_of_nonneg h3]
      · subst h4; simp [show y ≠ y + 1 + 1 by omega]
      · rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]
        by_cases h5 : y = k + 1
        · subst h5; simp
        · by_cases h6 : y = k + 1 + 1
          · subst h6; simp [show k + 1 + 1 ≠ k by omega]
          · simpa [h5, h6, h4.ne'] using h3
    have h3 := Summable.of_nonneg_of_le (fun y => abs_nonneg _) h2 h1.summable
    exact ⟨h3, (h3.tsum_le_tsum h2 h1.summable).trans_eq h1.tsum_eq⟩

theorem IsTransition.lowBd_nonneg (hp : IsTransition p l m) (h : ℝ≥0) (x : ℕ) : 0 ≤ lowBd p m h x :=
  (tsum_nonneg fun _ => abs_nonneg _).trans (hp.low_le h x).2

theorem IsTransition.tendsto_lowBd (hp : IsTransition p l m) (hl : 0 ≤ l) (hm : 0 ≤ m) (hq : IsStationary p q) :
    Tendsto (fun h : ℝ≥0 => (∑' x, q x * lowBd p m h x) / h) (𝓝[>] 0) (𝓝 0) := by
  have h1 : Tendsto (fun h : ℝ≥0 => ∑' x, q x * (lowBd p m h x / h)) (𝓝[>] 0) (𝓝 (∑' x, q x * 0)) := by
    refine tendsto_tsum_of_dominated_convergence (bound := fun x => q x * (l + 2 * m)) (hq.hasSum_one.summable.mul_right _)
      (fun x => Tendsto.const_mul _ ?_) ?_
    · cases x with
      | zero => simp [lowBd]
      | succ k =>
        have h2 : Tendsto (fun h : ℝ≥0 => |p h (k + 1) k / h - m| + ((1 - p h (k + 1) (k + 1)) / h - p h (k + 1) (k + 1 + 1) / h
            - p h (k + 1) k / h)) (𝓝[>] 0) (𝓝 (|m - m| + (l + m - l - m))) :=
          ((hp.death k).sub_const m).abs.add (((hp.stay k).sub (hp.birth (k + 1))).sub (hp.death k))
        rw [show |m - m| + (l + m - l - m) = 0 by simp] at h2
        refine h2.congr' ?_
        filter_upwards [self_mem_nhdsWithin] with h hh
        have hh' : (0 : ℝ) < h := hh
        have h3 : p h (k + 1) k / h - m = (p h (k + 1) k - m * h) / h := by field_simp
        rw [h3, abs_div, abs_of_pos hh', lowBd]; ring
    · filter_upwards [self_mem_nhdsWithin] with h hh x
      have hh' : (0 : ℝ) < h := hh
      rw [norm_mul, Real.norm_of_nonneg (hq.nonneg x), norm_div, Real.norm_of_nonneg hh'.le, Real.norm_of_nonneg (hp.lowBd_nonneg h x)]
      refine mul_le_mul_of_nonneg_left ((div_le_iff₀ hh').2 ?_) (hq.nonneg x)
      cases x with
      | zero => rw [lowBd]; positivity
      | succ k =>
        have h2 := hp.stay_le hm hh (k + 1)
        have h3 := abs_sub (p h (k + 1) k) (m * h)
        rw [abs_of_nonneg (hp.nonneg _ _ _), abs_of_nonneg (by positivity : 0 ≤ m * (h : ℝ))] at h3
        rw [lowBd]
        linarith [hp.nonneg h (k + 1) (k + 1 + 1)]
  simp only [mul_zero, tsum_zero] at h1
  refine h1.congr fun h => ?_
  rw [← tsum_div_const]; exact tsum_congr fun x => (mul_div_assoc _ _ _).symm

/-- The transition matrix with weight `z` for a downward step. -/
noncomputable def K (p : ℝ≥0 → ℕ → ℕ → ℝ) (z : ℝ) (h : ℝ≥0) (x y : ℕ) : ℝ := p h x y * if y < x then z else 1

theorem IsTransition.K_le (hp : IsTransition p l m) {z : ℝ} (hz : z ∈ Ioo (0 : ℝ) 1) (h : ℝ≥0) (x : ℕ) :
    (Summable fun y => |K p z h x y|) ∧ ∑' y, |K p z h x y| ≤ 1 := by
  have h1 (y : ℕ) : |K p z h x y| ≤ p h x y := by
    rw [K, abs_mul, abs_of_nonneg (hp.nonneg _ _ _)]
    refine mul_le_of_le_one_right (hp.nonneg _ _ _) ?_
    split_ifs
    · rw [abs_of_pos hz.1]; exact hz.2.le
    · simp
  have h2 := Summable.of_nonneg_of_le (fun y => abs_nonneg _) h1 (hp.hasSum_one h x).summable
  exact ⟨h2, (h2.tsum_le_tsum h1 (hp.hasSum_one h x).summable).trans_eq (hp.hasSum_one h x).tsum_eq⟩

/-- The error of one step. -/
noncomputable def err (p : ℝ≥0 → ℕ → ℕ → ℝ) (q : ℕ → ℝ) (l m z : ℝ) (h : ℝ≥0) : ℝ :=
  ∑' x, q x * lowBd p m h x + |1 - (1 - z) * (l * h) - Real.exp (l * h * (z - 1))|

theorem IsTransition.err_bound (hp : IsTransition p l m) (hl : 0 ≤ l) (hm : 0 ≤ m) (hq : IsStationary p q) {z : ℝ} (hz : z ∈ Ioo (0 : ℝ) 1)
    {h : ℝ≥0} (hh : 0 < h) : (Summable fun y => |∑' x, q x * K p z h x y - Real.exp (l * h * (z - 1)) * q y|) ∧
      ∑' y, |∑' x, q x * K p z h x y - Real.exp (l * h * (z - 1)) * q y| ≤ err p q l m z h := by
  have hfb : Summable fun x => |q x| * lowBd p m h x := by
    refine Summable.of_nonneg_of_le (fun x => mul_nonneg (abs_nonneg _) (hp.lowBd_nonneg h x)) (fun x => ?_)
      (hq.hasSum_one.summable.mul_right ((l + 2 * m) * h))
    rw [abs_of_nonneg (hq.nonneg x)]
    refine mul_le_mul_of_nonneg_left ?_ (hq.nonneg x)
    cases x with
    | zero => rw [lowBd]; positivity
    | succ k =>
      have h2 := hp.stay_le hm hh (k + 1)
      have h3 := abs_sub (p h (k + 1) k) (m * h)
      rw [abs_of_nonneg (hp.nonneg _ _ _), abs_of_nonneg (by positivity : 0 ≤ m * (h : ℝ))] at h3
      rw [lowBd]
      linarith [hp.nonneg h (k + 1) (k + 1 + 1)]
  obtain ⟨h1, h2, h3⟩ := l1_bound (fun x => (hp.low_le h x).1) (fun x => (hp.low_le h x).2) hfb
  simp only [abs_of_nonneg (hq.nonneg _)] at h3
  set β : ℝ := 1 - (1 - z) * (l * h) - Real.exp (l * h * (z - 1)) with hβ
  have h4 (y : ℕ) : ∑' x, q x * K p z h x y - Real.exp (l * h * (z - 1)) * q y = β * q y - (1 - z) * ∑' x, q x * low p m h x y := by
    have h5 : HasSum (fun x => q x * if x = y + 1 then m * (h : ℝ) else 0) (q (y + 1) * (m * h)) := by
      refine (hasSum_ite_eq (y + 1) (q (y + 1) * (m * h))).congr_fun fun x => ?_
      by_cases hxy : x = y + 1 <;> simp [hxy]
    have h6 := (hq.invariant h y).sub (((h1 y).hasSum.add h5).mul_left (1 - z))
    have h7 : ∑' x, q x * K p z h x y = q y - (1 - z) * (∑' x, q x * low p m h x y + q (y + 1) * (m * h)) := by
      rw [← h6.tsum_eq]
      refine tsum_congr fun x => ?_
      rw [K, low]; split_ifs <;> ring
    have h8 := hp.balance hl hm hq y
    rw [h7, hβ]
    linear_combination (-(1 - z) * h) * (- h8)
  simp only [h4]
  have hz' : 0 ≤ 1 - z := by linarith [hz.2]
  have h5 (y : ℕ) : |β * q y - (1 - z) * ∑' x, q x * low p m h x y| ≤ |β| * q y + |∑' x, q x * low p m h x y| := by
    refine (abs_sub _ _).trans ?_
    rw [abs_mul, abs_mul, abs_of_nonneg (hq.nonneg y), abs_of_nonneg hz']
    exact add_le_add le_rfl (mul_le_of_le_one_left (abs_nonneg _) (by linarith [hz.1]))
  have h6 := (hq.hasSum_one.mul_left |β|).add h2.hasSum
  have h7 := Summable.of_nonneg_of_le (fun y => abs_nonneg _) h5 h6.summable
  refine ⟨h7, (h7.tsum_le_tsum h5 h6.summable).trans ?_⟩
  rw [h6.tsum_eq, err, ← hβ]; linarith

theorem IsTransition.tendsto_err (hp : IsTransition p l m) (hl : 0 ≤ l) (hm : 0 ≤ m) (hq : IsStationary p q) (z : ℝ) {t : ℝ≥0} (ht : 0 < t) :
    Tendsto (fun n : ℕ => ((n + 1 : ℕ) : ℝ) * err p q l m z (t / (n + 1 : ℕ))) atTop (𝓝 0) := by
  have h1 : HasDerivAt (fun h : ℝ => 1 - (1 - z) * (l * h) - Real.exp (l * h * (z - 1))) 0 0 := by
    have e1 : HasDerivAt (fun h : ℝ => l * h * (z - 1)) (l * 1 * (z - 1)) 0 := ((hasDerivAt_id (0 : ℝ)).const_mul l).mul_const _
    have e2 : HasDerivAt (fun h : ℝ => 1 - (1 - z) * (l * h)) (-((1 - z) * (l * 1))) 0 :=
      (((hasDerivAt_id (0 : ℝ)).const_mul l).const_mul (1 - z)).const_sub 1
    convert e2.sub e1.exp using 1
    simp; ring
  have h2 := hasDerivAt_iff_tendsto_slope.1 h1
  have h3 : Tendsto (fun h : ℝ≥0 => (h : ℝ)) (𝓝[>] 0) (𝓝[≠] 0) := by
    refine tendsto_nhdsWithin_iff.2 ⟨(NNReal.continuous_coe.tendsto' 0 0 rfl).mono_left nhdsWithin_le_nhds, ?_⟩
    filter_upwards [self_mem_nhdsWithin] with h hh
    exact (NNReal.coe_pos.2 hh).ne'
  have h4 := (hp.tendsto_lowBd hl hm hq).add (h2.comp h3).abs
  rw [abs_zero, add_zero] at h4
  have h5 := (h4.comp (tendsto_div_nat ht)).const_mul (t : ℝ)
  rw [mul_zero] at h5
  refine h5.congr fun n => ?_
  have h6 : (0 : ℝ) < (t / (n + 1 : ℕ) : ℝ≥0) := NNReal.coe_pos.2 (by positivity)
  have h7 : ((n + 1 : ℕ) : ℝ) * (t / (n + 1 : ℕ) : ℝ≥0) = t := by push_cast; field_simp
  simp only [Function.comp_apply, slope_def_field, mul_zero, zero_mul, Real.exp_zero, sub_zero, sub_self]
  rw [err, abs_div, abs_of_pos h6, ← add_div]
  nth_rw 1 [← h7]
  field_simp

/-- Iteration of the steps. -/
theorem IsTransition.iterate (hp : IsTransition p l m) (hl : 0 ≤ l) (hm : 0 ≤ m) (hq : IsStationary p q) {z : ℝ} (hz : z ∈ Ioo (0 : ℝ) 1)
    {h : ℝ≥0} (hh : 0 < h) {c : ℝ} (hc : c ∈ Icc (0 : ℝ) 1) {V : ℕ → ℕ → ℝ} (h0 : ∀ y, V 0 y = c * q y)
    (hV : ∀ j y, V (j + 1) y = ∑' x, V j x * K p z h x y) (j : ℕ) :
    (Summable fun y => |V j y - c * Real.exp (l * h * (z - 1)) ^ j * q y|) ∧
      ∑' y, |V j y - c * Real.exp (l * h * (z - 1)) ^ j * q y| ≤ j * err p q l m z h := by
  obtain ⟨r1, r2⟩ := hp.err_bound hl hm hq hz hh
  set α := Real.exp (l * h * (z - 1)) with hα
  have hα0 : 0 ≤ α := (Real.exp_pos _).le
  have hα1 : α ≤ 1 := Real.exp_le_one_iff.2 (mul_nonpos_of_nonneg_of_nonpos (by positivity) (by linarith [hz.2]))
  induction j with
  | zero => simp [h0]
  | succ j ih =>
    obtain ⟨i1, i2⟩ := ih
    obtain ⟨a1, a2, a3⟩ := l1_bound (fun x => (hp.K_le hz h x).1) (fun x => (hp.K_le hz h x).2) (by simpa using i1)
    obtain ⟨b1, -, -⟩ := l1_bound (f := q) (fun x => (hp.K_le hz h x).1) (fun x => (hp.K_le hz h x).2)
      (by simpa [abs_of_nonneg (hq.nonneg _)] using hq.hasSum_one.summable)
    simp only [mul_one] at a3
    have hcα : |c * α ^ j| ≤ 1 := by
      rw [abs_of_nonneg (mul_nonneg hc.1 (pow_nonneg hα0 j))]
      exact mul_le_one₀ hc.2 (pow_nonneg hα0 j) (pow_le_one₀ hα0 hα1)
    have h1 (y : ℕ) : V (j + 1) y - c * α ^ (j + 1) * q y =
        ∑' x, (V j x - c * α ^ j * q x) * K p z h x y + c * α ^ j * (∑' x, q x * K p z h x y - α * q y) := by
      have h2 := (a1 y).hasSum.add ((b1 y).hasSum.mul_left (c * α ^ j))
      have h3 : ∑' x, V j x * K p z h x y = ∑' x, (V j x - c * α ^ j * q x) * K p z h x y + c * α ^ j * ∑' x, q x * K p z h x y := by
        rw [← h2.tsum_eq]; exact tsum_congr fun x => by ring
      rw [hV, h3, pow_succ]; ring
    have h2 (y : ℕ) : |V (j + 1) y - c * α ^ (j + 1) * q y| ≤
        |∑' x, (V j x - c * α ^ j * q x) * K p z h x y| + |∑' x, q x * K p z h x y - α * q y| := by
      rw [h1]
      refine (abs_add_le _ _).trans (add_le_add le_rfl ?_)
      rw [abs_mul]; exact mul_le_of_le_one_left (abs_nonneg _) hcα
    have h3 := Summable.of_nonneg_of_le (fun y => abs_nonneg _) h2 (a2.add r1)
    refine ⟨h3, (h3.tsum_le_tsum h2 (a2.add r1)).trans ?_⟩
    rw [a2.tsum_add r1]; push_cast; linarith

end

/-! ### The queue -/

section
variable {Ω : Type*} {mΩ : MeasurableSpace Ω} {P : Measure Ω} [IsProbabilityMeasure P]

/-- The events that depend on the process up to the time `s`. -/
def past (X : ℝ≥0 → Ω → ℕ) (s : ℝ≥0) : MeasurableSpace Ω := ⨆ u : Iic s, MeasurableSpace.comap (X u) ⊤

/-- `X t` is the number of customers at time `t` in an M/M/1 queue with arrival rate `l` and service rate `m`: the paths are right-continuous with limits
from the left, and `X` is a Markov process with a transition function which has the birth rate `l` and the death rate `m`. -/
structure IsMM1Queue (X : ℝ≥0 → Ω → ℕ) (p : ℝ≥0 → ℕ → ℕ → ℝ) (l m : ℝ≥0) (P : Measure Ω) : Prop where
  measurable : ∀ t, Measurable (X t)
  cadlag : ∀ ω, IsCadlag fun t => X t ω
  transition : IsTransition p l m
  markov : ∀ (s h : ℝ≥0) (A : Set Ω), MeasurableSet[past X s] A → ∀ x y,
    P.real (A ∩ X s ⁻¹' {x} ∩ X (s + h) ⁻¹' {y}) = P.real (A ∩ X s ⁻¹' {x}) * p h x y

variable {X : ℝ≥0 → Ω → ℕ} {p : ℝ≥0 → ℕ → ℕ → ℝ} {l m : ℝ≥0}

theorem past_mono {s t : ℝ≥0} (h : s ≤ t) : past X s ≤ past X t :=
  iSup_le fun u => le_iSup (fun u : Iic t => MeasurableSpace.comap (X u) ⊤) ⟨u, u.2.trans h⟩

theorem measurable_past {u s : ℝ≥0} (h : u ≤ s) : Measurable[past X s] (X u) :=
  Measurable.of_comap_le (le_iSup (fun u : Iic s => MeasurableSpace.comap (X u) ⊤) ⟨u, h⟩)

theorem past_le (hX : ∀ t, Measurable (X t)) (s : ℝ≥0) : past X s ≤ mΩ := iSup_le fun u => (hX u).comap_le

theorem measurable_steps (s : ℝ≥0) {h t : ℝ≥0} {j : ℕ} (hj : j * h ≤ t) : Measurable[past X (s + t)] fun ω => steps (fun u => X u ω) s h j := by
  refine Finset.measurable_sum _ fun i hi => ?_
  have hi' := Finset.mem_range.1 hi
  have h1 : ((i + 1 : ℕ) : ℝ≥0) * h ≤ t := (mul_le_mul_left (by exact_mod_cast hi') h).trans hj
  have h2 : (i : ℝ≥0) * h ≤ t := (mul_le_mul_left (by exact_mod_cast hi'.le) h).trans hj
  exact Measurable.ite (measurableSet_lt (measurable_past (by gcongr)) (measurable_past (by gcongr))) measurable_const measurable_const

theorem measurable_dep (hX : ∀ ω, IsCadlag fun t => X t ω) (s t : ℝ≥0) :
    Measurable[past X (s + t)] fun ω => dep (fun u => X u ω) s (s + t) := by
  refine @measurable_of_tendsto_metrizable _ _ (past X (s + t)) _ _ _ _ (fun n ω => steps (fun u => X u ω) s (t / n) n) _ (fun n => ?_) ?_
  · refine measurable_steps s ?_
    rcases Nat.eq_zero_or_pos n with h | h
    · simp [h]
    · exact (mul_div_cancel₀ _ (by exact_mod_cast h.ne')).le
  · rw [tendsto_pi_nhds]
    exact fun ω => tendsto_const_nhds.congr' ((eventually_steps (hX ω) s t).2.mono fun n hn => hn.symm)

theorem hasSum_fibre {Y : Ω → ℕ} (hY : Measurable Y) {A : Set Ω} (hA : MeasurableSet A) {f : Ω → ℝ} (hf : Integrable f P) :
    HasSum (fun k => ∫ ω in A ∩ Y ⁻¹' {k}, f ω ∂P) (∫ ω in A, f ω ∂P) := by
  have h1 := hasSum_integral_iUnion (μ := P) (f := f) (s := fun k => A ∩ Y ⁻¹' {k}) (fun k => hA.inter (hY (measurableSet_singleton k)))
    (fun i j hij => disjoint_left.2 fun ω h1 h2 => hij (h1.2.symm.trans h2.2)) hf.integrableOn
  rwa [← inter_iUnion, ← preimage_iUnion, iUnion_of_singleton, preimage_univ, inter_univ] at h1

theorem hasSum_fibre_real {Y : Ω → ℕ} (hY : Measurable Y) {A : Set Ω} (hA : MeasurableSet A) :
    HasSum (fun k => P.real (A ∩ Y ⁻¹' {k})) (P.real A) := by
  simpa using hasSum_fibre (P := P) hY hA (integrable_const (1 : ℝ))

/-- The Markov property for functions of the past. -/
theorem IsMM1Queue.step (hX : IsMM1Queue X p l m P) {s : ℝ≥0} {W : Ω → ℝ} (hW : Measurable[past X s] W) (h : ℝ≥0) (x y : ℕ) :
    ∫ ω in X s ⁻¹' {x} ∩ X (s + h) ⁻¹' {y}, W ω ∂P = (∫ ω in X s ⁻¹' {x}, W ω ∂P) * p h x y := by
  have hm := past_le hX.measurable s
  have e : (P.restrict (X s ⁻¹' {x} ∩ X (s + h) ⁻¹' {y})).trim hm = ENNReal.ofReal (p h x y) • (P.restrict (X s ⁻¹' {x})).trim hm := by
    refine @Measure.ext _ (past X s) _ _ fun A hA => ?_
    rw [Measure.smul_apply, trim_measurableSet_eq hm hA, trim_measurableSet_eq hm hA, Measure.restrict_apply (hm A hA), Measure.restrict_apply (hm A hA),
      ← inter_assoc, smul_eq_mul, ← ofReal_measureReal, ← ofReal_measureReal, hX.markov s h A hA, mul_comm,
      ENNReal.ofReal_mul (hX.transition.nonneg _ _ _)]
  rw [integral_trim hm hW.stronglyMeasurable, e, integral_smul_measure, ← integral_trim hm hW.stronglyMeasurable,
    ENNReal.toReal_ofReal (hX.transition.nonneg _ _ _), smul_eq_mul, mul_comm]

theorem IsMM1Queue.pgf (hX : IsMM1Queue X p l m P) {q : ℕ → ℝ} (hq : IsStationary p q) {s t : ℝ≥0} (ht : 0 < t) {A : Set Ω}
    (hA : MeasurableSet[past X s] A) {c : ℝ} (hc : c ∈ Icc (0 : ℝ) 1) (hAc : ∀ x, P.real (A ∩ X s ⁻¹' {x}) = c * q x) {z : ℝ}
    (hz : z ∈ Ioo (0 : ℝ) 1) (y : ℕ) :
    ∫ ω in A ∩ X (s + t) ⁻¹' {y}, z ^ dep (fun u => X u ω) s (s + t) ∂P = c * Real.exp (l * t * (z - 1)) * q y := by
  have hp := hX.transition
  have hm0 := past_le hX.measurable s
  have hz1 (k : ℕ) : ‖z ^ k‖ ≤ 1 := by
    rw [norm_pow, Real.norm_of_nonneg hz.1.le]; exact pow_le_one₀ hz.1.le hz.2.le
  let W (h : ℝ≥0) (j : ℕ) (ω : Ω) : ℝ := A.indicator (fun ω => z ^ steps (fun u => X u ω) s h j) ω
  have hWm (h : ℝ≥0) (j : ℕ) : Measurable[past X (s + j * h)] (W h j) := by
    refine Measurable.indicator ?_ (past_mono le_self_add A hA)
    exact (measurable_of_countable fun k : ℕ => z ^ k).comp (measurable_steps s le_rfl)
  have hWb (h : ℝ≥0) (j : ℕ) (ω : Ω) : ‖W h j ω‖ ≤ 1 := (norm_indicator_le_norm_self _ _).trans (hz1 _)
  have hWi (h : ℝ≥0) (j : ℕ) : Integrable (W h j) P :=
    Integrable.of_bound ((hWm h j).mono (past_le hX.measurable _) le_rfl).aestronglyMeasurable 1 (.of_forall (hWb h j))
  have hWint (h : ℝ≥0) (j : ℕ) (u : ℝ≥0) (y : ℕ) :
      ∫ ω in X u ⁻¹' {y}, W h j ω ∂P = ∫ ω in A ∩ X u ⁻¹' {y}, z ^ steps (fun u => X u ω) s h j ∂P := by
    rw [setIntegral_indicator (hm0 A hA), inter_comm]
  let V (h : ℝ≥0) (j y : ℕ) : ℝ := ∫ ω in X (s + j * h) ⁻¹' {y}, W h j ω ∂P
  have hV0 (h : ℝ≥0) (y : ℕ) : V h 0 y = c * q y := by
    have h1 : s + ((0 : ℕ) : ℝ≥0) * h = s := by simp
    simp only [V, hWint, h1]
    rw [← hAc]; simp [steps]
  have hVs (h : ℝ≥0) (j y : ℕ) : V h (j + 1) y = ∑' x, V h j x * K p z h x y := by
    have h0 : s + ((j + 1 : ℕ) : ℝ≥0) * h = s + j * h + h := by push_cast; ring
    have h1 := hasSum_fibre (P := P) (hX.measurable (s + j * h)) (hX.measurable (s + (j + 1 : ℕ) * h) (measurableSet_singleton y)) (hWi h (j + 1))
    refine h1.tsum_eq.symm.trans (tsum_congr fun x => ?_)
    have h2 : ∀ ω ∈ X (s + (j + 1 : ℕ) * h) ⁻¹' {y} ∩ X (s + j * h) ⁻¹' {x}, W h (j + 1) ω = (if y < x then z else 1) * W h j ω := by
      rintro ω ⟨e1, e2⟩
      have e1' : X (s + (j + 1 : ℕ) * h) ω = y := e1
      have e2' : X (s + j * h) ω = x := e2
      have e3 : steps (fun u => X u ω) s h (j + 1) = steps (fun u => X u ω) s h j + if y < x then 1 else 0 := by
        rw [steps, Finset.sum_range_succ, e1', e2']; rfl
      by_cases hω : ω ∈ A
      · simp only [W, indicator_of_mem hω, e3, pow_add]
        split_ifs <;> simp [mul_comm]
      · simp [W, indicator_of_notMem hω]
    rw [setIntegral_congr_fun ((hX.measurable _ (measurableSet_singleton y)).inter (hX.measurable _ (measurableSet_singleton x))) h2,
      integral_const_mul, inter_comm, h0, hX.step (hWm h j), K]
    ring
  -- the limit of the discrete approximations
  have hlim1 : Tendsto (fun n : ℕ => V (t / (n + 1 : ℕ)) (n + 1) y) atTop
      (𝓝 (∫ ω in A ∩ X (s + t) ⁻¹' {y}, z ^ dep (fun u => X u ω) s (s + t) ∂P)) := by
    have e (n : ℕ) : s + ((n + 1 : ℕ) : ℝ≥0) * (t / (n + 1 : ℕ)) = s + t := by rw [mul_div_cancel₀]; positivity
    simp only [V, hWint, e]
    refine tendsto_integral_of_dominated_convergence (fun _ => 1) (fun n => ?_) (integrable_const _) (fun n => .of_forall fun ω => hz1 _)
      (.of_forall fun ω => ?_)
    · have h1 := (measurable_steps (X := X) s (h := t / (n + 1 : ℕ)) (j := n + 1) le_rfl).mono (past_le hX.measurable _) le_rfl
      exact ((measurable_of_countable fun k : ℕ => z ^ k).comp h1).aestronglyMeasurable
    · refine tendsto_const_nhds.congr' ?_
      filter_upwards [(tendsto_add_atTop_nat 1).eventually (eventually_steps (hX.cadlag ω) s t).2] with n hn
      rw [hn]
  have hlim2 : Tendsto (fun n : ℕ => V (t / (n + 1 : ℕ)) (n + 1) y) atTop (𝓝 (c * Real.exp (l * t * (z - 1)) * q y)) := by
    rw [tendsto_iff_norm_sub_tendsto_zero]
    refine squeeze_zero (fun _ => norm_nonneg _) (fun n => ?_) (hp.tendsto_err l.2 m.2 hq z ht)
    obtain ⟨h1, h2⟩ := hp.iterate l.2 m.2 hq hz (h := t / (n + 1 : ℕ)) (by positivity) hc (hV0 _) (hVs _) (n + 1)
    have h3 := h1.le_tsum y fun _ _ => abs_nonneg _
    have h4 : Real.exp (l * (t / (n + 1 : ℕ) : ℝ≥0) * (z - 1)) ^ (n + 1) = Real.exp (l * t * (z - 1)) := by
      rw [← Real.exp_nat_mul]; congr 1; push_cast; field_simp
    rw [h4] at h3
    exact h3.trans (h2.trans_eq' (by rw [h4]))
  exact tendsto_nhds_unique hlim1 hlim2

/-- If the past event `A` is independent of `X s` then the number of departures in `(s, s + t]` has a Poisson distribution, and `A`, this
number and `X (s + t)` are independent. -/
theorem IsMM1Queue.block (hX : IsMM1Queue X p l m P) {q : ℕ → ℝ} (hq : IsStationary p q) (s t : ℝ≥0) {A : Set Ω}
    (hA : MeasurableSet[past X s] A) {c : ℝ} (hc : c ∈ Icc (0 : ℝ) 1) (hAc : ∀ x, P.real (A ∩ X s ⁻¹' {x}) = c * q x) (k y : ℕ) :
    P.real (A ∩ (fun ω => dep (fun u => X u ω) s (s + t)) ⁻¹' {k} ∩ X (s + t) ⁻¹' {y}) = c * (poissonMeasure (l * t)).real {k} * q y := by
  rcases eq_or_ne t 0 with rfl | ht
  · have h1 : ∀ ω, dep (fun u => X u ω) s (s + 0) = 0 := fun ω => by simp [dep]
    simp only [h1, mul_zero, poissonMeasure_real_singleton]
    rcases Nat.eq_zero_or_pos k with rfl | hk
    · simpa using hAc y
    · rw [preimage_const_of_notMem (by simpa using hk.ne)]; simp [hk.ne']
  have ht0 : 0 < t := pos_iff_ne_zero.2 ht
  have hdm := (measurable_dep hX.cadlag s t).mono (past_le hX.measurable _) le_rfl
  have hB := ((past_le hX.measurable s) A hA).inter (hX.measurable (s + t) (measurableSet_singleton y))
  have hcomm (k : ℕ) : A ∩ (fun ω => dep (fun u => X u ω) s (s + t)) ⁻¹' {k} ∩ X (s + t) ⁻¹' {y} =
      A ∩ X (s + t) ⁻¹' {y} ∩ (fun ω => dep (fun u => X u ω) s (s + t)) ⁻¹' {k} := inter_right_comm _ _ _
  have h1 : (fun k => P.real (A ∩ X (s + t) ⁻¹' {y} ∩ (fun ω => dep (fun u => X u ω) s (s + t)) ⁻¹' {k})) =
      fun k => c * q y * (poissonMeasure (l * t)).real {k} := by
    have hpo : HasSum (fun k => (poissonMeasure (l * t)).real {k}) 1 := by
      simpa only [poissonMeasure_real_singleton] using hasSum_one_poissonMeasure (l * t)
    refine coeff_eq ?_ ?_ fun z hz => ?_
    · exact (hasSum_fibre_real (P := P) hdm hB).summable.congr fun k => (abs_of_nonneg measureReal_nonneg).symm
    · exact (hpo.summable.mul_left (c * q y)).abs
    · have h2 : Integrable (fun ω => z ^ dep (fun u => X u ω) s (s + t)) P :=
        Integrable.of_bound ((measurable_of_countable fun k : ℕ => z ^ k).comp hdm).aestronglyMeasurable 1 (.of_forall fun ω => by
          rw [norm_pow, Real.norm_of_nonneg hz.1.le]; exact pow_le_one₀ hz.1.le hz.2.le)
      have h3 := hasSum_fibre (P := P) hdm hB h2
      rw [hX.pgf hq ht0 hA hc hAc hz] at h3
      have h4 : ∑' k, P.real (A ∩ X (s + t) ⁻¹' {y} ∩ (fun ω => dep (fun u => X u ω) s (s + t)) ⁻¹' {k}) * z ^ k =
          c * Real.exp (l * t * (z - 1)) * q y := by
        rw [← h3.tsum_eq]
        refine tsum_congr fun k => ?_
        rw [setIntegral_congr_fun (g := fun _ => z ^ k) (hB.inter (hdm (measurableSet_singleton k))) fun ω hω => by
          have : dep (fun u => X u ω) s (s + t) = k := hω.2
          simp only [this]]
        simp
      rw [h4]
      have h5 := (NormedSpace.expSeries_div_hasSum_exp (l * t * z : ℝ)).mul_left (c * q y * Real.exp (-(l * t)))
      rw [← Real.exp_eq_exp_ℝ] at h5
      have h6 : c * q y * Real.exp (-(l * t)) * Real.exp (l * t * z) = c * Real.exp (l * t * (z - 1)) * q y := by
        rw [show (l * t * (z - 1) : ℝ) = -(l * t) + l * t * z by ring, Real.exp_add]; ring
      rw [← h6, ← h5.tsum_eq]
      refine tsum_congr fun k => ?_
      rw [poissonMeasure_real_singleton]; push_cast; rw [mul_pow (_ * _)]; ring
  rw [hcomm, congrFun h1 k]; ring

/-- The joint distribution of the numbers of departures in consecutive intervals and of the queue length at the end. -/
theorem IsMM1Queue.joint (hX : IsMM1Queue X p l m P) {q : ℕ → ℝ} (hq : IsStationary p q) (hXq : ∀ t x, P.real (X t ⁻¹' {x}) = q x)
    {τ : ℕ → ℝ≥0} (hτ : Monotone τ) (k : ℕ → ℕ) (n : ℕ) :
    MeasurableSet[past X (τ n)] (⋂ i ∈ Finset.range n, (fun ω => dep (fun u => X u ω) (τ i) (τ (i + 1))) ⁻¹' {k i}) ∧
    ∀ y, P.real ((⋂ i ∈ Finset.range n, (fun ω => dep (fun u => X u ω) (τ i) (τ (i + 1))) ⁻¹' {k i}) ∩ X (τ n) ⁻¹' {y}) =
      (∏ i ∈ Finset.range n, (poissonMeasure (l * (τ (i + 1) - τ i))).real {k i}) * q y := by
  induction n with
  | zero => simp [hXq]
  | succ n ih =>
    have h1 : τ n + (τ (n + 1) - τ n) = τ (n + 1) := add_tsub_cancel_of_le (hτ n.le_succ)
    have h2 := measurable_dep hX.cadlag (τ n) (τ (n + 1) - τ n)
    have h3 := hX.block hq (τ n) (τ (n + 1) - τ n) ih.1 (c := ∏ i ∈ Finset.range n, (poissonMeasure (l * (τ (i + 1) - τ i))).real {k i})
      ⟨Finset.prod_nonneg fun _ _ => measureReal_nonneg, Finset.prod_le_one₀ (fun _ _ => measureReal_nonneg) fun _ _ => measureReal_le_one⟩ ih.2 (k n)
    rw [h1] at h2 h3
    have h4 : ⋂ i ∈ Finset.range (n + 1), (fun ω => dep (fun u => X u ω) (τ i) (τ (i + 1))) ⁻¹' {k i} =
        (⋂ i ∈ Finset.range n, (fun ω => dep (fun u => X u ω) (τ i) (τ (i + 1))) ⁻¹' {k i}) ∩
          (fun ω => dep (fun u => X u ω) (τ n) (τ (n + 1))) ⁻¹' {k n} := by
      rw [Finset.range_add_one, Finset.set_biInter_insert, inter_comm]
    rw [h4, Finset.prod_range_succ]
    exact ⟨(past_mono (hτ n.le_succ) _ ih.1).inter (h2 (measurableSet_singleton _)), h3⟩

/-- The number of departures in `(0, t]`. -/
noncomputable def departures (X : ℝ≥0 → Ω → ℕ) (t : ℝ≥0) (ω : Ω) : ℕ := dep (fun u => X u ω) 0 t

theorem departures_sub {ω : Ω} (hX : IsCadlag fun t => X t ω) {s t : ℝ≥0} (h : s ≤ t) :
    departures X t ω = departures X s ω + dep (fun u => X u ω) s t := by
  have h1 := (eventually_steps hX 0 s).1
  have h2 := (eventually_steps hX s (t - s)).1
  rw [zero_add] at h1
  rw [add_tsub_cancel_of_le h] at h2
  exact (dep_add (zero_le) h h1 h2).2

theorem stationary_law (hX : IsMM1Queue X p l m P) (hs : ∀ t, P.map (X t) = P.map (X 0)) :
    (∀ t x, P.real (X t ⁻¹' {x}) = P.real (X 0 ⁻¹' {x})) ∧ IsStationary p fun x => P.real (X 0 ⁻¹' {x}) := by
  have h1 (t : ℝ≥0) (x : ℕ) : P.real (X t ⁻¹' {x}) = P.real (X 0 ⁻¹' {x}) := by
    rw [← map_measureReal_apply (hX.measurable t) (measurableSet_singleton x), hs,
      map_measureReal_apply (hX.measurable 0) (measurableSet_singleton x)]
  refine ⟨h1, fun x => measureReal_nonneg, ?_, fun h y => ?_⟩
  · simpa using hasSum_fibre_real (P := P) (hX.measurable 0) MeasurableSet.univ
  · have h2 := hasSum_fibre_real (P := P) (hX.measurable 0) (hX.measurable (0 + h) (measurableSet_singleton y))
    rw [h1] at h2
    refine h2.congr_fun fun x => ?_
    have h3 := hX.markov 0 h univ MeasurableSet.univ x y
    rw [univ_inter] at h3
    rw [← h3, inter_comm]

set_option maxHeartbeats 1000000 in
/-- Q4998912, **Burke's theorem**: let `X` be the number of customers in a stationary M/M/1 queue with arrival rate `l` and service rate `m`. Then the
departures form a Poisson process with rate `l`: the numbers of departures in disjoint time intervals are independent, and the number of departures in
`(s, t]` has the Poisson distribution with mean `l (t - s)`. Moreover, for every `t`, the number of customers at time `t` is independent of
the process of the departures up to the time `t`. -/
theorem burke (hX : IsMM1Queue X p l m P) (hs : ∀ t, P.map (X t) = P.map (X 0)) :
    (∀ ω, departures X 0 ω = 0) ∧ (∀ ω, Monotone fun t => departures X t ω) ∧
    HasIndepIncrements (departures X) P ∧
    (∀ s t, s ≤ t → P.map (fun ω => departures X t ω - departures X s ω) = poissonMeasure (l * (t - s))) ∧
    ∀ t, IndepFun (X t) (fun ω (u : Iic t) => departures X u ω) P := by
  obtain ⟨hXq, hq⟩ := stationary_law hX hs
  have hsub {s t : ℝ≥0} (h : s ≤ t) (ω : Ω) : departures X t ω - departures X s ω = dep (fun u => X u ω) s t := by
    rw [departures_sub (hX.cadlag ω) h, Nat.add_sub_cancel_left]
  have hdm {s t : ℝ≥0} (h : s ≤ t) : Measurable fun ω => dep (fun u => X u ω) s t := by
    have := (measurable_dep hX.cadlag s (t - s)).mono (past_le hX.measurable _) le_rfl
    rwa [add_tsub_cancel_of_le h] at this
  have h0 (ω : Ω) : departures X 0 ω = 0 := by simp [departures, dep]
  have hDm (t : ℝ≥0) : Measurable (departures X t) := hdm zero_le
  -- the joint distribution of the increments
  have hsum {τ : ℕ → ℝ≥0} (hτ : Monotone τ) (k : ℕ → ℕ) (n : ℕ) :
      P.real (⋂ i ∈ Finset.range n, (fun ω => dep (fun u => X u ω) (τ i) (τ (i + 1))) ⁻¹' {k i}) =
        ∏ i ∈ Finset.range n, (poissonMeasure (l * (τ (i + 1) - τ i))).real {k i} := by
    obtain ⟨h1, h2⟩ := hX.joint hq hXq hτ k n
    have h3 := hasSum_fibre_real (P := P) (hX.measurable (τ n)) (past_le hX.measurable _ _ h1)
    simp only [h2] at h3
    have h4 := hq.hasSum_one.mul_left (∏ i ∈ Finset.range n, (poissonMeasure (l * (τ (i + 1) - τ i))).real {k i})
    rw [mul_one] at h4
    exact h3.unique h4
  have hlaw {s t : ℝ≥0} (h : s ≤ t) : P.map (fun ω => dep (fun u => X u ω) s t) = poissonMeasure (l * (t - s)) := by
    refine Measure.ext_of_singleton fun k => ?_
    have h1 := hsum (τ := fun i => if i = 0 then s else t) (fun i j hij => by
      dsimp only; split_ifs <;> first | exact le_rfl | exact h | omega) (fun _ => k) 1
    simp only [Finset.range_one, Finset.mem_singleton, iInter_iInter_eq_left, Finset.prod_singleton, if_true, zero_add, one_ne_zero, if_false] at h1
    rw [← ofReal_measureReal, map_measureReal_apply (hdm h) (measurableSet_singleton k), h1, ofReal_measureReal]
  -- the vector of the increments
  have hvec {τ : ℕ → ℝ≥0} (hτ : Monotone τ) (n : ℕ) (v : Fin n → ℕ) :
      (fun ω (i : Fin n) => dep (fun u => X u ω) (τ i) (τ (i + 1))) ⁻¹' {v} =
        ⋂ i ∈ Finset.range n, (fun ω => dep (fun u => X u ω) (τ i) (τ (i + 1))) ⁻¹' {(if h : i < n then v ⟨i, h⟩ else 0 : ℕ)} := by
    ext ω
    simp only [mem_preimage, mem_singleton_iff, funext_iff, mem_iInter, Finset.mem_range]
    exact ⟨fun h i hi => by rw [dif_pos hi]; exact h ⟨i, hi⟩, fun h i => by have := h i i.2; rwa [dif_pos i.2] at this⟩
  have hvm {τ : ℕ → ℝ≥0} (hτ : Monotone τ) (n : ℕ) : Measurable fun ω (i : Fin n) => dep (fun u => X u ω) (τ i) (τ (i + 1)) :=
    measurable_pi_iff.2 fun i => hdm (s := τ i) (t := τ (i + 1)) (hτ (Nat.le_succ _))
  refine ⟨h0, fun ω s t h => ?_, ?_, fun s t h => ?_, fun t => ?_⟩
  · change departures X s ω ≤ departures X t ω
    rw [departures_sub (hX.cadlag ω) h]; exact Nat.le_add_right _ _
  · refine HasIndepIncrements.of_nat fun τ hτ _ => ?_
    have e : (fun (i : ℕ) ω => departures X (τ (i + 1)) ω - departures X (τ i) ω) = fun i ω => dep (fun u => X u ω) (τ i) (τ (i + 1)) :=
      funext fun i => funext fun ω => hsub (hτ i.le_succ) ω
    rw [e]
    have hfin (n : ℕ) : iIndepFun (fun (i : Fin n) ω => dep (fun u => X u ω) (τ i) (τ (i + 1))) P := by
      rw [iIndepFun_iff_map_fun_eq_pi_map fun i => (hdm (hτ (Nat.le_succ _))).aemeasurable]
      refine Measure.ext_of_singleton fun v => ?_
      rw [Measure.pi_singleton, ← ofReal_measureReal, map_measureReal_apply (hvm hτ n) (measurableSet_singleton v), hvec hτ n v, hsum hτ,
        ENNReal.ofReal_prod_of_nonneg fun _ _ => measureReal_nonneg, Finset.prod_range]
      refine Finset.prod_congr rfl fun i _ => ?_
      rw [ofReal_measureReal, dif_pos i.2, hlaw (hτ (Nat.le_succ i))]
    refine iIndepFun_iff_finset.2 fun S => ?_
    have h1 : ∀ x : S, (x : ℕ) < S.sup id + 1 := fun x => Nat.lt_succ_of_le (Finset.le_sup (f := id) x.2)
    let g : S → Fin (S.sup id + 1) := fun x => ⟨x, h1 x⟩
    have hg : Function.Injective g := fun x y hxy => Subtype.ext (Fin.mk.inj hxy)
    have h2 := (hfin (S.sup id + 1)).precomp hg
    exact h2
  · simp only [hsub h]; exact hlaw h
  · -- a monotone sequence through finitely many times
    have hseq : ∀ S : Finset ℝ≥0, ∀ t, (∀ u ∈ S, u ≤ t) → ∃ (n : ℕ) (τ : ℕ → ℝ≥0), Monotone τ ∧ τ 0 = 0 ∧ τ n = t ∧ ∀ u ∈ S, ∃ j ≤ n, τ j = u := by
      intro S
      induction S using Finset.induction_on_max with
      | empty =>
        intro t _
        exact ⟨1, fun i => if i = 0 then 0 else t, fun i j hij => by dsimp only; split_ifs <;> first | exact le_rfl | exact zero_le | omega,
          by simp, by simp, by simp⟩
      | insert a S haS ih =>
        intro t ht
        obtain ⟨n, τ, h1, h2, h3, h4⟩ := ih a fun u hu => (haS u hu).le
        have hat : a ≤ t := ht a (Finset.mem_insert_self _ _)
        refine ⟨n + 1, fun i => if i ≤ n then τ i else t, fun i j hij => ?_, by simp [h2], by simp, fun u hu => ?_⟩
        · dsimp only
          split_ifs
          · exact h1 hij
          · exact (h1 ‹i ≤ n›).trans (h3.le.trans hat)
          · omega
          · exact le_rfl
        · rcases Finset.mem_insert.1 hu with rfl | hu
          · exact ⟨n, by omega, by simp [h3]⟩
          · obtain ⟨j, hj, h5⟩ := h4 u hu
            exact ⟨j, by omega, by simp [hj, h5]⟩
    refine IndepFun.indepFun_process (hX.measurable t) (fun u => hDm u) fun I => ?_
    obtain ⟨n, τ, hτ, hτ0, hτn, hτI⟩ := hseq (I.image Subtype.val) t fun u hu => by
      obtain ⟨v, -, rfl⟩ := Finset.mem_image.1 hu; exact v.2
    have h1 : IndepFun (X t) (fun ω (i : Fin n) => dep (fun u => X u ω) (τ i) (τ (i + 1))) P := by
      rw [indepFun_iff_map_prod_eq_prod_map_map (hX.measurable t).aemeasurable (hvm hτ n).aemeasurable]
      refine Measure.ext_of_singleton fun a => ?_
      obtain ⟨y, v⟩ := a
      have e : (fun ω => (X t ω, fun i : Fin n => dep (fun u => X u ω) (τ i) (τ (i + 1)))) ⁻¹' {(y, v)} =
          (fun ω (i : Fin n) => dep (fun u => X u ω) (τ i) (τ (i + 1))) ⁻¹' {v} ∩ X t ⁻¹' {y} := by
        ext ω; simp only [mem_preimage, mem_singleton_iff, Prod.mk.injEq, mem_inter_iff]; exact and_comm
      have h2 := (hX.joint hq hXq hτ (fun i => if h : i < n then v ⟨i, h⟩ else 0) n).2 y
      rw [← hsum hτ, ← hvec hτ n v, hτn, ← hXq t, ← e] at h2
      rw [← singleton_prod_singleton, Measure.prod_prod, singleton_prod_singleton,
        Measure.map_apply ((hX.measurable t).prodMk (hvm hτ n)) (measurableSet_singleton _),
        Measure.map_apply (hX.measurable t) (measurableSet_singleton _), Measure.map_apply (hvm hτ n) (measurableSet_singleton _),
        ← ofReal_measureReal, h2, ENNReal.ofReal_mul measureReal_nonneg, ofReal_measureReal, ofReal_measureReal, mul_comm]
    choose! j hj1 hj2 using hτI
    have h2 (ω : Ω) (i : ℕ) (hi : i ≤ n) :
        departures X (τ i) ω = ∑ r : Fin n, if (r : ℕ) < i then dep (fun u => X u ω) (τ r) (τ (r + 1)) else 0 := by
      rw [Fin.sum_univ_eq_sum_range (fun r => if r < i then dep (fun u => X u ω) (τ r) (τ (r + 1)) else 0) n]
      induction i with
      | zero => simp [hτ0, h0]
      | succ i ih =>
        rw [departures_sub (hX.cadlag ω) (hτ i.le_succ), ih (by omega)]
        have h3 : ∀ r, (if r < i + 1 then dep (fun u => X u ω) (τ r) (τ (r + 1)) else 0) =
            (if r < i then dep (fun u => X u ω) (τ r) (τ (r + 1)) else 0) + if r = i then dep (fun u => X u ω) (τ i) (τ (i + 1)) else 0 := by
          intro r
          rcases lt_trichotomy r i with h | h | h
          · rw [if_pos (by omega), if_pos h, if_neg (by omega), add_zero]
          · subst h; simp
          · rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]
        simp only [h3, Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.mem_range, if_pos (show i < n by omega)]
    let g : (Fin n → ℕ) → I → ℕ := fun v u => ∑ r : Fin n, if (r : ℕ) < j (u : Iic t) then v r else 0
    have h3 : (fun ω (u : I) => departures X ((u : Iic t) : ℝ≥0) ω) = g ∘ fun ω (i : Fin n) => dep (fun u => X u ω) (τ i) (τ (i + 1)) := by
      funext ω u
      have hu : ((u : Iic t) : ℝ≥0) ∈ I.image Subtype.val := Finset.mem_image_of_mem _ u.2
      change departures X ((u : Iic t) : ℝ≥0) ω = _
      conv_lhs => rw [← hj2 _ hu]
      exact h2 ω _ (hj1 _ hu)
    rw [h3]
    exact h1.comp measurable_id (measurable_of_countable g)

end

end Thousand.Burke
