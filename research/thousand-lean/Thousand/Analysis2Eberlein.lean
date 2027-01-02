import Mathlib.Analysis.Normed.Module.DoubleDual
import Mathlib.Analysis.Normed.Module.WeakDual
import Mathlib.Analysis.Normed.Operator.BanachSteinhaus
import Mathlib.Topology.MetricSpace.PiNat
import Mathlib.Topology.Sequences
import Thousand.Analysis2Tools

/-! # The Eberlein–Šmulian theorem -/

open Filter Topology Set NormedSpace

namespace Thousand.Eberlein

variable {𝕜 X : Type*} [RCLike 𝕜] [NormedAddCommGroup X] [NormedSpace 𝕜 X]

/-- Every sequence in `A` has a subsequence converging weakly to a point of `X`. -/
def RelSeqCompact (𝕜 : Type*) [RCLike 𝕜] [NormedSpace 𝕜 X] (A : Set X) : Prop :=
  ∀ u : ℕ → X, (∀ n, u n ∈ A) → ∃ (x : X) (φ : ℕ → ℕ), StrictMono φ ∧
    Tendsto (fun n => toWeakSpace 𝕜 X (u (φ n))) atTop (𝓝 (toWeakSpace 𝕜 X x))

/-- Every sequence in `A` has a weak cluster point in `X`. -/
def RelCountCompact (𝕜 : Type*) [RCLike 𝕜] [NormedSpace 𝕜 X] (A : Set X) : Prop :=
  ∀ u : ℕ → X, (∀ n, u n ∈ A) → ∃ x : X,
    MapClusterPt (toWeakSpace 𝕜 X x) atTop fun n => toWeakSpace 𝕜 X (u n)

/-- Functionals are weakly continuous. -/
lemma continuous_eval (f : StrongDual 𝕜 X) : Continuous fun x : WeakSpace 𝕜 X => f ((toWeakSpace 𝕜 X).symm x) :=
  WeakBilin.eval_continuous (topDualPairing 𝕜 X).flip f

lemma cluster_eval {u : ℕ → X} {x : X} (h : MapClusterPt (toWeakSpace 𝕜 X x) atTop fun n => toWeakSpace 𝕜 X (u n))
    (f : StrongDual 𝕜 X) {ε : ℝ} (hε : 0 < ε) : ∃ᶠ n in atTop, ‖f (u n) - f x‖ < ε := by
  have h1 := h.continuousAt_comp (continuous_eval f).continuousAt
  have h2 := h1.frequently (Metric.ball_mem_nhds _ hε)
  refine h2.mono fun n hn => ?_
  have hn : dist (f (u n)) (f x) < ε := hn
  rwa [dist_eq_norm] at hn

/-- The cluster points of a sequence lie in its closed span. -/
lemma cluster_mem {u : ℕ → X} {x : X} (h : MapClusterPt (toWeakSpace 𝕜 X x) atTop fun n => toWeakSpace 𝕜 X (u n)) :
    x ∈ (Submodule.span 𝕜 (range u)).topologicalClosure := by
  by_contra hx
  obtain ⟨f, hf1, hf2⟩ := Analysis2Tools.exists_separating (Submodule.isClosed_topologicalClosure _) hx
  obtain ⟨n, hn⟩ := (cluster_eval h f (norm_pos_iff.2 hf1)).exists
  rw [hf2 _ (Submodule.le_topologicalClosure _ (Submodule.subset_span ⟨n, rfl⟩)), zero_sub, norm_neg] at hn
  exact lt_irrefl _ hn

