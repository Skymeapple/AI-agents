import Undergrad.ODELinear
import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.Analysis.Normed.Algebra.Exponential
import Mathlib.Analysis.Calculus.InverseFunctionTheorem.FDeriv
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Analysis.SpecialFunctions.Complex.Log
import Mathlib.Analysis.Normed.Module.Connected
import Mathlib.LinearAlgebra.Eigenspace.Minpoly

/-! # Floquet's theorem -/

open Set Filter Topology NormedSpace

namespace Thousand.Floquet

section Log

variable {𝔸 : Type*} [NormedCommRing 𝔸] [NormedAlgebra ℂ 𝔸] [CompleteSpace 𝔸]

lemma exp_add_comm (x y : 𝔸) : exp (x + y) = exp x * exp y := by
  letI : NormedAlgebra ℚ 𝔸 := NormedAlgebra.restrictScalars ℚ ℂ 𝔸
  exact exp_add_of_commute (Commute.all x y)

/-- The exponential covers a neighbourhood of `1`. -/
lemma range_exp_mem_nhds : range (exp : 𝔸 → 𝔸) ∈ 𝓝 1 := by
  have h1 : HasStrictFDerivAt (exp : 𝔸 → 𝔸) ((ContinuousLinearEquiv.refl ℂ 𝔸 : 𝔸 ≃L[ℂ] 𝔸) : 𝔸 →L[ℂ] 𝔸) 0 :=
    hasStrictFDerivAt_exp_zero (𝕂 := ℂ)
  have h2 := h1.map_nhds_eq_of_equiv
  rw [exp_zero] at h2
  rw [← h2]; exact range_mem_map

/-- In a commutative complex Banach algebra, an invertible element whose spectrum is finite is an
exponential. -/
theorem exists_log {x : 𝔸} (hx : IsUnit x) (hfin : {z : ℂ | ¬ IsUnit (x - algebraMap ℂ 𝔸 z)}.Finite) :
    ∃ y, exp y = x := by
  let S : Set ℂ := {z : ℂ | ¬ IsUnit (x - algebraMap ℂ 𝔸 z)}ᶜ
  have hS : ∀ z, z ∈ S ↔ IsUnit (x - algebraMap ℂ 𝔸 z) := fun z => not_not
  have hconn : IsPreconnected S :=
    (hfin.countable.isPathConnected_compl_of_one_lt_rank
      (by rw [Complex.rank_real_complex]; norm_num)).isConnected.isPreconnected
  let U : Set ℂ := {z | x - algebraMap ℂ 𝔸 z ∈ range (exp : 𝔸 → 𝔸)}
  -- membership in the range is locally constant on `S`
  have hloc : ∀ z ∈ S, ∀ᶠ w in 𝓝 z, (w ∈ U ↔ z ∈ U) := fun z hz => by
    obtain ⟨u, hu⟩ := (hS z).1 hz
    have h1 : Tendsto (fun w => (x - algebraMap ℂ 𝔸 w) * (↑u⁻¹ : 𝔸)) (𝓝 z) (𝓝 1) := by
      have h2 : Continuous fun w => (x - algebraMap ℂ 𝔸 w) * (↑u⁻¹ : 𝔸) :=
        (continuous_const.sub (algebraMapCLM ℂ 𝔸).continuous).mul continuous_const
      have h3 := h2.tendsto z
      rwa [← hu, Units.mul_inv] at h3
    filter_upwards [h1 range_exp_mem_nhds] with w hw
    obtain ⟨y, hy⟩ := hw
    have hy : exp y = (x - algebraMap ℂ 𝔸 w) * (↑u⁻¹ : 𝔸) := hy
    have h4 : x - algebraMap ℂ 𝔸 w = exp y * (x - algebraMap ℂ 𝔸 z) := by
      rw [hy, ← hu, mul_assoc, Units.inv_mul, mul_one]
    constructor
    · rintro ⟨a, ha⟩
      refine ⟨a + -y, ?_⟩
      have h5 : exp (-y) * exp y = 1 := by rw [← exp_add_comm, neg_add_cancel, exp_zero]
      rw [exp_add_comm, ha, h4, mul_comm, ← mul_assoc, h5, one_mul]
    · rintro ⟨a, ha⟩
      exact ⟨y + a, by rw [exp_add_comm, ha, h4]⟩
  -- it holds far away
  obtain ⟨z₀, hz₀S, hz₀U⟩ : ∃ z ∈ S, z ∈ U := by
    have h1 : Tendsto (fun n : ℕ => 1 - ((n : ℂ) + 1)⁻¹ • x) atTop (𝓝 1) := by
      have h2 : Tendsto (fun n : ℕ => ((n : ℂ) + 1)⁻¹) atTop (𝓝 0) := by
        simpa using tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℂ)
      simpa using (h2.smul_const x).const_sub (1 : 𝔸)
    obtain ⟨n, y, hy⟩ := (h1.eventually range_exp_mem_nhds).exists
    have hy : exp y = 1 - ((n : ℂ) + 1)⁻¹ • x := hy
    have hn : (n : ℂ) + 1 ≠ 0 := Nat.cast_add_one_ne_zero n
    have h3 : x - algebraMap ℂ 𝔸 ((n : ℂ) + 1) = exp (algebraMap ℂ 𝔸 (Complex.log (-((n : ℂ) + 1))) + y) := by
      rw [exp_add_comm, hy, ← algebraMap_exp_comm, ← Complex.exp_eq_exp_ℂ, Complex.exp_log (neg_ne_zero.2 hn),
        ← Algebra.smul_def, smul_sub, smul_smul, neg_mul, mul_inv_cancel₀ hn, neg_smul, neg_smul, one_smul,
        Algebra.algebraMap_eq_smul_one]
      abel
    refine ⟨(n : ℂ) + 1, (hS _).2 ?_, ⟨_, h3.symm⟩⟩
    rw [h3]
    letI : NormedAlgebra ℚ 𝔸 := NormedAlgebra.restrictScalars ℚ ℂ 𝔸
    exact isUnit_exp _
  have h0S : (0 : ℂ) ∈ S := (hS 0).2 (by simpa using hx)
  have h0U : (0 : ℂ) ∈ U := by
    by_contra h0
    obtain ⟨z, hz, h1, h2⟩ := hconn (interior U) (interior Uᶜ) isOpen_interior isOpen_interior
      (fun z hz => by
        by_cases h : z ∈ U
        · exact Or.inl (mem_interior_iff_mem_nhds.2 ((hloc z hz).mono fun w hw => hw.2 h))
        · exact Or.inr (mem_interior_iff_mem_nhds.2 ((hloc z hz).mono fun w hw h' => h (hw.1 h'))))
      ⟨z₀, hz₀S, mem_interior_iff_mem_nhds.2 ((hloc z₀ hz₀S).mono fun w hw => hw.2 hz₀U)⟩
      ⟨0, h0S, mem_interior_iff_mem_nhds.2 ((hloc 0 h0S).mono fun w hw h' => h0 (hw.1 h'))⟩
    exact interior_subset h2 (interior_subset h1)
  simpa [U] using h0U

