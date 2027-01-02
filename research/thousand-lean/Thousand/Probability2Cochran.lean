import Mathlib.Probability.Distributions.Gaussian.Multivariate
import Mathlib.Probability.Independence.CharacteristicFunction
import Mathlib.Probability.Independence.Integration
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.LinearAlgebra.Matrix.Rank

/-!
# Cochran's theorem

Let `U` be a vector of independent standard normal variables and `I = ∑ B_k` a decomposition of the identity
matrix into symmetric matrices. Then the ranks of the `B_k` add up to the dimension if and only if the quadratic
forms `Uᵀ B_k U` are independent, if and only if each of them has a chi-squared distribution with `rank B_k`
degrees of freedom.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Matrix WithLp
open scoped RealInnerProductSpace Real

namespace Thousand.Cochran

/-- The **chi-squared distribution** with `r` degrees of freedom: the law of the sum of the squares of `r`
independent standard normal variables. -/
noncomputable def chiSq (r : ℕ) : Measure ℝ :=
  (Measure.pi fun _ : Fin r => gaussianReal 0 1).map fun x => ∑ j, x j ^ 2

variable {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} [IsProbabilityMeasure P]
variable {ι κ : Type*} [Fintype ι] [Fintype κ] [DecidableEq ι] [DecidableEq κ]

/-! ### Gaussian vectors in an orthonormal basis -/

omit [IsProbabilityMeasure P] [DecidableEq ι] in
theorem law_sum_sq {r : ℕ} {Y : Fin r → Ω → ℝ} (hY : iIndepFun Y P)
    (hlaw : ∀ i, HasLaw (Y i) (gaussianReal 0 1) P) : P.map (fun ω => ∑ j, Y j ω ^ 2) = chiSq r := by
  have hm : ∀ i, AEMeasurable (Y i) P := fun i => (hlaw i).aemeasurable
  have h1 := hY.map_fun_eq_pi_map hm
  simp only [fun i => (hlaw i).map_eq] at h1
  have h2 : Measurable fun x : Fin r → ℝ => ∑ j, x j ^ 2 := by fun_prop
  rw [chiSq, ← h1, AEMeasurable.map_map_of_aemeasurable h2.aemeasurable (aemeasurable_pi_iff.2 hm)]
  rfl

omit [DecidableEq ι] in
theorem map_toLp {U : ι → Ω → ℝ} (hU : iIndepFun U P) (hlaw : ∀ i, HasLaw (U i) (gaussianReal 0 1) P) :
    P.map (fun ω => toLp 2 (fun i => U i ω)) = stdGaussian (EuclideanSpace ℝ ι) := by
  have hm : ∀ i, AEMeasurable (U i) P := fun i => (hlaw i).aemeasurable
  have h1 := hU.map_fun_eq_pi_map hm
  simp only [fun i => (hlaw i).map_eq] at h1
  rw [← map_pi_eq_stdGaussian, ← h1,
    AEMeasurable.map_map_of_aemeasurable (by fun_prop) (aemeasurable_pi_iff.2 hm)]
  rfl

/-- The coordinates of a standard Gaussian vector in an orthonormal basis are independent standard normal
variables. -/
theorem coords {σ : Type*} [Fintype σ] {X : Ω → EuclideanSpace ℝ ι} (hX : AEMeasurable X P)
    (hlaw : P.map X = stdGaussian (EuclideanSpace ℝ ι)) (b : OrthonormalBasis σ ℝ (EuclideanSpace ℝ ι)) :
    iIndepFun (fun s ω => ⟪b s, X ω⟫) P ∧ ∀ s, HasLaw (fun ω => ⟪b s, X ω⟫) (gaussianReal 0 1) P := by
  have hm : ∀ s, AEMeasurable (fun ω => ⟪b s, X ω⟫) P := fun s => by fun_prop
  have h1 : P.map (fun ω s => ⟪b s, X ω⟫) = Measure.pi fun _ : σ => gaussianReal 0 1 := by
    have e1 : P.map (fun ω s => ⟪b s, X ω⟫) = (P.map X).map fun x s => ⟪b s, x⟫ := by
      rw [AEMeasurable.map_map_of_aemeasurable (by fun_prop) hX]; rfl
    rw [e1, hlaw, stdGaussian_eq_map_pi_orthonormalBasis b, Measure.map_map (by fun_prop) (by fun_prop)]
    have : (fun (x : EuclideanSpace ℝ ι) s => ⟪b s, x⟫) ∘ (fun x : σ → ℝ => ∑ i, x i • b i) = id := by
      ext x s
      simp only [Function.comp_apply, id]
      rw [b.orthonormal.inner_right_fintype]
    rw [this, Measure.map_id]
  have h2 : ∀ s, HasLaw (fun ω => ⟪b s, X ω⟫) (gaussianReal 0 1) P := by
    intro s
    refine ⟨hm s, ?_⟩
    have : P.map (fun ω => ⟪b s, X ω⟫) = (P.map (fun ω s => ⟪b s, X ω⟫)).map fun x => x s := by
      have h3 : Measurable fun x : σ → ℝ => x s := by fun_prop
      rw [AEMeasurable.map_map_of_aemeasurable h3.aemeasurable (aemeasurable_pi_iff.2 hm)]; rfl
    rw [this, h1]
    exact (measurePreserving_eval (fun _ : σ => gaussianReal 0 1) s).map_eq
  refine ⟨(iIndepFun_iff_map_fun_eq_pi_map hm).2 ?_, h2⟩
  rw [h1]
  congr 1
  ext1 s
  exact (h2 s).map_eq.symm

