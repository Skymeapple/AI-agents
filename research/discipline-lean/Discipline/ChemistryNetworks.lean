import Discipline.FlowTools

/-! # Chemical reaction networks (16, 23) -/

namespace Discipline.Networks

open Set Filter Topology Discipline.Flow

/-- A reaction network with species `ι` and reactions `ρ`: reaction `r` consumes `source r i` and
produces `product r i` molecules of species `i`. -/
structure Network (ι ρ : Type*) where
  source : ρ → ι → ℕ
  product : ρ → ι → ℕ

variable {ι ρ : Type*} [Fintype ι] [Fintype ρ] (N : Network ι ρ)

namespace Network

/-- The reaction vector of `r`. -/
def vec (r : ρ) (i : ι) : ℝ := (N.product r i : ℝ) - N.source r i

/-- The stoichiometric subspace. -/
def stoich : Submodule ℝ (ι → ℝ) := Submodule.span ℝ (range N.vec)

/-- The right hand side `∑ r, v r x • vec r` for rate functions `v`. -/
def field (v : ρ → (ι → ℝ) → ℝ) (x : ι → ℝ) : ι → ℝ := ∑ r, v r x • N.vec r

/-- Mass action kinetics with rate constants `k`. -/
def massAction (k : ρ → ℝ) (r : ρ) (x : ι → ℝ) : ℝ := k r * ∏ i, x i ^ N.source r i

theorem field_apply (v : ρ → (ι → ℝ) → ℝ) (x : ι → ℝ) (i : ι) :
    N.field v x i = ∑ r, v r x * N.vec r i := by
  simp [field, Finset.sum_apply]

end Network

open Network

/-- Entry 16, **stoichiometric conservation laws**: for arbitrary rate functions `v`, a linear form that
vanishes on the stoichiometric subspace is constant along every solution, on any interval `J`. -/
theorem conservation (v : ρ → (ι → ℝ) → ℝ) {J : Set ℝ} (hJ : J.OrdConnected) {x : ℝ → ι → ℝ}
    (hx : ∀ t ∈ J, HasDerivWithinAt x (N.field v (x t)) J t) (l : (ι → ℝ) →ₗ[ℝ] ℝ)
    (hl : ∀ s ∈ N.stoich, l s = 0) {s t : ℝ} (hs : s ∈ J) (ht : t ∈ J) : l (x t) = l (x s) := by
  have h0 : ∀ y, l (N.field v y) = 0 := fun y =>
    hl _ (Submodule.sum_mem _ fun r _ => Submodule.smul_mem _ _ (Submodule.subset_span ⟨r, rfl⟩))
  have hd : ∀ t ∈ J, HasDerivWithinAt (fun t => l (x t)) 0 J t := fun t ht => by
    have := (LinearMap.toContinuousLinearMap l).hasFDerivAt.comp_hasDerivWithinAt t (hx t ht)
    exact this.congr_deriv (h0 _)
  have := hJ.convex.norm_image_sub_le_of_norm_hasDerivWithin_le (C := 0) hd (by simp) hs ht
  rw [zero_mul, norm_le_zero_iff, sub_eq_zero] at this
  exact this

