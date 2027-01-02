import Discipline.EconomicsBrouwer
import Mathlib.Topology.PartitionOfUnity
import Mathlib.Topology.UnitInterval
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.Tactic

/-! # The covering dimension of the cube -/

open Set unitInterval

namespace Thousand.Topology4CoveringDimension

/-- The Lebesgue covering dimension of `X` is at most `n`: every open cover `𝒰` has an open refinement `𝒱` (a cover by open sets, each of which is
contained in a member of `𝒰`) such that every point is in at most `n + 1` members of `𝒱`. -/
def CovDimLE (X : Type*) [TopologicalSpace X] (n : ℕ) : Prop :=
  ∀ 𝒰 : Set (Set X), (∀ U ∈ 𝒰, IsOpen U) → ⋃₀ 𝒰 = univ → ∃ 𝒱 : Set (Set X), (∀ V ∈ 𝒱, IsOpen V) ∧ ⋃₀ 𝒱 = univ ∧ (∀ V ∈ 𝒱, ∃ U ∈ 𝒰, V ⊆ U) ∧
    ∀ x, {V ∈ 𝒱 | x ∈ V}.encard ≤ n + 1

/-- The **Lebesgue covering dimension** (of a nonempty space), the least such `n`, or `∞`. -/
noncomputable def covDim (X : Type*) [TopologicalSpace X] : ℕ∞ := ⨅ (n : ℕ) (_ : CovDimLE X n), (n : ℕ∞)

theorem CovDimLE.mono {X : Type*} [TopologicalSpace X] {m n : ℕ} (h : CovDimLE X m) (hmn : m ≤ n) : CovDimLE X n := fun 𝒰 h1 h2 => by
  obtain ⟨𝒱, a, b, c, d⟩ := h 𝒰 h1 h2
  exact ⟨𝒱, a, b, c, fun x => (d x).trans (by gcongr)⟩

/-- The `n`-dimensional cube. -/
abbrev Q (n : ℕ) := Fin n → I

/-! ### The upper bound -/

section upper

variable {n : ℕ}

/-- The margin in the sets with `k` coordinates near the lattice. -/
noncomputable def mar (n k : ℕ) : ℝ := (2 * k + 1) / (4 * n + 8)

/-- The set of the points `x` such that `N x i` is near the integer `v i` for `i ∈ S`, and between `v i` and `v i + 1` and not near them for `i ∉ S`. -/
def W (N : ℕ) (S : Finset (Fin n)) (v : Fin n → ℤ) : Set (Q n) :=
  {x | ∀ i, (i ∈ S → |N * (x i : ℝ) - v i| < mar n S.card) ∧ (i ∉ S → v i + mar n S.card < N * (x i : ℝ) ∧ N * (x i : ℝ) < v i + 1 - mar n S.card)}

theorem isOpen_W (N : ℕ) (S : Finset (Fin n)) (v : Fin n → ℤ) : IsOpen (W N S v) := by
  have h (i) : Continuous fun x : Q n => N * (x i : ℝ) := by fun_prop
  simp only [W, setOf_forall]
  refine isOpen_iInter_of_finite fun i => ?_
  by_cases hi : i ∈ S
  · simp only [hi, true_implies, not_true_eq_false, false_implies, and_true]
    exact isOpen_lt ((h i).sub continuous_const).abs continuous_const
  · simp only [hi, true_implies, not_false_eq_true, false_implies, true_and]
    exact IsOpen.and (isOpen_lt continuous_const (h i)) (isOpen_lt (h i) continuous_const)

theorem mar_pos (n k : ℕ) : 0 < mar n k := by unfold mar; positivity

theorem mar_lt (n k : ℕ) (h : k ≤ n) : mar n k < 1 / 2 := by
  have : (k : ℝ) ≤ n := by exact_mod_cast h
  unfold mar; rw [div_lt_div_iff₀ (by positivity) (by norm_num)]; linarith

