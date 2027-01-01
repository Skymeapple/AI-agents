import Mathlib.Order.Interval.Finset.Nat
import Thousand.AnalysisMercer

/-! # The Hilbert-Schmidt theorem -/

open Filter Topology Set Module.End
open scoped InnerProductSpace

namespace Thousand.HilbertSchmidt

variable {𝕜 E : Type*} [RCLike 𝕜] [NormedAddCommGroup E] [InnerProductSpace 𝕜 E]

/-- Pythagoras for an orthonormal family. -/
lemma norm_sum_sq {ι : Type*} {e : ι → E} (he : Orthonormal 𝕜 e) (c : ι → 𝕜) (s : Finset ι) :
    ‖∑ i ∈ s, c i • e i‖ ^ 2 = ∑ i ∈ s, ‖c i‖ ^ 2 := by
  have h := he.inner_sum c c s
  rw [inner_self_eq_norm_sq_to_K] at h
  have h2 : ((‖∑ i ∈ s, c i • e i‖ ^ 2 : ℝ) : 𝕜) = ((∑ i ∈ s, ‖c i‖ ^ 2 : ℝ) : 𝕜) := by
    push_cast
    rw [h]
    exact Finset.sum_congr rfl fun i _ => RCLike.conj_mul _
  exact_mod_cast h2

/-- Only finitely many members of an orthonormal family of eigenvectors of a compact operator have an eigenvalue of absolute
value at least `ε`. -/
lemma finite_large {ι : Type*} {T : E →L[𝕜] E} (hT : IsCompactOperator T) {e : ι → E} (he : Orthonormal 𝕜 e) {ν : ι → 𝕜}
    (hν : ∀ i, T (e i) = ν i • e i) {ε : ℝ} (hε : 0 < ε) : {i | ε ≤ ‖ν i‖}.Finite := by
  by_contra hinf
  have hinf : {i | ε ≤ ‖ν i‖}.Infinite := hinf
  let s := hinf.natEmbedding
  have hc := hT.isCompact_closure_image_closedBall 1
  obtain ⟨a, -, φ, hφ, hlim⟩ := hc.tendsto_subseq (x := fun n => T (e (s n))) fun n =>
    subset_closure ⟨_, by simp [he.1], rfl⟩
  have hcau := hlim.cauchySeq
  obtain ⟨N, hN⟩ := Metric.cauchySeq_iff'.1 hcau ε hε
  have h1 := hN (N + 1) (Nat.le_succ N)
  have hne : ((s (φ (N + 1)) : {i | ε ≤ ‖ν i‖}) : ι) ≠ s (φ N) := fun h =>
    absurd (hφ.injective (s.injective (Subtype.ext h))) (Nat.succ_ne_self N)
  have h2 : ‖ν (s (φ (N + 1))) • e (s (φ (N + 1))) - ν (s (φ N)) • e (s (φ N))‖ ^ 2
      = ‖ν (s (φ (N + 1)))‖ ^ 2 + ‖ν (s (φ N))‖ ^ 2 := by
    rw [@norm_sub_sq 𝕜, inner_smul_left, inner_smul_right, he.2 hne, norm_smul, norm_smul, he.1, he.1]; simp
  simp only [Function.comp_apply] at h1
  rw [dist_eq_norm, hν, hν] at h1
  have h3 : ε ≤ ‖ν (s (φ (N + 1)))‖ := (s (φ (N + 1))).2
  have h4 := norm_nonneg (ν (s (φ (N + 1))) • e (s (φ (N + 1))) - ν (s (φ N)) • e (s (φ N)))
  nlinarith [sq_nonneg ‖ν (s (φ N))‖]

