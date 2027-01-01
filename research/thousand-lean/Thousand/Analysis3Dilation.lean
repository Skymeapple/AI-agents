import Thousand.AnalysisMercer
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.Normed.Operator.Extend

/-! # Tools for dilation theorems, and Sz.-Nagy's dilation theorem -/

open Filter Topology
open scoped ComplexConjugate InnerProductSpace

namespace Thousand.Dilation

section Tools

variable {𝕜 : Type*} [RCLike 𝕜] {X K L : Type*} [NormedAddCommGroup K] [InnerProductSpace 𝕜 K]
  [NormedAddCommGroup L] [InnerProductSpace 𝕜 L]

variable (𝕜) in
/-- The family `f` is total: its span is dense. -/
def Total (f : X → K) : Prop := (Submodule.span 𝕜 (Set.range f)).topologicalClosure = ⊤

lemma Total.denseRange {f : X → K} (hf : Total 𝕜 f) : DenseRange (Finsupp.linearCombination 𝕜 f) := by
  have h : (Submodule.span 𝕜 (Set.range f) : Set K) = Set.range (Finsupp.linearCombination 𝕜 f) := by
    rw [← Finsupp.range_linearCombination]; rfl
  rw [DenseRange, ← h]
  exact Submodule.dense_iff_topologicalClosure_eq_top.2 hf

lemma total_of_orthogonal [CompleteSpace K] {f : X → K} (h : ∀ z, (∀ x, ⟪f x, z⟫_𝕜 = 0) → z = 0) : Total 𝕜 f := by
  refine (Submodule.topologicalClosure_eq_top_iff).2 ((Submodule.eq_bot_iff _).2 fun z hz => h z fun x => ?_)
  exact (Submodule.mem_orthogonal _ _).1 hz _ (Submodule.subset_span ⟨x, rfl⟩)

lemma Total.ext {f : X → K} (hf : Total 𝕜 f) {S T : K →L[𝕜] L} (h : ∀ x, S (f x) = T (f x)) : S = T := by
  have h1 := hf.denseRange.equalizer S.continuous T.continuous (funext fun c => by
    simp only [Function.comp, Finsupp.linearCombination_apply, Finsupp.sum, map_sum, map_smul, h])
  exact ContinuousLinearMap.ext (congrFun h1)

lemma Total.ext_inner {f : X → K} (hf : Total 𝕜 f) {y z : K} (h : ∀ x, ⟪f x, y⟫_𝕜 = ⟪f x, z⟫_𝕜) : y = z := by
  have h1 : (fun w => ⟪w, y⟫_𝕜) = fun w => ⟪w, z⟫_𝕜 := hf.denseRange.equalizer (by fun_prop) (by fun_prop)
    (funext fun c => by simp only [Function.comp, Finsupp.linearCombination_apply, Finsupp.sum, sum_inner, inner_smul_left, h])
  exact ext_inner_left 𝕜 (congrFun h1)

/-- A bounded operator with given values on a total family. -/
lemma Total.exists_operator [CompleteSpace L] {f : X → K} (hf : Total 𝕜 f) {g : X → L} {C : ℝ}
    (h : ∀ c : X →₀ 𝕜, ‖Finsupp.linearCombination 𝕜 g c‖ ≤ C * ‖Finsupp.linearCombination 𝕜 f c‖) :
    ∃ T : K →L[𝕜] L, ∀ x, T (f x) = g x := by
  refine ⟨(Finsupp.linearCombination 𝕜 g).extendOfNorm (Finsupp.linearCombination 𝕜 f), fun x => ?_⟩
  have := LinearMap.extendOfNorm_eq hf.denseRange ⟨C, h⟩ (Finsupp.single x (1 : 𝕜))
  simpa [Finsupp.linearCombination_single] using this

