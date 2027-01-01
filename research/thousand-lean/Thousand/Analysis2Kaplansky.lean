import Thousand.Analysis2Bicommutant
import Thousand.Analysis2Tools
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Basic
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Isometric
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Commute
import Mathlib.Analysis.CStarAlgebra.ContinuousLinearMap
import Mathlib.Analysis.InnerProductSpace.Dual
import Mathlib.Topology.ContinuousMap.Weierstrass

/-! # The Kaplansky density theorem -/

open Set Topology Polynomial
open scoped InnerProductSpace

namespace Thousand.Kaplansky

/-! ## Functional calculus -/

section Calculus

variable {𝔄 : Type*} [CStarAlgebra 𝔄]

lemma spectrum_sub (b : 𝔄) : spectrum ℝ (star b * b) ⊆ Icc 0 ‖star b * b‖ := fun s hs => by
  have h0 := spectrum_star_mul_self_nonneg s hs
  have h1 := spectrum.norm_le_norm_mul_of_mem hs
  rcases subsingleton_or_nontrivial 𝔄 with h | h
  · rw [spectrum.of_subsingleton] at hs; exact hs.elim
  · rw [CStarRing.norm_one, mul_one, Real.norm_of_nonneg h0] at h1
    exact ⟨h0, h1⟩

lemma cfc_approx (b : 𝔄) {f : ℝ → ℝ} (hf : ContinuousOn f (Icc 0 ‖star b * b‖)) {ε : ℝ} (hε : 0 < ε) :
    ∃ p : ℝ[X], ‖aeval (star b * b) p - cfc f (star b * b)‖ ≤ ε := by
  obtain ⟨p, hp⟩ := exists_polynomial_near_of_continuousOn 0 ‖star b * b‖ f hf ε hε
  have hsa : IsSelfAdjoint (star b * b) := IsSelfAdjoint.star_mul_self b
  refine ⟨p, ?_⟩
  rw [← cfc_polynomial p (star b * b) hsa,
    ← cfc_sub p.eval f (star b * b) p.continuous.continuousOn (hf.mono (spectrum_sub b))]
  exact norm_cfc_le hε.le fun s hs => (hp s (spectrum_sub b hs)).le

