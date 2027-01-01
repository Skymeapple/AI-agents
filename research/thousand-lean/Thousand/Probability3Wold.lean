import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Analysis.InnerProductSpace.Projection.Basic
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.Tactic

/-!
# Wold's theorem

A stationary sequence `x : ℤ → H` in a Hilbert space (for a stochastic process with mean zero: `H = L²(Ω)`) is the sum of
a moving average of its innovations and a deterministic sequence.
-/

set_option autoImplicit false

open Filter Topology Set Submodule

namespace Thousand.Wold

variable {𝕜 H : Type*} [RCLike 𝕜] [NormedAddCommGroup H] [InnerProductSpace 𝕜 H]

local notation "⟪" x ", " y "⟫" => inner 𝕜 x y

/-- Stationarity in the wide sense: the covariances depend only on the difference of the times. -/
def IsStationary (𝕜 : Type*) [RCLike 𝕜] {H : Type*} [NormedAddCommGroup H] [InnerProductSpace 𝕜 H] (x : ℤ → H) : Prop :=
  ∀ m n k : ℤ, inner 𝕜 (x (m + k)) (x (n + k)) = inner 𝕜 (x m) (x n)

/-- The closed linear span of the values up to the time `n`. -/
noncomputable def past (𝕜 : Type*) [RCLike 𝕜] {H : Type*} [NormedAddCommGroup H] [InnerProductSpace 𝕜 H] (x : ℤ → H)
    (n : ℤ) : Submodule 𝕜 H := (span 𝕜 (x '' Iic n)).topologicalClosure

theorem past_mono (x : ℤ → H) : Monotone (past 𝕜 x) := fun _ _ h =>
  topologicalClosure_mono (span_mono (image_mono (Iic_subset_Iic.2 h)))

theorem mem_past (x : ℤ → H) {m n : ℤ} (h : m ≤ n) : x m ∈ past 𝕜 x n :=
  le_topologicalClosure _ (subset_span ⟨m, h, rfl⟩)

theorem isClosed_past (x : ℤ → H) (n : ℤ) : IsClosed (past 𝕜 x n : Set H) := isClosed_topologicalClosure _

theorem past_le {x : ℤ → H} {n : ℤ} {K : Submodule 𝕜 H} (hK : IsClosed (K : Set H)) (h : ∀ m ≤ n, x m ∈ K) :
    past 𝕜 x n ≤ K :=
  topologicalClosure_minimal _ (span_le.2 (by rintro _ ⟨m, hm, rfl⟩; exact h m hm)) hK

variable [CompleteSpace H]

instance (x : ℤ → H) (n : ℤ) : CompleteSpace (past 𝕜 x n) := (isClosed_past x n).completeSpace_coe

/-- The innovation: the error of the best linear prediction of `x n` from the values before `n`. -/
noncomputable def innovation (𝕜 : Type*) [RCLike 𝕜] {H : Type*} [NormedAddCommGroup H] [InnerProductSpace 𝕜 H]
    [CompleteSpace H] (x : ℤ → H) (n : ℤ) : H := x n - (past 𝕜 x (n - 1)).starProjection (x n)

/-! ### The time shift -/

/-- The graph of the time shift: the closed linear span of the pairs `(x n, x (n + 1))`. -/
noncomputable def shift (𝕜 : Type*) [RCLike 𝕜] {H : Type*} [NormedAddCommGroup H] [InnerProductSpace 𝕜 H] (x : ℤ → H) :
    Submodule 𝕜 (H × H) := (span 𝕜 (range fun n => (x n, x (n + 1)))).topologicalClosure

theorem shift_mem (x : ℤ → H) (n : ℤ) : (x n, x (n + 1)) ∈ shift 𝕜 x :=
  le_topologicalClosure _ (subset_span ⟨n, rfl⟩)

