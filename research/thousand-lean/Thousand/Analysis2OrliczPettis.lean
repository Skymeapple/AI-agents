import Mathlib.Analysis.Normed.Module.WeakDual
import Mathlib.Analysis.Normed.Group.InfiniteSum
import Mathlib.Topology.Baire.CompleteMetrizable
import Mathlib.Topology.Baire.LocallyCompactRegular
import Thousand.Analysis2Tools

/-! # The Orlicz–Pettis theorem -/

open Filter Topology Set Finset

namespace Thousand.OrliczPettis

variable {𝕜 X : Type*} [RCLike 𝕜] [NormedAddCommGroup X] [NormedSpace 𝕜 X]

/-- The partial sums of `∑ c n`, `n ∈ M`. -/
noncomputable def part {G : Type*} [AddCommMonoid G] (c : ℕ → G) (M : Set ℕ) (N : ℕ) : G :=
  ∑ n ∈ range N, indicator M c n

/-- The series `∑ x n` is weakly subseries convergent: for every set `M` of indices the partial sums of
`∑_{n ∈ M} x n` converge weakly to some element of the space. -/
def WeaklySubseriesConvergent (𝕜 : Type*) [RCLike 𝕜] [NormedSpace 𝕜 X] (x : ℕ → X) : Prop :=
  ∀ M : Set ℕ, ∃ s : X, ∀ f : X →L[𝕜] 𝕜, Tendsto (fun N => f (part x M N)) atTop (𝓝 (f s))

lemma summable_real {c : ℕ → ℝ} (h : ∀ M, ∃ l, Tendsto (part c M) atTop (𝓝 l)) : Summable c := by
  have h1 : ∀ c : ℕ → ℝ, (∀ M, ∃ l, Tendsto (part c M) atTop (𝓝 l)) → Summable (fun n => max (c n) 0) := by
    intro c h
    obtain ⟨l, hl⟩ := h {n | 0 ≤ c n}
    have h2 : (fun n => max (c n) 0) = indicator {n | 0 ≤ c n} c := by
      ext n
      by_cases hn : 0 ≤ c n
      · rw [indicator_of_mem (s := {n | 0 ≤ c n}) hn, max_eq_left hn]
      · rw [indicator_of_notMem (s := {n | 0 ≤ c n}) hn, max_eq_right (not_le.1 hn).le]
    have h3 : ∀ n, 0 ≤ indicator {n | 0 ≤ c n} c n := fun n => indicator_nonneg (fun _ h => h) n
    rw [h2]
    exact ((hasSum_iff_tendsto_nat_of_nonneg h3 l).2 hl).summable
  have h2 := h1 c h
  have h3 := h1 (fun n => -c n) fun M => by
    obtain ⟨l, hl⟩ := h M
    refine ⟨-l, hl.neg.congr fun N => ?_⟩
    rw [part, part, ← sum_neg_distrib]
    exact sum_congr rfl fun n _ => by by_cases hn : n ∈ M <;> simp [hn]
  refine (h2.sub h3).congr fun n => ?_
  rcases le_total 0 (c n) with hn | hn
  · rw [max_eq_left hn, max_eq_right (by linarith), sub_zero]
  · rw [max_eq_right hn, max_eq_left (by linarith)]; ring

lemma summable_scalar {c : ℕ → 𝕜} (h : ∀ M, ∃ l, Tendsto (part c M) atTop (𝓝 l)) : Summable c := by
  have hre : Summable fun n => RCLike.re (c n) := summable_real fun M => by
    obtain ⟨l, hl⟩ := h M
    refine ⟨_, ((RCLike.continuous_re.tendsto l).comp hl).congr fun N => ?_⟩
    change RCLike.re (part c M N) = _
    rw [part, map_sum, part]
    exact sum_congr rfl fun n _ => by by_cases hn : n ∈ M <;> simp [hn]
  have him : Summable fun n => RCLike.im (c n) := summable_real fun M => by
    obtain ⟨l, hl⟩ := h M
    refine ⟨_, ((RCLike.continuous_im.tendsto l).comp hl).congr fun N => ?_⟩
    change RCLike.im (part c M N) = _
    rw [part, map_sum, part]
    exact sum_congr rfl fun n _ => by by_cases hn : n ∈ M <;> simp [hn]
  have h1 := ((RCLike.ofRealCLM (K := 𝕜)).summable hre).add
    (((RCLike.ofRealCLM (K := 𝕜)).summable him).mul_right (RCLike.I : 𝕜))
  exact h1.congr fun n => RCLike.re_add_im (c n)

