import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Topology.Algebra.InfiniteSum.NatInt
import Mathlib.Topology.Instances.EReal.Lemmas
import Mathlib.Topology.Order.LiminfLimsup
import Mathlib.Analysis.Normed.Group.InfiniteSum
import Mathlib.Data.Nat.Nth
import Mathlib.Order.Filter.AtTopBot.Archimedean

/-! # The Riemann series theorem

The rearrangement takes the next nonnegative term as long as the partial sum is at most a threshold, and
the next negative term otherwise. The threshold `t j d` may depend on the number `j` of negative terms
used so far and on the last choice `d` (`true` for a nonnegative term). -/

open Filter Topology Finset

namespace Thousand.RiemannSeries

/-- The permutation that interleaves the elements of `P` and of its complement as told by `c`. -/
lemma bijective_interleave {P : ℕ → Prop} [DecidablePred P] (hP : {n | P n}.Infinite)
    (hN : {n | ¬ P n}.Infinite) {c : ℕ → Prop} [DecidablePred c] (hc : {n | c n}.Infinite)
    (hc' : {n | ¬ c n}.Infinite) :
    Function.Bijective fun n => if c n then Nat.nth P (Nat.count c n)
      else Nat.nth (fun n => ¬ P n) (Nat.count (fun n => ¬ c n) n) := by
  constructor
  · intro a b hab
    simp only at hab
    by_cases ha : c a <;> by_cases hb : c b
    · simp only [ha, hb, if_true] at hab
      exact Nat.count_injective ha hb (Nat.nth_injective hP hab)
    · simp only [ha, hb, if_true, if_false] at hab
      exact absurd (hab ▸ Nat.nth_mem_of_infinite hP _) (Nat.nth_mem_of_infinite hN _)
    · simp only [ha, hb, if_true, if_false] at hab
      exact absurd (hab ▸ Nat.nth_mem_of_infinite hP _) (Nat.nth_mem_of_infinite hN _)
    · simp only [ha, hb, if_false] at hab
      exact Nat.count_injective (p := fun n => ¬ c n) ha hb (Nat.nth_injective hN hab)
  · intro k
    by_cases hk : P k
    · refine ⟨Nat.nth c (Nat.count P k), ?_⟩
      simp only [Nat.nth_mem_of_infinite hc, if_true, Nat.count_nth_of_infinite hc, Nat.nth_count hk]
    · refine ⟨Nat.nth (fun n => ¬ c n) (Nat.count (fun n => ¬ P n) k), ?_⟩
      have h1 := Nat.nth_mem_of_infinite hc' (Nat.count (fun n => ¬ P n) k)
      simp only [h1, if_false, Nat.count_nth_of_infinite hc', Nat.nth_count (p := fun n => ¬ P n) hk]

section Machine

variable (f : ℕ → ℝ) (t : ℕ → Bool → ℝ)

/-- State of the algorithm: numbers `i`, `j` of nonnegative and negative terms used, the partial sum `s`
and the last choice `d`. -/
structure State where
  i : ℕ
  j : ℕ
  s : ℝ
  d : Bool

/-- The `i`-th nonnegative term of the series. -/
noncomputable def pos (i : ℕ) : ℕ := Nat.nth (fun n => 0 ≤ f n) i

/-- The `j`-th negative term of the series. -/
noncomputable def neg (j : ℕ) : ℕ := Nat.nth (fun n => ¬ 0 ≤ f n) j

open Classical in
/-- One step of the algorithm. -/
noncomputable def step (x : State) : State :=
  if x.s ≤ t x.j x.d then ⟨x.i + 1, x.j, x.s + f (pos f x.i), true⟩
  else ⟨x.i, x.j + 1, x.s + f (neg f x.j), false⟩

/-- The state after `n` steps. -/
noncomputable def state (n : ℕ) : State := (step f t)^[n] ⟨0, 0, 0, true⟩

/-- At step `n` the next nonnegative term is taken. -/
def Up (n : ℕ) : Prop := (state f t n).s ≤ t (state f t n).j (state f t n).d

open Classical in
/-- The rearrangement. -/
noncomputable def perm (n : ℕ) : ℕ :=
  if Up f t n then pos f (Nat.count (Up f t) n) else neg f (Nat.count (fun n => ¬ Up f t n) n)

variable {f t}

lemma state_succ (n : ℕ) : state f t (n + 1) = step f t (state f t n) := Function.iterate_succ_apply' _ _ _

lemma state_up {n : ℕ} (h : Up f t n) : state f t (n + 1) =
    ⟨(state f t n).i + 1, (state f t n).j, (state f t n).s + f (pos f (state f t n).i), true⟩ := by
  rw [state_succ, step, if_pos (show _ ≤ _ from h)]

lemma state_down {n : ℕ} (h : ¬ Up f t n) : state f t (n + 1) =
    ⟨(state f t n).i, (state f t n).j + 1, (state f t n).s + f (neg f (state f t n).j), false⟩ := by
  rw [state_succ, step, if_neg (show ¬ _ ≤ _ from h)]

open Classical in
lemma state_count (n : ℕ) : (state f t n).i = Nat.count (Up f t) n ∧
    (state f t n).j = Nat.count (fun n => ¬ Up f t n) n := by
  induction n with
  | zero => simp [state]
  | succ n ih =>
    by_cases h : Up f t n
    · rw [state_up h]; simp [Nat.count_succ, h, ih.1, ih.2]
    · rw [state_down h]; simp [Nat.count_succ, h, ih.1, ih.2]

lemma s_succ (n : ℕ) : (state f t (n + 1)).s = (state f t n).s + f (perm f t n) := by
  by_cases h : Up f t n
  · rw [state_up h, perm, if_pos h, (state_count n).1]
  · rw [state_down h, perm, if_neg h, (state_count n).2]

lemma s_eq_sum (n : ℕ) : (state f t n).s = ∑ k ∈ range n, f (perm f t k) := by
  induction n with
  | zero => simp [state]
  | succ n ih => rw [s_succ, ih, sum_range_succ]

variable (hP : {n | 0 ≤ f n}.Infinite) (hN : {n | ¬ 0 ≤ f n}.Infinite)
  (hPs : Tendsto (fun n => ∑ i ∈ range n, f (pos f i)) atTop atTop)
  (hNs : Tendsto (fun n => ∑ i ∈ range n, f (neg f i)) atTop atBot)

include hP in
lemma perm_up {n : ℕ} (h : Up f t n) : 0 ≤ f (perm f t n) := by
  rw [perm, if_pos h]; exact Nat.nth_mem_of_infinite hP _

include hN in
lemma perm_down {n : ℕ} (h : ¬ Up f t n) : f (perm f t n) < 0 := by
  rw [perm, if_neg h]; exact not_le.1 (Nat.nth_mem_of_infinite hN _)

include hPs in
/-- Negative terms are taken infinitely often. -/
lemma infinite_down : {n | ¬ Up f t n}.Infinite := by
  rw [← Nat.frequently_atTop_iff_infinite, Filter.Frequently]
  simp only [not_not]
  intro hev
  obtain ⟨n₀, h⟩ := eventually_atTop.1 hev
  have key : ∀ m, (state f t (n₀ + 1 + m)).i = (state f t (n₀ + 1)).i + m ∧
      (state f t (n₀ + 1 + m)).j = (state f t (n₀ + 1)).j ∧ (state f t (n₀ + 1 + m)).d = true ∧
      (state f t (n₀ + 1 + m)).s + ∑ i ∈ range (state f t (n₀ + 1)).i, f (pos f i) =
        (state f t (n₀ + 1)).s + ∑ i ∈ range ((state f t (n₀ + 1)).i + m), f (pos f i) := by
    intro m
    induction m with
    | zero => exact ⟨rfl, rfl, by rw [Nat.add_zero, state_up (h n₀ le_rfl)], rfl⟩
    | succ m ih =>
      obtain ⟨h1, h2, h3, h4⟩ := ih
      have h5 := state_up (h (n₀ + 1 + m) (by omega))
      rw [← Nat.add_assoc, h5]
      refine ⟨by simp only [h1]; omega, h2, rfl, ?_⟩
      rw [← Nat.add_assoc, sum_range_succ, ← add_assoc, ← h4, h1]
      ring
  have h1 : Tendsto (fun m => ∑ i ∈ range ((state f t (n₀ + 1)).i + m), f (pos f i)) atTop atTop :=
    hPs.comp (tendsto_atTop_mono (fun m => Nat.le_add_left m _) tendsto_id)
  obtain ⟨m, hm⟩ := (h1.eventually_gt_atTop (t (state f t (n₀ + 1)).j true +
    ∑ i ∈ range (state f t (n₀ + 1)).i, f (pos f i) - (state f t (n₀ + 1)).s)).exists
  have h2 : Up f t (n₀ + 1 + m) := h _ (by omega)
  obtain ⟨-, h4, h5, h6⟩ := key m
  rw [Up, h4, h5] at h2
  linarith

include hNs in
/-- Nonnegative terms are taken infinitely often. -/
lemma infinite_up {B : ℝ} (hB : ∀ j d, B ≤ t j d) : {n | Up f t n}.Infinite := by
  rw [← Nat.frequently_atTop_iff_infinite, Filter.Frequently]
  intro hev
  obtain ⟨n₀, h⟩ := eventually_atTop.1 hev
  have key : ∀ m, (state f t (n₀ + m)).j = (state f t n₀).j + m ∧
      (state f t (n₀ + m)).s + ∑ i ∈ range (state f t n₀).j, f (neg f i) =
        (state f t n₀).s + ∑ i ∈ range ((state f t n₀).j + m), f (neg f i) := by
    intro m
    induction m with
    | zero => exact ⟨rfl, rfl⟩
    | succ m ih =>
      obtain ⟨h1, h4⟩ := ih
      have h5 := state_down (h (n₀ + m) (by omega))
      rw [← Nat.add_assoc, h5]
      refine ⟨by simp only [h1]; omega, ?_⟩
      rw [← Nat.add_assoc, sum_range_succ, ← add_assoc, ← h4, h1]
      ring
  have h1 : Tendsto (fun m => ∑ i ∈ range ((state f t n₀).j + m), f (neg f i)) atTop atBot :=
    hNs.comp (tendsto_atTop_mono (fun m => Nat.le_add_left m _) tendsto_id)
  obtain ⟨m, hm⟩ := (h1.eventually_lt_atBot (B + ∑ i ∈ range (state f t n₀).j, f (neg f i) -
    (state f t n₀).s)).exists
  have h2 : ¬ Up f t (n₀ + m) := h _ (by omega)
  rw [Up, not_le] at h2
  linarith [(key m).2, hB (state f t (n₀ + m)).j (state f t (n₀ + m)).d]

include hP hN hPs hNs in
lemma perm_bijective {B : ℝ} (hB : ∀ j d, B ≤ t j d) : Function.Bijective (perm f t) := by
  classical
  exact bijective_interleave hP hN (infinite_up hNs hB) (infinite_down hPs)

include hP hN hPs hNs in
/-- The partial sums of the rearrangement follow the thresholds. -/
lemma tendsto_s (hf : Tendsto f atTop (𝓝 0)) {B : ℝ} (hB : ∀ j d, B ≤ t j d) {M : EReal}
    (ht : ∀ d : ℕ → Bool, Tendsto (fun j => (t j (d j) : EReal)) atTop (𝓝 M)) :
    Tendsto (fun n => ((state f t n).s : EReal)) atTop (𝓝 M) := by
  classical
  have hup := infinite_up hNs hB
  have hdown := infinite_down (t := t) hPs
  have hπ : Tendsto (fun n => f (perm f t n)) atTop (𝓝 0) :=
    hf.comp (perm_bijective hP hN hPs hNs hB).1.nat_tendsto_atTop
  have hj : Tendsto (fun n => (state f t n).j) atTop atTop := by
    simp only [(state_count _).2]
    exact tendsto_atTop_atTop_of_monotone (Nat.count_monotone _) fun k =>
      ⟨_, (Nat.count_nth_of_infinite hdown k).ge⟩
  have htt := ht (fun _ => true)
  have htf := ht (fun _ => false)
  have hev : ∀ U ∈ 𝓝 M, ∀ᶠ n in atTop, (t (state f t n).j (state f t n).d : EReal) ∈ U := by
    intro U hU
    filter_upwards [hj.eventually (htt.eventually_mem hU), hj.eventually (htf.eventually_mem hU)]
      with n h1 h2
    cases (state f t n).d
    exacts [h2, h1]
  rw [tendsto_order]
  constructor
  · intro x hx
    obtain ⟨u, hxu, huM⟩ := EReal.lt_iff_exists_real_btwn.1 hx
    obtain ⟨u', huu, hu'⟩ := EReal.lt_iff_exists_real_btwn.1 huM
    have huu : u < u' := EReal.coe_lt_coe_iff.1 huu
    obtain ⟨n₁, h⟩ := eventually_atTop.1 ((hev _ (Ioi_mem_nhds hu')).and
      (hπ.eventually (Ioi_mem_nhds (show u - u' < 0 by linarith))))
    obtain ⟨n₀, hn₀, hn₁⟩ := hdown.exists_gt n₁
    refine eventually_atTop.2 ⟨n₀, fun n hn => hxu.trans (EReal.coe_lt_coe_iff.2 ?_)⟩
    have hbig : ∀ n ≥ n₁, ¬ Up f t n → u' < (state f t n).s := fun n hn hd =>
      (EReal.coe_lt_coe_iff.1 (h n hn).1).trans (not_le.1 hd)
    induction n, hn using Nat.le_induction with
    | base => exact huu.trans (hbig _ hn₁.le hn₀)
    | succ n hn ih =>
      rw [s_succ]
      by_cases hc : Up f t n
      · linarith [perm_up hP hc]
      · have h1 := hbig n (by omega) hc
        have h2 : u - u' < f (perm f t n) := (h n (by omega)).2
        linarith
  · intro x hx
    obtain ⟨u, hMu, hxu⟩ := EReal.lt_iff_exists_real_btwn.1 hx
    obtain ⟨u', hu', huu⟩ := EReal.lt_iff_exists_real_btwn.1 hMu
    have huu : u' < u := EReal.coe_lt_coe_iff.1 huu
    obtain ⟨n₁, h⟩ := eventually_atTop.1 ((hev _ (Iio_mem_nhds hu')).and
      (hπ.eventually (Iio_mem_nhds (show 0 < u - u' by linarith))))
    obtain ⟨n₀, hn₀, hn₁⟩ := hup.exists_gt n₁
    refine eventually_atTop.2 ⟨n₀, fun n hn => (EReal.coe_lt_coe_iff.2 ?_).trans hxu⟩
    have hsmall : ∀ n ≥ n₁, Up f t n → (state f t n).s < u' := fun n hn hd =>
      lt_of_le_of_lt hd (EReal.coe_lt_coe_iff.1 (h n hn).1)
    induction n, hn using Nat.le_induction with
    | base => exact (hsmall _ hn₁.le hn₀).trans huu
    | succ n hn ih =>
      rw [s_succ]
      by_cases hc : Up f t n
      · have h1 := hsmall n (by omega) hc
        have h2 : f (perm f t n) < u - u' := (h n (by omega)).2
        linarith
      · linarith [perm_down hN hc]

end Machine

/-- If the partial sums converge and the positive part is summable, the series converges absolutely. -/
lemma summable_abs_of_pos_part {f : ℕ → ℝ} {s : ℝ}
    (hs : Tendsto (fun n => ∑ i ∈ range n, f i) atTop (𝓝 s)) (h : Summable fun n => max (f n) 0) :
    Summable fun n => |f n| := by
  have h1 : Summable fun n => max (f n) 0 - f n := by
    have h2 := h.hasSum.tendsto_sum_nat.sub hs
    simp only [← sum_sub_distrib] at h2
    exact ((hasSum_iff_tendsto_nat_of_nonneg (fun n => sub_nonneg.2 (le_max_left _ _)) _).2 h2).summable
  refine (h.add h1).congr fun n => ?_
  rcases le_total 0 (f n) with h0 | h0
  · rw [max_eq_left h0, abs_of_nonneg h0]; ring
  · rw [max_eq_right h0, abs_of_nonpos h0]; ring

/-- For a conditionally convergent series there are infinitely many terms of both signs, and the series
of the nonnegative and of the negative terms diverge. -/
lemma parts_diverge {f : ℕ → ℝ} (hconv : ∃ s, Tendsto (fun n => ∑ i ∈ range n, f i) atTop (𝓝 s))
    (habs : ¬ Summable fun n => |f n|) :
    {n | 0 ≤ f n}.Infinite ∧ Tendsto (fun n => ∑ i ∈ range n, f (pos f i)) atTop atTop := by
  obtain ⟨s, hs⟩ := hconv
  have hpart : ¬ Summable fun n => max (f n) 0 := fun h => habs (summable_abs_of_pos_part hs h)
  have hinf : {n | 0 ≤ f n}.Infinite := by
    intro hfin
    refine hpart (summable_of_hasFiniteSupport (hfin.subset fun n hn => ?_))
    by_contra hneg
    exact hn (max_eq_right (not_le.1 hneg).le)
  refine ⟨hinf, ?_⟩
  have hmem : ∀ i, 0 ≤ f (pos f i) := fun i => Nat.nth_mem_of_infinite hinf i
  refine (not_summable_iff_tendsto_nat_atTop_of_nonneg hmem).1 fun h => hpart ?_
  refine ((Nat.nth_injective hinf).summable_iff fun n hn => ?_).1 (h.congr fun i =>
    (max_eq_left (hmem i)).symm)
  refine max_eq_right (not_le.1 fun h0 => hn ?_).le
  rw [Nat.range_nth_of_infinite hinf]; exact h0

lemma parts_diverge_neg {f : ℕ → ℝ} (hconv : ∃ s, Tendsto (fun n => ∑ i ∈ range n, f i) atTop (𝓝 s))
    (habs : ¬ Summable fun n => |f n|) :
    {n | ¬ 0 ≤ f n}.Infinite ∧ Tendsto (fun n => ∑ i ∈ range n, f (neg f i)) atTop atBot := by
  obtain ⟨s, hs⟩ := hconv
  have hpart : ¬ Summable fun n => max (-f n) 0 := fun h => habs <| by
    have h1 := summable_abs_of_pos_part (f := fun n => -f n) (s := -s)
      (by simpa only [sum_neg_distrib] using hs.neg) h
    simpa using h1
  have hinf : {n | ¬ 0 ≤ f n}.Infinite := by
    intro hfin
    refine hpart (summable_of_hasFiniteSupport (hfin.subset fun n hn => ?_))
    intro hneg
    exact hn (max_eq_right (by linarith))
  refine ⟨hinf, ?_⟩
  have hmem : ∀ i, ¬ 0 ≤ f (neg f i) := fun i => Nat.nth_mem_of_infinite hinf i
  have hmem' : ∀ i, 0 ≤ -f (neg f i) := fun i => by linarith [not_le.1 (hmem i)]
  have h1 : Tendsto (fun n => ∑ i ∈ range n, -f (neg f i)) atTop atTop := by
    refine (not_summable_iff_tendsto_nat_atTop_of_nonneg hmem').1 fun h => hpart ?_
    refine ((Nat.nth_injective hinf).summable_iff fun n hn => ?_).1 (h.congr fun i =>
      (max_eq_left (hmem' i)).symm)
    refine max_eq_right ?_
    by_contra h0
    refine hn ?_
    rw [Nat.range_nth_of_infinite hinf]; intro h2; exact h0 (by linarith)
  exact (tendsto_neg_atTop_atBot.comp h1).congr fun n => by simp [sum_neg_distrib]

/-- Q1752516, **Riemann series theorem**: let `∑ f n` be a convergent series of real numbers that is not
absolutely convergent. For every `M` in the extended real line (a real number, `+∞` or `-∞`) there is a
permutation `σ` of the natural numbers such that the partial sums of `∑ f (σ n)` tend to `M`. -/
theorem riemann_series {f : ℕ → ℝ} (hconv : ∃ s, Tendsto (fun n => ∑ i ∈ range n, f i) atTop (𝓝 s))
    (habs : ¬ Summable fun n => |f n|) (M : EReal) :
    ∃ σ : Equiv.Perm ℕ, Tendsto (fun n => ((∑ i ∈ range n, f (σ i) : ℝ) : EReal)) atTop (𝓝 M) := by
  -- the cases `M = +∞` and `M` real
  have key : ∀ {f : ℕ → ℝ}, (∃ s, Tendsto (fun n => ∑ i ∈ range n, f i) atTop (𝓝 s)) →
      (¬ Summable fun n => |f n|) → ∀ (M : EReal) (t : ℕ → ℝ) (B : ℝ), (∀ j, B ≤ t j) →
      Tendsto (fun j => (t j : EReal)) atTop (𝓝 M) →
      ∃ σ : Equiv.Perm ℕ, Tendsto (fun n => ((∑ i ∈ range n, f (σ i) : ℝ) : EReal)) atTop (𝓝 M) := by
    intro f hconv habs M t B hB ht
    obtain ⟨hP, hPs⟩ := parts_diverge hconv habs
    obtain ⟨hN, hNs⟩ := parts_diverge_neg hconv habs
    have hB' : ∀ j (d : Bool), B ≤ (fun j _ => t j) j d := fun j _ => hB j
    have hf : Tendsto f atTop (𝓝 0) := by
      obtain ⟨s, hs⟩ := hconv
      have := (hs.comp (tendsto_add_atTop_nat 1)).sub hs
      simpa [sum_range_succ] using this
    refine ⟨Equiv.ofBijective _ (perm_bijective hP hN hPs hNs hB'), ?_⟩
    have := tendsto_s hP hN hPs hNs hf hB' (M := M) fun _ => ht
    exact this.congr fun n => by rw [s_eq_sum]; rfl
  induction M with
  | coe M => exact key hconv habs M (fun _ => M) M (fun _ => le_rfl) tendsto_const_nhds
  | top =>
    exact key hconv habs ⊤ (fun j => j) 0 (fun j => j.cast_nonneg)
      (EReal.tendsto_coe_nhds_top_iff.2 tendsto_natCast_atTop_atTop)
  | bot =>
    obtain ⟨σ, hσ⟩ := key (f := fun n => -f n)
      (hconv.imp' (- ·) fun s hs => by simpa [sum_neg_distrib] using hs.neg)
      (by simpa using habs) ⊤ (fun j => j) 0 (fun j => j.cast_nonneg)
      (EReal.tendsto_coe_nhds_top_iff.2 tendsto_natCast_atTop_atTop)
    refine ⟨σ, ?_⟩
    rw [EReal.tendsto_coe_nhds_top_iff] at hσ
    rw [EReal.tendsto_coe_nhds_bot_iff]
    simpa [sum_neg_distrib] using hσ

/-- Complement to the Riemann series theorem: there is also a rearrangement whose partial sums have no
limit, finite or infinite. -/
theorem riemann_series_oscillating {f : ℕ → ℝ}
    (hconv : ∃ s, Tendsto (fun n => ∑ i ∈ range n, f i) atTop (𝓝 s))
    (habs : ¬ Summable fun n => |f n|) :
    ∃ σ : Equiv.Perm ℕ, ∀ M : EReal,
      ¬ Tendsto (fun n => ((∑ i ∈ range n, f (σ i) : ℝ) : EReal)) atTop (𝓝 M) := by
  obtain ⟨hP, hPs⟩ := parts_diverge hconv habs
  obtain ⟨hN, hNs⟩ := parts_diverge_neg hconv habs
  let t : ℕ → Bool → ℝ := fun _ d => if d then 1 else -1
  have hB : ∀ j d, (-1 : ℝ) ≤ t j d := fun j d => by cases d <;> simp [t]
  have hup := infinite_up (f := f) (t := t) hNs hB
  have hdown := infinite_down (f := f) (t := t) hPs
  refine ⟨Equiv.ofBijective _ (perm_bijective hP hN hPs hNs hB), fun M hM => ?_⟩
  have hM : Tendsto (fun n => ((state f t n).s : EReal)) atTop (𝓝 M) :=
    hM.congr fun n => by rw [s_eq_sum]; rfl
  have h1 : ∃ᶠ n in atTop, (1 : EReal) ≤ (state f t n).s := by
    rw [frequently_atTop]
    intro a
    obtain ⟨b, hb, hab⟩ := hup.exists_gt a
    have hex : ∃ k, b < k ∧ ¬ Up f t k := by
      obtain ⟨k, hk, hbk⟩ := hdown.exists_gt b
      exact ⟨k, hbk, hk⟩
    classical
    obtain ⟨hk1, hk2⟩ := Nat.find_spec hex
    set k := Nat.find hex
    obtain ⟨l, hl⟩ : ∃ l, k = l + 1 := ⟨k - 1, by omega⟩
    have hlu : Up f t l := by
      by_contra hno
      rcases (show b ≤ l by omega).eq_or_lt with rfl | hbl
      · exact hno hb
      · exact Nat.find_min hex (show l < k by omega) ⟨hbl, hno⟩
    refine ⟨k, by omega, ?_⟩
    have hd : (state f t k).d = true := by rw [hl, state_up hlu]
    rw [Up, hd, not_le] at hk2
    exact_mod_cast hk2.le
  have h2 : ∃ᶠ n in atTop, ((state f t n).s : EReal) ≤ (-1 : ℝ) := by
    rw [frequently_atTop]
    intro a
    obtain ⟨b, hb, hab⟩ := hdown.exists_gt a
    have hex : ∃ k, b < k ∧ Up f t k := by
      obtain ⟨k, hk, hbk⟩ := hup.exists_gt b
      exact ⟨k, hbk, hk⟩
    classical
    obtain ⟨hk1, hk2⟩ := Nat.find_spec hex
    set k := Nat.find hex
    obtain ⟨l, hl⟩ : ∃ l, k = l + 1 := ⟨k - 1, by omega⟩
    have hlu : ¬ Up f t l := by
      intro hno
      rcases (show b ≤ l by omega).eq_or_lt with rfl | hbl
      · exact hb hno
      · exact Nat.find_min hex (show l < k by omega) ⟨hbl, hno⟩
    refine ⟨k, by omega, ?_⟩
    have hd : (state f t k).d = false := by rw [hl, state_down hlu]
    rw [Up, hd] at hk2
    exact_mod_cast hk2
  have h3 : (1 : EReal) ≤ M := ge_of_tendsto_of_frequently hM h1
  have h4 : M ≤ (-1 : ℝ) := le_of_tendsto_of_frequently hM h2
  have h5 : ((1 : ℝ) : EReal) ≤ ((-1 : ℝ) : EReal) := h3.trans h4
  rw [EReal.coe_le_coe_iff] at h5
  norm_num at h5

end Thousand.RiemannSeries
