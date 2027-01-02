import Thousand.AnalysisHilleYosida

/-! # The Lumer–Phillips theorem -/

open Filter Topology
open Thousand.HilleYosida

namespace Thousand.LumerPhillips

variable {𝕜 E : Type*} [RCLike 𝕜] [NormedAddCommGroup E] [NormedSpace ℝ E] [NormedSpace 𝕜 E]
  [IsScalarTower ℝ 𝕜 E]

/-- `A` is dissipative: `‖(c - A) x‖ ≥ c ‖x‖` for all `c > 0` and `x` in the domain of `A`. -/
def Dissipative (A : E →ₗ.[𝕜] E) : Prop :=
  ∀ c : ℝ, 0 < c → ∀ x : A.domain, c * ‖(x : E)‖ ≤ ‖c • (x : E) - A x‖

/-- The range of `c - A` is the whole space. -/
def RangeTop (A : E →ₗ.[𝕜] E) (c : ℝ) : Prop := ∀ y : E, ∃ x : A.domain, c • (x : E) - A x = y

/-- For a dissipative operator, surjectivity of `c - A` gives the resolvent with its bound. -/
lemma exists_resolvent {A : E →ₗ.[𝕜] E} (hA : Dissipative A) {c : ℝ} (hc : 0 < c) (h : RangeTop A c) :
    ∃ R : E →L[𝕜] E, IsResolvent A c R ∧ ‖R‖ ≤ 1 / c := by
  choose g hg using h
  have huniq : ∀ x y : A.domain, c • (x : E) - A x = c • (y : E) - A y → x = y := fun x y hxy => by
    have h1 := hA c hc (x - y)
    have h2 : c • ((x - y : A.domain) : E) - A (x - y) = 0 := by
      rw [LinearPMap.map_sub, Submodule.coe_sub, smul_sub, sub_sub_sub_comm, hxy, sub_self]
    rw [h2, norm_zero] at h1
    have h3 : ‖((x - y : A.domain) : E)‖ ≤ 0 := nonpos_of_mul_nonpos_right h1 hc
    exact sub_eq_zero.1 (Subtype.ext (norm_le_zero_iff.1 h3))
  have hsm : ∀ (a : 𝕜) (x : E), c • (a • x) = a • (c • x) := fun a x => by
    rw [← algebraMap_smul 𝕜 c, ← algebraMap_smul 𝕜 c, smul_comm]
  let R₀ : E →ₗ[𝕜] E :=
    { toFun := fun y => g y
      map_add' := fun y z => by
        rw [← Submodule.coe_add]; congr 1
        refine huniq _ _ ?_
        rw [hg, LinearPMap.map_add, Submodule.coe_add, smul_add, add_sub_add_comm, hg, hg]
      map_smul' := fun a y => by
        rw [RingHom.id_apply, ← Submodule.coe_smul]; congr 1
        refine huniq _ _ ?_
        rw [hg, LinearPMap.map_smul, Submodule.coe_smul, hsm, ← smul_sub, hg] }
  have hb : ∀ y, ‖R₀ y‖ ≤ 1 / c * ‖y‖ := fun y => by
    have h1 := hA c hc (g y)
    rw [hg] at h1
    rw [one_div, ← div_eq_inv_mul, le_div_iff₀ hc, mul_comm]; exact h1
  refine ⟨R₀.mkContinuous (1 / c) hb, ⟨fun x => ⟨(g x).2, hg x⟩, fun x => ?_⟩,
    LinearMap.mkContinuous_norm_le _ (by positivity) _⟩
  exact congrArg Subtype.val (huniq (g (c • (x : E) - A x)) x (hg _))

