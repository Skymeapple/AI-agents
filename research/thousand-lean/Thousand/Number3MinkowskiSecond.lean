import Mathlib.MeasureTheory.Group.GeometryOfNumbers
import Mathlib.Algebra.Module.ZLattice.Covolume
import Mathlib.MeasureTheory.Measure.Lebesgue.VolumeOfBalls
import Mathlib.Analysis.Convex.Gauge
import Mathlib.Analysis.Convex.Measure
import Mathlib.Tactic

/-! # Minkowski's second theorem -/

open MeasureTheory Matrix Topology Filter

open scoped Pointwise

namespace Thousand.Number3MinkowskiSecond

variable {n : ℕ}

/-! ### Squeezing a set along a coordinate subspace -/

/-- The map that contracts the coordinates in `J` by the factor `θ` towards those of `d`. -/
noncomputable def shrink (J : Finset (Fin n)) (θ : ℝ) (d x : Fin n → ℝ) : Fin n → ℝ :=
  fun i => if i ∈ J then θ * x i + (1 - θ) * d i else x i

theorem volume_shrink (J : Finset (Fin n)) {θ : ℝ} (hθ : 0 < θ) (d : Fin n → ℝ) (B : Set (Fin n → ℝ)) :
    volume (shrink J θ d '' B) = ENNReal.ofReal (θ ^ J.card) * volume B := by
  let D : Matrix (Fin n) (Fin n) ℝ := diagonal fun i => if i ∈ J then θ else 1
  let w : Fin n → ℝ := fun i => if i ∈ J then (1 - θ) * d i else 0
  have h1 : shrink J θ d '' B = (fun x => x + w) '' (toLin' D '' B) := by
    rw [Set.image_image]
    refine Set.image_congr fun x _ => funext fun i => ?_
    simp only [shrink, D, w, toLin'_apply, mulVec_diagonal, Pi.add_apply]
    split_ifs <;> ring
  have h2 : LinearMap.det (toLin' D) = θ ^ J.card := by
    rw [LinearMap.det_toLin', det_diagonal, Finset.prod_ite_mem, Finset.univ_inter, Finset.prod_const]
  rw [h1, Set.image_add_right, measure_preimage_add_right, Measure.addHaar_image_linearMap, h2,
    abs_of_pos (by positivity)]

theorem squeeze {K : Set (Fin n → ℝ)} (hK : IsOpen K) (hKc : Convex ℝ K) (J : Finset (Fin n)) {θ : ℝ} (hθ : 0 < θ)
    (hθ1 : θ ≤ 1) {A : Set (Fin n → ℝ)} (hA : A ⊆ K) (hAm : MeasurableSet A) :
    ∃ A' ⊆ K, MeasurableSet A' ∧ volume A' = ENNReal.ofReal (θ ^ J.card) * volume A ∧
      ∀ x ∈ A', ∀ y ∈ A', (∀ i ∉ J, x i = y i) → ∃ a ∈ A, ∃ b ∈ A, x - y = θ • (a - b) := by
  classical
  let d := TopologicalSpace.denseSeq (Fin n → ℝ)
  let pc : (Fin n → ℝ) → (Fin n → ℝ) → (Fin n → ℝ) := fun u x i => if i ∈ J then u i else x i
  have hpc : Continuous fun z : (Fin n → ℝ) × (Fin n → ℝ) => pc z.1 z.2 := by
    refine continuous_pi fun i => ?_
    by_cases h : i ∈ J
    · simp only [pc, if_pos h]; fun_prop
    · simp only [pc, if_neg h]; fun_prop
  have hex (x : Fin n → ℝ) (hx : x ∈ K) : ∃ m, pc (d m) x ∈ K := by
    have h1 : IsOpen {u | pc u x ∈ K} := hK.preimage (hpc.comp (Continuous.prodMk_left x))
    have h2 : pc x x = x := by funext i; simp [pc]
    obtain ⟨m, hm⟩ := (TopologicalSpace.denseRange_denseSeq (Fin n → ℝ)).exists_mem_open h1 ⟨x, by
      change pc x x ∈ K; rwa [h2]⟩
    exact ⟨m, hm⟩
  let Q : ℕ → Set (Fin n → ℝ) := fun m => {x | pc (d m) x ∈ K ∧ ∀ k < m, pc (d k) x ∉ K}
  have hQm (m) : MeasurableSet (Q m) := by
    have h1 (k) : MeasurableSet {x | pc (d k) x ∈ K} := (hK.preimage (hpc.comp (Continuous.prodMk_right (d k)))).measurableSet
    have h2 : Q m = {x | pc (d m) x ∈ K} ∩ ⋂ k, ⋂ (_ : k < m), {x | pc (d k) x ∈ K}ᶜ := by
      ext x; simp [Q]
    rw [h2]
    exact (h1 m).inter (MeasurableSet.iInter fun k => MeasurableSet.iInter fun _ => (h1 k).compl)
  have hQuniq {x y : Fin n → ℝ} (hxy : ∀ i ∉ J, x i = y i) {k m : ℕ} (hx : x ∈ Q k) (hy : y ∈ Q m) : k = m := by
    have h1 (l) : pc (d l) x = pc (d l) y := by
      funext i
      by_cases h : i ∈ J
      · simp [pc, h]
      · simp [pc, h, hxy i h]
    rcases lt_trichotomy k m with h | h | h
    · exact absurd (by rw [← h1]; exact hx.1) (hy.2 k h)
    · exact h
    · exact absurd (by rw [h1]; exact hy.1) (hx.2 m h)
  have hoff (m) (x) (i) (hi : i ∉ J) : shrink J θ (d m) x i = x i := by simp [shrink, hi]
  have hcont (m) : Continuous (shrink J θ (d m)) := by
    refine continuous_pi fun i => ?_
    by_cases h : i ∈ J
    · simp only [shrink, if_pos h]; fun_prop
    · simp only [shrink, if_neg h]; fun_prop
  have hinj (m) : Function.Injective (shrink J θ (d m)) := by
    intro x y h
    funext i
    have := congrFun h i
    by_cases hi : i ∈ J
    · simp only [shrink, if_pos hi] at this
      exact mul_left_cancel₀ hθ.ne' (by linarith)
    · rwa [hoff m x i hi, hoff m y i hi] at this
  have hCm (m) : MeasurableSet (shrink J θ (d m) '' (A ∩ Q m)) :=
    (hAm.inter (hQm m)).image_of_continuousOn_injOn (hcont m).continuousOn (hinj m).injOn
  refine ⟨⋃ m, shrink J θ (d m) '' (A ∩ Q m), ?_, MeasurableSet.iUnion hCm, ?_, ?_⟩
  · refine Set.iUnion_subset fun m => ?_
    rintro _ ⟨x, ⟨hxA, hxQ⟩, rfl⟩
    have h1 : shrink J θ (d m) x = θ • x + (1 - θ) • pc (d m) x := by
      funext i
      simp only [shrink, pc, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
      split_ifs <;> ring
    rw [h1]
    exact hKc (hA hxA) hxQ.1 hθ.le (by linarith) (by ring)
  · rw [measure_iUnion _ hCm]
    · simp only [volume_shrink J hθ]
      rw [ENNReal.tsum_mul_left, ← measure_iUnion _ fun m => hAm.inter (hQm m), ← Set.inter_iUnion]
      · congr 2
        refine Set.inter_eq_left.2 fun x hx => ?_
        have h1 := hex x (hA hx)
        exact Set.mem_iUnion.2 ⟨Nat.find h1, Nat.find_spec h1, fun k hk => Nat.find_min h1 hk⟩
      · intro k m hkm
        exact Set.disjoint_left.2 fun x hx hx' => hkm (hQuniq (fun _ _ => rfl) hx.2 hx'.2)
    · intro k m hkm
      refine Set.disjoint_left.2 ?_
      rintro _ ⟨x, hx, rfl⟩ ⟨y, hy, hxy⟩
      refine hkm (hQuniq (x := x) (y := y) (fun i hi => ?_) hx.2 hy.2)
      have := congrFun hxy i
      rw [hoff _ _ _ hi, hoff _ _ _ hi] at this
      exact this.symm
  · rintro x' hx' y' hy' hxy
    obtain ⟨k, x, hx, rfl⟩ := Set.mem_iUnion.1 hx'
    obtain ⟨m, y, hy, rfl⟩ := Set.mem_iUnion.1 hy'
    have h1 : ∀ i ∉ J, x i = y i := fun i hi => by have := hxy i hi; rwa [hoff _ _ _ hi, hoff _ _ _ hi] at this
    obtain rfl := hQuniq h1 hx.2 hy.2
    refine ⟨x, hx.1, y, hy.1, funext fun i => ?_⟩
    by_cases hi : i ∈ J
    · simp only [shrink, if_pos hi, Pi.sub_apply, Pi.smul_apply, smul_eq_mul]; ring
    · simp only [shrink, if_neg hi, Pi.sub_apply, Pi.smul_apply, smul_eq_mul, h1 i hi]; ring

theorem chain {K : Set (Fin n → ℝ)} (hK : IsOpen K) (hKc : Convex ℝ K) (θ : ℕ → ℝ) (h0 : ∀ m, 0 < θ m) (h1 : ∀ m, θ m ≤ 1)
    (s : ℕ) (hs : s ≤ n) : ∃ A ⊆ K, MeasurableSet A ∧
      volume A = ENNReal.ofReal (∏ m ∈ Finset.range s, θ (m + 1) ^ (m + 1)) * volume K ∧
      ∀ x ∈ A, ∀ y ∈ A, ∀ k, 1 ≤ k → (∀ i : Fin n, k ≤ i.1 → x i = y i) →
        ∃ a ∈ K, ∃ b ∈ K, x - y = (∏ m ∈ Finset.Ico k (s + 1), θ m) • (a - b) := by
  induction s with
  | zero =>
    refine ⟨K, subset_rfl, hK.measurableSet, by simp, fun x hx y hy k hk _ => ⟨x, hx, y, hy, ?_⟩⟩
    rw [Finset.Ico_eq_empty (by omega), Finset.prod_empty, one_smul]
  | succ s ih =>
    obtain ⟨A, hAK, hAm, hAv, hA⟩ := ih (by omega)
    let J : Finset (Fin n) := Finset.univ.filter fun i => i.1 < s + 1
    have hJ : J.card = s + 1 := by
      have : J.card = (Finset.range (s + 1)).card := by
        refine Finset.card_bij (fun i _ => i.1) (fun i hi => Finset.mem_range.2 (Finset.mem_filter.1 hi).2)
          (fun i _ j _ h => Fin.ext h) fun j hj => ?_
        have hj := Finset.mem_range.1 hj
        exact ⟨⟨j, by omega⟩, Finset.mem_filter.2 ⟨Finset.mem_univ _, hj⟩, rfl⟩
      rw [this, Finset.card_range]
    obtain ⟨A', hA'K, hA'm, hA'v, hA'⟩ := squeeze hK hKc J (h0 (s + 1)) (h1 (s + 1)) hAK hAm
    refine ⟨A', hA'K, hA'm, ?_, fun x hx y hy k hk hxy => ?_⟩
    · rw [hA'v, hAv, hJ, ← mul_assoc, ← ENNReal.ofReal_mul (pow_pos (h0 _) _).le, Finset.prod_range_succ, mul_comm (θ (s + 1) ^ (s + 1))]
    · rcases le_or_gt k (s + 1) with h | h
      · obtain ⟨a, ha, b, hb, hab⟩ := hA' x hx y hy fun i hi => hxy i (by
          have : ¬ i.1 < s + 1 := fun h' => hi (Finset.mem_filter.2 ⟨Finset.mem_univ _, h'⟩)
          omega)
        obtain ⟨a', ha', b', hb', hab'⟩ := hA a ha b hb k hk fun i hi => by
          have h2 := congrFun hab i
          simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul, hxy i hi, sub_self] at h2
          exact sub_eq_zero.1 ((mul_eq_zero.1 h2.symm).resolve_left (h0 _).ne')
        refine ⟨a', ha', b', hb', ?_⟩
        rw [hab, hab', smul_smul, Finset.prod_Ico_succ_top h, mul_comm]
      · refine ⟨x, hA'K hx, y, hA'K hy, ?_⟩
        rw [Finset.Ico_eq_empty (by omega), Finset.prod_empty, one_smul]

/-! ### The upper bound -/

theorem prod_ratio (l : ℕ → ℝ) (hl : ∀ m, 0 < l m) (N : ℕ) :
    (∏ m ∈ Finset.range N, (l m / l (m + 1)) ^ (m + 1)) * l N ^ (N + 1) = ∏ m ∈ Finset.range (N + 1), l m := by
  induction N with
  | zero => simp
  | succ N ih =>
    rw [Finset.prod_range_succ _ (N + 1), ← ih, Finset.prod_range_succ, div_pow, pow_succ (l (N + 1)) (N + 1)]
    have := (hl (N + 1)).ne'
    field_simp

theorem prod_tele (l : ℕ → ℝ) (hl : ∀ m, 0 < l m) (k N : ℕ) (hk : 1 ≤ k) (hkN : k ≤ N + 1) :
    ∏ m ∈ Finset.Ico k (N + 1), (l (m - 1) / l m) = l (k - 1) / l N := by
  induction N with
  | zero =>
    have : k = 1 := by omega
    subst this; simp [(hl 0).ne']
  | succ N ih =>
    rcases hkN.eq_or_lt with rfl | h
    · simp [(hl (N + 1)).ne']
    · rw [Finset.prod_Ico_succ_top (by omega), ih (by omega), Nat.add_sub_cancel]
      have := (hl N).ne'
      field_simp

theorem upper (hn : 0 < n) (q : Seminorm ℝ (Fin n → ℝ)) (hqc : Continuous q) (v : Fin n → Fin n → ℝ)
    (hv : LinearIndependent ℝ v) (hpos : ∀ i, 0 < q (v i)) (hmono : ∀ i j, i ≤ j → q (v i) ≤ q (v j))
    (L : AddSubgroup (Fin n → ℝ)) [Countable L] (F : Set (Fin n → ℝ)) (hF : IsAddFundamentalDomain L F volume)
    (hgreedy : ∀ z ∈ L, ∀ k, z ∉ Submodule.span ℝ (v '' {j | j < k}) → q (v k) ≤ q z) :
    ENNReal.ofReal (∏ i, q (v i)) * volume {x | q x < 1} ≤ 2 ^ n * volume F := by
  classical
  haveI : NeZero n := ⟨hn.ne'⟩
  let B : Module.Basis (Fin n) ℝ (Fin n → ℝ) := basisOfLinearIndependentOfCardEqFinrank hv (by simp)
  have hB (i) : B i = v i := by simp [B]
  let T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ) := B.equivFun.symm.toLinearMap
  have hT (y) : T y = ∑ i, y i • v i := by simp [T, Module.Basis.equivFun_symm_apply, hB]
  have hTsurj : Function.Surjective T := B.equivFun.symm.surjective
  have hTc : Continuous T := T.continuous_of_finiteDimensional
  let l : ℕ → ℝ := fun m => q (v ⟨min m (n - 1), by omega⟩)
  have hl (m) : 0 < l m := hpos _
  have hlmono (a b : ℕ) (h : a ≤ b) : l a ≤ l b := hmono _ _ (Fin.mk_le_mk.2 (by omega))
  have hlv (i : Fin n) : l i = q (v i) := by
    have : min i.1 (n - 1) = i := by omega
    simp only [l, this]
  let θ : ℕ → ℝ := fun m => l (m - 1) / l m
  set R := l (n - 1) with hR
  let K' : Set (Fin n → ℝ) := T ⁻¹' {x | q x < R / 2}
  have hball : {x | q x < R / 2} = q.ball 0 (R / 2) := by ext x; simp [Seminorm.mem_ball]
  have hKo : IsOpen K' := (isOpen_lt hqc continuous_const).preimage hTc
  have hKc : Convex ℝ K' := by
    have h1 : Convex ℝ {x | q x < R / 2} := by rw [hball]; exact q.convex_ball 0 _
    exact h1.linear_preimage T
  obtain ⟨A, hAK, hAm, hAv, hA⟩ := chain hKo hKc θ (fun m => div_pos (hl _) (hl _))
    (fun m => (div_le_one (hl m)).2 (hlmono _ _ (by omega))) (n - 1) (by omega)
  have hsub1 : n - 1 + 1 = n := by omega
  have hV : volume (T '' A) ≤ volume F := by
    by_contra hlt
    rw [not_le] at hlt
    obtain ⟨x, y, hxy, hdis⟩ := exists_pair_mem_lattice_not_disjoint_vadd hF
      (by
        refine (MeasurableSet.image_of_continuousOn_injOn hAm hTc.continuousOn ?_).nullMeasurableSet
        exact B.equivFun.symm.injective.injOn) hlt
    obtain ⟨w, hw1, hw2⟩ := Set.not_disjoint_iff.1 hdis
    obtain ⟨_, ⟨a, ha, rfl⟩, h1⟩ := Set.mem_vadd_set.1 hw1
    obtain ⟨_, ⟨b, hb, rfl⟩, h2⟩ := Set.mem_vadd_set.1 hw2
    have h3 : (x : Fin n → ℝ) + T a = y + T b := h1.trans h2.symm
    have h4 : T (b - a) = ((x - y : L) : Fin n → ℝ) := by
      rw [map_sub, AddSubgroup.coe_sub, sub_eq_sub_iff_add_eq_add, add_comm, ← h3, add_comm]
    set z := T (b - a) with hz
    have hzL : z ∈ L := by rw [h4]; exact (x - y).2
    have hne : b - a ≠ 0 := by
      intro h
      rw [hz, h, map_zero] at h4
      exact hxy (sub_eq_zero.1 (Subtype.ext h4.symm))
    obtain ⟨k, hk, hkmax⟩ := Finset.exists_max_image (Finset.univ.filter fun i => (b - a) i ≠ 0) id (by
      obtain ⟨i, hi⟩ := Function.ne_iff.1 hne
      exact ⟨i, Finset.mem_filter.2 ⟨Finset.mem_univ _, hi⟩⟩)
    have hk := (Finset.mem_filter.1 hk).2
    have hsupp (i : Fin n) (hi : k.1 + 1 ≤ i.1) : b i = a i := by
      by_contra h
      have h5 : i ≤ k := hkmax i (Finset.mem_filter.2 ⟨Finset.mem_univ _, sub_ne_zero.2 h⟩)
      have : i.1 ≤ k.1 := h5
      omega
    obtain ⟨a', ha', b', hb', hab⟩ := hA b hb a ha (k.1 + 1) (by omega) hsupp
    have hlt : q z < q (v k) := by
      rw [hz, hab, map_smul, map_smul_eq_mul, prod_tele l hl _ _ (by omega) (by have := k.2; omega), Nat.add_sub_cancel,
        hlv, Real.norm_eq_abs, abs_of_pos (div_pos (hpos _) (hl _)), map_sub]
      have h5 : q (T a' - T b') < R := by
        have e1 : q (T a') < R / 2 := ha'
        have e2 : q (T b') < R / 2 := hb'
        linarith [map_sub_le_add q (T a') (T b')]
      calc q (v k) / R * q (T a' - T b') < q (v k) / R * R := mul_lt_mul_of_pos_left h5 (div_pos (hpos _) (hl _))
        _ = q (v k) := div_mul_cancel₀ _ (hl _).ne'
    refine absurd (hgreedy z hzL k ?_) (not_le.2 hlt)
    intro hmem
    have h6 : v '' {j | j < k} = B '' {j | j < k} := Set.image_congr fun i _ => (hB i).symm
    rw [h6, B.mem_span_image] at hmem
    have h7 : k ∈ (B.repr z).support := by
      rw [Finsupp.mem_support_iff]
      have : B.repr z k = (b - a) k := by
        have e : B.equivFun z = b - a := B.equivFun.apply_symm_apply (b - a)
        rw [← B.equivFun_apply, e]
      rw [this]; exact hk
    exact lt_irrefl k (hmem h7)
  have hRpos : 0 < R := hl _
  have h5 : volume (T '' A) = ENNReal.ofReal ((∏ i, q (v i)) / 2 ^ n) * volume {x | q x < 1} := by
    have e1 : T '' K' = (R / 2) • {x | q x < 1} := by
      rw [Set.image_preimage_eq _ hTsurj]
      ext x
      rw [Set.mem_smul_set_iff_inv_smul_mem₀ (by positivity)]
      simp only [Set.mem_ofPred_eq, map_smul_eq_mul, Real.norm_eq_abs, abs_of_pos (inv_pos.2 (half_pos hRpos))]
      rw [inv_mul_lt_iff₀ (half_pos hRpos), mul_one]
    have e2 : ENNReal.ofReal |LinearMap.det T| * volume K' = ENNReal.ofReal ((R / 2) ^ n) * volume {x | q x < 1} := by
      rw [← Measure.addHaar_image_linearMap, e1, Measure.addHaar_smul_of_nonneg _ (by positivity), Module.finrank_fin_fun]
    have e3 : (∏ m ∈ Finset.range (n - 1), θ (m + 1) ^ (m + 1)) * R ^ n = ∏ i, q (v i) := by
      have := prod_ratio l hl (n - 1)
      rw [hsub1] at this
      rw [Finset.prod_congr rfl fun i _ => (hlv i).symm, ← Finset.prod_range (fun i => l i), ← this]
      rfl
    rw [Measure.addHaar_image_linearMap, hAv, mul_left_comm, e2, ← mul_assoc, ← ENNReal.ofReal_mul
      (Finset.prod_nonneg fun m _ => (pow_pos (div_pos (hl _) (hl _)) _).le), div_pow, ← mul_div_assoc, e3]
  rw [h5] at hV
  have h6 : ENNReal.ofReal (∏ i, q (v i)) = 2 ^ n * ENNReal.ofReal ((∏ i, q (v i)) / 2 ^ n) := by
    rw [show (2 : ENNReal) ^ n = ENNReal.ofReal (2 ^ n) by rw [ENNReal.ofReal_pow two_pos.le]; norm_num,
      ← ENNReal.ofReal_mul (by positivity)]
    congr 1; field_simp
  rw [h6, mul_assoc]
  exact mul_le_mul_right hV _

/-! ### The lower bound -/

theorem volume_cross : volume {y : Fin n → ℝ | ∑ i, |y i| < 1} = ENNReal.ofReal (2 ^ n / n.factorial) := by
  have h := MeasureTheory.volume_sum_rpow_lt_one (Fin n) (p := 1) le_rfl
  simp only [Real.rpow_one, Fintype.card_fin, div_one] at h
  rw [h, Real.Gamma_nat_eq_factorial, show Real.Gamma (1 + 1) = 1 by
    have := Real.Gamma_nat_eq_factorial 1
    simpa using this, mul_one]

theorem lower (q : Seminorm ℝ (Fin n → ℝ)) (v : Fin n → Fin n → ℝ)
    (hv : LinearIndependent ℝ v) (hpos : ∀ i, 0 < q (v i)) (L : Submodule ℤ (Fin n → ℝ)) [DiscreteTopology L] [IsZLattice ℝ L]
    (hvL : ∀ i, v i ∈ L) :
    ENNReal.ofReal (2 ^ n / n.factorial * ZLattice.covolume L) ≤ ENNReal.ofReal (∏ i, q (v i)) * volume {x | q x < 1} := by
  classical
  -- the determinant of `v` is a multiple of the covolume
  have hfr : Module.finrank ℤ L = n := by rw [ZLattice.rank ℝ L, Module.finrank_fin_fun]
  haveI : Module.Free ℤ L := ZLattice.module_free ℝ L
  haveI : Module.Finite ℤ L := ZLattice.module_finite ℝ L
  let b : Module.Basis (Fin n) ℤ L := Module.finBasisOfFinrankEq ℤ L hfr
  let N : Matrix (Fin n) (Fin n) ℤ := Matrix.of fun i j => b.repr ⟨v i, hvL i⟩ j
  have hN : Matrix.of v = N.map (Int.cast : ℤ → ℝ) * Matrix.of (((↑) : L → Fin n → ℝ) ∘ b) := by
    ext i j
    have h1 := congrArg (fun x : L => (x : Fin n → ℝ) j) (b.sum_repr ⟨v i, hvL i⟩)
    simp only [Submodule.coe_sum, Submodule.coe_smul, Finset.sum_apply, Pi.smul_apply, zsmul_eq_mul] at h1
    rw [Matrix.mul_apply, Matrix.of_apply, ← h1]
    rfl
  have hdet : (Matrix.of v).det = (N.det : ℝ) * (Matrix.of (((↑) : L → Fin n → ℝ) ∘ b)).det := by
    rw [hN, det_mul]; congr 1; exact ((Int.castRingHom ℝ).map_det _).symm
  have hv0 : (Matrix.of v).det ≠ 0 := by
    have : LinearIndependent ℝ (Matrix.of v).row := hv
    exact ((Matrix.isUnit_iff_isUnit_det _).1 (Matrix.linearIndependent_rows_iff_isUnit.1 this)).ne_zero
  have hcov : ZLattice.covolume L ≤ |(Matrix.of v).det| := by
    rw [hdet, abs_mul, ← ZLattice.covolume_eq_det L b]
    have h1 : N.det ≠ 0 := by rintro h; rw [hdet, h] at hv0; simp at hv0
    have h2 : (1 : ℝ) ≤ |(N.det : ℝ)| := by exact_mod_cast Int.one_le_abs h1
    exact le_mul_of_one_le_left (ZLattice.covolume_pos L).le h2
  let T : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ) := toLin' (Matrix.of fun i => (q (v i))⁻¹ • v i)ᵀ
  have hT (y) : T y = ∑ i, (y i * (q (v i))⁻¹) • v i := by
    funext j
    simp only [T, toLin'_apply, mulVec, dotProduct, transpose_apply, Matrix.of_apply, Finset.sum_apply, Pi.smul_apply,
      smul_eq_mul]
    exact Finset.sum_congr rfl fun i _ => by ring
  have hTdet : LinearMap.det T = (∏ i, q (v i))⁻¹ * (Matrix.of v).det := by
    have : (Matrix.of fun i => (q (v i))⁻¹ • v i) = diagonal (fun i => (q (v i))⁻¹) * Matrix.of v := by
      ext i j; simp [Matrix.diagonal_mul]
    rw [LinearMap.det_toLin', det_transpose, this, det_mul, det_diagonal, Finset.prod_inv_distrib]
  have hsub : T '' {y | ∑ i, |y i| < 1} ⊆ {x | q x < 1} := by
    rintro _ ⟨y, hy, rfl⟩
    rw [Set.mem_ofPred_eq, hT]
    refine lt_of_le_of_lt ?_ hy
    refine (Finset.le_sum_of_subadditive q (map_zero q).le (map_add_le_add q) _ _).trans (Finset.sum_le_sum fun i _ => ?_)
    rw [map_smul_eq_mul, Real.norm_eq_abs, abs_mul, abs_of_pos (inv_pos.2 (hpos i)), mul_assoc,
      inv_mul_cancel₀ (hpos i).ne', mul_one]
  have h1 := measure_mono (μ := volume) hsub
  rw [Measure.addHaar_image_linearMap, volume_cross, hTdet] at h1
  have hP : 0 < ∏ i, q (v i) := Finset.prod_pos fun i _ => hpos i
  refine le_trans ?_ (mul_le_mul_right h1 _)
  rw [← ENNReal.ofReal_mul (abs_nonneg _), ← ENNReal.ofReal_mul hP.le]
  refine ENNReal.ofReal_le_ofReal ?_
  rw [abs_mul, abs_of_pos (inv_pos.2 hP), ← mul_assoc, ← mul_assoc, mul_inv_cancel₀ hP.ne', one_mul, mul_comm]
  exact mul_le_mul_of_nonneg_right hcov (by positivity)

/-! ### Successive minima -/

/-- The `k`-th successive minimum of `K` with respect to `L`: the infimum of the numbers `r > 0` such that `r • K` contains
`k` linearly independent points of `L`. -/
noncomputable def minimum (K : Set (Fin n → ℝ)) (L : Submodule ℤ (Fin n → ℝ)) (k : ℕ) : ℝ :=
  sInf {r : ℝ | 0 < r ∧ ∃ w : Fin k → Fin n → ℝ, LinearIndependent ℝ w ∧ ∀ i, w i ∈ L ∧ w i ∈ r • K}

theorem exists_min (q : Seminorm ℝ (Fin n → ℝ)) {c : ℝ} (hc : 0 < c) (hq : ∀ x, c * ‖x‖ ≤ q x)
    (L : Submodule ℤ (Fin n → ℝ)) [DiscreteTopology L] [IsZLattice ℝ L] (S : Submodule ℝ (Fin n → ℝ)) (hS : S ≠ ⊤) :
    ∃ x ∈ L, x ∉ S ∧ ∀ z ∈ L, z ∉ S → q x ≤ q z := by
  obtain ⟨x₀, hx₀, hx₀S⟩ : ∃ x ∈ L, x ∉ S := by
    by_contra h
    push Not at h
    refine hS (top_le_iff.1 ?_)
    rw [← IsZLattice.span_top (K := ℝ) (L := L)]
    exact Submodule.span_le.2 h
  have hfin : (Metric.closedBall (0 : Fin n → ℝ) (q x₀ / c) ∩ (L : Set (Fin n → ℝ))).Finite := by
    refine Metric.finite_isBounded_inter_isClosed DiscreteTopology.isDiscrete Metric.isBounded_closedBall ?_
    change IsClosed (L.toAddSubgroup : Set (Fin n → ℝ))
    haveI : DiscreteTopology L.toAddSubgroup := ‹DiscreteTopology L›
    exact AddSubgroup.isClosed_of_discreteTopology
  have hmem {z : Fin n → ℝ} (hz : q z ≤ q x₀) : z ∈ Metric.closedBall (0 : Fin n → ℝ) (q x₀ / c) := by
    rw [mem_closedBall_zero_iff, le_div_iff₀ hc, mul_comm]; exact (hq z).trans hz
  obtain ⟨x, hx, hmin⟩ := Set.exists_min_image (Metric.closedBall (0 : Fin n → ℝ) (q x₀ / c) ∩ (L : Set (Fin n → ℝ)) ∩ (Sᶜ : Set _)) q
    (hfin.subset Set.inter_subset_left) ⟨x₀, ⟨hmem le_rfl, hx₀⟩, hx₀S⟩
  refine ⟨x, hx.1.2, hx.2, fun z hz hzS => ?_⟩
  rcases le_total (q z) (q x₀) with h | h
  · exact hmin z ⟨⟨hmem h, hz⟩, hzS⟩
  · exact (hmin x₀ ⟨⟨hmem le_rfl, hx₀⟩, hx₀S⟩).trans h

theorem exists_greedy (q : Seminorm ℝ (Fin n → ℝ)) {c : ℝ} (hc : 0 < c) (hq : ∀ x, c * ‖x‖ ≤ q x)
    (L : Submodule ℤ (Fin n → ℝ)) [DiscreteTopology L] [IsZLattice ℝ L] :
    ∃ v : Fin n → Fin n → ℝ, LinearIndependent ℝ v ∧ (∀ i, v i ∈ L) ∧
      ∀ z ∈ L, ∀ k, z ∉ Submodule.span ℝ (v '' {j | j < k}) → q (v k) ≤ q z := by
  classical
  choose! f hfL hfS hfmin using exists_min q hc hq L
  obtain ⟨S, hS0, hS1⟩ : ∃ S : ℕ → Submodule ℝ (Fin n → ℝ), S 0 = ⊥ ∧ ∀ k, S (k + 1) = S k ⊔ Submodule.span ℝ {f (S k)} :=
    ⟨fun k => Nat.rec ⊥ (fun _ S => S ⊔ Submodule.span ℝ {f S}) k, rfl, fun _ => rfl⟩
  have hspan (k : ℕ) : S k = Submodule.span ℝ ((fun j => f (S j)) '' {j | j < k}) := by
    induction k with
    | zero => rw [hS0]; simp
    | succ k ih =>
      rw [hS1, ih, ← Submodule.span_union]
      congr 1
      have : {j | j < k + 1} = {j | j < k} ∪ {k} := by ext j; simp; omega
      rw [this, Set.image_union, Set.image_singleton, ← ih]
  have hle (k : ℕ) : Module.finrank ℝ ↥(S k) ≤ k := by
    induction k with
    | zero => rw [hS0, finrank_bot]
    | succ k ih =>
      rw [hS1]
      refine (Submodule.finrank_add_le_finrank_add_finrank _ _).trans (add_le_add ih ?_)
      exact (finrank_span_le_card _).trans (by simp)
  have hne (k : ℕ) (hk : k < n) : S k ≠ ⊤ := by
    intro h
    have := hle k
    rw [h, finrank_top, Module.finrank_fin_fun] at this
    omega
  have hge (k : ℕ) (hk : k ≤ n) : k ≤ Module.finrank ℝ ↥(S k) := by
    induction k with
    | zero => exact Nat.zero_le _
    | succ k ih =>
      refine (Nat.succ_le_succ (ih (by omega))).trans (Nat.succ_le_of_lt (Submodule.finrank_lt_finrank_of_lt ?_))
      refine lt_of_le_of_ne (by rw [hS1]; exact le_sup_left) fun h => hfS _ (hne k hk) ?_
      have h1 : f (S k) ∈ S (k + 1) := by
        rw [hS1]; exact Submodule.mem_sup_right (Submodule.mem_span_singleton_self _)
      rwa [← h] at h1
  have him (k : ℕ) (hk : k ≤ n) : S k = Submodule.span ℝ ((fun i : Fin n => f (S i)) '' {j | j.1 < k}) := by
    rw [hspan k]
    congr 1
    ext x
    constructor
    · rintro ⟨j, hj, rfl⟩; exact ⟨⟨j, lt_of_lt_of_le hj hk⟩, hj, rfl⟩
    · rintro ⟨j, hj, rfl⟩; exact ⟨j, hj, rfl⟩
  refine ⟨fun i => f (S i), ?_, fun i => hfL _ (hne i i.2), fun z hz k hzk => hfmin _ (hne k k.2) z hz ?_⟩
  · refine linearIndependent_of_top_le_span_of_card_eq_finrank ?_ (by simp)
    have h1 : S n = ⊤ := Submodule.eq_top_of_finrank_eq (by
      rw [Module.finrank_fin_fun]; exact le_antisymm (hle n) (hge n le_rfl))
    rw [← h1, him n le_rfl]
    exact Submodule.span_mono (Set.image_subset_range _ _)
  · rw [him k k.2.le]; exact hzk

theorem minimum_eq {K : Set (Fin n → ℝ)} (q : Seminorm ℝ (Fin n → ℝ)) (hK1 : {x | q x < 1} ⊆ K) (hK2 : K ⊆ {x | q x ≤ 1})
    (L : Submodule ℤ (Fin n → ℝ)) (v : Fin n → Fin n → ℝ) (hv : LinearIndependent ℝ v) (hpos : ∀ i, 0 < q (v i))
    (hvL : ∀ i, v i ∈ L) (hgreedy : ∀ z ∈ L, ∀ k, z ∉ Submodule.span ℝ (v '' {j | j < k}) → q (v k) ≤ q z)
    (hmono : ∀ i j, i ≤ j → q (v i) ≤ q (v j)) (k : Fin n) : minimum K L (k + 1) = q (v k) := by
  classical
  refine le_antisymm ?_ ?_
  · refine le_of_forall_pos_le_add fun ε hε => csInf_le ⟨0, fun r hr => hr.1.le⟩ ⟨by linarith [hpos k], ?_⟩
    have hr : 0 < q (v k) + ε := by linarith [hpos k]
    refine ⟨fun i => v (Fin.castLE k.2 i), hv.comp _ (Fin.castLE_injective _), fun i => ⟨hvL _, ?_⟩⟩
    rw [Set.mem_smul_set_iff_inv_smul_mem₀ hr.ne']
    refine hK1 ?_
    rw [Set.mem_ofPred_eq, map_smul_eq_mul, Real.norm_eq_abs, abs_of_pos (inv_pos.2 hr), inv_mul_lt_iff₀ hr, mul_one]
    have : q (v (Fin.castLE k.2 i)) ≤ q (v k) := hmono _ _ (Fin.mk_le_mk.2 (by have := i.2; simp; omega))
    linarith
  · refine le_csInf ?_ ?_
    · refine ⟨q (v k) + 1, by linarith [hpos k], fun i => v (Fin.castLE k.2 i), hv.comp _ (Fin.castLE_injective _),
        fun i => ⟨hvL _, ?_⟩⟩
      have hr : 0 < q (v k) + 1 := by linarith [hpos k]
      rw [Set.mem_smul_set_iff_inv_smul_mem₀ hr.ne']
      refine hK1 ?_
      rw [Set.mem_ofPred_eq, map_smul_eq_mul, Real.norm_eq_abs, abs_of_pos (inv_pos.2 hr), inv_mul_lt_iff₀ hr, mul_one]
      have : q (v (Fin.castLE k.2 i)) ≤ q (v k) := hmono _ _ (Fin.mk_le_mk.2 (by have := i.2; simp; omega))
      linarith
    · rintro r ⟨hr, w, hw, hwL⟩
      obtain ⟨i, hi⟩ : ∃ i, w i ∉ Submodule.span ℝ (v '' {j | j < k}) := by
        by_contra h
        push Not at h
        have h1 : Submodule.span ℝ (Set.range w) ≤ Submodule.span ℝ (v '' {j | j < k}) :=
          Submodule.span_le.2 (Set.range_subset_iff.2 h)
        have h2 := Submodule.finrank_mono h1
        rw [finrank_span_eq_card hw, Fintype.card_fin] at h2
        have h3 : Module.finrank ℝ (Submodule.span ℝ (v '' {j | j < k})) ≤ k := by
          have h4 : v '' {j | j < k} = ((Finset.Iio k).image v : Finset _) := by
            rw [Finset.coe_image]; congr 1; ext j; simp
          rw [h4]
          refine (finrank_span_finset_le_card _).trans (Finset.card_image_le.trans ?_)
          rw [Fin.card_Iio]
        omega
      refine (hgreedy _ (hwL i).1 k hi).trans ?_
      have h1 := hK2 ((Set.mem_smul_set_iff_inv_smul_mem₀ hr.ne' _ _).1 (hwL i).2)
      rwa [Set.mem_ofPred_eq, map_smul_eq_mul, Real.norm_eq_abs, abs_of_pos (inv_pos.2 hr), inv_mul_le_iff₀ hr, mul_one] at h1

/-- Q6867853, **Minkowski's second theorem**: let `L` be a lattice in `ℝ ^ n` and `K` a bounded convex set with `K = -K`
and with non-empty interior, and let `λ₁ ≤ … ≤ λₙ` be its successive minima with respect to `L`. Then
`2 ^ n / n! · vol (ℝ ^ n / L) ≤ λ₁ ⋯ λₙ · vol K ≤ 2 ^ n · vol (ℝ ^ n / L)`. -/
theorem minkowski_second (hn : 0 < n) (K : Set (Fin n → ℝ)) (hKc : Convex ℝ K) (hKs : ∀ x ∈ K, -x ∈ K) (hKb : Bornology.IsBounded K)
    (hKi : (interior K).Nonempty) (L : Submodule ℤ (Fin n → ℝ)) [DiscreteTopology L] [IsZLattice ℝ L] :
    2 ^ n / n.factorial * ZLattice.covolume L ≤ (∏ i : Fin n, minimum K L (i + 1)) * volume.real K ∧
      (∏ i : Fin n, minimum K L (i + 1)) * volume.real K ≤ 2 ^ n * ZLattice.covolume L := by
  classical
  have h0 : (0 : Fin n → ℝ) ∈ interior K := by
    obtain ⟨x, hx⟩ := hKi
    have hneg : -x ∈ interior K := by
      have h1 : -interior K ⊆ interior K := by
        refine interior_maximal (fun y hy => ?_) isOpen_interior.neg
        have := hKs _ (interior_subset (Set.mem_neg.1 hy))
        rwa [neg_neg] at this
      exact h1 (Set.neg_mem_neg.2 hx)
    have := hKc.interior hx hneg (show (0 : ℝ) ≤ 1 / 2 by norm_num) (show (0 : ℝ) ≤ 1 / 2 by norm_num) (by norm_num)
    rwa [smul_neg, add_neg_cancel] at this
  have hK0 : K ∈ 𝓝 (0 : Fin n → ℝ) := mem_interior_iff_mem_nhds.1 h0
  have habs : Absorbent ℝ K := absorbent_nhds_zero hK0
  have hbal : Balanced ℝ K := (balanced_iff_neg_mem hKc).2 fun x hx => hKs x hx
  let q : Seminorm ℝ (Fin n → ℝ) := gaugeSeminorm hbal hKc habs
  have hq (x) : q x = gauge K x := rfl
  have hqc : Continuous q := continuous_gauge hKc hK0
  have hint : {x | q x < 1} = interior K := setOfPred_gauge_lt_one_eq_interior hKc hK0
  have hK1 : {x | q x < 1} ⊆ K := hint.subset.trans interior_subset
  have hK2 : K ⊆ {x | q x ≤ 1} := fun x hx => gauge_le_one_of_mem hx
  obtain ⟨R, hR, hKR⟩ := hKb.subset_closedBall_lt 0 0
  have hqR (x : Fin n → ℝ) : R⁻¹ * ‖x‖ ≤ q x := by
    have := le_gauge_of_subset_closedBall habs hR.le hKR (x := x)
    rwa [div_eq_inv_mul] at this
  obtain ⟨v, hv, hvL, hgreedy⟩ := exists_greedy q (inv_pos.2 hR) hqR L
  have hpos (i) : 0 < q (v i) :=
    lt_of_lt_of_le (mul_pos (inv_pos.2 hR) (norm_pos_iff.2 (hv.ne_zero i))) (hqR _)
  have hmono (i j : Fin n) (hij : i ≤ j) : q (v i) ≤ q (v j) := by
    refine hgreedy _ (hvL j) i ?_
    exact hv.notMem_span_image (s := {k | k < i}) (fun h => absurd h (not_lt.2 hij))
  have hmin : ∏ i : Fin n, minimum K L (i + 1) = ∏ i, q (v i) :=
    Finset.prod_congr rfl fun i _ => minimum_eq q hK1 hK2 L v hv hpos hvL hgreedy hmono i
  have hP : 0 ≤ ∏ i, q (v i) := Finset.prod_nonneg fun i _ => (hpos i).le
  have hfin : volume K ≠ ⊤ := hKb.measure_lt_top.ne
  have hvol : volume {x | q x < 1} = volume K := by
    refine le_antisymm (measure_mono hK1) ?_
    have h1 : K ⊆ interior K ∪ frontier K := by
      rw [← closure_eq_interior_union_frontier]; exact subset_closure
    refine (measure_mono h1).trans ((measure_union_le _ _).trans ?_)
    have h2 : volume (frontier K) = 0 := Convex.addHaar_frontier (volume : Measure (Fin n → ℝ)) hKc
    rw [h2, add_zero, hint]
  rw [hmin]
  have hprod : ((∏ i, q (v i)) * volume.real K) = (ENNReal.ofReal (∏ i, q (v i)) * volume {x | q x < 1}).toReal := by
    rw [hvol, ENNReal.toReal_mul, ENNReal.toReal_ofReal hP, measureReal_def]
  have hne : ENNReal.ofReal (∏ i, q (v i)) * volume {x | q x < 1} ≠ ⊤ := by
    rw [hvol]; exact ENNReal.mul_ne_top ENNReal.ofReal_ne_top hfin
  constructor
  · rw [hprod]
    exact (ENNReal.ofReal_le_iff_le_toReal hne).1 (lower q v hv hpos L hvL)
  · haveI : Module.Free ℤ L := ZLattice.module_free ℝ L
    haveI : Module.Finite ℤ L := ZLattice.module_finite ℝ L
    let b := Module.Free.chooseBasis ℤ L
    have hF := ZLattice.isAddFundamentalDomain b (volume : Measure (Fin n → ℝ))
    haveI : Countable L.toAddSubgroup := (inferInstance : Countable L)
    have h1 := upper hn q hqc v hv hpos hmono L.toAddSubgroup _ hF fun z hz k => hgreedy z hz k
    have h2 : volume (ZSpan.fundamentalDomain (b.ofZLatticeBasis ℝ L)) ≠ ⊤ :=
      (ZSpan.fundamentalDomain_isBounded _).measure_lt_top.ne
    have h3 := ENNReal.toReal_mono (ENNReal.mul_ne_top (by simp) h2) h1
    rw [hprod]
    refine h3.trans_eq ?_
    rw [ENNReal.toReal_mul, ZLattice.covolume_eq_measure_fundamentalDomain L volume hF, measureReal_def]
    simp

end Thousand.Number3MinkowskiSecond