/-- Sums of squares over disjoint blocks of independent variables are independent. -/
theorem indep_blocks {r : κ → ℕ} {Y : (Σ k, Fin (r k)) → Ω → ℝ} (hY : iIndepFun Y P)
    (hm : ∀ s, AEMeasurable (Y s) P) : iIndepFun (fun k ω => ∑ j, Y ⟨k, j⟩ ω ^ 2) P := by
  refine (iIndepFun_iff_charFun_pi fun k => by fun_prop).2 fun t => ?_
  have hone (k : κ) : charFun (P.map fun ω => ∑ j, Y ⟨k, j⟩ ω ^ 2) (t k) =
      ∏ j, ∫ ω, Complex.exp (t k * (Y ⟨k, j⟩ ω) ^ 2 * Complex.I) ∂P := by
    rw [charFun_apply_real, integral_map (by fun_prop) (by fun_prop)]
    have h1 : iIndepFun (fun j => Y ⟨k, j⟩) P := hY.precomp sigma_mk_injective
    have h2 := h1.integral_fun_prod_comp (X := fun j => Y ⟨k, j⟩) (fun j => hm _)
      (f := fun _ y => Complex.exp (t k * (y : ℂ) ^ 2 * Complex.I)) (fun j => by fun_prop)
    rw [← h2]
    refine integral_congr_ae (.of_forall fun ω => ?_)
    simp only
    rw [← Complex.exp_sum]
    congr 1
    push_cast
    rw [Finset.mul_sum, Finset.sum_mul]
  rw [Finset.prod_congr rfl fun k _ => hone k, charFun_apply, integral_map (by fun_prop) (by fun_prop)]
  have h2 := hY.integral_fun_prod_comp hm (f := fun (s : Σ k, Fin (r k)) (y : ℝ) => Complex.exp (t s.1 * (y : ℂ) ^ 2 * Complex.I))
    (fun j => by fun_prop)
  rw [Fintype.prod_sigma] at h2
  rw [← h2]
  refine integral_congr_ae (.of_forall fun ω => ?_)
  simp only
  rw [← Complex.exp_sum, Fintype.sum_sigma]
  congr 1
  simp only [PiLp.inner_apply]
  push_cast
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl fun k _ => ?_
  simp [Finset.mul_sum, Finset.sum_mul, mul_comm]

/-! ### Linear algebra -/