/-- A set whose sequences have weak cluster points is bounded. -/
lemma RelCountCompact.isBounded {A : Set X} (hA : RelCountCompact 𝕜 A) : Bornology.IsBounded A := by
  have h1 : ∀ f : StrongDual 𝕜 X, ∃ C, ∀ a : A, ‖inclusionInDoubleDual 𝕜 X a f‖ ≤ C := fun f => by
    by_contra hcon
    push Not at hcon
    choose a ha using fun n : ℕ => hcon n
    obtain ⟨x, hx⟩ := hA (fun n => a n) fun n => (a n).2
    obtain ⟨n, hn1, hn2⟩ := ((cluster_eval hx f one_pos).and_eventually
      (eventually_ge_atTop ⌈‖f x‖ + 1⌉₊)).exists
    have h2 : (n : ℝ) < ‖f (a n)‖ := ha n
    have h3 : ‖f x‖ + 1 ≤ n := Nat.ceil_le.1 hn2
    have h4 := norm_le_norm_add_norm_sub (f x) (f (a n))
    rw [norm_sub_rev] at h4
    linarith
  obtain ⟨C, hC⟩ := banach_steinhaus h1
  refine isBounded_iff_forall_norm_le.2 ⟨C, fun a ha => ?_⟩
  have h2 := hC ⟨a, ha⟩
  rwa [show ‖inclusionInDoubleDual 𝕜 X a‖ = ‖a‖ from (inclusionInDoubleDualLi (𝕜 := 𝕜) (E := X)).norm_map a] at h2

/-- The span of a countable set is approximated by a sequence. -/
lemma exists_dense_seq {Z : Type*} [NormedAddCommGroup Z] [NormedSpace 𝕜 Z] {c : Set Z} (hc : c.Countable) :
    ∃ d : ℕ → Z, ∀ v ∈ Submodule.span 𝕜 c, ∀ ε : ℝ, 0 < ε → ∃ k, ‖v - d k‖ < ε := by
  obtain ⟨c, hc, hc2⟩ : TopologicalSpace.IsSeparable (Submodule.span 𝕜 c : Set Z) := hc.isSeparable.span
  have h : ∃ d : ℕ → Z, c ⊆ range d := by
    rcases c.eq_empty_or_nonempty with rfl | hne
    · exact ⟨0, empty_subset _⟩
    · obtain ⟨d, rfl⟩ := hc.exists_eq_range hne; exact ⟨d, subset_rfl⟩
  obtain ⟨d, hd⟩ := h
  refine ⟨d, fun v hv ε hε => ?_⟩
  obtain ⟨_, ⟨k, rfl⟩, hk⟩ := Metric.mem_closure_iff.1 (closure_mono hd (hc2 hv)) ε hε
  exact ⟨k, by rwa [← dist_eq_norm]⟩

/-- Approximation of `F - J x` in a subspace. -/
lemma exists_approx {Z : Type*} [NormedAddCommGroup Z] [NormedSpace 𝕜 Z] {F : Z} {J : X →L[𝕜] Z} {S : Submodule 𝕜 X}
    {W : Submodule 𝕜 Z} (hF : F ∈ W) (hJ : ∀ z ∈ S, J z ∈ W) {x : X} (hx : x ∈ S.topologicalClosure)
    {ε : ℝ} (hε : 0 < ε) : ∃ w ∈ W, ‖F - J x - w‖ < ε := by
  have h1 : F - J x ∈ closure (W : Set Z) :=
    map_mem_closure (f := fun z => F - J z) (continuous_const.sub J.continuous) hx
      fun z hz => W.sub_mem hF (hJ z hz)
  obtain ⟨w, hw, h⟩ := Metric.mem_closure_iff.1 h1 ε hε
  exact ⟨w, hw, by rwa [← dist_eq_norm]⟩

section Whitley

