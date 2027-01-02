import Mathlib

/-! # Real normal endomorphisms (complement to entry 22) -/

open Module
open scoped InnerProductSpace

namespace Undergrad.RealNormal

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]

/-- A symmetric endomorphism has a unit eigenvector in each nonzero stable subspace. -/
theorem exists_eigenvector {A : E →ₗ[ℝ] E} (hA : ∀ x y, ⟪A x, y⟫_ℝ = ⟪x, A y⟫_ℝ) {W : Submodule ℝ E}
    (hW : ∀ x ∈ W, A x ∈ W) (h0 : W ≠ ⊥) : ∃ x ∈ W, ‖x‖ = 1 ∧ ∃ μ : ℝ, A x = μ • x := by
  have hs : (A.restrict hW).IsSymmetric := fun x y => hA x y
  have hpos : 0 < finrank ℝ W := by
    rw [Nat.pos_iff_ne_zero]; exact fun h => h0 (Submodule.finrank_eq_zero.1 h)
  let v := hs.eigenvectorBasis rfl ⟨0, hpos⟩
  refine ⟨v, v.2, (hs.eigenvectorBasis rfl).orthonormal.1 _, hs.eigenvalues rfl ⟨0, hpos⟩, ?_⟩
  exact congrArg Subtype.val (hs.apply_eigenvectorBasis rfl ⟨0, hpos⟩)