end Log

section Algebra

/-- In a finite-dimensional complex normed algebra an invertible element has a logarithm which is a polynomial
in the element. -/
theorem exists_poly_log {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℂ 𝔸] [FiniteDimensional ℂ 𝔸] {M : 𝔸}
    (hM : IsUnit M) : ∃ p : Polynomial ℂ, exp (Polynomial.aeval M p) = M := by
  let 𝒜 := Algebra.adjoin ℂ {M}
  have hrange : ∀ a : 𝒜, ∃ p : Polynomial ℂ, Polynomial.aeval M p = a := fun a =>
    Algebra.adjoin_mem_exists_aeval ℂ M a.2
  have hcomm : ∀ a b : 𝒜, a * b = b * a := fun a b => by
    obtain ⟨p, hp⟩ := hrange a
    obtain ⟨q, hq⟩ := hrange b
    refine Subtype.ext ?_
    change (a : 𝔸) * b = b * a
    rw [← hp, ← hq, ← map_mul, ← map_mul, mul_comm]
  letI : NormedCommRing 𝒜 := { (inferInstance : NormedRing 𝒜) with mul_comm := hcomm }
  letI : NormedAlgebra ℂ 𝒜 := { (inferInstance : Algebra ℂ 𝒜) with
    norm_smul_le := fun r a => norm_smul_le r (a : 𝔸) }
  have : CompleteSpace 𝒜 := FiniteDimensional.complete ℂ 𝒜
  let x : 𝒜 := ⟨M, Algebra.subset_adjoin rfl⟩
  have hunit : ∀ a : 𝒜, (∀ b : 𝒜, (a : 𝔸) * b = 0 → b = 0) → IsUnit a := fun a ha => by
    have hinj : Function.Injective (LinearMap.mulLeft ℂ a) := by
      rw [injective_iff_map_eq_zero]
      exact fun b hb => ha b (congrArg Subtype.val hb)
    obtain ⟨b, hb⟩ := (LinearMap.injective_iff_surjective.1 hinj) 1
    exact IsUnit.of_mul_eq_one b hb
  have hfin : {z : ℂ | ¬ IsUnit (x - algebraMap ℂ 𝒜 z)}.Finite := by
    refine (Module.End.finite_hasEigenvalue (LinearMap.mulLeft ℂ M)).subset fun z hz => ?_
    by_contra hcon
    refine hz (hunit _ fun b hb => ?_)
    by_contra hb0
    refine hcon (Module.End.hasEigenvalue_of_hasEigenvector (x := (b : 𝔸))
      ⟨Module.End.mem_eigenspace_iff.2 ?_, fun h => hb0 (Subtype.ext h)⟩)
    have h1 : (M - algebraMap ℂ 𝔸 z) * b = 0 := hb
    rw [sub_mul, sub_eq_zero, ← Algebra.smul_def] at h1
    exact h1
  have hxu : IsUnit x := hunit x fun b hb => Subtype.ext (hM.mul_right_eq_zero.1 hb)
  obtain ⟨y, hy⟩ := exists_log hxu hfin
  obtain ⟨p, hp⟩ := hrange y
  refine ⟨p, ?_⟩
  letI : NormedAlgebra ℚ 𝒜 := NormedAlgebra.restrictScalars ℚ ℂ 𝒜
  letI : NormedAlgebra ℚ 𝔸 := NormedAlgebra.restrictScalars ℚ ℂ 𝔸
  have h1 : 𝒜.val (exp y) = exp (𝒜.val y) := map_exp 𝒜.val continuous_subtype_val y
  rw [hp]
  change exp (𝒜.val y) = M
  rw [← h1, hy]; rfl

