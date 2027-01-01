import Mathlib

/-!
# Weak solutions of linear partial differential equations

Entry 129 of the undergraduate list.
-/

open MeasureTheory Filter Topology Set
open scoped ContDiff

set_option linter.unusedSectionVars false

namespace Undergrad.Weak

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- The iterated partial derivative `∂_{v₁} (∂_{v₂} (⋯ (∂_{vₙ} u)))` along a list of directions
`[v₁, …, vₙ]`. -/
noncomputable def D : List E → (E → ℝ) → E → ℝ
  | [], u => u
  | v :: l, u => fun x => fderiv ℝ (D l u) x v

/-- The value at `x` of the linear differential operator `P u = ∑ᵢ aᵢ ∂_{lᵢ} u`. -/
noncomputable def op {ι : Type*} [Fintype ι] (a : ι → E → ℝ) (l : ι → List E) (u : E → ℝ)
    (x : E) : ℝ := ∑ i, a i x * D (l i) u x

/-- The formal adjoint `P* φ = ∑ᵢ (-1)^{|lᵢ|} ∂_{lᵢ reversed} (aᵢ φ)` of `P`. -/
noncomputable def adj {ι : Type*} [Fintype ι] (a : ι → E → ℝ) (l : ι → List E) (φ : E → ℝ)
    (x : E) : ℝ := ∑ i, (-1) ^ (l i).length * D (l i).reverse (fun y => a i y * φ y) x

/-- Entry 129, **weak solution**: a locally integrable function `u` is a weak solution of the linear
partial differential equation `∑ᵢ aᵢ ∂_{lᵢ} u = f` on the open set `Ω` if
`∫ u P*φ = ∫ f φ` for every smooth `φ` with compact support in `Ω`, where `P*` is the formal
adjoint. This says that the equation holds in the sense of distributions. -/
def IsWeakSolution {ι : Type*} [Fintype ι] (a : ι → E → ℝ) (l : ι → List E) (Ω : Set E)
    (μ : Measure E) (u f : E → ℝ) : Prop :=
  LocallyIntegrableOn u Ω μ ∧ LocallyIntegrableOn f Ω μ ∧
    ∀ φ : E → ℝ, ContDiff ℝ ∞ φ → HasCompactSupport φ → tsupport φ ⊆ Ω →
      ∫ x, u x * adj a l φ x ∂μ = ∫ x, f x * φ x ∂μ

variable {Ω : Set E} {μ : Measure E} [μ.IsAddHaarMeasure]

lemma D_append (l₁ l₂ : List E) (u : E → ℝ) : D (l₁ ++ l₂) u = D l₁ (D l₂ u) := by
  induction l₁ with
  | nil => rfl
  | cons v l ih => simp only [List.cons_append, D, ih]

lemma contDiff_D {φ : E → ℝ} (hφ : ContDiff ℝ ∞ φ) (l : List E) : ContDiff ℝ ∞ (D l φ) := by
  induction l with
  | nil => exact hφ
  | cons v l ih => exact (ih.fderiv_right (m := ∞) (by simp)).clm_apply contDiff_const

lemma tsupport_D (φ : E → ℝ) (l : List E) : tsupport (D l φ) ⊆ tsupport φ := by
  induction l with
  | nil => exact subset_rfl
  | cons v l ih =>
    refine Subset.trans ?_ ((tsupport_fderiv_subset ℝ).trans ih)
    refine closure_mono fun x hx h => hx ?_
    simp only [D]
    rw [h]; rfl

lemma contDiffOn_D (hΩ : IsOpen Ω) {n : ℕ} (l : List E) {u : E → ℝ}
    (hu : ContDiffOn ℝ (n + l.length : ℕ) u Ω) : ContDiffOn ℝ n (D l u) Ω := by
  induction l generalizing n with
  | nil => exact hu.of_le (by simp)
  | cons v l ih =>
    have h := ih (n := n + 1) (by convert hu using 2; simp; ring)
    exact (h.fderiv_of_isOpen hΩ (m := n) (by simp)).clm_apply contDiffOn_const