/-- If the identity is a sum of matrices whose ranks add up to the dimension, then these are complementary
projections. -/
theorem mul_eq_of_rank {B : κ → Matrix ι ι ℝ} (hsum : ∑ k, B k = 1)
    (hr : ∑ k, (B k).rank = Fintype.card ι) (k l : κ) : B k * B l = if k = l then B l else 0 := by
  set V : κ → Submodule ℝ (ι → ℝ) := fun k => LinearMap.range (B k).mulVecLin with hV
  let Φ : (Π k, V k) →ₗ[ℝ] (ι → ℝ) := ∑ k, (V k).subtype ∘ₗ LinearMap.proj k
  have hΦ (y : Π k, V k) : Φ y = ∑ k, (y k : ι → ℝ) := by simp [Φ]
  have hone (x : ι → ℝ) : ∑ k, B k *ᵥ x = x := by rw [← Matrix.sum_mulVec, hsum, one_mulVec]
  have hsurj : Function.Surjective Φ := fun x =>
    ⟨fun k => ⟨B k *ᵥ x, ⟨x, rfl⟩⟩, by rw [hΦ]; exact hone x⟩
  have hdim : Module.finrank ℝ (Π k, V k) = Module.finrank ℝ (ι → ℝ) := by
    rw [Module.finrank_pi_fintype, Module.finrank_fintype_fun_eq_card, ← hr]
    exact Finset.sum_congr rfl fun k _ => (Matrix.rank_eq_finrank_range_toLin (B k) (Pi.basisFun ℝ ι) (Pi.basisFun ℝ ι)).symm
  have hinj : Function.Injective Φ := (LinearMap.injective_iff_surjective_of_finrank_eq_finrank hdim).2 hsurj
  refine Matrix.toLin'.injective (LinearMap.ext fun x => ?_)
  rw [Matrix.toLin'_apply, Matrix.toLin'_apply]
  have h1 : (fun k => ⟨B k *ᵥ (B l *ᵥ x), ⟨_, rfl⟩⟩ : Π k, V k) = Pi.single l ⟨B l *ᵥ x, ⟨x, rfl⟩⟩ := by
    refine hinj ?_
    rw [hΦ, hΦ]
    have e1 : ∑ k, B k *ᵥ (B l *ᵥ x) = B l *ᵥ x := hone _
    have e2 : ∑ k, ((Pi.single l ⟨B l *ᵥ x, ⟨x, rfl⟩⟩ : Π k, V k) k : ι → ℝ) = B l *ᵥ x := by
      rw [Finset.sum_eq_single l]
      · simp
      · intro k _ hk; simp [Pi.single_eq_of_ne hk]
      · simp
    exact e1.trans e2.symm
  have h2 := congrArg Subtype.val (congrFun h1 k)
  simp only at h2
  rw [← Matrix.mulVec_mulVec, h2]
  by_cases hkl : k = l
  · subst hkl; simp
  · simp [hkl]

/-- The quadratic form of `B`. -/
def quad (B : Matrix ι ι ℝ) (x : ι → ℝ) : ℝ := x ⬝ᵥ B *ᵥ x

theorem quad_eq_inner (B : Matrix ι ι ℝ) (x : ι → ℝ) :
    quad B x = ⟪toLp 2 x, toEuclideanLin B (toLp 2 x)⟫ := (inner_toEuclideanCLM B (toLp 2 x) (toLp 2 x)).symm