lemma norm_sq_linearCombination (f : X → K) (c : X →₀ 𝕜) :
    (‖Finsupp.linearCombination 𝕜 f c‖ : 𝕜) ^ 2 =
      ∑ x ∈ c.support, ∑ y ∈ c.support, conj (c x) * c y * ⟪f x, f y⟫_𝕜 := by
  rw [← inner_self_eq_norm_sq_to_K, Finsupp.linearCombination_apply, Finsupp.sum, sum_inner]
  refine Finset.sum_congr rfl fun x _ => ?_
  rw [inner_sum]
  refine Finset.sum_congr rfl fun y _ => ?_
  rw [inner_smul_left, inner_smul_right, mul_assoc]

/-- Two total families with the same Gram matrix are unitarily equivalent. -/
lemma exists_unitary [CompleteSpace K] [CompleteSpace L] {f : X → K} {g : X → L} (hf : Total 𝕜 f) (hg : Total 𝕜 g)
    (h : ∀ x y, ⟪f x, f y⟫_𝕜 = ⟪g x, g y⟫_𝕜) : ∃ W : K ≃ₗᵢ[𝕜] L, ∀ x, W (f x) = g x := by
  have hn : ∀ c : X →₀ 𝕜, ‖Finsupp.linearCombination 𝕜 g c‖ = ‖Finsupp.linearCombination 𝕜 f c‖ := fun c => by
    have h1 := norm_sq_linearCombination (𝕜 := 𝕜) f c
    simp only [h] at h1
    rw [← norm_sq_linearCombination (𝕜 := 𝕜) g c] at h1
    have h2 : ‖Finsupp.linearCombination 𝕜 f c‖ ^ 2 = ‖Finsupp.linearCombination 𝕜 g c‖ ^ 2 := by exact_mod_cast h1
    exact ((pow_left_inj₀ (norm_nonneg _) (norm_nonneg _) two_ne_zero).1 h2).symm
  obtain ⟨S, hS⟩ := hf.exists_operator (g := g) (C := 1) fun c => by rw [hn, one_mul]
  obtain ⟨T, hT⟩ := hg.exists_operator (g := f) (C := 1) fun c => by rw [hn, one_mul]
  have h1 : T ∘L S = ContinuousLinearMap.id 𝕜 K := hf.ext fun x => by simp [hS, hT]
  have h2 : S ∘L T = ContinuousLinearMap.id 𝕜 L := hg.ext fun x => by simp [hS, hT]
  have hSn : ∀ z, ‖S z‖ = ‖z‖ := congrFun (show (fun z => ‖S z‖) = fun z => ‖z‖ from hf.denseRange.equalizer
    (by fun_prop) (by fun_prop) (funext fun c => by
      simp only [Function.comp]
      rw [← hn]; congr 1
      simp only [Finsupp.linearCombination_apply, Finsupp.sum, map_sum, map_smul, hS]))
  exact ⟨⟨LinearEquiv.ofLinear (S : K →ₗ[𝕜] L) (T : L →ₗ[𝕜] K) (LinearMap.ext fun x => congrArg (fun R : L →L[𝕜] L => R x) h2)
    (LinearMap.ext fun x => congrArg (fun R : K →L[𝕜] K => R x) h1), hSn⟩, hS⟩

end Tools

section Nagy

universe u v

variable {𝕜 : Type u} [RCLike 𝕜] {H : Type v} [NormedAddCommGroup H] [InnerProductSpace 𝕜 H] [CompleteSpace H]

/-- `T ^ n` for `n ≥ 0` and `(T*) ^ |n|` for `n < 0`. -/
noncomputable def pw (T : H →L[𝕜] H) (n : ℤ) : H →L[𝕜] H :=
  if 0 ≤ n then T ^ n.toNat else star T ^ (-n).toNat

lemma pw_natCast (T : H →L[𝕜] H) (n : ℕ) : pw T n = T ^ n := by simp [pw]

lemma pw_neg (T : H →L[𝕜] H) (n : ℤ) : pw T (-n) = star (pw T n) := by
  rcases lt_trichotomy n 0 with h | rfl | h
  · rw [pw, pw, if_pos (by omega), if_neg (by omega), star_pow, star_star]
  · simp [pw]
  · rw [pw, pw, if_neg (by omega), if_pos (by omega), star_pow, neg_neg]

