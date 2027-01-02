import Mathlib

/-! # Gaussian elimination, LU, singular values, discrete Laplacian (136, 137, 142, 143) -/

namespace Undergrad.Factorization

open Matrix Finset

/-! ## Gaussian elimination with pivoting (136) and LU (137) -/

section LU

variable {K : Type*} [Field K]

/-- Lower triangular with ones on the diagonal. -/
def UnitLower {n : ℕ} (L : Matrix (Fin n) (Fin n) K) : Prop :=
  (∀ i j, i < j → L i j = 0) ∧ ∀ i, L i i = 1

/-- Upper triangular. -/
def Upper {n : ℕ} (U : Matrix (Fin n) (Fin n) K) : Prop := ∀ i j, j < i → U i j = 0

theorem UnitLower.det {n : ℕ} {L : Matrix (Fin n) (Fin n) K} (h : UnitLower L) : L.det = 1 := by
  rw [det_of_isLowerTriangular L (fun i j hij => h.1 i j hij)]
  exact Finset.prod_eq_one fun i _ => h.2 i

theorem Upper.det {n : ℕ} {U : Matrix (Fin n) (Fin n) K} (h : Upper U) :
    U.det = ∏ i, U i i :=
  det_of_isUpperTriangular (fun i j hij => h i j hij)