/-- The product of a function continuous on `Ω` and a continuous function with compact support in
`Ω` is integrable. -/
lemma integrable_mul (hΩ : IsOpen Ω) {g ψ : E → ℝ} (hg : ContinuousOn g Ω) (hψ : Continuous ψ)
    (hc : HasCompactSupport ψ) (hs : tsupport ψ ⊆ Ω) : Integrable (fun x => g x * ψ x) μ := by
  have hcont : Continuous fun x => g x * ψ x := by
    refine continuous_iff_continuousAt.2 fun x => ?_
    by_cases hx : x ∈ tsupport ψ
    · exact (hg.continuousAt (hΩ.mem_nhds (hs hx))).mul hψ.continuousAt
    · have : (fun x => g x * ψ x) =ᶠ[𝓝 x] fun _ => 0 := by
        filter_upwards [notMem_tsupport_iff_eventuallyEq.1 hx] with y hy
        simp only [hy]; simp
      exact this.continuousAt
  exact hcont.integrable_of_hasCompactSupport hc.mul_left

/-- Iterated integration by parts on an open set. -/
lemma integral_mul_D (hΩ : IsOpen Ω) (l : List E) {u : E → ℝ}
    (hu : ContDiffOn ℝ l.length u Ω) {ψ : E → ℝ} (hψ : ContDiff ℝ ∞ ψ) (hc : HasCompactSupport ψ)
    (hs : tsupport ψ ⊆ Ω) :
    ∫ x, u x * ((-1) ^ l.length * D l.reverse ψ x) ∂μ = ∫ x, D l u x * ψ x ∂μ := by
  induction l generalizing ψ with
  | nil => simp [D]
  | cons v l ih =>
    have hu' : ContDiffOn ℝ l.length u Ω := hu.of_le (by simp)
    have h1 : ContDiffOn ℝ 1 (D l u) Ω := contDiffOn_D hΩ (n := 1) l (by
      convert hu using 2; simp; ring)
    have e : D (v :: l).reverse ψ = D l.reverse (D [v] ψ) := by
      rw [List.reverse_cons, D_append]
    have hψ' := contDiff_D hψ [v]
    have hs' := tsupport_D ψ [v]
    have hc' : HasCompactSupport (D [v] ψ) := hc.of_isClosed_subset (isClosed_tsupport _) hs'
    have h2 := ih hu' hψ' hc' (hs'.trans hs)
    have hd : ∀ x ∈ tsupport ψ, DifferentiableAt ℝ (D l u) x := fun x hx =>
      (h1.differentiableOn (by simp)).differentiableAt (hΩ.mem_nhds (hs hx))
    have h3 : ∫ x, D l u x * fderiv ℝ ψ x v ∂μ = -∫ x, fderiv ℝ (D l u) x v * ψ x ∂μ := by
      refine integral_mul_fderiv_eq_neg_fderiv_mul_of_integrable ?_ ?_ ?_ hd
        fun x _ => hψ.differentiable (by simp) x
      · refine integrable_mul hΩ ?_ hψ.continuous hc hs
        exact (h1.continuousOn_fderiv_of_isOpen hΩ (by simp)).clm_apply continuousOn_const
      · exact integrable_mul hΩ h1.continuousOn hψ'.continuous hc' (hs'.trans hs)
      · exact integrable_mul hΩ h1.continuousOn hψ.continuous hc hs
    calc ∫ x, u x * ((-1) ^ (v :: l).length * D (v :: l).reverse ψ x) ∂μ
        = -∫ x, u x * ((-1) ^ l.length * D l.reverse (D [v] ψ) x) ∂μ := by
          rw [← integral_neg, e]
          refine integral_congr_ae (ae_of_all _ fun x => ?_)
          simp only [List.length_cons, pow_succ]; ring
      _ = -∫ x, D l u x * fderiv ℝ ψ x v ∂μ := by rw [h2]; rfl
      _ = _ := by rw [h3, neg_neg]; rfl

/-- Green's identity: `∫ u P*φ = ∫ (P u) φ` for `u` of class `C^N` on `Ω` and `φ` a test
function. -/
lemma integral_mul_adj {ι : Type*} [Fintype ι] {a : ι → E → ℝ} {l : ι → List E}
    (ha : ∀ i, ContDiff ℝ ∞ (a i)) (hΩ : IsOpen Ω) {N : ℕ} (hN : ∀ i, (l i).length ≤ N)
    {u : E → ℝ} (hu : ContDiffOn ℝ N u Ω) {φ : E → ℝ} (hφ : ContDiff ℝ ∞ φ)
    (hc : HasCompactSupport φ) (hs : tsupport φ ⊆ Ω) :
    ∫ x, u x * adj a l φ x ∂μ = ∫ x, op a l u x * φ x ∂μ := by
  have hcφ : ∀ i, ContDiff ℝ ∞ fun y => a i y * φ y := fun i => (ha i).mul hφ
  have hsφ : ∀ i, tsupport (fun y => a i y * φ y) ⊆ tsupport φ := fun i =>
    tsupport_mul_subset_right
  have hccφ : ∀ i, HasCompactSupport fun y => a i y * φ y := fun i => hc.mul_left
  have hui : ∀ i, ContDiffOn ℝ (l i).length u Ω := fun i =>
    hu.of_le (by exact_mod_cast hN i)
  have hDc : ∀ i, ContinuousOn (D (l i) u) Ω := fun i =>
    (contDiffOn_D hΩ (n := 0) (l i) (by simpa using hui i)).continuousOn
  simp only [adj, op, Finset.mul_sum, Finset.sum_mul]
  rw [integral_finsetSum, integral_finsetSum]
  · refine Finset.sum_congr rfl fun i _ => ?_
    rw [integral_mul_D hΩ (l i) (hui i) (hcφ i) (hccφ i) ((hsφ i).trans hs)]
    refine integral_congr_ae (ae_of_all _ fun x => ?_)
    simp only; ring
  · intro i _
    have := integrable_mul (μ := μ) hΩ (hDc i) (hcφ i).continuous (hccφ i) ((hsφ i).trans hs)
    refine this.congr (ae_of_all _ fun x => ?_)
    simp only; ring
  · intro i _
    have h1 := tsupport_D (fun y => a i y * φ y) (l i).reverse
    have h2 : HasCompactSupport (D (l i).reverse fun y => a i y * φ y) :=
      (hccφ i).of_isClosed_subset (isClosed_tsupport _) h1
    have := (integrable_mul (μ := μ) hΩ hu.continuousOn (contDiff_D (hcφ i) _).continuous h2
      (h1.trans ((hsφ i).trans hs))).const_mul ((-1) ^ (l i).length)
    refine this.congr (ae_of_all _ fun x => ?_)
    simp only; ring

/-- Entry 129, **classical and weak solutions agree for regular functions**: let
`P u = ∑ᵢ aᵢ ∂_{lᵢ} u` be a linear differential operator of order at most `N` with smooth
coefficients, `u` of class `C^N` and `f` continuous on the open set `Ω`. Then `P u = f` at every
point of `Ω` if and only if `u` is a weak solution of `P u = f` on `Ω`. -/
theorem classical_iff_weak {ι : Type*} [Fintype ι] {a : ι → E → ℝ} {l : ι → List E}
    (ha : ∀ i, ContDiff ℝ ∞ (a i)) (hΩ : IsOpen Ω) {N : ℕ} (hN : ∀ i, (l i).length ≤ N)
    {u f : E → ℝ} (hu : ContDiffOn ℝ N u Ω) (hf : ContinuousOn f Ω) :
    (∀ x ∈ Ω, op a l u x = f x) ↔ IsWeakSolution a l Ω μ u f := by
  have hop : ContinuousOn (op a l u) Ω := by
    refine continuousOn_finsetSum _ fun i _ => (ha i).continuous.continuousOn.mul ?_
    exact (contDiffOn_D hΩ (n := 0) (l i)
      (by simpa using hu.of_le (by exact_mod_cast hN i))).continuousOn
  constructor
  · intro h
    refine ⟨hu.continuousOn.locallyIntegrableOn hΩ.measurableSet,
      hf.locallyIntegrableOn hΩ.measurableSet, fun φ hφ hc hs => ?_⟩
    rw [integral_mul_adj ha hΩ hN hu hφ hc hs]
    refine integral_congr_ae (ae_of_all _ fun x => ?_)
    by_cases hx : x ∈ Ω
    · simp only [h x hx]
    · have : φ x = 0 := image_eq_zero_of_notMem_tsupport fun h' => hx (hs h')
      simp only [this, mul_zero]
  · rintro ⟨_, _, h⟩
    have h0 : ∀ᵐ x ∂μ, x ∈ Ω → op a l u x - f x = 0 := by
      refine hΩ.ae_eq_zero_of_integral_contDiff_smul_eq_zero
        ((hop.sub hf).locallyIntegrableOn hΩ.measurableSet) fun φ hφ hc hs => ?_
      have h1 := h φ hφ hc hs
      rw [integral_mul_adj ha hΩ hN hu hφ hc hs] at h1
      have h2 := integral_sub (integrable_mul (μ := μ) hΩ hop hφ.continuous hc hs)
        (integrable_mul (μ := μ) hΩ hf hφ.continuous hc hs)
      rw [h1, sub_self] at h2
      rw [← h2]
      refine integral_congr_ae (ae_of_all _ fun x => ?_)
      simp only [smul_eq_mul]; ring
    have h1 : EqOn (op a l u) f Ω := by
      refine Measure.eqOn_open_of_ae_eq (μ := μ) ?_ hΩ hop hf
      rw [Filter.EventuallyEq, ae_restrict_iff' hΩ.measurableSet]
      filter_upwards [h0] with x hx hxΩ using sub_eq_zero.1 (hx hxΩ)
    exact h1

/-! ### A weak solution that is not classical: the transport equation -/

/-- The shear `(y, t) ↦ (y + ct, t)`. -/
def shear (c : ℝ) : ℝ × ℝ ≃ₜ ℝ × ℝ where
  toFun p := (p.1 + c * p.2, p.2)
  invFun p := (p.1 - c * p.2, p.2)
  left_inv p := by simp
  right_inv p := by simp
  continuous_toFun := by fun_prop
  continuous_invFun := by fun_prop

lemma measurePreserving_shear (c : ℝ) :
    MeasurePreserving (shear c) (volume : Measure (ℝ × ℝ)) volume := by
  have h1 : MeasurePreserving (fun p : ℝ × ℝ => (p.1, p.2 + c * p.1))
      (volume.prod volume) (volume.prod volume) :=
    (MeasurePreserving.id (volume : Measure ℝ)).skew_product (g := fun t y => y + c * t)
      (by fun_prop) (ae_of_all _ fun t => (measurePreserving_add_right volume (c * t)).map_eq)
  exact (Measure.measurePreserving_swap.comp h1).comp Measure.measurePreserving_swap

lemma locallyIntegrable_fst {g : ℝ → ℝ} (hg : LocallyIntegrable g) :
    LocallyIntegrable fun p : ℝ × ℝ => g p.1 := by
  rw [locallyIntegrable_iff]
  intro K hK
  have h1 := hg.integrableOn_isCompact (hK.image continuous_fst)
  have : IsFiniteMeasure ((volume : Measure ℝ).restrict (Prod.snd '' K)) :=
    ⟨by rw [Measure.restrict_apply_univ]; exact (hK.image continuous_snd).measure_lt_top⟩
  have h2 : Integrable (fun p : ℝ × ℝ => g p.1)
      ((volume.restrict (Prod.fst '' K)).prod (volume.restrict (Prod.snd '' K))) :=
    Integrable.comp_fst h1 _
  rw [Measure.prod_restrict] at h2
  exact IntegrableOn.mono_set h2 fun p hp => ⟨mem_image_of_mem _ hp, mem_image_of_mem _ hp⟩

/-- Entry 129, **example**: for every locally integrable `g : ℝ → ℝ`, with no regularity, the
function `u(x, t) = g(x - ct)` is a weak solution on `ℝ × ℝ` of the transport equation
`∂u/∂t + c ∂u/∂x = 0`. -/
theorem transport_weak (c : ℝ) {g : ℝ → ℝ} (hg : LocallyIntegrable g) :
    IsWeakSolution (E := ℝ × ℝ) ![fun _ => 1, fun _ => c] ![[(0, 1)], [(1, 0)]] univ volume
      (fun p => g (p.1 - c * p.2)) (fun _ => 0) := by
  set u : ℝ × ℝ → ℝ := fun p => g (p.1 - c * p.2) with hu
  have hS := measurePreserving_shear c
  have hSe := (shear c).measurableEmbedding
  have huS : ∀ p, u (shear c p) = g p.1 := fun p => by simp [hu, shear]
  have hloc := locallyIntegrable_fst hg
  refine ⟨?_, (locallyIntegrable_zero).locallyIntegrableOn _, fun φ hφ hc _ => ?_⟩
  · refine LocallyIntegrable.locallyIntegrableOn ?_ _
    rw [locallyIntegrable_iff]
    intro K hK
    rw [← hS.integrableOn_comp_preimage hSe]
    have h1 := hloc.integrableOn_isCompact ((shear c).isCompact_preimage.2 hK)
    exact h1.congr (ae_of_all _ fun p => (huS p).symm)
  have hd := hφ.differentiable (by simp)
  set Ψ := adj (E := ℝ × ℝ) ![fun _ => 1, fun _ => c] ![[(0, 1)], [(1, 0)]] φ with hΨ
  have hΨe : ∀ p, Ψ p = -(fderiv ℝ φ p (c, 1)) := fun p => by
    have e1 : ((c, 1) : ℝ × ℝ) = (0, 1) + c • (1, 0) := by ext <;> simp
    have e2 : fderiv ℝ (fun y => c * φ y) p = c • fderiv ℝ φ p := fderiv_const_mul (hd p) c
    rw [e1, map_add, map_smul]
    simp [hΨ, adj, D, e2]
    ring
  have hΨc : Continuous Ψ := by
    rw [funext hΨe]
    exact ((hφ.continuous_fderiv (by simp)).clm_apply continuous_const).neg
  have hΨs : HasCompactSupport Ψ := by
    rw [funext hΨe]
    exact (hc.fderiv ℝ).comp_left (g := fun L : ℝ × ℝ →L[ℝ] ℝ => -(L (c, 1))) (by simp)
  simp only [zero_mul, integral_zero]
  rw [← hS.integral_comp hSe]
  simp only [huS]
  have hi : Integrable fun p : ℝ × ℝ => g p.1 * Ψ (shear c p) :=
    hloc.integrable_smul_right_of_hasCompactSupport (hΨc.comp (shear c).continuous)
      (hΨs.comp_homeomorph (shear c))
  rw [Measure.volume_eq_prod, integral_prod _ hi]
  refine integral_eq_zero_of_ae (ae_of_all _ fun y => ?_)
  simp only [Pi.zero_apply]
  rw [integral_const_mul]
  have line : Topology.IsClosedEmbedding fun t : ℝ => shear c (y, t) := by
    refine (shear c).isClosedEmbedding.comp ?_
    exact ⟨⟨⟨by rw [← (isEmbedding_prodMkRight y).eq_induced]⟩, fun a b h => by simpa using h⟩,
      by
        have : range (fun t : ℝ => (y, t)) = {y} ×ˢ univ := by
          ext ⟨a, b⟩; simp [eq_comm]
        rw [this]; exact isClosed_singleton.prod isClosed_univ⟩
  have hder : ∀ t, HasDerivAt (fun t : ℝ => φ (shear c (y, t))) (-Ψ (shear c (y, t))) t := by
    intro t
    have h1 : HasDerivAt (fun t : ℝ => shear c (y, t)) (c, 1) t := by
      have h2 : HasDerivAt (fun t : ℝ => y + c * t) c t := by
        simpa using ((hasDerivAt_id t).const_mul c).const_add y
      exact h2.prodMk (hasDerivAt_id t)
    rw [hΨe, neg_neg]
    exact (hd _).hasFDerivAt.comp_hasDerivAt t h1
  have i1 : Integrable fun t : ℝ => φ (shear c (y, t)) :=
    (hφ.continuous.comp line.continuous).integrable_of_hasCompactSupport
      (hc.comp_isClosedEmbedding line)
  have i2 : Integrable fun t : ℝ => Ψ (shear c (y, t)) :=
    (hΨc.comp line.continuous).integrable_of_hasCompactSupport
      (hΨs.comp_isClosedEmbedding line)
  have h0 := integral_eq_zero_of_hasDerivAt_of_integrable hder i2.neg i1
  rw [integral_neg, neg_eq_zero] at h0
  rw [h0, mul_zero]

end Undergrad.Weak