theorem inner_shift {x : ℤ → H} (hx : IsStationary 𝕜 x) {p q : H × H} (hp : p ∈ shift 𝕜 x) (hq : q ∈ shift 𝕜 x) :
    ⟪p.1, q.1⟫ = ⟪p.2, q.2⟫ := by
  have h1 (m : ℤ) : ∀ q ∈ shift 𝕜 x, ⟪x m, q.1⟫ = ⟪x (m + 1), q.2⟫ := by
    intro q hq
    have hcl : IsClosed {q : H × H | ⟪x m, q.1⟫ = ⟪x (m + 1), q.2⟫} := isClosed_eq (by fun_prop) (by fun_prop)
    refine closure_minimal (fun q hq => ?_) hcl hq
    change ⟪x m, q.1⟫ = ⟪x (m + 1), q.2⟫
    induction hq using span_induction with
    | mem q hq => obtain ⟨n, rfl⟩ := hq; exact (hx m n 1).symm
    | zero => simp
    | add a b _ _ ha hb => simp only [Prod.fst_add, Prod.snd_add, inner_add_right, ha, hb]
    | smul c a _ ha => simp only [Prod.smul_fst, Prod.smul_snd, inner_smul_right, ha]
  have hcl : IsClosed {p : H × H | ⟪p.1, q.1⟫ = ⟪p.2, q.2⟫} := isClosed_eq (by fun_prop) (by fun_prop)
  refine closure_minimal (fun p hp => ?_) hcl hp
  change ⟪p.1, q.1⟫ = ⟪p.2, q.2⟫
  induction hp using span_induction with
  | mem p hp => obtain ⟨n, rfl⟩ := hp; exact h1 n q hq
  | zero => simp
  | add a b _ _ ha hb => simp only [Prod.fst_add, Prod.snd_add, inner_add_left, ha, hb]
  | smul c a _ ha => simp only [Prod.smul_fst, Prod.smul_snd, inner_smul_left, ha]

theorem norm_shift {x : ℤ → H} (hx : IsStationary 𝕜 x) {p : H × H} (hp : p ∈ shift 𝕜 x) : ‖p.1‖ = ‖p.2‖ := by
  have h := inner_shift hx hp hp
  rw [inner_self_eq_norm_sq_to_K, inner_self_eq_norm_sq_to_K] at h
  have h1 : ‖p.1‖ ^ 2 = ‖p.2‖ ^ 2 := by exact_mod_cast h
  exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).1 h1

