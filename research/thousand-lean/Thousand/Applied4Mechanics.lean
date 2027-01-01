import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Calculus
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.Tactic

/-! # Linear elasticity: Betti, Clapeyron, Castigliano, and the theorem of three moments -/

namespace Thousand.Mechanics

open RealInnerProductSpace MeasureTheory

/-! ### The general linear elastic body -/

/-- A linear elastic body (a truss, a beam, a continuum, …). `V` is the space of the displacement fields that the supports allow, `E` is the space
of strain fields, with the inner product that gives the work of a stress field on a strain field (for a continuum the integral of the
product over the body). The strain is linear in the displacement, and the stress is linear in the strain (Hooke's law), with a
symmetric stiffness that is not negative. -/
structure ElasticBody (V E : Type*) [AddCommGroup V] [Module ℝ V] [NormedAddCommGroup E] [InnerProductSpace ℝ E] where
  strain : V →ₗ[ℝ] E
  stiffness : E →ₗ[ℝ] E
  symm : ∀ x y, ⟪stiffness x, y⟫ = ⟪x, stiffness y⟫
  nonneg : ∀ x, 0 ≤ ⟪stiffness x, x⟫

variable {V E : Type*} [AddCommGroup V] [Module ℝ V] [NormedAddCommGroup E] [InnerProductSpace ℝ E] (B : ElasticBody V E)

/-- The displacement `u` is in equilibrium with the load `f` (`f v` is the work of the load on the displacement `v`): the principle of virtual work,
that is, for every admissible displacement `v` the work of the load is the work of the stress on the strain of `v`. -/
def ElasticBody.Equilibrium (u : V) (f : V →ₗ[ℝ] ℝ) : Prop := ∀ v, ⟪B.stiffness (B.strain u), B.strain v⟫ = f v

/-- The strain energy of the displacement `u`. -/
noncomputable def ElasticBody.energy (u : V) : ℝ := ⟪B.stiffness (B.strain u), B.strain u⟫ / 2

/-- Q794269, **Betti's theorem** (reciprocity): let the loads `f₁` and `f₂` cause the displacements `u₁` and `u₂` of a linear elastic body. The work of `f₁` on `u₂`
is the work of `f₂` on `u₁`. -/
theorem betti {u₁ u₂ : V} {f₁ f₂ : V →ₗ[ℝ] ℝ} (h₁ : B.Equilibrium u₁ f₁) (h₂ : B.Equilibrium u₂ f₂) : f₁ u₂ = f₂ u₁ := by
  rw [← h₁, ← h₂, B.symm, real_inner_comm]

/-- Q5125859, **Clapeyron's theorem**: the strain energy of a linear elastic body in equilibrium is half the work that the load would do, with its final
value, on the displacement. -/
theorem clapeyron {u : V} {f : V →ₗ[ℝ] ℝ} (h : B.Equilibrium u f) : B.energy u = f u / 2 := by rw [ElasticBody.energy, h]

section Castigliano

variable {ι : Type*} [Fintype ι]

/-- The load with the generalized forces `Q i`, if `d i` is the generalized displacement that belongs to the force number `i` (for a single force
at a point: the component in the direction of the force of the displacement of this point). -/
def load (d : ι → V →ₗ[ℝ] ℝ) (Q : ι → ℝ) : V →ₗ[ℝ] ℝ := ∑ i, Q i • d i

theorem load_apply (d : ι → V →ₗ[ℝ] ℝ) (Q : ι → ℝ) (v : V) : load d Q v = ∑ i, Q i * d i v := by
  simp [load, LinearMap.sum_apply]

open Classical in
/-- The influence coefficient: the generalized displacement number `j` under the unit force number `i`. -/
noncomputable def coeff (d : ι → V →ₗ[ℝ] ℝ) (u : (ι → ℝ) → V) (i j : ι) : ℝ := d j (u (Pi.single i 1))

variable {B} {d : ι → V →ₗ[ℝ] ℝ} {u : (ι → ℝ) → V}

theorem disp_eq (hu : ∀ Q, B.Equilibrium (u Q) (load d Q)) (Q : ι → ℝ) (j : ι) : d j (u Q) = ∑ i, Q i * coeff d u j i := by
  classical
  have h := betti B (hu (Pi.single j 1)) (hu Q)
  rw [load_apply, load_apply] at h
  simpa [Pi.single_apply, coeff] using h

theorem coeff_symm (hu : ∀ Q, B.Equilibrium (u Q) (load d Q)) (i j : ι) : coeff d u i j = coeff d u j i := by
  classical
  have h := disp_eq hu (Pi.single i 1) j
  simpa [Pi.single_apply, coeff] using h

/-- The derivative of the energy if the forces change with a parameter. -/
theorem hasDerivAt_energy (hu : ∀ Q, B.Equilibrium (u Q) (load d Q)) {Q : ι → ℝ → ℝ} {Q' : ι → ℝ} {t : ℝ}
    (hQ : ∀ j, HasDerivAt (Q j) (Q' j) t) :
    HasDerivAt (fun s => B.energy (u fun j => Q j s)) (∑ j, Q' j * d j (u fun j => Q j t)) t := by
  have e : (fun s => B.energy (u fun j => Q j s)) = fun s => (∑ j, Q j s * ∑ i, Q i s * coeff d u j i) / 2 := by
    funext s
    rw [clapeyron B (hu _), load_apply]
    simp_rw [disp_eq hu (fun j => Q j s)]
  rw [e]
  have h : HasDerivAt (fun s => (∑ j, Q j s * ∑ i, Q i s * coeff d u j i) / 2)
      ((∑ j, (Q' j * ∑ i, Q i t * coeff d u j i + Q j t * ∑ i, Q' i * coeff d u j i)) / 2) t :=
    (HasDerivAt.fun_sum fun j _ => (hQ j).mul (HasDerivAt.fun_sum fun i _ => (hQ i).mul_const _)).div_const 2
  convert h using 1
  simp_rw [disp_eq hu (fun j => Q j t)]
  have : ∑ j, Q j t * ∑ i, Q' i * coeff d u j i = ∑ j, Q' j * ∑ i, Q i t * coeff d u j i := by
    simp_rw [Finset.mul_sum]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    rw [coeff_symm hu j i]; ring
  rw [Finset.sum_add_distrib, this]; ring

open Classical in
theorem hasDerivAt_update (Q : ι → ℝ) (i j : ι) (t : ℝ) : HasDerivAt (fun s => Function.update Q i s j) (if j = i then 1 else 0) t := by
  by_cases h : j = i
  · subst h; simp only [Function.update_self, if_true]; exact hasDerivAt_id t
  · simp only [Function.update_of_ne h, if_neg h]; exact hasDerivAt_const _ _

open Classical in
/-- Q858978, **Castigliano's second theorem**: let `u Q` be the displacement of a linear elastic body under the generalized forces `Q`. The partial derivative
of the strain energy, as a function of the forces, with respect to the force `Q i` is the generalized displacement in the direction of this
force. -/
theorem castigliano_second (hu : ∀ Q, B.Equilibrium (u Q) (load d Q)) (Q : ι → ℝ) (i : ι) :
    HasDerivAt (fun s => B.energy (u (Function.update Q i s))) (d i (u Q)) (Q i) := by
  have h := hasDerivAt_energy hu (Q := fun j s => Function.update Q i s j) fun j => hasDerivAt_update Q i j (Q i)
  simpa using h

open Classical in
/-- Q858978, **Castigliano's first theorem**: let the generalized displacements `q` be caused by the forces `F q`. The partial derivative of the strain energy,
as a function of the displacements, with respect to the displacement `q i` is the force `F q i`. -/
theorem castigliano_first (hu : ∀ Q, B.Equilibrium (u Q) (load d Q)) {F : (ι → ℝ) → ι → ℝ} (hF : ∀ q j, d j (u (F q)) = q j)
    (q : ι → ℝ) (i : ι) : HasDerivAt (fun s => B.energy (u (F (Function.update q i s)))) (F q i) (q i) := by
  let A : Matrix ι ι ℝ := Matrix.of fun j i => coeff d u j i
  let K : Matrix ι ι ℝ := Matrix.of fun j i => F (Pi.single i 1) j
  have hA : ∀ Q j, (A.mulVec Q) j = d j (u Q) := fun Q j => by
    rw [disp_eq hu]; exact Finset.sum_congr rfl fun i _ => mul_comm _ _
  have hAF : ∀ q, A.mulVec (F q) = q := fun q => funext fun j => by rw [hA, hF]
  have hAK : A * K = 1 := by
    ext j i
    have := congrFun (hAF (Pi.single i 1)) j
    rw [Matrix.one_apply, Matrix.mul_apply]
    rw [Pi.single_apply] at this
    exact this
  have hKA := mul_eq_one_comm.1 hAK
  have hFK : ∀ q, F q = K.mulVec q := fun q => by
    nth_rw 2 [← hAF q]; rw [Matrix.mulVec_mulVec, hKA, Matrix.one_mulVec]
  have hsymm : K.transpose = K := by
    have h1 : A.transpose = A := by ext i j; exact coeff_symm hu j i
    have h2 : K.transpose * A = 1 := by rw [← h1, ← Matrix.transpose_mul, hAK, Matrix.transpose_one]
    calc K.transpose = K.transpose * (A * K) := by rw [hAK, mul_one]
      _ = K := by rw [← mul_assoc, h2, one_mul]
  have hd : ∀ j, HasDerivAt (fun s => F (Function.update q i s) j) (K j i) (q i) := by
    intro j
    have h : HasDerivAt (fun s => ∑ l, K j l * Function.update q i s l) (∑ l, K j l * if l = i then 1 else 0) (q i) :=
      HasDerivAt.fun_sum fun l _ => (hasDerivAt_update q i l (q i)).const_mul _
    simp only [mul_ite, mul_one, mul_zero, Finset.sum_ite_eq', Finset.mem_univ, if_true] at h
    refine h.congr_of_eventuallyEq (Filter.Eventually.of_forall fun s => ?_)
    simp only [hFK]; rfl
  have h := hasDerivAt_energy hu (Q := fun j s => F (Function.update q i s) j) hd
  simp only [Function.update_eq_self] at h
  convert h using 1
  simp only [hF]
  rw [hFK]
  have : ∀ j, K i j = K j i := fun j => congrFun (congrFun hsymm j) i
  exact Finset.sum_congr rfl fun j _ => congrArg (· * q j) (this j)

/-- The hypotheses can be satisfied: a spring with the stiffness `1`, pulled by one force; `u Q = Q`. -/
example : ∃ (B : ElasticBody ℝ ℝ) (d : Unit → ℝ →ₗ[ℝ] ℝ) (u : (Unit → ℝ) → ℝ) (F : (Unit → ℝ) → Unit → ℝ),
    (∀ Q, B.Equilibrium (u Q) (load d Q)) ∧ ∀ q j, d j (u (F q)) = q j :=
  ⟨⟨LinearMap.id, LinearMap.id, fun _ _ => rfl, fun x => by simpa using sq_nonneg x⟩, fun _ => LinearMap.id, fun Q => Q (), fun q => q,
    fun Q v => by simp [load, mul_comm], fun q j => rfl⟩

end Castigliano

/-! ### Betti and Clapeyron for a continuum with volume and surface forces -/

section Continuum

/-- Points, and the matrices of strains and stresses. -/
abbrev Pt := Fin 3 → ℝ

/-- The linearized strain of a displacement field: the symmetric part of its derivative. -/
noncomputable def strainOf (u : Pt → Pt) (x : Pt) (i j : Fin 3) : ℝ :=
  (fderiv ℝ u x (Pi.single j 1) i + fderiv ℝ u x (Pi.single i 1) j) / 2

/-- The stress for the elasticity tensor `C` (Hooke's law). -/
noncomputable def stressOf (C : Pt → Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℝ) (u : Pt → Pt) (x : Pt) (i j : Fin 3) : ℝ :=
  ∑ k, ∑ l, C x i j k l * strainOf u x k l

/-- The work of a volume force `b` and a surface force `τ` on a displacement field; `σ` is the surface measure of the body `Ω`. -/
noncomputable def work (Ω : Set Pt) (σ : Measure Pt) (b τ v : Pt → Pt) : ℝ :=
  (∫ x in Ω, ∑ i, b x i * v x i) + ∫ x, ∑ i, τ x i * v x i ∂σ

/-- The displacement field `u` of the body `Ω` is in equilibrium with the volume force `b` and the surface force `τ` (principle of virtual work for the
admissible displacement fields `𝒱`). -/
def InEquilibrium (Ω : Set Pt) (σ : Measure Pt) (C : Pt → Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℝ) (𝒱 : Set (Pt → Pt)) (u b τ : Pt → Pt) : Prop :=
  ∀ v ∈ 𝒱, ∫ x in Ω, ∑ i, ∑ j, stressOf C u x i j * strainOf v x i j = work Ω σ b τ v

theorem swap_sum {κ : Type*} [Fintype κ] (c : κ → κ → ℝ) (a b : κ → ℝ) (hc : ∀ p q, c p q = c q p) :
    ∑ p, ∑ q, c p q * a q * b p = ∑ p, ∑ q, c p q * b q * a p := by
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun p _ => Finset.sum_congr rfl fun q _ => by rw [hc q p]; ring

theorem swap_four (c : Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℝ) (a b : Fin 3 → Fin 3 → ℝ) (hc : ∀ i j k l, c i j k l = c k l i j) :
    ∑ i, ∑ j, (∑ k, ∑ l, c i j k l * a k l) * b i j = ∑ i, ∑ j, (∑ k, ∑ l, c i j k l * b k l) * a i j := by
  have h := swap_sum (fun p q : Fin 3 × Fin 3 => c p.1 p.2 q.1 q.2) (fun p => a p.1 p.2) (fun p => b p.1 p.2) fun p q => hc _ _ _ _
  simpa only [Fintype.sum_prod_type, Finset.sum_mul] using h

/-- **Betti's theorem** for a three-dimensional body, which may be inhomogeneous and anisotropic, with the symmetry `C i j k l = C k l i j` of the
elasticity tensor. -/
theorem betti_continuum {Ω : Set Pt} {σ : Measure Pt} {C : Pt → Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℝ} (hC : ∀ x i j k l, C x i j k l = C x k l i j)
    {𝒱 : Set (Pt → Pt)} {u₁ u₂ b₁ b₂ τ₁ τ₂ : Pt → Pt} (h₁ : InEquilibrium Ω σ C 𝒱 u₁ b₁ τ₁) (h₂ : InEquilibrium Ω σ C 𝒱 u₂ b₂ τ₂)
    (hu₁ : u₁ ∈ 𝒱) (hu₂ : u₂ ∈ 𝒱) : work Ω σ b₁ τ₁ u₂ = work Ω σ b₂ τ₂ u₁ := by
  refine (h₁ u₂ hu₂).symm.trans (Eq.trans (congrArg (fun f : Pt → ℝ => ∫ x in Ω, f x) (funext fun x => ?_)) (h₂ u₁ hu₁))
  exact swap_four (C x) (strainOf u₁ x) (strainOf u₂ x) (hC x)

/-- **Clapeyron's theorem** for a three-dimensional body: the strain energy is half the work of the volume and surface forces. -/
theorem clapeyron_continuum {Ω : Set Pt} {σ : Measure Pt} {C : Pt → Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℝ} {𝒱 : Set (Pt → Pt)} {u b τ : Pt → Pt}
    (h : InEquilibrium Ω σ C 𝒱 u b τ) (hu : u ∈ 𝒱) :
    ∫ x in Ω, (∑ i, ∑ j, stressOf C u x i j * strainOf u x i j) / 2 = work Ω σ b τ u / 2 := by
  rw [integral_div, h u hu]

end Continuum

/-! ### The theorem of three moments -/

/-- One span of a continuous beam with the length `l` and the constant bending stiffness `EI`. `y` is the deflection, `θ` its derivative, `M` the bending
moment, and `μ` the bending moment that the same load causes in a simply supported beam with the same span. The data satisfy
the equation of the beam, and `M` and `μ`, which belong to the same load, differ by a moment without load, that is, by an affine function. -/
structure Span (l EI : ℝ) (y θ M μ : ℝ → ℝ) : Prop where
  l_pos : 0 < l
  EI_pos : 0 < EI
  deriv_y : ∀ x ∈ Set.Icc 0 l, HasDerivWithinAt y (θ x) (Set.Icc 0 l) x
  beam : ∀ x ∈ Set.Icc 0 l, HasDerivWithinAt θ (M x / EI) (Set.Icc 0 l) x
  cont_μ : ContinuousOn μ (Set.Icc 0 l)
  μ_zero : μ 0 = 0
  μ_l : μ l = 0
  same_load : ∃ α β : ℝ, ∀ x ∈ Set.Icc 0 l, M x = μ x + (α + β * x)

/-- The slope at the end `l` of a span. -/
theorem Span.slope {l EI : ℝ} {y θ M μ : ℝ → ℝ} (h : Span l EI y θ M μ) :
    l * θ l - (y l - y 0) = ((∫ x in (0 : ℝ)..l, x * μ x) + M 0 * l ^ 2 / 6 + M l * l ^ 2 / 3) / EI := by
  have hl := h.l_pos; have hE := h.EI_pos
  obtain ⟨α, β, hM⟩ := h.same_load
  have h0 : M 0 = α := by rw [hM 0 ⟨le_rfl, hl.le⟩, h.μ_zero]; ring
  have h1 : M l = α + β * l := by rw [hM l ⟨hl.le, le_rfl⟩, h.μ_l]; ring
  have hcM : ContinuousOn M (Set.Icc 0 l) := (h.cont_μ.add (by fun_prop : ContinuousOn (fun x => α + β * x) _)).congr hM
  have hcy : ContinuousOn y (Set.Icc 0 l) := fun x hx => (h.deriv_y x hx).continuousWithinAt
  have hcθ : ContinuousOn θ (Set.Icc 0 l) := fun x hx => (h.beam x hx).continuousWithinAt
  have int : ∀ {f : ℝ → ℝ}, ContinuousOn f (Set.Icc 0 l) → IntervalIntegrable f volume 0 l := fun hf =>
    ContinuousOn.intervalIntegrable (by rwa [Set.uIcc_of_le hl.le])
  have ftc := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le hl.le (f := fun x => x * θ x - y x) (f' := fun x => x * (M x / EI))
    ((continuousOn_id.mul hcθ).sub hcy) (fun x hx => by
      have hn : Set.Icc 0 l ∈ nhds x := Icc_mem_nhds hx.1 hx.2
      have a := ((h.beam x ⟨hx.1.le, hx.2.le⟩).hasDerivAt hn)
      have b := ((h.deriv_y x ⟨hx.1.le, hx.2.le⟩).hasDerivAt hn)
      have c := (HasDerivAt.mul (hasDerivAt_id x) a).sub b
      refine c.congr_deriv ?_
      simp only [id]; ring) (int (continuousOn_id.mul (hcM.div_const EI)))
  have e : ∫ x in (0 : ℝ)..l, x * (M x / EI) = ((∫ x in (0 : ℝ)..l, x * μ x) + (α * (l ^ 2 / 2) + β * (l ^ 3 / 3))) / EI := by
    have e1 : ∫ x in (0 : ℝ)..l, (α * x + β * x ^ 2) = α * (l ^ 2 / 2) + β * (l ^ 3 / 3) := by
      have c1 : Continuous fun x : ℝ => α * x := by fun_prop
      have c2 : Continuous fun x : ℝ => β * x ^ 2 := by fun_prop
      rw [intervalIntegral.integral_add (c1.intervalIntegrable _ _) (c2.intervalIntegrable _ _), intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
        integral_id, integral_pow]
      norm_num
    have c3 : ContinuousOn (fun x => x * μ x) (Set.Icc 0 l) := continuousOn_id.mul h.cont_μ
    have c4 : ContinuousOn (fun x => α * x + β * x ^ 2) (Set.Icc 0 l) := by fun_prop
    rw [← e1, ← intervalIntegral.integral_add (int c3) (int c4), ← intervalIntegral.integral_div]
    refine intervalIntegral.integral_congr fun x hx => ?_
    rw [Set.uIcc_of_le hl.le] at hx
    simp only [hM x hx]; ring
  rw [e] at ftc
  rw [h0, h1]
  have : l * θ l - (y l - y 0) = l * θ l - y l - (0 * θ 0 - y 0) := by ring
  rw [this, ← ftc]; ring

/-- Q7782348, **Theorem of three moments** (Clapeyron): `A`, `B`, `C` are three consecutive supports of a continuous beam. The left span is described by the
distance `x` from `A`, the right span by the distance from `C`; the deflection and the slope are continuous at `B` (the slope changes its
sign with the direction of `x`), and the bending moments `M₁ l₁ = M₂ l₂` agree there. `a₁` and `a₂` are the areas of the moment diagrams of
the simply supported spans, and `x₁` and `x₂` are the distances of their centroids from `A` and `C`. The theorem includes different
stiffnesses and settlements of the supports. -/
theorem three_moments {l₁ l₂ EI₁ EI₂ : ℝ} {y₁ θ₁ M₁ μ₁ y₂ θ₂ M₂ μ₂ : ℝ → ℝ} (h₁ : Span l₁ EI₁ y₁ θ₁ M₁ μ₁) (h₂ : Span l₂ EI₂ y₂ θ₂ M₂ μ₂)
    (hy : y₁ l₁ = y₂ l₂) (hθ : θ₁ l₁ = -θ₂ l₂) (hM : M₁ l₁ = M₂ l₂) {a₁ a₂ x₁ x₂ : ℝ} (_ha₁ : a₁ = ∫ x in (0 : ℝ)..l₁, μ₁ x)
    (_ha₂ : a₂ = ∫ x in (0 : ℝ)..l₂, μ₂ x) (hx₁ : a₁ * x₁ = ∫ x in (0 : ℝ)..l₁, x * μ₁ x) (hx₂ : a₂ * x₂ = ∫ x in (0 : ℝ)..l₂, x * μ₂ x) :
    M₁ 0 * (l₁ / EI₁) + 2 * M₁ l₁ * (l₁ / EI₁ + l₂ / EI₂) + M₂ 0 * (l₂ / EI₂) =
      -(6 * a₁ * x₁ / (l₁ * EI₁)) - 6 * a₂ * x₂ / (l₂ * EI₂) + 6 * ((y₁ 0 - y₁ l₁) / l₁ + (y₂ 0 - y₂ l₂) / l₂) := by
  have s₁ := h₁.slope
  have s₂ := h₂.slope
  rw [← hx₁] at s₁
  rw [← hx₂, ← hM] at s₂
  have p₁ := h₁.l_pos.ne'; have p₂ := h₂.l_pos.ne'; have q₁ := h₁.EI_pos.ne'; have q₂ := h₂.EI_pos.ne'
  have e₁ : θ₁ l₁ = ((a₁ * x₁ + M₁ 0 * l₁ ^ 2 / 6 + M₁ l₁ * l₁ ^ 2 / 3) / EI₁ + (y₁ l₁ - y₁ 0)) / l₁ := by rw [eq_div_iff p₁]; linear_combination s₁
  have e₂ : θ₂ l₂ = ((a₂ * x₂ + M₂ 0 * l₂ ^ 2 / 6 + M₁ l₁ * l₂ ^ 2 / 3) / EI₂ + (y₂ l₂ - y₂ 0)) / l₂ := by rw [eq_div_iff p₂]; linear_combination s₂
  rw [e₁, e₂] at hθ
  have key : 6 * (((a₁ * x₁ + M₁ 0 * l₁ ^ 2 / 6 + M₁ l₁ * l₁ ^ 2 / 3) / EI₁ + (y₁ l₁ - y₁ 0)) / l₁ +
      ((a₂ * x₂ + M₂ 0 * l₂ ^ 2 / 6 + M₁ l₁ * l₂ ^ 2 / 3) / EI₂ + (y₂ l₂ - y₂ 0)) / l₂) = 0 := by rw [hθ]; ring
  have e3 : ∀ a b c d l E : ℝ, l ≠ 0 → E ≠ 0 → 6 * (((a + b * l ^ 2 / 6 + c * l ^ 2 / 3) / E + d) / l) =
      6 * a / (l * E) + b * (l / E) + 2 * c * (l / E) + 6 * (d / l) := by
    intro a b c d l E hl hE; field_simp; ring
  rw [mul_add, e3 _ _ _ _ _ _ p₁ q₁, e3 _ _ _ _ _ _ p₂ q₂] at key
  linear_combination key

end Thousand.Mechanics