lemma inner_pw (T : H →L[𝕜] H) (n : ℤ) (x y : H) : ⟪pw T n x, y⟫_𝕜 = ⟪x, pw T (-n) y⟫_𝕜 := by
  rw [pw_neg, ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_right]

/-- The Toeplitz form of a contraction is positive. -/
lemma toeplitz {T : H →L[𝕜] H} (hT : ‖T‖ ≤ 1) (N : ℕ) : ∀ g : ℕ → H,
    ‖∑ l ∈ Finset.range N, (T ^ l) (g l)‖ ^ 2 ≤
      RCLike.re (∑ k ∈ Finset.range N, ∑ l ∈ Finset.range N, ⟪g k, pw T ((l : ℤ) - k) (g l)⟫_𝕜) := by
  induction N with
  | zero => intro g; simp
  | succ N ih =>
    intro g
    set S := ∑ l ∈ Finset.range N, (T ^ l) (g (l + 1)) with hS
    have h1 : ∑ l ∈ Finset.range (N + 1), (T ^ l) (g l) = g 0 + T S := by
      rw [Finset.sum_range_succ', hS, map_sum, add_comm]
      simp only [pow_succ', pow_zero]; rfl
    have h2 : ‖T S‖ ≤ ‖S‖ := (T.le_opNorm S).trans (mul_le_of_le_one_left (norm_nonneg _) hT)
    have h3 := ih fun l => g (l + 1)
    have hTS : T S = ∑ l ∈ Finset.range N, pw T ((l + 1 : ℕ) : ℤ) (g (l + 1)) := by
      rw [hS, map_sum]; simp only [pw_natCast, pow_succ']; rfl
    have h4 : ∑ k ∈ Finset.range (N + 1), ∑ l ∈ Finset.range (N + 1), ⟪g k, pw T ((l : ℤ) - k) (g l)⟫_𝕜 =
        ∑ k ∈ Finset.range N, ∑ l ∈ Finset.range N, ⟪g (k + 1), pw T ((l : ℤ) - k) (g (l + 1))⟫_𝕜 +
          ⟪T S, g 0⟫_𝕜 + (⟪g 0, T S⟫_𝕜 + ⟪g 0, g 0⟫_𝕜) := by
      rw [Finset.sum_range_succ']
      congr 1
      · rw [hTS, sum_inner, ← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl fun k _ => ?_
        rw [Finset.sum_range_succ']
        congr 1
        · refine Finset.sum_congr rfl fun l _ => ?_
          congr 3; push_cast; ring
        · rw [inner_pw]; congr 3
      · rw [Finset.sum_range_succ', hTS, inner_sum]
        congr 1
    rw [h1, h4, @norm_add_sq 𝕜, map_add, map_add, map_add, inner_self_eq_norm_sq, inner_re_symm (T S)]
    have h5 := pow_le_pow_left₀ (norm_nonneg _) h2 2
    linarith

lemma kernel {T : H →L[𝕜] H} (hT : ‖T‖ ≤ 1) :
    Mercer.IsPosSemidefKernel fun p q : ℤ × H => ⟪p.2, pw T (q.1 - p.1) q.2⟫_𝕜 := by
  refine ⟨fun p q => ?_, fun n x c => ?_⟩
  · rw [inner_conj_symm, inner_pw, neg_sub]
  · -- move the indices to natural numbers and collect equal indices
    obtain ⟨m, N, hm⟩ : ∃ (m : ℤ) (N : ℕ), ∀ i, m ≤ (x i).1 ∧ (x i).1 < m + N := by
      refine ⟨-∑ i, |(x i).1|, (2 * ∑ i, |(x i).1| + 1).toNat, fun i => ?_⟩
      have h1 := Finset.single_le_sum (f := fun i => |(x i).1|) (fun i _ => abs_nonneg _) (Finset.mem_univ i)
      have h2 := neg_abs_le (x i).1
      have h3 := le_abs_self (x i).1
      omega
    choose p hp using fun i => Int.eq_ofNat_of_zero_le (sub_nonneg.2 (hm i).1)
    have hpN : ∀ i, p i ∈ Finset.range N := fun i => by
      have := (hm i).2; have := hp i; rw [Finset.mem_range]; omega
    have h := (sq_nonneg _).trans (toeplitz hT N fun k => ∑ i, if p i = k then c i • (x i).2 else 0)
    refine h.trans_eq (congrArg _ ?_)
    have e : ∀ k ∈ Finset.range N, ∀ l ∈ Finset.range N,
        ⟪∑ i, if p i = k then c i • (x i).2 else 0, pw T ((l : ℤ) - k) (∑ j, if p j = l then c j • (x j).2 else 0)⟫_𝕜 =
          ∑ i, ∑ j, if p i = k then (if p j = l then
            conj (c i) * c j * ⟪(x i).2, pw T ((x j).1 - (x i).1) (x j).2⟫_𝕜 else 0) else 0 := by
      intro k _ l _
      rw [map_sum, sum_inner]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [inner_sum]
      refine Finset.sum_congr rfl fun j _ => ?_
      by_cases h1 : p i = k
      · by_cases h2 : p j = l
        · rw [if_pos h1, if_pos h2, if_pos h1, if_pos h2, map_smul, inner_smul_left, inner_smul_right, ← mul_assoc]
          congr 4
          have := hp i; have := hp j; omega
        · rw [if_neg h2, if_neg h2, map_zero, inner_zero_right, ite_self]
      · rw [if_neg h1, if_neg h1, inner_zero_left]
    rw [Finset.sum_congr rfl fun k hk => Finset.sum_congr rfl (e k hk)]
    calc _ = ∑ k ∈ Finset.range N, ∑ i, ∑ l ∈ Finset.range N, ∑ j, (if p i = k then (if p j = l then
            conj (c i) * c j * ⟪(x i).2, pw T ((x j).1 - (x i).1) (x j).2⟫_𝕜 else 0) else 0) :=
          Finset.sum_congr rfl fun k _ => Finset.sum_comm
      _ = ∑ i, ∑ k ∈ Finset.range N, ∑ j, ∑ l ∈ Finset.range N, (if p i = k then (if p j = l then
            conj (c i) * c j * ⟪(x i).2, pw T ((x j).1 - (x i).1) (x j).2⟫_𝕜 else 0) else 0) := by
          rw [Finset.sum_comm]
          exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun k _ => Finset.sum_comm
      _ = _ := by
          refine Finset.sum_congr rfl fun i _ => ?_
          rw [Finset.sum_comm]
          refine Finset.sum_congr rfl fun j _ => ?_
          rw [Finset.sum_eq_single (p i) (fun k _ hk => by simp [hk.symm]) (fun h => (h (hpN i)).elim)]
          rw [Finset.sum_eq_single (p j) (fun k _ hk => by simp [hk.symm]) (fun h => (h (hpN j)).elim)]
          simp

/-- `U`, a unitary operator on the Hilbert space `K` that contains `H` through the isometry `i`, is a unitary dilation of
`T`: `T ^ n = P U ^ n` on `H` for all `n ≥ 0`, where `P = i*` is the orthogonal projection of `K` onto `H`. -/
def IsUnitaryDilation {K : Type*} [NormedAddCommGroup K] [InnerProductSpace 𝕜 K] [CompleteSpace K] (T : H →L[𝕜] H)
    (i : H →ₗᵢ[𝕜] K) (U : K ≃ₗᵢ[𝕜] K) : Prop :=
  ∀ (n : ℕ) (h : H), ContinuousLinearMap.adjoint i.toContinuousLinearMap ((U ^ n) (i h)) = (T ^ n) h

/-- The dilation is minimal: the vectors `U ^ k h`, `k ∈ ℤ`, `h ∈ H`, span a dense subspace of `K`. -/
def IsMinimal {K : Type*} [NormedAddCommGroup K] [InnerProductSpace 𝕜 K] (i : H →ₗᵢ[𝕜] K) (U : K ≃ₗᵢ[𝕜] K) : Prop :=
  Total 𝕜 fun p : ℤ × H => (U ^ p.1) (i p.2)

lemma gram {K : Type*} [NormedAddCommGroup K] [InnerProductSpace 𝕜 K] [CompleteSpace K] {T : H →L[𝕜] H}
    {i : H →ₗᵢ[𝕜] K} {U : K ≃ₗᵢ[𝕜] K} (h : IsUnitaryDilation T i U) (k l : ℤ) (x y : H) :
    ⟪(U ^ k) (i x), (U ^ l) (i y)⟫_𝕜 = ⟪x, pw T (l - k) y⟫_𝕜 := by
  have h0 : ∀ (n : ℕ) (x y : H), ⟪i x, (U ^ n) (i y)⟫_𝕜 = ⟪x, (T ^ n) y⟫_𝕜 := fun n x y => by
    rw [← h n y, ContinuousLinearMap.adjoint_inner_right]; rfl
  have hk : ∀ (k l : ℤ) (x y : H), k ≤ l → ⟪(U ^ k) (i x), (U ^ l) (i y)⟫_𝕜 = ⟪x, pw T (l - k) y⟫_𝕜 := by
    intro k l x y hkl
    obtain ⟨n, hn⟩ := Int.eq_ofNat_of_zero_le (sub_nonneg.2 hkl)
    have e : U ^ l = U ^ k * U ^ n := by rw [← zpow_natCast, ← zpow_add]; congr 1; omega
    rw [e, hn, pw_natCast, ← h0]
    exact (U ^ k).inner_map_map _ _
  rcases le_total k l with hkl | hkl
  · exact hk k l x y hkl
  · rw [← inner_conj_symm, hk l k y x hkl, inner_conj_symm, inner_pw, neg_sub]

/-- Q7664013, **Sz.-Nagy's dilation theorem**: every contraction `T` on a Hilbert space `H` has a unitary dilation `U` on a
Hilbert space `K` that contains `H`, that is `T ^ n = P U ^ n` on `H` for all `n ≥ 0`. The dilation can be taken minimal
(`K` is the closed span of the `U ^ k H`, `k ∈ ℤ`), and the minimal unitary dilation is unique up to a unitary
equivalence that fixes `H`. -/
theorem sz_nagy {T : H →L[𝕜] H} (hT : ‖T‖ ≤ 1) :
    (∃ (K : Type (max u v)) (_ : NormedAddCommGroup K) (_ : InnerProductSpace 𝕜 K) (_ : CompleteSpace K)
      (i : H →ₗᵢ[𝕜] K) (U : K ≃ₗᵢ[𝕜] K), IsUnitaryDilation T i U ∧ IsMinimal i U) ∧
    ∀ (K K' : Type*) [NormedAddCommGroup K] [InnerProductSpace 𝕜 K] [CompleteSpace K] [NormedAddCommGroup K']
      [InnerProductSpace 𝕜 K'] [CompleteSpace K'] (i : H →ₗᵢ[𝕜] K) (U : K ≃ₗᵢ[𝕜] K) (i' : H →ₗᵢ[𝕜] K') (U' : K' ≃ₗᵢ[𝕜] K'),
      IsUnitaryDilation T i U → IsMinimal i U → IsUnitaryDilation T i' U' → IsMinimal i' U' →
        ∃ W : K ≃ₗᵢ[𝕜] K', (∀ h, W (i h) = i' h) ∧ ∀ z, W (U z) = U' (W z) := by
  constructor
  · obtain ⟨K, _, _, _, φ, hφ, hφ0⟩ := Mercer.exists_feature (kernel hT)
    have hφ : ∀ p q : ℤ × H, ⟪φ p, φ q⟫_𝕜 = ⟪p.2, pw T (q.1 - p.1) q.2⟫_𝕜 := hφ
    have htot : Total 𝕜 φ := total_of_orthogonal hφ0
    have hp0 : pw T 0 = 1 := by simp [pw]
    have htot' : Total 𝕜 fun p : ℤ × H => φ (p.1 + 1, p.2) := by
      refine total_of_orthogonal fun z hz => hφ0 z fun p => ?_
      simpa using hz (p.1 - 1, p.2)
    obtain ⟨U, hU⟩ := exists_unitary htot htot' fun p q => by rw [hφ, hφ]; congr 3; ring
    have hU : ∀ k h, U (φ (k, h)) = φ (k + 1, h) := fun k h => hU (k, h)
    let i₀ : H →ₗ[𝕜] K :=
      { toFun := fun h => φ (0, h)
        map_add' := fun x y => htot.ext_inner fun p => by simp only [inner_add_right, hφ, map_add]
        map_smul' := fun c x => htot.ext_inner fun p => by
          simp only [inner_smul_right, hφ, map_smul, RingHom.id_apply] }
    let i : H →ₗᵢ[𝕜] K := i₀.isometryOfInner fun x y => by
      change ⟪φ (0, x), φ (0, y)⟫_𝕜 = _
      rw [hφ, sub_self, hp0]; rfl
    have hi : ∀ h, i h = φ (0, h) := fun h => rfl
    have hUn : ∀ (n : ℕ) k h, (U ^ n) (φ (k, h)) = φ (k + n, h) := by
      intro n
      induction n with
      | zero => intro k h; simp
      | succ n ih =>
        intro k h
        rw [pow_succ]
        change (U ^ n) (U (φ (k, h))) = _
        rw [hU, ih]; congr 2; push_cast; ring
    have hUz : ∀ (k : ℤ) h, (U ^ k) (i h) = φ (k, h) := by
      intro k h
      obtain ⟨n, rfl | rfl⟩ := k.eq_nat_or_neg
      · rw [zpow_natCast, hi, hUn, zero_add]
      · have h1 : (U ^ n) (φ (-(n : ℤ), h)) = i h := by rw [hUn, neg_add_cancel, hi]
        rw [← h1, zpow_neg, zpow_natCast]
        exact (U ^ n).symm_apply_apply _
    refine ⟨K, inferInstance, inferInstance, inferInstance, i, U, fun n h => ?_, ?_⟩
    · refine ext_inner_left 𝕜 fun x => ?_
      rw [ContinuousLinearMap.adjoint_inner_right]
      change ⟪i x, _⟫_𝕜 = _
      rw [← zpow_natCast, hUz, hi, hφ, sub_zero, pw_natCast]
    · change Total 𝕜 fun p : ℤ × H => (U ^ p.1) (i p.2)
      simp only [hUz]; exact htot
  · intro K K' _ _ _ _ _ _ i U i' U' h hm h' hm'
    obtain ⟨W, hW⟩ := exists_unitary hm hm' fun p q => by rw [gram h, gram h']
    refine ⟨W, fun x => by simpa using hW (0, x), fun z => ?_⟩
    have := hm.ext (S := (W : K →L[𝕜] K') ∘L (U : K →L[𝕜] K)) (T := (U' : K' →L[𝕜] K') ∘L (W : K →L[𝕜] K')) fun p => by
      have h1 : U ((U ^ p.1) (i p.2)) = (U ^ (p.1 + 1)) (i p.2) := by rw [add_comm, zpow_add, zpow_one]; rfl
      have h2 : U' ((U' ^ p.1) (i' p.2)) = (U' ^ (p.1 + 1)) (i' p.2) := by rw [add_comm, zpow_add, zpow_one]; rfl
      change W (U ((U ^ p.1) (i p.2))) = U' (W ((U ^ p.1) (i p.2)))
      rw [h1, hW p, h2]; exact hW (p.1 + 1, p.2)
    exact congrArg (fun R : K →L[𝕜] K' => R z) this

end Nagy

end Thousand.Dilation