/-- A vector lies in the stoichiometric subspace if it is orthogonal to everything orthogonal to the
reaction vectors. -/
theorem mem_stoich {u : ι → ℝ}
    (h : ∀ w : ι → ℝ, (∀ r, ∑ i, w i * N.vec r i = 0) → ∑ i, w i * u i = 0) : u ∈ N.stoich := by
  classical
  by_contra hu
  obtain ⟨f, hf, hker⟩ := Submodule.exists_le_ker_of_notMem hu
  have hrep : ∀ y : ι → ℝ, f y = ∑ i, f (Pi.single i 1) * y i := fun y => by
    conv_lhs => rw [pi_eq_sum_univ' y]
    simp [map_sum, mul_comm]
  refine hf ?_
  rw [hrep]
  refine h _ fun r => ?_
  rw [← hrep]
  exact hker (Submodule.subset_span ⟨r, rfl⟩)

/-- Entry 16, equivalently: a solution stays in its stoichiometric compatibility class. -/
theorem stays_in_class (v : ρ → (ι → ℝ) → ℝ) {J : Set ℝ} (hJ : J.OrdConnected) {x : ℝ → ι → ℝ}
    (hx : ∀ t ∈ J, HasDerivWithinAt x (N.field v (x t)) J t) {s t : ℝ} (hs : s ∈ J) (ht : t ∈ J) :
    x t - x s ∈ N.stoich := by
  refine mem_stoich N fun w hw => ?_
  let l : (ι → ℝ) →ₗ[ℝ] ℝ := ∑ i, w i • LinearMap.proj i
  have hl : ∀ y, l y = ∑ i, w i * y i := fun y => by simp [l]
  have := conservation N v hJ hx l (fun s hs => by
    induction hs using Submodule.span_induction with
    | mem y hy => obtain ⟨r, rfl⟩ := hy; rw [hl]; exact hw r
    | zero => simp
    | add a b _ _ ha hb => rw [map_add, ha, hb, add_zero]
    | smul c a _ ha => rw [map_smul, ha, smul_zero]) hs ht
  rw [← hl, map_sub, this, sub_self]

/-- Entry 16, **the positive orthant is invariant under mass action kinetics**: a solution on `[0, b]`
with positive rate constants that starts with all concentrations positive keeps them positive. -/
theorem positive {k : ρ → ℝ} (hk : ∀ r, 0 < k r) {b : ℝ} {x : ℝ → ι → ℝ}
    (hx : ∀ t ∈ Icc 0 b, HasDerivWithinAt x (N.field (N.massAction k) (x t)) (Icc 0 b) t)
    (h0 : ∀ i, 0 < x 0 i) : ∀ t ∈ Icc 0 b, ∀ i, 0 < x t i := by
  classical
  have cx : ContinuousOn x (Icc 0 b) := fun t ht => (hx t ht).continuousWithinAt
  have cxi : ∀ i, ContinuousOn (fun t => x t i) (Icc 0 b) := fun i =>
    (continuous_apply i).comp_continuousOn cx
  by_contra hcon
  push Not at hcon
  obtain ⟨t₁, ht₁, i₁, hi₁⟩ := hcon
  -- the first time `T` at which some species vanishes
  let Z : Set ℝ := ⋃ i, Icc 0 b ∩ (fun t => x t i) ⁻¹' Iic 0
  have hZ : IsCompact Z := isCompact_iUnion fun i =>
    isCompact_Icc.of_isClosed_subset ((cxi i).preimage_isClosed_of_isClosed isClosed_Icc isClosed_Iic)
      inter_subset_left
  obtain ⟨T, hT, hmin⟩ := hZ.exists_isLeast ⟨t₁, mem_iUnion.2 ⟨i₁, ht₁, hi₁⟩⟩
  obtain ⟨i, hTb, hTi⟩ := mem_iUnion.1 hT
  have hTi : x T i ≤ 0 := hTi
  have hsub : Icc 0 T ⊆ Icc 0 b := Icc_subset_Icc_right hTb.2
  have hT0 : 0 < T := lt_of_le_of_ne hTb.1 fun h => by rw [← h] at hTi; exact absurd (h0 i) hTi.not_gt
  have hpos : ∀ t ∈ Ico 0 T, ∀ j, 0 < x t j := fun t ht j => by
    by_contra hj
    exact absurd (hmin (mem_iUnion.2 ⟨j, hsub (Ico_subset_Icc_self ht), not_lt.1 hj⟩)) ht.2.not_ge
  -- consumption of `i` is `x i` times a continuous function
  let q : ρ → (ι → ℝ) → ℝ := fun r y =>
    k r * N.source r i * (y i ^ (N.source r i - 1) * ∏ j ∈ Finset.univ.erase i, y j ^ N.source r j)
  have hq : ∀ r y, N.massAction k r y * N.source r i = y i * q r y := fun r y => by
    simp only [massAction, q]
    rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ i)]
    rcases Nat.eq_zero_or_pos (N.source r i) with h | h
    · simp [h]
    · rw [← Nat.sub_add_cancel h, pow_succ]
      simp only [Nat.add_sub_cancel]
      ring
  have cq : ContinuousOn (fun t => ∑ r, q r (x t)) (Icc 0 T) := by
    have h1 : Continuous fun y : ι → ℝ => ∑ r, q r y := by fun_prop
    exact h1.comp_continuousOn (cx.mono hsub)
  obtain ⟨M, hM⟩ := (isCompact_Icc.image_of_continuousOn cq).bddAbove
  have hMt : ∀ t ∈ Icc 0 T, ∑ r, q r (x t) ≤ M := fun t ht => hM (mem_image_of_mem _ ht)
  have hd : ∀ t ∈ Ioo 0 T, HasDerivAt (fun t => x t i * Real.exp (M * t))
      ((∑ r, N.massAction k r (x t) * N.product r i + x t i * (M - ∑ r, q r (x t))) *
        Real.exp (M * t)) t := fun t ht => by
    have h1 := (hasDerivAt_pi.1 ((hx t (hsub (Ioo_subset_Icc_self ht))).hasDerivAt
      (Icc_mem_nhds ht.1 (ht.2.trans_le hTb.2)))) i
    refine (h1.mul ((hasDerivAt_id t).const_mul M).exp).congr_deriv ?_
    rw [N.field_apply]
    simp only [vec, mul_sub, Finset.sum_sub_distrib, hq, id, Finset.mul_sum]
    ring
  have mono : MonotoneOn (fun t => x t i * Real.exp (M * t)) (Icc 0 T) := by
    refine monotoneOn_of_deriv_nonneg (convex_Icc _ _)
      (((cxi i).mono hsub).mul (by fun_prop)) (fun t ht => ?_) (fun t ht => ?_) <;>
      rw [interior_Icc] at ht
    · exact (hd t ht).differentiableAt.differentiableWithinAt
    · rw [(hd t ht).deriv]
      have hp := hpos t (Ioo_subset_Ico_self ht)
      refine mul_nonneg (add_nonneg (Finset.sum_nonneg fun r _ => mul_nonneg (mul_nonneg (hk r).le
        (Finset.prod_nonneg fun j _ => pow_nonneg (hp j).le _)) (Nat.cast_nonneg _))
        (mul_nonneg (hp i).le (by linarith [hMt t (Ioo_subset_Icc_self ht)]))) (Real.exp_pos _).le
  have := mono ⟨le_rfl, hT0.le⟩ ⟨hT0.le, le_rfl⟩ hT0.le
  simp only [mul_zero, Real.exp_zero, mul_one] at this
  have h2 := mul_nonpos_of_nonpos_of_nonneg hTi (Real.exp_pos (M * T)).le
  linarith [h0 i]

