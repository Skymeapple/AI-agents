import Mathlib.Analysis.Normed.Operator.Banach
import Mathlib.Analysis.Normed.Operator.Bilinear
import Mathlib.Analysis.Normed.Operator.NormedSpace
import Mathlib.Analysis.Normed.Operator.Completeness
import Mathlib.Analysis.Normed.Module.HahnBanach
import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.Topology.Algebra.Module.LinearPMap
import Mathlib.Topology.Algebra.Module.ContinuousLinearMap.Quotient
import Mathlib.Analysis.Normed.Group.Quotient
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.Analysis.SpecificLimits.Normed

/-! # The closed range theorem

Banach's theorem for closed, densely defined operators `T : X →ₗ.[𝕜] Y` between Banach spaces over `ℝ`
or `ℂ`. The transpose `T'` is defined through its graph, `{(y', x') | y' (T x) = x' x for x ∈ D(T)}`. -/

open Set Metric Filter Topology

namespace Thousand.ClosedRange

variable {𝕜 X Y G Z : Type*} [RCLike 𝕜] [NormedAddCommGroup X] [NormedSpace 𝕜 X]
  [NormedAddCommGroup Y] [NormedSpace 𝕜 Y] [NormedAddCommGroup G] [NormedSpace 𝕜 G]
  [NormedAddCommGroup Z] [NormedSpace 𝕜 Z]

lemma norm_le_of_re_le {φ : StrongDual 𝕜 X} {u : ℝ}
    (h : ∀ x ∈ closedBall (0 : X) 1, RCLike.re (φ x) ≤ u) : ‖φ‖ ≤ u := by
  have hu : 0 ≤ u := by simpa using h 0 (by simp)
  letI : NormedSpace ℝ X := NormedSpace.restrictScalars ℝ 𝕜 X
  refine ContinuousLinearMap.opNorm_le_of_unit_norm hu fun x hx => ?_
  obtain ⟨c, hc, hcx⟩ := RCLike.exists_norm_eq_mul_self (φ x)
  have h3 := h (c • x) (by rw [mem_closedBall_zero_iff, norm_smul, hc, hx, one_mul])
  rwa [map_smul, smul_eq_mul, ← hcx, RCLike.ofReal_re] at h3