/-- In the case of the theorem there is an orthonormal basis in which all quadratic forms are sums of squares of
coordinates. -/
theorem exists_basis {B : κ → Matrix ι ι ℝ} (hB : ∀ k, (B k).IsSymm) (hsum : ∑ k, B k = 1)
    (hr : ∑ k, (B k).rank = Fintype.card ι) :
    ∃ b : OrthonormalBasis (Σ k, Fin (B k).rank) ℝ (EuclideanSpace ℝ ι),
      ∀ k x, quad (B k) x = ∑ j, ⟪b ⟨k, j⟩, toLp 2 x⟫ ^ 2 := by
  have hmul := mul_eq_of_rank hsum hr
  set T : κ → EuclideanSpace ℝ ι →ₗ[ℝ] EuclideanSpace ℝ ι := fun k => toEuclideanLin (B k) with hT
  have hsymm (k : κ) : (T k).IsSymmetric := isSymmetric_toEuclideanLin_iff.2 (by
    rw [IsHermitian, conjTranspose_eq_transpose_of_trivial]; exact hB k)
  have hTT (k l : κ) (x : EuclideanSpace ℝ ι) : T k (T l x) = if k = l then T l x else 0 := by
    have h1 : T k (T l x) = toEuclideanLin (B k * B l) x := by
      simp [hT, toLpLin_apply, mulVec_mulVec]
    rw [h1, hmul]
    split_ifs <;> simp [hT]
  have hrank (k : κ) : Module.finrank ℝ (LinearMap.range (T k)) = (B k).rank :=
    (Matrix.rank_eq_finrank_range_toLin (B k) (EuclideanSpace.basisFun ι ℝ).toBasis
      (EuclideanSpace.basisFun ι ℝ).toBasis).symm
  let e (k : κ) : OrthonormalBasis (Fin (B k).rank) ℝ (LinearMap.range (T k)) :=
    (stdOrthonormalBasis ℝ (LinearMap.range (T k))).reindex (finCongr (hrank k))
  let v : (Σ k, Fin (B k).rank) → EuclideanSpace ℝ ι := fun s => e s.1 s.2
  have hv (k : κ) (s : Σ k, Fin (B k).rank) : T k (v s) = if k = s.1 then v s else 0 := by
    obtain ⟨x, hx⟩ := (e s.1 s.2).2
    show T k (e s.1 s.2 : EuclideanSpace ℝ ι) = _
    rw [← hx, hTT]
    split_ifs with h
    · exact hx
    · rfl
  have hon : Orthonormal ℝ v := by
    rw [orthonormal_iff_ite]
    rintro ⟨k, i⟩ ⟨l, j⟩
    by_cases hkl : k = l
    · subst hkl
      have := orthonormal_iff_ite.1 (e k).orthonormal i j
      simp only [Sigma.mk.injEq, heq_eq_eq, true_and]
      exact this
    · rw [if_neg (by simp [hkl])]
      have h1 := hv k ⟨k, i⟩
      rw [if_pos rfl] at h1
      rw [← h1, hsymm k, hv k ⟨l, j⟩, if_neg hkl, inner_zero_right]
  have hspan : ⊤ ≤ Submodule.span ℝ (Set.range v) := by
    refine (hon.linearIndependent.span_eq_top_of_card_eq_finrank' ?_).ge
    rw [Fintype.card_sigma]; simp [hr]
  refine ⟨OrthonormalBasis.mk hon hspan, fun k x => ?_⟩
  set b := OrthonormalBasis.mk hon hspan with hb
  have hbv (s) : b s = v s := by rw [hb, OrthonormalBasis.coe_mk]
  rw [quad_eq_inner, ← b.sum_inner_mul_inner, Fintype.sum_sigma, Finset.sum_eq_single k]
  · refine Finset.sum_congr rfl fun j _ => ?_
    rw [← hsymm k, hbv, hv, if_pos rfl, real_inner_comm, sq]
  · intro l _ hl
    refine Finset.sum_eq_zero fun j _ => ?_
    rw [← hsymm k, hbv, hv, if_neg hl.symm, inner_zero_left, mul_zero]
  · simp

/-! ### The Laplace transform of a quadratic form -/

theorem integral_exp_sq {a : ℝ} (ha : 0 < 1 + 2 * a) :
    ∫ y, Real.exp (-a * y ^ 2) ∂(gaussianReal 0 1) = (√(1 + 2 * a))⁻¹ := by
  rw [integral_gaussianReal_eq_integral_smul one_ne_zero]
  have h1 (y : ℝ) : gaussianPDFReal 0 1 y • Real.exp (-a * y ^ 2) =
      (√(2 * π))⁻¹ * Real.exp (-((1 + 2 * a) / 2) * y ^ 2) := by
    rw [gaussianPDFReal_def]
    simp only [NNReal.coe_one, mul_one, sub_zero, smul_eq_mul]
    rw [mul_assoc, ← Real.exp_add]
    congr 2; ring
  simp_rw [h1]
  rw [integral_const_mul, integral_gaussian]
  have h2 : π / ((1 + 2 * a) / 2) = 2 * π * (1 + 2 * a)⁻¹ := by field_simp
  rw [h2, Real.sqrt_mul (by positivity : 0 ≤ 2 * π), Real.sqrt_inv, ← mul_assoc, inv_mul_cancel₀, one_mul]
  exact (Real.sqrt_pos.2 (by positivity)).ne'

/-- The quadratic form in a basis of eigenvectors. -/
theorem quad_eigen {B : Matrix ι ι ℝ} (hB : B.IsHermitian) (x : ι → ℝ) :
    quad B x = ∑ j, hB.eigenvalues j * ⟪hB.eigenvectorBasis j, toLp 2 x⟫ ^ 2 := by
  have hsymm : (toEuclideanLin B).IsSymmetric := isSymmetric_toEuclideanLin_iff.2 hB
  rw [quad_eq_inner, ← hB.eigenvectorBasis.sum_inner_mul_inner]
  refine Finset.sum_congr rfl fun j _ => ?_
  have h1 : toEuclideanLin B (hB.eigenvectorBasis j) = hB.eigenvalues j • hB.eigenvectorBasis j := by
    have h := hB.mulVec_eigenvectorBasis j
    rw [toLpLin_apply, h]; rfl
  rw [← hsymm, h1, real_inner_smul_left, real_inner_comm]; ring

theorem laplace {U : ι → Ω → ℝ} (hU : iIndepFun U P) (hlaw : ∀ i, HasLaw (U i) (gaussianReal 0 1) P)
    {B : Matrix ι ι ℝ} (hB : B.IsHermitian) {s : ℝ} (hs : ∀ j, 0 < 1 + 2 * (s * hB.eigenvalues j)) :
    ∫ ω, Real.exp (-s * quad B fun i => U i ω) ∂P = ∏ j, (√(1 + 2 * (s * hB.eigenvalues j)))⁻¹ := by
  have hm : ∀ i, AEMeasurable (U i) P := fun i => (hlaw i).aemeasurable
  have hX : AEMeasurable (fun ω => toLp 2 (fun i => U i ω)) P :=
    (by fun_prop : Measurable (toLp 2 : (ι → ℝ) → EuclideanSpace ℝ ι)).comp_aemeasurable (aemeasurable_pi_iff.2 hm)
  obtain ⟨h1, h2⟩ := coords hX (map_toLp hU hlaw) hB.eigenvectorBasis
  have h3 := h1.integral_fun_prod_comp (fun j => (h2 j).aemeasurable)
    (f := fun (j : ι) (y : ℝ) => Real.exp (-(s * hB.eigenvalues j) * y ^ 2)) (fun j => by fun_prop)
  calc _ = ∫ ω, ∏ j, Real.exp (-(s * hB.eigenvalues j) *
          ⟪hB.eigenvectorBasis j, toLp 2 (fun i => U i ω)⟫ ^ 2) ∂P := by
        refine integral_congr_ae (.of_forall fun ω => ?_)
        simp only
        rw [← Real.exp_sum, quad_eigen hB, Finset.mul_sum]
        congr 1
        exact Finset.sum_congr rfl fun j _ => by ring
    _ = _ := by
        rw [h3]
        refine Finset.prod_congr rfl fun j _ => ?_
        rw [← integral_exp_sq (hs j), ← (h2 j).map_eq, integral_map (h2 j).aemeasurable (by fun_prop)]

theorem quad_sum {B : κ → Matrix ι ι ℝ} (hsum : ∑ k, B k = 1) (x : ι → ℝ) :
    ∑ k, quad (B k) x = quad 1 x := by
  simp only [quad]
  rw [← hsum, Matrix.sum_mulVec, dotProduct_sum]

/-- If the quadratic forms are independent, then all eigenvalues of the matrices are `0` or `1`. -/
theorem eigenvalues_of_indep {U : ι → Ω → ℝ} (hU : iIndepFun U P)
    (hlaw : ∀ i, HasLaw (U i) (gaussianReal 0 1) P) {B : κ → Matrix ι ι ℝ} (hB : ∀ k, (B k).IsHermitian)
    (hsum : ∑ k, B k = 1) (hind : iIndepFun (fun k ω => quad (B k) fun i => U i ω) P) (k : κ) (j : ι) :
    (hB k).eigenvalues j = 0 ∨ (hB k).eigenvalues j = 1 := by
  have hm : ∀ i, AEMeasurable (U i) P := fun i => (hlaw i).aemeasurable
  -- all `1 + 2 s λ` are positive for small `s`
  obtain ⟨ε, hε, hpos⟩ : ∃ ε > (0 : ℝ), ∀ s ∈ Set.Ioo 0 ε, ∀ k j, 0 < 1 + 2 * (s * (hB k).eigenvalues j) := by
    refine ⟨(2 * (∑ k, ∑ j, |(hB k).eigenvalues j| + 1))⁻¹, by positivity, fun s hs k j => ?_⟩
    have h1 : |(hB k).eigenvalues j| ≤ ∑ k, ∑ j, |(hB k).eigenvalues j| :=
      (Finset.single_le_sum (f := fun j => |(hB k).eigenvalues j|) (fun _ _ => abs_nonneg _) (Finset.mem_univ j)).trans
        (Finset.single_le_sum (f := fun k => ∑ j, |(hB k).eigenvalues j|)
          (fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _) (Finset.mem_univ k))
    set M := ∑ k, ∑ j, |(hB k).eigenvalues j|
    have hM : 0 < M + 1 := by have := (abs_nonneg _).trans h1; linarith
    have h2 : s * (2 * (M + 1)) < 1 := by
      have := mul_lt_mul_of_pos_right hs.2 (by positivity : 0 < 2 * (M + 1))
      rwa [inv_mul_cancel₀ (by positivity)] at this
    have h3 := neg_abs_le ((hB k).eigenvalues j)
    have h4 : s * -(M + 1) ≤ s * (hB k).eigenvalues j := mul_le_mul_of_nonneg_left (by linarith) hs.1.le
    linarith
  have h1H : (1 : Matrix ι ι ℝ).IsHermitian := isHermitian_one
  have hone : ∀ j, h1H.eigenvalues j = 1 := by
    intro j
    have h1 := h1H.eigenvalues_mem_spectrum_real j
    have h2 : Nonempty ι := ⟨j⟩
    rw [spectrum.one_eq] at h1
    exact h1
  have key : ∀ s ∈ Set.Ioo 0 ε, ∏ k, ∏ j, (1 + 2 * (s * (hB k).eigenvalues j)) = ∏ _j : ι, (1 + 2 * s) := by
    intro s hs
    have h1 := hind.integral_fun_prod_comp (f := fun _ y => Real.exp (-s * y)) (fun k => ?_) (fun k => by fun_prop)
    · have h2 : ∫ ω, ∏ k, Real.exp (-s * quad (B k) fun i => U i ω) ∂P =
          ∫ ω, Real.exp (-s * quad 1 fun i => U i ω) ∂P := by
        refine integral_congr_ae (.of_forall fun ω => ?_)
        simp only
        rw [← Real.exp_sum, ← Finset.mul_sum, quad_sum hsum]
      rw [h2, laplace hU hlaw h1H (fun j => by rw [hone, mul_one]; linarith [hs.1]),
        Finset.prod_congr rfl fun k _ => laplace hU hlaw (hB k) (hpos s hs k)] at h1
      have h3 := congrArg (fun x => (x⁻¹) ^ 2) h1
      simp only [← Finset.prod_inv_distrib, inv_inv, ← Finset.prod_pow, hone, mul_one] at h3
      rw [Finset.prod_congr rfl fun j _ => Real.sq_sqrt (by linarith [hs.1] : 0 ≤ 1 + 2 * s),
        Finset.prod_congr rfl fun k _ => Finset.prod_congr rfl fun j _ =>
          Real.sq_sqrt (hpos s hs k j).le] at h3
      exact h3.symm
    · have hc : Continuous (quad (B k)) := by unfold quad; fun_prop
      exact hc.measurable.comp_aemeasurable (aemeasurable_pi_iff.2 hm)
  -- an identity of polynomials
  have hpoly : ∏ k, ∏ j, (1 + 2 * (Polynomial.X * Polynomial.C ((hB k).eigenvalues j))) =
      ∏ _j : ι, (1 + 2 * (Polynomial.X : Polynomial ℝ)) := by
    refine Polynomial.eq_of_infinite_eval_eq _ _ ((Set.Ioo_infinite hε).mono fun s hs => ?_)
    have := key s hs
    simpa [Polynomial.eval_prod, mul_comm s] using this
  by_cases h0 : (hB k).eigenvalues j = 0
  · exact Or.inl h0
  · right
    have h1 := congrArg (Polynomial.eval (-(2 * (hB k).eigenvalues j)⁻¹)) hpoly
    simp only [Polynomial.eval_prod, Polynomial.eval_add, Polynomial.eval_one, Polynomial.eval_mul,
      Polynomial.eval_ofNat, Polynomial.eval_X, Polynomial.eval_C] at h1
    rw [Finset.prod_eq_zero (Finset.mem_univ k) (Finset.prod_eq_zero (Finset.mem_univ j) (by field_simp; ring))] at h1
    obtain ⟨-, -, h2⟩ := Finset.prod_eq_zero_iff.1 h1.symm
    field_simp at h2
    linarith

theorem rank_of_eigenvalues {B : Matrix ι ι ℝ} (hB : B.IsHermitian)
    (h : ∀ j, hB.eigenvalues j = 0 ∨ hB.eigenvalues j = 1) : (B.rank : ℝ) = B.trace := by
  rw [hB.rank_eq_card_non_zero_eigs, hB.trace_eq_sum_eigenvalues, Fintype.card_subtype, Finset.card_filter]
  push_cast
  refine Finset.sum_congr rfl fun j _ => ?_
  rcases h j with h | h <;> simp [h]

theorem gaussian_sq : Integrable (fun y : ℝ => y ^ 2) (gaussianReal 0 1) ∧ ∫ y, y ^ 2 ∂(gaussianReal 0 1) = 1 := by
  have h3 := variance_id_gaussianReal (μ := 0) (v := 1)
  rw [variance_of_integral_eq_zero (by fun_prop) (by simp)] at h3
  exact ⟨(memLp_id_gaussianReal (μ := 0) (v := 1) 2).integrable_sq, by simpa using h3⟩

omit [IsProbabilityMeasure P] in
theorem gaussian_sq' {Y : Ω → ℝ} (h : HasLaw Y (gaussianReal 0 1) P) :
    Integrable (fun ω => Y ω ^ 2) P ∧ ∫ ω, Y ω ^ 2 ∂P = 1 := by
  obtain ⟨h1, h2⟩ := gaussian_sq
  rw [← h.map_eq] at h1 h2
  refine ⟨(integrable_map_measure (by fun_prop) h.aemeasurable).1 h1, ?_⟩
  rw [← h2, integral_map h.aemeasurable (by fun_prop)]

theorem integrable_id_chiSq (r : ℕ) : Integrable (fun x => x) (chiSq r) ∧ ∫ x, x ∂(chiSq r) = r := by
  have hm : Measurable fun x : Fin r → ℝ => ∑ j, x j ^ 2 := by fun_prop
  have h1 (j : Fin r) := gaussian_sq' (P := Measure.pi fun _ : Fin r => gaussianReal 0 1) (Y := fun x => x j)
    ⟨(measurable_pi_apply j).aemeasurable, (measurePreserving_eval (fun _ : Fin r => gaussianReal 0 1) j).map_eq⟩
  constructor
  · refine (integrable_map_measure (by fun_prop) hm.aemeasurable).2 ?_
    exact integrable_finsetSum _ fun j _ => (h1 j).1
  · rw [chiSq, integral_map hm.aemeasurable (by fun_prop), integral_finsetSum _ fun j _ => (h1 j).1,
      Finset.sum_congr rfl fun j _ => (h1 j).2]
    simp

/-- Q599876, **Cochran's theorem**: let `U` be a (finite) family of independent standard normal variables and let
`B k` be symmetric matrices whose sum is the identity, so that `∑ U_i² = ∑_k Q_k` with the quadratic forms
`Q_k = Uᵀ (B k) U`. If the ranks of the matrices add up to the number of variables, then the `Q_k` are independent and
`Q_k` has the chi-squared distribution with `rank (B k)` degrees of freedom. -/
theorem cochran {U : ι → Ω → ℝ} (hU : iIndepFun U P) (hlaw : ∀ i, HasLaw (U i) (gaussianReal 0 1) P)
    {B : κ → Matrix ι ι ℝ} (hB : ∀ k, (B k).IsSymm) (hsum : ∑ k, B k = 1)
    (hr : ∑ k, (B k).rank = Fintype.card ι) :
    iIndepFun (fun k ω => quad (B k) fun i => U i ω) P ∧
      ∀ k, P.map (fun ω => quad (B k) fun i => U i ω) = chiSq (B k).rank := by
  have hm : ∀ i, AEMeasurable (U i) P := fun i => (hlaw i).aemeasurable
  have hX : AEMeasurable (fun ω => toLp 2 (fun i => U i ω)) P :=
    (by fun_prop : Measurable (toLp 2 : (ι → ℝ) → EuclideanSpace ℝ ι)).comp_aemeasurable (aemeasurable_pi_iff.2 hm)
  obtain ⟨b, hb⟩ := exists_basis hB hsum hr
  obtain ⟨h1, h2⟩ := coords hX (map_toLp hU hlaw) b
  have hQ (k : κ) : (fun ω => quad (B k) fun i => U i ω) =
      fun ω => ∑ j, ⟪b ⟨k, j⟩, toLp 2 (fun i => U i ω)⟫ ^ 2 := funext fun ω => hb k _
  have h3 := indep_blocks (r := fun k => (B k).rank) h1 fun s => (h2 s).aemeasurable
  constructor
  · rw [show (fun (k : κ) ω => quad (B k) fun i => U i ω) = _ from funext hQ]
    exact h3
  · intro k
    rw [hQ]
    have h4 : iIndepFun (fun (j : Fin (B k).rank) ω => ⟪b ⟨k, j⟩, toLp 2 (fun i => U i ω)⟫) P :=
      h1.precomp (g := fun j => (⟨k, j⟩ : Σ k, Fin (B k).rank)) fun _ _ h => by simpa using h
    exact law_sum_sq h4 fun j => h2 ⟨k, j⟩

/-- **Cochran's theorem** as an equivalence: under the same assumptions, the ranks add up to the number of
variables if and only if the quadratic forms are independent, if and only if each of them has the chi-squared
distribution with `rank (B k)` degrees of freedom. -/
theorem cochran_tfae {U : ι → Ω → ℝ} (hU : iIndepFun U P) (hlaw : ∀ i, HasLaw (U i) (gaussianReal 0 1) P)
    {B : κ → Matrix ι ι ℝ} (hB : ∀ k, (B k).IsSymm) (hsum : ∑ k, B k = 1) :
    List.TFAE [∑ k, (B k).rank = Fintype.card ι,
      iIndepFun (fun k ω => quad (B k) fun i => U i ω) P,
      ∀ k, P.map (fun ω => quad (B k) fun i => U i ω) = chiSq (B k).rank] := by
  have hm : ∀ i, AEMeasurable (U i) P := fun i => (hlaw i).aemeasurable
  have hBH (k : κ) : (B k).IsHermitian := by
    rw [IsHermitian, conjTranspose_eq_transpose_of_trivial]; exact hB k
  tfae_have 1 → 2 := fun h => (cochran hU hlaw hB hsum h).1
  tfae_have 1 → 3 := fun h => (cochran hU hlaw hB hsum h).2
  tfae_have 2 → 1 := by
    intro h
    have h1 (k : κ) := rank_of_eigenvalues (hBH k) (eigenvalues_of_indep hU hlaw hBH hsum h k)
    have h2 : ((∑ k, (B k).rank : ℕ) : ℝ) = Fintype.card ι := by
      push_cast
      rw [Finset.sum_congr rfl fun k _ => h1 k, ← Matrix.trace_sum, hsum, Matrix.trace_one]
    exact_mod_cast h2
  tfae_have 3 → 1 := by
    intro h
    have hQm (k : κ) : AEMeasurable (fun ω => quad (B k) fun i => U i ω) P := by
      have hc : Continuous (quad (B k)) := by unfold quad; fun_prop
      exact hc.measurable.comp_aemeasurable (aemeasurable_pi_iff.2 hm)
    have h1 (k : κ) : Integrable (fun ω => quad (B k) fun i => U i ω) P ∧
        ∫ ω, quad (B k) (fun i => U i ω) ∂P = (B k).rank := by
      obtain ⟨h2, h3⟩ := integrable_id_chiSq (B k).rank
      rw [← h k] at h2 h3
      exact ⟨(integrable_map_measure (by fun_prop) (hQm k)).1 h2, by
        rw [← h3, integral_map (hQm k) (by fun_prop)]⟩
    have h4 : ∫ ω, quad (1 : Matrix ι ι ℝ) (fun i => U i ω) ∂P = Fintype.card ι := by
      have h5 (i : ι) := gaussian_sq' (hlaw i)
      have h6 : ∀ ω, quad (1 : Matrix ι ι ℝ) (fun i => U i ω) = ∑ i, U i ω ^ 2 := by
        intro ω; simp [quad, dotProduct, sq]
      simp_rw [h6]
      rw [integral_finsetSum _ fun i _ => (h5 i).1]
      rw [Finset.sum_congr rfl fun i _ => (h5 i).2]; simp
    have h7 : ((∑ k, (B k).rank : ℕ) : ℝ) = Fintype.card ι := by
      rw [← h4]
      simp_rw [← quad_sum hsum]
      rw [integral_finsetSum _ fun k _ => (h1 k).1]
      push_cast
      exact Finset.sum_congr rfl fun k _ => (h1 k).2.symm
    exact_mod_cast h7
  tfae_finish

end Thousand.Cochran
