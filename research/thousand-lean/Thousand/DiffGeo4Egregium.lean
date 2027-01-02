import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.FDeriv.Symmetric
import Mathlib.Analysis.InnerProductSpace.Calculus
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Dual

/-! # Gauss's Theorema Egregium -/

set_option autoImplicit false

open Set Filter Topology Module
open scoped InnerProductSpace

namespace Thousand.Egregium

/-- Euclidean space `ℝ³`. -/
abbrev Space := EuclideanSpace ℝ (Fin 3)

section
variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]

/-- The partial derivative with respect to the first parameter `u`. -/
noncomputable def du (f : ℝ × ℝ → V) (p : ℝ × ℝ) : V := fderiv ℝ f p (1, 0)

/-- The partial derivative with respect to the second parameter `v`. -/
noncomputable def dv (f : ℝ × ℝ → V) (p : ℝ × ℝ) : V := fderiv ℝ f p (0, 1)

end

/-- The coefficients `E = ⟪X_u, X_u⟫`, `F = ⟪X_u, X_v⟫`, `G = ⟪X_v, X_v⟫` of the first fundamental form (the metric) of the surface patch `X`. -/
noncomputable def coeffE (X : ℝ × ℝ → Space) (p : ℝ × ℝ) : ℝ := ⟪du X p, du X p⟫_ℝ
@[inherit_doc coeffE] noncomputable def coeffF (X : ℝ × ℝ → Space) (p : ℝ × ℝ) : ℝ := ⟪du X p, dv X p⟫_ℝ
@[inherit_doc coeffE] noncomputable def coeffG (X : ℝ × ℝ → Space) (p : ℝ × ℝ) : ℝ := ⟪dv X p, dv X p⟫_ℝ

/-- `X` is a regular surface patch of class `C³` on the open set `U`: the vectors `X_u`, `X_v` are linearly independent. -/
structure IsPatch (X : ℝ × ℝ → Space) (U : Set (ℝ × ℝ)) : Prop where
  isOpen : IsOpen U
  smooth : ContDiffOn ℝ 3 X U
  regular : ∀ p ∈ U, LinearIndependent ℝ ![du X p, dv X p]

/-- `n` is a unit normal vector of the patch `X` at the parameter `p`. -/
structure IsUnitNormal (X : ℝ × ℝ → Space) (p : ℝ × ℝ) (n : Space) : Prop where
  norm_eq : ‖n‖ = 1
  orth_u : ⟪du X p, n⟫_ℝ = 0
  orth_v : ⟪dv X p, n⟫_ℝ = 0

/-- `k` is the Gaussian curvature of the patch `X` at `p`: the quotient `(L N - M²) / (E G - F²)` of the determinants of the second and the first
fundamental form, where `L = ⟪X_uu, n⟫`, `M = ⟪X_uv, n⟫`, `N = ⟪X_vv, n⟫` for a unit normal `n`. -/
def IsGaussCurvature (X : ℝ × ℝ → Space) (p : ℝ × ℝ) (k : ℝ) : Prop :=
  ∃ n, IsUnitNormal X p n ∧
    k = (⟪du (du X) p, n⟫_ℝ * ⟪dv (dv X) p, n⟫_ℝ - ⟪dv (du X) p, n⟫_ℝ ^ 2) / (coeffE X p * coeffG X p - coeffF X p ^ 2)

/-- The expression of Brioschi: a function of `E`, `F`, `G` and their first and second partial derivatives. -/
noncomputable def brioschi (E F G : ℝ × ℝ → ℝ) (p : ℝ × ℝ) : ℝ :=
  ((du (dv F) p - dv (dv E) p / 2 - du (du G) p / 2) * (E p * G p - F p ^ 2) -
    (du E p / 2 * (dv F p - du G p / 2) * G p -
        (du E p / 2 * (dv G p / 2) + (du F p - dv E p / 2) * (dv F p - du G p / 2)) * F p +
      (du F p - dv E p / 2) * (dv G p / 2) * E p) +
    ((dv E p / 2) ^ 2 * G p - 2 * (dv E p / 2) * (du G p / 2) * F p + (du G p / 2) ^ 2 * E p)) /
    (E p * G p - F p ^ 2) ^ 2

section calculus
variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] {U : Set (ℝ × ℝ)} {p : ℝ × ℝ}

theorem contDiffOn_partial {f : ℝ × ℝ → V} (hU : IsOpen U) {m n : WithTop ℕ∞} (hf : ContDiffOn ℝ n f U) (hmn : m + 1 ≤ n) (w : ℝ × ℝ) :
    ContDiffOn ℝ m (fun p => fderiv ℝ f p w) U := (hf.fderiv_of_isOpen hU hmn).clm_apply contDiffOn_const