/-- The uniformity given by the Baire category theorem on the space of subsets of `ℕ`. -/
lemma uniform_small {c : ℕ → ℕ → 𝕜} (hc : ∀ k, Summable (c k))
    (h : ∀ M : Set ℕ, Tendsto (fun k => ∑' n, indicator M (c k) n) atTop (𝓝 0)) {ε : ℝ} (hε : 0 < ε) :
    ∃ N, ∀ k ≥ N, ∀ F : Finset ℕ, (∀ n ∈ F, N ≤ n) → ‖∑ n ∈ F, c k n‖ ≤ ε := by
  classical
  let g : ℕ → (ℕ → Bool) → 𝕜 := fun k M => ∑' n, indicator {n | M n = true} (c k) n
  have hg : ∀ k, Continuous (g k) := fun k => by
    refine continuous_tsum (u := fun n => ‖c k n‖) (fun n => ?_) (hc k).norm fun n M => by
      rw [indicator_apply]; split_ifs <;> simp
    have h1 : (fun M : ℕ → Bool => indicator {n | M n = true} (c k) n) =
        (fun b : Bool => if b = true then c k n else 0) ∘ fun M => M n := by
      ext M; simp [indicator_apply]
    rw [h1]; exact continuous_of_discreteTopology.comp (continuous_apply n)
  let C : ℕ → Set (ℕ → Bool) := fun m => ⋂ k : {k // m ≤ k}, {M | ‖g k M‖ ≤ ε / 2}
  have hC : ∀ m, IsClosed (C m) := fun m =>
    isClosed_iInter fun k => isClosed_le (hg k).norm continuous_const
  have hU : ⋃ m, C m = Set.univ := by
    refine eq_univ_of_forall fun M => ?_
    have h1 := (h {n | M n = true}).norm
    rw [norm_zero] at h1
    obtain ⟨m, hm⟩ := eventually_atTop.1 (h1.eventually (gt_mem_nhds (half_pos hε)))
    exact mem_iUnion.2 ⟨m, mem_iInter.2 fun k => (hm k k.2).le⟩
  obtain ⟨m, M₀, hM₀⟩ := nonempty_interior_of_iUnion_of_closed hC hU
  obtain ⟨I, u, hu, hsub⟩ := isOpen_pi_iff.1 isOpen_interior M₀ hM₀
  have hgM : ∀ M : ℕ → Bool, (∀ n ∈ I, M n = M₀ n) → ∀ k ≥ m, ‖g k M‖ ≤ ε / 2 := fun M hM k hk => by
    have h1 : M ∈ C m := interior_subset (hsub fun n hn => by rw [hM n hn]; exact (hu n hn).2)
    exact mem_iInter.1 h1 ⟨k, hk⟩
  refine ⟨max m (I.sup id + 1), fun k hk F hF => ?_⟩
  have hFI : ∀ n ∈ I, n ∉ F := fun n hn hnF => by
    have h1 := hF n hnF
    have h2 : n ≤ I.sup id := Finset.le_sup (f := id) hn
    have := le_max_right m (I.sup id + 1)
    omega
  let M₁ : ℕ → Bool := fun n => if n ∈ F then true else M₀ n
  let M₂ : ℕ → Bool := fun n => if n ∈ F then false else M₀ n
  have h1 := hgM M₁ (fun n hn => by simp [M₁, hFI n hn]) k ((le_max_left _ _).trans hk)
  have h2 := hgM M₂ (fun n hn => by simp [M₂, hFI n hn]) k ((le_max_left _ _).trans hk)
  have h3 : ∑ n ∈ F, c k n = g k M₁ - g k M₂ := by
    change _ = (∑' n, _) - ∑' n, _
    rw [← ((hc k).indicator _).tsum_sub ((hc k).indicator _),
      tsum_eq_sum (s := F) (fun n hn => by simp [M₁, M₂, hn, indicator_apply])]
    refine sum_congr rfl fun n hn => ?_
    simp [M₁, M₂, hn]
  rw [h3]
  exact (norm_sub_le _ _).trans (by linarith)

/-- Q1621180, **Orlicz–Pettis theorem**: in a (real or complex) Banach space, a series `∑ x n` which is weakly
subseries convergent is subseries convergent in norm: it is summable (unconditionally convergent), and for
each set `M` of indices, `∑_{n ∈ M} x n` converges in norm, to the weak sum. -/
theorem orlicz_pettis [CompleteSpace X] {x : ℕ → X} (h : WeaklySubseriesConvergent 𝕜 x) :
    Summable x ∧ ∀ (M : Set ℕ) (s : X),
      (∀ f : X →L[𝕜] 𝕜, Tendsto (fun N => f (part x M N)) atTop (𝓝 (f s))) →
      HasSum (indicator M x) s ∧ Tendsto (part x M) atTop (𝓝 s) := by
  have hpart : ∀ (f : X →L[𝕜] 𝕜) M N, f (part x M N) = part (fun n => f (x n)) M N := fun f M N => by
    rw [part, map_sum, part]
    exact sum_congr rfl fun n _ => by by_cases hn : n ∈ M <;> simp [hn]
  have hsum : ∀ f : X →L[𝕜] 𝕜, Summable fun n => f (x n) := fun f => summable_scalar fun M => by
    obtain ⟨s, hs⟩ := h M
    exact ⟨f s, (hs f).congr fun N => hpart f M N⟩
  have hsummable : Summable x := by
    rw [summable_iff_vanishing_norm]
    by_contra hcon
    push Not at hcon
    obtain ⟨ε, hε, hF⟩ := hcon
    choose F hFd hFn using fun k : ℕ => hF (range k)
    have hFk : ∀ k, ∀ n ∈ F k, k ≤ n := fun k n hn => by
      by_contra hlt
      exact Finset.disjoint_left.1 (hFd k) hn (mem_range.2 (not_le.1 hlt))
    -- the separable closed span
    let Y : Submodule 𝕜 X := (Submodule.span 𝕜 (Set.range x)).topologicalClosure
    have hYc : IsClosed (Y : Set X) := Submodule.isClosed_topologicalClosure _
    haveI : TopologicalSpace.SeparableSpace Y := by
      have h1 : TopologicalSpace.IsSeparable (Y : Set X) :=
        ((countable_range x).isSeparable.span).closure
      exact h1.separableSpace
    have hxY : ∀ n, x n ∈ Y := fun n => Submodule.le_topologicalClosure _ (Submodule.subset_span ⟨n, rfl⟩)
    choose s hs using h
    have hsY : ∀ M, s M ∈ Y := fun M => by
      by_contra hM
      obtain ⟨f, hf1, hf2⟩ := Analysis2Tools.exists_separating hYc hM
      refine hf1 (tendsto_nhds_unique (hs M f) (tendsto_const_nhds.congr fun N => ?_))
      refine (hf2 _ (sum_mem fun n _ => ?_)).symm
      by_cases hn : n ∈ M
      · rw [indicator_of_mem hn]; exact hxY n
      · rw [indicator_of_notMem hn]; exact Y.zero_mem
    -- norming functionals and a weak-* convergent subsequence
    choose φ hφ1 hφ2 using fun k => exists_dual_vector'' 𝕜 (∑ n ∈ F k, x n)
    obtain ⟨ψ, -, ν, hν, hlim⟩ := WeakDual.isSeqCompact_closedBall 𝕜 Y 0 1
      (x := fun k => StrongDual.toWeakDual ((φ k).comp Y.subtypeL)) (fun k => by
        change (φ k).comp Y.subtypeL ∈ Metric.closedBall _ _
        rw [mem_closedBall_zero_iff]
        refine ContinuousLinearMap.opNorm_le_bound _ zero_le_one fun y => ?_
        exact (φ k).le_of_opNorm_le (hφ1 k) y)
    have hlim' : ∀ y : Y, Tendsto (fun k => φ (ν k) y) atTop (𝓝 (ψ y)) := fun y =>
      ((WeakDual.eval_continuous y).tendsto ψ).comp hlim
    obtain ⟨Ψ, hΨ, -⟩ := exists_extension_norm_eq Y (WeakDual.toStrongDual ψ)
    have hΨ : ∀ y : Y, Ψ y = ψ y := hΨ
    let c : ℕ → ℕ → 𝕜 := fun k n => (φ (ν k) - Ψ) (x n)
    have hS : ∀ (f : X →L[𝕜] 𝕜) M, ∑' n, indicator M (fun n => f (x n)) n = f (s M) := fun f M => by
      refine tendsto_nhds_unique ((hsum f).indicator M).hasSum.tendsto_sum_nat ?_
      exact (hs M f).congr fun N => hpart f M N
    obtain ⟨N, hN⟩ := uniform_small (c := c) (fun k => hsum _) (fun M => by
      have h1 : ∀ k, ∑' n, indicator M (c k) n = φ (ν k) (s M) - Ψ (s M) := fun k => hS (φ (ν k) - Ψ) M
      simp only [h1]
      have h2 := (hlim' ⟨s M, hsY M⟩).sub_const (ψ ⟨s M, hsY M⟩)
      rw [sub_self, ← hΨ] at h2; exact h2) (ε := ε / 3) (by positivity)
    obtain ⟨t, ht⟩ := summable_iff_vanishing_norm.1 (hsum Ψ) (ε / 3) (by positivity)
    let k := max N (t.sup id + 1)
    have hk : k ≤ ν k := hν.id_le k
    have h1 := hN k (le_max_left _ _) (F (ν k)) fun n hn => (le_max_left _ _).trans (hk.trans (hFk _ n hn))
    have h2 := ht (F (ν k)) (Finset.disjoint_left.2 fun n hn hnt => by
      have h3 := hFk _ n hn
      have h4 : n ≤ t.sup id := Finset.le_sup (f := id) hnt
      have h5 : t.sup id + 1 ≤ k := le_max_right _ _
      omega)
    have h3 : ‖∑ n ∈ F (ν k), x n‖ = ‖∑ n ∈ F (ν k), c k n + ∑ n ∈ F (ν k), Ψ (x n)‖ := by
      rw [← sum_add_distrib]
      have h5 := congrArg norm (hφ2 (ν k))
      rw [RCLike.norm_ofReal, abs_norm, map_sum] at h5
      rw [← h5]
      congr 1
      exact sum_congr rfl fun n _ => by change _ = (φ (ν k) (x n) - Ψ (x n)) + Ψ (x n); rw [sub_add_cancel]
    have h4 := (hFn (ν k)).trans (h3.trans_le (norm_add_le _ _))
    linarith
  refine ⟨hsummable, fun M s hs => ?_⟩
  have h1 := (hsummable.indicator M).hasSum
  have h2 : ∑' n, indicator M x n = s := by
    by_contra hne
    obtain ⟨f, -, hf⟩ := exists_dual_vector 𝕜 (∑' n, indicator M x n - s) (norm_ne_zero_iff.2 (sub_ne_zero.2 hne))
    have h3 := tendsto_nhds_unique (hs f) ((f.continuous.tendsto _).comp h1.tendsto_sum_nat)
    rw [map_sub, h3, sub_self] at hf
    exact sub_ne_zero.2 hne (by simpa using hf.symm)
  rw [h2] at h1
  exact ⟨h1, h1.tendsto_sum_nat⟩

end Thousand.OrliczPettis
