import Thousand.Probability2Helly
import Mathlib.Analysis.InnerProductSpace.Dual
import Mathlib.Analysis.Normed.Operator.BanachSteinhaus

/-! # The Fraňková–Helly selection theorem -/

open Filter Topology Set
open scoped RealInnerProductSpace NNReal

namespace Thousand.FrankovaHelly

/-- The diagonal argument: countably many pointwise selection principles can be applied with one subsequence. -/
lemma diagonal {α : Type*} (F : ℕ → ℕ → α → ℝ) (I : Set α)
    (h : ∀ k (φ : ℕ → ℕ), ∃ ψ : ℕ → ℕ, StrictMono ψ ∧ ∀ x ∈ I, ∃ l, Tendsto (fun n => F k (φ (ψ n)) x) atTop (𝓝 l)) :
    ∃ φ : ℕ → ℕ, StrictMono φ ∧ ∀ k, ∀ x ∈ I, ∃ l, Tendsto (fun n => F k (φ n) x) atTop (𝓝 l) := by
  choose ψ hψ hl using h
  let Φ : ℕ → ℕ → ℕ := fun k => Nat.rec id (fun k φ => φ ∘ ψ k φ) k
  have hΦ : ∀ k, Φ (k + 1) = Φ k ∘ ψ k (Φ k) := fun k => rfl
  have hmono : ∀ k, StrictMono (Φ k) := fun k => by
    induction k with
    | zero => exact strictMono_id
    | succ k ih => rw [hΦ]; exact ih.comp (hψ _ _)
  have htail : ∀ k j, ∃ θ : ℕ → ℕ, StrictMono θ ∧ Φ (k + j) = Φ k ∘ θ := fun k j => by
    induction j with
    | zero => exact ⟨id, strictMono_id, rfl⟩
    | succ j ih =>
      obtain ⟨θ, hθ, e⟩ := ih
      exact ⟨θ ∘ ψ _ (Φ (k + j)), hθ.comp (hψ _ _), by rw [← add_assoc, hΦ, e]; rfl⟩
  refine ⟨fun n => Φ n n, strictMono_nat_of_lt_succ fun n => ?_, fun k x hx => ?_⟩
  · change Φ n n < Φ (n + 1) (n + 1)
    rw [hΦ]
    exact (hmono n) ((Nat.lt_succ_self n).trans_le ((hψ n (Φ n)).le_apply))
  · obtain ⟨l, hl'⟩ := hl k (Φ k) x hx
    refine ⟨l, ?_⟩
    choose θ hθ e using htail (k + 1)
    have h1 : Tendsto (fun n => θ (n - (k + 1)) n) atTop atTop :=
      tendsto_atTop_mono (fun n => (hθ _).le_apply) tendsto_id
    refine (hl'.comp h1).congr' ?_
    filter_upwards [eventually_ge_atTop (k + 1)] with n hn
    have h2 := congrFun (e (n - (k + 1))) n
    rw [Nat.add_sub_cancel' hn] at h2
    rw [h2]; rfl

variable {X : Type*} [NormedAddCommGroup X] [InnerProductSpace ℝ X]

lemma norm_weak_limit {y : ℕ → X} {z : X} {C : ℝ} (hy : ∀ n, ‖y n‖ ≤ C) (h : Tendsto (fun n => ⟪z, y n⟫) atTop (𝓝 ⟪z, z⟫)) :
    ‖z‖ ≤ C := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hy 0)
  have h1 : ⟪z, z⟫ ≤ ‖z‖ * C := le_of_tendsto' h fun n =>
    (real_inner_le_norm _ _).trans (mul_le_mul_of_nonneg_left (hy n) (norm_nonneg _))
  rw [real_inner_self_eq_norm_mul_norm] at h1
  rcases (norm_nonneg z).eq_or_lt with h0 | h0
  · rw [← h0]; exact hC
  · exact le_of_mul_le_mul_left h1 h0

/-- A bounded sequence that converges weakly against a dense set of vectors converges weakly. -/
lemma weak_limit [CompleteSpace X] {y : ℕ → X} {C : ℝ} (hy : ∀ n, ‖y n‖ ≤ C) {e : ℕ → X} (he : DenseRange e)
    (h : ∀ i, CauchySeq fun n => ⟪e i, y n⟫) : ∃ z, ∀ x, Tendsto (fun n => ⟪x, y n⟫) atTop (𝓝 ⟪x, z⟫) := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hy 0)
  have hx : ∀ x, ∃ l, Tendsto (fun n => ⟪y n, x⟫) atTop (𝓝 l) := by
    intro x
    refine cauchySeq_tendsto_of_complete (Metric.cauchySeq_iff'.2 fun ε hε => ?_)
    obtain ⟨i, hi⟩ := he.exists_dist_lt x (show 0 < ε / (4 * (C + 1)) by positivity)
    obtain ⟨N, hN⟩ := Metric.cauchySeq_iff'.1 (h i) (ε / 2) (half_pos hε)
    refine ⟨N, fun n hn => ?_⟩
    have h1 := hN n hn
    have h2 : ∀ m, |⟪y m, x⟫ - ⟪e i, y m⟫| ≤ ε / 4 := fun m => by
      rw [real_inner_comm, ← inner_sub_left]
      refine (abs_real_inner_le_norm _ _).trans ?_
      rw [← dist_eq_norm]
      calc dist x (e i) * ‖y m‖ ≤ ε / (4 * (C + 1)) * (C + 1) :=
            mul_le_mul hi.le ((hy m).trans (by linarith)) (norm_nonneg _) (by positivity)
        _ = ε / 4 := by field_simp
    rw [Real.dist_eq] at h1 ⊢
    have h3 := abs_lt.1 h1
    have h4 := abs_le.1 (h2 n)
    have h5 := abs_le.1 (h2 N)
    exact abs_lt.2 ⟨by linarith [h3.1, h4.1, h5.2], by linarith [h3.2, h4.2, h5.1]⟩
  choose l hl using hx
  let L : X →L[ℝ] ℝ := continuousLinearMapOfTendsto (fun n => innerSL ℝ (y n)) (f := l) (tendsto_pi_nhds.2 hl)
  refine ⟨(InnerProductSpace.toDual ℝ X).symm L, fun x => ?_⟩
  rw [real_inner_comm, InnerProductSpace.toDual_symm_apply]
  have h1 : Tendsto (fun n => ⟪y n, x⟫) atTop (𝓝 (L x)) := hl x
  exact h1.congr fun n => real_inner_comm _ _

/-- The variation does not increase in a pointwise weak limit. -/
lemma variation_weak_limit {I : Set ℝ} {u : ℕ → ℝ → X} {v : ℝ → X} {L : ℝ≥0} (hu : ∀ n, eVariationOn (u n) I ≤ L)
    (h : ∀ t ∈ I, ∀ x, Tendsto (fun n => ⟪x, u n t⟫) atTop (𝓝 ⟪x, v t⟫)) : eVariationOn v I ≤ L := by
  refine iSup_le ?_
  rintro ⟨N, s, hs, hsI⟩
  have h1 : ∀ n, ∑ i ∈ Finset.range N, ‖u n (s (i + 1)) - u n (s i)‖ ≤ L := fun n => by
    have h2 := (eVariationOn.sum_le (f := u n) (n := N) hs hsI).trans (hu n)
    simp only [edist_dist, dist_eq_norm] at h2
    rw [← ENNReal.ofReal_sum_of_nonneg fun _ _ => norm_nonneg _] at h2
    exact (ENNReal.ofReal_le_coe).1 h2
  have h2 : ∑ i ∈ Finset.range N, ‖v (s (i + 1)) - v (s i)‖ ≤ L := by
    set w : ℕ → X := fun i => ‖v (s (i + 1)) - v (s i)‖⁻¹ • (v (s (i + 1)) - v (s i)) with hw
    have hw1 : ∀ i, ‖w i‖ ≤ 1 := fun i => by
      rw [hw, norm_smul, norm_inv, norm_norm]; exact inv_mul_le_one
    have hw2 : ∀ i, ⟪w i, v (s (i + 1)) - v (s i)⟫ = ‖v (s (i + 1)) - v (s i)‖ := fun i => by
      rw [hw, real_inner_smul_left, real_inner_self_eq_norm_mul_norm]
      rcases eq_or_ne ‖v (s (i + 1)) - v (s i)‖ 0 with h0 | h0
      · rw [h0]; simp
      · field_simp
    have h3 : Tendsto (fun n => ∑ i ∈ Finset.range N, ⟪w i, u n (s (i + 1)) - u n (s i)⟫) atTop
        (𝓝 (∑ i ∈ Finset.range N, ‖v (s (i + 1)) - v (s i)‖)) := by
      refine tendsto_finsetSum _ fun i _ => ?_
      rw [← hw2]
      simp only [inner_sub_right]
      exact (h _ (hsI _) _).sub (h _ (hsI _) _)
    refine le_of_tendsto' h3 fun n => (Finset.sum_le_sum fun i _ => ?_).trans (h1 n)
    exact (real_inner_le_norm _ _).trans (mul_le_of_le_one_left (norm_nonneg _) (hw1 i))
  simp only [edist_dist, dist_eq_norm]
  rw [← ENNReal.ofReal_sum_of_nonneg fun _ _ => norm_nonneg _]
  exact ENNReal.ofReal_le_coe.2 h2

/-- `f` is regulated on `[a, b]`: it has a limit from the left at every point of `(a, b]` and a limit from the right at every
point of `[a, b)` (at the end points the filters below are trivial on the outer side). -/
def IsRegulated (f : ℝ → X) (a b : ℝ) : Prop :=
  ∀ x ∈ Icc a b, (∃ l, Tendsto f (𝓝[Icc a b ∩ Iio x] x) (𝓝 l)) ∧ ∃ l, Tendsto f (𝓝[Icc a b ∩ Ioi x] x) (𝓝 l)

/-- A function that is uniformly close to functions with a limit has a limit. -/
lemma exists_limit [CompleteSpace X] {I : Set ℝ} {f : ℝ → X} {l : Filter ℝ} (hl : ∀ᶠ t in l, t ∈ I)
    (h : ∀ ε > 0, ∃ u : ℝ → X, (∀ t ∈ I, ‖f t - u t‖ ≤ ε) ∧ ∃ z, Tendsto u l (𝓝 z)) : ∃ z, Tendsto f l (𝓝 z) := by
  rcases l.eq_or_neBot with rfl | hne
  · exact ⟨0, tendsto_bot⟩
  refine cauchy_map_iff_exists_tendsto.1 (Metric.cauchy_iff.2 ⟨hne.map f, fun ε hε => ?_⟩)
  obtain ⟨u, hu, z, hz⟩ := h (ε / 5) (by positivity)
  have h1 : ∀ᶠ t in l, ‖f t - z‖ < 2 * ε / 5 := by
    filter_upwards [hl, Metric.tendsto_nhds.1 hz (ε / 5) (by positivity)] with t ht h2
    rw [dist_eq_norm] at h2
    linarith [hu t ht, norm_sub_le_norm_sub_add_norm_sub (f t) (u t) z]
  refine ⟨Metric.ball z (2 * ε / 5), h1.mono fun t ht => by rw [Metric.mem_ball, dist_eq_norm]; exact ht, fun x hx y hy => ?_⟩
  have := dist_triangle_right x y z
  rw [Metric.mem_ball] at hx hy
  linarith

/-- Q5494134, **Fraňková–Helly selection theorem**: let `X` be a separable Hilbert space and `f n : [a, b] → X` a sequence of
functions such that for every `ε > 0` there is a constant `L` for which every `f n` is within `ε`, in the supremum norm, of
a function `u` of bounded variation with `‖u a‖ + Var u ≤ L`. Then there are a subsequence and a regulated function `g`
such that `f (φ n) t` converges weakly to `g t` for every `t ∈ [a, b]`. (The condition implies that the functions `f n` are
regulated and uniformly bounded.) -/
theorem frankova_helly [CompleteSpace X] [TopologicalSpace.SeparableSpace X] {a b : ℝ} (hab : a ≤ b) (f : ℕ → ℝ → X)
    (hf : ∀ ε > 0, ∃ L : ℝ≥0, ∀ n, ∃ u : ℝ → X, (∀ t ∈ Icc a b, ‖f n t - u t‖ < ε) ∧
      ‖u a‖ₑ + eVariationOn u (Icc a b) ≤ L) :
    ∃ (φ : ℕ → ℕ) (g : ℝ → X), StrictMono φ ∧ IsRegulated g a b ∧
      ∀ t ∈ Icc a b, ∀ x, Tendsto (fun n => ⟪x, f (φ n) t⟫) atTop (𝓝 ⟪x, g t⟫) := by
  obtain ⟨e, he⟩ := TopologicalSpace.exists_dense_seq X
  have hm0 : ∀ m : ℕ, 0 < 1 / ((m : ℝ) + 1) := fun m => by positivity
  choose L u hu huL using fun m : ℕ => hf _ (hm0 m)
  have ha : a ∈ Icc a b := ⟨le_rfl, hab⟩
  have huV : ∀ m n, eVariationOn (u m n) (Icc a b) ≤ L m := fun m n => le_add_self.trans (huL m n)
  have hub : ∀ m n, ∀ t ∈ Icc a b, ‖u m n t‖ ≤ L m := by
    intro m n t ht
    have h1 : ‖u m n t‖ₑ ≤ L m := by
      have h2 : ‖u m n t‖ₑ ≤ ‖u m n a‖ₑ + edist (u m n t) (u m n a) := by
        rw [edist_eq_enorm_sub, add_comm]
        simpa using enorm_add_le (u m n t - u m n a) (u m n a)
      exact h2.trans ((add_le_add le_rfl (eVariationOn.edist_le _ ht ha)).trans (huL m n))
    exact enorm_le_coe.1 h1
  -- one subsequence for all the real functions `⟪e i, u m n ·⟫`
  obtain ⟨φ, hφ, hlim⟩ := diagonal (fun k n t => ⟪e k.unpair.2, u k.unpair.1 n t⟫) (Icc a b) (by
    intro k φ
    obtain ⟨ψ, g, hψ, -, hg⟩ := Thousand.Helly.helly_selection_boundedVariation (I := Icc a b)
      (fun n t => ⟪e k.unpair.2, u k.unpair.1 (φ n) t⟫) (C := ‖e k.unpair.2‖₊ * L k.unpair.1)
      (V := ‖e k.unpair.2‖₊ * L k.unpair.1)
      (fun n t ht => (abs_real_inner_le_norm _ _).trans (by
        push_cast; exact mul_le_mul_of_nonneg_left (hub _ _ t ht) (norm_nonneg _)))
      (fun n => by
        have h1 : LipschitzOnWith ‖e k.unpair.2‖₊ (fun x : X => ⟪e k.unpair.2, x⟫) univ :=
          (LipschitzWith.of_dist_le_mul fun x y => by
            rw [Real.dist_eq, ← inner_sub_right, dist_eq_norm]; exact abs_real_inner_le_norm _ _).lipschitzOnWith
        refine (h1.comp_eVariationOn_le (mapsTo_univ _ _)).trans ?_
        push_cast
        exact mul_le_mul_right (huV _ _) _)
    exact ⟨ψ, hψ, fun t ht => ⟨g t, hg t ht⟩⟩)
  have hlim' : ∀ m i, ∀ t ∈ Icc a b, CauchySeq fun n => ⟪e i, u m (φ n) t⟫ := fun m i t ht => by
    obtain ⟨l, hl⟩ := hlim (Nat.pair m i) t ht
    simp only [Nat.unpair_pair] at hl
    exact hl.cauchySeq
  -- the weak limits
  have hv : ∀ m, ∀ t : ℝ, ∃ z : X, t ∈ Icc a b → ∀ x, Tendsto (fun n => ⟪x, u m (φ n) t⟫) atTop (𝓝 ⟪x, z⟫) := fun m t => by
    by_cases ht : t ∈ Icc a b
    · obtain ⟨z, hz⟩ := weak_limit (fun n => hub m (φ n) t ht) he (fun i => hlim' m i t ht)
      exact ⟨z, fun _ => hz⟩
    · exact ⟨0, fun h => (ht h).elim⟩
  choose v hv using hv
  have hfb : ∀ n, ∀ t ∈ Icc a b, ‖f n t‖ ≤ L 0 + 1 := fun n t ht => by
    have h1 := hu 0 n t ht
    have h2 := hub 0 n t ht
    have h3 := norm_le_norm_sub_add (f n t) (u 0 n t)
    norm_num at h1
    linarith
  have hg : ∀ t : ℝ, ∃ z : X, t ∈ Icc a b → ∀ x, Tendsto (fun n => ⟪x, f (φ n) t⟫) atTop (𝓝 ⟪x, z⟫) := fun t => by
    by_cases ht : t ∈ Icc a b
    · obtain ⟨z, hz⟩ := weak_limit (fun n => hfb (φ n) t ht) he (fun i => by
        refine Metric.cauchySeq_iff'.2 fun ε hε => ?_
        obtain ⟨m, hm⟩ := exists_nat_one_div_lt (show 0 < ε / (4 * (‖e i‖ + 1)) by positivity)
        obtain ⟨N, hN⟩ := Metric.cauchySeq_iff'.1 (hlim' m i t ht) (ε / 2) (half_pos hε)
        have h2 : ∀ n, |⟪e i, f n t⟫ - ⟪e i, u m n t⟫| ≤ ε / 4 := fun n => by
          rw [← inner_sub_right]
          refine (abs_real_inner_le_norm _ _).trans ?_
          calc ‖e i‖ * ‖f n t - u m n t‖ ≤ (‖e i‖ + 1) * (ε / (4 * (‖e i‖ + 1))) :=
                mul_le_mul (by linarith) ((hu m n t ht).le.trans hm.le) (norm_nonneg _) (by positivity)
            _ = ε / 4 := by field_simp
        refine ⟨N, fun n hn => ?_⟩
        have h1 := hN n hn
        rw [Real.dist_eq] at h1 ⊢
        have h3 := abs_lt.1 h1
        have h4 := abs_le.1 (h2 (φ n))
        have h5 := abs_le.1 (h2 (φ N))
        exact abs_lt.2 ⟨by linarith [h3.1, h4.1, h5.2], by linarith [h3.2, h4.2, h5.1]⟩)
      exact ⟨z, fun _ => hz⟩
    · exact ⟨0, fun h => (ht h).elim⟩
  choose g hg using hg
  have hgv : ∀ m, ∀ t ∈ Icc a b, ‖g t - v m t‖ ≤ 1 / ((m : ℝ) + 1) := fun m t ht =>
    norm_weak_limit (y := fun n => f (φ n) t - u m (φ n) t) (fun n => (hu m (φ n) t ht).le) (by
      have := (hg t ht (g t - v m t)).sub (hv m t ht (g t - v m t))
      simpa only [← inner_sub_right] using this)
  have hvV : ∀ m, BoundedVariationOn (v m) (Icc a b) := fun m =>
    ne_top_of_le_ne_top ENNReal.coe_ne_top (variation_weak_limit (fun n => huV m (φ n)) fun t ht => hv m t ht)
  have happrox : ∀ ε > 0, ∃ m, ∀ t ∈ Icc a b, ‖g t - v m t‖ ≤ ε := fun ε hε => by
    obtain ⟨m, hm⟩ := exists_nat_one_div_lt hε
    exact ⟨m, fun t ht => (hgv m t ht).trans hm.le⟩
  refine ⟨φ, g, hφ, fun x _ => ⟨?_, ?_⟩, hg⟩
  · refine exists_limit (I := Icc a b) (eventually_mem_nhdsWithin.mono fun _ h => h.1) fun ε hε => ?_
    obtain ⟨m, hm⟩ := happrox ε hε
    exact ⟨v m, hm, (hvV m).exists_tendsto_left x⟩
  · refine exists_limit (I := Icc a b) (eventually_mem_nhdsWithin.mono fun _ h => h.1) fun ε hε => ?_
    obtain ⟨m, hm⟩ := happrox ε hε
    exact ⟨v m, hm, (hvV m).exists_tendsto_right x⟩

end Thousand.FrankovaHelly
