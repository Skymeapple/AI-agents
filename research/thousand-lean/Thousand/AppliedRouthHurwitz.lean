import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Analysis.Polynomial.CauchyBound
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Topology.Algebra.Order.Polynomial
import Mathlib.Topology.Algebra.Polynomial
import Mathlib.Topology.MetricSpace.Sequences
import Mathlib.Topology.Connected.TotallyDisconnected
import Mathlib.Algebra.Polynomial.FieldDivision
import Mathlib.Tactic

/-! # The Routh–Hurwitz theorem

`f(iy) = P(y) + i Q(y)`. The number of roots in the open upper half plane minus the number in the open lower half plane
of a polynomial without real roots does not change under a homotopy of polynomials of constant degree without real
roots. If `P = A Q - R`, such a homotopy joins `P + iQ` to `(A + i)(Q + iR)`. This is one step of the Euclidean
algorithm, and the theorem follows by induction. -/

namespace Thousand.RouthHurwitz

open Polynomial Filter Topology Set

/-- Number of roots in the upper half plane minus number of roots in the lower half plane, with multiplicity. -/
noncomputable def bal (f : ℂ[X]) : ℤ := (f.roots.map fun z => (SignType.sign z.im : ℤ)).sum

theorem bal_mul {f g : ℂ[X]} (h : f * g ≠ 0) : bal (f * g) = bal f + bal g := by
  simp [bal, roots_mul h]

theorem bal_C (c : ℂ) : bal (C c) = 0 := by simp [bal]

/-! ### Continuity -/

/-- The roots of `f + t g`, as a family. -/
theorem exists_family {f : ℂ[X]} {d : ℕ} (hd : f.natDegree = d) : ∃ z : Fin d → ℂ,
    f.roots = Finset.univ.val.map z := by
  have h1 : Multiset.card f.roots = d := by rw [← hd]; exact (IsAlgClosed.splits f).natDegree_eq_card_roots.symm
  subst h1
  refine ⟨fun i => f.roots.toList.get (i.cast (by simp)), ?_⟩
  conv_lhs => rw [← Multiset.coe_toList f.roots]
  rw [Fin.univ_val_map]
  congr 1
  refine List.ext_get (by simp) fun n h1 h2 => by simp

theorem bal_family {f : ℂ[X]} {d : ℕ} {z : Fin d → ℂ} (h : f.roots = Finset.univ.val.map z) :
    bal f = ∑ i, (SignType.sign (z i).im : ℤ) := by
  rw [bal, h, Multiset.map_map]; rfl

theorem eval_family {f : ℂ[X]} {d : ℕ} {z : Fin d → ℂ} (h : f.roots = Finset.univ.val.map z) (x : ℂ) :
    f.eval x = f.leadingCoeff * ∏ i, (x - z i) := by
  conv_lhs => rw [(IsAlgClosed.splits f).eq_prod_roots, h, Multiset.map_map]
  rw [eval_mul, eval_C]
  congr 1
  change eval x (∏ i, (X - C (z i))) = _
  simp [eval_prod]