/-- Uniqueness for `Φ' = A Φ` in a normed algebra. -/
lemma unique_algebra {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] {A Φ Ψ : ℝ → 𝔸} (hA : Continuous A)
    (h1 : ∀ t, HasDerivAt Φ (A t * Φ t) t) (h2 : ∀ t, HasDerivAt Ψ (A t * Ψ t) t) {t₀ : ℝ} (h0 : Φ t₀ = Ψ t₀) :
    Φ = Ψ := by
  ext1 t
  refine Undergrad.ODE.linear_unique (I := univ) (E := 𝔸)
    (A := fun t => ContinuousLinearMap.mul ℝ 𝔸 (A t)) (b := fun _ => 0) isOpen_univ ordConnected_univ
    (((ContinuousLinearMap.mul ℝ 𝔸).continuous.comp hA).continuousOn) continuousOn_const
    (mem_univ t₀) (fun t _ => ?_) (fun t _ => ?_) h0 (mem_univ t)
  · simpa using h1 t
  · simpa using h2 t

end Algebra

variable {n : Type*} [Fintype n] [DecidableEq n]

attribute [local instance] Matrix.linftyOpNormedRing Matrix.linftyOpNormedAlgebra

/-- An invertible complex matrix has a logarithm which is a polynomial in the matrix. -/
theorem exists_matrix_log {M : Matrix n n ℂ} (hM : IsUnit M) :
    ∃ p : Polynomial ℂ, exp (Polynomial.aeval M p) = M :=
  exists_poly_log (𝔸 := Matrix n n ℂ) hM