/-- The inverse of `1 + b* b`. -/
lemma exists_inv (b : 𝔄) : ∃ g : 𝔄, star g = g ∧ (1 + star b * b) * g = 1 ∧
    ∀ ε > 0, ∃ p : ℝ[X], ‖aeval (star b * b) p - g‖ ≤ ε := by
  have hsa : IsSelfAdjoint (star b * b) := IsSelfAdjoint.star_mul_self b
  have hc : ContinuousOn (fun s : ℝ => (1 + s)⁻¹) (Icc 0 ‖star b * b‖) :=
    ContinuousOn.inv₀ (f := fun s : ℝ => 1 + s) (by fun_prop) fun s hs => by
      have := hs.1; change 1 + s ≠ 0; positivity
  have hc' := hc.mono (spectrum_sub b)
  refine ⟨cfc (fun s : ℝ => (1 + s)⁻¹) (star b * b), (cfc_predicate _ _ : IsSelfAdjoint _), ?_,
    fun ε hε => cfc_approx b hc hε⟩
  have h1 : 1 + star b * b = cfc (fun s : ℝ => 1 + s) (star b * b) := by
    rw [cfc_const_add (1 : ℝ) (fun s => s) (star b * b), cfc_id' ℝ (star b * b), map_one]
  conv_lhs => rw [h1, ← cfc_mul (fun s : ℝ => 1 + s) (fun s : ℝ => (1 + s)⁻¹) (star b * b) (by fun_prop) hc']
  rw [← cfc_one ℝ (star b * b)]
  refine cfc_congr fun s hs => ?_
  have := (spectrum_sub b hs).1
  exact mul_inv_cancel₀ (by positivity)

/-- For a contraction `t` there is `d = (1 + √(1 - t* t))⁻¹`, and `k = t d` satisfies `t (1 + k* k) = 2 k`. -/
lemma exists_root {t : 𝔄} (ht : ‖t‖ ≤ 1) : ∃ d : 𝔄, star d = d ∧ 1 + d * (star t * t) * d = (2 : ℝ) • d ∧
    (Commute (star t * t) t → Commute d t) ∧ ∀ ε > 0, ∃ p : ℝ[X], ‖aeval (star t * t) p - d‖ ≤ ε := by
  have hsa : IsSelfAdjoint (star t * t) := IsSelfAdjoint.star_mul_self t
  let h : ℝ → ℝ := fun s => (1 + √(1 - s))⁻¹
  have hc : Continuous h := Continuous.inv₀ (f := fun s : ℝ => 1 + √(1 - s)) (by fun_prop) fun s => by
    change 1 + √(1 - s) ≠ 0; positivity
  have hco : ContinuousOn h (spectrum ℝ (star t * t)) := hc.continuousOn
  refine ⟨cfc h (star t * t), (cfc_predicate _ _ : IsSelfAdjoint _), ?_, fun hct => hct.cfc_real h,
    fun ε hε => cfc_approx t hc.continuousOn hε⟩
  have h1 : 1 + cfc h (star t * t) * (star t * t) * cfc h (star t * t) =
      cfc (fun s : ℝ => 1 + h s * s * h s) (star t * t) := by
    rw [cfc_const_add (1 : ℝ) (fun s => h s * s * h s) (star t * t) (by fun_prop),
      cfc_mul (fun s => h s * s) h (star t * t) (by fun_prop) hco,
      cfc_mul h (fun s => s) (star t * t) hco (by fun_prop), cfc_id' ℝ (star t * t), map_one]
  rw [h1, ← cfc_const_mul (2 : ℝ) h (star t * t) hco, ]
  refine cfc_congr fun s hs => ?_
  have h2 := spectrum_sub t hs
  have h3 : s ≤ 1 := h2.2.trans (by rw [CStarRing.norm_star_mul_self]; exact mul_le_one₀ ht (norm_nonneg _) ht)
  have h4 := Real.sq_sqrt (sub_nonneg.2 h3)
  have h5 : 0 < 1 + √(1 - s) := by positivity
  simp only [h]
  generalize √(1 - s) = c at h4 h5
  obtain rfl : s = 1 - c ^ 2 := by linarith
  field_simp
  ring

/-- A set closed under sums, real multiples and multiplication by `m` on the right is closed under
multiplication by polynomials in `m`. -/
lemma poly_mem {Q : 𝔄 → Prop} {m b : 𝔄} (hadd : ∀ x y, Q x → Q y → Q (x + y))
    (hsmul : ∀ (r : ℝ) x, Q x → Q (r • x)) (hmul : ∀ x, Q x → Q (x * m)) (hb : Q b) (p : ℝ[X]) :
    Q (b * aeval m p) := by
  have hpow : ∀ n : ℕ, Q (b * m ^ n) := fun n => by
    induction n with
    | zero => simpa using hb
    | succ n ih => rw [pow_succ, ← mul_assoc]; exact hmul _ ih
  induction p using Polynomial.induction_on' with
  | add p q hp hq => rw [map_add, mul_add]; exact hadd _ _ hp hq
  | monomial n r =>
    rw [aeval_monomial, Algebra.algebraMap_eq_smul_one, smul_mul_assoc, one_mul, mul_smul_comm]
    exact hsmul _ _ (hpow n)

lemma star_aeval {m : 𝔄} (hm : star m = m) (p : ℝ[X]) : star (aeval m p) = aeval m p := by
  rw [← cfc_polynomial p m (show IsSelfAdjoint m from hm)]
  exact (cfc_predicate (R := ℝ) (p := IsSelfAdjoint) p.eval m).star_eq

end Calculus

/-! ## Operators -/

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- `T` is in the closure of `S` in the strong operator topology. -/
def Cl (S : Set (H →L[ℂ] H)) (T : H →L[ℂ] H) : Prop :=
  ∀ (s : Finset H) (ε : ℝ), 0 < ε → ∃ A ∈ S, ∀ x ∈ s, ‖(T - A) x‖ < ε

/-- A real functional on a complex Hilbert space is the real part of an inner product. -/
lemma riesz_real (g : H →L[ℝ] ℝ) : ∃ v : H, ∀ w, g w = (⟪v, w⟫_ℂ).re := by
  refine ⟨(InnerProductSpace.toDual ℂ H).symm (StrongDual.extendRCLike (𝕜 := ℂ) g), fun w => ?_⟩
  rw [InnerProductSpace.toDual_symm_apply, StrongDual.extendRCLike_apply]
  simp

/-- An operator in the strong closure of a *-algebra is approximated, together with its adjoint, by operators of
the algebra and their adjoints. -/
lemma two_sided (A : NonUnitalStarSubalgebra ℂ (H →L[ℂ] H)) {T : H →L[ℂ] H} (hT : Cl (A : Set (H →L[ℂ] H)) T)
    (s : Finset H) {ε : ℝ} (hε : 0 < ε) :
    ∃ b ∈ A, ∀ x ∈ s, ‖(T - b) x‖ < ε ∧ ‖(star T - star b) x‖ < ε := by
  let Φ : (H →L[ℂ] H) → (s → H) × (s → H) := fun b => (fun x => b x, fun x => star b x)
  let S₀ : Submodule ℝ ((s → H) × (s → H)) :=
    { carrier := Φ '' A
      add_mem' := by
        rintro _ _ ⟨a, ha, rfl⟩ ⟨b, hb, rfl⟩
        exact ⟨a + b, add_mem ha hb, by ext x <;> simp [Φ]⟩
      zero_mem' := ⟨0, zero_mem A, by ext x <;> simp [Φ]⟩
      smul_mem' := by
        rintro c _ ⟨a, ha, rfl⟩
        exact ⟨(c : ℂ) • a, SMulMemClass.smul_mem _ ha, by ext x <;> simp [Φ]⟩ }
  have key : Φ T ∈ S₀.topologicalClosure := by
    by_contra hcon
    obtain ⟨F, hF1, hF2⟩ := Analysis2Tools.exists_separating (𝕜 := ℝ) S₀.isClosed_topologicalClosure hcon
    classical
    have hdec : ∀ z : (s → H) × (s → H), F z =
        ∑ i, F (ContinuousLinearMap.inl ℝ (s → H) (s → H) (ContinuousLinearMap.single ℝ (fun _ : s => H) i (z.1 i)))
        + ∑ i, F (ContinuousLinearMap.inr ℝ (s → H) (s → H)
            (ContinuousLinearMap.single ℝ (fun _ : s => H) i (z.2 i))) := fun z => by
      rw [← map_sum F, ← map_sum F, ← map_add F]
      congr 1
      ext i <;> simp [Prod.fst_sum, Prod.snd_sum, Finset.sum_apply, Pi.single_apply]
    choose v hv using fun i : s => riesz_real ((F.comp (ContinuousLinearMap.inr ℝ (s → H) (s → H))).comp
      (ContinuousLinearMap.single ℝ (fun _ : s => H) i))
    let φ : (H →Lₚₜ[ℂ] H) → ℝ := fun b =>
      ∑ i : s, F (ContinuousLinearMap.inl ℝ (s → H) (s → H) (ContinuousLinearMap.single ℝ (fun _ : s => H) i (b i)))
        + ∑ i : s, (⟪b (v i), (i : H)⟫_ℂ).re
    have hφc : Continuous φ := by
      have hev : ∀ x : H, Continuous fun b : H →Lₚₜ[ℂ] H => b x := fun x =>
        (PointwiseConvergenceCLM.evalCLM (RingHom.id ℂ) H x).continuous
      refine (continuous_finsetSum _ fun i _ => ?_).add (continuous_finsetSum _ fun i _ => ?_)
      · exact F.continuous.comp ((ContinuousLinearMap.inl ℝ (s → H) (s → H)).continuous.comp
          ((ContinuousLinearMap.single ℝ (fun _ : s => H) i).continuous.comp (hev _)))
      · exact Complex.continuous_re.comp ((hev _).inner continuous_const)
    have hφ : ∀ b : H →L[ℂ] H,
        φ (ContinuousLinearMap.toPointwiseConvergenceCLM ℂ (RingHom.id ℂ) H H b) = F (Φ b) := fun b => by
      rw [hdec (Φ b)]
      refine congrArg₂ (· + ·) rfl (Finset.sum_congr rfl fun i _ => ?_)
      refine Eq.trans ?_ (hv i (star b i)).symm
      rw [ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_right]; rfl
    have hT' := Bicommutant.mem_closure_strong.2 hT
    have hz : φ (ContinuousLinearMap.toPointwiseConvergenceCLM ℂ (RingHom.id ℂ) H H T) = 0 := by
      refine closure_minimal (t := {b | φ b = 0}) ?_ (isClosed_eq hφc continuous_const) hT'
      rintro _ ⟨a, ha, rfl⟩
      exact (hφ a).trans (hF2 _ (S₀.le_topologicalClosure ⟨a, ha, rfl⟩))
    exact hF1 ((hφ T).symm.trans hz)
  obtain ⟨_, ⟨b, hb, rfl⟩, hd⟩ := Metric.mem_closure_iff.1 key ε hε
  refine ⟨b, hb, fun x hx => ?_⟩
  rw [Prod.dist_eq, max_lt_iff] at hd
  have h1 := (dist_le_pi_dist (Φ T).1 (Φ b).1 ⟨x, hx⟩).trans_lt hd.1
  have h2 := (dist_le_pi_dist (Φ T).2 (Φ b).2 ⟨x, hx⟩).trans_lt hd.2
  rw [dist_eq_norm] at h1 h2
  exact ⟨h1, h2⟩

section Closure

variable {A : NonUnitalStarSubalgebra ℂ (H →L[ℂ] H)} {S T : H →L[ℂ] H}

lemma Cl.add (hS : Cl (A : Set (H →L[ℂ] H)) S) (hT : Cl (A : Set (H →L[ℂ] H)) T) :
    Cl (A : Set (H →L[ℂ] H)) (S + T) := fun s ε hε => by
  obtain ⟨a, ha, h1⟩ := hS s (ε / 2) (by positivity)
  obtain ⟨b, hb, h2⟩ := hT s (ε / 2) (by positivity)
  refine ⟨a + b, add_mem ha hb, fun x hx => ?_⟩
  have e : (S + T - (a + b)) x = (S - a) x + (T - b) x := by
    change (S x + T x) - (a x + b x) = (S x - a x) + (T x - b x); abel
  rw [e]
  exact (norm_add_le _ _).trans_lt (by linarith [h1 x hx, h2 x hx])

lemma Cl.smul (hS : Cl (A : Set (H →L[ℂ] H)) S) (r : ℝ) : Cl (A : Set (H →L[ℂ] H)) (r • S) := fun s ε hε => by
  obtain ⟨a, ha, h1⟩ := hS s (ε / (|r| + 1)) (by positivity)
  refine ⟨(r : ℂ) • a, SMulMemClass.smul_mem _ ha, fun x hx => ?_⟩
  have e : (r • S - (r : ℂ) • a) x = r • (S - a) x := by
    change r • S x - (r : ℂ) • a x = r • (S x - a x)
    rw [smul_sub, Complex.coe_smul]
  rw [e, norm_smul, Real.norm_eq_abs]
  have h2 := h1 x hx
  rw [lt_div_iff₀ (by positivity)] at h2
  nlinarith [norm_nonneg ((S - a) x), abs_nonneg r]

lemma Cl.mul (hS : Cl (A : Set (H →L[ℂ] H)) S) (hT : Cl (A : Set (H →L[ℂ] H)) T) :
    Cl (A : Set (H →L[ℂ] H)) (S * T) := fun s ε hε => by
  classical
  obtain ⟨a, ha, h1⟩ := hS (s.image T) (ε / 2) (by positivity)
  obtain ⟨b, hb, h2⟩ := hT s (ε / (2 * (‖a‖ + 1))) (by positivity)
  refine ⟨a * b, mul_mem ha hb, fun x hx => ?_⟩
  have e : (S * T - a * b) x = (S - a) (T x) + a ((T - b) x) := by
    change S (T x) - a (b x) = (S (T x) - a (T x)) + a (T x - b x)
    rw [map_sub]; abel
  have h3 := h1 _ (Finset.mem_image_of_mem T hx)
  have h4 := h2 x hx
  rw [lt_div_iff₀ (by positivity)] at h4
  have h5 := a.le_opNorm ((T - b) x)
  rw [e]
  refine (norm_add_le _ _).trans_lt ?_
  nlinarith [norm_nonneg ((T - b) x)]

lemma Cl.star (hT : Cl (A : Set (H →L[ℂ] H)) T) : Cl (A : Set (H →L[ℂ] H)) (star T) := fun s ε hε => by
  obtain ⟨b, hb, h⟩ := two_sided A hT s hε
  exact ⟨_, star_mem hb, fun x hx => (h x hx).2⟩

lemma cl_of_norm {S' : Set (H →L[ℂ] H)} (h : ∀ ε > 0, ∃ S, Cl S' S ∧ ‖S - T‖ ≤ ε) : Cl S' T := fun s ε hε => by
  let C := ∑ x ∈ s, ‖x‖
  have hC : 0 ≤ C := Finset.sum_nonneg fun _ _ => norm_nonneg _
  obtain ⟨S, hS, hST⟩ := h (ε / (2 * (C + 1))) (by positivity)
  obtain ⟨a, ha, h1⟩ := hS s (ε / 2) (by positivity)
  refine ⟨a, ha, fun x hx => ?_⟩
  have hx' : ‖x‖ ≤ C := Finset.single_le_sum (f := fun x => ‖x‖) (fun _ _ => norm_nonneg _) hx
  have e : (T - a) x = (S - a) x - (S - T) x := by
    change T x - a x = (S x - a x) - (S x - T x); abel
  have h2 : ‖(S - T) x‖ ≤ ε / 2 := by
    calc ‖(S - T) x‖ ≤ ‖S - T‖ * ‖x‖ := (S - T).le_opNorm x
      _ ≤ ε / (2 * (C + 1)) * (C + 1) := by gcongr; linarith
      _ = ε / 2 := by field_simp
  rw [e]
  exact (norm_sub_le _ _).trans_lt (by linarith [h1 x hx])

end Closure

/-- If `u + b b* u = 2 p + 2 b q` then `‖u‖ ≤ 2 ‖p‖ + ‖q‖`. -/
lemma estimate {b : H →L[ℂ] H} {u p q : H} (h : u + b (star b u) = (2 : ℝ) • p + (2 : ℝ) • b q) :
    ‖u‖ ≤ 2 * ‖p‖ + ‖q‖ := by
  have h1 := congrArg (fun z => (⟪u, z⟫_ℂ).re) h
  simp only [inner_add_right, Complex.add_re, ← Complex.coe_smul, inner_smul_right, Complex.re_ofReal_mul] at h1
  have h2 : ∀ w, ⟪u, b w⟫_ℂ = ⟪star b u, w⟫_ℂ := fun w => by
    rw [ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_left]
  have h3 : ∀ w : H, (⟪w, w⟫_ℂ).re = ‖w‖ ^ 2 := fun w => inner_self_eq_norm_sq (𝕜 := ℂ) w
  rw [h2, h2, h3, h3] at h1
  have h4 : (⟪u, p⟫_ℂ).re ≤ ‖u‖ * ‖p‖ := re_inner_le_norm (𝕜 := ℂ) u p
  have h5 : (⟪star b u, q⟫_ℂ).re ≤ ‖star b u‖ * ‖q‖ := re_inner_le_norm (𝕜 := ℂ) _ q
  by_contra hlt
  push Not at hlt
  nlinarith [sq_nonneg (‖star b u‖ - ‖q‖), norm_nonneg u, norm_nonneg p, norm_nonneg q]

/-- `2 b (1 + b* b)⁻¹` is a contraction. -/
lemma norm_cayley_le {b g : H →L[ℂ] H} (hg : (1 + star b * b) * g = 1) : ‖(2 : ℝ) • (b * g)‖ ≤ 1 := by
  refine ContinuousLinearMap.opNorm_le_bound _ zero_le_one fun x => ?_
  have h1 : g x + star b (b (g x)) = x := congrArg (fun L : H →L[ℂ] H => L x) hg
  change ‖(2 : ℝ) • b (g x)‖ ≤ 1 * ‖x‖
  generalize g x = y at h1
  rw [one_mul, norm_smul, Real.norm_of_nonneg zero_le_two]
  have h2 : ⟪y, star b (b y)⟫_ℂ = ⟪b y, b y⟫_ℂ := by
    rw [ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_right]
  have h3 : (⟪b y, b y⟫_ℂ).re = ‖b y‖ ^ 2 := inner_self_eq_norm_sq (𝕜 := ℂ) _
  have h4 : ‖x‖ ^ 2 = ‖y‖ ^ 2 + 2 * ‖b y‖ ^ 2 + ‖star b (b y)‖ ^ 2 := by
    rw [← h1, @norm_add_sq ℂ, h2]
    change _ + 2 * (⟪b y, b y⟫_ℂ).re + _ = _
    rw [h3]
  have h5 : (⟪y, star b (b y)⟫_ℂ).re ≤ ‖y‖ * ‖star b (b y)‖ := re_inner_le_norm (𝕜 := ℂ) _ _
  rw [h2, h3] at h5
  refine le_of_sq_le_sq ?_ (norm_nonneg _)
  nlinarith [sq_nonneg (‖y‖ - ‖star b (b y)‖)]

/-- The main step. `P` stands for the condition of being self-adjoint, or for no condition. -/
lemma main (A : NonUnitalStarSubalgebra ℂ (H →L[ℂ] H)) (P : Prop) {T : H →L[ℂ] H} (hT1 : ‖T‖ ≤ 1)
    (hT : Cl (A : Set (H →L[ℂ] H)) T) (hP : P → star T = T) :
    Cl {a | a ∈ A ∧ ‖a‖ ≤ 1 ∧ (P → star a = a)} T := by
  classical
  obtain ⟨d, hd1, hd2, hd3, hd4⟩ := exists_root hT1
  obtain ⟨k, hk⟩ : ∃ k, k = T * d := ⟨_, rfl⟩
  have hkCl : Cl (A : Set (H →L[ℂ] H)) k := cl_of_norm fun ε hε => by
    obtain ⟨p, hp⟩ := hd4 ε hε
    refine ⟨T * aeval (star T * T) p, poly_mem (fun _ _ => Cl.add) (fun r _ h => h.smul r)
      (fun x hx => hx.mul (hT.star.mul hT)) hT p, ?_⟩
    rw [hk, ← mul_sub]
    exact (norm_mul_le _ _).trans ((mul_le_mul_of_nonneg_right hT1 (norm_nonneg _)).trans (by rwa [one_mul]))
  have hkT : T * (1 + star k * k) = (2 : ℝ) • k := by
    rw [hk, star_mul, hd1, show d * star T * (T * d) = d * (star T * T) * d by noncomm_ring, hd2, mul_smul_comm]
  have hkP : P → star k = k := fun h => by
    have h1 := hP h
    have h2 : Commute d T := hd3 (by rw [h1]; exact (Commute.refl T).mul_left (Commute.refl T))
    rw [hk, star_mul, hd1, h1]; exact h2
  obtain ⟨G, -, hG, -⟩ := exists_inv k
  have hTG : T = (2 : ℝ) • (k * G) := by
    rw [← smul_mul_assoc, ← hkT, mul_assoc, hG, mul_one]
  intro s ε hε
  -- approximate `k` and its adjoint
  obtain ⟨b, hbA, hbP, hb⟩ : ∃ b ∈ A, (P → star b = b) ∧ ∀ x ∈ s,
      ‖(k - b) (G x)‖ < ε / 8 ∧ ‖(star k - star b) (k (G x))‖ < ε / 8 := by
    obtain ⟨b, hbA, hb⟩ := two_sided A hkCl (s.image G ∪ s.image fun x => k (G x)) (ε := ε / 8) (by positivity)
    have hb1 := fun x hx => hb (G x) (Finset.mem_union_left _ (Finset.mem_image_of_mem G hx))
    have hb2 := fun x hx => hb (k (G x)) (Finset.mem_union_right _ (Finset.mem_image_of_mem (fun x => k (G x)) hx))
    by_cases h : P
    · refine ⟨((2⁻¹ : ℝ) : ℂ) • (b + star b), SMulMemClass.smul_mem _ (add_mem hbA (star_mem hbA)), fun _ => ?_, ?_⟩
      · rw [star_smul, star_add, star_star, add_comm]; simp
      · have e : ∀ z, ‖(k - b) z‖ < ε / 8 ∧ ‖(star k - star b) z‖ < ε / 8 →
            ‖(k - ((2⁻¹ : ℝ) : ℂ) • (b + star b)) z‖ < ε / 8 := fun z hz => by
          rw [hkP h] at hz
          have e1 : (k - ((2⁻¹ : ℝ) : ℂ) • (b + star b)) z = (2⁻¹ : ℝ) • ((k - b) z + (k - star b) z) := by
            change k z - ((2⁻¹ : ℝ) : ℂ) • (b z + star b z) = (2⁻¹ : ℝ) • ((k z - b z) + (k z - star b z))
            rw [Complex.coe_smul]; module
          rw [e1, norm_smul, Real.norm_of_nonneg (by norm_num)]
          have := norm_add_le ((k - b) z) ((k - star b) z)
          linarith [hz.1, hz.2]
        refine fun x hx => ⟨e _ (hb1 x hx), ?_⟩
        have e2 : star (((2⁻¹ : ℝ) : ℂ) • (b + star b)) = ((2⁻¹ : ℝ) : ℂ) • (b + star b) := by
          rw [star_smul, star_add, star_star, add_comm]; simp
        rw [e2, hkP h]; exact e _ (hb2 x hx)
    · exact ⟨b, hbA, fun h' => absurd h' h, fun x hx => ⟨(hb1 x hx).1, (hb2 x hx).2⟩⟩
  obtain ⟨g, -, hg, hgp⟩ := exists_inv b
  have hF1 := norm_cayley_le hg
  have hFT : ∀ x ∈ s, ‖((2 : ℝ) • (b * g) - T) x‖ ≤ ε / 2 := fun x hx => by
    obtain ⟨F, hF⟩ : ∃ F, F = (2 : ℝ) • (b * g) := ⟨_, rfl⟩
    have hF' : F + b * (star b * F) = (2 : ℝ) • b := by
      rw [hF, mul_smul_comm, mul_smul_comm, ← smul_add,
        show b * g + b * (star b * (b * g)) = b * ((1 + star b * b) * g) by noncomm_ring, hg, mul_one]
    have hU : (F - T) + b * (star b * (F - T)) =
        (2 : ℝ) • ((b - k) * G) + (2 : ℝ) • (b * ((star k - star b) * (k * G))) := by
      have e1 : (F - T) + b * (star b * (F - T)) = (F + b * (star b * F)) - T - b * (star b * T) := by noncomm_ring
      rw [e1, hF', hTG]
      have e2 : b = b * ((1 + star k * k) * G) := by rw [hG, mul_one]
      conv_lhs => rw [e2]
      rw [hG, mul_one, mul_smul_comm, mul_smul_comm, ← smul_sub, ← smul_sub, ← smul_add]
      congr 1
      conv_lhs => enter [1, 1]; rw [e2]
      noncomm_ring
    rw [← hF]
    have h1 := estimate (b := b) (u := (F - T) x) (p := (b - k) (G x)) (q := (star k - star b) (k (G x)))
      (congrArg (fun L : H →L[ℂ] H => L x) hU)
    have h2 := hb x hx
    have h3 : ‖(b - k) (G x)‖ = ‖(k - b) (G x)‖ := by
      rw [← norm_neg]; congr 1
      change -(b (G x) - k (G x)) = _; rw [neg_sub]; rfl
    rw [h3] at h1
    linarith [h2.1, h2.2]
  -- approximate the contraction `2 b (1 + b* b)⁻¹` in norm by elements of the unit ball of `A`
  obtain ⟨F, hF⟩ : ∃ F, F = (2 : ℝ) • (b * g) := ⟨_, rfl⟩
  rw [← hF] at hF1 hFT
  let C := ∑ x ∈ s, ‖x‖
  have hC : 0 ≤ C := Finset.sum_nonneg fun _ _ => norm_nonneg _
  let η := ε / (8 * (C + 1))
  have hη : 0 < η := by positivity
  obtain ⟨p, hp⟩ := hgp (η / (2 * (‖b‖ + 1))) (by positivity)
  let a₀ : H →L[ℂ] H := (2 : ℝ) • (b * aeval (star b * b) p)
  have ha₀A : a₀ ∈ A := by
    have hs : ∀ (r : ℝ) x, x ∈ A → r • x ∈ A := fun r x hx => by
      have := SMulMemClass.smul_mem (s := A) (r : ℂ) hx; rwa [Complex.coe_smul] at this
    exact hs _ _ (poly_mem (Q := fun x => x ∈ A) (fun _ _ => add_mem) hs
      (fun x hx => mul_mem hx (mul_mem (star_mem hbA) hbA)) hbA p)
  have ha₀F : ‖a₀ - F‖ ≤ η := by
    rw [hF, ← smul_sub, ← mul_sub, norm_smul, Real.norm_of_nonneg zero_le_two]
    calc 2 * ‖b * (aeval (star b * b) p - g)‖ ≤ 2 * (‖b‖ * (η / (2 * (‖b‖ + 1)))) := by
          gcongr; exact (norm_mul_le _ _).trans (by gcongr)
      _ ≤ 2 * ((‖b‖ + 1) * (η / (2 * (‖b‖ + 1)))) := by gcongr; linarith
      _ = η := by field_simp
  have ha₀n : ‖a₀‖ ≤ 1 + η := by
    have := norm_add_le F (a₀ - F)
    rw [add_sub_cancel] at this; linarith
  refine ⟨((1 + η)⁻¹ : ℝ) • a₀, ⟨?_, ?_, fun h => ?_⟩, fun x hx => ?_⟩
  · have := SMulMemClass.smul_mem (s := A) (((1 + η)⁻¹ : ℝ) : ℂ) ha₀A; rwa [Complex.coe_smul] at this
  · rw [norm_smul, Real.norm_of_nonneg (by positivity), inv_mul_le_iff₀ (by positivity), mul_one]; exact ha₀n
  · have h1 := hbP h
    have h2 : star (aeval (star b * b) p) = aeval (star b * b) p := star_aeval (by rw [star_mul, star_star]) p
    have h3 : Commute (aeval (star b * b) p) b := by
      refine Commute.symm ?_
      rw [← cfc_polynomial p (star b * b) (IsSelfAdjoint.star_mul_self b)]
      exact (Commute.cfc_real (by rw [h1]; exact (Commute.refl b).mul_left (Commute.refl b)) _).symm
    rw [star_smul, star_smul, star_mul, h2, h1, star_trivial, star_trivial]
    exact congrArg (fun z => ((1 + η)⁻¹ : ℝ) • (2 : ℝ) • z) (by rw [h1] at h3 ⊢; exact h3)
  · have hx' : ‖x‖ ≤ C := Finset.single_le_sum (f := fun x => ‖x‖) (fun _ _ => norm_nonneg _) hx
    have h1 : ‖((1 + η)⁻¹ : ℝ) • a₀ - a₀‖ ≤ η := by
      have : ((1 + η)⁻¹ : ℝ) • a₀ - a₀ = (-(η * (1 + η)⁻¹)) • a₀ := by
        rw [← sub_eq_zero]
        have h0 : (1 + η)⁻¹ - 1 + η * (1 + η)⁻¹ = 0 := by field_simp; ring
        calc _ = ((1 + η)⁻¹ - 1 + η * (1 + η)⁻¹) • a₀ := by module
          _ = 0 := by rw [h0, zero_smul]
      rw [this, norm_smul, norm_neg, Real.norm_of_nonneg (by positivity)]
      calc η * (1 + η)⁻¹ * ‖a₀‖ ≤ η * (1 + η)⁻¹ * (1 + η) := by gcongr
        _ = η := by field_simp
    have e : (T - ((1 + η)⁻¹ : ℝ) • a₀) x =
        -((F - T) x) - (a₀ - F) x - (((1 + η)⁻¹ : ℝ) • a₀ - a₀) x := by
      change T x - (((1 + η)⁻¹ : ℝ) • a₀) x = -(F x - T x) - (a₀ x - F x) - ((((1 + η)⁻¹ : ℝ) • a₀) x - a₀ x)
      abel
    have h2 : ∀ L : H →L[ℂ] H, ‖L‖ ≤ η → ‖L x‖ ≤ ε / 8 := fun L hL => by
      calc ‖L x‖ ≤ ‖L‖ * ‖x‖ := L.le_opNorm x
        _ ≤ ε / (8 * (C + 1)) * (C + 1) := by gcongr; linarith
        _ = ε / 8 := by field_simp
    rw [e]
    have h3 := norm_sub_le (-((F - T) x) - (a₀ - F) x) ((((1 + η)⁻¹ : ℝ) • a₀ - a₀) x)
    have h4 := norm_sub_le (-((F - T) x)) ((a₀ - F) x)
    rw [norm_neg] at h4
    linarith [h2 _ h1, h2 _ ha₀F, hFT x hx]

/-- Bounds pass to strong limits. -/
lemma norm_le_of_cl {S : Set (H →L[ℂ] H)} (hS : ∀ a ∈ S, ‖a‖ ≤ 1) {T : H →L[ℂ] H} (hT : Cl S T) : ‖T‖ ≤ 1 := by
  refine ContinuousLinearMap.opNorm_le_bound _ zero_le_one fun x => le_of_forall_pos_lt_add fun ε hε => ?_
  obtain ⟨a, ha, h⟩ := hT {x} ε hε
  have h1 := h x (Finset.mem_singleton_self x)
  have h2 : ‖a x‖ ≤ 1 * ‖x‖ := (a.le_opNorm x).trans (by gcongr; exact hS a ha)
  have h3 : T x = a x + (T - a) x := by change T x = a x + (T x - a x); abel
  rw [h3]
  exact (norm_add_le _ _).trans_lt (by linarith)

/-- The closure of a set of operators in the strong operator topology, that is, the topology of pointwise
convergence. -/
def strongClosure (S : Set (H →L[ℂ] H)) : Set (H →L[ℂ] H) :=
  {T | ContinuousLinearMap.toPointwiseConvergenceCLM ℂ (RingHom.id ℂ) H H T ∈
    closure (ContinuousLinearMap.toPointwiseConvergenceCLM ℂ (RingHom.id ℂ) H H '' S)}

lemma mem_strongClosure {S : Set (H →L[ℂ] H)} {T : H →L[ℂ] H} : T ∈ strongClosure S ↔ Cl S T :=
  Bicommutant.mem_closure_strong

/-- Q1209546, **Kaplansky density theorem**: let `A` be a self-adjoint algebra of operators (not necessarily
unital or norm closed) on a complex Hilbert space. Then the strong closure of the unit ball of `A` is the unit
ball of the strong closure of `A`; and the same holds for the self-adjoint parts: a self-adjoint contraction in
the strong closure of `A` is a strong limit of self-adjoint contractions in `A`. -/
theorem kaplansky (A : NonUnitalStarSubalgebra ℂ (H →L[ℂ] H)) :
    strongClosure {a | a ∈ A ∧ ‖a‖ ≤ 1} = {T | T ∈ strongClosure (A : Set (H →L[ℂ] H)) ∧ ‖T‖ ≤ 1} ∧
    {T | T ∈ strongClosure (A : Set (H →L[ℂ] H)) ∧ ‖T‖ ≤ 1 ∧ IsSelfAdjoint T} ⊆
      strongClosure {a | a ∈ A ∧ ‖a‖ ≤ 1 ∧ IsSelfAdjoint a} := by
  refine ⟨Subset.antisymm (fun T hT => ?_) fun T hT => ?_, fun T hT => ?_⟩
  · rw [mem_strongClosure] at hT
    refine ⟨mem_strongClosure.2 fun s ε hε => ?_, norm_le_of_cl (S := {a | a ∈ A ∧ ‖a‖ ≤ 1}) (fun a ha => ha.2) hT⟩
    obtain ⟨a, ha, h⟩ := hT s ε hε
    exact ⟨a, ha.1, h⟩
  · rw [mem_strongClosure]
    intro s ε hε
    obtain ⟨a, ha, h⟩ := main A False hT.2 (mem_strongClosure.1 hT.1) (fun h => h.elim) s ε hε
    exact ⟨a, ⟨ha.1, ha.2.1⟩, h⟩
  · rw [mem_strongClosure]
    intro s ε hε
    obtain ⟨a, ha, h⟩ := main A True hT.2.1 (mem_strongClosure.1 hT.1) (fun _ => hT.2.2) s ε hε
    exact ⟨a, ⟨ha.1, ha.2.1, ha.2.2 trivial⟩, h⟩

end Thousand.Kaplansky