/-- A family of nonzero numbers of which only finitely many are large can be listed in decreasing order of absolute value, by a finite
initial segment of `ℕ` or by all of `ℕ`. -/
lemma exists_enumeration {J : Type*} (r : J → ℝ) (hr : ∀ i, 0 < r i) (hfin : ∀ ε > 0, {i | ε ≤ r i}.Finite) :
    ∃ (I : Set ℕ) (σ : I ≃ J), IsLowerSet I ∧ Antitone fun n => r (σ n) := by
  classical
  letI : LinearOrder J := linearOrderOfSTO WellOrderingRel
  let lt : J → J → Prop := fun j i => r i < r j ∨ r i = r j ∧ j < i
  have hirr : ∀ i, ¬ lt i i := fun i h => h.elim (lt_irrefl _) fun h => lt_irrefl _ h.2
  have htrans : ∀ {i j k}, lt i j → lt j k → lt i k := fun {i j k} h1 h2 => by
    rcases h1 with h1 | h1 <;> rcases h2 with h2 | h2
    · exact .inl (h2.trans h1)
    · exact .inl (by rw [h2.1]; exact h1)
    · exact .inl (by rw [← h1.1]; exact h2)
    · exact .inr ⟨h2.1.trans h1.1, h1.2.trans h2.2⟩
  have htri : ∀ i j, lt i j ∨ i = j ∨ lt j i := fun i j => by
    rcases lt_trichotomy (r i) (r j) with h | h | h
    · exact .inr (.inr (.inl h))
    · rcases lt_trichotomy i j with h' | h' | h'
      exacts [.inl (.inr ⟨h.symm, h'⟩), .inr (.inl h'), .inr (.inr (.inr ⟨h, h'⟩))]
    · exact .inl (.inl h)
  have hf : ∀ i, {j | lt j i}.Finite := fun i => (hfin (r i) (hr i)).subset fun j hj => hj.elim le_of_lt fun h => h.1.le
  let ρ : J → ℕ := fun i => (hf i).toFinset.card
  have hρ : ∀ {i j}, lt i j → ρ i < ρ j := fun {i j} h => by
    refine Finset.card_lt_card (Finset.ssubset_iff_of_subset (fun k hk => ?_) |>.2 ⟨i, ?_, ?_⟩)
    · rw [Finite.mem_toFinset] at hk ⊢; exact htrans hk h
    · rw [Finite.mem_toFinset]; exact h
    · rw [Finite.mem_toFinset]; exact hirr i
  have hinj : Function.Injective ρ := fun i j h => by
    rcases htri i j with h' | h' | h'
    exacts [absurd h (hρ h').ne, h', absurd h (hρ h').ne']
  have hlow : ∀ n i, n ≤ ρ i → ∃ j, ρ j = n := fun n i => by
    induction hk : ρ i using Nat.strong_induction_on generalizing i with
    | _ k ih =>
      intro hn
      rcases hn.eq_or_lt with h | h
      · exact ⟨i, by rw [hk, h]⟩
      · -- the values of `ρ` on the predecessors of `i` are `card` different numbers below `ρ i`
        by_contra hcon
        have hmap : ∀ j ∈ (hf i).toFinset, ρ j ∈ (Finset.range (ρ i)).erase n := fun j hj => by
          rw [Finite.mem_toFinset] at hj
          exact Finset.mem_erase.2 ⟨fun h => hcon ⟨j, h⟩, Finset.mem_range.2 (hρ hj)⟩
        have h1 := Finset.card_le_card_of_injOn ρ hmap hinj.injOn
        rw [Finset.card_erase_of_mem (Finset.mem_range.2 (by omega)), Finset.card_range] at h1
        have : (hf i).toFinset.card = ρ i := rfl
        omega
  refine ⟨range ρ, (Equiv.ofInjective ρ hinj).symm, fun a b hba ha => ?_, fun a b hab => ?_⟩
  · obtain ⟨i, rfl⟩ := ha
    exact hlow b i hba
  · by_contra hcon
    have h1 : lt ((Equiv.ofInjective ρ hinj).symm b) ((Equiv.ofInjective ρ hinj).symm a) := .inl (not_le.1 hcon)
    have h2 := hρ h1
    have h3 : ∀ c : range ρ, ρ ((Equiv.ofInjective ρ hinj).symm c) = c := fun c =>
      congrArg Subtype.val ((Equiv.ofInjective ρ hinj).apply_symm_apply c)
    rw [h3, h3] at h2
    exact absurd hab (not_le.2 h2)

/-- Q2022775, **Hilbert–Schmidt theorem**: let `T` be a compact self-adjoint operator on a real or complex Hilbert space. Then there are
a finite or infinite sequence of nonzero real numbers `l n` (indexed by an initial segment `I` of `ℕ`), `|l n|` nonincreasing, with
`l n → 0` if `I` is infinite (only finitely many exceed any given `ε > 0`), and orthonormal vectors `e n` with `T (e n) = l n • e n`,
that span a dense subspace of the closure of the range of `T`, such that `T x = ∑ l n ⟪e n, x⟫ e n` for every `x`; the series of
operators converges also in the operator norm. -/
theorem hilbert_schmidt [CompleteSpace E] {T : E →L[𝕜] E} (hT : IsCompactOperator T) (hs : IsSelfAdjoint T) :
    ∃ (I : Set ℕ) (l : I → ℝ) (e : I → E), IsLowerSet I ∧ (∀ n, l n ≠ 0) ∧ (Antitone fun n => |l n|) ∧ Tendsto l cofinite (𝓝 0) ∧
      Orthonormal 𝕜 e ∧ (∀ n, T (e n) = (l n : 𝕜) • e n) ∧
      closure (Submodule.span 𝕜 (range e) : Set E) = closure (range T) ∧
      (∀ x, HasSum (fun n => ((l n : 𝕜) * ⟪e n, x⟫_𝕜) • e n) (T x)) ∧
      HasSum (fun n => (l n : 𝕜) • InnerProductSpace.rankOne 𝕜 (e n) (e n)) T := by
  have hsym : (T : E →ₗ[𝕜] E).IsSymmetric := ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric.1 hs
  obtain ⟨ι, b, ν, hb⟩ := Thousand.Mercer.exists_eigenbasis hT hsym
  have hreal : ∀ i, ((RCLike.re (ν i) : ℝ) : 𝕜) = ν i := fun i => by
    have h1 := hsym (b i) (b i)
    simp only [ContinuousLinearMap.coe_coe, hb, inner_smul_left, inner_smul_right] at h1
    rw [inner_self_eq_norm_sq_to_K, b.orthonormal.1] at h1
    exact RCLike.conj_eq_iff_re.1 (by simpa using h1)
  let J := {i // ν i ≠ 0}
  have heJ : Orthonormal 𝕜 fun i : J => b i := b.orthonormal.comp _ Subtype.val_injective
  obtain ⟨I, σ, hI, hanti⟩ := exists_enumeration (fun i : J => ‖ν i‖) (fun i => norm_pos_iff.2 i.2) fun ε hε =>
    finite_large hT heJ (fun i => hb i) hε
  let l : I → ℝ := fun n => RCLike.re (ν (σ n))
  let e : I → E := fun n => b (σ n)
  have hlν : ∀ n, (l n : 𝕜) = ν (σ n) := fun n => hreal _
  have habs : ∀ n, |l n| = ‖ν (σ n)‖ := fun n => by rw [← hlν, RCLike.norm_ofReal]
  have heo : Orthonormal 𝕜 e := heJ.comp σ σ.injective
  have hTe : ∀ n, T (e n) = (l n : 𝕜) • e n := fun n => by rw [hlν]; exact hb _
  have hexp : ∀ x, HasSum (fun n => ((l n : 𝕜) * ⟪e n, x⟫_𝕜) • e n) (T x) := fun x => by
    have h1 : HasSum (fun i => (ν i * ⟪b i, x⟫_𝕜) • b i) (T x) := by
      have := (b.hasSum_repr x).mapL T
      refine this.congr_fun fun i => ?_
      rw [map_smul, hb, smul_smul, b.repr_apply_apply, mul_comm]
    have h2 : HasSum ((fun i => (ν i * ⟪b i, x⟫_𝕜) • b i) ∘ (Subtype.val : J → ι)) (T x) :=
      (Function.Injective.hasSum_iff Subtype.val_injective fun i hi => by
        have : ν i = 0 := by by_contra h; exact hi ⟨⟨i, h⟩, rfl⟩
        rw [this, zero_mul, zero_smul]).2 h1
    have h3 := (Equiv.hasSum_iff σ).2 h2
    refine h3.congr_fun fun n => ?_
    simp only [Function.comp_apply, hlν, e]
  have hfinl : ∀ ε > 0, {n | ε ≤ |l n|}.Finite := fun ε hε => by
    have := finite_large hT heo hTe hε
    simpa only [RCLike.norm_ofReal] using this
  refine ⟨I, l, e, hI, fun n h => (σ n).2 (by rw [← hlν, h, RCLike.ofReal_zero]), fun m n hmn => by
      simp only [habs]; exact hanti hmn, ?_, heo, hTe, ?_, hexp, ?_⟩
  · rw [Metric.tendsto_nhds]
    intro ε hε
    refine (hfinl ε hε).subset fun n hn => ?_
    simpa [Real.dist_eq] using hn
  · apply Subset.antisymm
    · refine closure_mono fun y hy => ?_
      have : Submodule.span 𝕜 (range e) ≤ (T : E →ₗ[𝕜] E).range := by
        rw [Submodule.span_le]
        rintro _ ⟨n, rfl⟩
        refine ⟨(l n : 𝕜)⁻¹ • e n, ?_⟩
        have h0 : (l n : 𝕜) ≠ 0 := by rw [hlν]; exact (σ n).2
        rw [map_smul, ContinuousLinearMap.coe_coe, hTe, inv_smul_smul₀ h0]
      obtain ⟨x, hx⟩ := this hy
      exact ⟨x, hx⟩
    · refine closure_minimal ?_ isClosed_closure
      rintro _ ⟨x, rfl⟩
      refine isClosed_closure.mem_of_tendsto (hexp x) (Eventually.of_forall fun s => subset_closure ?_)
      exact Submodule.sum_mem _ fun n _ => Submodule.smul_mem _ _ (Submodule.subset_span ⟨n, rfl⟩)
  · rw [HasSum, SummationFilter.unconditional_filter, Metric.tendsto_atTop]
    intro ε hε
    refine ⟨(hfinl (ε / 2) (half_pos hε)).toFinset, fun s hs => ?_⟩
    rw [dist_eq_norm, norm_sub_rev]
    refine lt_of_le_of_lt (ContinuousLinearMap.opNorm_le_bound _ (half_pos hε).le fun x => ?_) (half_lt_self hε)
    have h1 : HasSum (fun n : {n // n ∉ s} => ((l n : 𝕜) * ⟪e n, x⟫_𝕜) • e n) ((T - ∑ n ∈ s, (l n : 𝕜) • InnerProductSpace.rankOne 𝕜 (e n) (e n)) x) := by
      have h2 := (s.hasSum_compl_iff (f := fun n => ((l n : 𝕜) * ⟪e n, x⟫_𝕜) • e n) (a := (T - ∑ n ∈ s, (l n : 𝕜) • InnerProductSpace.rankOne 𝕜 (e n) (e n)) x)).2
      refine h2 ?_
      convert! hexp x using 1
      simp [smul_smul]
    refine le_of_tendsto h1.norm (Eventually.of_forall fun u => ?_)
    have h3 : ‖∑ n ∈ u, ((l n : 𝕜) * ⟪e n, x⟫_𝕜) • e n‖ ^ 2 ≤ (ε / 2 * ‖x‖) ^ 2 := by
      have heu : Orthonormal 𝕜 fun n : {n // n ∉ s} => e n := heo.comp _ Subtype.val_injective
      rw [norm_sum_sq heu fun n => (l n : 𝕜) * ⟪e n, x⟫_𝕜]
      calc ∑ n ∈ u, ‖(l n : 𝕜) * ⟪e n, x⟫_𝕜‖ ^ 2 ≤ ∑ n ∈ u, (ε / 2) ^ 2 * ‖⟪e n, x⟫_𝕜‖ ^ 2 := by
            refine Finset.sum_le_sum fun n _ => ?_
            have h4 : |l n| ≤ ε / 2 := by
              by_contra hcon
              exact n.2 (hs ((Finite.mem_toFinset _).2 (not_le.1 hcon).le))
            rw [norm_mul, RCLike.norm_ofReal, mul_pow]
            gcongr
        _ ≤ (ε / 2) ^ 2 * ‖x‖ ^ 2 := by
            rw [← Finset.mul_sum]
            gcongr
            exact heu.sum_inner_products_le x
        _ = _ := by ring
    exact le_of_sq_le_sq h3 (by positivity)

end Thousand.HilbertSchmidt
