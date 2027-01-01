import Mathlib.Analysis.InnerProductSpace.TensorProduct
import Mathlib.Analysis.InnerProductSpace.Orthonormal
import Mathlib.Tactic

/-! # Three short theorems: Shannon's expansion, no-cloning, maximum power -/

namespace Thousand.AppliedShort

/-! ## Shannon's expansion -/

/-- Q2277040, **Shannon's expansion theorem**: a Boolean function `f` of any family of variables is, for every
variable `i`, the join of `x i` with the positive cofactor and of `¬ x i` with the negative cofactor:
`f = xᵢ · f|xᵢ=1 + xᵢ' · f|xᵢ=0`. The cofactors do not depend on `x i`, and the join is also an exclusive or. -/
theorem shannon_expansion {ι : Type*} [DecidableEq ι] (f : (ι → Bool) → Bool) (i : ι) :
    (∀ x, f x = ((x i && f (Function.update x i true)) || (!x i && f (Function.update x i false)))) ∧
    (∀ x, f x = ((x i && f (Function.update x i true)) ^^ (!x i && f (Function.update x i false)))) ∧
    ∀ (b c : Bool) x, f (Function.update (Function.update x i c) i b) = f (Function.update x i b) := by
  have key : ∀ (x : ι → Bool) b, x i = b → Function.update x i b = x := by
    rintro x b rfl; simp
  refine ⟨fun x => ?_, fun x => ?_, fun b c x => by simp⟩ <;>
  · cases h : x i <;> simp [key x _ h]

/-- Q2277040, the dual form (product of sums): `f = (xᵢ + f|xᵢ=0) · (xᵢ' + f|xᵢ=1)`. -/
theorem shannon_expansion_dual {ι : Type*} [DecidableEq ι] (f : (ι → Bool) → Bool) (i : ι) (x : ι → Bool) :
    f x = ((x i || f (Function.update x i false)) && (!x i || f (Function.update x i true))) := by
  have key : ∀ b, x i = b → Function.update x i b = x := by
    rintro b rfl; simp
  cases h : x i <;> simp [key _ h]

/-! ## No-cloning -/

open scoped TensorProduct InnerProductSpace