theorem card_le (S : Finset (Fin n)) : S.card ≤ n := by simpa using Finset.card_le_univ S

theorem W_unique {N : ℕ} {S S' : Finset (Fin n)} {v v' : Fin n → ℤ} (hS : S.card = S'.card) {x : Q n} (h : x ∈ W N S v) (h' : x ∈ W N S' v') :
    S = S' ∧ v = v' := by
  have hm := mar_lt n S.card (card_le S)
  have hm0 := mar_pos n S.card
  have key {S S' : Finset (Fin n)} {v v' : Fin n → ℤ} (hS : S.card = S'.card) (h : x ∈ W N S v) (h' : x ∈ W N S' v') (i) (hi : i ∈ S) : i ∈ S' := by
    by_contra hi'
    have h1 := abs_lt.1 ((h i).1 hi)
    have h2 := (h' i).2 hi'
    rw [← hS] at h2
    rcases le_or_gt (v i) (v' i) with h3 | h3
    · have : (v i : ℝ) ≤ v' i := by exact_mod_cast h3
      linarith
    · have : (v' i : ℝ) + 1 ≤ v i := by exact_mod_cast h3
      linarith
  have e : S = S' := Finset.Subset.antisymm (key hS h h') (key hS.symm h' h)
  subst e
  refine ⟨rfl, funext fun i => ?_⟩
  by_cases hi : i ∈ S
  · have h1 := abs_lt.1 ((h i).1 hi)
    have h2 := abs_lt.1 ((h' i).1 hi)
    have h3 : (v i : ℝ) < v' i + 1 := by linarith
    have h4 : (v' i : ℝ) < v i + 1 := by linarith
    have h3 : v i < v' i + 1 := by exact_mod_cast h3
    have h4 : v' i < v i + 1 := by exact_mod_cast h4
    omega
  · have h1 := (h i).2 hi
    have h2 := (h' i).2 hi
    have h3 : (v i : ℝ) < v' i + 1 := by linarith
    have h4 : (v' i : ℝ) < v i + 1 := by linarith
    have h3 : v i < v' i + 1 := by exact_mod_cast h3
    have h4 : v' i < v i + 1 := by exact_mod_cast h4
    omega

theorem W_cover (N : ℕ) (x : Q n) : ∃ S v, x ∈ W N S v := by
  classical
  let y : Fin n → ℝ := fun i => N * (x i : ℝ)
  let u : Fin n → ℝ := fun i => |y i - round (y i)|
  let a : ℕ → ℝ := fun k => (2 * k + 2) / (4 * n + 8)
  have ha (k) : mar n k < a k := by simp only [mar, a]; gcongr; norm_num
  have ha' (k) : a k < mar n (k + 1) := by simp only [mar, a]; push_cast; gcongr ?_ / _; linarith
  let T : ℕ → Finset (Fin n) := fun k => Finset.univ.filter fun i => u i < a k
  have hex : ∃ k, (T k).card ≤ k := ⟨n, card_le _⟩
  have h1 := Nat.find_spec hex
  have h2 := fun k => Nat.find_min hex (m := k)
  set k := Nat.find hex
  have h3 : (T k).card = k ∧ ∀ i ∈ T k, u i < mar n k := by
    rcases Nat.eq_zero_or_pos k with h0 | h0
    · rw [h0] at h1 ⊢
      have : T 0 = ∅ := Finset.card_eq_zero.1 (Nat.le_zero.1 h1)
      rw [this]; simp
    · obtain ⟨l, hl⟩ := Nat.exists_eq_succ_of_ne_zero h0.ne'
      have h4 := h2 l (by omega)
      have h5 : T l ⊆ T k := fun i hi => by
        simp only [T, Finset.mem_filter, Finset.mem_univ, true_and] at hi ⊢
        have := ha' l; have := ha k; rw [hl] at this ⊢; linarith
      have h6 := Finset.card_le_card h5
      refine ⟨by omega, fun i hi => ?_⟩
      rw [← Finset.eq_of_subset_of_card_le h5 (by omega)] at hi
      have := (Finset.mem_filter.1 hi).2
      rw [hl]; exact this.trans (ha' l)
  refine ⟨T k, fun i => if i ∈ T k then round (y i) else ⌊y i⌋, fun i => ⟨fun hi => ?_, fun hi => ?_⟩⟩
  · beta_reduce; rw [if_pos hi, h3.1]; exact h3.2 i hi
  · beta_reduce; rw [if_neg hi, h3.1]
    have h4 : a k ≤ u i := by simpa [T] using hi
    have h5 := ha k
    have h6 := round_le (y i) ⌊y i⌋
    have h7 := round_le (y i) (⌊y i⌋ + 1)
    have h8 := Int.floor_le (y i)
    have h9 := Int.lt_floor_add_one (y i)
    change u i ≤ _ at h6 h7
    rw [abs_of_nonneg (by linarith : 0 ≤ y i - (⌊y i⌋ : ℝ))] at h6
    push_cast at h7
    rw [abs_of_neg (by linarith : y i - ((⌊y i⌋ : ℝ) + 1) < 0)] at h7
    change _ < y i ∧ y i < _
    constructor <;> linarith

theorem covDimLE_cube (n : ℕ) : CovDimLE (Q n) n := by
  classical
  intro 𝒰 h1 h2
  obtain ⟨δ, hδ, h3⟩ := lebesgue_number_lemma_of_metric_sUnion isCompact_univ h1 h2.ge
  obtain ⟨N, hN⟩ := exists_nat_one_div_lt hδ
  refine ⟨{V | V.Nonempty ∧ ∃ S v, V = W (N + 1) S v}, ?_, ?_, ?_, ?_⟩
  · rintro _ ⟨-, S, v, rfl⟩; exact isOpen_W _ _ _
  · refine eq_univ_of_forall fun x => ?_
    obtain ⟨S, v, h⟩ := W_cover (N + 1) x
    exact ⟨_, ⟨⟨x, h⟩, S, v, rfl⟩, h⟩
  · rintro _ ⟨⟨x, hx⟩, S, v, rfl⟩
    obtain ⟨U, hU, h4⟩ := h3 x (mem_univ x)
    refine ⟨U, hU, fun y hy => h4 (Metric.mem_ball.2 (lt_of_le_of_lt ?_ hN))⟩
    rw [dist_pi_le_iff (by positivity)]
    intro i
    have hm := mar_lt n S.card (card_le S)
    have hm0 := mar_pos n S.card
    have h5 : |((N + 1 : ℕ) : ℝ) * (y i : ℝ) - ((N + 1 : ℕ) : ℝ) * (x i : ℝ)| ≤ 1 := by
      by_cases hi : i ∈ S
      · have h5 := abs_lt.1 ((hx i).1 hi); have h6 := abs_lt.1 ((hy i).1 hi)
        exact abs_le.2 ⟨by linarith, by linarith⟩
      · have h5 := (hx i).2 hi; have h6 := (hy i).2 hi
        exact abs_le.2 ⟨by linarith, by linarith⟩
    rw [← mul_sub, abs_mul, Nat.abs_cast] at h5
    push_cast at h5
    rw [Subtype.dist_eq, Real.dist_eq, le_div_iff₀ (by positivity), mul_comm]; exact h5
  · intro x
    have h4 : ∀ V ∈ {V | (V.Nonempty ∧ ∃ S v, V = W (N + 1) S v) ∧ x ∈ V}, ∃ S v, V = W (N + 1) S v := fun V h => h.1.2
    choose! S v hS using h4
    have h5 : ((fun V => (S V).card) '' {V | (V.Nonempty ∧ ∃ S v, V = W (N + 1) S v) ∧ x ∈ V}) ⊆ (Finset.range (n + 1) : Set ℕ) := by
      rintro _ ⟨V, -, rfl⟩
      simpa [Nat.lt_succ_iff] using card_le (S V)
    have h6 : InjOn (fun V => (S V).card) {V | (V.Nonempty ∧ ∃ S v, V = W (N + 1) S v) ∧ x ∈ V} := by
      intro V hV V' hV' h
      have e := hS V hV; have e' := hS V' hV'
      obtain ⟨h7, h8⟩ := W_unique h (e ▸ hV.2 : x ∈ W (N + 1) (S V) (v V)) (e' ▸ hV'.2 : x ∈ W (N + 1) (S V') (v V'))
      rw [e, e', h7, h8]
    calc _ = _ := (h6.encard_image).symm
      _ ≤ _ := encard_le_encard h5
      _ = _ := by rw [encard_coe_eq_coe_finsetCard, Finset.card_range]; rfl

end upper

/-! ### The lower bound -/

section lower

variable {n : ℕ}

/-- A continuous map of the cube into itself that maps every face into itself takes every value in the interior. -/
theorem exists_eq (g : Q n → Q n) (hg : Continuous g) (h0 : ∀ x k, x k = 0 → g x k = 0) (h1 : ∀ x k, x k = 1 → g x k = 1) (c : Fin n → ℝ)
    (hc : ∀ k, 0 < c k ∧ c k < 1) : ∃ x, ∀ k, (g x k : ℝ) = c k := by
  let pr : (Fin n → ℝ) → Q n := fun x k => projIcc 0 1 zero_le_one (x k)
  have hpr : Continuous pr := continuous_pi fun k => continuous_projIcc.comp (continuous_apply k)
  let f : (Fin n → ℝ) → Fin n → ℝ := fun x k => projIcc 0 1 zero_le_one (x k - g (pr x) k + c k)
  have hf : Continuous f := continuous_pi fun k => continuous_subtype_val.comp (continuous_projIcc.comp
    (((continuous_apply k).sub (continuous_subtype_val.comp ((continuous_apply k).comp (hg.comp hpr)))).add continuous_const))
  obtain ⟨x, hx, hfx⟩ := Discipline.Brouwer.brouwer (K := Icc (0 : Fin n → ℝ) 1) isCompact_Icc (convex_Icc _ _) ⟨0, by simp⟩ hf.continuousOn
    (fun x _ => ⟨fun k => (projIcc 0 1 zero_le_one _).2.1, fun k => (projIcc 0 1 zero_le_one _).2.2⟩)
  refine ⟨pr x, fun k => ?_⟩
  have hk : (projIcc 0 1 zero_le_one (x k - g (pr x) k + c k) : ℝ) = x k := congrFun hfx k
  have hxk : x k ∈ Icc (0 : ℝ) 1 := ⟨hx.1 k, hx.2 k⟩
  have hp : pr x k = ⟨x k, hxk⟩ := projIcc_of_mem _ hxk
  rw [coe_projIcc] at hk
  obtain ⟨c0, c1⟩ := hc k
  rcases eq_or_lt_of_le hxk.1 with h | h
  · have h2 : (g (pr x) k : ℝ) = 0 := by rw [h0 _ _ (by rw [hp]; exact Subtype.ext h.symm)]; rfl
    rw [h2, ← h] at hk
    rw [zero_sub, neg_zero, zero_add, min_eq_right c1.le, max_eq_right c0.le] at hk
    exact absurd hk c0.ne'
  rcases eq_or_lt_of_le hxk.2 with h' | h'
  · have h2 : (g (pr x) k : ℝ) = 1 := by rw [h1 _ _ (by rw [hp]; exact Subtype.ext h')]; rfl
    rw [h2, h', sub_self, zero_add, min_eq_right c1.le, max_eq_right c0.le] at hk
    exact absurd hk c1.ne
  · set t := x k - g (pr x) k + c k with ht
    have h3 : t = x k := by
      rcases le_total 1 t with h4 | h4
      · rw [min_eq_left h4, max_eq_right zero_le_one] at hk; linarith
      · rw [min_eq_right h4] at hk
        rcases le_total 0 t with h5 | h5
        · rwa [max_eq_right h5] at hk
        · rw [max_eq_left h5] at hk; linarith
    linarith

/-- The covering theorem of Lebesgue: if the cube is covered by finitely many open sets and none of them meets two opposite faces, then
there is a point in `n + 1` of these sets. -/
theorem lebesgue_covering (𝒱 : Finset (Set (Q n))) (ho : ∀ V ∈ 𝒱, IsOpen V) (hc : ⋃₀ (𝒱 : Set (Set (Q n))) = univ)
    (hf : ∀ V ∈ 𝒱, ∀ x ∈ V, ∀ y ∈ V, ∀ k, x k = 0 → y k ≠ 1) : ∃ x, ∃ 𝒲 ⊆ 𝒱, 𝒲.card = n + 1 ∧ ∀ V ∈ 𝒲, x ∈ V := by
  classical
  by_contra hcon
  push Not at hcon
  have hcard (x : Q n) : (𝒱.filter fun V => x ∈ V).card ≤ n := by
    by_contra h
    obtain ⟨𝒲, h1, h2⟩ := Finset.exists_subset_card_eq (Nat.succ_le_of_lt (not_le.1 h))
    obtain ⟨V, hV, h3⟩ := hcon x 𝒲 (h1.trans (Finset.filter_subset _ _)) h2
    exact h3 (Finset.mem_filter.1 (h1 hV)).2
  obtain ⟨φ, hφ⟩ := PartitionOfUnity.exists_isSubordinate (isClosed_univ (X := Q n)) (fun V : 𝒱 => V.1) (fun V => ho _ V.2) (by
    intro x _
    have : x ∈ ⋃₀ (𝒱 : Set (Set (Q n))) := hc ▸ mem_univ x
    obtain ⟨V, hV, hx⟩ := this
    exact mem_iUnion.2 ⟨⟨V, hV⟩, hx⟩)
  have hsum (x : Q n) : ∑ V, φ V x = 1 := by rw [← finsum_eq_sum_of_fintype]; exact φ.sum_eq_one (mem_univ x)
  have hact (V : 𝒱) (x : Q n) (h : φ V x ≠ 0) : x ∈ V.1 := hφ V (subset_tsupport _ h)
  let w : 𝒱 → Fin n → ℝ := fun V k => if ∃ x ∈ V.1, x k = 0 then 0 else 1
  have hw (V k) : 0 ≤ w V k ∧ w V k ≤ 1 := by simp only [w]; split_ifs <;> norm_num
  let g' : Q n → Fin n → ℝ := fun x k => ∑ V, φ V x * w V k
  have hg' (x k) : g' x k ∈ Icc (0 : ℝ) 1 := by
    refine ⟨Finset.sum_nonneg fun V _ => mul_nonneg (φ.nonneg V x) (hw V k).1, ?_⟩
    rw [← hsum x]
    exact Finset.sum_le_sum fun V _ => mul_le_of_le_one_right (φ.nonneg V x) (hw V k).2
  let g : Q n → Q n := fun x k => ⟨g' x k, hg' x k⟩
  have hg : Continuous g := continuous_pi fun k => Continuous.subtype_mk (continuous_finsetSum _ fun V _ => (φ V).continuous.mul continuous_const) _
  have h0 (x k) (hx : x k = 0) : g x k = 0 := by
    refine Subtype.ext (Finset.sum_eq_zero fun V _ => ?_)
    by_cases h : φ V x = 0
    · rw [h, zero_mul]
    · simp only [w]; rw [if_pos ⟨x, hact V x h, hx⟩, mul_zero]
  have h1 (x k) (hx : x k = 1) : g x k = 1 := by
    refine Subtype.ext (Eq.trans (Finset.sum_congr rfl fun V _ => ?_) (hsum x))
    by_cases h : φ V x = 0
    · rw [h, zero_mul]
    · simp only [w]
      rw [if_neg, mul_one]
      rintro ⟨y, hy, hy'⟩
      exact hf V.1 V.2 y hy x (hact V x h) k hy' hx
  -- a point in the interior outside of the spans of at most `n` of the points `w V`
  let A : Finset 𝒱 → AffineSubspace ℝ (Fin n → ℝ) := fun s => affineSpan ℝ (w '' s)
  have hA (s : Finset 𝒱) (hs : s.card ≤ n) : A s ≠ ⊤ := by
    intro h
    have h2 : Module.finrank ℝ (vectorSpan ℝ (w '' s)) = n := by
      rw [← direction_affineSpan, show affineSpan ℝ (w '' s) = ⊤ from h, AffineSubspace.direction_top, finrank_top]; simp
    have h3 : (w '' (s : Set 𝒱)).Nonempty := (affineSpan_nonempty ℝ).1 (by rw [show affineSpan ℝ (w '' s) = ⊤ from h]; exact ⟨0, trivial⟩)
    have h4 : 0 < (s.image w).card := by
      rw [Finset.card_pos]; obtain ⟨_, V, hV, rfl⟩ := h3; exact ⟨_, Finset.mem_image_of_mem w hV⟩
    have h5 := finrank_vectorSpan_image_finset_le ℝ (id : (Fin n → ℝ) → _) (s.image w) (n := (s.image w).card - 1) (by omega)
    have h6 : (s.image w).card ≤ s.card := Finset.card_image_le
    rw [Finset.image_id, Finset.coe_image, h2] at h5
    omega
  obtain ⟨c, hc1, hc2⟩ : ∃ c ∈ pi univ fun _ : Fin n => Ioo (0 : ℝ) 1, ∀ s : Finset 𝒱, s.card ≤ n → c ∉ A s := by
    by_contra h
    push Not at h
    have h2 : (pi univ fun _ : Fin n => Ioo (0 : ℝ) 1) ⊆ ⋃ s : {s : Finset 𝒱 // s.card ≤ n}, (A s.1 : Set (Fin n → ℝ)) := fun c hc => by
      obtain ⟨s, hs, h3⟩ := h c hc; exact mem_iUnion.2 ⟨⟨s, hs⟩, h3⟩
    have h3 := MeasureTheory.measure_mono_null h2 (MeasureTheory.measure_iUnion_null fun s => MeasureTheory.Measure.addHaar_affineSubspace MeasureTheory.volume _ (hA s.1 s.2))
    rw [Real.volume_pi_Ioo] at h3
    simp at h3
  obtain ⟨x, hx⟩ := exists_eq g hg h0 h1 c fun k => hc1 k (mem_univ k)
  let s : Finset 𝒱 := Finset.univ.filter fun V => x ∈ V.1
  have hs : s.card ≤ n := by
    refine le_trans ?_ (hcard x)
    refine Finset.card_le_card_of_injOn (fun V => V.1) (fun V hV => ?_) (fun V _ V' _ h => Subtype.ext h)
    exact Finset.mem_filter.2 ⟨V.2, (Finset.mem_filter.1 hV).2⟩
  refine hc2 s hs ?_
  have h2 : c = ∑ V ∈ s, φ V x • w V := by
    funext k
    rw [← hx k, Finset.sum_apply]
    change ∑ V, φ V x * w V k = _
    refine (Finset.sum_subset (Finset.subset_univ s) fun V _ hV => ?_).symm
    have : φ V x = 0 := by
      by_contra h; exact hV (Finset.mem_filter.2 ⟨Finset.mem_univ _, hact V x h⟩)
    simp [this]
  have h3 : ∑ V ∈ s, φ V x = 1 := by
    rw [← hsum x]
    refine Finset.sum_subset (Finset.subset_univ s) fun V _ hV => ?_
    by_contra h; exact hV (Finset.mem_filter.2 ⟨Finset.mem_univ _, hact V x h⟩)
  rw [h2]
  exact convexHull_subset_affineSpan _ ((convex_convexHull ℝ _).sum_mem (fun V _ => φ.nonneg V x) h3 fun V hV => subset_convexHull ℝ _ ⟨V, hV, rfl⟩)

theorem le_of_covDimLE {m : ℕ} (h : CovDimLE (Q n) m) : n ≤ m := by
  classical
  obtain ⟨𝒱, h1, h2, h3, h4⟩ := h (range fun x : Q n => Metric.ball x (1 / 2)) (by rintro _ ⟨x, rfl⟩; exact Metric.isOpen_ball)
    (eq_univ_of_forall fun x => ⟨_, ⟨x, rfl⟩, Metric.mem_ball_self (by norm_num)⟩)
  obtain ⟨T, hT⟩ := isCompact_univ.elim_finite_subcover (fun V : 𝒱 => V.1) (fun V => h1 _ V.2) (by rw [← sUnion_eq_iUnion, h2])
  obtain ⟨x, 𝒲, h5, h6, h7⟩ := lebesgue_covering (T.image Subtype.val) (fun V hV => by
      obtain ⟨V, -, rfl⟩ := Finset.mem_image.1 hV; exact h1 _ V.2)
    (eq_univ_of_forall fun x => by
      obtain ⟨V, hV, hx⟩ := mem_iUnion₂.1 (hT (mem_univ x))
      exact ⟨V.1, Finset.mem_coe.2 (Finset.mem_image_of_mem _ hV), hx⟩)
    (fun V hV x hx y hy k hxk hyk => by
      obtain ⟨V, -, rfl⟩ := Finset.mem_image.1 hV
      obtain ⟨_, ⟨z, rfl⟩, hz⟩ := h3 V.1 V.2
      have h8 : dist (x k) (y k) < 1 / 2 + 1 / 2 := (dist_le_pi_dist x y k).trans_lt ((dist_triangle_right x y z).trans_lt (add_lt_add (hz hx) (hz hy)))
      rw [hxk, hyk, Subtype.dist_eq, Real.dist_eq, show ((0 : I) : ℝ) = 0 from rfl, show ((1 : I) : ℝ) = 1 from rfl, zero_sub, abs_neg, abs_one] at h8
      linarith)
  have h8 : ((𝒲 : Set (Set (Q n)))).encard ≤ m + 1 := (encard_le_encard fun V hV => by
    obtain ⟨V', -, e⟩ := Finset.mem_image.1 (h5 hV)
    exact ⟨e ▸ V'.2, h7 V hV⟩).trans (h4 x)
  rw [encard_coe_eq_coe_finsetCard, h6] at h8
  have h9 : n + 1 ≤ m + 1 := by exact_mod_cast h8
  omega

end lower

theorem covDimLE_cube_iff (m n : ℕ) : CovDimLE (Q n) m ↔ n ≤ m := ⟨le_of_covDimLE, (covDimLE_cube n).mono⟩

/-- Q164262, **Lebesgue covering dimension**: the covering dimension of the cube `[0, 1] ^ n` is `n`. That is: every open cover has an open refinement in which every
point is in at most `n + 1` sets, and `n + 1` is not replaceable by a smaller number. (The lower bound is the covering theorem of Lebesgue, `lebesgue_covering`.) -/
theorem covDim_cube (n : ℕ) : covDim (Fin n → I) = n := by
  refine le_antisymm (iInf₂_le n (covDimLE_cube n)) (le_iInf₂ fun m h => ?_)
  exact_mod_cast le_of_covDimLE h

end Thousand.Topology4CoveringDimension
