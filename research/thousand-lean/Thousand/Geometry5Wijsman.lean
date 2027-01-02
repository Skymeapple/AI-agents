import Mathlib.Topology.MetricSpace.Polish
import Mathlib.Topology.GDelta.MetrizableSpace
import Mathlib.Topology.MetricSpace.HausdorffDistance
import Mathlib.Topology.Sets.Closeds
import Mathlib.Tactic

/-! # Beer's theorem on the Wijsman topology -/

namespace Thousand.Wijsman

open Metric TopologicalSpace

/-- The nonempty closed subsets of `X`. -/
def Cl (X : Type*) [TopologicalSpace X] := {A : Set X // IsClosed A ∧ A.Nonempty}

/-- The Wijsman topology: the coarsest topology for which the functions `A ↦ dist (x, A)` are continuous, for all points `x`. So `A n → A` if and only if `dist (x, A n) → dist (x, A)` for all `x`. -/
noncomputable instance instCl (X : Type*) [MetricSpace X] : TopologicalSpace (Cl X) := TopologicalSpace.induced (fun A (x : X) => infDist x A.1) inferInstance

/-- Convergence in the topology is Wijsman convergence. -/
theorem tendsto_iff {X : Type*} [MetricSpace X] {A : ℕ → Cl X} {B : Cl X} :
    Filter.Tendsto A Filter.atTop (nhds B) ↔ ∀ x, Filter.Tendsto (fun n => infDist x (A n).1) Filter.atTop (nhds (infDist x B.1)) := by
  rw [nhds_induced, Filter.tendsto_comap_iff, tendsto_pi_nhds]; rfl

variable {X : Type*} [MetricSpace X]

/-- In a complete space, a nonnegative function with Lipschitz constant 1 is the distance to a closed set, if near every `x` there are points at a distance of about `f x` with small values. -/
theorem eq_infDist [CompleteSpace X] {f : X → ℝ} (h0 : ∀ x, 0 ≤ f x) (h1 : ∀ x y, f x ≤ f y + dist x y)
    (h2 : ∀ x, ∀ ε > 0, ∃ y, dist x y < f x + ε ∧ f y < ε) [Nonempty X] :
    IsClosed (f ⁻¹' {0}) ∧ (f ⁻¹' {0}).Nonempty ∧ ∀ x, infDist x (f ⁻¹' {0}) = f x := by
  have hlip : LipschitzWith 1 f := LipschitzWith.of_le_add fun x y => h1 x y
  have key : ∀ x, ∀ ε > 0, ∃ z, f z = 0 ∧ dist x z ≤ f x + ε := by
    intro x ε hε
    choose! g hg1 hg2 using h2
    let y : ℕ → X := fun n => Nat.rec (g x (ε / 8)) (fun n y => g y (ε / 8 / 2 ^ (n + 1))) n
    have hy0 : y 0 = g x (ε / 8) := rfl
    have hys : ∀ n, y (n + 1) = g (y n) (ε / 8 / 2 ^ (n + 1)) := fun n => rfl
    have hf : ∀ n, f (y n) < ε / 8 / 2 ^ n := by
      intro n
      cases n with
      | zero => rw [hy0, pow_zero, div_one]; exact hg2 _ _ (by positivity)
      | succ n => rw [hys]; exact hg2 _ _ (by positivity)
    have hd : ∀ n, dist (y n) (y (n + 1)) ≤ ε / 2 / 2 / 2 ^ n := by
      intro n
      have h3 := hg1 (y n) (ε / 8 / 2 ^ (n + 1)) (by positivity)
      rw [← hys] at h3
      have h4 : ε / 8 / 2 ^ (n + 1) ≤ ε / 8 / 2 ^ n := by gcongr <;> simp
      have h5 : ε / 2 / 2 / 2 ^ n = ε / 8 / 2 ^ n + ε / 8 / 2 ^ n := by ring
      linarith [hf n]
    obtain ⟨z, hz⟩ := cauchySeq_tendsto_of_complete (cauchySeq_of_le_geometric_two hd)
    refine ⟨z, ?_, ?_⟩
    · refine le_antisymm (le_of_tendsto_of_tendsto ((hlip.continuous.tendsto z).comp hz) ?_ (Filter.Eventually.of_forall fun n => (hf n).le)) (h0 z)
      have : Filter.Tendsto (fun n : ℕ => ε / 8 * (1 / 2) ^ n) Filter.atTop (nhds (ε / 8 * 0)) := (tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)).const_mul _
      rw [mul_zero] at this
      convert this using 2 with n; rw [one_div, inv_pow]; rfl
    · have h3 := dist_le_of_le_geometric_two_of_tendsto₀ hd hz
      have h4 := hg1 x (ε / 8) (by positivity)
      have := dist_triangle x (y 0) z
      rw [← hy0] at h4; linarith
  refine ⟨isClosed_singleton.preimage hlip.continuous, ?_, fun x => le_antisymm (le_of_forall_pos_le_add fun ε hε => ?_) ?_⟩
  · obtain ⟨z, hz, -⟩ := key (Classical.arbitrary X) 1 one_pos; exact ⟨z, hz⟩
  · obtain ⟨z, hz, h⟩ := key x ε hε; exact (infDist_le_dist_of_mem hz).trans h
  · obtain ⟨z, hz, -⟩ := key x 1 one_pos
    refine (le_infDist ⟨z, hz⟩).2 fun y hy => ?_
    have := h1 x y; rw [show f y = 0 from hy, zero_add] at this; exact this

/-- Continuity of the distance functions can be tested on a dense set. -/
theorem continuous_of_dense {Y : Type*} [TopologicalSpace Y] {g : Y → Set X} {D : Set X} (hDd : Dense D) (hc : ∀ d ∈ D, Continuous fun y => infDist d (g y)) (x : X) :
    Continuous fun y => infDist x (g y) := by
  refine continuous_iff_continuousAt.2 fun A => ?_
  rw [ContinuousAt, Metric.tendsto_nhds]
  intro ε hε
  obtain ⟨d, hd, hxd⟩ := hDd.exists_dist_lt x (show 0 < ε / 3 by positivity)
  filter_upwards [Metric.tendsto_nhds.1 ((hc d hd).tendsto A) (ε / 3) (by positivity)] with B hB
  have a := abs_le.1 ((Real.dist_eq _ _).symm.le.trans ((lipschitz_infDist_pt (g B)).dist_le_mul x d))
  have b := abs_le.1 ((Real.dist_eq _ _).symm.le.trans ((lipschitz_infDist_pt (g A)).dist_le_mul x d))
  rw [Real.dist_eq, abs_lt] at hB ⊢
  simp only [NNReal.coe_one, one_mul] at a b
  constructor <;> linarith [a.1, a.2, b.1, b.2, hB.1, hB.2]

/-- Q7999797, **Beer's theorem**: if `X` is a complete separable metric space, then the space of its nonempty closed subsets with the Wijsman topology is a Polish space (separable and completely metrizable). -/
theorem beer [CompleteSpace X] [SeparableSpace X] : PolishSpace (Cl X) := by
  classical
  rcases isEmpty_or_nonempty X with hX | hX
  · haveI : IsEmpty (Cl X) := ⟨fun A => hX.elim A.2.2.some⟩
    infer_instance
  obtain ⟨D, hDc, hDd⟩ := exists_countable_dense X
  haveI : Countable D := hDc.to_subtype
  let Φ : Cl X → (D → ℝ) := fun A x => infDist (x : X) A.1
  -- the limits of distance functions
  have ext : ∀ {f g : X → ℝ}, Continuous f → Continuous g → (∀ x : D, f x = g x) → f = g := fun hf hg h => hf.ext_on hDd hg fun x hx => h ⟨x, hx⟩
  have hc0 : ∀ x : X, Continuous fun A : Cl X => infDist x A.1 := fun x =>
    (continuous_apply x).comp (continuous_induced_dom (f := fun (A : Cl X) (x : X) => infDist x A.1))
  have hind : Topology.IsInducing Φ := by
    refine ⟨le_antisymm ?_ ?_⟩
    · rw [← continuous_iff_le_induced]
      exact continuous_pi fun x => hc0 x
    · refine continuous_iff_le_induced.1 ?_
      refine @continuous_pi (Cl X) X (fun _ => ℝ) (TopologicalSpace.induced Φ inferInstance) _ _ fun x => ?_
      exact @continuous_of_dense X _ (Cl X) (TopologicalSpace.induced Φ inferInstance) (fun A => A.1) D hDd
        (fun d hd => @Continuous.comp (Cl X) (D → ℝ) ℝ (TopologicalSpace.induced Φ inferInstance) _ _ _ _ (continuous_apply (⟨d, hd⟩ : D)) continuous_induced_dom) x
  have hinj : Function.Injective Φ := by
    intro A B h
    have h1 := ext (continuous_infDist_pt A.1) (continuous_infDist_pt B.1) fun x => congrFun h x
    refine Subtype.ext (Set.ext fun x => ?_)
    rw [A.2.1.mem_iff_infDist_zero A.2.2, B.2.1.mem_iff_infDist_zero B.2.2, congrFun h1 x]
  -- the range is a countable intersection of open sets
  let L : Set (D → ℝ) := {f | (∀ x, 0 ≤ f x) ∧ ∀ x y, f x ≤ f y + dist (x : X) y}
  have hL : IsClosed L := by
    simp only [L, Set.setOf_and, Set.setOf_forall]
    exact (isClosed_iInter fun x => isClosed_le continuous_const (continuous_apply x)).inter
      (isClosed_iInter fun x => isClosed_iInter fun y => isClosed_le (continuous_apply x) ((continuous_apply y).add continuous_const))
  let G : Set (D → ℝ) := ⋂ (x : D) (n : ℕ), ⋃ y : D, {f | dist (x : X) y < f x + 1 / (n + 1)} ∩ {f | f y < 1 / (n + 1)}
  have hG : IsGδ G := by
    refine IsGδ.iInter fun x => IsGδ.iInter fun n => (isOpen_iUnion fun y => ?_).isGδ
    exact (isOpen_lt continuous_const ((continuous_apply x).add continuous_const)).inter (isOpen_lt (continuous_apply y) continuous_const)
  have hrange : Set.range Φ = L ∩ G := by
    ext f
    constructor
    · rintro ⟨A, rfl⟩
      refine ⟨⟨fun _ => infDist_nonneg, fun x y => infDist_le_infDist_add_dist⟩, ?_⟩
      refine Set.mem_iInter₂.2 fun x n => ?_
      have hn : (0 : ℝ) < 1 / (n + 1) := by positivity
      obtain ⟨a, ha, hxa⟩ := (infDist_lt_iff A.2.2).1 (show infDist (x : X) A.1 < infDist (x : X) A.1 + 1 / (n + 1) / 2 by linarith)
      obtain ⟨d, hd, had⟩ := hDd.exists_dist_lt a (show (0 : ℝ) < 1 / (n + 1) / 2 by positivity)
      refine Set.mem_iUnion.2 ⟨⟨d, hd⟩, ?_, ?_⟩
      · change dist (x : X) d < infDist (x : X) A.1 + 1 / (n + 1)
        linarith [dist_triangle (x : X) a d]
      · change infDist d A.1 < 1 / (n + 1)
        have := infDist_le_dist_of_mem (x := d) ha; rw [dist_comm] at this; linarith
    · rintro ⟨⟨f0, f1⟩, f2⟩
      -- extend `f` to `X`
      have hlip : LipschitzWith 1 f := LipschitzWith.of_le_add fun x y => f1 x y
      have hdi : IsDenseInducing ((↑) : D → X) := ⟨Topology.IsInducing.subtypeVal, hDd.denseRange_val⟩
      have hun : UniformContinuous (isUniformInducing_val D |>.isDenseInducing hDd.denseRange_val |>.extend f) :=
        uniformContinuous_uniformly_extend (isUniformInducing_val D) hDd.denseRange_val hlip.uniformContinuous
      set F : X → ℝ := ((isUniformInducing_val D).isDenseInducing hDd.denseRange_val).extend f with hF
      have hFd : ∀ x : D, F x = f x := fun x => IsDenseInducing.extend_eq _ hlip.continuous x
      have hFc : Continuous F := hun.continuous
      have F0 : ∀ x, 0 ≤ F x := fun x => hDd.induction (P := fun x => 0 ≤ F x) (fun x hx => by rw [hFd ⟨x, hx⟩]; exact f0 _) (isClosed_le continuous_const hFc) x
      have F1 : ∀ x y, F x ≤ F y + dist x y := by
        intro x y
        refine hDd.induction (P := fun x => F x ≤ F y + dist x y) (fun x hx => ?_) (isClosed_le hFc (by fun_prop)) x
        refine hDd.induction (P := fun y => F x ≤ F y + dist x y) (fun y hy => ?_) (isClosed_le (by fun_prop) (by fun_prop)) y
        rw [hFd ⟨x, hx⟩, hFd ⟨y, hy⟩]; exact f1 _ _
      obtain ⟨c1, c2, c3⟩ := eq_infDist F0 F1 fun x ε hε => by
        obtain ⟨n, hn⟩ := exists_nat_one_div_lt (show 0 < ε / 3 by positivity)
        obtain ⟨d, hd, hxd⟩ := hDd.exists_dist_lt x (show 0 < ε / 3 by positivity)
        obtain ⟨y, hy1, hy2⟩ := Set.mem_iUnion.1 (Set.mem_iInter₂.1 f2 ⟨d, hd⟩ n)
        simp only [Set.mem_setOf_eq] at hy1 hy2
        refine ⟨y, ?_, by rw [hFd]; linarith⟩
        have := F1 d x
        rw [hFd ⟨d, hd⟩, dist_comm] at this
        linarith [dist_triangle x d y]
      exact ⟨⟨F ⁻¹' {0}, c1, c2⟩, funext fun x => by change infDist (x : X) (F ⁻¹' {0}) = f x; rw [c3, hFd]⟩
  letI := TopologicalSpace.metrizableSpaceMetric (D → ℝ)
  have hGδ : IsGδ (Set.range Φ) := by rw [hrange]; exact (hL.isGδ).inter hG
  haveI : PolishSpace (Set.range Φ) := hGδ.polishSpace
  have hemb : Topology.IsEmbedding Φ := ⟨hind, hinj⟩
  exact hemb.toHomeomorph.isClosedEmbedding.polishSpace

end Thousand.Wijsman