/-- An invertible real matrix has a square with a real logarithm. -/
theorem exists_real_log {M : Matrix n n ℝ} (hM : IsUnit M) : ∃ S : Matrix n n ℝ, exp S = M * M := by
  let f : Matrix n n ℝ →+* Matrix n n ℂ := Complex.ofRealHom.mapMatrix
  have hfc : Continuous f := continuous_id.matrix_map Complex.continuous_ofReal
  have hfinj : Function.Injective f := Matrix.map_injective Complex.ofReal_injective
  let c : Matrix n n ℂ →+* Matrix n n ℂ := (starRingEnd ℂ).mapMatrix
  have hcc : Continuous c := continuous_id.matrix_map Complex.continuous_conj
  obtain ⟨p, hp⟩ := exists_matrix_log (hM.map f)
  have hcM : c (f M) = f M := by ext i j; exact Complex.conj_ofReal _
  let C := Polynomial.aeval (f M) p
  have hC' : c C = Polynomial.aeval (f M) (p.map (starRingEnd ℂ)) := by
    have h1 := Polynomial.hom_eval₂ p (algebraMap ℂ (Matrix n n ℂ)) c (f M)
    have h2 : c.comp (algebraMap ℂ (Matrix n n ℂ)) = (algebraMap ℂ (Matrix n n ℂ)).comp (starRingEnd ℂ) := by
      ext z i j
      simp [c, Matrix.algebraMap_matrix_apply, apply_ite (starRingEnd ℂ)]
    rw [hcM, h2] at h1
    rw [Polynomial.aeval_def, Polynomial.eval₂_map]; exact h1
  letI : NormedAlgebra ℚ (Matrix n n ℂ) := NormedAlgebra.restrictScalars ℚ ℂ _
  letI : NormedAlgebra ℚ (Matrix n n ℝ) := NormedAlgebra.restrictScalars ℚ ℝ _
  have h1 : exp (c C) = f M := by
    have h3 : c (exp C) = exp (c C) := map_exp c hcc C
    rw [← h3, hp, hcM]
  have hcom : Commute C (c C) := by rw [hC']; exact (by
    change _ * _ = _ * _
    rw [← map_mul, ← map_mul, mul_comm])
  refine ⟨C.map fun z => 2 * z.re, hfinj ?_⟩
  have h2 : f (C.map fun z => 2 * z.re) = C + c C := by
    ext i j
    change ((2 * (C i j).re : ℝ) : ℂ) = C i j + starRingEnd ℂ (C i j)
    rw [Complex.add_conj]
  have h4 : f (exp (C.map fun z => 2 * z.re)) = exp (f (C.map fun z => 2 * z.re)) := map_exp f hfc _
  rw [h4, h2, Matrix.exp_add_of_commute _ _ hcom, hp, h1, map_mul]

variable {𝕜 : Type*} [RCLike 𝕜]

/-- `φ` is a fundamental matrix solution of `x' = A(t) x`: `φ' = A φ` entrywise, and `φ 0` is invertible. -/
structure IsFundamental (A φ : ℝ → Matrix n n 𝕜) : Prop where
  deriv : ∀ t i j, HasDerivAt (fun s => φ s i j) ((A t * φ t) i j) t
  isUnit : IsUnit (φ 0)

/-- Uniqueness for the matrix equation `Φ' = A Φ`. -/
lemma unique {A Φ Ψ : ℝ → Matrix n n 𝕜} (hA : Continuous A)
    (h1 : ∀ t i j, HasDerivAt (fun s => Φ s i j) ((A t * Φ t) i j) t)
    (h2 : ∀ t i j, HasDerivAt (fun s => Ψ s i j) ((A t * Ψ t) i j) t) {t₀ : ℝ} (h0 : Φ t₀ = Ψ t₀) : Φ = Ψ := by
  have hd : ∀ {Φ : ℝ → Matrix n n 𝕜}, (∀ t i j, HasDerivAt (fun s => Φ s i j) ((A t * Φ t) i j) t) →
      ∀ t, HasDerivAt Φ (A t * Φ t) t := fun {Φ} h t => by
    have h3 : HasDerivAt (fun s => ∑ i, ∑ j, Matrix.single i j (Φ s i j))
        (∑ i, ∑ j, Matrix.single i j ((A t * Φ t) i j)) t := by
      refine HasDerivAt.fun_sum fun i _ => HasDerivAt.fun_sum fun j _ => ?_
      let L : 𝕜 →ₗ[ℝ] Matrix n n 𝕜 := Matrix.singleLinearMap ℝ i j
      exact (LinearMap.toContinuousLinearMap L).hasFDerivAt.comp_hasDerivAt t (h t i j)
    simp only [← Matrix.matrix_eq_sum_single] at h3
    exact h3
  exact unique_algebra (𝔸 := Matrix n n 𝕜) hA (hd h1) (hd h2) h0

lemma deriv_mul_const {A Φ : ℝ → Matrix n n 𝕜} (h : ∀ t i j, HasDerivAt (fun s => Φ s i j) ((A t * Φ t) i j) t)
    (C : Matrix n n 𝕜) (t : ℝ) (i j : n) :
    HasDerivAt (fun s => (Φ s * C) i j) ((A t * (Φ t * C)) i j) t := by
  rw [← mul_assoc, Matrix.mul_apply]
  simp only [Matrix.mul_apply (M := Φ _)]
  exact HasDerivAt.fun_sum fun k _ => (h t i k).mul_const _