/-- Entry 136, **Gauss's pivot**: after a permutation `σ` of the rows, every square matrix over a
field factors as a unit lower triangular matrix (the elimination steps) times an upper
triangular one. -/
theorem gauss_pivot : ∀ {n : ℕ} (A : Matrix (Fin n) (Fin n) K),
    ∃ (σ : Equiv.Perm (Fin n)) (L U : Matrix (Fin n) (Fin n) K),
      UnitLower L ∧ Upper U ∧ A.submatrix σ id = L * U
  | 0, _ => ⟨1, 1, 1, ⟨fun i => i.elim0, fun i => i.elim0⟩, fun i => i.elim0,
      by ext i; exact i.elim0⟩
  | n + 1, A => by
    -- choose the pivot row
    obtain ⟨p, hp⟩ : ∃ p, A p 0 = 0 → ∀ i, A i 0 = 0 := by
      by_cases h : ∃ p, A p 0 ≠ 0
      · obtain ⟨p, hp⟩ := h; exact ⟨p, fun h => absurd h hp⟩
      · push Not at h; exact ⟨0, fun _ => h⟩
    let τ : Equiv.Perm (Fin (n + 1)) := Equiv.swap 0 p
    let B := A.submatrix τ id
    have hB0 : B 0 0 = A p 0 := by simp [B, τ]
    let l : Fin n → K := fun i => B i.succ 0 / B 0 0
    have hl : ∀ i, B i.succ 0 = l i * B 0 0 := fun i => by
      by_cases h : B 0 0 = 0
      · rw [h, mul_zero]; exact hp (hB0 ▸ h) _
      · simp [l, h]
    -- eliminate the first column and recurse
    obtain ⟨σ', L', U', hL', hU', h'⟩ :=
      gauss_pivot (of fun i j : Fin n => B i.succ j.succ - l i * B 0 j.succ)
    let σ₁ : Equiv.Perm (Fin (n + 1)) := Equiv.Perm.decomposeFin.symm (0, σ')
    have hσ0 : σ₁ 0 = 0 := by simp [σ₁]
    have hσs : ∀ i : Fin n, σ₁ i.succ = (σ' i).succ := fun i => by simp [σ₁]
    refine ⟨σ₁.trans τ,
      of fun i j => Fin.cases (Fin.cases 1 (fun _ => 0) j)
        (fun i' => Fin.cases (l (σ' i')) (fun j' => L' i' j') j) i,
      of fun i j => Fin.cases (B 0 j) (fun i' => Fin.cases 0 (fun j' => U' i' j') j) i,
      ⟨?_, ?_⟩, ?_, ?_⟩
    · intro i j hij
      induction i using Fin.cases with
      | zero => induction j using Fin.cases with
        | zero => exact absurd hij (lt_irrefl _)
        | succ j => simp
      | succ i => induction j using Fin.cases with
        | zero => exact absurd hij (Fin.not_lt_zero _)
        | succ j => simpa using hL'.1 i j (Fin.succ_lt_succ_iff.1 hij)
    · intro i
      induction i using Fin.cases with
      | zero => simp
      | succ i => simpa using hL'.2 i
    · intro i j hij
      induction i using Fin.cases with
      | zero => exact absurd hij (Fin.not_lt_zero _)
      | succ i => induction j using Fin.cases with
        | zero => simp
        | succ j => simpa using hU' i j (Fin.succ_lt_succ_iff.1 hij)
    · ext i j
      have hA : (A.submatrix (σ₁.trans τ) id) i j = B (σ₁ i) j := rfl
      rw [hA, Matrix.mul_apply, Fin.sum_univ_succ]
      induction i using Fin.cases with
      | zero => simp [hσ0]
      | succ i =>
        rw [hσs]
        induction j using Fin.cases with
        | zero => simp [hl]
        | succ j =>
          have := congrFun (congrFun h' i) j
          simp only [submatrix_apply, of_apply, id, Matrix.mul_apply] at this
          simp only [of_apply, Fin.cases_succ, Fin.cases_zero]
          rw [← this]; ring

/-- Entry 136, solving a system by the pivot method: `A x = b` iff `x` solves the triangular
systems `L y = P b`, `U x = y`. -/
theorem gauss_solve {n : ℕ} {A L U : Matrix (Fin n) (Fin n) K} {σ : Equiv.Perm (Fin n)}
    (h : A.submatrix σ id = L * U) (x b : Fin n → K) :
    A *ᵥ x = b ↔ ∃ y, L *ᵥ y = b ∘ σ ∧ U *ᵥ x = y := by
  have e : (A *ᵥ x) ∘ σ = L *ᵥ (U *ᵥ x) := by rw [mulVec_mulVec, ← h]; rfl
  constructor
  · rintro rfl; exact ⟨_, e.symm, rfl⟩
  · rintro ⟨y, hy, rfl⟩
    rw [← e] at hy
    funext i
    simpa using congrFun hy (σ.symm i)

/-- Entry 136, the determinant read off the pivots. -/
theorem gauss_det {n : ℕ} {A L U : Matrix (Fin n) (Fin n) K} {σ : Equiv.Perm (Fin n)}
    (hL : UnitLower L) (hU : Upper U) (h : A.submatrix σ id = L * U) :
    (Equiv.Perm.sign σ : K) * A.det = ∏ i, U i i := by
  have := congrArg Matrix.det h
  rwa [det_permute, det_mul, hL.det, one_mul, hU.det] at this

/-- The leading principal `k × k` block. -/
def leading {n : ℕ} (A : Matrix (Fin n) (Fin n) K) (k : ℕ) (hk : k ≤ n) :
    Matrix (Fin k) (Fin k) K := A.submatrix (Fin.castLE hk) (Fin.castLE hk)

theorem lu_exists : ∀ {n : ℕ} (A : Matrix (Fin n) (Fin n) K)
    (_ : ∀ k (hk : k < n), (leading A k hk.le).det ≠ 0),
    ∃ L U : Matrix (Fin n) (Fin n) K, UnitLower L ∧ Upper U ∧ A = L * U
  | 0, _, _ => ⟨1, 1, ⟨fun i => i.elim0, fun i => i.elim0⟩, fun i => i.elim0,
      by ext i; exact i.elim0⟩
  | n + 1, A, hA => by
    let A' : Matrix (Fin n) (Fin n) K := A.submatrix Fin.castSucc Fin.castSucc
    obtain ⟨L', U', hL', hU', h'⟩ := lu_exists A' (fun k hk => hA k (by omega))
    have hdet : (L' * U').det ≠ 0 := by rw [← h']; exact hA n (by omega)
    rw [det_mul] at hdet
    have hLu : IsUnit L'.det := isUnit_iff_ne_zero.2 (left_ne_zero_of_mul hdet)
    have hUu : IsUnit U'.det := isUnit_iff_ne_zero.2 (right_ne_zero_of_mul hdet)
    let u : Fin n → K := L'⁻¹ *ᵥ fun i => A i.castSucc (Fin.last n)
    let l : Fin n → K := (fun j => A (Fin.last n) j.castSucc) ᵥ* U'⁻¹
    have hu : L' *ᵥ u = fun i => A i.castSucc (Fin.last n) := by
      simp only [u]; rw [mulVec_mulVec, mul_nonsing_inv _ hLu, one_mulVec]
    have hl : l ᵥ* U' = fun j => A (Fin.last n) j.castSucc := by
      simp only [l]; rw [vecMul_vecMul, nonsing_inv_mul _ hUu, vecMul_one]
    refine ⟨of fun i j => Fin.lastCases (Fin.lastCases 1 (fun j' => l j') j)
        (fun i' => Fin.lastCases 0 (fun j' => L' i' j') j) i,
      of fun i j => Fin.lastCases (Fin.lastCases (A (Fin.last n) (Fin.last n) - l ⬝ᵥ u)
        (fun _ => 0) j) (fun i' => Fin.lastCases (u i') (fun j' => U' i' j') j) i,
      ⟨?_, ?_⟩, ?_, ?_⟩
    · intro i j hij
      induction i using Fin.lastCases with
      | last => exact absurd hij (not_lt.2 (Fin.le_last _))
      | cast i => induction j using Fin.lastCases with
        | last => simp
        | cast j => simpa using hL'.1 i j (by simpa using hij)
    · intro i
      induction i using Fin.lastCases with
      | last => simp
      | cast i => simpa using hL'.2 i
    · intro i j hij
      induction j using Fin.lastCases with
      | last => exact absurd hij (not_lt.2 (Fin.le_last _))
      | cast j => induction i using Fin.lastCases with
        | last => simp
        | cast i => simpa using hU' i j (by simpa using hij)
    · ext i j
      rw [Matrix.mul_apply, Fin.sum_univ_castSucc]
      induction i using Fin.lastCases with
      | last => induction j using Fin.lastCases with
        | last => simp [dotProduct]
        | cast j => simpa [vecMul, dotProduct] using (congrFun hl j).symm
      | cast i => induction j using Fin.lastCases with
        | last => simpa [mulVec, dotProduct] using (congrFun hu i).symm
        | cast j => simpa [Matrix.mul_apply, A'] using congrFun (congrFun h' i) j

/-- Entry 137, **LU decomposition**. If all leading principal minors of `A` are nonzero, `A = L U`
for exactly one unit lower triangular `L` and upper triangular `U`. -/
theorem lu_decomposition {n : ℕ} (A : Matrix (Fin n) (Fin n) K)
    (hA : ∀ k (hk : k ≤ n), (leading A k hk).det ≠ 0) :
    ∃! p : Matrix (Fin n) (Fin n) K × Matrix (Fin n) (Fin n) K,
      UnitLower p.1 ∧ Upper p.2 ∧ A = p.1 * p.2 := by
  obtain ⟨L, U, hL, hU, h⟩ := lu_exists A fun k hk => hA k hk.le
  refine ⟨(L, U), ⟨hL, hU, h⟩, ?_⟩
  rintro ⟨L₁, U₁⟩ ⟨hL₁, hU₁, h₁⟩
  simp only at hL₁ hU₁ h₁
  have hAd : A.det ≠ 0 := hA n le_rfl
  have uL : IsUnit L.det := by rw [hL.det]; exact isUnit_one
  have uL₁ : IsUnit L₁.det := by rw [hL₁.det]; exact isUnit_one
  have uU : IsUnit U.det := by
    rw [h, det_mul] at hAd; exact isUnit_iff_ne_zero.2 (right_ne_zero_of_mul hAd)
  letI := invertibleOfIsUnitDet L uL
  letI := invertibleOfIsUnitDet U uU
  -- D = L⁻¹ L₁ = U U₁⁻¹ is both lower and upper triangular
  have low : (L⁻¹ * L₁).IsLowerTriangular :=
    BlockTriangular.mul (blockTriangular_inv_of_blockTriangular (fun i j hij => hL.1 i j hij))
      (fun i j hij => hL₁.1 i j hij)
  have eq1 : L⁻¹ * L₁ * U₁ = U := by
    rw [mul_assoc, ← h₁, h, ← mul_assoc, nonsing_inv_mul _ uL, one_mul]
  have uU₁ : IsUnit U₁.det := by
    rw [h₁, det_mul] at hAd; exact isUnit_iff_ne_zero.2 (right_ne_zero_of_mul hAd)
  letI := invertibleOfIsUnitDet U₁ uU₁
  have eq2 : L⁻¹ * L₁ = U * U₁⁻¹ := by
    rw [← eq1, mul_assoc, mul_nonsing_inv _ uU₁, mul_one]
  have up : (L⁻¹ * L₁).IsUpperTriangular := by
    rw [eq2]
    exact BlockTriangular.mul (fun i j hij => hU i j hij)
      (blockTriangular_inv_of_blockTriangular (fun i j hij => hU₁ i j hij))
  have eq3 : L₁ = L * (L⁻¹ * L₁) := by rw [← mul_assoc, mul_nonsing_inv _ uL, one_mul]
  have hD : L⁻¹ * L₁ = 1 := by
    ext i j
    rcases lt_trichotomy i j with hij | rfl | hij
    · rw [one_apply_ne hij.ne]; exact low hij
    · rw [one_apply_eq]
      have := congrFun (congrFun eq3 i) i
      rw [hL₁.2, Matrix.mul_apply, Finset.sum_eq_single i, hL.2, one_mul] at this
      · exact this.symm
      · intro k _ hk
        rcases lt_or_gt_of_ne hk with hk | hk
        · rw [show (L⁻¹ * L₁) k i = 0 from low hk, mul_zero]
        · rw [hL.1 i k hk, zero_mul]
      · simp
    · rw [one_apply_ne hij.ne']; exact up hij
  rw [hD, mul_one] at eq3
  rw [hD, one_mul] at eq1
  exact Prod.ext eq3 eq1

end LU

/-! ## Singular value decomposition (142) -/

section SVD

open Module InnerProductSpace

variable {𝕜 : Type*} [RCLike 𝕜]

/-- Entry 142, **singular value decomposition** of a linear map between finite-dimensional inner
product spaces: there are orthonormal bases `v`, `u` with `T vᵢ = σᵢ uᵢ`, where the
`σᵢ ≥ 0` are Mathlib's decreasing singular values, and `T vᵢ = 0` when `uᵢ` does not exist. -/
theorem svd_map {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace 𝕜 E]
    [FiniteDimensional 𝕜 E] [NormedAddCommGroup F] [InnerProductSpace 𝕜 F] [FiniteDimensional 𝕜 F]
    (T : E →ₗ[𝕜] F) {n m : ℕ} (hn : finrank 𝕜 E = n) (hm : finrank 𝕜 F = m) :
    ∃ (v : OrthonormalBasis (Fin n) 𝕜 E) (u : OrthonormalBasis (Fin m) 𝕜 F),
      ∀ i : Fin n, T (v i) =
        if h : (i : ℕ) < m then (T.singularValues i : 𝕜) • u ⟨i, h⟩ else 0 := by
  classical
  let hS := T.isSymmetric_adjoint_comp_self
  let v := hS.eigenvectorBasis hn
  have hinner : ∀ i j : Fin n, inner 𝕜 (T (v i)) (T (v j)) =
      if i = j then ((T.singularValues i : 𝕜)) ^ 2 else 0 := fun i j => by
    rw [← LinearMap.adjoint_inner_right]
    have h1 : (LinearMap.adjoint T) (T (v j)) = ((hS.eigenvalues hn j : ℝ) : 𝕜) • v j :=
      hS.apply_eigenvectorBasis hn j
    rw [h1, inner_smul_right, orthonormal_iff_ite.1 v.orthonormal]
    split_ifs with h
    · subst h; rw [← T.sq_singularValues_fin hn]; simp
    · simp
  have hzero : ∀ i : Fin n, T.singularValues i = 0 → T (v i) = 0 := fun i h => by
    rw [← inner_self_eq_zero (𝕜 := 𝕜), hinner, if_pos rfl, h]; simp
  have hrank : ∀ i : ℕ, T.singularValues i ≠ 0 → i < m := fun i h => by
    have h1 := T.singularValues_pos_iff_lt_finrank_range.1 ((T.singularValues_pos_iff_ne_zero i).2 h)
    exact h1.trans_le (hm ▸ Submodule.finrank_le _)
  have hdom : ∀ i : ℕ, T.singularValues i ≠ 0 → i < n := fun i h => by
    by_contra hc
    exact h (T.singularValues_of_finrank_le (by omega))
  let w : Fin m → F := fun i =>
    if h : (i : ℕ) < n then ((T.singularValues i : 𝕜))⁻¹ • T (v ⟨i, h⟩) else 0
  let s : Set (Fin m) := {i | T.singularValues i ≠ 0}
  have hw : Orthonormal 𝕜 (s.domRestrict w) := by
    rw [orthonormal_iff_ite]
    rintro ⟨i, hi⟩ ⟨j, hj⟩
    have hi' : T.singularValues i ≠ 0 := hi
    have hj' : T.singularValues j ≠ 0 := hj
    have hi0 : (T.singularValues i : 𝕜) ≠ 0 := by exact_mod_cast hi'
    simp only [Set.domRestrict_apply, w, dif_pos (hdom _ hi'), dif_pos (hdom _ hj'), inner_smul_left,
      inner_smul_right, hinner, Fin.mk.injEq, Subtype.mk.injEq, Fin.val_inj]
    split_ifs with h
    · subst h; simp; field_simp
    · simp
  obtain ⟨u, hu⟩ := hw.exists_orthonormalBasis_extension_of_card_eq (by simp [hm])
  refine ⟨v, u, fun i => ?_⟩
  by_cases h0 : T.singularValues i = 0
  · rw [hzero i h0, h0]; simp
  · have hi := hrank i h0
    have h1 : (T.singularValues i : 𝕜) ≠ 0 := by exact_mod_cast h0
    rw [dif_pos hi, hu ⟨i, hi⟩ h0]
    simp only [w, Fin.is_lt, dite_true, Fin.eta]
    rw [smul_smul, mul_inv_cancel₀ h1, one_smul]

/-- Entry 142, **singular value decomposition** of a rectangular matrix: `A = U Σ Vᴴ` with `U`, `V`
unitary and `Σ` diagonal with nonnegative decreasing entries. -/
theorem svd {m n : ℕ} (A : Matrix (Fin m) (Fin n) 𝕜) :
    ∃ U ∈ unitaryGroup (Fin m) 𝕜, ∃ V ∈ unitaryGroup (Fin n) 𝕜, ∃ σ : ℕ → ℝ,
      (∀ i, 0 ≤ σ i) ∧ Antitone σ ∧
      A = U * (of fun (i : Fin m) (j : Fin n) => if (i : ℕ) = j then (σ j : 𝕜) else 0) * Vᴴ := by
  let T : EuclideanSpace 𝕜 (Fin n) →ₗ[𝕜] EuclideanSpace 𝕜 (Fin m) := Matrix.toEuclideanLin A
  obtain ⟨v, u, h⟩ := svd_map T (n := n) (m := m) (by simp) (by simp)
  let U : Matrix (Fin m) (Fin m) 𝕜 := of fun i j => u j i
  let V : Matrix (Fin n) (Fin n) 𝕜 := of fun i j => v j i
  have unit : ∀ {k : ℕ} (b : OrthonormalBasis (Fin k) 𝕜 (EuclideanSpace 𝕜 (Fin k))),
      (of fun i j => b j i : Matrix (Fin k) (Fin k) 𝕜) ∈ unitaryGroup (Fin k) 𝕜 := by
    intro k b
    rw [mem_unitaryGroup_iff']
    ext i j
    have := orthonormal_iff_ite.1 b.orthonormal i j
    rw [star_eq_conjTranspose, Matrix.mul_apply, Matrix.one_apply, ← this, PiLp.inner_apply]
    refine Finset.sum_congr rfl fun l _ => ?_
    simp [conjTranspose_apply, mul_comm]
  have hV := unit v
  refine ⟨U, unit u, V, hV, T.singularValues, T.singularValues_nonneg, T.singularValues_antitone, ?_⟩
  have key : A * V = U * (of fun (i : Fin m) (j : Fin n) =>
      if (i : ℕ) = j then (T.singularValues j : 𝕜) else 0) := by
    ext i j
    have h1 : (A * V) i j = (T (v j)) i := by
      simp [T, V, Matrix.mul_apply, Matrix.toLpLin_apply, mulVec, dotProduct]
    rw [h1, h j, Matrix.mul_apply]
    by_cases hj : (j : ℕ) < m
    · rw [dif_pos hj, Finset.sum_eq_single ⟨j, hj⟩]
      · simp [U, RCLike.real_smul_eq_coe_mul, mul_comm]
      · intro l _ hl
        have : (l : ℕ) ≠ j := fun h => hl (Fin.ext h)
        simp [this]
      · simp
    · rw [dif_neg hj, Finset.sum_eq_zero]
      · simp
      · intro l _
        have : (l : ℕ) ≠ j := by omega
        simp [this]
  rw [← key, Matrix.mul_assoc]
  have := mem_unitaryGroup_iff.1 hV
  rw [star_eq_conjTranspose] at this
  rw [this, Matrix.mul_one]

end SVD

/-! ## The discrete Laplacian (143) -/

section Laplacian

/-- The matrix of `-u''` on `n` interior grid points with zero boundary values (up to the factor
`1 / h²`): `2` on the diagonal, `-1` next to it. -/
def lap (n : ℕ) : Matrix (Fin n) (Fin n) ℝ :=
  of fun i j => if i = j then 2 else if (i : ℕ) + 1 = j ∨ (j : ℕ) + 1 = i then -1 else 0

/-- The matrix acts as the second difference of the grid function extended by zero. -/
theorem lap_mulVec {n : ℕ} (s : ℕ → ℝ) (h0 : s 0 = 0) (h1 : s (n + 1) = 0) (i : Fin n) :
    (lap n *ᵥ fun j => s (j + 1)) i = 2 * s (i + 1) - s i - s (i + 2) := by
  have hsplit : ∀ j : Fin n, lap n i j * s (j + 1) =
      (if j = i then 2 * s (i + 1) else 0) - (if (j : ℕ) + 1 = i then s i else 0) -
        (if (j : ℕ) = i + 1 then s (i + 2) else 0) := fun j => by
    simp only [lap, of_apply]
    by_cases e1 : j = i
    · subst e1; simp
    · have e1' : i ≠ j := fun h => e1 h.symm
      have e1n : (j : ℕ) ≠ i := fun h => e1 (Fin.ext h)
      rw [if_neg e1', if_neg e1]
      by_cases e2 : (j : ℕ) + 1 = i
      · have : ¬ (j : ℕ) = i + 1 := by omega
        simp [e2, this]
      · by_cases e3 : (j : ℕ) = i + 1
        · have h4 : ¬ ((i : ℕ) + 1 + 1 = i) := by omega
          simp [e3, h4]
        · have : ¬ ((i : ℕ) + 1 = j) := by omega
          simp [e2, e3, this]
  have hi := i.2
  simp only [mulVec, dotProduct, hsplit, Finset.sum_sub_distrib, Finset.sum_ite_eq', Finset.mem_univ,
    if_true]
  have a1 : ∑ j : Fin n, (if (j : ℕ) + 1 = i then s i else 0) = s i := by
    rcases Nat.eq_zero_or_pos (i : ℕ) with h | h
    · rw [h, h0]; simp
    · rw [Finset.sum_eq_single ⟨i - 1, by omega⟩]
      · simp; omega
      · intro j _ hj
        rw [if_neg]; intro h2; exact hj (Fin.ext (by simp; omega))
      · simp
  have a2 : ∑ j : Fin n, (if (j : ℕ) = i + 1 then s (i + 2) else 0) = s (i + 2) := by
    by_cases h : (i : ℕ) + 1 < n
    · rw [Finset.sum_eq_single ⟨i + 1, h⟩]
      · simp
      · intro j _ hj
        rw [if_neg]; intro h2; exact hj (Fin.ext h2)
      · simp
    · have : (i : ℕ) + 2 = n + 1 := by omega
      rw [this, h1]; simp
  rw [a1, a2]

/-- The `k`-th eigenvalue, `2 - 2 cos((k + 1) π / (n + 1)) = 4 sin²((k + 1) π / (2 (n + 1)))`. -/
noncomputable def lapEig (n : ℕ) (k : Fin n) : ℝ :=
  4 * Real.sin ((k + 1) * Real.pi / (2 * (n + 1))) ^ 2

/-- Entry 143, the sine vectors are eigenvectors of the discrete Laplacian. -/
theorem lap_eigenvector {n : ℕ} (k : Fin n) :
    (lap n *ᵥ fun j => Real.sin ((j + 1) * ((k + 1) * Real.pi / (n + 1)))) =
      lapEig n k • fun j : Fin n => Real.sin ((j + 1) * ((k + 1) * Real.pi / (n + 1))) := by
  set θ := (k + 1 : ℝ) * Real.pi / (n + 1) with hθ
  have hn : (n + 1 : ℝ) ≠ 0 := by positivity
  funext i
  have := lap_mulVec (n := n) (fun j => Real.sin (j * θ)) (by simp)
    (by
      have : ((n + 1 : ℕ) : ℝ) * θ = ((k + 1 : ℕ) : ℝ) * Real.pi := by
        rw [hθ]; push_cast; field_simp
      simp only [this]; exact Real.sin_nat_mul_pi _) i
  simp only [Nat.cast_add, Nat.cast_one, Nat.cast_ofNat] at this
  rw [this, Pi.smul_apply, smul_eq_mul]
  have e1 : Real.sin (i * θ) = Real.sin ((i + 1) * θ - θ) := by congr 1; ring
  have e2 : Real.sin ((i + 2) * θ) = Real.sin ((i + 1) * θ + θ) := by congr 1; ring
  have e3 : lapEig n k = 2 - 2 * Real.cos θ := by
    have h2 : θ = 2 * ((k + 1) * Real.pi / (2 * (n + 1))) := by rw [hθ]; field_simp
    rw [lapEig, h2, Real.cos_two_mul, Real.cos_sq']; ring
  rw [e1, e2, Real.sin_sub, Real.sin_add, e3]; ring

theorem lapEig_pos {n : ℕ} (k : Fin n) : 0 < lapEig n k := by
  have hk : (k : ℝ) + 1 ≤ n := by exact_mod_cast k.2
  have : 0 < Real.sin ((k + 1) * Real.pi / (2 * (n + 1))) := by
    apply Real.sin_pos_of_pos_of_lt_pi
    · positivity
    · rw [div_lt_iff₀ (by positivity)]; nlinarith [Real.pi_pos]
  rw [lapEig]; positivity

theorem lapEig_injective (n : ℕ) : Function.Injective (lapEig n) := by
  have key : StrictMono (lapEig n) := by
    intro a b hab
    have ha : (0 : ℝ) ≤ a := Nat.cast_nonneg _
    have hab' : (a : ℝ) < b := by exact_mod_cast hab
    have hb : (b : ℝ) + 1 ≤ n := by exact_mod_cast b.2
    have hlt : Real.sin ((a + 1) * Real.pi / (2 * (n + 1))) <
        Real.sin ((b + 1) * Real.pi / (2 * (n + 1))) := by
      apply Real.sin_lt_sin_of_lt_of_le_pi_div_two
      · have : 0 ≤ (a + 1 : ℝ) * Real.pi / (2 * (n + 1)) := by positivity
        linarith [Real.pi_pos]
      · rw [div_le_div_iff₀ (by positivity) two_pos]; nlinarith [Real.pi_pos]
      · gcongr
    have h0 : 0 ≤ Real.sin ((a + 1) * Real.pi / (2 * (n + 1))) := by
      apply Real.sin_nonneg_of_nonneg_of_le_pi
      · positivity
      · rw [div_le_iff₀ (by positivity)]; nlinarith [Real.pi_pos]
    simp only [lapEig]
    nlinarith
  exact key.injective

/-- Entry 143, the spectrum of the discrete Laplacian is exactly the `n` numbers
`4 sin²(k π / (2 (n + 1)))`, `k = 1, …, n`. -/
theorem lap_spectrum (n : ℕ) : spectrum ℝ (lap n) = Set.range (lapEig n) := by
  have hroot : ∀ k, (lap n).charpoly.IsRoot (lapEig n k) := fun k => by
    rw [← Matrix.mem_spectrum_iff_isRoot_charpoly, ← Matrix.spectrum_toLin']
    refine Module.End.HasEigenvalue.mem_spectrum
      (Module.End.hasEigenvalue_of_hasEigenvector (x := fun j : Fin n =>
        Real.sin ((j + 1) * ((k + 1) * Real.pi / (n + 1)))) ⟨?_, ?_⟩)
    · rw [Module.End.mem_eigenspace_iff, Matrix.toLin'_apply]; exact lap_eigenvector k
    · intro h
      have h0 := congrFun h ⟨0, by have := k.2; omega⟩
      have hk : (k : ℝ) + 1 ≤ n := by exact_mod_cast k.2
      have : 0 < Real.sin ((k + 1) * Real.pi / (n + 1)) := by
        apply Real.sin_pos_of_pos_of_lt_pi
        · positivity
        · rw [div_lt_iff₀ (by positivity)]; nlinarith [Real.pi_pos]
      simp at h0; linarith
  have hne : (lap n).charpoly ≠ 0 := (charpoly_monic _).ne_zero
  have hsub : Finset.univ.image (lapEig n) ⊆ (lap n).charpoly.roots.toFinset := by
    intro x hx
    obtain ⟨k, -, rfl⟩ := Finset.mem_image.1 hx
    simpa [hne] using hroot k
  have heq := Finset.eq_of_subset_of_card_le hsub (by
    rw [Finset.card_image_of_injective _ (lapEig_injective n), Finset.card_univ, Fintype.card_fin]
    refine (Multiset.toFinset_card_le _).trans ((Polynomial.card_roots' _).trans ?_)
    rw [charpoly_natDegree_eq_dim, Fintype.card_fin])
  ext x
  rw [Matrix.mem_spectrum_iff_isRoot_charpoly]
  have := Finset.ext_iff.1 heq x
  simp [hne] at this
  simpa using this.symm

/-- Entry 143, the discrete Laplacian is symmetric positive definite, hence invertible. -/
theorem lap_posDef (n : ℕ) : (lap n).PosDef := by
  have hH : (lap n).IsHermitian := by
    ext i j
    simp only [conjTranspose_apply, lap, of_apply, star_trivial]
    by_cases h : i = j
    · simp [h]
    · rw [if_neg h, if_neg (Ne.symm h)]; simp only [or_comm]
  rw [hH.posDef_iff_eigenvalues_pos]
  intro i
  have := hH.eigenvalues_mem_spectrum_real i
  rw [lap_spectrum] at this
  obtain ⟨k, hk⟩ := this
  rw [← hk]; exact lapEig_pos k

/-- Entry 143, **consistency of the finite difference scheme**: for `u` of class `C⁴` with
`|u⁗| ≤ M`, the scaled second difference approximates `-u''` with error at most `M h² / 12`. -/
theorem lap_consistency {u : ℝ → ℝ} (hu : ContDiff ℝ 4 u) {M x h : ℝ} (hh : 0 < h)
    (hM : ∀ y, |iteratedDeriv 4 u y| ≤ M) :
    |(2 * u x - u (x - h) - u (x + h)) / h ^ 2 - -iteratedDeriv 2 u x| ≤ M * h ^ 2 / 12 := by
  have key : ∀ t : ℝ, t ≠ 0 → ∃ ξ, u (x + t) = u x + iteratedDeriv 1 u x * t +
      iteratedDeriv 2 u x * t ^ 2 / 2 + iteratedDeriv 3 u x * t ^ 3 / 6 +
      iteratedDeriv 4 u ξ * t ^ 4 / 24 := by
    intro t ht
    have hne : x ≠ x + t := by simpa [eq_comm] using ht
    obtain ⟨ξ, -, h⟩ := taylor_mean_remainder_lagrange_iteratedDeriv (f := u) (n := 3) hne
      (by exact_mod_cast hu.contDiffOn)
    refine ⟨ξ, ?_⟩
    have hud : UniqueDiffOn ℝ (Set.uIcc x (x + t)) := uniqueDiffOn_Icc (by simpa using ht)
    have hi : ∀ k : ℕ, k ≤ 4 → iteratedDerivWithin k u (Set.uIcc x (x + t)) x =
        iteratedDeriv k u x := fun k hk =>
      iteratedDerivWithin_eq_iteratedDeriv hud
        ((hu.of_le (by exact_mod_cast hk)).contDiffAt) Set.left_mem_uIcc
    simp only [taylorWithinEval_succ, taylor_within_zero_eval, hi 1 (by norm_num),
      hi 2 (by norm_num), hi 3 (by norm_num), add_sub_cancel_left, smul_eq_mul, zero_add] at h
    norm_num [Nat.factorial] at h
    simp only [iteratedDeriv_one]
    linarith
  obtain ⟨ξ, hξ⟩ := key h hh.ne'
  obtain ⟨η, hη⟩ := key (-h) (by simpa using hh.ne')
  have e : (2 * u x - u (x - h) - u (x + h)) / h ^ 2 - -iteratedDeriv 2 u x =
      -(iteratedDeriv 4 u ξ + iteratedDeriv 4 u η) * h ^ 2 / 24 := by
    rw [sub_eq_add_neg x h, hξ, hη]; field_simp; ring
  rw [e, abs_div, abs_mul, abs_neg, abs_of_pos (by norm_num : (0 : ℝ) < 24),
    abs_of_nonneg (sq_nonneg h)]
  have := (abs_add_le (iteratedDeriv 4 u ξ) (iteratedDeriv 4 u η)).trans
    (add_le_add (hM ξ) (hM η))
  have h2 := mul_le_mul_of_nonneg_right this (sq_nonneg h)
  linarith

end Laplacian

end Undergrad.Factorization