/-- Surjectivity propagates from `c` to all `d` with `|d - c| < c`. -/
lemma rangeTop_near [CompleteSpace E] {A : E →ₗ.[𝕜] E} (hA : Dissipative A) {c d : ℝ} (hc : 0 < c)
    (h : RangeTop A c) (hd : |c - d| < c) : RangeTop A d := by
  letI := HilleYosida.algReal (𝕜 := 𝕜) (E := E)
  obtain ⟨R, hR, hRn⟩ := exists_resolvent hA hc h
  have hn : ‖(c - d) • R‖ < 1 := by
    rw [norm_smul, Real.norm_eq_abs]
    calc |c - d| * ‖R‖ ≤ |c - d| * (1 / c) := by gcongr
      _ < c * (1 / c) := by gcongr
      _ = 1 := by field_simp
  intro y
  let U := Units.oneSub ((c - d) • R) hn
  let z := (↑U⁻¹ : E →L[𝕜] E) y
  have hz : z - (c - d) • R z = y := by
    have h1 : (U : E →L[𝕜] E) z = y := congrArg (fun L : E →L[𝕜] E => L y) U.mul_inv
    exact h1
  obtain ⟨h1, h2⟩ := hR.1 z
  refine ⟨⟨R z, h1⟩, ?_⟩
  change d • R z - A ⟨R z, h1⟩ = y
  calc d • R z - A ⟨R z, h1⟩ = (c • R z - A ⟨R z, h1⟩) - (c - d) • R z := by module
    _ = y := by rw [h2, hz]

/-- Q1602819, **Lumer–Phillips theorem**: a linear operator `A`, defined on a subspace of a real or complex
Banach space `E`, generates a strongly continuous semigroup of contractions if and only if its domain is
dense, it is dissipative (`‖(c - A) x‖ ≥ c ‖x‖` for `c > 0`), and `c₀ - A` is surjective for some `c₀ > 0`. -/
theorem lumer_phillips [CompleteSpace E] (A : E →ₗ.[𝕜] E) :
    (∃ T : ℝ → E →L[𝕜] E, IsC0Semigroup T ∧ (∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ 1) ∧ IsGenerator A T) ↔
    Dense (A.domain : Set E) ∧ Dissipative A ∧ ∃ c₀ : ℝ, 0 < c₀ ∧ RangeTop A c₀ := by
  constructor
  · intro h
    obtain ⟨-, hd, hres⟩ := (hille_yosida_contraction A).1 h
    refine ⟨hd, fun c hc x => ?_, 1, one_pos, fun y => ?_⟩
    · obtain ⟨R, hR, hn⟩ := hres c hc
      have h1 : ‖(x : E)‖ ≤ 1 / c * ‖c • (x : E) - A x‖ := by
        conv_lhs => rw [← hR.2 x]
        exact R.le_of_opNorm_le hn _
      calc c * ‖(x : E)‖ ≤ c * (1 / c * ‖c • (x : E) - A x‖) := by gcongr
        _ = _ := by field_simp
    · obtain ⟨R, hR, -⟩ := hres 1 one_pos
      obtain ⟨h1, h2⟩ := hR.1 y
      exact ⟨⟨R y, h1⟩, h2⟩
  · rintro ⟨hd, hA, c₀, hc₀, h₀⟩
    have hall : ∀ c : ℝ, 0 < c → RangeTop A c := by
      have hpow : ∀ n : ℕ, RangeTop A ((3 / 2 : ℝ) ^ n * c₀) := fun n => by
        induction n with
        | zero => simpa using h₀
        | succ n ih =>
          have hpos : 0 < (3 / 2 : ℝ) ^ n * c₀ := by positivity
          refine rangeTop_near hA hpos ih ?_
          rw [pow_succ, abs_lt]; constructor <;> nlinarith
      intro c hc
      obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (c / c₀) (by norm_num : (1 : ℝ) < 3 / 2)
      rw [div_lt_iff₀ hc₀] at hn
      refine rangeTop_near hA (by positivity) (hpow n) ?_
      rw [abs_lt]; constructor <;> linarith
    obtain ⟨T, h1, h2, h3⟩ := exists_semigroup (A := A) (M := 1) (ω := 0) hd fun c hc => by
      obtain ⟨R, hR, hn⟩ := exists_resolvent hA hc (hall c hc)
      refine ⟨R, hR, fun n hn1 => ?_⟩
      rw [sub_zero, ← one_div_pow]
      exact (norm_pow_le' R hn1).trans (pow_le_pow_left₀ (norm_nonneg _) hn n)
    exact ⟨T, h1, fun t ht => by simpa using h2 t ht, h3⟩

end Thousand.LumerPhillips