/-- If the transpose of `q` is bounded below, every `z` is approximated by values of `q` at vectors of
controlled norm. -/
lemma exists_approx (q : G →L[𝕜] Z) {c : ℝ} (hc : 0 < c)
    (h : ∀ z' : StrongDual 𝕜 Z, c * ‖z'‖ ≤ ‖z'.comp q‖) (z : Z) :
    ∃ g : G, ‖g‖ ≤ c⁻¹ * ‖z‖ ∧ ‖z - q g‖ ≤ 2⁻¹ * ‖z‖ := by
  rcases eq_or_ne z 0 with rfl | hz
  · exact ⟨0, by simp⟩
  letI : NormedSpace ℝ G := NormedSpace.restrictScalars ℝ 𝕜 G
  letI : NormedSpace ℝ Z := NormedSpace.restrictScalars ℝ 𝕜 Z
  haveI : IsScalarTower ℝ 𝕜 G := IsScalarTower.of_algebraMap_smul fun _ _ => rfl
  haveI : IsScalarTower ℝ 𝕜 Z := IsScalarTower.of_algebraMap_smul fun _ _ => rfl
  have hn : 0 < ‖z‖ := norm_pos_iff.2 hz
  have hcl : closedBall (0 : Z) c ⊆ closure (q '' closedBall 0 1) := by
    intro w hw
    by_contra hno
    have hconv : Convex ℝ (q '' closedBall 0 1) :=
      (convex_closedBall (0 : G) 1).is_linear_image (q.restrictScalars ℝ).toLinearMap.isLinear
    obtain ⟨f, u, hf, hfw⟩ := RCLike.geometric_hahn_banach_closed_point (𝕜 := 𝕜) hconv.closure
      isClosed_closure hno
    have h1 : ‖f.comp q‖ ≤ u := norm_le_of_re_le fun x hx => (hf _ (subset_closure ⟨x, hx, rfl⟩)).le
    have h2 : RCLike.re (f w) ≤ ‖f‖ * ‖w‖ := (RCLike.re_le_norm _).trans (f.le_opNorm w)
    have h3 := mul_le_mul_of_nonneg_left (mem_closedBall_zero_iff.1 hw) (norm_nonneg f)
    linarith [h f]
  set a : 𝕜 := ((c / ‖z‖ : ℝ) : 𝕜) with ha
  have han : ‖a‖ = c / ‖z‖ := by rw [ha, RCLike.norm_ofReal, abs_of_pos (by positivity)]
  have ha0 : a ≠ 0 := by rw [← norm_pos_iff, han]; positivity
  have hw : a • z ∈ closedBall (0 : Z) c := by
    rw [mem_closedBall_zero_iff, norm_smul, han, div_mul_cancel₀ _ hn.ne']
  obtain ⟨_, ⟨g, hg, rfl⟩, hdist⟩ := Metric.mem_closure_iff.1 (hcl hw) (c / 2) (by positivity)
  refine ⟨a⁻¹ • g, ?_, ?_⟩
  · rw [norm_smul, norm_inv, han, inv_div, div_eq_inv_mul, mul_assoc]
    exact mul_le_mul_of_nonneg_left
      (mul_le_of_le_one_right hn.le (mem_closedBall_zero_iff.1 hg)) (by positivity)
  · have h1 : z - q (a⁻¹ • g) = a⁻¹ • (a • z - q g) := by
      rw [smul_sub, smul_smul, inv_mul_cancel₀ ha0, one_smul, map_smul]
    rw [h1, norm_smul, norm_inv, han, ← dist_eq_norm, inv_div]
    calc ‖z‖ / c * dist (a • z) (q g) ≤ ‖z‖ / c * (c / 2) :=
          mul_le_mul_of_nonneg_left hdist.le (by positivity)
      _ = 2⁻¹ * ‖z‖ := by field_simp

/-- If the transpose of `q : G → Z` is bounded below and `G` is complete, then `q` is surjective. -/
lemma surjective_of_transpose_bound [CompleteSpace G] (q : G →L[𝕜] Z) {c : ℝ} (hc : 0 < c)
    (h : ∀ z' : StrongDual 𝕜 Z, c * ‖z'‖ ≤ ‖z'.comp q‖) : Function.Surjective q := by
  choose g hg1 hg2 using exists_approx q hc h
  intro z
  let r : ℕ → Z := fun n => (fun w => w - q (g w))^[n] z
  have hr : ∀ n, r (n + 1) = r n - q (g (r n)) := fun n => Function.iterate_succ_apply' _ _ _
  have hrn : ∀ n, ‖r n‖ ≤ (2⁻¹ : ℝ) ^ n * ‖z‖ := by
    intro n
    induction n with
    | zero => simp [r]
    | succ n ih =>
      rw [hr, pow_succ', mul_assoc]
      exact (hg2 _).trans (mul_le_mul_of_nonneg_left ih (by norm_num))
  have hpow : Tendsto (fun n : ℕ => (2⁻¹ : ℝ) ^ n * ‖z‖) atTop (𝓝 0) := by
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one (r := (2⁻¹ : ℝ)) (by norm_num)
      (by norm_num)).mul_const ‖z‖
  have hsum : Summable fun n => g (r n) := by
    refine Summable.of_norm_bounded (g := fun n => c⁻¹ * ((2⁻¹ : ℝ) ^ n * ‖z‖)) ?_ fun n =>
      (hg1 _).trans (mul_le_mul_of_nonneg_left (hrn n) (by positivity))
    exact ((summable_geometric_of_lt_one (by norm_num) (by norm_num)).mul_right _).mul_left _
  refine ⟨∑' n, g (r n), ?_⟩
  have h1 : ∀ n, q (∑ i ∈ Finset.range n, g (r i)) = z - r n := by
    intro n
    induction n with
    | zero => simp [r]
    | succ n ih => rw [Finset.sum_range_succ, map_add, ih, hr]; abel
  have h2 := (q.continuous.tendsto _).comp hsum.hasSum.tendsto_sum_nat
  have h3 : Tendsto (fun n => z - r n) atTop (𝓝 (z - 0)) :=
    tendsto_const_nhds.sub (squeeze_zero_norm hrn hpow)
  rw [sub_zero] at h3
  exact tendsto_nhds_unique (h2.congr h1) h3

/-- If `q : G → Z` has dense range and its transpose has closed range, then `q` is surjective. -/
lemma surjective_of_isClosed [CompleteSpace G] [CompleteSpace Z] (q : G →L[𝕜] Z)
    (hq : DenseRange q)
    (hcl : IsClosed (range fun z' : StrongDual 𝕜 Z => z'.comp q)) : Function.Surjective q := by
  let Φ : StrongDual 𝕜 Z →L[𝕜] StrongDual 𝕜 G := (ContinuousLinearMap.compL 𝕜 G Z 𝕜).flip q
  have hinj : Function.Injective Φ := fun a b hab => by
    refine DFunLike.coe_injective (hq.equalizer a.continuous b.continuous ?_)
    funext g
    exact DFunLike.congr_fun hab g
  obtain ⟨K, hK⟩ := (ContinuousLinearMap.isClosed_range_iff_antilipschitz_of_injective Φ hinj).1 hcl
  refine surjective_of_transpose_bound q (c := (K + 1 : ℝ)⁻¹) (by positivity) fun z' => ?_
  have h1 : ‖z'‖ ≤ K * ‖z'.comp q‖ := by
    simpa [Φ] using hK.le_mul_dist z' 0
  rw [inv_mul_le_iff₀ (by positivity)]
  nlinarith [norm_nonneg (z'.comp q)]

/-! ## The transpose of an unbounded operator -/

/-- The graph of the transpose: pairs `(y', x')` with `y' (T x) = x' x` for all `x` in the domain. -/
def transposeGraph (T : X →ₗ.[𝕜] Y) : Submodule 𝕜 (StrongDual 𝕜 Y × StrongDual 𝕜 X) where
  carrier := {p | ∀ x : T.domain, p.1 (T x) = p.2 x}
  add_mem' := fun {a b} ha hb x => by simp [ha x, hb x]
  zero_mem' := fun x => by simp
  smul_mem' := fun c a ha x => by simp [ha x]

/-- The transpose `T' : Y' → X'` of an operator `T` from a subspace of `X` to `Y`. (It is meaningful if
the domain of `T` is dense.) -/
noncomputable def transpose (T : X →ₗ.[𝕜] Y) : StrongDual 𝕜 Y →ₗ.[𝕜] StrongDual 𝕜 X :=
  (transposeGraph T).toLinearPMap

/-- The defining property of the transpose of a densely defined operator: `y'` is in the domain of `T'`
and `T' y' = x'` if and only if `y' (T x) = x' x` for all `x` in the domain of `T`. -/
lemma mem_graph_transpose {T : X →ₗ.[𝕜] Y} (hT : Dense (T.domain : Set X)) {y' : StrongDual 𝕜 Y}
    {x' : StrongDual 𝕜 X} : (y', x') ∈ (transpose T).graph ↔ ∀ x : T.domain, y' (T x) = x' x := by
  have : (transpose T).graph = transposeGraph T := by
    refine Submodule.toLinearPMap_graph_eq _ fun p hp h0 => ?_
    refine DFunLike.coe_injective (p.2.continuous.ext_on hT continuous_const fun x hx => ?_)
    have h1 : p.1 (T ⟨x, hx⟩) = p.2 x := hp ⟨x, hx⟩
    rw [← h1, h0]; rfl
  rw [this]; rfl

lemma mem_range_transpose {T : X →ₗ.[𝕜] Y} (hT : Dense (T.domain : Set X)) {x' : StrongDual 𝕜 X} :
    x' ∈ (LinearMap.range (transpose T).toFun : Set (StrongDual 𝕜 X)) ↔
      ∃ y' : StrongDual 𝕜 Y, ∀ x : T.domain, y' (T x) = x' x := by
  simp only [← mem_graph_transpose hT, SetLike.mem_coe, LinearPMap.mem_range_iff]

lemma annihilator_ker_transpose {T : X →ₗ.[𝕜] Y} (hT : Dense (T.domain : Set X)) :
    {y | ∀ y' : (transpose T).domain, transpose T y' = 0 → (y' : StrongDual 𝕜 Y) y = 0} =
      {y | ∀ y' : StrongDual 𝕜 Y, (∀ x : T.domain, y' (T x) = 0) → y' y = 0} := by
  ext y
  refine ⟨fun h y' hy' => ?_, fun h y' hy' => h y' ?_⟩
  · have h1 : (y', (0 : StrongDual 𝕜 X)) ∈ (transpose T).graph :=
      (mem_graph_transpose hT).2 fun x => by simpa using hy' x
    obtain ⟨z, hz, hz0⟩ := (LinearPMap.mem_graph_iff _).1 h1
    have := h z hz0
    rwa [hz] at this
  · have h1 := (mem_graph_transpose hT).1 ((transpose T).mem_graph y')
    rw [hy'] at h1
    simpa using h1

/-- A continuous functional that vanishes on a closed subspace but not at a point outside. -/
lemma exists_dual_of_notMem {R : Submodule 𝕜 Y} (hR : IsClosed (R : Set Y)) {y : Y} (hy : y ∉ R) :
    ∃ y' : StrongDual 𝕜 Y, (∀ z ∈ R, y' z = 0) ∧ y' y ≠ 0 := by
  haveI := hR
  have hy' : ‖R.mkQL y‖ ≠ 0 := by
    rw [norm_ne_zero_iff]
    simpa using hy
  obtain ⟨g, -, hg⟩ := exists_dual_vector 𝕜 (R.mkQL y) hy'
  refine ⟨g.comp R.mkQL, fun z hz => ?_, ?_⟩
  · have : R.mkQL z = 0 := by simpa using hz
    simp [this]
  · rw [ContinuousLinearMap.comp_apply, hg]
    exact_mod_cast hy'

/-- Q631561, **Closed range theorem**: let `X`, `Y` be Banach spaces over `ℝ` or `ℂ` and `T` a closed
operator from a dense subspace of `X` to `Y` (for example a bounded operator on `X`), with transpose
`T' : Y' → X'`. The following are equivalent: the range of `T` is closed; the range of `T'` is closed;
the range of `T` is the annihilator of the kernel of `T'`; the range of `T'` is the annihilator of the
kernel of `T`. -/
theorem closed_range [CompleteSpace X] [CompleteSpace Y] (T : X →ₗ.[𝕜] Y) (hTc : T.IsClosed)
    (hTd : Dense (T.domain : Set X)) :
    [IsClosed (LinearMap.range T.toFun : Set Y),
      IsClosed (LinearMap.range (transpose T).toFun : Set (StrongDual 𝕜 X)),
      (LinearMap.range T.toFun : Set Y) =
        {y | ∀ y' : (transpose T).domain, transpose T y' = 0 → (y' : StrongDual 𝕜 Y) y = 0},
      (LinearMap.range (transpose T).toFun : Set (StrongDual 𝕜 X)) =
        {x' | ∀ x : T.domain, T x = 0 → x' x = 0}].TFAE := by
  rw [annihilator_ker_transpose hTd]
  -- the graph of `T` as a Banach space, with its two projections
  let P : Submodule 𝕜 (X × Y) := T.graph
  haveI : CompleteSpace P := (show IsClosed (P : Set (X × Y)) from hTc).completeSpace_coe
  let p : P →L[𝕜] X := (ContinuousLinearMap.fst 𝕜 X Y).comp P.subtypeL
  let q : P →L[𝕜] Y := (ContinuousLinearMap.snd 𝕜 X Y).comp P.subtypeL
  let R : Submodule 𝕜 Y := LinearMap.range T.toFun
  let e : T.domain → P := fun x => ⟨(x, T x), T.mem_graph x⟩
  have he : ∀ g : P, ∃ x, e x = g := fun g => by
    obtain ⟨x, hx1, hx2⟩ := (LinearPMap.mem_graph_iff _).1 g.2
    exact ⟨x, Subtype.ext (Prod.ext hx1 hx2)⟩
  have hqR : ∀ g, q g ∈ R := fun g => by
    obtain ⟨x, rfl⟩ := he g
    exact ⟨x, rfl⟩
  tfae_have 1 → 4 := by
    intro hcl
    haveI : CompleteSpace R := (show IsClosed (R : Set Y) from hcl).completeSpace_coe
    ext x'
    rw [mem_range_transpose hTd]
    constructor
    · rintro ⟨y', hy'⟩ x hx
      rw [← hy', hx, map_zero]
    · intro hx'
      let qR : P →L[𝕜] R := q.codRestrict R hqR
      have hsurj : Function.Surjective qR := by
        rintro ⟨_, x, rfl⟩
        exact ⟨e x, rfl⟩
      -- `x'` factors through `T`
      obtain ⟨m, hm⟩ : ∃ m : R →ₗ[𝕜] 𝕜, ∀ g, m (qR g) = x' (p g) := by
        have h1 : (x'.comp p).toLinearMap ∈ LinearMap.range qR.toLinearMap.dualMap := by
          rw [LinearMap.range_dualMap_eq_dualAnnihilator_ker_of_surjective _ hsurj,
            Submodule.mem_dualAnnihilator]
          intro g hg
          obtain ⟨x, rfl⟩ := he g
          exact hx' x (congrArg Subtype.val (LinearMap.mem_ker.1 hg))
        obtain ⟨m, hm⟩ := h1
        exact ⟨m, fun g => LinearMap.congr_fun hm g⟩
      have hmc : Continuous m := by
        rw [(qR.isQuotientMap hsurj).continuous_iff]
        exact (x'.comp p).continuous.congr fun g => (hm g).symm
      obtain ⟨y', hy', -⟩ := exists_extension_norm_eq (𝕜 := 𝕜) R ⟨m, hmc⟩
      exact ⟨y', fun x => (hy' ⟨T x, x, rfl⟩).trans (hm (e x))⟩
  tfae_have 4 → 2 := by
    intro h
    rw [h]
    simp only [setOf_forall]
    exact isClosed_iInter fun x => isClosed_iInter fun _ =>
      isClosed_eq (ContinuousLinearMap.apply 𝕜 𝕜 (x : X)).continuous continuous_const
  tfae_have 2 → 1 := by
    intro hcl
    let Z : Submodule 𝕜 Y := R.topologicalClosure
    haveI : CompleteSpace Z := R.isClosed_topologicalClosure.completeSpace_coe
    have hRZ : R ≤ Z := R.le_topologicalClosure
    let qZ : P →L[𝕜] Z := q.codRestrict Z fun g => hRZ (hqR g)
    have hdense : DenseRange qZ := by
      refine Subtype.dense_iff.2 fun z hz => closure_mono ?_ hz
      rintro _ ⟨x, rfl⟩
      exact ⟨qZ (e x), ⟨e x, rfl⟩, rfl⟩
    have hclZ : IsClosed (range fun z' : StrongDual 𝕜 Z => z'.comp qZ) := by
      refine isClosed_of_closure_subset fun g' hg' => ?_
      obtain ⟨f, hf, -⟩ := exists_extension_norm_eq (𝕜 := 𝕜) P g'
      let a : StrongDual 𝕜 X := f.comp (ContinuousLinearMap.inl 𝕜 X Y)
      let b : StrongDual 𝕜 Y := f.comp (ContinuousLinearMap.inr 𝕜 X Y)
      have hab : ∀ x y, f (x, y) = a x + b y := fun x y => by
        change f (x, y) = f (x, 0) + f (0, y)
        rw [← map_add]; simp
      have ha : a ∈ (LinearMap.range (transpose T).toFun : Set (StrongDual 𝕜 X)) := by
        rw [← hcl.closure_eq, Metric.mem_closure_iff]
        intro ε hε
        obtain ⟨_, ⟨z', rfl⟩, hz'⟩ := (Metric.mem_closure_iff (α := StrongDual 𝕜 P)).1 hg' ε hε
        obtain ⟨y', hy', -⟩ := exists_extension_norm_eq (𝕜 := 𝕜) Z z'
        obtain ⟨d, hd, hdn⟩ := exists_extension_norm_eq (𝕜 := 𝕜) P (g' - z'.comp qZ)
        let a' : StrongDual 𝕜 X := d.comp (ContinuousLinearMap.inl 𝕜 X Y)
        let b' : StrongDual 𝕜 Y := d.comp (ContinuousLinearMap.inr 𝕜 X Y)
        have hab' : ∀ x y, d (x, y) = a' x + b' y := fun x y => by
          change d (x, y) = d (x, 0) + d (0, y)
          rw [← map_add]; simp
        refine ⟨a - a', (mem_range_transpose hTd).2 ⟨y' + b' - b, fun x => ?_⟩, ?_⟩
        · have h1 : f (x, T x) = g' (e x) := hf (e x)
          have h2 : d (x, T x) = g' (e x) - z' (qZ (e x)) := hd (e x)
          have h3 : y' (T x) = z' (qZ (e x)) := hy' (qZ (e x))
          rw [hab] at h1
          rw [hab'] at h2
          change y' (T x) + b' (T x) - b (T x) = a x - a' x
          linear_combination h3 - h1 + h2
        · have hz' : ‖g' - z'.comp qZ‖ < ε :=
            (dist_eq_norm (E := StrongDual 𝕜 P) g' (z'.comp qZ)).symm.trans_lt hz'
          rw [dist_eq_norm, sub_sub_cancel]
          refine lt_of_le_of_lt ?_ (hdn.trans_lt hz')
          refine ContinuousLinearMap.opNorm_le_bound _ (norm_nonneg _) fun x => ?_
          refine (d.le_opNorm _).trans_eq ?_
          simp
      obtain ⟨y', hy'⟩ := (mem_range_transpose hTd).1 ha
      refine ⟨(y' + b).comp Z.subtypeL, ?_⟩
      ext g
      obtain ⟨x, rfl⟩ := he g
      have h1 : f (x, T x) = g' (e x) := hf (e x)
      rw [hab, ← hy'] at h1
      exact h1
    have hsurj := surjective_of_isClosed qZ hdense hclZ
    have hZR : (R : Set Y) = Z := by
      refine Subset.antisymm hRZ fun z hz => ?_
      obtain ⟨g, hg⟩ := hsurj ⟨z, hz⟩
      have : q g = z := congrArg Subtype.val hg
      exact this ▸ hqR g
    change IsClosed (R : Set Y)
    rw [hZR]
    exact R.isClosed_topologicalClosure
  tfae_have 1 → 3 := by
    intro hcl
    refine Subset.antisymm ?_ fun y hy => ?_
    · rintro _ ⟨x, rfl⟩ y' hy'
      exact hy' x
    · by_contra hno
      obtain ⟨y', h1, h2⟩ := exists_dual_of_notMem (R := R) hcl hno
      exact h2 (hy y' fun x => h1 _ ⟨x, rfl⟩)
  tfae_have 3 → 1 := by
    intro h
    rw [h]
    simp only [setOf_forall]
    exact isClosed_iInter fun y' => isClosed_iInter fun _ =>
      isClosed_eq y'.continuous continuous_const
  tfae_finish

end Thousand.ClosedRange
