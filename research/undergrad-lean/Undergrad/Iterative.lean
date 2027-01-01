import Mathlib

/-! # Conditioning and iterative methods for linear systems (134, 138-141, 144-146) -/

namespace Undergrad.Iterative

open Filter Topology Matrix

/-! ## Conditioning (134) -/

section Conditioning

variable {𝕜 E : Type*} [NontriviallyNormedField 𝕜] [NormedAddCommGroup E] [NormedSpace 𝕜 E]

/-- The condition number `‖A‖ ‖A⁻¹‖` of an invertible operator, for the operator norm. -/
noncomputable def cond (A : E ≃L[𝕜] E) : ℝ := ‖(A : E →L[𝕜] E)‖ * ‖(A.symm : E →L[𝕜] E)‖

theorem one_le_cond [Nontrivial E] (A : E ≃L[𝕜] E) : 1 ≤ cond A := by
  have h : (A : E →L[𝕜] E).comp (A.symm : E →L[𝕜] E) = ContinuousLinearMap.id 𝕜 E := by ext; simp
  calc (1 : ℝ) = ‖ContinuousLinearMap.id 𝕜 E‖ := ContinuousLinearMap.norm_id.symm
    _ ≤ _ := by rw [← h]; exact ContinuousLinearMap.opNorm_comp_le _ _