/-- The elementary step: a one-dimensional or a two-dimensional block. -/
theorem exists_block {T T' : E →ₗ[ℝ] E} (hT : ∀ x y, ⟪T x, y⟫_ℝ = ⟪x, T' y⟫_ℝ)
    (hc : ∀ x, T (T' x) = T' (T x)) {W : Submodule ℝ E} (hW : ∀ x ∈ W, T x ∈ W)
    (hW' : ∀ x ∈ W, T' x ∈ W) (h0 : W ≠ ⊥) :
    ∃ x ∈ W, ‖x‖ = 1 ∧ ((∃ a : ℝ, T x = a • x ∧ T' x = a • x) ∨
      ∃ y ∈ W, ‖y‖ = 1 ∧ ⟪x, y⟫_ℝ = 0 ∧ ∃ a b : ℝ, 0 < b ∧ T x = a • x + b • y ∧ T y = -b • x + a • y ∧
        T' x = a • x - b • y ∧ T' y = b • x + a • y) := by
  have hT' : ∀ x y, ⟪T' x, y⟫_ℝ = ⟪x, T y⟫_ℝ := fun x y => by
    rw [real_inner_comm, ← hT, real_inner_comm]
  obtain ⟨x₀, hx₀, hx₀n, μ, hμ⟩ := exists_eigenvector (A := T + T')
    (fun x y => by simp only [LinearMap.add_apply, inner_add_left, inner_add_right, hT, hT']; ring)
    (fun x hx => W.add_mem (hW x hx) (hW' x hx)) h0
  let K : Submodule ℝ E := W ⊓ LinearMap.ker (T + T' - μ • LinearMap.id)
  have hK : ∀ x, x ∈ K ↔ x ∈ W ∧ T x + T' x = μ • x := fun x => by
    simp [K, Submodule.mem_inf, LinearMap.mem_ker, sub_eq_zero]
  have hK0 : K ≠ ⊥ := fun h => by
    have : x₀ ∈ K := (hK _).2 ⟨hx₀, hμ⟩
    rw [h, Submodule.mem_bot] at this
    rw [this, norm_zero] at hx₀n; norm_num at hx₀n
  obtain ⟨x, hx, hxn, γ, hγ⟩ := exists_eigenvector (A := T' ∘ₗ T) (W := K)
    (fun x y => by simp only [LinearMap.comp_apply, hT, hT'])
    (fun x hx => by
      obtain ⟨h1, h2⟩ := (hK x).1 hx
      refine (hK _).2 ⟨hW' _ (hW _ h1), ?_⟩
      rw [LinearMap.comp_apply, hc, ← map_add, ← hc x, ← map_add, h2, map_smul, map_smul, hc]) hK0
  obtain ⟨hxW, hx2⟩ := (hK x).1 hx
  rw [LinearMap.comp_apply] at hγ
  have hxx : ⟪x, x⟫_ℝ = 1 := by rw [real_inner_self_eq_norm_sq, hxn]; norm_num
  obtain ⟨a, rfl⟩ : ∃ a, μ = 2 * a := ⟨μ / 2, by ring⟩
  have hT'x : T' x = (2 * a) • x - T x := by rw [← hx2]; abel
  have ha : ⟪x, T x⟫_ℝ = a := by
    have h1 : ⟪x, T' x⟫_ℝ = ⟪x, T x⟫_ℝ := by rw [← hT, real_inner_comm]
    rw [hT'x, inner_sub_right, real_inner_smul_right, hxx] at h1
    linarith
  have hg : ⟪T x, T x⟫_ℝ = γ := by rw [hT, hγ, real_inner_smul_right, hxx, mul_one]
  refine ⟨x, hxW, hxn, ?_⟩
  by_cases hz : T x = a • x
  · refine .inl ⟨a, hz, ?_⟩
    rw [hT'x, hz]; module
  · right
    have hz' : T x - a • x ≠ 0 := sub_ne_zero.2 hz
    set b := ‖T x - a • x‖ with hb
    have hb0 : 0 < b := norm_pos_iff.2 hz'
    have hb2 : b ^ 2 = γ - a ^ 2 := by
      rw [hb, ← real_inner_self_eq_norm_sq, inner_sub_left, inner_sub_right, inner_sub_right, hg,
        real_inner_smul_left, real_inner_smul_right, real_inner_smul_right, real_inner_smul_left,
        real_inner_comm x (T x), ha, hxx]
      ring
    have hbi : b⁻¹ * b = 1 := inv_mul_cancel₀ hb0.ne'
    have hTx : T x = a • x + b • (b⁻¹ • (T x - a • x)) := by
      rw [smul_smul, mul_comm, hbi]; module
    have hTT : T (T x) = (2 * a) • T x - γ • x := by
      have h1 : T (T' x) = γ • x := by rw [hc, hγ]
      rw [hT'x, map_sub, map_smul] at h1
      rw [← h1]; abel
    have hγ' : b⁻¹ * γ = b + b⁻¹ * a ^ 2 := by
      rw [show γ = b ^ 2 + a ^ 2 by linarith]; field_simp
    refine ⟨b⁻¹ • (T x - a • x), W.smul_mem _ (W.sub_mem (hW _ hxW) (W.smul_mem _ hxW)), ?_, ?_,
      a, b, hb0, hTx, ?_, ?_, ?_⟩
    · rw [norm_smul, ← hb, norm_inv, Real.norm_of_nonneg hb0.le, hbi]
    · rw [real_inner_smul_right, inner_sub_right, ha, real_inner_smul_right, hxx]; ring
    · rw [map_smul, map_sub, hTT, map_smul]
      have : b⁻¹ • ((2 * a) • T x - γ • x - a • T x) = (b⁻¹ * a) • T x - (b⁻¹ * γ) • x := by module
      rw [this, hγ']; module
    · rw [hT'x]
      nth_rewrite 1 [hTx]
      module
    · rw [map_smul, map_sub, hγ, map_smul, hT'x]
      have : b⁻¹ • (γ • x - a • ((2 * a) • x - T x)) =
          (b⁻¹ * γ) • x - (2 * (b⁻¹ * a ^ 2)) • x + (b⁻¹ * a) • T x := by module
      rw [this, hγ']; module

/-- The blocks fill every stable subspace. -/
theorem exists_family {T T' : E →ₗ[ℝ] E} (hT : ∀ x y, ⟪T x, y⟫_ℝ = ⟪x, T' y⟫_ℝ)
    (hc : ∀ x, T (T' x) = T' (T x)) (n : ℕ) : ∀ W : Submodule ℝ E, (∀ x ∈ W, T x ∈ W) →
    (∀ x ∈ W, T' x ∈ W) → finrank ℝ W = n →
    ∃ (p q : ℕ) (u : Fin p → E) (v : Fin 2 → Fin q → E) (l : Fin p → ℝ) (a b : Fin q → ℝ),
      (∀ i, u i ∈ W) ∧ (∀ i k, v i k ∈ W) ∧
      (∀ i j, ⟪u i, u j⟫_ℝ = if i = j then 1 else 0) ∧ (∀ i j k, ⟪u i, v j k⟫_ℝ = 0) ∧
      (∀ i j k m, ⟪v i k, v j m⟫_ℝ = if i = j ∧ k = m then 1 else 0) ∧
      (∀ z ∈ W, (∀ i, ⟪u i, z⟫_ℝ = 0) → (∀ i k, ⟪v i k, z⟫_ℝ = 0) → z = 0) ∧
      (∀ i, T (u i) = l i • u i) ∧ (∀ k, 0 < b k) ∧
      (∀ k, T (v 0 k) = a k • v 0 k + b k • v 1 k) ∧ ∀ k, T (v 1 k) = -b k • v 0 k + a k • v 1 k := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro W hW hW' hn
  have hT' : ∀ x y, ⟪T' x, y⟫_ℝ = ⟪x, T y⟫_ℝ := fun x y => by
    rw [real_inner_comm, ← hT, real_inner_comm]
  by_cases h0 : W = ⊥
  · refine ⟨0, 0, Fin.elim0, fun _ => Fin.elim0, Fin.elim0, Fin.elim0, Fin.elim0, fun i => i.elim0,
      fun _ i => i.elim0, fun i => i.elim0, fun i => i.elim0, fun _ _ i => i.elim0, ?_,
      fun i => i.elim0, fun i => i.elim0, fun i => i.elim0, fun i => i.elim0⟩
    intro z hz _ _
    rwa [h0, Submodule.mem_bot] at hz
  obtain ⟨x, hx, hxn, h⟩ := exists_block hT hc hW hW' h0
  have hxx : ⟪x, x⟫_ℝ = 1 := by rw [real_inner_self_eq_norm_sq, hxn]; norm_num
  rcases h with ⟨r, h1, h2⟩ | ⟨y, hy, hyn, hxy, r, s, hs, h1, h2, h3, h4⟩
  · let K : Submodule ℝ E := W ⊓ (ℝ ∙ x)ᗮ
    have hK : ∀ z, z ∈ K ↔ z ∈ W ∧ ⟪x, z⟫_ℝ = 0 := fun z => by
      rw [Submodule.mem_inf, Submodule.mem_orthogonal_singleton_iff_inner_right]
    have hlt : finrank ℝ K < n := hn ▸ Submodule.finrank_lt_finrank_of_lt
      (lt_of_le_of_ne inf_le_left fun h => by
        have := ((hK x).1 (h ▸ hx)).2
        rw [hxx] at this; norm_num at this)
    obtain ⟨p, q, u, v, l, a, b, hu, hv, huu, huv, hvv, hz, hTu, hb, hv0, hv1⟩ := ih _ hlt K
      (fun z hz => (hK _).2 ⟨hW _ ((hK z).1 hz).1, by
        rw [← hT', h2, real_inner_smul_left, ((hK z).1 hz).2, mul_zero]⟩)
      (fun z hz => (hK _).2 ⟨hW' _ ((hK z).1 hz).1, by
        rw [← hT, h1, real_inner_smul_left, ((hK z).1 hz).2, mul_zero]⟩) rfl
    have hxu : ∀ i, ⟪x, u i⟫_ℝ = 0 := fun i => ((hK _).1 (hu i)).2
    have hxv : ∀ i k, ⟪x, v i k⟫_ℝ = 0 := fun i k => ((hK _).1 (hv i k)).2
    refine ⟨p + 1, q, Fin.cons x u, v, Fin.cons r l, a, b, ?_, fun i k => ((hK _).1 (hv i k)).1, ?_, ?_,
      hvv, ?_, ?_, hb, hv0, hv1⟩
    · intro i
      refine Fin.cases hx (fun i => ?_) i
      exact ((hK _).1 (hu i)).1
    · intro i j
      refine Fin.cases ?_ (fun i => ?_) i <;> refine Fin.cases ?_ (fun j => ?_) j
      · simp [hxn]
      · simp [hxu, (Fin.succ_ne_zero j).symm]
      · simp [real_inner_comm x, hxu]
      · simp [huu]
    · intro i j k
      refine Fin.cases ?_ (fun i => ?_) i
      · simp [hxv]
      · simp [huv]
    · intro z hzW h5 h6
      exact hz z ((hK z).2 ⟨hzW, by simpa using h5 0⟩) (fun i => by simpa using h5 i.succ) h6
    · intro i
      refine Fin.cases ?_ (fun i => ?_) i
      · simpa using h1
      · simpa using hTu i
  · have hyy : ⟪y, y⟫_ℝ = 1 := by rw [real_inner_self_eq_norm_sq, hyn]; norm_num
    let K : Submodule ℝ E := W ⊓ ((ℝ ∙ x)ᗮ ⊓ (ℝ ∙ y)ᗮ)
    have hK : ∀ z, z ∈ K ↔ z ∈ W ∧ ⟪x, z⟫_ℝ = 0 ∧ ⟪y, z⟫_ℝ = 0 := fun z => by
      rw [Submodule.mem_inf, Submodule.mem_inf, Submodule.mem_orthogonal_singleton_iff_inner_right,
        Submodule.mem_orthogonal_singleton_iff_inner_right]
    have hlt : finrank ℝ K < n := hn ▸ Submodule.finrank_lt_finrank_of_lt
      (lt_of_le_of_ne inf_le_left fun h => by
        have := ((hK x).1 (h ▸ hx)).2.1
        rw [hxx] at this; norm_num at this)
    obtain ⟨p, q, u, v, l, a, b, hu, hv, huu, huv, hvv, hz, hTu, hb, hv0, hv1⟩ := ih _ hlt K
      (fun z hz => by
        obtain ⟨g1, g2, g3⟩ := (hK z).1 hz
        refine (hK _).2 ⟨hW _ g1, ?_, ?_⟩
        · rw [← hT', h3, inner_sub_left, real_inner_smul_left, real_inner_smul_left, g2, g3]; ring
        · rw [← hT', h4, inner_add_left, real_inner_smul_left, real_inner_smul_left, g2, g3]; ring)
      (fun z hz => by
        obtain ⟨g1, g2, g3⟩ := (hK z).1 hz
        refine (hK _).2 ⟨hW' _ g1, ?_, ?_⟩
        · rw [← hT, h1, inner_add_left, real_inner_smul_left, real_inner_smul_left, g2, g3]; ring
        · rw [← hT, h2, inner_add_left, real_inner_smul_left, real_inner_smul_left, g2, g3]; ring) rfl
    have hxu : ∀ i, ⟪x, u i⟫_ℝ = 0 := fun i => ((hK _).1 (hu i)).2.1
    have hxv : ∀ i k, ⟪x, v i k⟫_ℝ = 0 := fun i k => ((hK _).1 (hv i k)).2.1
    have hyu : ∀ i, ⟪y, u i⟫_ℝ = 0 := fun i => ((hK _).1 (hu i)).2.2
    have hyv : ∀ i k, ⟪y, v i k⟫_ℝ = 0 := fun i k => ((hK _).1 (hv i k)).2.2
    have hyx : ⟪y, x⟫_ℝ = 0 := by rw [real_inner_comm, hxy]
    refine ⟨p, q + 1, u, fun i => Fin.cons (![x, y] i) (v i), l, Fin.cons r a, Fin.cons s b,
      fun i => ((hK _).1 (hu i)).1, ?_, huu, ?_, ?_, ?_, hTu, ?_, ?_, ?_⟩
    · intro i k
      refine Fin.cases ?_ (fun k => ?_) k
      · fin_cases i
        · exact hx
        · exact hy
      · exact ((hK _).1 (hv i k)).1
    · intro i j k
      refine Fin.cases ?_ (fun k => ?_) k
      · fin_cases j
        · simpa [real_inner_comm] using hxu i
        · simpa [real_inner_comm] using hyu i
      · simpa using huv i j k
    · intro i j k m
      refine Fin.cases ?_ (fun k => ?_) k <;> refine Fin.cases ?_ (fun m => ?_) m
      · fin_cases i <;> fin_cases j <;> simp [hxn, hyn, hxy, hyx]
      · fin_cases i <;> simp [hxv, hyv, (Fin.succ_ne_zero m).symm]
      · fin_cases j <;> simp [real_inner_comm x, real_inner_comm y, hxv, hyv]
      · simp [hvv]
    · intro z hzW h5 h6
      exact hz z ((hK z).2 ⟨hzW, by simpa using h6 0 0, by simpa using h6 1 0⟩) h5
        (fun i k => by simpa using h6 i k.succ)
    · intro k
      refine Fin.cases ?_ (fun k => ?_) k
      · simpa using hs
      · simpa using hb k
    · intro k
      refine Fin.cases ?_ (fun k => ?_) k
      · simpa using h1
      · simpa using hv0 k
    · intro k
      refine Fin.cases ?_ (fun k => ?_) k
      · simpa using h2
      · simpa using hv1 k

/-- The matrix with `1 × 1` blocks `l i` followed by `2 × 2` blocks `[[a k, -b k], [b k, a k]]`. -/
def blockMatrix {p q : ℕ} (l : Fin p → ℝ) (a b : Fin q → ℝ) :
    Matrix (Fin p ⊕ Fin 2 × Fin q) (Fin p ⊕ Fin 2 × Fin q) ℝ :=
  Matrix.fromBlocks (Matrix.diagonal l) 0 0
    (Matrix.blockDiagonal fun k => !![a k, -b k; b k, a k])

theorem blockMatrix_comm {p q : ℕ} (l : Fin p → ℝ) (a b : Fin q → ℝ) :
    (blockMatrix l a b).transpose * blockMatrix l a b =
      blockMatrix l a b * (blockMatrix l a b).transpose := by
  simp only [blockMatrix, Matrix.fromBlocks_transpose, Matrix.fromBlocks_multiply,
    Matrix.blockDiagonal_transpose, Matrix.diagonal_transpose, Matrix.transpose_zero, Matrix.zero_mul,
    Matrix.mul_zero, add_zero, zero_add, ← Matrix.blockDiagonal_mul]
  congr 2
  funext k
  ext i j
  fin_cases i <;> fin_cases j <;> simp [Matrix.mul_apply, Fin.sum_univ_two] <;> ring

/-- **Entry 22, real normal endomorphisms.** An endomorphism `T` of a Euclidean space commutes with its
adjoint if and only if there is an orthonormal basis in which its matrix is block diagonal, with `1 × 1`
blocks and `2 × 2` blocks `[[a, -b], [b, a]]`, `b > 0`. -/
theorem isStarNormal_iff (T : E →ₗ[ℝ] E) :
    IsStarNormal T ↔ ∃ (p q : ℕ) (e : OrthonormalBasis (Fin p ⊕ Fin 2 × Fin q) ℝ E) (l : Fin p → ℝ)
      (a b : Fin q → ℝ), (∀ k, 0 < b k) ∧
        LinearMap.toMatrix e.toBasis e.toBasis T = blockMatrix l a b := by
  classical
  constructor
  · intro hn
    have hc : ∀ x, T (LinearMap.adjoint T x) = LinearMap.adjoint T (T x) := fun x =>
      (congrArg (fun f : E →ₗ[ℝ] E => f x) hn.star_comm_self.eq).symm
    obtain ⟨p, q, u, v, l, a, b, -, -, huu, huv, hvv, hz, hTu, hb, hv0, hv1⟩ :=
      exists_family (T := T) (T' := LinearMap.adjoint T)
        (fun x y => (LinearMap.adjoint_inner_right T x y).symm) hc _ ⊤ (fun _ _ => trivial)
        (fun _ _ => trivial) rfl
    let w : Fin p ⊕ Fin 2 × Fin q → E := Sum.elim u fun i => v i.1 i.2
    have hw : Orthonormal ℝ w := by
      rw [orthonormal_iff_ite]
      rintro (i | ⟨i, k⟩) (j | ⟨j, m⟩)
      · simpa [w] using huu i j
      · simpa [w] using huv i j m
      · simpa [w, real_inner_comm] using huv j i k
      · simpa [w] using hvv i j k m
    have hbot : (Submodule.span ℝ (Set.range w))ᗮ = ⊥ := by
      rw [Submodule.eq_bot_iff]
      intro z h
      rw [Submodule.mem_orthogonal] at h
      have h' : ∀ i, ⟪w i, z⟫_ℝ = 0 := fun i => h _ (Submodule.subset_span ⟨i, rfl⟩)
      exact hz z trivial (fun i => h' (.inl i)) fun i k => h' (.inr (i, k))
    let e := OrthonormalBasis.mkOfOrthogonalEqBot hw hbot
    have he : ∀ i, e i = w i := fun i => by simp [e]
    refine ⟨p, q, e, l, a, b, hb, ?_⟩
    ext i j
    rw [LinearMap.toMatrix_apply, OrthonormalBasis.coe_toBasis_repr_apply, OrthonormalBasis.coe_toBasis,
      OrthonormalBasis.repr_apply_apply, he, he]
    have hin := orthonormal_iff_ite.1 hw
    rcases j with j | ⟨j, m⟩
    · change ⟪w i, T (u j)⟫_ℝ = _
      rw [hTu, real_inner_smul_right]
      change l j * ⟪w i, w (.inl j)⟫_ℝ = _
      rw [hin]
      rcases i with i | ⟨i, k⟩
      · by_cases h : i = j <;> simp [blockMatrix, Matrix.diagonal_apply, h]
      · simp [blockMatrix]
    · fin_cases j
      · change ⟪w i, T (v 0 m)⟫_ℝ = _
        rw [hv0, inner_add_right, real_inner_smul_right, real_inner_smul_right]
        change a m * ⟪w i, w (.inr (0, m))⟫_ℝ + b m * ⟪w i, w (.inr (1, m))⟫_ℝ = _
        rw [hin, hin]
        rcases i with i | ⟨i, k⟩
        · simp [blockMatrix]
        · fin_cases i <;> by_cases h : k = m <;> simp [blockMatrix, Matrix.blockDiagonal_apply, h]
      · change ⟪w i, T (v 1 m)⟫_ℝ = _
        rw [hv1, inner_add_right, real_inner_smul_right, real_inner_smul_right]
        change -b m * ⟪w i, w (.inr (0, m))⟫_ℝ + a m * ⟪w i, w (.inr (1, m))⟫_ℝ = _
        rw [hin, hin]
        rcases i with i | ⟨i, k⟩
        · simp [blockMatrix]
        · fin_cases i <;> by_cases h : k = m <;> simp [blockMatrix, Matrix.blockDiagonal_apply, h]
  · rintro ⟨p, q, e, l, a, b, -, h⟩
    refine ⟨?_⟩
    have h1 : LinearMap.toMatrix e.toBasis e.toBasis (star T) = (blockMatrix l a b).transpose := by
      rw [← h]
      exact (LinearMap.toMatrix_adjoint e e T).trans (Matrix.conjTranspose_eq_transpose_of_trivial _)
    refine (LinearMap.toMatrix e.toBasis e.toBasis).injective ?_
    rw [LinearMap.toMatrix_mul, LinearMap.toMatrix_mul, h1, h, blockMatrix_comm]

end Undergrad.RealNormal