/-! ## Complex balanced systems -/

/-- `c` is a complex balanced state: for each complex `z`, the rate at which `z` is consumed equals
the rate at which it is produced. -/
def ComplexBalanced (k : ρ → ℝ) (c : ι → ℝ) : Prop :=
  ∀ z : ι → ℕ, ∑ r with N.source r = z, N.massAction k r c = ∑ r with N.product r = z, N.massAction k r c

/-- The pseudo-Helmholtz function relative to `c`. -/
noncomputable def helmholtz (c x : ι → ℝ) : ℝ :=
  ∑ i, (x i * (Real.log (x i) - Real.log (c i) - 1) + c i)

/-- Dissipation: the derivative of the pseudo-Helmholtz function along the flow. -/
noncomputable def dissipation (k : ρ → ℝ) (c x : ι → ℝ) : ℝ :=
  ∑ i, N.field (N.massAction k) x i * (Real.log (x i) - Real.log (c i))

variable {N} {k : ρ → ℝ} {c x y : ι → ℝ}

/-- Weighted sums over sources and over products of a complex balanced state agree. -/
theorem ComplexBalanced.sum_eq (hc : ComplexBalanced N k c) (h : (ι → ℕ) → ℝ) :
    ∑ r, N.massAction k r c * h (N.source r) = ∑ r, N.massAction k r c * h (N.product r) := by
  classical
  let Z : Finset (ι → ℕ) := Finset.univ.image N.source ∪ Finset.univ.image N.product
  rw [← Finset.sum_fiberwise_of_maps_to (s := Finset.univ) (t := Z) (g := N.source)
      (fun r _ => Finset.mem_union_left _ (Finset.mem_image_of_mem _ (Finset.mem_univ r))),
    ← Finset.sum_fiberwise_of_maps_to (s := Finset.univ) (t := Z) (g := N.product)
      (fun r _ => Finset.mem_union_right _ (Finset.mem_image_of_mem _ (Finset.mem_univ r)))]
  refine Finset.sum_congr rfl fun z _ => ?_
  rw [Finset.sum_congr rfl fun r hr => by rw [(Finset.mem_filter.1 hr).2],
    Finset.sum_congr (s₁ := Finset.univ.filter fun r => N.product r = z) rfl
      fun r hr => by rw [(Finset.mem_filter.1 hr).2],
    ← Finset.sum_mul, ← Finset.sum_mul]
  congr 1
  convert hc z

/-- A complex balanced state is an equilibrium. -/
theorem ComplexBalanced.equilibrium (hc : ComplexBalanced N k c) : N.field (N.massAction k) c = 0 := by
  ext i
  rw [N.field_apply]
  simp only [vec, mul_sub, Finset.sum_sub_distrib, Pi.zero_apply]
  rw [hc.sum_eq fun z => (z i : ℝ), sub_self]