/-- Entry 134, **conditioning**, perturbed right-hand side: if `A x = b` with `b ≠ 0` and
`A (x + δ) = b + β`, then `‖δ‖ / ‖x‖ ≤ cond A · ‖β‖ / ‖b‖`. -/
theorem cond_rhs (A : E ≃L[𝕜] E) {x δ b β : E} (hx : A x = b) (hb : b ≠ 0)
    (h : A (x + δ) = b + β) : ‖δ‖ / ‖x‖ ≤ cond A * (‖β‖ / ‖b‖) := by
  have hx0 : x ≠ 0 := by rintro rfl; exact hb (by simpa using hx.symm)
  have hβ : A δ = β := by rw [map_add, hx] at h; exact add_left_cancel h
  have h1 : ‖δ‖ ≤ ‖(A.symm : E →L[𝕜] E)‖ * ‖β‖ := by
    have := (A.symm : E →L[𝕜] E).le_opNorm β
    rwa [← hβ, ContinuousLinearEquiv.coe_coe, A.symm_apply_apply, hβ] at this
  have h2 : ‖b‖ ≤ ‖(A : E →L[𝕜] E)‖ * ‖x‖ := by
    simpa [hx] using (A : E →L[𝕜] E).le_opNorm x
  have px := norm_pos_iff.2 hx0
  have pb := norm_pos_iff.2 hb
  rw [mul_div_assoc', div_le_div_iff₀ px pb, cond]
  calc ‖δ‖ * ‖b‖ ≤ (‖(A.symm : E →L[𝕜] E)‖ * ‖β‖) * (‖(A : E →L[𝕜] E)‖ * ‖x‖) :=
        mul_le_mul h1 h2 (norm_nonneg _) (by positivity)
    _ = _ := by ring

/-- Entry 134, **conditioning**, perturbed operator: if `A x = b` and `(A + P) (x + δ) = b`, then
`‖δ‖ / ‖x + δ‖ ≤ cond A · ‖P‖ / ‖A‖`. -/
theorem cond_operator [Nontrivial E] (A : E ≃L[𝕜] E) (P : E →L[𝕜] E) {x δ b : E} (hx : A x = b)
    (h : A (x + δ) + P (x + δ) = b) (hδ : x + δ ≠ 0) :
    ‖δ‖ / ‖x + δ‖ ≤ cond A * (‖P‖ / ‖(A : E →L[𝕜] E)‖) := by
  have hA : 0 < ‖(A : E →L[𝕜] E)‖ := by
    refine (norm_nonneg _).lt_of_ne fun h0 => ?_
    have := one_le_cond A
    rw [cond, ← h0, zero_mul] at this; linarith
  have e : δ = A.symm (-(P (x + δ))) := by
    rw [A.eq_symm_apply, eq_neg_iff_add_eq_zero]
    rw [map_add, hx, add_assoc] at h
    simpa using h
  have h1 : ‖δ‖ ≤ ‖(A.symm : E →L[𝕜] E)‖ * (‖P‖ * ‖x + δ‖) := by
    calc ‖δ‖ = ‖(A.symm : E →L[𝕜] E) (-(P (x + δ)))‖ := by
          conv_lhs => rw [e]
          rfl
      _ ≤ _ := (A.symm : E →L[𝕜] E).le_opNorm _
      _ ≤ _ := by rw [norm_neg]; gcongr; exact P.le_opNorm _
  rw [div_le_iff₀ (norm_pos_iff.2 hδ), cond]
  calc _ ≤ _ := h1
    _ = _ := by field_simp

end Conditioning

/-! ## Stationary iterations and the spectral radius (140, 141, 144) -/

variable {n : Type*} [Fintype n] [DecidableEq n]

/-- The iterates of `xₖ₊₁ = B xₖ + c`. -/
def iter {R : Type*} [Semiring R] (B : Matrix n n R) (c x₀ : n → R) (k : ℕ) : n → R :=
  (fun x => B *ᵥ x + c)^[k] x₀

theorem iter_sub {R : Type*} [CommRing R] {B : Matrix n n R} {c x : n → R}
    (hx : B *ᵥ x + c = x) (x₀ : n → R) (k : ℕ) :
    iter B c x₀ k - x = (B ^ k) *ᵥ (x₀ - x) := by
  induction k with
  | zero => simp [iter]
  | succ k ih =>
    rw [pow_succ', ← mulVec_mulVec, ← ih, mulVec_sub]
    have : iter B c x₀ (k + 1) = B *ᵥ iter B c x₀ k + c := by
      simp only [iter, Function.iterate_succ_apply']
    rw [this]
    conv_lhs => rw [← hx]
    abel

/-- All eigenvalues of `B` have modulus below one. -/
def SpectralLtOne (B : Matrix n n ℂ) : Prop := ∀ μ ∈ spectrum ℂ B, ‖μ‖ < 1

section
attribute [local instance] Matrix.linftyOpNormedRing Matrix.linftyOpNormedAlgebra

theorem spectralLtOne_iff [Nonempty n] (B : Matrix n n ℂ) :
    SpectralLtOne B ↔ spectralRadius ℂ B < 1 := by
  constructor
  · intro h
    have := spectrum.spectralRadius_lt_of_forall_lt (a := B) (r := 1)
      (fun k hk => by
        rw [← ofReal_norm, ENNReal.coe_one, ENNReal.ofReal_lt_one]; exact h k hk)
    simpa using this
  · intro h μ hμ
    have h1 : ‖μ‖ₑ ≤ spectralRadius ℂ B := by
      rw [spectralRadius_eq_of_unital]
      exact le_iSup₂ (f := fun μ (_ : μ ∈ spectrum ℂ B) => ‖μ‖ₑ) μ hμ
    have h2 := h1.trans_lt h
    rwa [← ofReal_norm, ENNReal.ofReal_lt_one] at h2

/-- If all eigenvalues have modulus below one, the powers tend to zero (Gelfand's formula). -/
theorem pow_tendsto_zero {B : Matrix n n ℂ} (h : SpectralLtOne B) :
    Tendsto (fun k => B ^ k) atTop (𝓝 0) := by
  rcases isEmpty_or_nonempty n with hn | hn
  · have : ∀ k, B ^ k = 0 := fun k => by ext i; exact hn.elim i
    simp [this]
  obtain ⟨r, hr, hr1⟩ := exists_between ((spectralLtOne_iff B).1 h)
  have hg := spectrum.pow_norm_pow_one_div_tendsto_nhds_spectralRadius B
  have hr' : r ≠ ⊤ := (hr1.trans ENNReal.one_lt_top).ne
  have hrR : r.toReal < 1 := by
    have := (ENNReal.toReal_lt_toReal hr' ENNReal.one_ne_top).2 hr1; simpa using this
  refine tendsto_zero_iff_norm_tendsto_zero.2 ?_
  refine squeeze_zero' (Eventually.of_forall fun _ => norm_nonneg _) ?_
    (tendsto_pow_atTop_nhds_zero_of_lt_one ENNReal.toReal_nonneg hrR)
  filter_upwards [hg.eventually (gt_mem_nhds hr), eventually_gt_atTop 0] with k hk hk0
  have hk' : (k : ℝ) ≠ 0 := by exact_mod_cast hk0.ne'
  have h1 : ‖B ^ k‖ ^ (1 / k : ℝ) ≤ r.toReal :=
    (ENNReal.ofReal_le_iff_le_toReal hr').1 hk.le
  calc ‖B ^ k‖ = (‖B ^ k‖ ^ (1 / k : ℝ)) ^ k := by
        rw [← Real.rpow_natCast, ← Real.rpow_mul (norm_nonneg _), one_div_mul_cancel hk',
          Real.rpow_one]
    _ ≤ _ := pow_le_pow_left₀ (by positivity) h1 k

end

/-- An eigenvector equation from membership in the spectrum. -/
theorem exists_eigenvector {B : Matrix n n ℂ} {μ : ℂ} (h : μ ∈ spectrum ℂ B) :
    ∃ v ≠ 0, B *ᵥ v = μ • v := by
  rw [← Matrix.spectrum_toLin', ← Module.End.hasEigenvalue_iff_mem_spectrum] at h
  obtain ⟨v, hv⟩ := h.exists_hasEigenvector
  exact ⟨v, hv.2, by simpa using hv.apply_eq_smul⟩

/-- Entries 140, 141, 144, **convergence of stationary iterations**. Let `x = B x + c`. The
iteration `xₖ₊₁ = B xₖ + c` converges to `x` from every starting point if and only if every
eigenvalue of `B` has modulus below one, that is `ρ(B) < 1` (see `spectralLtOne_iff`). -/
theorem iter_tendsto_iff {B : Matrix n n ℂ} {c x : n → ℂ} (hx : B *ᵥ x + c = x) :
    (∀ x₀, Tendsto (iter B c x₀) atTop (𝓝 x)) ↔ SpectralLtOne B := by
  constructor
  · intro h μ hμ
    obtain ⟨v, hv0, hv⟩ := exists_eigenvector hμ
    have hpow : ∀ k : ℕ, (B ^ k) *ᵥ v = μ ^ k • v := fun k => by
      induction k with
      | zero => simp
      | succ k ih => rw [pow_succ, ← mulVec_mulVec, hv, mulVec_smul, ih, smul_smul, pow_succ']
    have h1 : Tendsto (fun k => iter B c (x + v) k - x) atTop (𝓝 0) := by
      simpa using (h (x + v)).sub_const x
    simp only [iter_sub hx, add_sub_cancel_left, hpow] at h1
    obtain ⟨i, hi⟩ := Function.ne_iff.1 hv0
    have h2 : Tendsto (fun k : ℕ => μ ^ k) atTop (𝓝 0) := by
      have := ((continuous_apply i).tendsto _).comp h1
      have h3 := this.mul_const (v i)⁻¹
      have hi' : v i ≠ 0 := hi
      simpa [Function.comp_def, mul_assoc, hi'] using h3
    exact tendsto_pow_atTop_nhds_zero_iff_norm_lt_one.1 h2
  · intro h x₀
    have h1 : Tendsto (fun k => (B ^ k) *ᵥ (x₀ - x)) atTop (𝓝 0) := by
      have hc : Continuous fun M : Matrix n n ℂ => M *ᵥ (x₀ - x) :=
        continuous_id.matrix_mulVec continuous_const
      simpa [Function.comp_def] using (hc.tendsto 0).comp (pow_tendsto_zero h)
    have h2 := h1.add_const x
    simp only [← iter_sub hx, sub_add_cancel, zero_add] at h2
    exact h2

/-- Entry 144, splitting methods: for `A = M - N` with `M` invertible and `A x = b`, the scheme
`M xₖ₊₁ = N xₖ + b` converges to `x` from every start iff `ρ(M⁻¹ N) < 1`. -/
theorem splitting_tendsto_iff {A M N : Matrix n n ℂ} (hA : A = M - N) (hM : IsUnit M.det)
    {x b : n → ℂ} (hx : A *ᵥ x = b) :
    (∀ x₀, Tendsto (iter (M⁻¹ * N) (M⁻¹ *ᵥ b) x₀) atTop (𝓝 x)) ↔ SpectralLtOne (M⁻¹ * N) := by
  refine iter_tendsto_iff ?_
  rw [← hx, hA, sub_mulVec, mulVec_sub, mulVec_mulVec, mulVec_mulVec, nonsing_inv_mul _ hM]
  simp

/-- If `μ M - N` is invertible for every `|μ| ≥ 1`, then `ρ(M⁻¹ N) < 1`. -/
theorem spectralLtOne_of_det {M N : Matrix n n ℂ} (hM : IsUnit M.det)
    (h : ∀ μ : ℂ, 1 ≤ ‖μ‖ → (μ • M - N).det ≠ 0) : SpectralLtOne (M⁻¹ * N) := by
  intro μ hμ
  by_contra hc
  push Not at hc
  obtain ⟨v, hv0, hv⟩ := exists_eigenvector hμ
  apply h μ hc
  refine Matrix.exists_mulVec_eq_zero_iff.1 ⟨v, hv0, ?_⟩
  have := congrArg (M *ᵥ ·) hv
  simp only [mulVec_mulVec, ← mul_assoc, mul_nonsing_inv _ hM, one_mul, mulVec_smul] at this
  rw [sub_mulVec, smul_mulVec, this, sub_self]

/-! ## Jacobi and Gauss-Seidel (138, 139) -/

/-- Strict diagonal dominance by rows. -/
def DiagDominant {𝕜 : Type*} [RCLike 𝕜] (A : Matrix n n 𝕜) : Prop :=
  ∀ i, ∑ j ∈ Finset.univ.erase i, ‖A i j‖ < ‖A i i‖

/-- The Jacobi splitting matrix: the diagonal of `A`. -/
def jacobiM {R : Type*} [Zero R] (A : Matrix n n R) : Matrix n n R := diagonal fun i => A i i

/-- The Gauss-Seidel splitting matrix: the lower triangle of `A`, diagonal included. -/
def seidelM {R : Type*} [Zero R] [LinearOrder n] (A : Matrix n n R) : Matrix n n R :=
  of fun i j => if j ≤ i then A i j else 0

theorem dominant_perturb {A T : Matrix n n ℂ} (hA : DiagDominant A) {μ : ℂ} (hμ : 1 ≤ ‖μ‖)
    (hd : ∀ i, T i i = μ * A i i) (ho : ∀ i j, j ≠ i → ‖T i j‖ ≤ ‖μ‖ * ‖A i j‖) : T.det ≠ 0 := by
  refine det_ne_zero_of_sum_row_lt_diag fun i => ?_
  rw [hd, norm_mul]
  calc _ ≤ ∑ j ∈ Finset.univ.erase i, ‖μ‖ * ‖A i j‖ :=
        Finset.sum_le_sum fun j hj => ho i j (Finset.ne_of_mem_erase hj)
    _ = ‖μ‖ * ∑ j ∈ Finset.univ.erase i, ‖A i j‖ := (Finset.mul_sum _ _ _).symm
    _ < _ := mul_lt_mul_of_pos_left (hA i) (by linarith)

theorem diag_ne_zero {𝕜 : Type*} [RCLike 𝕜] {A : Matrix n n 𝕜} (hA : DiagDominant A) (i : n) :
    A i i ≠ 0 :=
  norm_pos_iff.1 ((Finset.sum_nonneg fun _ _ => norm_nonneg _).trans_lt (hA i))

/-- Entry 138, **Jacobi's method** converges from every starting point to the solution of
`A x = b` when `A` is strictly diagonally dominant. One step reads
`xₖ₊₁ = D⁻¹ ((D - A) xₖ + b)`; see `jacobi_step` for the coordinate form. -/
theorem jacobi_tendsto {A : Matrix n n ℂ} (hA : DiagDominant A) {x b : n → ℂ} (hx : A *ᵥ x = b)
    (x₀ : n → ℂ) :
    Tendsto (iter ((jacobiM A)⁻¹ * (jacobiM A - A)) ((jacobiM A)⁻¹ *ᵥ b) x₀) atTop (𝓝 x) := by
  have hM : IsUnit (jacobiM A).det := by
    rw [jacobiM, det_diagonal, isUnit_iff_ne_zero]
    exact Finset.prod_ne_zero_iff.2 fun i _ => diag_ne_zero hA i
  refine (splitting_tendsto_iff (by abel) hM hx).2 (spectralLtOne_of_det hM fun μ hμ => ?_) x₀
  refine dominant_perturb hA hμ (fun i => by simp [jacobiM]) fun i j hij => ?_
  simp only [jacobiM, Matrix.sub_apply, Matrix.smul_apply, diagonal_apply_ne _ hij.symm, smul_zero, zero_sub,
    neg_neg]
  exact le_mul_of_one_le_left (norm_nonneg _) hμ

/-- Entry 139, **the Gauss-Seidel method** converges from every starting point to the solution of
`A x = b` when `A` is strictly diagonally dominant. One step solves
`(D + L) xₖ₊₁ = -U xₖ + b`; see `seidel_step` for the coordinate form. -/
theorem seidel_tendsto [LinearOrder n] {A : Matrix n n ℂ} (hA : DiagDominant A) {x b : n → ℂ}
    (hx : A *ᵥ x = b) (x₀ : n → ℂ) :
    Tendsto (iter ((seidelM A)⁻¹ * (seidelM A - A)) ((seidelM A)⁻¹ *ᵥ b) x₀) atTop (𝓝 x) := by
  have hM : IsUnit (seidelM A).det := by
    rw [isUnit_iff_ne_zero]
    refine dominant_perturb (μ := 1) hA (by simp) (fun i => by simp [seidelM]) fun i j _ => ?_
    simp only [seidelM, of_apply]; split_ifs <;> simp
  refine (splitting_tendsto_iff (by abel) hM hx).2 (spectralLtOne_of_det hM fun μ hμ => ?_) x₀
  refine dominant_perturb hA hμ (fun i => by simp [seidelM]) fun i j hij => ?_
  simp only [seidelM, Matrix.sub_apply, Matrix.smul_apply, of_apply]
  split_ifs
  · simp
  · simpa using le_mul_of_one_le_left (norm_nonneg (A i j)) hμ

theorem split_step {M A : Matrix n n ℂ} (hM : IsUnit M.det) (b y : n → ℂ) :
    M *ᵥ ((M⁻¹ * (M - A)) *ᵥ y + M⁻¹ *ᵥ b) = (M - A) *ᵥ y + b := by
  rw [mulVec_add, mulVec_mulVec, mulVec_mulVec, ← mul_assoc, mul_nonsing_inv _ hM, one_mul,
    one_mulVec]

/-- The usual coordinate form of a Jacobi step: `aᵢᵢ x'ᵢ = bᵢ - ∑_{j ≠ i} aᵢⱼ xⱼ`. -/
theorem jacobi_step {A : Matrix n n ℂ} (hA : ∀ i, A i i ≠ 0) (b y : n → ℂ) (i : n) :
    A i i * ((((jacobiM A)⁻¹ * (jacobiM A - A)) *ᵥ y + (jacobiM A)⁻¹ *ᵥ b) i) =
      b i - ∑ j ∈ Finset.univ.erase i, A i j * y j := by
  have hM : IsUnit (jacobiM A).det := by
    rw [jacobiM, det_diagonal, isUnit_iff_ne_zero]
    exact Finset.prod_ne_zero_iff.2 fun i _ => hA i
  have := congrFun (split_step hM b y (A := A)) i
  rw [jacobiM, mulVec_diagonal] at this
  rw [jacobiM, this, sub_mulVec, Pi.add_apply, Pi.sub_apply, mulVec_diagonal, mulVec, dotProduct,
    ← Finset.add_sum_erase _ _ (Finset.mem_univ i)]
  ring

/-- The usual coordinate form of a Gauss-Seidel step:
`∑_{j ≤ i} aᵢⱼ x'ⱼ = bᵢ - ∑_{j > i} aᵢⱼ xⱼ`. -/
theorem seidel_step [LinearOrder n] {A : Matrix n n ℂ} (hM : IsUnit (seidelM A).det)
    (b y : n → ℂ) (i : n) :
    ∑ j with j ≤ i, A i j * (((seidelM A)⁻¹ * (seidelM A - A)) *ᵥ y + (seidelM A)⁻¹ *ᵥ b) j =
      b i - ∑ j with i < j, A i j * y j := by
  have := congrFun (split_step hM b y (A := A)) i
  generalize ((seidelM A)⁻¹ * (seidelM A - A)) *ᵥ y + (seidelM A)⁻¹ *ᵥ b = z at this ⊢
  simp only [mulVec, dotProduct, Pi.add_apply, Matrix.sub_apply, seidelM, of_apply, ite_mul, zero_mul] at this
  rw [Finset.sum_filter, this, Finset.sum_filter, add_comm, sub_eq_add_neg, ← Finset.sum_neg_distrib]
  congr 1
  refine Finset.sum_congr rfl fun j _ => ?_
  rcases le_or_gt j i with h | h
  · simp [h, not_lt.2 h]
  · simp [h, not_le.2 h]

/-! ### Real systems

The iterations above are stated over `ℂ` because the criterion speaks of complex eigenvalues.
For real data the real iterates embed in the complex ones, so the convergence results transfer. -/

theorem inv_map {M : Matrix n n ℝ} (hM : IsUnit M.det) :
    (M.map Complex.ofRealHom)⁻¹ = M⁻¹.map Complex.ofRealHom := by
  refine inv_eq_left_inv ?_
  rw [← Matrix.map_mul, nonsing_inv_mul _ hM]
  exact Matrix.map_one _ (map_zero _) (map_one _)

theorem iter_map (B : Matrix n n ℝ) (c x₀ : n → ℝ) (k : ℕ) :
    Complex.ofRealHom ∘ iter B c x₀ k =
      iter (B.map Complex.ofRealHom) (Complex.ofRealHom ∘ c) (Complex.ofRealHom ∘ x₀) k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    simp only [iter, Function.iterate_succ_apply'] at ih ⊢
    rw [← ih]
    funext i
    simp only [Function.comp_apply, Pi.add_apply, map_add, RingHom.map_mulVec]

theorem tendsto_of_ofReal {u : ℕ → n → ℝ} {x : n → ℝ}
    (h : Tendsto (fun k => Complex.ofRealHom ∘ u k) atTop (𝓝 (Complex.ofRealHom ∘ x))) :
    Tendsto u atTop (𝓝 x) := by
  rw [tendsto_pi_nhds] at h ⊢
  intro i
  have := (Complex.continuous_re.tendsto _).comp (h i)
  simpa [Function.comp_def] using this

theorem dominant_map {A : Matrix n n ℝ} (hA : DiagDominant A) :
    DiagDominant (A.map Complex.ofRealHom) := fun i => by simpa using hA i

theorem mulVec_map {A : Matrix n n ℝ} {x b : n → ℝ} (hx : A *ᵥ x = b) :
    A.map Complex.ofRealHom *ᵥ (Complex.ofRealHom ∘ x) = Complex.ofRealHom ∘ b := by
  funext i
  rw [← hx, Function.comp_apply, RingHom.map_mulVec]

/-- Entry 138, Jacobi's method for a real strictly diagonally dominant system. -/
theorem jacobi_tendsto_real {A : Matrix n n ℝ} (hA : DiagDominant A) {x b : n → ℝ}
    (hx : A *ᵥ x = b) (x₀ : n → ℝ) :
    Tendsto (iter ((jacobiM A)⁻¹ * (jacobiM A - A)) ((jacobiM A)⁻¹ *ᵥ b) x₀) atTop (𝓝 x) := by
  have hM : IsUnit (jacobiM A).det := by
    rw [jacobiM, det_diagonal, isUnit_iff_ne_zero]
    exact Finset.prod_ne_zero_iff.2 fun i _ => diag_ne_zero hA i
  refine tendsto_of_ofReal ?_
  have e : (jacobiM A).map Complex.ofRealHom = jacobiM (A.map Complex.ofRealHom) := by
    ext i j; by_cases h : i = j <;> simp [jacobiM, diagonal_apply, h]
  have := jacobi_tendsto (dominant_map hA) (mulVec_map hx) (Complex.ofRealHom ∘ x₀)
  simp only [iter_map, Matrix.map_mul, ← inv_map hM, e,
    Matrix.map_sub _ (map_sub Complex.ofRealHom)]
  convert this using 2
  rw [← mulVec_map rfl, ← inv_map hM, e]

/-- Entry 139, the Gauss-Seidel method for a real strictly diagonally dominant system. -/
theorem seidel_tendsto_real [LinearOrder n] {A : Matrix n n ℝ} (hA : DiagDominant A) {x b : n → ℝ}
    (hx : A *ᵥ x = b) (x₀ : n → ℝ) :
    Tendsto (iter ((seidelM A)⁻¹ * (seidelM A - A)) ((seidelM A)⁻¹ *ᵥ b) x₀) atTop (𝓝 x) := by
  have e : (seidelM A).map Complex.ofRealHom = seidelM (A.map Complex.ofRealHom) := by
    ext i j; by_cases h : j ≤ i <;> simp [seidelM, h]
  have hM : IsUnit (seidelM A).det := by
    have h : (seidelM (A.map Complex.ofRealHom)).det ≠ 0 := by
      refine dominant_perturb (μ := 1) (dominant_map hA) (by simp) (fun i => by simp [seidelM])
        fun i j _ => ?_
      simp only [seidelM, of_apply]; split_ifs <;> simp
    rw [← e] at h
    rw [isUnit_iff_ne_zero]
    intro h0
    apply h
    have := (RingHom.map_det Complex.ofRealHom (seidelM A)).symm
    rw [h0, map_zero] at this
    exact this
  refine tendsto_of_ofReal ?_
  have := seidel_tendsto (dominant_map hA) (mulVec_map hx) (Complex.ofRealHom ∘ x₀)
  simp only [iter_map, Matrix.map_mul, ← inv_map hM, e,
    Matrix.map_sub _ (map_sub Complex.ofRealHom)]
  convert this using 2
  rw [← mulVec_map rfl, ← inv_map hM, e]

/-! ## Power method (145, 146) -/

/-- Entries 145 and 146, **the power method** for eigenvalues. Let `T` have an eigenbasis `b` with
eigenvalues `μ`, one of them, `μ i₀`, strictly dominant in modulus, and let `x` have a nonzero
`i₀` coordinate. Then the rescaled iterates converge to a nonzero eigenvector for `μ i₀`, and the
growth factors `‖Tᵏ⁺¹ x‖ / ‖Tᵏ x‖` converge to `|μ i₀|`. -/
theorem power_method {𝕜 E ι : Type*} [RCLike 𝕜] [NormedAddCommGroup E] [NormedSpace 𝕜 E]
    [Fintype ι] (T : E →ₗ[𝕜] E) (b : Module.Basis ι 𝕜 E) {μ : ι → 𝕜} (hT : ∀ i, T (b i) = μ i • b i)
    {i₀ : ι} (hdom : ∀ i ≠ i₀, ‖μ i‖ < ‖μ i₀‖) (h0 : μ i₀ ≠ 0) {x : E} (hx : b.repr x i₀ ≠ 0) :
    Tendsto (fun k : ℕ => (μ i₀ ^ k)⁻¹ • (T ^ k) x) atTop (𝓝 (b.repr x i₀ • b i₀)) ∧
    T (b.repr x i₀ • b i₀) = μ i₀ • (b.repr x i₀ • b i₀) ∧ b.repr x i₀ • b i₀ ≠ 0 ∧
    Tendsto (fun k : ℕ => ‖(T ^ (k + 1)) x‖ / ‖(T ^ k) x‖) atTop (𝓝 ‖μ i₀‖) := by
  classical
  have hpow : ∀ (k : ℕ) i, (T ^ k) (b i) = μ i ^ k • b i := fun k i => by
    induction k with
    | zero => simp
    | succ k ih => rw [pow_succ', mul_apply_eq_comp, ih, map_smul, hT, smul_smul, pow_succ]
  have hexp : ∀ k : ℕ, (μ i₀ ^ k)⁻¹ • (T ^ k) x =
      ∑ i, ((μ i / μ i₀) ^ k * b.repr x i) • b i := fun k => by
    conv_lhs => rw [← b.sum_repr x]
    rw [map_sum, Finset.smul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [map_smul, hpow, smul_smul, smul_smul, div_pow]
    congr 1; field_simp
  have hlim : Tendsto (fun k : ℕ => (μ i₀ ^ k)⁻¹ • (T ^ k) x) atTop (𝓝 (b.repr x i₀ • b i₀)) := by
    have e : b.repr x i₀ • b i₀ = ∑ i, ((if i = i₀ then 1 else 0) * b.repr x i) • b i := by
      simp [Finset.sum_ite_eq']
    simp only [hexp]; rw [e]
    refine tendsto_finsetSum _ fun i _ => Tendsto.smul_const (Tendsto.mul_const _ ?_) _
    split_ifs with h
    · subst h; refine tendsto_const_nhds.congr fun k => ?_; rw [div_self h0, one_pow]
    · refine tendsto_pow_atTop_nhds_zero_of_norm_lt_one ?_
      rw [norm_div, div_lt_one (norm_pos_iff.2 h0)]; exact hdom i h
  have hne : b.repr x i₀ • b i₀ ≠ 0 := smul_ne_zero hx (b.ne_zero i₀)
  refine ⟨hlim, by rw [map_smul, hT, smul_comm], hne, ?_⟩
  have h1 := hlim.norm
  have h2 := (h1.comp (tendsto_add_atTop_nat 1)).div h1 (norm_ne_zero_iff.2 hne)
  have h3 := h2.const_mul ‖μ i₀‖
  rw [div_self (norm_ne_zero_iff.2 hne), mul_one] at h3
  refine h3.congr fun k => ?_
  have hp : ‖μ i₀‖ ≠ 0 := norm_ne_zero_iff.2 h0
  simp only [Function.comp, Pi.div_apply, norm_smul, norm_inv, norm_pow]
  rw [pow_succ]; field_simp

/-- The normalised power iteration `xₖ₊₁ = T xₖ / ‖T xₖ‖`, which uses no unknown quantity. -/
noncomputable def powerIter {𝕜 E : Type*} [RCLike 𝕜] [NormedAddCommGroup E] [NormedSpace 𝕜 E]
    (T : E →ₗ[𝕜] E) (x : E) (k : ℕ) : E := (fun y => ((‖T y‖ : 𝕜))⁻¹ • T y)^[k] x

/-- Entries 145 and 146, **the power method as it is run**. Under the hypotheses of `power_method`,
the normalised iterates satisfy `T xₖ - μ xₖ → 0`, so they become unit eigenvectors in the limit,
and for every continuous linear form `φ` not vanishing on the dominant eigenvector (for instance a
coordinate) the computable quotients `φ (T xₖ) / φ xₖ` converge to the eigenvalue `μ i₀` itself. -/
theorem power_method_normalised {𝕜 E ι : Type*} [RCLike 𝕜] [NormedAddCommGroup E] [NormedSpace 𝕜 E]
    [Fintype ι] (T : E →ₗ[𝕜] E) (b : Module.Basis ι 𝕜 E) {μ : ι → 𝕜} (hT : ∀ i, T (b i) = μ i • b i)
    {i₀ : ι} (hdom : ∀ i ≠ i₀, ‖μ i‖ < ‖μ i₀‖) (h0 : μ i₀ ≠ 0) {x : E} (hx : b.repr x i₀ ≠ 0) :
    (∀ k, 0 < k → ‖powerIter T x k‖ = 1) ∧
    Tendsto (fun k => T (powerIter T x k) - μ i₀ • powerIter T x k) atTop (𝓝 0) ∧
    ∀ φ : E →L[𝕜] 𝕜, φ (b i₀) ≠ 0 →
      Tendsto (fun k => φ (T (powerIter T x k)) / φ (powerIter T x k)) atTop (𝓝 (μ i₀)) := by
  obtain ⟨hlim, -, hne, -⟩ := power_method T b hT hdom h0 hx
  -- no iterate vanishes, because the dominant coordinate survives
  have hcoord : ∀ k : ℕ, b.repr ((T ^ k) x) i₀ = μ i₀ ^ k * b.repr x i₀ := fun k => by
    have h1 : b.coord i₀ ∘ₗ T = μ i₀ • b.coord i₀ := b.ext fun i => by
      by_cases h : i = i₀
      · subst h; simp [hT]
      · simp [hT, h]
    have h2 : ∀ y, b.repr (T y) i₀ = μ i₀ * b.repr y i₀ := fun y => LinearMap.congr_fun h1 y
    induction k with
    | zero => simp
    | succ k ih => rw [pow_succ', mul_apply_eq_comp, h2, ih, pow_succ']; ring
  have hTk : ∀ k : ℕ, (T ^ k) x ≠ 0 := fun k h => by
    have := hcoord k
    rw [h] at this
    simp only [map_zero, Finsupp.coe_zero, Pi.zero_apply] at this
    exact mul_ne_zero (pow_ne_zero k h0) hx this.symm
  have hx0 : x ≠ 0 := by simpa using hTk 0
  have hiter : ∀ k : ℕ, ∃ c : 𝕜, c ≠ 0 ∧ powerIter T x k = c • (T ^ k) x ∧
      (0 < k → ‖powerIter T x k‖ = 1) := fun k => by
    induction k with
    | zero => exact ⟨1, one_ne_zero, by simp [powerIter], by simp⟩
    | succ k ih =>
      obtain ⟨c, hc, h, -⟩ := ih
      have hs : powerIter T x (k + 1) =
          ((‖T (powerIter T x k)‖ : 𝕜))⁻¹ • T (powerIter T x k) := by
        simp only [powerIter, Function.iterate_succ_apply']
      have hT' : T (powerIter T x k) = c • (T ^ (k + 1)) x := by
        rw [h, map_smul, pow_succ', mul_apply_eq_comp]
      have hn : T (powerIter T x k) ≠ 0 := by rw [hT']; exact smul_ne_zero hc (hTk _)
      have hn' : ((‖T (powerIter T x k)‖ : ℝ) : 𝕜) ≠ 0 := by
        exact_mod_cast norm_ne_zero_iff.2 hn
      refine ⟨((‖T (powerIter T x k)‖ : 𝕜))⁻¹ * c, mul_ne_zero (inv_ne_zero hn') hc,
        by rw [hs, ← smul_smul, ← hT'], fun _ => ?_⟩
      rw [hs, norm_smul, norm_inv, RCLike.norm_ofReal, abs_norm,
        inv_mul_cancel₀ (norm_ne_zero_iff.2 hn)]
  set L := b.repr x i₀ • b i₀ with hL
  let y : ℕ → E := fun k => (μ i₀ ^ k)⁻¹ • (T ^ k) x
  have hy : Tendsto y atTop (𝓝 L) := hlim
  have hTy : Tendsto (fun k => T (y k)) atTop (𝓝 (μ i₀ • L)) := by
    have h1 := (hlim.comp (tendsto_add_atTop_nat 1)).const_smul (μ i₀)
    refine h1.congr fun k => ?_
    simp only [Function.comp, y, map_smul, smul_smul]
    rw [pow_succ' T, mul_apply_eq_comp, pow_succ]
    congr 1; field_simp
  have hyne : ∀ k, y k ≠ 0 := fun k => smul_ne_zero (inv_ne_zero (pow_ne_zero k h0)) (hTk k)
  have hpy : ∀ k, ∃ c : 𝕜, c ≠ 0 ∧ powerIter T x k = c • y k := fun k => by
    obtain ⟨c, hc, h, -⟩ := hiter k
    refine ⟨c * μ i₀ ^ k, mul_ne_zero hc (pow_ne_zero k h0), ?_⟩
    rw [h, smul_smul, mul_assoc, mul_inv_cancel₀ (pow_ne_zero k h0), mul_one]
  clear_value y
  refine ⟨fun k hk => (hiter k).choose_spec.2.2 hk, ?_, fun φ hφ => ?_⟩
  · rw [tendsto_zero_iff_norm_tendsto_zero]
    have h1 : Tendsto (fun k => ‖T (y k) - μ i₀ • y k‖ / ‖y k‖) atTop (𝓝 0) := by
      have := ((hTy.sub (hy.const_smul (μ i₀))).norm).div hy.norm (norm_ne_zero_iff.2 hne)
      simpa [Pi.div_def] using this
    refine h1.congr' ?_
    filter_upwards [eventually_gt_atTop 0] with k hk
    obtain ⟨c, hc, h⟩ := hpy k
    have hone := (hiter k).choose_spec.2.2 hk
    rw [h, norm_smul] at hone
    rw [h, T.map_smul c (y k), smul_comm (μ i₀) c, ← smul_sub, norm_smul,
      div_eq_iff (norm_ne_zero_iff.2 (hyne k))]
    linear_combination (-‖T (y k) - μ i₀ • y k‖) * hone
  · have hφL : φ L ≠ 0 := by rw [hL, map_smul, smul_eq_mul]; exact mul_ne_zero hx hφ
    have h1 := ((φ.continuous.tendsto _).comp hTy).div ((φ.continuous.tendsto _).comp hy) hφL
    rw [map_smul, smul_eq_mul, mul_div_cancel_right₀ _ hφL] at h1
    refine h1.congr fun k => ?_
    obtain ⟨c, hc, h⟩ := hpy k
    simp only [Function.comp, Pi.div_apply, h, map_smul, smul_eq_mul]
    rw [mul_div_mul_left _ _ hc]

end Undergrad.Iterative