set_option maxHeartbeats 1000000 in
/-- **Whitley's construction**: an element `F` of the weak-* closure of `A` in the bidual belongs to `X`. -/
theorem mem_range {A : Set X} (hA : RelCountCompact 𝕜 A) (F : StrongDual 𝕜 (StrongDual 𝕜 X))
    (hF : ∀ (s : Finset (StrongDual 𝕜 X)) (ε : ℝ), 0 < ε → ∃ a ∈ A, ∀ g ∈ s, ‖F g - g a‖ < ε) :
    ∃ x : X, inclusionInDoubleDual 𝕜 X x = F := by
  classical
  let J := inclusionInDoubleDual 𝕜 X
  -- almost norming functionals
  have hnorming : ∀ Φ : StrongDual 𝕜 (StrongDual 𝕜 X), ∃ g : StrongDual 𝕜 X, ‖g‖ ≤ 1 ∧ ‖Φ‖ ≤ 2 * ‖Φ g‖ := fun Φ => by
    by_cases h0 : Φ = 0
    · exact ⟨0, by simp, by rw [(norm_eq_zero (E := StrongDual 𝕜 (StrongDual 𝕜 X))).2 h0]; positivity⟩
    obtain ⟨g, hg1, hg2⟩ := Φ.exists_lt_apply_of_lt_opNorm (half_lt_self (norm_pos_iff.2 h0))
    exact ⟨g, hg1.le, by linarith⟩
  choose N hN1 hN2 using hnorming
  -- dense sequences in the finite-dimensional spans
  let V : List X → Submodule 𝕜 (StrongDual 𝕜 (StrongDual 𝕜 X)) := fun l => Submodule.span 𝕜 (insert F (J '' {a | a ∈ l}))
  have hVsep : ∀ l, ∃ d : ℕ → StrongDual 𝕜 (StrongDual 𝕜 X), ∀ v ∈ V l, ∀ ε : ℝ, 0 < ε →
      ∃ k, ‖v - d k‖ < ε := fun l =>
    exists_dense_seq (𝕜 := 𝕜) (Z := StrongDual 𝕜 (StrongDual 𝕜 X)) ((l.finite_toSet.image J).insert F).countable
  choose D hD using hVsep
  -- the recursive choice
  let s : List X → Finset (StrongDual 𝕜 X) := fun l =>
    (l.tails.toFinset ×ˢ Finset.range (l.length + 1)).image fun p => N (D p.1 p.2)
  choose G hGA hG using fun l : List X => hF (s l) (1 / ((l.length : ℝ) + 1)) (by positivity)
  let L : ℕ → List X := fun n => Nat.rec [] (fun _ l => G l :: l) n
  have hL : ∀ n, L (n + 1) = G (L n) :: L n := fun n => rfl
  have hlen : ∀ n, (L n).length = n := fun n => by
    induction n with
    | zero => rfl
    | succ n ih => rw [hL, List.length_cons, ih]
  have hsuf : ∀ m n, m ≤ n → L m <:+ L n := fun m n h => by
    induction n, h using Nat.le_induction with
    | base => exact List.suffix_rfl
    | succ n _ ih => rw [hL]; exact ih.trans (List.suffix_cons _ _)
  let a : ℕ → X := fun n => G (L n)
  have ha : ∀ m k n, m ≤ n → k ≤ n → ‖F (N (D (L m) k)) - N (D (L m) k) (a n)‖ < 1 / ((n : ℝ) + 1) :=
    fun m k n hm hk => by
      have h1 := hG (L n) (N (D (L m) k)) (Finset.mem_image.2 ⟨(L m, k), Finset.mem_product.2
        ⟨List.mem_toFinset.2 ((List.mem_tails _ _).2 (hsuf m n hm)),
          Finset.mem_range.2 (by rw [hlen]; exact Nat.lt_succ_of_le hk)⟩, rfl⟩)
      rwa [hlen] at h1
  have haL : ∀ n, a n ∈ L (n + 1) := fun n => by rw [hL]; exact List.mem_cons_self
  obtain ⟨x, hx⟩ := hA a fun n => hGA _
  -- `F - x` vanishes at the chosen functionals
  have hzero : ∀ m k, F (N (D (L m) k)) = N (D (L m) k) x := fun m k => by
    by_contra hne
    have hpos : 0 < ‖F (N (D (L m) k)) - N (D (L m) k) x‖ := norm_pos_iff.2 (sub_ne_zero.2 hne)
    set δ := ‖F (N (D (L m) k)) - N (D (L m) k) x‖ with hδ
    obtain ⟨n₀, hn₀⟩ := exists_nat_one_div_lt (half_pos hpos)
    obtain ⟨n, hn1, hn2⟩ := ((cluster_eval hx (N (D (L m) k)) (half_pos hpos)).and_eventually
      (eventually_ge_atTop (max n₀ (max m k)))).exists
    have h1 := ha m k n ((le_max_left _ _).trans ((le_max_right _ _).trans hn2))
      ((le_max_right _ _).trans ((le_max_right _ _).trans hn2))
    have h2 : (1 : ℝ) / (n + 1) ≤ 1 / (n₀ + 1) :=
      one_div_le_one_div_of_le (by positivity) (by exact_mod_cast Nat.succ_le_succ ((le_max_left _ _).trans hn2))
    have h3 := norm_sub_le_norm_sub_add_norm_sub (F (N (D (L m) k))) (N (D (L m) k) (a n)) (N (D (L m) k) x)
    rw [← hδ] at h3
    linarith
  -- `F - x` is in the closure of the union of the spans
  let W : Submodule 𝕜 (StrongDual 𝕜 (StrongDual 𝕜 X)) := Submodule.span 𝕜 (insert F (range fun n => J (a n)))
  have hWV : ∀ w ∈ W, ∃ m, w ∈ V (L m) := fun w hw => by
    have hmono : ∀ m n, m ≤ n → V (L m) ≤ V (L n) := fun m n h =>
      Submodule.span_mono (insert_subset_insert (image_mono fun _ hz => (hsuf m n h).subset hz))
    induction hw using Submodule.span_induction with
    | mem w hw =>
      rcases hw with rfl | ⟨n, rfl⟩
      · exact ⟨0, Submodule.subset_span (mem_insert _ _)⟩
      · exact ⟨n + 1, Submodule.subset_span (mem_insert_of_mem _ ⟨a n, haL n, rfl⟩)⟩
    | zero => exact ⟨0, Submodule.zero_mem _⟩
    | add u v _ _ hu hv =>
      obtain ⟨m, hm⟩ := hu
      obtain ⟨n, hn⟩ := hv
      exact ⟨max m n, Submodule.add_mem _ (hmono _ _ (le_max_left _ _) hm) (hmono _ _ (le_max_right _ _) hn)⟩
    | smul c u _ hu => obtain ⟨m, hm⟩ := hu; exact ⟨m, Submodule.smul_mem _ _ hm⟩
  have h1 : ∀ z ∈ Submodule.span 𝕜 (range a), J z ∈ W := fun z hz => by
    induction hz using Submodule.span_induction with
    | mem z hz => obtain ⟨n, rfl⟩ := hz; exact Submodule.subset_span (mem_insert_of_mem _ ⟨n, rfl⟩)
    | zero => rw [map_zero]; exact W.zero_mem
    | add u v _ _ hu hv => rw [map_add]; exact W.add_mem hu hv
    | smul c u _ hu => rw [map_smul]; exact W.smul_mem c hu
  have hle : ∀ ε : ℝ, 0 < ε → ‖F - J x‖ ≤ 6 * ε := fun ε hε => by
    obtain ⟨w, hw, hw2⟩ := exists_approx (𝕜 := 𝕜) (Z := StrongDual 𝕜 (StrongDual 𝕜 X))
      (Submodule.subset_span (mem_insert _ _) : F ∈ W) h1 (cluster_mem hx) hε
    obtain ⟨m, hm⟩ := hWV w hw
    obtain ⟨k, hk⟩ := hD _ w hm ε hε
    have h1 : ‖F - J x - D (L m) k‖ ≤ 2 * ε := by
      have := norm_sub_le_norm_sub_add_norm_sub (F - J x) w (D (L m) k)
      linarith
    have h2 : (F - J x) (N (D (L m) k)) = 0 := by
      change F (N (D (L m) k)) - N (D (L m) k) x = 0
      rw [hzero, sub_self]
    have h3 : ‖D (L m) k (N (D (L m) k))‖ ≤ 2 * ε := by
      have h4 : D (L m) k (N (D (L m) k)) = -(F - J x - D (L m) k) (N (D (L m) k)) := by
        change _ = -((F - J x) (N (D (L m) k)) - D (L m) k (N (D (L m) k)))
        rw [h2, zero_sub, neg_neg]
      rw [h4, norm_neg]
      exact (ContinuousLinearMap.le_of_opNorm_le_of_le _ h1 (hN1 _)).trans (by linarith)
    have h5 := hN2 (D (L m) k)
    have h6 := norm_le_norm_add_norm_sub' (F - J x) (D (L m) k)
    linarith
  refine ⟨x, ?_⟩
  have h1 : ‖F - J x‖ ≤ 0 := le_of_forall_pos_le_add fun ε hε => by
    have := hle (ε / 6) (by positivity); linarith
  exact (sub_eq_zero.1 (norm_le_zero_iff.1 h1)).symm