theorem bal_eventually_eq {f g : ℂ[X]} (hdeg : g.degree < f.degree) (t₀ : ℝ)
    (hreal : ∀ y : ℝ, (f + C (t₀ : ℂ) * g).eval (y : ℂ) ≠ 0) :
    ∀ᶠ t : ℝ in 𝓝 t₀, bal (f + C (t : ℂ) * g) = bal (f + C (t₀ : ℂ) * g) := by
  have hdeg' : ∀ t : ℝ, (C (t : ℂ) * g).degree < f.degree := fun t => by
    rcases eq_or_ne (t : ℂ) 0 with h | h
    · rw [h, C_0, zero_mul, degree_zero]; exact bot_le.trans_lt hdeg
    · rwa [degree_C_mul h]
  have hnd : ∀ t : ℝ, (f + C (t : ℂ) * g).natDegree = f.natDegree := fun t => by
    rw [natDegree, degree_add_eq_left_of_degree_lt (hdeg' t), natDegree]
  have hlc : ∀ t : ℝ, (f + C (t : ℂ) * g).leadingCoeff = f.leadingCoeff := fun t =>
    leadingCoeff_add_of_degree_lt' (hdeg' t)
  have hf0 : f ≠ 0 := by rintro rfl; simp at hdeg
  have ha : f.leadingCoeff ≠ 0 := leadingCoeff_ne_zero.2 hf0
  choose r hr using fun t : ℝ => exists_family (hnd t)
  by_contra hcon
  rw [not_eventually] at hcon
  obtain ⟨u, hu, hne⟩ := exists_seq_forall_of_frequently hcon
  -- the roots are bounded
  obtain ⟨M, hM⟩ : ∃ M, ∀ n, ‖u n‖ ≤ M := by
    obtain ⟨M, hM⟩ := (Metric.isBounded_range_of_tendsto u hu).exists_norm_le
    exact ⟨M, fun n => hM _ ⟨n, rfl⟩⟩
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM 0)
  obtain ⟨B, hB⟩ : ∃ B, ∀ n i, ‖r (u n) i‖ ≤ B := by
    let K : ℝ := ∑ i ∈ Finset.range f.natDegree, (‖f.coeff i‖ + M * ‖g.coeff i‖)
    have hterm : ∀ i, 0 ≤ ‖f.coeff i‖ + M * ‖g.coeff i‖ := fun i => by positivity
    refine ⟨K / ‖f.leadingCoeff‖ + 1, fun n i => ?_⟩
    have hroot : (f + C (u n : ℂ) * g).IsRoot (r (u n) i) := by
      refine isRoot_of_mem_roots ?_
      rw [hr]; exact Multiset.mem_map.2 ⟨i, Finset.mem_univ_val _, rfl⟩
    have hne0 : f + C (u n : ℂ) * g ≠ 0 := fun h => ha (by rw [← hlc (u n), h, leadingCoeff_zero])
    refine le_trans (NNReal.coe_le_coe.2 (IsRoot.norm_lt_cauchyBound hne0 hroot).le) ?_
    rw [cauchyBound, hlc, hnd]
    push_cast
    have hsup : (((Finset.range f.natDegree).sup fun i => ‖(f + C (u n : ℂ) * g).coeff i‖₊ : NNReal) : ℝ) ≤ K := by
      have hK : 0 ≤ K := Finset.sum_nonneg fun i _ => hterm i
      rw [← NNReal.coe_mk K hK, NNReal.coe_le_coe]
      refine Finset.sup_le fun i hi => ?_
      rw [← NNReal.coe_le_coe, coe_nnnorm, NNReal.coe_mk, coeff_add, coeff_C_mul]
      refine (norm_add_le _ _).trans ?_
      refine le_trans ?_ (Finset.single_le_sum (f := fun i => ‖f.coeff i‖ + M * ‖g.coeff i‖) (fun i _ => hterm i) hi)
      have : ‖(u n : ℂ) * g.coeff i‖ ≤ M * ‖g.coeff i‖ := by
        rw [norm_mul, Complex.norm_real]
        exact mul_le_mul_of_nonneg_right (hM n) (norm_nonneg _)
      linarith
    gcongr
  obtain ⟨z, -, φ, hφ, hz⟩ := tendsto_subseq_of_bounded (Metric.isBounded_closedBall (x := (0 : Fin f.natDegree → ℂ))
    (r := max B 0)) (x := fun n => r (u n)) fun n => by
      rw [mem_closedBall_zero_iff, pi_norm_le_iff_of_nonneg (le_max_right _ _)]
      exact fun i => (hB n i).trans (le_max_left _ _)
  have hz' : ∀ i, Tendsto (fun n => r (u (φ n)) i) atTop (𝓝 (z i)) := fun i => (tendsto_pi_nhds.1 hz) i
  have huφ : Tendsto (fun n => u (φ n)) atTop (𝓝 t₀) := hu.comp hφ.tendsto_atTop
  -- the limits are the roots of the limit polynomial
  have heq : f + C (t₀ : ℂ) * g = C f.leadingCoeff * ∏ i, (X - C (z i)) := by
    refine Polynomial.funext fun x => ?_
    have h1 : Tendsto (fun n => (f + C (u (φ n) : ℂ) * g).eval x) atTop (𝓝 ((f + C (t₀ : ℂ) * g).eval x)) := by
      simp only [eval_add, eval_mul, eval_C]
      exact (((Complex.continuous_ofReal.tendsto t₀).comp huφ).mul_const _).const_add _
    have h2 : Tendsto (fun n => (f + C (u (φ n) : ℂ) * g).eval x) atTop
        (𝓝 (f.leadingCoeff * ∏ i, (x - z i))) := by
      simp only [eval_family (hr _), hlc]
      exact (tendsto_finsetProd _ fun i _ => (hz' i).const_sub x).const_mul _
    rw [tendsto_nhds_unique h1 h2]
    simp [eval_prod]
  have hroots : (f + C (t₀ : ℂ) * g).roots = Finset.univ.val.map z := by
    rw [heq, roots_C_mul _ ha]
    exact roots_multiset_prod_X_sub_C (Finset.univ.val.map z) ▸ by rw [Multiset.map_map]; rfl
  have him : ∀ i, (z i).im ≠ 0 := by
    intro i h0
    refine hreal (z i).re ?_
    have h1 : ((z i).re : ℂ) = z i := by apply Complex.ext <;> simp [h0]
    rw [h1, eval_family hroots, Finset.prod_eq_zero (Finset.mem_univ i) (sub_self _), mul_zero]
  have hev : ∀ᶠ n in atTop, ∀ i, SignType.sign (r (u (φ n)) i).im = SignType.sign (z i).im := by
    rw [eventually_all]
    intro i
    have h1 : Tendsto (fun n => (r (u (φ n)) i).im) atTop (𝓝 (z i).im) := (Complex.continuous_im.tendsto _).comp (hz' i)
    rcases (him i).lt_or_gt with h | h
    · filter_upwards [h1.eventually (gt_mem_nhds h)] with n hn
      rw [sign_neg h, sign_neg hn]
    · filter_upwards [h1.eventually (lt_mem_nhds h)] with n hn
      rw [sign_pos h, sign_pos hn]
  obtain ⟨n, hn⟩ := hev.exists
  refine hne (φ n) ?_
  rw [bal_family (hr _), bal_family hroots]
  exact Finset.sum_congr rfl fun i _ => by rw [hn i]

/-- The balance is constant along a linear homotopy without real roots and with constant degree. -/
theorem bal_homotopy {f g : ℂ[X]} (hdeg : g.degree < f.degree)
    (hreal : ∀ t ∈ Icc (0 : ℝ) 1, ∀ y : ℝ, (f + C (t : ℂ) * g).eval (y : ℂ) ≠ 0) : bal (f + g) = bal f := by
  have h1 : ContinuousOn (fun t : ℝ => bal (f + C (t : ℂ) * g)) (Icc 0 1) := by
    intro t ht
    refine ContinuousAt.continuousWithinAt ?_
    exact (continuousAt_const (y := bal (f + C (t : ℂ) * g))).congr
      ((bal_eventually_eq hdeg t (hreal t ht)).mono fun _ h => h.symm)
  have h2 := isPreconnected_Icc.constant h1 (x := 1) (y := 0) (by simp) (by simp)
  simpa using h2

/-! ### Real and imaginary parts -/

/-- The polynomial `P + iQ`. -/
noncomputable def cx (P Q : ℝ[X]) : ℂ[X] := P.map (algebraMap ℝ ℂ) + C Complex.I * Q.map (algebraMap ℝ ℂ)

theorem eval_cx (P Q : ℝ[X]) (y : ℝ) : (cx P Q).eval (y : ℂ) = P.eval y + Complex.I * Q.eval y := by
  have h : ∀ p : ℝ[X], (p.map (algebraMap ℝ ℂ)).eval (y : ℂ) = (p.eval y : ℝ) := fun p => by
    rw [eval_map]; exact (hom_eval₂ p (RingHom.id ℝ) (algebraMap ℝ ℂ) y).symm
  rw [cx, eval_add, eval_mul, eval_C, h, h]

theorem eval_cx_ne {P Q : ℝ[X]} {y : ℝ} : (cx P Q).eval (y : ℂ) ≠ 0 ↔ P.eval y = 0 → Q.eval y ≠ 0 := by
  rw [eval_cx, Ne, Complex.ext_iff]
  simp

theorem degree_cx {P Q : ℝ[X]} (h : Q.degree < P.degree) : (cx P Q).degree = P.degree := by
  rw [cx, degree_add_eq_left_of_degree_lt, degree_map]
  rw [degree_C_mul Complex.I_ne_zero, degree_map, degree_map]; exact h

theorem degree_cx_lt {P Q : ℝ[X]} {d : WithBot ℕ} (hP : P.degree < d) (hQ : Q.degree < d) : (cx P Q).degree < d := by
  refine (degree_add_le _ _).trans_lt (max_lt ?_ ?_)
  · rwa [degree_map]
  · rwa [degree_C_mul Complex.I_ne_zero, degree_map]

theorem bal_cx_homotopy {P Q P' Q' : ℝ[X]} (h1 : Q.degree < P.degree) (h2 : (P' - P).degree < P.degree)
    (h3 : Q'.degree < P.degree) (h : ∀ t ∈ Icc (0 : ℝ) 1, ∀ y : ℝ, P.eval y + t * (P'.eval y - P.eval y) = 0 →
      Q.eval y + t * (Q'.eval y - Q.eval y) ≠ 0) : bal (cx P' Q') = bal (cx P Q) := by
  have e1 : ∀ t : ℝ, cx P Q + C (t : ℂ) * cx (P' - P) (Q' - Q) = cx (P + C t * (P' - P)) (Q + C t * (Q' - Q)) := by
    intro t
    simp only [cx, Polynomial.map_add, Polynomial.map_mul, Polynomial.map_sub, map_C, Complex.coe_algebraMap]
    ring
  have e2 : cx P' Q' = cx P Q + cx (P' - P) (Q' - Q) := by
    simp only [cx, Polynomial.map_sub]; ring
  rw [e2]
  refine bal_homotopy ?_ ?_
  · rw [degree_cx h1]
    exact degree_cx_lt h2 ((degree_sub_le _ _).trans_lt (max_lt h3 h1))
  · intro t ht y
    rw [e1, eval_cx_ne]
    simpa using h t ht y

/-- The nonreal roots of a real polynomial are in conjugate pairs. -/
theorem bal_real (P : ℝ[X]) : bal (cx P 0) = 0 := by
  have h0 : cx P 0 = P.map (algebraMap ℝ ℂ) := by simp [cx]
  have h1 : (cx P 0).map (starRingEnd ℂ) = cx P 0 := by
    rw [h0, Polynomial.map_map]
    congr 1
  have h2 : (cx P 0).roots = (cx P 0).roots.map (starRingEnd ℂ) := by
    conv_lhs => rw [← h1]
    exact (IsAlgClosed.splits _).roots_map_of_injective (starRingEnd ℂ).injective
  have h3 : bal (cx P 0) = - bal (cx P 0) := by
    conv_lhs => rw [bal, h2, Multiset.map_map]
    rw [bal, ← Multiset.sum_map_neg', Multiset.map_map]
    congr 1
    refine Multiset.map_congr rfl fun z _ => ?_
    simp [Left.sign_neg]
  omega

theorem bal_linear {a : ℝ} (ha : a ≠ 0) : bal (cx (C a * X) 1) = -(SignType.sign a : ℤ) := by
  have hac : (a : ℂ) ≠ 0 := by exact_mod_cast ha
  have h1 : cx (C a * X) 1 = C (a : ℂ) * (X - C ((-a⁻¹ : ℝ) * Complex.I)) := by
    have h2 : (a : ℂ) * ((-a⁻¹ : ℝ) * Complex.I) = -Complex.I := by push_cast; field_simp
    rw [mul_sub, ← C_mul, h2]
    simp [cx]
  rw [h1, bal, roots_C_mul _ hac, roots_X_sub_C]
  simp only [Multiset.map_singleton, Multiset.sum_singleton, Complex.re_ofReal_mul, Complex.im_ofReal_mul,
    Complex.I_im, mul_one]
  rcases ha.lt_or_gt with h | h
  · rw [sign_neg h, sign_pos (neg_pos.2 (inv_lt_zero.2 h))]; rfl
  · rw [sign_pos h, sign_neg (neg_lt_zero.2 (inv_pos.2 h))]; rfl

/-- The balance of `A + i` for a nonconstant real polynomial `A`. -/
theorem bal_add_I {A : ℝ[X]} (hA : 0 < A.natDegree) :
    bal (cx A 1) = if Even A.natDegree then 0 else -(SignType.sign A.leadingCoeff : ℤ) := by
  have hA0 : A ≠ 0 := by rintro rfl; simp at hA
  have ha : A.leadingCoeff ≠ 0 := leadingCoeff_ne_zero.2 hA0
  have hone : (1 : ℝ[X]).degree < A.degree := by
    rw [degree_one]; exact natDegree_pos_iff_degree_pos.1 hA
  have hW : ∀ m : ℕ, ((X ^ 2 + 1 : ℝ[X]) ^ m).Monic := fun m => by
    have : (X ^ 2 + 1 : ℝ[X]).Monic := by monicity!
    exact this.pow m
  have hWd : ∀ m : ℕ, ((X ^ 2 + 1 : ℝ[X]) ^ m).natDegree = 2 * m := fun m => by
    have h1 : (X ^ 2 + 1 : ℝ[X]).natDegree = 2 := by compute_degree!
    rw [natDegree_pow, h1, mul_comm]
  have hWp : ∀ (m : ℕ) (y : ℝ), 0 < ((X ^ 2 + 1 : ℝ[X]) ^ m).eval y := fun m y => by
    simp only [eval_pow, eval_add, eval_X, eval_one]; positivity
  split_ifs with he
  · obtain ⟨m, hm⟩ := he
    have hB : (C A.leadingCoeff * (X ^ 2 + 1) ^ m).natDegree = A.natDegree := by
      rw [natDegree_C_mul ha, hWd, hm]; ring
    have hBl : (C A.leadingCoeff * (X ^ 2 + 1) ^ m).leadingCoeff = A.leadingCoeff := by
      rw [leadingCoeff_mul, leadingCoeff_C, (hW m).leadingCoeff, mul_one]
    have hB0 : C A.leadingCoeff * (X ^ 2 + 1) ^ m ≠ 0 := by rw [← leadingCoeff_ne_zero, hBl]; exact ha
    have hBd : (C A.leadingCoeff * (X ^ 2 + 1) ^ m).degree = A.degree := by
      rw [degree_eq_natDegree hB0, hB, degree_eq_natDegree hA0]
    have h1 := bal_cx_homotopy (P := A) (Q := 1) (P' := C A.leadingCoeff * (X ^ 2 + 1) ^ m) (Q' := 1) hone
      (by rw [← hBd]; exact degree_sub_lt hBd hB0 hBl) hone (by intro t _ y _; simp)
    have h2 := bal_cx_homotopy (P := C A.leadingCoeff * (X ^ 2 + 1) ^ m) (Q := 1)
      (P' := C A.leadingCoeff * (X ^ 2 + 1) ^ m) (Q' := 0) (by rw [hBd]; exact hone)
      (by rw [sub_self, degree_zero]; exact bot_lt_iff_ne_bot.2 (degree_ne_bot.2 hB0))
      (by rw [degree_zero]; exact bot_lt_iff_ne_bot.2 (degree_ne_bot.2 hB0)) (by
        intro t _ y hy
        exfalso
        rw [sub_self, mul_zero, add_zero, eval_mul, eval_C] at hy
        exact mul_ne_zero ha (hWp m y).ne' hy)
    rw [← h1, ← h2, bal_real]
  · obtain ⟨m, hm⟩ := Nat.not_even_iff_odd.1 he
    have hBl : (C A.leadingCoeff * X * (X ^ 2 + 1) ^ m).leadingCoeff = A.leadingCoeff := by
      rw [leadingCoeff_mul, leadingCoeff_mul, leadingCoeff_C, leadingCoeff_X, (hW m).leadingCoeff, mul_one, mul_one]
    have hB0 : C A.leadingCoeff * X * (X ^ 2 + 1) ^ m ≠ 0 := by rw [← leadingCoeff_ne_zero, hBl]; exact ha
    have hB : (C A.leadingCoeff * X * (X ^ 2 + 1) ^ m).natDegree = A.natDegree := by
      rw [mul_assoc, natDegree_C_mul ha, natDegree_mul X_ne_zero (hW m).ne_zero, natDegree_X, hWd, hm]; ring
    have hBd : (C A.leadingCoeff * X * (X ^ 2 + 1) ^ m).degree = A.degree := by
      rw [degree_eq_natDegree hB0, hB, degree_eq_natDegree hA0]
    have h1 := bal_cx_homotopy (P := A) (Q := 1) (P' := C A.leadingCoeff * X * (X ^ 2 + 1) ^ m)
      (Q' := (X ^ 2 + 1) ^ m) hone (by rw [← hBd]; exact degree_sub_lt hBd hB0 hBl) (by
        rw [degree_eq_natDegree (hW m).ne_zero, degree_eq_natDegree hA0, hWd, hm]
        exact_mod_cast Nat.lt_succ_self _) (by
        intro t ht y _
        have h3 := hWp m y
        have h4 : (1 : ℝ[X]).eval y = 1 := eval_one
        rw [h4]
        rcases ht.1.eq_or_lt with h0 | h0
        · rw [← h0]; simp
        · have := mul_pos h0 h3
          have := ht.2
          intro h5
          nlinarith)
    have h2 : cx (C A.leadingCoeff * X * (X ^ 2 + 1) ^ m) ((X ^ 2 + 1) ^ m) =
        cx (C A.leadingCoeff * X) 1 * cx ((X ^ 2 + 1) ^ m) 0 := by
      simp only [cx, Polynomial.map_mul, Polynomial.map_one, Polynomial.map_zero]; ring
    have h3 : cx (C A.leadingCoeff * X) 1 * cx ((X ^ 2 + 1) ^ m) 0 ≠ 0 := by
      rw [← h2]
      intro h4
      have := (eval_cx_ne (P := C A.leadingCoeff * X * (X ^ 2 + 1) ^ m) (Q := (X ^ 2 + 1) ^ m) (y := 0)).2
        fun _ => (hWp m 0).ne'
      rw [h4] at this
      simp at this
    rw [← h1, h2, bal_mul h3, bal_real, bal_linear ha, add_zero]

/-- One step of the Euclidean algorithm: `P = (P / Q) Q - R` with `R = -(P % Q)`. -/
theorem bal_step {P Q : ℝ[X]} (hQ : Q ≠ 0) (hdeg : Q.degree < P.degree)
    (h : ∀ y : ℝ, P.eval y = 0 → Q.eval y ≠ 0) :
    bal (cx P Q) = bal (cx (P / Q) 1) + bal (cx Q (-(P % Q))) := by
  have hP : P = P / Q * Q + P % Q := by rw [mul_comm]; exact (EuclideanDomain.div_add_mod P Q).symm
  have hmod : (P % Q).degree < Q.degree := EuclideanDomain.mod_lt P hQ
  have h1 : cx (P / Q) 1 * cx Q (-(P % Q)) = cx P (Q + P / Q * -(P % Q)) := by
    have hI : (C Complex.I : ℂ[X]) * C Complex.I = -1 := by rw [← C_mul, Complex.I_mul_I]; simp
    have hPm := congrArg (Polynomial.map (algebraMap ℝ ℂ)) hP
    rw [Polynomial.map_add, Polynomial.map_mul] at hPm
    simp only [cx, Polynomial.map_add, Polynomial.map_mul, Polynomial.map_neg, Polynomial.map_one, mul_one]
    linear_combination (-(P % Q).map (algebraMap ℝ ℂ)) * hI - hPm
  have hAQ : (P / Q * -(P % Q)).degree < P.degree := by
    rw [← degree_add_div hQ hdeg.le, degree_mul, degree_neg, add_comm]
    have hA0 : P / Q ≠ 0 := by
      rw [Ne, Polynomial.div_eq_zero_iff hQ]; exact fun h' => (h'.trans hdeg).false
    rw [degree_eq_natDegree hA0]
    exact WithBot.add_lt_add_right (WithBot.natCast_ne_bot _) hmod
  have h2 := bal_cx_homotopy (P := P) (Q := Q) (P' := P) (Q' := Q + P / Q * -(P % Q)) hdeg
    (by rw [sub_self, degree_zero]; exact bot_le.trans_lt hdeg)
    ((degree_add_le _ _).trans_lt (max_lt hdeg hAQ)) (by
      intro t ht y hy hy'
      rw [sub_self, mul_zero, add_zero] at hy
      have h3 := congrArg (eval y) hP
      rw [eval_add, eval_mul, hy] at h3
      simp only [eval_add, eval_mul, eval_neg] at hy'
      have h4 : (P % Q).eval y = -((P / Q).eval y * Q.eval y) := by linarith
      rw [h4] at hy'
      have h5 : Q.eval y * (1 + t * (P / Q).eval y ^ 2) = 0 := by linear_combination hy'
      have h6 : 0 ≤ t * (P / Q).eval y ^ 2 := mul_nonneg ht.1 (sq_nonneg _)
      exact (mul_ne_zero (h y hy) (by linarith : (1 + t * (P / Q).eval y ^ 2) ≠ 0)) h5)
  rw [← h2, ← h1, bal_mul]
  rw [h1]
  intro h0
  have h3 : (cx P (Q + P / Q * -(P % Q))).degree = P.degree := degree_cx ((degree_add_le _ _).trans_lt (max_lt hdeg hAQ))
  rw [h0, degree_zero] at h3
  rw [← h3] at hdeg
  exact not_lt_bot hdeg

/-! ### The Sturm chain -/

open Classical in
/-- The Sturm chain of `P` and `Q`, obtained by the Euclidean algorithm with the sign of the remainder changed:
`P, Q, -(P mod Q), …`, up to the last nonzero remainder. -/
noncomputable def chain (P Q : ℝ[X]) : List ℝ[X] :=
  if h : Q = 0 then [P] else P :: chain Q (-(P % Q))
termination_by Q.degree
decreasing_by rw [degree_neg]; exact EuclideanDomain.mod_lt P h

/-- The number of neighbours of opposite sign in a list. -/
noncomputable def opposite : List ℝ → ℕ
  | a :: b :: l => (if a * b < 0 then 1 else 0) + opposite (b :: l)
  | _ => 0

/-- The number of sign changes in a list; zeros are ignored. -/
noncomputable def signChanges (l : List ℝ) : ℕ := opposite (l.filter fun x => x ≠ 0)

/-- `w(ξ)`, the number of sign changes of the Sturm chain at the point `ξ`. -/
noncomputable def variation (P Q : ℝ[X]) (ξ : ℝ) : ℕ := signChanges ((chain P Q).map (eval ξ))

theorem chain_zero (P : ℝ[X]) : chain P 0 = [P] := by rw [chain]; simp

theorem chain_of_ne {P Q : ℝ[X]} (h : Q ≠ 0) : chain P Q = P :: chain Q (-(P % Q)) := by rw [chain]; simp [h]

theorem exists_chain (P Q : ℝ[X]) : ∃ l, chain P Q = P :: l := by
  by_cases h : Q = 0
  · exact ⟨[], by rw [h, chain_zero]⟩
  · exact ⟨_, chain_of_ne h⟩

theorem chain_ne_zero (n : ℕ) : ∀ P Q : ℝ[X], P ≠ 0 → Q.degree < n → ∀ p ∈ chain P Q, p ≠ 0 := by
  induction n with
  | zero =>
    intro P Q hP hQ p hp
    have : Q = 0 := by
      rw [← degree_eq_bot]; exact Nat.WithBot.lt_zero_iff.1 (by simpa using hQ)
    rw [this, chain_zero, List.mem_singleton] at hp
    rw [hp]; exact hP
  | succ n ih =>
    intro P Q hP hQ p hp
    by_cases h : Q = 0
    · rw [h, chain_zero, List.mem_singleton] at hp
      rw [hp]; exact hP
    · rw [chain_of_ne h, List.mem_cons] at hp
      rcases hp with rfl | hp
      · exact hP
      · refine ih Q _ h ?_ p hp
        rw [degree_neg]
        refine lt_of_lt_of_le (EuclideanDomain.mod_lt P h) ?_
        rw [degree_eq_natDegree h] at hQ ⊢
        exact_mod_cast Nat.lt_succ_iff.1 (by exact_mod_cast hQ)

/-- Away from finitely many points no member of the chain vanishes. -/
theorem eventually_variation {P : ℝ[X]} (Q : ℝ[X]) (hP : P ≠ 0) :
    ∀ᶠ ξ in cofinite, variation P Q ξ = opposite ((chain P Q).map (eval ξ)) := by
  have h1 := chain_ne_zero (Q.natDegree + 1) P Q hP (degree_le_natDegree.trans_lt (by exact_mod_cast Nat.lt_succ_self _))
  have h2 : ∀ l : List ℝ[X], (∀ p ∈ l, p ≠ 0) → ∀ᶠ ξ in cofinite, ∀ p ∈ l, eval ξ p ≠ 0 := by
    intro l
    induction l with
    | nil => intro _; simp
    | cons a l ih =>
      intro h
      have h3 : ∀ᶠ ξ in cofinite, eval ξ a ≠ 0 := by
        have := (a.roots.toFinset.finite_toSet).compl_mem_cofinite
        filter_upwards [this] with ξ hξ h0
        exact hξ (by simpa [h a (by simp)] using h0)
      filter_upwards [h3, ih fun p hp => h p (by simp [hp])] with ξ h4 h5 p hp
      rcases List.mem_cons.1 hp with rfl | hp
      · exact h4
      · exact h5 p hp
  filter_upwards [h2 _ h1] with ξ hξ
  rw [variation, signChanges, List.filter_eq_self.2]
  intro x hx
  obtain ⟨p, hp, rfl⟩ := List.mem_map.1 hx
  simpa using hξ p hp

/-- The sign of a polynomial near `+∞`. -/
theorem sign_atTop {T : ℝ[X]} (hT : T ≠ 0) : ∀ᶠ ξ in atTop, (T.eval ξ < 0 ↔ T.leadingCoeff < 0) := by
  have hl := leadingCoeff_ne_zero.2 hT
  rcases Nat.eq_zero_or_pos T.natDegree with h0 | h0
  · rw [eq_C_of_natDegree_eq_zero h0]; simp
  · have hd := natDegree_pos_iff_degree_pos.1 h0
    rcases hl.lt_or_gt with h | h
    · filter_upwards [(tendsto_atBot_of_leadingCoeff_nonpos hd h.le).eventually_lt_atBot 0] with ξ hξ
      exact ⟨fun _ => h, fun _ => hξ⟩
    · filter_upwards [(tendsto_atTop_of_leadingCoeff_nonneg hd h.le).eventually_gt_atTop 0] with ξ hξ
      exact ⟨fun h' => absurd h' hξ.not_gt, fun h' => absurd h' h.not_gt⟩

/-- The sign of a polynomial near `-∞`. -/
theorem sign_atBot {T : ℝ[X]} (hT : T ≠ 0) :
    ∀ᶠ ξ in atBot, (T.eval ξ < 0 ↔ (-1) ^ T.natDegree * T.leadingCoeff < 0) := by
  have h1 : (T.comp (-X)).leadingCoeff = (-1) ^ T.natDegree * T.leadingCoeff := by
    rw [leadingCoeff_comp (by simp)]; simp [mul_comm]
  have h2 : T.comp (-X) ≠ 0 := by
    rw [← leadingCoeff_ne_zero, h1]
    exact mul_ne_zero (pow_ne_zero _ (by norm_num)) (leadingCoeff_ne_zero.2 hT)
  have h3 := tendsto_neg_atBot_atTop.eventually (sign_atTop h2)
  rw [h1] at h3
  filter_upwards [h3] with ξ hξ
  simpa using hξ

/-- The contribution of the quotient to the numbers of sign changes at `±∞`. -/
theorem quotient_step {P Q : ℝ[X]} (hQ : Q ≠ 0) (hdeg : Q.degree < P.degree) :
    ∀ᶠ ξ in atTop, ∀ᶠ η in atBot, bal (cx (P / Q) 1) =
      ((if eval ξ P * eval ξ Q < 0 then 1 else 0 : ℕ) : ℤ) - (if eval η P * eval η Q < 0 then 1 else 0 : ℕ) := by
  have hP : P ≠ 0 := by rintro rfl; simp at hdeg
  have hA0 : P / Q ≠ 0 := by
    rw [Ne, Polynomial.div_eq_zero_iff hQ]; exact fun h' => (h'.trans hdeg).false
  have hnd : P.natDegree = Q.natDegree + (P / Q).natDegree := by
    have h1 := degree_add_div hQ hdeg.le
    rw [degree_eq_natDegree hQ, degree_eq_natDegree hA0, degree_eq_natDegree hP] at h1
    exact_mod_cast h1.symm
  have hpos : 0 < (P / Q).natDegree := by
    have := natDegree_lt_natDegree hQ hdeg; omega
  have hlc := leadingCoeff_div (p := P) (q := Q) hdeg.le
  have hp := leadingCoeff_ne_zero.2 hP
  have hq := leadingCoeff_ne_zero.2 hQ
  have hpar : ((-1 : ℝ)) ^ (P * Q).natDegree = (-1) ^ (P / Q).natDegree := by
    rw [natDegree_mul hP hQ, hnd]
    rw [show Q.natDegree + (P / Q).natDegree + Q.natDegree = (P / Q).natDegree + 2 * Q.natDegree by ring, pow_add,
      pow_mul]
    simp
  filter_upwards [sign_atTop (mul_ne_zero hP hQ)] with ξ hξ
  filter_upwards [sign_atBot (mul_ne_zero hP hQ)] with η hη
  rw [hpar] at hη
  rw [eval_mul, leadingCoeff_mul] at hξ hη
  rw [bal_add_I hpos, hlc]
  have hsign : SignType.sign (P.leadingCoeff / Q.leadingCoeff) = SignType.sign (P.leadingCoeff * Q.leadingCoeff) := by
    rw [div_eq_mul_inv, sign_mul, sign_mul]
    congr 1
    rcases hq.lt_or_gt with h | h
    · rw [sign_neg h, sign_neg (inv_lt_zero.2 h)]
    · rw [sign_pos h, sign_pos (inv_pos.2 h)]
  rw [hsign]
  simp only [hξ, hη]
  rcases (mul_ne_zero hp hq).lt_or_gt with h | h
  · split_ifs with h1 h2 h2
    · simp
    · rw [h1.neg_one_pow, one_mul] at h2; exact absurd h h2
    · rw [(Nat.not_even_iff_odd.1 h1).neg_one_pow] at h2; linarith
    · rw [sign_neg h]; simp
  · rw [if_neg h.not_gt]
    split_ifs with h1 h2 h2
    · rw [h1.neg_one_pow, one_mul] at h2; exact absurd h h2.not_gt
    · simp
    · rw [sign_pos h]; simp
    · rw [(Nat.not_even_iff_odd.1 h1).neg_one_pow] at h2; exact absurd (by linarith) h2

theorem bal_eq (n : ℕ) : ∀ P Q : ℝ[X], Q.degree < n → Q.degree < P.degree → (∀ y, P.eval y = 0 → Q.eval y ≠ 0) →
    ∀ᶠ ξ in atTop, ∀ᶠ η in atBot, bal (cx P Q) =
      (opposite ((chain P Q).map (eval ξ)) : ℤ) - opposite ((chain P Q).map (eval η)) := by
  induction n with
  | zero =>
    intro P Q hQ _ _
    have : Q = 0 := by
      rw [← degree_eq_bot]; exact Nat.WithBot.lt_zero_iff.1 (by simpa using hQ)
    subst this
    refine .of_forall fun ξ => .of_forall fun η => ?_
    rw [bal_real, chain_zero]; simp [opposite]
  | succ n ih =>
    intro P Q hQn hdeg hroot
    by_cases hQ : Q = 0
    · subst hQ
      refine .of_forall fun ξ => .of_forall fun η => ?_
      rw [bal_real, chain_zero]; simp [opposite]
    have hlt : (-(P % Q)).degree < Q.degree := by rw [degree_neg]; exact EuclideanDomain.mod_lt P hQ
    have h1 := ih Q (-(P % Q)) (hlt.trans_le (by
      rw [degree_eq_natDegree hQ] at hQn ⊢
      exact_mod_cast Nat.lt_succ_iff.1 (by exact_mod_cast hQn))) hlt (by
        intro y hy h0
        rw [eval_neg, neg_eq_zero] at h0
        refine hroot y ?_ hy
        have h3 := congrArg (eval y) (EuclideanDomain.div_add_mod P Q)
        rw [eval_add, eval_mul, hy, h0] at h3
        linarith)
    filter_upwards [h1, quotient_step hQ hdeg] with ξ h2 h3
    filter_upwards [h2, h3] with η h4 h5
    rw [bal_step hQ hdeg hroot, h4, h5, chain_of_ne hQ]
    obtain ⟨l, hl⟩ := exists_chain Q (-(P % Q))
    rw [hl]
    simp only [List.map_cons, opposite]
    push_cast
    ring

/-! ### The theorem -/

/-- Rotation of the plane: the roots of `f(iy)`. -/
theorem roots_rotate (f : ℂ[X]) : (f.comp (C Complex.I * X)).roots = f.roots.map fun z => -Complex.I * z := by
  by_cases hf : f = 0
  · simp [hf]
  have ha : f.leadingCoeff * Complex.I ^ Multiset.card f.roots ≠ 0 :=
    mul_ne_zero (leadingCoeff_ne_zero.2 hf) (pow_ne_zero _ Complex.I_ne_zero)
  have h1 : f.comp (C Complex.I * X) = C (f.leadingCoeff * Complex.I ^ Multiset.card f.roots) *
      ((f.roots.map fun z => -Complex.I * z).map fun z => X - C z).prod := by
    conv_lhs => rw [(IsAlgClosed.splits f).eq_prod_roots]
    rw [mul_comp, C_comp, C_mul, mul_assoc]
    congr 1
    rw [multiset_prod_comp, Multiset.map_map, Multiset.map_map]
    induction f.roots using Multiset.induction with
    | empty => simp
    | cons z s ih =>
      simp only [Multiset.map_cons, Multiset.prod_cons, Multiset.card_cons, Function.comp] at ih ⊢
      rw [ih]
      have h2 : (X - C z).comp (C Complex.I * X) = C Complex.I * (X - C (-Complex.I * z)) := by
        have h3 : Complex.I * (-Complex.I * z) = z := by
          rw [← mul_assoc, mul_neg, Complex.I_mul_I, neg_neg, one_mul]
        rw [sub_comp, X_comp, C_comp, mul_sub, ← C_mul, h3]
      have h4 : (C (Complex.I ^ (Multiset.card s + 1)) : ℂ[X]) = C (Complex.I ^ Multiset.card s) * C Complex.I := by
        rw [pow_succ, C_mul]
      rw [h2, h4]
      generalize X - C (-Complex.I * z) = A
      generalize C (Complex.I ^ Multiset.card s) = B
      ring
  rw [h1, roots_C_mul _ ha, roots_multiset_prod_X_sub_C]

/-- Number of roots in the open left half plane minus number of roots in the open right half plane. -/
noncomputable def rootDifference (f : ℂ[X]) : ℤ :=
  (f.roots.countP fun z => z.re < 0) - (f.roots.countP fun z => 0 < z.re)

theorem bal_rotate (f : ℂ[X]) : bal (f.comp (C Complex.I * X)) = rootDifference f := by
  rw [bal, roots_rotate, rootDifference, Multiset.map_map]
  induction f.roots using Multiset.induction with
  | empty => simp
  | cons z s ih =>
    rw [Multiset.map_cons, Multiset.sum_cons, ih, Multiset.countP_cons, Multiset.countP_cons]
    have h1 : (-Complex.I * z).im = -z.re := by simp
    simp only [Function.comp, h1, Left.sign_neg]
    rcases lt_trichotomy z.re 0 with h | h | h
    · simp [h, h.not_gt, sign_neg h]; ring
    · simp [h]
    · simp [h, h.not_gt, sign_pos h]; ring

/-- Q4455015, **Routh–Hurwitz theorem**: let `f` be a complex polynomial without roots on the imaginary axis, normalized
so that `f(iy) = P(y) + i Q(y)` with real polynomials `P`, `Q` and `deg Q < deg P`. The number of roots of `f` in the
open left half plane minus the number of roots in the open right half plane, both with multiplicity, is
`w(+∞) - w(-∞)`, where `w(ξ)` is the number of sign changes at `ξ` of the Sturm chain of `P` and `Q`, and `w(±∞)` is
the value for all `ξ` near `±∞`. -/
theorem routh_hurwitz {f : ℂ[X]} {P Q : ℝ[X]} (hPQ : ∀ y : ℝ, f.eval (Complex.I * y) = P.eval y + Complex.I * Q.eval y)
    (hdeg : Q.degree < P.degree) (hf : ∀ z : ℂ, f.IsRoot z → z.re ≠ 0) :
    ∀ᶠ ξ in atTop, ∀ᶠ η in atBot, rootDifference f = (variation P Q ξ : ℤ) - variation P Q η := by
  have h1 : f.comp (C Complex.I * X) = cx P Q := by
    refine Polynomial.eq_of_infinite_eval_eq _ _ ?_
    refine (Set.infinite_range_of_injective Complex.ofReal_injective).mono ?_
    rintro _ ⟨y, rfl⟩
    change eval _ _ = eval _ _
    rw [eval_cx, ← hPQ y, eval_comp, eval_mul, eval_C, eval_X]
  have hroot : ∀ y, P.eval y = 0 → Q.eval y ≠ 0 := by
    intro y hP hQ
    refine hf (Complex.I * y) ?_ (by simp)
    rw [IsRoot.def, hPQ, hP, hQ]; simp
  have hP : P ≠ 0 := by rintro rfl; simp at hdeg
  have h2 := eventually_variation Q hP
  filter_upwards [bal_eq (Q.natDegree + 1) P Q (degree_le_natDegree.trans_lt (by exact_mod_cast Nat.lt_succ_self _))
    hdeg hroot, atTop_le_cofinite h2] with ξ h3 h4
  filter_upwards [h3, atBot_le_cofinite h2] with η h5 h6
  rw [h4, h6, ← h5, ← h1, bal_rotate]

/-- The normalization in `routh_hurwitz` is no restriction: every nonzero polynomial has a nonzero constant multiple
with this property. -/
theorem exists_normalization {f : ℂ[X]} (hf : f ≠ 0) : ∃ (c : ℂ) (P Q : ℝ[X]), c ≠ 0 ∧ Q.degree < P.degree ∧
    ∀ y : ℝ, (C c * f).eval (Complex.I * y) = P.eval y + Complex.I * Q.eval y := by
  set F := f.comp (C Complex.I * X) with hF
  have hX : (C Complex.I * X : ℂ[X]).natDegree = 1 := natDegree_C_mul_X _ Complex.I_ne_zero
  have hF0 : F.leadingCoeff ≠ 0 := by
    rw [hF, leadingCoeff_comp (by rw [hX]; simp)]
    exact mul_ne_zero (leadingCoeff_ne_zero.2 hf) (pow_ne_zero _ (by simp))
  have hF1 : F ≠ 0 := leadingCoeff_ne_zero.1 hF0
  set G := C F.leadingCoeff⁻¹ * F with hG
  have hGm : G.Monic := by rw [hG, mul_comm]; exact monic_mul_leadingCoeff_inv hF1
  let P : ℝ[X] := ∑ i ∈ Finset.range (G.natDegree + 1), monomial i (G.coeff i).re
  let Q : ℝ[X] := ∑ i ∈ Finset.range G.natDegree, monomial i (G.coeff i).im
  have hPc : P.coeff G.natDegree = 1 := by
    have h1 : G.coeff G.natDegree = 1 := hGm
    simp only [P]
    rw [finsetSum_coeff, Finset.sum_eq_single G.natDegree, coeff_monomial_same, h1]
    · rfl
    · intro i _ hi; exact coeff_monomial_of_ne _ hi.symm
    · intro h; exact absurd (Finset.mem_range.2 (Nat.lt_succ_self _)) h
  have hP0 : P ≠ 0 := by rintro h0; rw [h0] at hPc; simp at hPc
  have hQd : Q.degree < G.natDegree := by
    refine (degree_sum_le _ _).trans_lt ((Finset.sup_lt_iff (WithBot.bot_lt_coe _)).2 fun i hi => ?_)
    exact (degree_monomial_le _ _).trans_lt (by exact_mod_cast Finset.mem_range.1 hi)
  refine ⟨F.leadingCoeff⁻¹, P, Q, inv_ne_zero hF0, hQd.trans_le (le_degree_of_ne_zero (by rw [hPc]; exact one_ne_zero)),
    fun y => ?_⟩
  have h1 : (C F.leadingCoeff⁻¹ * f).eval (Complex.I * y) = G.eval (y : ℂ) := by
    rw [hG, hF, eval_mul, eval_mul, eval_C, eval_C, eval_comp, eval_mul, eval_C, eval_X]
  have h2 : ((G.coeff G.natDegree).im : ℂ) = 0 := by rw [show G.coeff G.natDegree = 1 from hGm]; simp
  rw [h1, eval_eq_sum_range]
  have h3 : ((Q.eval y : ℝ) : ℂ) = ∑ i ∈ Finset.range (G.natDegree + 1), ((G.coeff i).im : ℂ) * (y : ℂ) ^ i := by
    rw [Finset.sum_range_succ, h2, zero_mul, add_zero]
    simp [Q, eval_finsetSum]
  rw [h3, Finset.mul_sum]
  simp only [P, eval_finsetSum, eval_monomial]
  push_cast
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  conv_lhs => rw [← Complex.re_add_im (G.coeff i)]
  ring

/-- **Stability criterion** contained in the theorem: under the same assumptions all roots of `f` are in the open left
half plane iff `w(+∞) - w(-∞)` is the degree of `f`. -/
theorem stable_iff {f : ℂ[X]} {P Q : ℝ[X]} (hPQ : ∀ y : ℝ, f.eval (Complex.I * y) = P.eval y + Complex.I * Q.eval y)
    (hdeg : Q.degree < P.degree) (hf : ∀ z : ℂ, f.IsRoot z → z.re ≠ 0) :
    ∀ᶠ ξ in atTop, ∀ᶠ η in atBot,
      ((∀ z : ℂ, f.IsRoot z → z.re < 0) ↔ (variation P Q ξ : ℤ) - variation P Q η = f.natDegree) := by
  have hf0 : f ≠ 0 := by rintro rfl; exact hf 0 (by simp) rfl
  filter_upwards [routh_hurwitz hPQ hdeg hf] with ξ h1
  filter_upwards [h1] with η h2
  rw [← h2, rootDifference, (IsAlgClosed.splits f).natDegree_eq_card_roots]
  have h3 := f.roots.countP_le_card (fun z => z.re < 0)
  constructor
  · intro h
    have h4 : f.roots.countP (fun z => z.re < 0) = Multiset.card f.roots :=
      Multiset.countP_eq_card.2 fun z hz => h z (isRoot_of_mem_roots hz)
    have h5 : f.roots.countP (fun z => 0 < z.re) = 0 :=
      Multiset.countP_eq_zero.2 fun z hz => (h z (isRoot_of_mem_roots hz)).not_gt
    rw [h4, h5]; simp
  · intro h z hz
    have h4 : f.roots.countP (fun z => z.re < 0) = Multiset.card f.roots := by omega
    exact Multiset.countP_eq_card.1 h4 z ((mem_roots hf0).2 hz)

/-! ### The variation of the argument -/

open MeasureTheory Real in
/-- The argument of `y - z` changes by `π` or `-π` when `y` runs through the real line. -/
theorem argument_linear {z : ℂ} (hz : z.im ≠ 0) : Integrable (fun y : ℝ => (1 / ((y : ℂ) - z)).im) ∧
    ∫ y : ℝ, (1 / ((y : ℂ) - z)).im = π * (SignType.sign z.im : ℤ) := by
  have h1 : (fun y : ℝ => (1 / ((y : ℂ) - z)).im) = fun y => z.im⁻¹ * (1 + (z.im⁻¹ * (y - z.re)) ^ 2)⁻¹ := by
    funext y
    have h2 : 0 < (y - z.re) ^ 2 + z.im ^ 2 := by positivity
    rw [one_div, Complex.inv_im, Complex.normSq_apply]
    simp only [Complex.sub_im, Complex.ofReal_im, Complex.sub_re, Complex.ofReal_re, zero_sub, neg_neg]
    have h3 : (y - z.re) * (y - z.re) + -z.im * -z.im = (y - z.re) ^ 2 + z.im ^ 2 := by ring
    have h4 : 1 + (z.im⁻¹ * (y - z.re)) ^ 2 = ((y - z.re) ^ 2 + z.im ^ 2) / z.im ^ 2 := by field_simp; ring
    rw [h3, h4, inv_div]
    field_simp
  rw [h1]
  refine ⟨((integrable_inv_one_add_mul_sq (inv_ne_zero hz)).comp_sub_right z.re).const_mul _, ?_⟩
  rw [integral_const_mul, integral_sub_right_eq_self (fun y => (1 + (z.im⁻¹ * y) ^ 2)⁻¹) z.re,
    integral_univ_inv_one_add_mul_sq]
  rcases hz.lt_or_gt with h | h
  · rw [sign_neg h, abs_of_neg (inv_lt_zero.2 h)]; simp; field_simp
  · rw [sign_pos h, abs_of_pos (inv_pos.2 h)]; simp; field_simp

open MeasureTheory Real in
/-- Q4455015, **Routh–Hurwitz theorem**, equality with the variation of the argument: for a polynomial `f` without roots
on the imaginary axis the integral over the real line of the derivative of the argument of `f(iy)`, which is the
imaginary part of `(d/dy) f(iy) / f(iy)`, is `π` times the number of roots in the left half plane minus the number of
roots in the right half plane. -/
theorem argument_variation {f : ℂ[X]} (hf : ∀ z : ℂ, f.IsRoot z → z.re ≠ 0) :
    ∫ y : ℝ, (deriv (fun t : ℝ => f.eval (Complex.I * t)) y / f.eval (Complex.I * y)).im = π * rootDifference f := by
  have hf0 : f ≠ 0 := by rintro rfl; exact hf 0 (by simp) rfl
  set F := f.comp (C Complex.I * X) with hF
  have hev : ∀ x : ℂ, F.eval x = f.eval (Complex.I * x) := fun x => by
    rw [hF, eval_comp, eval_mul, eval_C, eval_X]
  have hne : ∀ y : ℝ, F.eval (y : ℂ) ≠ 0 := fun y h => hf (Complex.I * y) (by rw [IsRoot.def, ← hev, h]) (by simp)
  have hroots : ∀ z ∈ F.roots, z.im ≠ 0 := by
    intro z hz h0
    refine hne z.re ?_
    have h1 : ((z.re : ℝ) : ℂ) = z := by apply Complex.ext <;> simp [h0]
    rw [h1]; exact isRoot_of_mem_roots hz
  have h1 : (fun y : ℝ => (deriv (fun t : ℝ => f.eval (Complex.I * t)) y / f.eval (Complex.I * y)).im) =
      fun y : ℝ => (F.roots.map fun z => (1 / ((y : ℂ) - z)).im).sum := by
    funext y
    have h2 : deriv (fun t : ℝ => f.eval (Complex.I * t)) y = F.derivative.eval (y : ℂ) := by
      simp only [← hev]
      exact (F.hasDerivAt (y : ℂ)).comp_ofReal.deriv
    rw [h2, ← hev, (IsAlgClosed.splits F).eval_derivative_div_eval_of_ne_zero (hne y)]
    have := map_multiset_sum Complex.imAddGroupHom (F.roots.map fun z => 1 / ((y : ℂ) - z))
    rw [Multiset.map_map] at this
    exact this
  have key : ∀ s : Multiset ℂ, (∀ z ∈ s, z.im ≠ 0) →
      Integrable (fun y : ℝ => (s.map fun z => (1 / ((y : ℂ) - z)).im).sum) ∧
      ∫ y : ℝ, (s.map fun z => (1 / ((y : ℂ) - z)).im).sum =
        π * ((s.map fun z => (SignType.sign z.im : ℤ)).sum : ℤ) := by
    intro s
    induction s using Multiset.induction with
    | empty => intro _; simp
    | cons z s ih =>
      intro h
      obtain ⟨i1, e1⟩ := argument_linear (h z (by simp))
      obtain ⟨i2, e2⟩ := ih fun w hw => h w (by simp [hw])
      simp only [Multiset.map_cons, Multiset.sum_cons]
      refine ⟨i1.add i2, ?_⟩
      rw [integral_add i1 i2, e1, e2]
      push_cast
      ring
  rw [h1, (key _ hroots).2, ← bal_rotate]
  rfl

end Thousand.RouthHurwitz