/-- Every element of the past up to `n` can be shifted. -/
theorem exists_shift {x : ℤ → H} (hx : IsStationary 𝕜 x) {n : ℤ} {a : H} (ha : a ∈ past 𝕜 x n) :
    ∃ b ∈ past 𝕜 x (n + 1), (a, b) ∈ shift 𝕜 x := by
  have h1 : ∀ a ∈ span 𝕜 (x '' Iic n), ∃ b ∈ past 𝕜 x (n + 1), (a, b) ∈ shift 𝕜 x := by
    intro a ha
    induction ha using span_induction with
    | mem a ha =>
      obtain ⟨m, hm, rfl⟩ := ha
      exact ⟨x (m + 1), mem_past x (by simpa using hm), shift_mem x m⟩
    | zero => exact ⟨0, zero_mem _, zero_mem _⟩
    | add a a' _ _ h h' =>
      obtain ⟨b, hb, hab⟩ := h
      obtain ⟨b', hb', hab'⟩ := h'
      exact ⟨b + b', add_mem hb hb', add_mem hab hab'⟩
    | smul c a _ h =>
      obtain ⟨b, hb, hab⟩ := h
      exact ⟨c • b, smul_mem _ c hb, smul_mem _ c hab⟩
  obtain ⟨u, hu, hua⟩ := mem_closure_iff_seq_limit.1 ha
  choose v hv huv using fun k => h1 (u k) (hu k)
  have hcau : CauchySeq v := by
    have h2 := hua.cauchySeq
    rw [Metric.cauchySeq_iff'] at h2 ⊢
    intro ε hε
    obtain ⟨N, hN⟩ := h2 ε hε
    refine ⟨N, fun k hk => ?_⟩
    have h3 := norm_shift hx (sub_mem (huv k) (huv N))
    rw [dist_eq_norm]
    have h4 := hN k hk
    rw [dist_eq_norm] at h4
    exact h3.symm.trans_lt h4
  obtain ⟨b, hb⟩ := cauchySeq_tendsto_of_complete hcau
  refine ⟨b, (isClosed_past x _).mem_of_tendsto hb (.of_forall hv), ?_⟩
  exact (isClosed_topologicalClosure _).mem_of_tendsto (hua.prodMk_nhds hb) (.of_forall huv)

theorem innovation_shift {x : ℤ → H} (hx : IsStationary 𝕜 x) (n : ℤ) :
    (innovation 𝕜 x n, innovation 𝕜 x (n + 1)) ∈ shift 𝕜 x := by
  obtain ⟨b, hb, hab⟩ := exists_shift hx ((past 𝕜 x (n - 1)).starProjection_apply_mem (x n))
  have hb' : b ∈ past 𝕜 x (n + 1 - 1) := by rwa [show n + 1 - 1 = n - 1 + 1 by ring]
  have h1 := sub_mem (shift_mem (𝕜 := 𝕜) x n) hab
  have h2 : (past 𝕜 x (n + 1 - 1)).starProjection (x (n + 1)) = b := by
    refine eq_starProjection_of_mem_of_inner_eq_zero hb' ?_
    intro w hw
    have h3 : past 𝕜 x (n + 1 - 1) ≤ (span 𝕜 {x (n + 1) - b})ᗮ := by
      refine past_le (isClosed_orthogonal _) fun m hm => ?_
      rw [mem_orthogonal_singleton_iff_inner_right]
      have h4 := inner_shift hx h1 (shift_mem x (m - 1))
      rw [sub_add_cancel] at h4
      refine h4.symm.trans ?_
      exact starProjection_inner_eq_zero (x n) (x (m - 1)) (mem_past x (by omega))
    exact mem_orthogonal_singleton_iff_inner_right.1 (h3 hw)
  rw [innovation, innovation, h2]
  exact h1

/-! ### The innovations -/

theorem innovation_mem (x : ℤ → H) (n : ℤ) : innovation 𝕜 x n ∈ past 𝕜 x n :=
  sub_mem (mem_past x le_rfl) (past_mono x (by omega) (starProjection_apply_mem _ _))

theorem inner_innovation_of_lt (x : ℤ → H) {m n : ℤ} (h : m < n) {w : H} (hw : w ∈ past 𝕜 x m) :
    ⟪innovation 𝕜 x n, w⟫ = 0 :=
  starProjection_inner_eq_zero (x n) w (past_mono x (by omega) hw)

theorem inner_innovation_of_ne (x : ℤ → H) {m n : ℤ} (h : m ≠ n) : ⟪innovation 𝕜 x m, innovation 𝕜 x n⟫ = 0 := by
  rcases lt_or_gt_of_ne h with h | h
  · exact inner_eq_zero_symm.1 (inner_innovation_of_lt x h (innovation_mem x m))
  · exact inner_innovation_of_lt x h (innovation_mem x n)

theorem inner_innovation_self (x : ℤ → H) (n : ℤ) : ⟪innovation 𝕜 x n, x n⟫ = (‖innovation 𝕜 x n‖ : 𝕜) ^ 2 := by
  rw [← inner_self_eq_norm_sq_to_K]
  have h : ⟪innovation 𝕜 x n, innovation 𝕜 x n⟫ =
      ⟪innovation 𝕜 x n, x n - (past 𝕜 x (n - 1)).starProjection (x n)⟫ := rfl
  rw [h, inner_sub_right, inner_innovation_of_lt x (sub_one_lt n) (starProjection_apply_mem _ _), sub_zero]

/-- One step into the past: the projection on the past up to `n` is the projection on the past up to `n - 1` plus the
component in the direction of the innovation. -/
theorem starProjection_past (x : ℤ → H) (n : ℤ) (v : H) :
    (past 𝕜 x n).starProjection v = (past 𝕜 x (n - 1)).starProjection v +
      (⟪innovation 𝕜 x n, v⟫ / (‖innovation 𝕜 x n‖ : 𝕜) ^ 2) • innovation 𝕜 x n := by
  set e := innovation 𝕜 x n with he
  set P := (past 𝕜 x (n - 1)).starProjection with hP
  have hPv : P v ∈ past 𝕜 x (n - 1) := starProjection_apply_mem _ _
  refine eq_starProjection_of_mem_of_inner_eq_zero
    (add_mem (past_mono x (by omega) hPv) (smul_mem _ _ (innovation_mem x n))) fun w hw => ?_
  set u := v - (P v + (⟪e, v⟫ / (‖e‖ : 𝕜) ^ 2) • e) with hu
  have hlow (w : H) (hw : w ∈ past 𝕜 x (n - 1)) : ⟪u, w⟫ = 0 := by
    have h1 : ⟪v - P v, w⟫ = 0 := starProjection_inner_eq_zero v w hw
    have h2 : ⟪e, w⟫ = 0 := inner_innovation_of_lt x (sub_one_lt n) hw
    rw [hu, ← sub_sub, inner_sub_left, h1, inner_smul_left, h2, mul_zero, sub_zero]
  have he' : ⟪u, e⟫ = 0 := by
    by_cases h0 : e = 0
    · rw [h0, inner_zero_right]
    have h1 : ⟪P v, e⟫ = 0 := inner_eq_zero_symm.1 (inner_innovation_of_lt x (sub_one_lt n) hPv)
    have h2 : (‖e‖ : 𝕜) ≠ 0 := by simpa using h0
    rw [hu, inner_sub_left, inner_add_left, h1, inner_smul_left, inner_self_eq_norm_sq_to_K, map_div₀, inner_conj_symm]
    simp only [map_pow, RCLike.conj_ofReal]
    field_simp; ring
  have h3 : past 𝕜 x n ≤ (span 𝕜 {u})ᗮ := by
    refine past_le (isClosed_orthogonal _) fun m hm => ?_
    rw [mem_orthogonal_singleton_iff_inner_right]
    rcases lt_or_eq_of_le hm with hm | rfl
    · exact hlow _ (mem_past x (by omega))
    · have h4 : x m = P (x m) + e := by rw [he, innovation]; abel
      rw [h4, inner_add_right, he', hlow _ (starProjection_apply_mem _ _), add_zero]
  exact mem_orthogonal_singleton_iff_inner_right.1 (h3 hw)

/-! ### The coefficients -/

theorem const_of_shift {α : Type*} {f : ℤ → α} (h : ∀ n, f n = f (n + 1)) (n : ℤ) : f n = f 0 := by
  induction n using Int.induction_on with
  | zero => rfl
  | succ k ih => rw [← h, ih]
  | pred k ih => rw [← ih, h (-(k : ℤ) - 1)]; congr 1; ring

theorem norm_innovation {x : ℤ → H} (hx : IsStationary 𝕜 x) (n : ℤ) : ‖innovation 𝕜 x n‖ = ‖innovation 𝕜 x 0‖ :=
  const_of_shift (f := fun n => ‖innovation 𝕜 x n‖) (fun n => norm_shift hx (innovation_shift hx n)) n

theorem inner_innovation {x : ℤ → H} (hx : IsStationary 𝕜 x) (j n : ℤ) :
    ⟪innovation 𝕜 x (n - j), x n⟫ = ⟪innovation 𝕜 x (-j), x 0⟫ := by
  have := const_of_shift (f := fun n => ⟪innovation 𝕜 x (n - j), x n⟫) (fun n => by
    have := inner_shift hx (innovation_shift hx (n - j)) (shift_mem x n)
    rwa [show n - j + 1 = n + 1 - j by ring] at this) n
  simpa using this

open Classical in
/-- The coefficients of the moving average. -/
noncomputable def coeff (𝕜 : Type*) [RCLike 𝕜] {H : Type*} [NormedAddCommGroup H] [InnerProductSpace 𝕜 H]
    [CompleteSpace H] (x : ℤ → H) (j : ℕ) : 𝕜 :=
  if innovation 𝕜 x 0 = 0 then (if j = 0 then 1 else 0)
  else inner 𝕜 (innovation 𝕜 x (-j)) (x 0) / (‖innovation 𝕜 x 0‖ : 𝕜) ^ 2

theorem coeff_zero (x : ℤ → H) : coeff 𝕜 x 0 = 1 := by
  rw [coeff]
  by_cases h : innovation 𝕜 x 0 = 0
  · rw [if_pos h, if_pos rfl]
  · rw [if_neg h, Nat.cast_zero, neg_zero, inner_innovation_self]
    exact div_self (pow_ne_zero 2 (by simpa using h))

theorem starProjection_past_self {x : ℤ → H} (hx : IsStationary 𝕜 x) (n : ℤ) (J : ℕ) :
    x n - ∑ j ∈ Finset.range J, coeff 𝕜 x j • innovation 𝕜 x (n - j) = (past 𝕜 x (n - J)).starProjection (x n) := by
  induction J with
  | zero =>
    simp only [Finset.range_zero, Finset.sum_empty, sub_zero, Nat.cast_zero]
    exact (starProjection_eq_self_iff.2 (mem_past x le_rfl)).symm
  | succ J ih =>
    rw [Finset.sum_range_succ, ← sub_sub, ih, starProjection_past x (n - J) (x n)]
    have h1 : n - (J : ℤ) - 1 = n - ((J + 1 : ℕ) : ℤ) := by push_cast; ring
    rw [h1, add_sub_assoc]
    refine add_eq_left.2 (sub_eq_zero.2 ?_)
    by_cases h0 : innovation 𝕜 x 0 = 0
    · have h2 : innovation 𝕜 x (n - J) = 0 := by rw [← norm_eq_zero, norm_innovation hx, h0, norm_zero]
      rw [h2, smul_zero, smul_zero]
    · rw [coeff, if_neg h0, norm_innovation hx, inner_innovation hx]

theorem summable_coeff {x : ℤ → H} (hx : IsStationary 𝕜 x) :
    Summable (fun j : ℕ => ‖coeff 𝕜 x j‖ ^ 2) ∧ ∀ n, Summable fun j : ℕ => coeff 𝕜 x j • innovation 𝕜 x (n - j) := by
  by_cases h0 : innovation 𝕜 x 0 = 0
  · constructor
    · refine summable_of_ne_finset_zero (s := {0}) fun j hj => ?_
      rw [coeff, if_pos h0, if_neg (by simpa using hj)]; simp
    · intro n
      have h2 (j : ℕ) : innovation 𝕜 x (n - j) = 0 := by rw [← norm_eq_zero, norm_innovation hx, h0, norm_zero]
      simp only [h2, smul_zero]; exact summable_zero
  have hσ : ‖innovation 𝕜 x 0‖ ≠ 0 := norm_ne_zero_iff.2 h0
  have hσ' : (‖innovation 𝕜 x 0‖ : 𝕜) ≠ 0 := by exact_mod_cast hσ
  have hon (n : ℤ) : Orthonormal 𝕜 fun j : ℕ => (‖innovation 𝕜 x 0‖ : 𝕜)⁻¹ • innovation 𝕜 x (n - j) := by
    refine ⟨fun j => ?_, fun i j hij => ?_⟩
    · rw [norm_smul, norm_innovation hx (n - j), norm_inv, RCLike.norm_ofReal, abs_norm, inv_mul_cancel₀ hσ]
    · change ⟪_, _⟫ = 0
      rw [inner_smul_left, inner_smul_right, inner_innovation_of_ne x (by omega), mul_zero, mul_zero]
  have h1 : Summable fun j : ℕ => ‖coeff 𝕜 x j‖ ^ 2 := by
    have h2 := ((hon 0).inner_products_summable (x := x 0)).mul_left ((‖innovation 𝕜 x 0‖⁻¹) ^ 2)
    refine h2.congr fun j => ?_
    rw [coeff, if_neg h0, inner_smul_left, norm_mul, norm_div, zero_sub]
    simp only [map_inv₀, RCLike.conj_ofReal, norm_inv, norm_pow, RCLike.norm_ofReal, abs_norm]
    field_simp
  refine ⟨h1, fun n => ?_⟩
  have h3 := ((hon n).orthogonalFamily.summable_iff_norm_sq_summable
    (fun j => coeff 𝕜 x j * (‖innovation 𝕜 x 0‖ : 𝕜))).2 (by
      simp only [norm_mul, mul_pow]; exact h1.mul_right _)
  refine h3.congr fun j => ?_
  rw [LinearIsometry.toSpanSingleton_apply, smul_smul, mul_assoc, mul_inv_cancel₀ hσ', mul_one]

/-- Q2588432, **Wold's theorem**: let `x : ℤ → H` be a stationary sequence in a Hilbert space `H`. Let
`e n = x n - P x n` be the innovation, where `P` is the orthogonal projection on the closed linear span of the values
before `n`. Then there are coefficients `b 0 = 1, b 1, b 2, …` with `∑ |b j|² < ∞` and a sequence `η` with the following
properties. The innovations are a white noise: they are orthogonal and have the same norm. We have
`x n = ∑ j, b j • e (n - j) + η n` for all `n`. The sequence `η` is orthogonal to all innovations, it is in the past of
`x` up to every time `m`, and it is deterministic: every `η n` is in the closed linear span of the values `η k`, `k ≤ m`,
for every `m`. -/
theorem wold {x : ℤ → H} (hx : IsStationary 𝕜 x) :
    (∀ m n, m ≠ n → ⟪innovation 𝕜 x m, innovation 𝕜 x n⟫ = 0) ∧ (∀ n, ‖innovation 𝕜 x n‖ = ‖innovation 𝕜 x 0‖) ∧
      ∃ (b : ℕ → 𝕜) (η : ℤ → H), b 0 = 1 ∧ Summable (fun j => ‖b j‖ ^ 2) ∧
        (∀ n, HasSum (fun j : ℕ => b j • innovation 𝕜 x (n - j)) (x n - η n)) ∧
        (∀ m n, ⟪innovation 𝕜 x m, η n⟫ = 0) ∧ (∀ m n, η n ∈ past 𝕜 x m) ∧ ∀ m n, η n ∈ past 𝕜 η m := by
  obtain ⟨hb, hs⟩ := summable_coeff hx
  set η : ℤ → H := fun n => x n - ∑' j : ℕ, coeff 𝕜 x j • innovation 𝕜 x (n - j) with hη
  have hsum (n : ℤ) : HasSum (fun j : ℕ => coeff 𝕜 x j • innovation 𝕜 x (n - j)) (x n - η n) := by
    rw [hη]; simp only [sub_sub_cancel]; exact (hs n).hasSum
  have hmem (m n : ℤ) : η n ∈ past 𝕜 x m := by
    have h1 : Tendsto (fun J : ℕ => x n - ∑ j ∈ Finset.range J, coeff 𝕜 x j • innovation 𝕜 x (n - j)) atTop
        (𝓝 (η n)) := by
      have := (hsum n).tendsto_sum_nat.const_sub (x n)
      rwa [sub_sub_cancel] at this
    refine (isClosed_past x m).mem_of_tendsto h1 ?_
    filter_upwards [eventually_ge_atTop (n - m).toNat] with J hJ
    rw [starProjection_past_self hx]
    exact past_mono x (by omega) (starProjection_apply_mem _ _)
  have horth (m n : ℤ) : ⟪innovation 𝕜 x m, η n⟫ = 0 := inner_innovation_of_lt x (sub_one_lt m) (hmem _ n)
  refine ⟨fun m n => inner_innovation_of_ne x, norm_innovation hx, coeff 𝕜 x, η, coeff_zero x, hb, hsum, horth, hmem,
    fun m n => ?_⟩
  -- `K` is the space of all vectors whose component orthogonal to the innovations is in the past of `η`
  let E : Submodule 𝕜 H := (span 𝕜 (range (innovation 𝕜 x))).topologicalClosure
  have hEcl : IsClosed (E : Set H) := isClosed_topologicalClosure _
  have hE : CompleteSpace E := hEcl.completeSpace_coe
  let Q : H →L[𝕜] H := ContinuousLinearMap.id 𝕜 H - E.starProjection
  have hηE (k : ℤ) : ∀ w ∈ E, ⟪η k, w⟫ = 0 := by
    have h1 : E ≤ (span 𝕜 {η k})ᗮ := by
      refine topologicalClosure_minimal _ (span_le.2 ?_) (isClosed_orthogonal _)
      rintro _ ⟨m, rfl⟩
      exact mem_orthogonal_singleton_iff_inner_right.2 (inner_eq_zero_symm.1 (horth m k))
    exact fun w hw => mem_orthogonal_singleton_iff_inner_right.1 (h1 hw)
  have hQη (k : ℤ) : Q (η k) = η k := by
    have : E.starProjection (η k) = 0 :=
      eq_starProjection_of_mem_of_inner_eq_zero (zero_mem _) (by simpa using hηE k)
    change η k - E.starProjection (η k) = η k
    rw [this, sub_zero]
  have hQx (k : ℤ) : Q (x k) = η k := by
    have h1 : x k - η k ∈ E :=
      hEcl.mem_of_tendsto (hsum k).tendsto_sum_nat (.of_forall fun J => sum_mem fun j _ =>
        smul_mem _ _ (le_topologicalClosure _ (subset_span ⟨_, rfl⟩)))
    have h2 : E.starProjection (x k - η k) = x k - η k := starProjection_eq_self_iff.2 h1
    have h3 : Q (x k - η k) = 0 := by
      change x k - η k - E.starProjection (x k - η k) = 0
      rw [h2, sub_self]
    rw [map_sub, sub_eq_zero] at h3
    rw [h3, hQη]
  have h1 : past 𝕜 x m ≤ (past 𝕜 η m).comap (Q : H →ₗ[𝕜] H) := by
    refine past_le ((isClosed_past η m).preimage Q.continuous) fun k hk => ?_
    change Q (x k) ∈ past 𝕜 η m
    rw [hQx]; exact mem_past η hk
  have h2 : Q (η n) ∈ past 𝕜 η m := h1 (hmem m n)
  rwa [hQη] at h2

end Thousand.Wold