end Whitley

lemma isCompact_of_relCountCompact {A : Set X} (hA : RelCountCompact 𝕜 A) :
    IsCompact (closure (toWeakSpace 𝕜 X '' A)) := by
  refine isCompact_closure_of_isBounded 𝕜 X _ ?_ fun F hF => ?_
  · rw [preimage_image_eq _ (toWeakSpace 𝕜 X).injective]; exact hA.isBounded
  obtain ⟨x, hx⟩ := mem_range hA (WeakDual.toStrongDual F) fun s ε hε => by
    have h1 : IsOpen {Φ : WeakDual 𝕜 (StrongDual 𝕜 X) | ∀ g ∈ s, ‖F g - Φ g‖ < ε} := by
      have : {Φ : WeakDual 𝕜 (StrongDual 𝕜 X) | ∀ g ∈ s, ‖F g - Φ g‖ < ε} = ⋂ g ∈ s, {Φ | ‖F g - Φ g‖ < ε} := by
        ext; simp
      rw [this]
      exact isOpen_biInter_finset fun g _ =>
        isOpen_lt (continuous_const.sub (WeakDual.eval_continuous g)).norm continuous_const
    obtain ⟨_, h2, _, ⟨a, ha, rfl⟩, rfl⟩ := mem_closure_iff.1 hF _ h1 (by simpa using fun _ _ => hε)
    exact ⟨a, ha, h2⟩
  exact ⟨toWeakSpace 𝕜 X x, hx⟩