theorem partial_congr {f g : ℝ × ℝ → V} (hU : IsOpen U) (h : EqOn f g U) (hp : p ∈ U) : fderiv ℝ f p = fderiv ℝ g p :=
  Filter.EventuallyEq.fderiv_eq (by filter_upwards [hU.mem_nhds hp] with q hq using h hq)

theorem dv_du {f : ℝ × ℝ → V} (hU : IsOpen U) (hf : ContDiffOn ℝ 2 f U) (hp : p ∈ U) : dv (du f) p = du (dv f) p := by
  have h1 := hf.contDiffAt (hU.mem_nhds hp)
  have h2 : DifferentiableAt ℝ (fderiv ℝ f) p := (h1.fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero
  have hw : ∀ w v, fderiv ℝ (fun q => fderiv ℝ f q w) p v = fderiv ℝ (fderiv ℝ f) p v w := fun w v => by
    have := (h2.hasFDerivAt.clm_apply (hasFDerivAt_const w p)).fderiv
    rw [this]; simp
  have h3 := (h1.isSymmSndFDerivAt (by simp)).eq (1, 0) (0, 1)
  exact (hw _ _).trans (h3.symm.trans (hw _ _).symm)

theorem partial_inner {f g : ℝ × ℝ → Space} (hU : IsOpen U) (hf : ContDiffOn ℝ 1 f U) (hg : ContDiffOn ℝ 1 g U) (hp : p ∈ U) (w : ℝ × ℝ) :
    fderiv ℝ (fun q => ⟪f q, g q⟫_ℝ) p w = ⟪f p, fderiv ℝ g p w⟫_ℝ + ⟪fderiv ℝ f p w, g p⟫_ℝ :=
  fderiv_inner_apply ℝ ((hf.contDiffAt (hU.mem_nhds hp)).differentiableAt one_ne_zero)
    ((hg.contDiffAt (hU.mem_nhds hp)).differentiableAt one_ne_zero) w

theorem partial_add {f g : ℝ × ℝ → ℝ} (hU : IsOpen U) (hf : ContDiffOn ℝ 1 f U) (hg : ContDiffOn ℝ 1 g U) (hp : p ∈ U) (w : ℝ × ℝ) :
    fderiv ℝ (fun q => f q + g q) p w = fderiv ℝ f p w + fderiv ℝ g p w := by
  rw [((((hf.contDiffAt (hU.mem_nhds hp)).differentiableAt one_ne_zero).hasFDerivAt).fun_add
    (((hg.contDiffAt (hU.mem_nhds hp)).differentiableAt one_ne_zero).hasFDerivAt)).fderiv]; rfl

end calculus

/-- The discriminant `E G - F²` is not zero for independent vectors. -/
theorem gram_ne_zero {a b : Space} (h : LinearIndependent ℝ ![a, b]) : ⟪a, a⟫_ℝ * ⟪b, b⟫_ℝ - ⟪a, b⟫_ℝ ^ 2 ≠ 0 := by
  intro h0
  have hz : ⟪b, b⟫_ℝ • a + (-⟪a, b⟫_ℝ) • b = 0 := by
    rw [← inner_self_eq_zero (𝕜 := ℝ)]
    simp only [inner_add_left, inner_add_right, inner_smul_left, inner_smul_right, real_inner_comm a b]
    simp only [conj_trivial]
    linear_combination ⟪b, b⟫_ℝ * h0
  have h1 := LinearIndependent.pair_iff.1 h _ _ hz
  exact h.ne_zero 1 (by simpa using inner_self_eq_zero.1 h1.1)

/-- The product of two vectors of `ℝ³` in terms of their products with two independent vectors `a`, `b` and a unit normal `n`. -/
theorem inner_decomp {a b n : Space} (h : LinearIndependent ℝ ![a, b]) (hn : ‖n‖ = 1) (ha : ⟪a, n⟫_ℝ = 0) (hb : ⟪b, n⟫_ℝ = 0) (p q : Space) :
    (⟪p, q⟫_ℝ - ⟪p, n⟫_ℝ * ⟪q, n⟫_ℝ) * (⟪a, a⟫_ℝ * ⟪b, b⟫_ℝ - ⟪a, b⟫_ℝ ^ 2) =
      ⟪p, a⟫_ℝ * ⟪q, a⟫_ℝ * ⟪b, b⟫_ℝ - (⟪p, a⟫_ℝ * ⟪q, b⟫_ℝ + ⟪p, b⟫_ℝ * ⟪q, a⟫_ℝ) * ⟪a, b⟫_ℝ + ⟪p, b⟫_ℝ * ⟪q, b⟫_ℝ * ⟪a, a⟫_ℝ := by
  have hD := gram_ne_zero h
  have hnn : ⟪n, n⟫_ℝ = 1 := by rw [real_inner_self_eq_norm_sq, hn, one_pow]
  have hna : ⟪n, a⟫_ℝ = 0 := by rw [real_inner_comm]; exact ha
  have hnb : ⟪n, b⟫_ℝ = 0 := by rw [real_inner_comm]; exact hb
  have hba : ⟪b, a⟫_ℝ = ⟪a, b⟫_ℝ := real_inner_comm _ _
  have hli : LinearIndependent ℝ ![a, b, n] := by
    rw [Fintype.linearIndependent_iff]
    intro g hg
    replace hg : g 0 • a + g 1 • b + g 2 • n = 0 := by simpa [Fin.sum_univ_three] using hg
    have e1 := congrArg (fun z => ⟪z, n⟫_ℝ) hg
    have e2 := congrArg (fun z => ⟪z, a⟫_ℝ) hg
    have e3 := congrArg (fun z => ⟪z, b⟫_ℝ) hg
    simp only [inner_add_left, real_inner_smul_left, ha, hb, hnn, hna, hnb, inner_zero_left, hba] at e1 e2 e3
    have g2 : g 2 = 0 := by linarith
    have g0 : g 0 = 0 := by
      have : g 0 * (⟪a, a⟫_ℝ * ⟪b, b⟫_ℝ - ⟪a, b⟫_ℝ ^ 2) = 0 := by linear_combination ⟪b, b⟫_ℝ * e2 - ⟪a, b⟫_ℝ * e3
      exact (mul_eq_zero.1 this).resolve_right hD
    have g1 : g 1 = 0 := by
      have : g 1 * (⟪a, a⟫_ℝ * ⟪b, b⟫_ℝ - ⟪a, b⟫_ℝ ^ 2) = 0 := by linear_combination ⟪a, a⟫_ℝ * e3 - ⟪a, b⟫_ℝ * e2
      exact (mul_eq_zero.1 this).resolve_right hD
    intro i; fin_cases i
    · exact g0
    · exact g1
    · exact g2
  let B := basisOfLinearIndependentOfCardEqFinrank hli (by simp)
  have hB : ∀ i, B i = ![a, b, n] i := fun i => by simp [B]
  set w : Space := (⟪a, a⟫_ℝ * ⟪b, b⟫_ℝ - ⟪a, b⟫_ℝ ^ 2) • (p - ⟪p, n⟫_ℝ • n) - (⟪p, a⟫_ℝ * ⟪b, b⟫_ℝ - ⟪p, b⟫_ℝ * ⟪a, b⟫_ℝ) • a -
    (⟪p, b⟫_ℝ * ⟪a, a⟫_ℝ - ⟪p, a⟫_ℝ * ⟪a, b⟫_ℝ) • b with hw
  have hw0 : w = 0 := by
    refine InnerProductSpace.ext_inner_left_basis (𝕜 := ℝ) B fun i => ?_
    rw [hB, inner_zero_right, real_inner_comm]
    fin_cases i <;> simp [hw, inner_sub_left, real_inner_smul_left, hna, hnb, hn, ha, hb, hba] <;> ring
  have h2 : ⟪w, q⟫_ℝ = 0 := by rw [hw0, inner_zero_left]
  simp only [hw, inner_sub_left, real_inner_smul_left] at h2
  rw [real_inner_comm q n, real_inner_comm q a, real_inner_comm q b] at h2
  linear_combination h2

/-- **Brioschi's formula**: the Gaussian curvature is a function of the coefficients of the first fundamental form and their derivatives. -/
theorem eq_brioschi {X : ℝ × ℝ → Space} {U : Set (ℝ × ℝ)} (hX : IsPatch X U) {p : ℝ × ℝ} (hp : p ∈ U) {k : ℝ}
    (hk : IsGaussCurvature X p k) : k = brioschi (coeffE X) (coeffF X) (coeffG X) p := by
  obtain ⟨n, hn, rfl⟩ := hk
  have hU := hX.isOpen
  have hD : coeffE X p * coeffG X p - coeffF X p ^ 2 ≠ 0 := gram_ne_zero (hX.regular p hp)
  have a2 : ContDiffOn ℝ 2 (du X) U := contDiffOn_partial hU hX.smooth (by norm_num) _
  have b2 : ContDiffOn ℝ 2 (dv X) U := contDiffOn_partial hU hX.smooth (by norm_num) _
  have a1 := a2.of_le one_le_two
  have b1 := b2.of_le one_le_two
  have au : ContDiffOn ℝ 1 (du (du X)) U := contDiffOn_partial hU a2 (by norm_num) _
  have av : ContDiffOn ℝ 1 (dv (du X)) U := contDiffOn_partial hU a2 (by norm_num) _
  have bu : ContDiffOn ℝ 1 (du (dv X)) U := contDiffOn_partial hU b2 (by norm_num) _
  have bv : ContDiffOn ℝ 1 (dv (dv X)) U := contDiffOn_partial hU b2 (by norm_num) _
  have hsym : EqOn (dv (du X)) (du (dv X)) U := fun q hq => dv_du hU (hX.smooth.of_le (by norm_num)) hq
  -- first derivatives of the coefficients
  have Ev : EqOn (dv (coeffE X)) (fun q => ⟪du X q, dv (du X) q⟫_ℝ + ⟪dv (du X) q, du X q⟫_ℝ) U := fun q hq => partial_inner hU a1 a1 hq _
  have Eu : du (coeffE X) p = ⟪du X p, du (du X) p⟫_ℝ + ⟪du (du X) p, du X p⟫_ℝ := partial_inner hU a1 a1 hp _
  have Fv : EqOn (dv (coeffF X)) (fun q => ⟪du X q, dv (dv X) q⟫_ℝ + ⟪dv (du X) q, dv X q⟫_ℝ) U := fun q hq => partial_inner hU a1 b1 hq _
  have Fu : du (coeffF X) p = ⟪du X p, du (dv X) p⟫_ℝ + ⟪du (du X) p, dv X p⟫_ℝ := partial_inner hU a1 b1 hp _
  have Gu : EqOn (du (coeffG X)) (fun q => ⟪dv X q, du (dv X) q⟫_ℝ + ⟪du (dv X) q, dv X q⟫_ℝ) U := fun q hq => partial_inner hU b1 b1 hq _
  have Gv : dv (coeffG X) p = ⟪dv X p, dv (dv X) p⟫_ℝ + ⟪dv (dv X) p, dv X p⟫_ℝ := partial_inner hU b1 b1 hp _
  -- second derivatives
  have Evv : dv (dv (coeffE X)) p = (⟪du X p, dv (dv (du X)) p⟫_ℝ + ⟪dv (du X) p, dv (du X) p⟫_ℝ) +
      (⟪dv (du X) p, dv (du X) p⟫_ℝ + ⟪dv (dv (du X)) p, du X p⟫_ℝ) := by
    rw [dv, partial_congr hU Ev hp, partial_add hU (a1.inner ℝ av) (av.inner ℝ a1) hp, partial_inner hU a1 av hp, partial_inner hU av a1 hp]; rfl
  have Guu : du (du (coeffG X)) p = (⟪dv X p, du (du (dv X)) p⟫_ℝ + ⟪du (dv X) p, du (dv X) p⟫_ℝ) +
      (⟪du (dv X) p, du (dv X) p⟫_ℝ + ⟪du (du (dv X)) p, dv X p⟫_ℝ) := by
    rw [du, partial_congr hU Gu hp, partial_add hU (b1.inner ℝ bu) (bu.inner ℝ b1) hp, partial_inner hU b1 bu hp, partial_inner hU bu b1 hp]; rfl
  have Fvu : du (dv (coeffF X)) p = (⟪du X p, du (dv (dv X)) p⟫_ℝ + ⟪du (du X) p, dv (dv X) p⟫_ℝ) +
      (⟪dv (du X) p, du (dv X) p⟫_ℝ + ⟪du (dv (du X)) p, dv X p⟫_ℝ) := by
    rw [du, partial_congr hU Fv hp, partial_add hU (a1.inner ℝ bv) (av.inner ℝ b1) hp, partial_inner hU a1 bv hp, partial_inner hU av b1 hp]; rfl
  have s1 : dv (dv (du X)) p = du (dv (dv X)) p := by
    rw [dv, partial_congr hU hsym hp]; exact dv_du hU b2 hp
  have s2 : du (dv (du X)) p = du (du (dv X)) p := by rw [du, partial_congr hU hsym hp]; rfl
  have s0 : du (dv X) p = dv (du X) p := (hsym hp).symm
  have d1 := inner_decomp (hX.regular p hp) hn.norm_eq hn.orth_u hn.orth_v (du (du X) p) (dv (dv X) p)
  have d2 := inner_decomp (hX.regular p hp) hn.norm_eq hn.orth_u hn.orth_v (dv (du X) p) (dv (du X) p)
  rw [brioschi, Ev hp, Eu, Fv hp, Fu, Gu hp, Gv, Evv, Guu, Fvu, s1, s2, s0, div_eq_div_iff hD (pow_ne_zero 2 hD)]
  simp only [coeffE, coeffF, coeffG, s0] at hD ⊢
  simp only [real_inner_comm (du X p) (dv X p), real_inner_comm (du X p) (du (du X) p), real_inner_comm (du X p) (dv (du X) p), real_inner_comm (du X p) (dv (dv X) p),
    real_inner_comm (dv X p) (du (du X) p), real_inner_comm (dv X p) (dv (du X) p), real_inner_comm (dv X p) (dv (dv X) p),
    real_inner_comm (du X p) (du (dv (dv X)) p), real_inner_comm (dv X p) (du (du (dv X)) p)] at d1 d2 hD ⊢
  linear_combination (⟪du X p, du X p⟫_ℝ * ⟪dv X p, dv X p⟫_ℝ - ⟪du X p, dv X p⟫_ℝ ^ 2) * (d2 - d1)

/-- The Gaussian curvature of a regular patch exists at each point and is unique: it does not depend on the choice of the normal. -/
theorem existsUnique_gaussCurvature {X : ℝ × ℝ → Space} {U : Set (ℝ × ℝ)} (hX : IsPatch X U) {p : ℝ × ℝ} (hp : p ∈ U) :
    ∃! k, IsGaussCurvature X p k := by
  obtain ⟨n, hn⟩ : ∃ n, IsUnitNormal X p n := by
    set W : Submodule ℝ Space := Submodule.span ℝ {du X p, dv X p}
    have h1 : finrank ℝ W ≤ 2 := (finrank_span_le_card _).trans (by
      rw [Set.toFinset_insert, Set.toFinset_singleton]; exact Finset.card_le_two)
    have h2 : Wᗮ ≠ ⊥ := fun h => by
      have := W.finrank_add_finrank_orthogonal
      rw [h, finrank_bot] at this
      simp at this; omega
    obtain ⟨z, hz, hz0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot h2
    have h3 : ∀ w ∈ W, ⟪w, z⟫_ℝ = 0 := fun w hw => (Submodule.mem_orthogonal _ _).1 hz w hw
    refine ⟨‖z‖⁻¹ • z, norm_smul_inv_norm hz0, ?_, ?_⟩
    · rw [inner_smul_right, h3 _ (Submodule.subset_span (by simp)), mul_zero]
    · rw [inner_smul_right, h3 _ (Submodule.subset_span (by simp)), mul_zero]
  exact ⟨_, ⟨n, hn, rfl⟩, fun k hk => (eq_brioschi hX hp hk).trans (eq_brioschi hX hp ⟨n, hn, rfl⟩).symm⟩

/-- Q1048874, **Theorema Egregium** (Gauss): the Gaussian curvature is invariant under local isometries. Let `X` be a regular `C³` patch of a surface in `ℝ³`, and let
`Y = f ∘ X` be the image of this patch under a map `f` to another surface, again a regular `C³` patch. If `f` is an isometry, that is, if `X` and `Y`
have the same first fundamental form `E du² + 2 F du dv + G dv²`, then the surfaces have the same Gaussian curvature at corresponding points. -/
theorem egregium {X Y : ℝ × ℝ → Space} {U : Set (ℝ × ℝ)} (hX : IsPatch X U) (hY : IsPatch Y U)
    (hE : EqOn (coeffE X) (coeffE Y) U) (hF : EqOn (coeffF X) (coeffF Y) U) (hG : EqOn (coeffG X) (coeffG Y) U)
    {p : ℝ × ℝ} (hp : p ∈ U) {k l : ℝ} (hk : IsGaussCurvature X p k) (hl : IsGaussCurvature Y p l) : k = l := by
  have hU := hX.isOpen
  have h1 : ∀ {A B : ℝ × ℝ → ℝ}, EqOn A B U → EqOn (du A) (du B) U ∧ EqOn (dv A) (dv B) U := fun h =>
    ⟨fun q hq => by rw [du, du, partial_congr hU h hq], fun q hq => by rw [dv, dv, partial_congr hU h hq]⟩
  rw [eq_brioschi hX hp hk, eq_brioschi hY hp hl, brioschi, brioschi, hE hp, hF hp, hG hp, (h1 hE).1 hp, (h1 hE).2 hp, (h1 hF).1 hp, (h1 hF).2 hp,
    (h1 hG).1 hp, (h1 hG).2 hp, (h1 (h1 hE).2).2 hp, (h1 (h1 hF).2).1 hp, (h1 (h1 hG).1).1 hp]

end Thousand.Egregium