/-- Q1751823, **No-cloning theorem**: let `H` be a complex inner product space with two orthonormal vectors
(dimension at least 2). There is no linear isometry `U` of `H ⊗ H` (in particular no unitary operator) and no unit
"blank" state `e` such that `U (ψ ⊗ e)` is `ψ ⊗ ψ` up to a phase for every unit vector `ψ`. -/
theorem no_cloning {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (hH : ∃ v : Fin 2 → H, Orthonormal ℂ v) :
    ¬ ∃ (U : H ⊗[ℂ] H →ₗᵢ[ℂ] H ⊗[ℂ] H) (e : H), ‖e‖ = 1 ∧
      ∀ ψ : H, ‖ψ‖ = 1 → ∃ c : ℂ, ‖c‖ = 1 ∧ U (ψ ⊗ₜ e) = c • (ψ ⊗ₜ ψ) := by
  rintro ⟨U, e, he, h⟩
  obtain ⟨v, hv⟩ := hH
  have h0 : ⟪v 0, v 0⟫_ℂ = 1 := by simp [inner_self_eq_norm_sq_to_K, hv.1 0]
  have h1 : ⟪v 1, v 1⟫_ℂ = 1 := by simp [inner_self_eq_norm_sq_to_K, hv.1 1]
  have h01 : ⟪v 0, v 1⟫_ℂ = 0 := hv.2 (by decide)
  have h10 : ⟪v 1, v 0⟫_ℂ = 0 := hv.2 (by decide)
  set ψ : H := (3 / 5 : ℂ) • v 0 + (4 / 5 : ℂ) • v 1 with hψ
  have hin : ⟪v 0, ψ⟫_ℂ = 3 / 5 := by
    rw [hψ, inner_add_right, inner_smul_right, inner_smul_right, h0, h01]; ring
  have hn : ‖ψ‖ = 1 := by
    have : ⟪ψ, ψ⟫_ℂ = 1 := by
      simp only [hψ, inner_add_right, inner_add_left, inner_smul_right, inner_smul_left, h0, h01, h1, h10,
        map_div₀, Complex.conj_ofNat]
      norm_num
    have h2 : ((‖ψ‖ ^ 2 : ℝ) : ℂ) = 1 := by
      rw [← this, inner_self_eq_norm_sq_to_K]; norm_cast
    have h3 : ‖ψ‖ ^ 2 = 1 := by exact_mod_cast h2
    nlinarith [norm_nonneg ψ]
  obtain ⟨c, hc, hU⟩ := h _ (hv.1 0)
  obtain ⟨d, hd, hU'⟩ := h _ hn
  have h2 := U.inner_map_map (v 0 ⊗ₜ e) (ψ ⊗ₜ e)
  rw [hU, hU', TensorProduct.smul_tmul', TensorProduct.smul_tmul', TensorProduct.inner_tmul,
    TensorProduct.inner_tmul, inner_smul_left, inner_smul_right, hin, inner_self_eq_norm_sq_to_K, he] at h2
  have h3 := congrArg norm h2
  simp [hc, hd] at h3
  norm_num at h3

/-- The unitary case of `no_cloning`, as usually stated. -/
theorem no_cloning_unitary {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (hH : ∃ v : Fin 2 → H, Orthonormal ℂ v) :
    ¬ ∃ (U : H ⊗[ℂ] H ≃ₗᵢ[ℂ] H ⊗[ℂ] H) (e : H), ‖e‖ = 1 ∧
      ∀ ψ : H, ‖ψ‖ = 1 → ∃ c : ℂ, ‖c‖ = 1 ∧ U (ψ ⊗ₜ e) = c • (ψ ⊗ₜ ψ) :=
  fun ⟨U, e, he, h⟩ => no_cloning hH ⟨U.toLinearIsometry, e, he, h⟩

/-! ## Maximum power transfer -/

/-- Power `R I²` in a load `R`, when a source with voltage `V` and internal resistance `Rs` drives the current
`I = V / (Rs + R)` (Ohm's law for the series circuit). -/
noncomputable def loadPower (V Rs R : ℝ) : ℝ := R * (V / (Rs + R)) ^ 2

/-- Q17103352, **Maximum power theorem**: for a source of voltage `V ≠ 0` and internal resistance `Rs > 0`, the
power in a load `R ≥ 0` is at most `V² / (4 Rs)`, and this maximum is attained exactly for `R = Rs`. -/
theorem maximum_power {V Rs : ℝ} (hV : V ≠ 0) (hRs : 0 < Rs) :
    loadPower V Rs Rs = V ^ 2 / (4 * Rs) ∧
    ∀ R, 0 ≤ R → loadPower V Rs R ≤ loadPower V Rs Rs ∧
      (loadPower V Rs R = loadPower V Rs Rs ↔ R = Rs) := by
  have h1 : loadPower V Rs Rs = V ^ 2 / (4 * Rs) := by
    unfold loadPower; field_simp; ring
  have key : ∀ R, 0 ≤ R → loadPower V Rs Rs - loadPower V Rs R
      = V ^ 2 * (R - Rs) ^ 2 / (4 * Rs * (Rs + R) ^ 2) := by
    intro R hR
    have : Rs + R ≠ 0 := by positivity
    rw [h1]; unfold loadPower; field_simp; ring
  refine ⟨h1, fun R hR => ?_⟩
  have hp : 0 < 4 * Rs * (Rs + R) ^ 2 := by positivity
  have hV2 : 0 < V ^ 2 := by positivity
  refine ⟨sub_nonneg.1 (key R hR ▸ by positivity), fun h => ?_, fun h => h ▸ rfl⟩
  have h2 := key R hR
  rw [h, sub_self, eq_comm, div_eq_zero_iff] at h2
  rcases h2 with h2 | h2
  · have := (mul_eq_zero.1 h2).resolve_left hV2.ne'
    exact sub_eq_zero.1 (pow_eq_zero_iff two_ne_zero |>.1 this)
  · exact absurd h2 hp.ne'

/-- Mean power `(1/2) |I|² Re Z` in a load of impedance `Z`, when an alternating source with voltage amplitude `V`
and internal impedance `Zs` drives the current amplitude `I = V / (Zs + Z)`. -/
noncomputable def loadPowerAC (V Zs Z : ℂ) : ℝ := ‖V / (Zs + Z)‖ ^ 2 * Z.re / 2

/-- Q17103352, **Maximum power theorem, alternating current**: for a source of internal impedance `Zs` with positive
resistance, the mean power in a load with nonnegative resistance is largest exactly for the conjugate impedance
(impedance matching). -/
theorem maximum_power_ac {V Zs : ℂ} (hV : V ≠ 0) (hZs : 0 < Zs.re) (Z : ℂ) (hZ : 0 ≤ Z.re) :
    loadPowerAC V Zs Z ≤ loadPowerAC V Zs (star Zs) ∧
      (loadPowerAC V Zs Z = loadPowerAC V Zs (star Zs) ↔ Z = star Zs) := by
  have hn : ∀ W : ℂ, 0 ≤ W.re → loadPowerAC V Zs W =
      ‖V‖ ^ 2 * W.re / (2 * ((Zs.re + W.re) ^ 2 + (Zs.im + W.im) ^ 2)) := by
    intro W _
    rw [loadPowerAC, norm_div, div_pow, ← Complex.normSq_eq_norm_sq (Zs + W), Complex.normSq_apply, Complex.add_re,
      Complex.add_im, div_mul_eq_mul_div, div_div]
    congr 1; ring
  have hm : loadPowerAC V Zs (star Zs) = ‖V‖ ^ 2 / (8 * Zs.re) := by
    rw [hn _ (by simpa using hZs.le)]
    simp only [Complex.star_def, Complex.conj_re, Complex.conj_im]
    field_simp; ring
  have hD : 0 < (Zs.re + Z.re) ^ 2 + (Zs.im + Z.im) ^ 2 := by positivity
  have key : loadPowerAC V Zs (star Zs) - loadPowerAC V Zs Z = ‖V‖ ^ 2 * ((Zs.re - Z.re) ^ 2 + (Zs.im + Z.im) ^ 2)
      / (8 * Zs.re * ((Zs.re + Z.re) ^ 2 + (Zs.im + Z.im) ^ 2)) := by
    rw [hm, hn Z hZ]; field_simp; ring
  have hV2 : 0 < ‖V‖ ^ 2 := by positivity
  refine ⟨sub_nonneg.1 (key ▸ by positivity), fun h => ?_, fun h => h ▸ rfl⟩
  rw [h, sub_self, eq_comm, div_eq_zero_iff] at key
  have h3 := (mul_eq_zero.1 (key.resolve_right (by positivity))).resolve_left hV2.ne'
  have h4 : Zs.re - Z.re = 0 := by nlinarith [sq_nonneg (Zs.re - Z.re), sq_nonneg (Zs.im + Z.im)]
  have h5 : Zs.im + Z.im = 0 := by nlinarith [sq_nonneg (Zs.re - Z.re), sq_nonneg (Zs.im + Z.im)]
  apply Complex.ext <;> simp <;> linarith

end Thousand.AppliedShort