lemma relSeqCompact_of_isCompact {A : Set X} (hA : IsCompact (closure (toWeakSpace 𝕜 X '' A))) :
    RelSeqCompact 𝕜 A := by
  intro u hu
  let Y : Submodule 𝕜 X := (Submodule.span 𝕜 (range u)).topologicalClosure
  have hYc : IsClosed (Y : Set X) := Submodule.isClosed_topologicalClosure _
  have hYw : IsClosed (toWeakSpace 𝕜 X '' (Y : Set X)) := by
    have h1 : toWeakSpace 𝕜 X '' (Y : Set X) =
        ⋂ f : {f : StrongDual 𝕜 X // ∀ y ∈ Y, f y = 0}, {x | f.1 ((toWeakSpace 𝕜 X).symm x) = 0} := by
      ext x
      rw [mem_iInter]
      constructor
      · rintro ⟨y, hy, rfl⟩ f; simpa using f.2 y hy
      · intro h
        refine ⟨(toWeakSpace 𝕜 X).symm x, ?_, by simp⟩
        by_contra hx
        obtain ⟨f, hf1, hf2⟩ := Analysis2Tools.exists_separating hYc hx
        exact hf1 (h ⟨f, hf2⟩)
    rw [h1]
    exact isClosed_iInter fun f => isClosed_eq (continuous_eval f.1) continuous_const
  let K := closure (toWeakSpace 𝕜 X '' A) ∩ toWeakSpace 𝕜 X '' (Y : Set X)
  have hK : IsCompact K := hA.inter_right hYw
  haveI : CompactSpace K := isCompact_iff_compactSpace.1 hK
  -- countably many functionals separate the points of `K`
  have hsep : TopologicalSpace.IsSeparable (Y : Set X) := ((countable_range u).isSeparable.span).closure
  obtain ⟨c, hc, hc2⟩ := hsep
  obtain ⟨d, hd⟩ : ∃ d : ℕ → X, (Y : Set X) ⊆ closure (range d) := by
    rcases c.eq_empty_or_nonempty with rfl | hne
    · exact ⟨0, hc2.trans (by simp)⟩
    · obtain ⟨d, rfl⟩ := hc.exists_eq_range hne; exact ⟨d, hc2⟩
  choose g hg1 hg2 using fun n => exists_dual_vector'' 𝕜 (d n)
  have hpts : ∀ y ∈ Y, (∀ n, g n y = 0) → y = 0 := fun y hy h0 => by
    refine norm_le_zero_iff.1 (le_of_forall_pos_le_add fun ε hε => ?_)
    obtain ⟨_, ⟨n, rfl⟩, hn⟩ := Metric.mem_closure_iff.1 (hd hy) (ε / 2) (half_pos hε)
    rw [dist_eq_norm] at hn
    have h1 : ‖d n‖ ≤ ‖d n - y‖ := by
      have h2 : g n (d n - y) = ‖d n‖ := by rw [map_sub, h0, sub_zero, hg2]
      have h3 := (g n).le_of_opNorm_le (hg1 n) (d n - y)
      rwa [h2, one_mul, RCLike.norm_ofReal, abs_norm] at h3
    rw [norm_sub_rev] at h1
    have h4 := norm_le_norm_add_norm_sub' y (d n)
    linarith
  haveI : TopologicalSpace.MetrizableSpace K := by
    refine Metric.PiNatEmbed.TopologicalSpace.MetrizableSpace.of_countable_separating
      (fun (n : ℕ) (x : K) => g n ((toWeakSpace 𝕜 X).symm x)) (fun n => (continuous_eval (g n)).comp continuous_subtypeVal)
      fun x y hxy => ?_
    by_contra hcon
    push Not at hcon
    obtain ⟨x', hx', hx2⟩ := x.2.2
    obtain ⟨y', hy', hy2⟩ := y.2.2
    have h1 := hpts (x' - y') (Y.sub_mem hx' hy') fun n => by
      have := hcon n
      rw [← hx2, ← hy2] at this
      rw [map_sub, sub_eq_zero]; simpa using this
    exact hxy (Subtype.ext (by rw [← hx2, ← hy2, sub_eq_zero.1 h1]))
  letI : MetricSpace K := TopologicalSpace.metrizableSpaceMetric K
  have huK : ∀ n, toWeakSpace 𝕜 X (u n) ∈ K := fun n =>
    ⟨subset_closure ⟨_, hu n, rfl⟩, ⟨_, Submodule.le_topologicalClosure _ (Submodule.subset_span ⟨n, rfl⟩), rfl⟩⟩
  obtain ⟨x, φ, hφ, hlim⟩ := CompactSpace.tendsto_subseq fun n => (⟨_, huK n⟩ : K)
  refine ⟨(toWeakSpace 𝕜 X).symm x, φ, hφ, ?_⟩
  rw [LinearEquiv.apply_symm_apply]
  exact (continuous_subtypeVal.tendsto x).comp hlim

/-- Q2226650, **Eberlein–Šmulian theorem**: for a subset `A` of a (real or complex) Banach space `X` the
following are equivalent: every sequence in `A` has a weakly convergent subsequence (with limit in `X`); every
sequence in `A` has a weak cluster point in `X`; the weak closure of `A` is weakly compact. (The proof does not
use the completeness of `X`.) -/
theorem eberlein_smulian (A : Set X) :
    List.TFAE [RelSeqCompact 𝕜 A, RelCountCompact 𝕜 A, IsCompact (closure (toWeakSpace 𝕜 X '' A))] := by
  tfae_have 1 → 2 := fun h u hu => by
    obtain ⟨x, φ, hφ, hlim⟩ := h u hu
    exact ⟨x, (hlim.mapClusterPt).of_comp hφ.tendsto_atTop⟩
  tfae_have 2 → 3 := isCompact_of_relCountCompact
  tfae_have 3 → 1 := relSeqCompact_of_isCompact
  tfae_finish

end Thousand.Eberlein
