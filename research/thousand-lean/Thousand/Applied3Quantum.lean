import Mathlib.Analysis.InnerProductSpace.TensorProduct
import Mathlib.Analysis.InnerProductSpace.Spectrum
import Mathlib.Analysis.Matrix.Order
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.LinearAlgebra.Eigenspace.Basic
import Mathlib.Tactic

/-! # Theorems of quantum mechanics: no-deleting, no-communication, Kramers, Hellmann–Feynman -/

namespace Thousand.Quantum

open InnerProductSpace TensorProduct Module

local notation "⟪" x ", " y "⟫" => inner ℂ x y

/-! ### No-deleting -/

section NoDeleting

variable {H K : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [NormedAddCommGroup K] [InnerProductSpace ℂ K]

theorem eq_of_inner {V W : Type*} [NormedAddCommGroup V] [InnerProductSpace ℂ V] [NormedAddCommGroup W] [InnerProductSpace ℂ W]
    {x y z : V} {x' y' z' : W} {a b : ℂ} (h : x = a • y + b • z) (hxx : ⟪x', x'⟫ = ⟪x, x⟫) (hyy : ⟪y', y'⟫ = ⟪y, y⟫)
    (hzz : ⟪z', z'⟫ = ⟪z, z⟫) (hxy : ⟪x', y'⟫ = ⟪x, y⟫) (hxz : ⟪x', z'⟫ = ⟪x, z⟫) (hyz : ⟪y', z'⟫ = ⟪y, z⟫) :
    x' = a • y' + b • z' := by
  have hyx : ⟪y', x'⟫ = ⟪y, x⟫ := by rw [← inner_conj_symm, hxy, inner_conj_symm]
  have hzx : ⟪z', x'⟫ = ⟪z, x⟫ := by rw [← inner_conj_symm, hxz, inner_conj_symm]
  have hzy : ⟪z', y'⟫ = ⟪z, y⟫ := by rw [← inner_conj_symm, hyz, inner_conj_symm]
  have h0 : ⟪x - (a • y + b • z), x - (a • y + b • z)⟫ = 0 := by rw [sub_eq_zero.2 h, inner_zero_left]
  rw [← sub_eq_zero, ← @inner_self_eq_zero ℂ, ← h0]
  simp only [inner_sub_left, inner_sub_right, inner_add_left, inner_add_right, inner_smul_left, inner_smul_right, hxx, hyy, hzz,
    hxy, hxz, hyz, hyx, hzx, hzy]

theorem inner_one {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℂ V] {x : V} (hx : ‖x‖ = 1) : ⟪x, x⟫ = 1 := by
  rw [inner_self_eq_norm_sq_to_K, hx]; simp

/-- What a deleting machine does to the ancilla: let `U` be a linear isometry (for example a unitary map) of the joint space of
two copies and an ancilla that takes `ψ ⊗ ψ ⊗ A` to `ψ ⊗ e ⊗ A' ψ` for every unit vector `ψ`, where the final state `A' ψ` of the
ancilla may depend on `ψ`. Then `A'` preserves all inner products: the copy is not deleted, it has been moved into the ancilla. -/
theorem ancilla_keeps (U : (H ⊗[ℂ] H) ⊗[ℂ] K →ₗᵢ[ℂ] (H ⊗[ℂ] H) ⊗[ℂ] K) (e : H) (he : ‖e‖ = 1) (A : K) (hA : ‖A‖ = 1) (A' : H → K)
    (hU : ∀ ψ : H, ‖ψ‖ = 1 → U ((ψ ⊗ₜ ψ) ⊗ₜ A) = (ψ ⊗ₜ e) ⊗ₜ A' ψ) {ψ φ : H} (hψ : ‖ψ‖ = 1) (hφ : ‖φ‖ = 1) :
    ⟪A' ψ, A' φ⟫ = ⟪ψ, φ⟫ := by
  have key : ∀ {ψ φ : H}, ‖ψ‖ = 1 → ‖φ‖ = 1 → ⟪ψ, φ⟫ ≠ 0 → ⟪A' ψ, A' φ⟫ = ⟪ψ, φ⟫ := by
    intro ψ φ hψ hφ h
    have h1 := LinearIsometry.inner_map_map (𝕜 := ℂ) (E := (H ⊗[ℂ] H) ⊗[ℂ] K) (E' := (H ⊗[ℂ] H) ⊗[ℂ] K) U ((ψ ⊗ₜ ψ) ⊗ₜ A) ((φ ⊗ₜ φ) ⊗ₜ A)
    rw [hU ψ hψ, hU φ hφ] at h1
    simp only [TensorProduct.inner_tmul] at h1
    rw [inner_one hA] at h1
    have he' : ⟪e, e⟫ = 1 := by rw [inner_self_eq_norm_sq_to_K, he]; simp
    rw [he'] at h1
    exact mul_left_cancel₀ h (by linear_combination h1)
  by_cases h : ⟪ψ, φ⟫ = 0
  swap
  · exact key hψ hφ h
  -- orthogonal states: compare with two intermediate states
  have h' : ⟪φ, ψ⟫ = 0 := by rw [← inner_conj_symm, h, map_zero]
  have n1 := inner_one hψ
  have n2 := inner_one hφ
  obtain ⟨s, hs⟩ : ∃ s : ℂ, s = ((√2 : ℝ) : ℂ) := ⟨_, rfl⟩
  have hs2 : s * s = 2 := by rw [hs, ← Complex.ofReal_mul, Real.mul_self_sqrt (by norm_num)]; norm_num
  have hsc : (starRingEnd ℂ) s = s := by rw [hs, Complex.conj_ofReal]
  have hs0 : s ≠ 0 := by rintro rfl; norm_num at hs2
  set α : H := (s / 2) • (ψ + φ) with hα
  set β : H := (3 / 5 : ℂ) • ψ + (4 / 5 : ℂ) • φ with hβ
  have unit : ∀ x : H, ⟪x, x⟫ = 1 → ‖x‖ = 1 := by
    intro x hx
    rw [inner_self_eq_norm_sq_to_K] at hx
    have : ‖x‖ ^ 2 = 1 := Complex.ofReal_injective (by simpa using hx)
    exact (pow_eq_one_iff_of_nonneg (norm_nonneg _) two_ne_zero).1 this
  have c35 : (starRingEnd ℂ) (3 / 5 : ℂ) = 3 / 5 := by rw [map_div₀, map_ofNat, map_ofNat]
  have c45 : (starRingEnd ℂ) (4 / 5 : ℂ) = 4 / 5 := by rw [map_div₀, map_ofNat, map_ofNat]
  have cs2 : (starRingEnd ℂ) (s / 2) = s / 2 := by rw [map_div₀, map_ofNat, hsc]
  have nα : ‖α‖ = 1 := unit _ (by
    simp only [hα, inner_add_left, inner_add_right, inner_smul_left, inner_smul_right, h, h', n1, n2, cs2]
    linear_combination hs2 / 2)
  have nβ : ‖β‖ = 1 := unit _ (by
    simp only [hβ, inner_add_left, inner_add_right, inner_smul_left, inner_smul_right, h, h', n1, n2, c35, c45]; norm_num)
  have iψα : ⟪ψ, α⟫ = s / 2 := by simp only [hα, inner_add_right, inner_smul_right, h, n1]; ring
  have iψβ : ⟪ψ, β⟫ = 3 / 5 := by simp only [hβ, inner_add_right, inner_smul_right, h, n1]; ring
  have iφα : ⟪φ, α⟫ = s / 2 := by simp only [hα, inner_add_right, inner_smul_right, h', n2]; ring
  have iφβ : ⟪φ, β⟫ = 4 / 5 := by simp only [hβ, inner_add_right, inner_smul_right, h', n2]; ring
  have iαβ : ⟪α, β⟫ = 7 / 10 * s := by
    simp only [hα, hβ, inner_add_left, inner_add_right, inner_smul_left, inner_smul_right, h, h', n1, n2, cs2]; ring
  have hs20 : s / 2 ≠ 0 := div_ne_zero hs0 two_ne_zero
  have e1 : ψ = (4 * s) • α + (-5 : ℂ) • β := by
    have : (4 * s) * (s / 2) = 4 := by linear_combination 2 * hs2
    rw [hα, hβ, smul_smul, this]; module
  have e2 := eq_of_inner (x' := A' ψ) (y' := A' α) (z' := A' β) e1 (key hψ hψ (by rw [n1]; exact one_ne_zero))
    (key nα nα (by rw [inner_one nα]; exact one_ne_zero)) (key nβ nβ (by rw [inner_one nβ]; exact one_ne_zero))
    (key hψ nα (by rwa [iψα])) (key hψ nβ (by rw [iψβ]; norm_num)) (key nα nβ (by rw [iαβ]; simp [hs0]))
  have e3 : ⟪A' φ, A' ψ⟫ = ⟪φ, ψ⟫ := by
    rw [e2, inner_add_right, inner_smul_right, inner_smul_right, key hφ nα (by rwa [iφα]), key hφ nβ (by rw [iφβ]; norm_num)]
    exact ((congrArg (fun v => ⟪φ, v⟫) e1).trans (by rw [inner_add_right, inner_smul_right φ α, inner_smul_right φ β])).symm
  rw [← inner_conj_symm, e3, inner_conj_symm]

/-- Q7269076, **No-deleting theorem**: if the state space has at least two dimensions, then there is no linear isometry (in particular no
unitary map) of the joint space of two copies and an ancilla that deletes the second copy of every state, i.e. takes `ψ ⊗ ψ ⊗ A` to
`ψ ⊗ e ⊗ A'` for all unit vectors `ψ`, with a blank state `e` and a final state `A'` of the ancilla that do not depend on `ψ`. -/
theorem no_deleting (hH : ∃ x y : H, LinearIndependent ℂ ![x, y]) (e : H) (he : ‖e‖ = 1) (A A' : K) (hA : ‖A‖ = 1) :
    ¬ ∃ U : (H ⊗[ℂ] H) ⊗[ℂ] K →ₗᵢ[ℂ] (H ⊗[ℂ] H) ⊗[ℂ] K, ∀ ψ : H, ‖ψ‖ = 1 → U ((ψ ⊗ₜ ψ) ⊗ₜ A) = (ψ ⊗ₜ e) ⊗ₜ A' := by
  rintro ⟨U, hU⟩
  obtain ⟨x, y, hxy⟩ := hH
  have hx : x ≠ 0 := hxy.ne_zero 0
  have hy : y ≠ 0 := hxy.ne_zero 1
  have nx := norm_smul_inv_norm (𝕜 := ℂ) hx
  have ny := norm_smul_inv_norm (𝕜 := ℂ) hy
  set ψ := ((‖x‖⁻¹ : ℝ) : ℂ) • x
  have h1 := ancilla_keeps U e he A hA (fun _ => A') hU nx ny
  have h2 := ancilla_keeps U e he A hA (fun _ => A') hU nx nx
  rw [h2] at h1
  rw [inner_self_eq_norm_sq_to_K, nx] at h1
  have h3 := (inner_eq_one_iff_of_norm_eq_one nx ny).1 (by rw [← h1]; simp)
  rw [LinearIndependent.pair_iff] at hxy
  have h4 := (hxy ((‖x‖ : ℂ)⁻¹) (-(‖y‖ : ℂ)⁻¹) (by
    rw [neg_smul, ← sub_eq_add_neg, sub_eq_zero]; exact h3)).1
  simp [hx] at h4

end NoDeleting

/-! ### Kramers -/

section Kramers

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℂ V]

/-- A conjugate-linear map with the square `-1` on a finite-dimensional complex space: the dimension is even. -/
theorem even_of_antilinear {W : Type*} [AddCommGroup W] [Module ℂ W] [FiniteDimensional ℂ W] (J : W →ₛₗ[starRingEnd ℂ] W)
    (hJ : ∀ x, J (J x) = -x) : Even (finrank ℂ W) := by
  set n := finrank ℂ W
  let b : Basis (Fin n) ℂ W := finBasis ℂ W
  let A : Matrix (Fin n) (Fin n) ℂ := fun i j => b.repr (J (b j)) i
  have h : A * A.map (starRingEnd ℂ) = -1 := by
    ext i j
    have h1 : J (b j) = ∑ k, A k j • b k := (b.sum_repr _).symm
    have h2 := congrArg (fun w => b.repr w i) (hJ (b j))
    simp only [h1, map_sum, LinearMap.map_smulₛₗ] at h2
    simp only [map_smul, Finsupp.coe_finsetSum, Finset.sum_apply, Finsupp.coe_smul, Pi.smul_apply, smul_eq_mul, map_neg,
      Finsupp.coe_neg, Pi.neg_apply, b.repr_self] at h2
    rw [Matrix.mul_apply, Matrix.neg_apply, Matrix.one_apply]
    simp only [Matrix.map_apply]
    calc _ = ∑ k, (starRingEnd ℂ) (A k j) * b.repr (J (b k)) i := Finset.sum_congr rfl fun k _ => mul_comm _ _
      _ = _ := h2
      _ = _ := by rw [Finsupp.single_apply]
  have h1 := congrArg Matrix.det h
  have h3 : (A.map (starRingEnd ℂ)).det = (starRingEnd ℂ) A.det := ((starRingEnd ℂ).map_det A).symm
  rw [Matrix.det_mul, h3, Complex.mul_conj, Matrix.det_neg, Matrix.det_one, mul_one, Fintype.card_fin] at h1
  rcases Nat.even_or_odd n with h0 | h0
  · exact h0
  · rw [h0.neg_one_pow] at h1
    have h4 : Complex.normSq A.det = -1 := by exact_mod_cast h1
    linarith [Complex.normSq_nonneg A.det]

/-- Q1786419, **Kramers' theorem** (Kramers degeneracy): let `T` be an antiunitary operator with `T ^ 2 = -1` (the time reversal of a
system with half-integer total spin) that commutes with the Hamiltonian `H`. Then for every eigenstate `ψ` the state `T ψ` is an
eigenstate with the same energy that is orthogonal to `ψ`. So every energy level is at least doubly degenerate, and the
(finite) degree of degeneracy of every level is even. -/
theorem kramers (T : V →ₛₗᵢ[starRingEnd ℂ] V) (hT : ∀ x, T (T x) = -x) (H : V →ₗ[ℂ] V) (hH : ∀ x, H (T x) = T (H x)) (E : ℝ) :
    (∀ ψ : V, H ψ = (E : ℂ) • ψ → H (T ψ) = (E : ℂ) • T ψ ∧ ⟪ψ, T ψ⟫ = 0 ∧ ‖T ψ‖ = ‖ψ‖) ∧
    (FiniteDimensional ℂ (End.eigenspace H (E : ℂ)) → Even (finrank ℂ (End.eigenspace H (E : ℂ)))) := by
  have h1 : ∀ ψ : V, H ψ = (E : ℂ) • ψ → H (T ψ) = (E : ℂ) • T ψ := by
    intro ψ h
    rw [hH, h, LinearIsometry.map_smulₛₗ, Complex.conj_ofReal]
  refine ⟨fun ψ h => ⟨h1 ψ h, ?_, T.norm_map ψ⟩, fun hfd => ?_⟩
  · -- polarization: `T` conjugates the inner product
    have inner_T : ∀ x y : V, ⟪T x, T y⟫ = ⟪y, x⟫ := by
      intro x y
      have hI : ∀ z : V, T (Complex.I • z) = -(Complex.I • T z) := by
        intro z; rw [LinearIsometry.map_smulₛₗ, Complex.conj_I, neg_smul]
      rw [inner_eq_sum_norm_sq_div_four, inner_eq_sum_norm_sq_div_four y x]
      simp only [RCLike.I_to_complex]
      rw [← map_add, ← map_sub, T.norm_map, T.norm_map, ← sub_neg_eq_add (T x), ← hI, ← map_sub, T.norm_map, sub_eq_add_neg (T x),
        ← hI, ← map_add, T.norm_map, add_comm x y, norm_sub_rev x y]
      have e1 : ‖x - Complex.I • y‖ = ‖y + Complex.I • x‖ := by
        rw [show y + Complex.I • x = Complex.I • (x - Complex.I • y) by
          rw [smul_sub, smul_smul, Complex.I_mul_I]; module, norm_smul, Complex.norm_I, one_mul]
      have e2 : ‖x + Complex.I • y‖ = ‖y - Complex.I • x‖ := by
        rw [show y - Complex.I • x = (-Complex.I) • (x + Complex.I • y) by
          rw [smul_add, smul_smul, neg_mul, Complex.I_mul_I]; module, norm_smul, norm_neg, Complex.norm_I, one_mul]
      rw [e1, e2]
    have h2 := inner_T (T ψ) ψ
    rw [hT, inner_neg_left] at h2
    linear_combination (-1 / 2 : ℂ) * h2
  · let J : End.eigenspace H (E : ℂ) →ₛₗ[starRingEnd ℂ] End.eigenspace H (E : ℂ) :=
      { toFun := fun x => ⟨T x, End.mem_eigenspace_iff.2 (h1 x (End.mem_eigenspace_iff.1 x.2))⟩
        map_add' := fun x y => Subtype.ext (T.map_add x y)
        map_smul' := fun c x => Subtype.ext (T.map_smulₛₗ c x) }
    exact even_of_antilinear J fun x => Subtype.ext (hT x)

end Kramers

/-! ### Hellmann–Feynman -/

open Filter Topology in
/-- Q906809, **Hellmann–Feynman theorem**: let `H lam` be a family of operators with the derivative `H'` at `l₀`, `H l₀` symmetric, and
`ψ lam` eigenvectors with the energy `E lam` for `lam` near `l₀`, with `ψ` continuous at `l₀` and `‖ψ l₀‖ = 1`. Then `E` is differentiable
at `l₀` and its derivative is the expectation `⟨ψ l₀, H' ψ l₀⟩`. (Differentiability of `E` and of `ψ` need not be assumed.) -/
theorem hellmann_feynman {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℂ V] {H : ℝ → V →L[ℂ] V} {H' : V →L[ℂ] V}
    {E : ℝ → ℝ} {ψ : ℝ → V} {l₀ : ℝ} (hH : HasDerivAt H H' l₀) (hs : (H l₀ : V →ₗ[ℂ] V).IsSymmetric) (hψ : ContinuousAt ψ l₀)
    (h1 : ‖ψ l₀‖ = 1) (hE : ∀ᶠ l in 𝓝 l₀, H l (ψ l) = (E l : ℂ) • ψ l) :
    HasDerivAt E (RCLike.re ⟪ψ l₀, H' (ψ l₀)⟫) l₀ := by
  have hE0 : H l₀ (ψ l₀) = (E l₀ : ℂ) • ψ l₀ := hE.self_of_nhds
  rw [hasDerivAt_iff_tendsto_slope] at hH ⊢
  have hψ' : Tendsto ψ (𝓝[≠] l₀) (𝓝 (ψ l₀)) := hψ.mono_left nhdsWithin_le_nhds
  have t1 : Tendsto (fun l => ⟪ψ l₀, ψ l⟫) (𝓝[≠] l₀) (𝓝 1) := by
    have := (tendsto_const_nhds (x := ψ l₀)).inner (𝕜 := ℂ) hψ'
    rwa [inner_one h1] at this
  have t2 : Tendsto (fun l => ⟪ψ l₀, slope H l₀ l (ψ l)⟫) (𝓝[≠] l₀) (𝓝 ⟪ψ l₀, H' (ψ l₀)⟫) :=
    (tendsto_const_nhds (x := ψ l₀)).inner 
      (((isBoundedBilinearMap_apply (𝕜 := ℂ) (E := V) (F := V)).continuous.tendsto (H', ψ l₀)).comp
        ((show Tendsto (slope H l₀) (𝓝[≠] l₀) (𝓝 H') from hH).prodMk_nhds hψ'))
  have t3 := (RCLike.continuous_re (K := ℂ)).continuousAt.tendsto.comp (t2.div t1 one_ne_zero)
  rw [div_one] at t3
  refine t3.congr' ?_
  have hne : ∀ᶠ l in 𝓝[≠] l₀, ⟪ψ l₀, ψ l⟫ ≠ 0 := t1.eventually_ne one_ne_zero
  filter_upwards [hne, hE.filter_mono nhdsWithin_le_nhds, self_mem_nhdsWithin] with l hl hEl hll
  have hc : (l - l₀ : ℂ) ≠ 0 := by rw [← Complex.ofReal_sub]; exact_mod_cast sub_ne_zero.2 hll
  have e : ⟪ψ l₀, slope H l₀ l (ψ l)⟫ = ((slope E l₀ l : ℝ) : ℂ) * ⟪ψ l₀, ψ l⟫ := by
    have e1 : ⟪ψ l₀, H l₀ (ψ l)⟫ = (E l₀ : ℂ) * ⟪ψ l₀, ψ l⟫ := by
      have := hs (ψ l₀) (ψ l)
      simp only [ContinuousLinearMap.coe_coe] at this
      rw [← this, hE0, inner_smul_left, Complex.conj_ofReal]
    have e2 : slope H l₀ l (ψ l) = ((l - l₀)⁻¹ : ℝ) • (H l (ψ l) - H l₀ (ψ l)) := by
      rw [slope_def_module]; rfl
    rw [e2, hEl, ← Complex.coe_smul, inner_smul_right, inner_sub_right, inner_smul_right, e1, slope_def_field]
    push_cast; field_simp
  simp only [Function.comp, Pi.div_apply]
  rw [e, mul_div_cancel_right₀ _ hl]; exact Complex.ofReal_re _

/-! ### No-communication -/

open Matrix Kronecker

variable {m m' n ι : Type*} [Fintype m] [Fintype m'] [Fintype n] [DecidableEq m] [DecidableEq n] [DecidableEq m'] [Fintype ι]

/-- The reduced state of the second subsystem: the partial trace over the first one. -/
def reduced (ρ : Matrix (m × n) (m × n) ℂ) : Matrix n n ℂ := fun j j' => ∑ i, ρ (i, j) (i, j')

/-- The state after the first party has applied a quantum operation with the Kraus operators `K i` to its subsystem (this covers
unitary evolution and measurements whose result is not communicated). -/
def afterLocal (K : ι → Matrix m' m ℂ) (ρ : Matrix (m × n) (m × n) ℂ) : Matrix (m' × n) (m' × n) ℂ :=
  ∑ i, (K i ⊗ₖ (1 : Matrix n n ℂ)) * ρ * (K i ⊗ₖ (1 : Matrix n n ℂ))ᴴ

/-- The reduced state gives all expectations of the second subsystem. -/
theorem trace_reduced (ρ : Matrix (m × n) (m × n) ℂ) (B : Matrix n n ℂ) :
    (((1 : Matrix m m ℂ) ⊗ₖ B) * ρ).trace = (B * reduced ρ).trace := by
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, kroneckerMap_apply, Fintype.sum_prod_type, reduced, Matrix.one_apply,
    ite_mul, one_mul, zero_mul, Finset.sum_ite_irrel, Finset.sum_const_zero, Finset.sum_ite_eq, Finset.mem_univ, if_true,
    Finset.mul_sum]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun j _ => Finset.sum_comm

/-- Q3984056, **No-communication theorem**: whatever quantum operation the first party applies to its part of a shared state `ρ` (Kraus
operators `K i` with `∑ K i * K i = 1`), the reduced state of the second party does not change; so the probability of every
outcome of every measurement of the second party (given by an effect `B`) does not change either. -/
theorem no_communication (K : ι → Matrix m' m ℂ) (hK : ∑ i, (K i)ᴴ * K i = 1) (ρ : Matrix (m × n) (m × n) ℂ) :
    reduced (afterLocal K ρ) = reduced ρ ∧
      ∀ B : Matrix n n ℂ, (((1 : Matrix m' m' ℂ) ⊗ₖ B) * afterLocal K ρ).trace = (((1 : Matrix m m ℂ) ⊗ₖ B) * ρ).trace := by
  have h2 : ∀ B : Matrix n n ℂ, (((1 : Matrix m' m' ℂ) ⊗ₖ B) * afterLocal K ρ).trace = (((1 : Matrix m m ℂ) ⊗ₖ B) * ρ).trace := by
    intro B
    have e : ∀ i, (((1 : Matrix m' m' ℂ) ⊗ₖ B) * ((K i ⊗ₖ (1 : Matrix n n ℂ)) * ρ * (K i ⊗ₖ (1 : Matrix n n ℂ))ᴴ)).trace =
        ((((K i)ᴴ * K i) ⊗ₖ B) * ρ).trace := by
      intro i
      rw [← Matrix.mul_assoc, ← Matrix.mul_assoc, Matrix.trace_mul_comm, ← Matrix.mul_assoc, ← Matrix.mul_assoc,
        conjTranspose_kronecker, conjTranspose_one, ← mul_kronecker_mul, ← mul_kronecker_mul, Matrix.mul_one, Matrix.mul_one,
        Matrix.one_mul]
    rw [afterLocal, Finset.mul_sum, Matrix.trace_sum]
    simp_rw [e]
    rw [← Matrix.trace_sum, ← Finset.sum_mul, ← hK]
    congr 2
    ext ⟨a, b⟩ ⟨c, d⟩
    simp [Matrix.sum_apply, Finset.sum_mul]
  refine ⟨?_, h2⟩
  ext j j'
  have h3 := h2 (Matrix.single j' j 1)
  rw [trace_reduced, trace_reduced, Matrix.trace_single_mul, Matrix.trace_single_mul] at h3
  simpa using h3

end Thousand.Quantum