/-- Fundamental matrices are invertible at all times. -/
lemma IsFundamental.isUnit_all {A φ : ℝ → Matrix n n 𝕜} (hA : Continuous A) (h : IsFundamental A φ) (t : ℝ) :
    IsUnit (φ t) := by
  by_contra hcon
  rw [Matrix.isUnit_iff_isUnit_det, isUnit_iff_ne_zero, not_not] at hcon
  obtain ⟨v, hv0, hv⟩ := Matrix.exists_mulVec_eq_zero_iff.2 hcon
  let C : Matrix n n 𝕜 := Matrix.of fun i _ => v i
  have h1 : φ t * C = 0 := by ext i j; exact congrFun hv i
  have h2 : (fun s => φ s * C) = fun _ => 0 := unique hA (deriv_mul_const h.deriv C)
    (fun s i j => by simpa using hasDerivAt_const s (0 : 𝕜)) (t₀ := t) h1
  have h3 : C = 0 := h.isUnit.mul_left_cancel (by rw [mul_zero]; exact congrFun h2 0)
  obtain ⟨i, hi⟩ := Function.ne_iff.1 hv0
  exact hi (congrFun (congrFun h3 i) i)

/-- The first part of Floquet's theorem: translation by a period. -/
lemma IsFundamental.add_period {A φ : ℝ → Matrix n n 𝕜} (hA : Continuous A) (h : IsFundamental A φ) {T : ℝ}
    (hT : Function.Periodic A T) (t : ℝ) : φ (t + T) = φ t * ((φ 0)⁻¹ * φ T) := by
  refine congrFun (unique hA (Φ := fun t => φ (t + T)) (Ψ := fun t => φ t * ((φ 0)⁻¹ * φ T)) (fun t i j => ?_)
    (deriv_mul_const h.deriv _) (t₀ := 0) ?_) t
  · have h1 := (h.deriv (t + T) i j).comp_add_const t T
    rwa [hT t] at h1
  · simp only [zero_add]
    rw [← mul_assoc, Matrix.mul_nonsing_inv _ ((Matrix.isUnit_iff_isUnit_det _).1 h.isUnit), one_mul]

/-- The second part: a logarithm of the monodromy matrix gives the periodic factor. -/
lemma IsFundamental.exists_periodic {A φ : ℝ → Matrix n n 𝕜} (hA : Continuous A) (h : IsFundamental A φ) {T : ℝ}
    (hT : Function.Periodic A T) {B : Matrix n n 𝕜} (hB : exp ((T : 𝕜) • B) = (φ 0)⁻¹ * φ T) :
    ∃ P : ℝ → Matrix n n 𝕜, Function.Periodic P T ∧ Continuous P ∧ (∀ t, IsUnit (P t)) ∧
      ∀ t, φ t = P t * exp ((t : 𝕜) • B) := by
  letI : NormedAlgebra ℚ (Matrix n n 𝕜) := NormedAlgebra.restrictScalars ℚ 𝕜 _
  have hinv : ∀ s : 𝕜, exp (-(s • B)) * exp (s • B) = 1 ∧ exp (s • B) * exp (-(s • B)) = 1 := fun s => by
    have h1 : Commute (-(s • B)) (s • B) := (Commute.refl (s • B)).neg_left
    rw [← Matrix.exp_add_of_commute _ _ h1, ← Matrix.exp_add_of_commute _ _ h1.symm]
    simp
  refine ⟨fun t => φ t * exp (-((t : 𝕜) • B)), fun t => ?_, ?_, fun t => ?_, fun t => ?_⟩
  · have h1 : -(((t + T : ℝ) : 𝕜) • B) = -((T : 𝕜) • B) + -((t : 𝕜) • B) := by
      rw [RCLike.ofReal_add, add_smul]; abel
    have h2 : Commute (-((T : 𝕜) • B)) (-((t : 𝕜) • B)) :=
      (((Commute.refl B).smul_left _).smul_right _).neg_left.neg_right
    change φ (t + T) * exp (-(((t + T : ℝ) : 𝕜) • B)) = φ t * exp (-((t : 𝕜) • B))
    rw [h.add_period hA hT, h1, Matrix.exp_add_of_commute _ _ h2, ← hB, mul_assoc, ← mul_assoc (exp ((T : 𝕜) • B)),
      (hinv _).2, one_mul]
  · have h1 : Continuous φ := continuous_matrix fun i j =>
      continuous_iff_continuousAt.2 fun t => (h.deriv t i j).continuousAt
    have h2 : Continuous (exp : Matrix n n 𝕜 → Matrix n n 𝕜) := exp_continuous
    have h3 : Continuous fun t : ℝ => -((t : 𝕜) • B) := by fun_prop
    exact h1.mul (h2.comp h3)
  · exact (h.isUnit_all hA t).mul (Matrix.isUnit_exp _)
  · change φ t = φ t * exp (-((t : 𝕜) • B)) * exp ((t : 𝕜) • B)
    rw [mul_assoc, (hinv _).1, mul_one]