theorem massAction_eq (hcp : ∀ i, 0 < c i) (hx : ∀ i, 0 < x i) (r : ρ) :
    N.massAction k r x = N.massAction k r c *
      Real.exp (∑ i, N.source r i * (Real.log (x i) - Real.log (c i))) := by
  rw [massAction, massAction, mul_assoc, Real.exp_sum, ← Finset.prod_mul_distrib]
  congr 1
  refine Finset.prod_congr rfl fun i _ => ?_
  rw [Real.exp_nat_mul, Real.exp_sub, Real.exp_log (hx i), Real.exp_log (hcp i), ← mul_pow,
    mul_div_cancel₀ _ (hcp i).ne']

theorem exp_mul_sub_le (a b : ℝ) : Real.exp a * (b - a) ≤ Real.exp b - Real.exp a := by
  have := mul_le_mul_of_nonneg_left (Real.add_one_le_exp (b - a)) (Real.exp_pos a).le
  rw [← Real.exp_add, add_sub_cancel] at this
  linarith

theorem exp_mul_sub_lt {a b : ℝ} (h : a ≠ b) : Real.exp a * (b - a) < Real.exp b - Real.exp a := by
  have := mul_lt_mul_of_pos_left (Real.add_one_lt_exp (sub_ne_zero.2 h.symm)) (Real.exp_pos a)
  rw [← Real.exp_add, add_sub_cancel] at this
  linarith

theorem dissipation_eq (hcp : ∀ i, 0 < c i) (hx : ∀ i, 0 < x i) :
    dissipation N k c x = ∑ r, N.massAction k r c *
      (Real.exp (∑ i, N.source r i * (Real.log (x i) - Real.log (c i))) *
        (∑ i, N.product r i * (Real.log (x i) - Real.log (c i)) -
          ∑ i, N.source r i * (Real.log (x i) - Real.log (c i)))) := by
  simp only [dissipation, N.field_apply, Finset.sum_mul]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun r _ => ?_
  rw [← mul_assoc, ← massAction_eq hcp hx, ← Finset.sum_sub_distrib, Finset.mul_sum]
  exact Finset.sum_congr rfl fun i _ => by rw [vec]; ring

/-- For a complex balanced system and positive `x`: the dissipation is nonpositive, and it vanishes
exactly at the equilibria, which are the `x` with `log x - log c` orthogonal to all reactions. -/
theorem dissipation_nonpos (hk : ∀ r, 0 < k r) (hcp : ∀ i, 0 < c i) (hc : ComplexBalanced N k c)
    (hx : ∀ i, 0 < x i) :
    dissipation N k c x ≤ 0 ∧
    (dissipation N k c x = 0 ↔ N.field (N.massAction k) x = 0) ∧
    (N.field (N.massAction k) x = 0 ↔ ∀ r, ∑ i, (Real.log (x i) - Real.log (c i)) * N.vec r i = 0) := by
  set a : ρ → ℝ := fun r => ∑ i, N.source r i * (Real.log (x i) - Real.log (c i)) with ha
  set b : ρ → ℝ := fun r => ∑ i, N.product r i * (Real.log (x i) - Real.log (c i)) with hb
  have hM : ∀ r, 0 < N.massAction k r c := fun r =>
    mul_pos (hk r) (Finset.prod_pos fun i _ => pow_pos (hcp i) _)
  have h0 : ∑ r, N.massAction k r c * (Real.exp (b r) - Real.exp (a r)) = 0 := by
    simp only [mul_sub, Finset.sum_sub_distrib]
    rw [hc.sum_eq fun z => Real.exp (∑ i, z i * (Real.log (x i) - Real.log (c i))), sub_self]
  have hD : dissipation N k c x = ∑ r, N.massAction k r c * (Real.exp (a r) * (b r - a r)) :=
    dissipation_eq hcp hx
  have hle : ∀ r ∈ Finset.univ, N.massAction k r c * (Real.exp (a r) * (b r - a r)) ≤
      N.massAction k r c * (Real.exp (b r) - Real.exp (a r)) := fun r _ =>
    mul_le_mul_of_nonneg_left (exp_mul_sub_le _ _) (hM r).le
  have hab : ∀ r, ∑ i, (Real.log (x i) - Real.log (c i)) * N.vec r i = b r - a r := fun r => by
    simp only [ha, hb, ← Finset.sum_sub_distrib, vec]
    exact Finset.sum_congr rfl fun i _ => by ring
  have i1 : dissipation N k c x = 0 → ∀ r, b r - a r = 0 := fun h r => by
    by_contra hr
    have := Finset.sum_lt_sum hle ⟨r, Finset.mem_univ r, mul_lt_mul_of_pos_left
      (exp_mul_sub_lt fun h => hr (by rw [h, sub_self])) (hM r)⟩
    rw [h0, ← hD, h] at this
    exact lt_irrefl _ this
  have i2 : (∀ r, b r - a r = 0) → N.field (N.massAction k) x = 0 := fun h => by
    ext i
    rw [N.field_apply, Pi.zero_apply]
    simp only [vec, mul_sub, Finset.sum_sub_distrib]
    rw [sub_eq_zero]
    have e1 : ∀ r, N.massAction k r x = N.massAction k r c * Real.exp (a r) := massAction_eq hcp hx
    have e2 : ∀ r, N.massAction k r x = N.massAction k r c * Real.exp (b r) := fun r => by
      rw [e1, sub_eq_zero.1 (h r)]
    have f1 : ∑ r, N.massAction k r x * (N.product r i : ℝ) =
        ∑ r, N.massAction k r c * (Real.exp (b r) * N.product r i) :=
      Finset.sum_congr rfl fun r _ => by rw [e2 r, mul_assoc]
    have f2 : ∑ r, N.massAction k r x * (N.source r i : ℝ) =
        ∑ r, N.massAction k r c * (Real.exp (a r) * N.source r i) :=
      Finset.sum_congr rfl fun r _ => by rw [e1 r, mul_assoc]
    rw [f1, f2]
    exact (hc.sum_eq fun z => Real.exp (∑ i, z i * (Real.log (x i) - Real.log (c i))) * z i).symm
  have i3 : N.field (N.massAction k) x = 0 → dissipation N k c x = 0 := fun h => by
    simp [dissipation, h]
  refine ⟨?_, ⟨fun h => i2 (i1 h), i3⟩, ⟨fun h r => by rw [hab]; exact i1 (i3 h) r,
    fun h => i2 fun r => by rw [← hab]; exact h r⟩⟩
  rw [hD, ← h0]
  exact Finset.sum_le_sum hle

theorem helmholtz_hasDerivWithinAt {x : ℝ → ι → ℝ} {J : Set ℝ} {t : ℝ}
    (hx : HasDerivWithinAt x (N.field (N.massAction k) (x t)) J t) (hp : ∀ i, 0 < x t i) :
    HasDerivWithinAt (fun t => helmholtz c (x t)) (dissipation N k c (x t)) J t := by
  refine HasDerivWithinAt.fun_sum fun i _ => ?_
  have h1 := hasDerivWithinAt_pi.1 hx i
  have h2 := (h1.mul (((h1.log (hp i).ne').sub_const (Real.log (c i))).sub_const 1)).add_const (c i)
  refine h2.congr_deriv ?_
  have := (hp i).ne'
  field_simp
  ring

/-- Entry 23, **Horn-Jackson theorem, Lyapunov function**: for a mass action system with a positive
complex balanced state `c`, along every solution that starts positive the pseudo-Helmholtz function
`∑ x (log x - log c - 1) + c` is nonincreasing, and its derivative is strictly negative at every time
at which the state is not an equilibrium. -/
theorem horn_jackson_lyapunov (hk : ∀ r, 0 < k r) (hcp : ∀ i, 0 < c i) (hc : ComplexBalanced N k c)
    {x : ℝ → ι → ℝ} (hx : IsSol (N.field (N.massAction k)) x) (h0 : ∀ i, 0 < x 0 i) :
    AntitoneOn (fun t => helmholtz c (x t)) (Ici 0) ∧
    ∀ t, 0 ≤ t → ∃ D, HasDerivWithinAt (fun t => helmholtz c (x t)) D (Ici 0) t ∧ D ≤ 0 ∧
      (N.field (N.massAction k) (x t) ≠ 0 → D < 0) := by
  have hp : ∀ t, 0 ≤ t → ∀ i, 0 < x t i := fun t ht => positive N hk
    (fun u hu => (hx u hu.1).mono Icc_subset_Ici_self) h0 t ⟨ht, le_rfl⟩
  have hd : ∀ t, 0 ≤ t → HasDerivWithinAt (fun t => helmholtz c (x t)) (dissipation N k c (x t))
      (Ici 0) t := fun t ht => helmholtz_hasDerivWithinAt (hx t ht) (hp t ht)
  constructor
  · refine antitoneOn_of_deriv_nonpos (convex_Ici 0) (fun t ht => (hd t ht).continuousWithinAt)
      (fun t ht => ((hd t (interior_subset ht)).mono interior_subset).differentiableWithinAt)
      (fun t ht => ?_)
    rw [interior_Ici] at ht
    have ht' : 0 < t := ht
    rw [((hd t ht'.le).hasDerivAt (Ici_mem_nhds ht')).deriv]
    exact (dissipation_nonpos hk hcp hc (hp t ht'.le)).1
  · intro t ht
    have h := dissipation_nonpos hk hcp hc (hp t ht)
    exact ⟨_, hd t ht, h.1, fun hne => lt_of_le_of_ne h.1 fun h' => hne (h.2.1.1 h')⟩

/-- Each summand of the pseudo-Helmholtz function is nonnegative and grows at least linearly. -/
theorem helmholtz_term_ge {c x : ℝ} (hc : 0 < c) (hx : 0 < x) :
    0 ≤ x * (Real.log x - Real.log c - 1) + c ∧
    x ≤ x * (Real.log x - Real.log c - 1) + c + c * Real.exp 1 := by
  have key : ∀ s : ℝ, s * x - c * Real.exp s ≤ x * (Real.log x - Real.log c - 1) := fun s => by
    have h := mul_le_mul_of_nonneg_left
      (Real.add_one_le_exp (s - (Real.log x - Real.log c))) hx.le
    rw [Real.exp_sub, Real.exp_sub, Real.exp_log hx, Real.exp_log hc,
      show x * (Real.exp s / (x / c)) = c * Real.exp s by field_simp] at h
    linarith
  have h0 := key 0
  have h1 := key 1
  rw [Real.exp_zero] at h0
  constructor <;> linarith

/-- Sublevel sets of the pseudo-Helmholtz function in the open orthant are bounded. -/
theorem le_helmholtz (hcp : ∀ i, 0 < c i) (hx : ∀ i, 0 < x i) (i : ι) :
    x i ≤ helmholtz c x + c i * Real.exp 1 := by
  have h1 := Finset.single_le_sum (s := Finset.univ)
    (f := fun i => x i * (Real.log (x i) - Real.log (c i) - 1) + c i)
    (fun i _ => (helmholtz_term_ge (hcp i) (hx i)).1) (Finset.mem_univ i)
  have h2 := (helmholtz_term_ge (hcp i) (hx i)).2
  simp only [helmholtz] at h1 ⊢
  linarith

/-- Entry 23, **Horn-Jackson theorem, global solutions**: for a mass action system with a positive
complex balanced state there is, from every positive initial state, exactly one solution on `[0, ∞)`;
it stays positive and bounded. So `horn_jackson_lyapunov` applies to a solution through every positive
state. -/
theorem horn_jackson_global (hk : ∀ r, 0 < k r) (hcp : ∀ i, 0 < c i) (hc : ComplexBalanced N k c)
    {x₀ : ι → ℝ} (h0 : ∀ i, 0 < x₀ i) :
    ∃ x, x 0 = x₀ ∧ IsSol (N.field (N.massAction k)) x ∧
      (∀ t, 0 ≤ t → ∀ i, 0 < x t i ∧ x t i ≤ helmholtz c x₀ + c i * Real.exp 1) ∧
      ∀ y, y 0 = x₀ → IsSol (N.field (N.massAction k)) y → ∀ t, 0 ≤ t → y t = x t := by
  have hf : ContDiff ℝ 1 (N.field (N.massAction k)) := by
    rw [contDiff_pi]
    intro i
    simp only [N.field_apply, massAction]
    fun_prop
  -- a priori bounds on a finite interval
  have bd : ∀ (b : ℝ) (x : ℝ → ι → ℝ), 0 ≤ b → x 0 = x₀ →
      (∀ t ∈ Icc 0 b, HasDerivWithinAt x (N.field (N.massAction k) (x t)) (Icc 0 b) t) →
      ∀ i, 0 < x b i ∧ x b i ≤ helmholtz c x₀ + c i * Real.exp 1 := by
    intro b x hb hx0 hx i
    have hp := positive N hk hx (by rwa [hx0])
    have hd := fun t ht => helmholtz_hasDerivWithinAt (c := c) (hx t ht) (hp t ht)
    have hanti : AntitoneOn (fun t => helmholtz c (x t)) (Icc 0 b) := by
      refine antitoneOn_of_deriv_nonpos (convex_Icc _ _) (fun t ht => (hd t ht).continuousWithinAt)
        (fun t ht => ((hd t (interior_subset ht)).mono interior_subset).differentiableWithinAt)
        (fun t ht => ?_)
      rw [interior_Icc] at ht
      rw [((hd t (Ioo_subset_Icc_self ht)).hasDerivAt (Icc_mem_nhds ht.1 ht.2)).deriv]
      exact (dissipation_nonpos hk hcp hc (hp t (Ioo_subset_Icc_self ht))).1
    have h1 := hanti ⟨le_rfl, hb⟩ ⟨hb, le_rfl⟩ hb
    simp only [hx0] at h1
    have h2 := le_helmholtz hcp (hp b ⟨hb, le_rfl⟩) i
    exact ⟨hp b ⟨hb, le_rfl⟩ i, by linarith⟩
  obtain ⟨x, hx0, hx⟩ := exists_isSol hf x₀
    (C := univ.pi fun i => Icc 0 (helmholtz c x₀ + c i * Real.exp 1))
    (isCompact_univ_pi fun _ => isCompact_Icc) fun b _ x hx0 hx t ht i _ => by
      have := bd t x ht.1 hx0
        (fun u hu => (hx u ⟨hu.1, hu.2.trans_lt ht.2⟩).hasDerivWithinAt) i
      exact ⟨this.1.le, this.2⟩
  exact ⟨x, hx0, hx, fun t ht => bd t x ht hx0 fun u hu => (hx u hu.1).mono Icc_subset_Ici_self,
    fun y hy0 hy => IsSol.unique hf hy hx (by rw [hx0, hy0])⟩

/-- Linear growth of `c e^m - u m`. -/
theorem exp_sub_linear_ge {c u : ℝ} (hc : 0 < c) (hu : 0 < u) (m : ℝ) :
    u * |m| - |2 * u * (1 - Real.log (2 * u / c))| ≤ c * Real.exp m - u * m := by
  rcases le_total m 0 with h | h
  · rw [abs_of_nonpos h]
    have := mul_pos hc (Real.exp_pos m)
    have := abs_nonneg (2 * u * (1 - Real.log (2 * u / c)))
    linarith
  · rw [abs_of_nonneg h]
    have h1 := mul_le_mul_of_nonneg_left (Real.add_one_le_exp (m - Real.log (2 * u / c)))
      (show 0 ≤ 2 * u by linarith)
    rw [Real.exp_sub, Real.exp_log (by positivity),
      show 2 * u * (Real.exp m / (2 * u / c)) = c * Real.exp m by field_simp] at h1
    have h2 := neg_abs_le (2 * u * (1 - Real.log (2 * u / c)))
    linarith

/-- Entry 23, **Horn-Jackson theorem, equilibria**: for a mass action system with a positive complex
balanced state, each positive stoichiometric compatibility class `(x₀ + S) ∩ ℝ₊ⁿ`, `x₀ > 0`, contains
exactly one equilibrium. -/
theorem horn_jackson_existsUnique (hk : ∀ r, 0 < k r) (hcp : ∀ i, 0 < c i)
    (hc : ComplexBalanced N k c) {x₀ : ι → ℝ} (h0 : ∀ i, 0 < x₀ i) :
    ∃! x : ι → ℝ, (∀ i, 0 < x i) ∧ x - x₀ ∈ N.stoich ∧ N.field (N.massAction k) x = 0 := by
  -- linear forms orthogonal to the reactions vanish on the stoichiometric subspace
  have ann : ∀ w : ι → ℝ, (∀ r, ∑ i, w i * N.vec r i = 0) → ∀ s ∈ N.stoich, ∑ i, w i * s i = 0 := by
    intro w hw s hs
    induction hs using Submodule.span_induction with
    | mem y hy => obtain ⟨r, rfl⟩ := hy; exact hw r
    | zero => simp
    | add a b _ _ ha hb => simp only [Pi.add_apply, mul_add, Finset.sum_add_distrib, ha, hb, add_zero]
    | smul c a _ ha =>
      have : ∀ i, w i * (c • a) i = c * (w i * a i) := fun i => by simp; ring
      rw [Finset.sum_congr rfl fun i _ => this i, ← Finset.mul_sum, ha, mul_zero]
  -- minimise `∑ c e^m - x₀ m` over `m` orthogonal to the reactions
  let φ : (ι → ℝ) → ℝ := fun m => ∑ i, (c i * Real.exp (m i) - x₀ i * m i)
  let W : Set (ι → ℝ) := {m | ∀ r, ∑ i, m i * N.vec r i = 0}
  have hW : IsClosed W := by
    simp only [W, setOf_forall]
    exact isClosed_iInter fun r => isClosed_eq (by fun_prop) continuous_const
  have hφ : Continuous φ := by fun_prop
  let B := ∑ i, |2 * x₀ i * (1 - Real.log (2 * x₀ i / c i))|
  have hcoer : ∀ m i, x₀ i * |m i| ≤ φ m + B := fun m i => by
    have h1 : ∑ j, x₀ j * |m j| ≤ φ m + B := by
      rw [← Finset.sum_add_distrib]
      exact Finset.sum_le_sum fun j _ => by linarith [exp_sub_linear_ge (hcp j) (h0 j) (m j)]
    exact (Finset.single_le_sum (f := fun j => x₀ j * |m j|)
      (fun j _ => mul_nonneg (h0 j).le (abs_nonneg _)) (Finset.mem_univ i)).trans h1
  let C : Set (ι → ℝ) := W ∩ {m | φ m ≤ φ 0}
  have hCc : IsCompact C := by
    refine (isCompact_univ_pi fun i => isCompact_Icc (a := -((φ 0 + B) / x₀ i))
      (b := (φ 0 + B) / x₀ i)).of_isClosed_subset
      (hW.inter (isClosed_le hφ continuous_const)) fun m hm i _ => ?_
    have h1 : φ m ≤ φ 0 := hm.2
    refine abs_le.1 ((le_div_iff₀' (h0 i)).2 ?_)
    linarith [hcoer m i]
  have h0W : (0 : ι → ℝ) ∈ W := fun r => by simp
  obtain ⟨m, hm, hmin⟩ := hCc.exists_isMinOn ⟨0, h0W, le_refl (φ 0)⟩ hφ.continuousOn
  have hmin' : ∀ w ∈ W, φ m ≤ φ w := fun w hw => by
    by_cases h : φ w ≤ φ 0
    · exact hmin ⟨hw, h⟩
    · exact (show φ m ≤ φ 0 from hm.2).trans (not_le.1 h).le
  refine existsUnique_of_exists_of_unique
    ⟨fun i => c i * Real.exp (m i), fun i => mul_pos (hcp i) (Real.exp_pos _), ?_, ?_⟩ ?_
  · refine mem_stoich N fun w hw => ?_
    have hd : HasDerivAt (fun s : ℝ => φ (m + s • w))
        (∑ i, (c i * (Real.exp (m i + 0 * w i) * w i) - x₀ i * w i)) 0 := by
      refine HasDerivAt.fun_sum fun i _ => ?_
      have h1 : HasDerivAt (fun s : ℝ => m i + s * w i) (w i) 0 := by
        simpa using ((hasDerivAt_id (0 : ℝ)).mul_const (w i)).const_add (m i)
      exact (h1.exp.const_mul (c i)).sub (h1.const_mul (x₀ i))
    have hloc : IsLocalMin (fun s : ℝ => φ (m + s • w)) 0 := Eventually.of_forall fun s => by
      simp only [zero_smul, add_zero]
      refine hmin' _ fun r => ?_
      have e : ∀ i, (m + s • w) i * N.vec r i = m i * N.vec r i + s * (w i * N.vec r i) := fun i => by
        simp; ring
      rw [Finset.sum_congr rfl fun i _ => e i, Finset.sum_add_distrib, ← Finset.mul_sum, hw r,
        hm.1 r, mul_zero, add_zero]
    have := hloc.hasDerivAt_eq_zero hd
    rw [← this]
    exact Finset.sum_congr rfl fun i _ => by simp; ring
  · refine ((dissipation_nonpos hk hcp hc fun i => mul_pos (hcp i) (Real.exp_pos _)).2.2).2 fun r => ?_
    rw [← hm.1 r]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Real.log_mul (hcp i).ne' (Real.exp_pos _).ne', Real.log_exp, add_sub_cancel_left]
  · -- uniqueness: `∑ (x - y) (log x - log y) = 0`
    have huniq : ∀ x y : ι → ℝ, (∀ i, 0 < x i) → (∀ i, 0 < y i) → x - x₀ ∈ N.stoich →
        y - x₀ ∈ N.stoich → N.field (N.massAction k) x = 0 → N.field (N.massAction k) y = 0 →
        x = y := by
      intro x y px py sx sy ex ey
      have hx := (dissipation_nonpos hk hcp hc px).2.2.1 ex
      have hy := (dissipation_nonpos hk hcp hc py).2.2.1 ey
      have hs : x - y ∈ N.stoich := by simpa using N.stoich.sub_mem sx sy
      have h1 := ann (fun i => Real.log (x i) - Real.log (y i)) (fun r => by
        have := congrArg₂ (· - ·) (hx r) (hy r)
        simp only [← Finset.sum_sub_distrib, sub_zero] at this
        rw [← this]
        exact Finset.sum_congr rfl fun i _ => by ring) _ hs
      have hterm : ∀ a b : ℝ, 0 < a → 0 < b → a ≠ b → 0 < (Real.log a - Real.log b) * (a - b) := by
        intro a b ha hb hab
        rcases lt_or_gt_of_ne hab with h | h
        · exact mul_pos_of_neg_of_neg (by linarith [Real.log_lt_log ha h]) (by linarith)
        · exact mul_pos (by linarith [Real.log_lt_log hb h]) (by linarith)
      have hnn : ∀ i ∈ Finset.univ, 0 ≤ (Real.log (x i) - Real.log (y i)) * (x - y) i := fun i _ => by
        by_cases h : x i = y i
        · simp [h]
        · exact (hterm _ _ (px i) (py i) h).le
      have h2 := (Finset.sum_eq_zero_iff_of_nonneg hnn).1 h1
      ext i
      by_contra h
      exact (hterm _ _ (px i) (py i) h).ne' (h2 i (Finset.mem_univ i))
    exact fun x y hx hy => huniq x y hx.1 hy.1 hx.2.1 hy.2.1 hx.2.2 hy.2.2

/-- The hypotheses are satisfiable: the reversible reaction `2 A ⇌ B` with unit rate constants is
complex balanced at `(1, 1)`. -/
example : ComplexBalanced (⟨![![2, 0], ![0, 1]], ![![0, 1], ![2, 0]]⟩ : Network (Fin 2) (Fin 2))
    (fun _ => 1) (fun _ => 1) := by
  intro z
  simp only [massAction, one_pow, Finset.prod_const_one, mul_one, Finset.sum_const, nsmul_eq_mul,
    Nat.cast_inj]
  by_cases h1 : z = ![2, 0]
  · subst h1; decide
  · by_cases h2 : z = ![0, 1]
    · subst h2; decide
    · have e1 : (Finset.univ.filter fun r : Fin 2 => (![![2, 0], ![0, 1]] : Fin 2 → Fin 2 → ℕ) r = z) = ∅ := by
        ext r; fin_cases r <;> simp [Ne.symm h1, Ne.symm h2]
      have e2 : (Finset.univ.filter fun r : Fin 2 => (![![0, 1], ![2, 0]] : Fin 2 → Fin 2 → ℕ) r = z) = ∅ := by
        ext r; fin_cases r <;> simp [Ne.symm h1, Ne.symm h2]
      rw [e1, e2]

end Discipline.Networks