/-- Q902618, **Floquet's theorem**, complex form: let `A` be a continuous matrix function with period `T ≠ 0`
and `φ` a fundamental matrix of `x' = A(t) x`. Then `φ (t + T) = φ t * (φ 0)⁻¹ * φ T`; there is a complex
matrix `B` with `exp (T B) = (φ 0)⁻¹ * φ T`; and for each such `B` there is a continuous, invertible matrix
function `P` with period `T` such that `φ t = P t * exp (t B)`. -/
theorem floquet {A φ : ℝ → Matrix n n ℂ} (hA : Continuous A) {T : ℝ} (hT0 : T ≠ 0) (hT : Function.Periodic A T)
    (h : IsFundamental A φ) :
    (∀ t, φ (t + T) = φ t * ((φ 0)⁻¹ * φ T)) ∧ (∃ B : Matrix n n ℂ, exp ((T : ℂ) • B) = (φ 0)⁻¹ * φ T) ∧
    ∀ B : Matrix n n ℂ, exp ((T : ℂ) • B) = (φ 0)⁻¹ * φ T → ∃ P : ℝ → Matrix n n ℂ, Function.Periodic P T ∧
      Continuous P ∧ (∀ t, IsUnit (P t)) ∧ ∀ t, φ t = P t * exp ((t : ℂ) • B) := by
  refine ⟨h.add_period hA hT, ?_, fun B hB => h.exists_periodic hA hT hB⟩
  obtain ⟨p, hp⟩ := exists_matrix_log (M := (φ 0)⁻¹ * φ T)
    ((Matrix.isUnit_nonsing_inv_iff.2 h.isUnit).mul (h.isUnit_all hA T))
  refine ⟨(T : ℂ)⁻¹ • Polynomial.aeval ((φ 0)⁻¹ * φ T) p, ?_⟩
  rw [smul_smul, mul_inv_cancel₀ (Complex.ofReal_ne_zero.2 hT0), one_smul, hp]

/-- Q902618, **Floquet's theorem**, real form: for a real continuous matrix function `A` with period `T ≠ 0` and
a real fundamental matrix `φ` of `x' = A(t) x`, there are a real matrix `R` and a real continuous, invertible
matrix function `Q` with period `2 T` such that `φ t = Q t * exp (t R)`. -/
theorem floquet_real {A φ : ℝ → Matrix n n ℝ} (hA : Continuous A) {T : ℝ} (hT0 : T ≠ 0)
    (hT : Function.Periodic A T) (h : IsFundamental A φ) :
    ∃ (R : Matrix n n ℝ) (Q : ℝ → Matrix n n ℝ), Function.Periodic Q (2 * T) ∧ Continuous Q ∧
      (∀ t, IsUnit (Q t)) ∧ ∀ t, φ t = Q t * exp (t • R) := by
  obtain ⟨S, hS⟩ := exists_real_log (M := (φ 0)⁻¹ * φ T)
    ((Matrix.isUnit_nonsing_inv_iff.2 h.isUnit).mul (h.isUnit_all hA T))
  have h2 : (φ 0)⁻¹ * φ (2 * T) = (φ 0)⁻¹ * φ T * ((φ 0)⁻¹ * φ T) := by
    rw [two_mul, h.add_period hA hT T, mul_assoc]
  have hT2 : Function.Periodic A (2 * T) := by simpa using hT.nat_mul 2
  obtain ⟨Q, h3, h4, h5, h6⟩ := h.exists_periodic hA hT2 (B := (2 * T)⁻¹ • S) (by
    rw [h2, ← hS]
    change exp ((2 * T) • (2 * T)⁻¹ • S) = _
    rw [smul_smul, mul_inv_cancel₀ (by simpa using hT0), one_smul])
  exact ⟨_, Q, h3, h4, h5, h6⟩

end Thousand.Floquet
