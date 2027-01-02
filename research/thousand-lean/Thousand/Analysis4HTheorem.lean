import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.MeasureTheory.Constructions.HaarToSphere
import Mathlib.MeasureTheory.Integral.Gamma
import Mathlib.Analysis.SpecialFunctions.Gaussian.FourierTransform

/-! # Boltzmann's H-theorem -/

open MeasureTheory Set Filter Topology Metric
open scoped InnerProductSpace

namespace Thousand.HTheorem

/-- Velocity space `ℝ³`. -/
abbrev Vel := EuclideanSpace ℝ (Fin 3)

/-- The directions `ω` of the momentum transfer in a collision: unit vectors. -/
noncomputable abbrev Dir := sphere (0 : Vel) 1

/-- The elastic collision of two particles of equal mass: the velocities `(v, w)` become
`v' = v - ⟪v - w, ω⟫ ω`, `w' = w + ⟪v - w, ω⟫ ω`. -/
noncomputable def collide (ω : Dir) (z : Vel × Vel) : Vel × Vel :=
  (z.1 - ⟪z.1 - z.2, ω⟫_ℝ • (ω : Vel), z.2 + ⟪z.1 - z.2, ω⟫_ℝ • (ω : Vel))

lemma inner_dir (ω : Dir) : ⟪(ω : Vel), (ω : Vel)⟫_ℝ = 1 := by
  rw [real_inner_self_eq_norm_sq, mem_sphere_zero_iff_norm.1 ω.2, one_pow]

lemma rel_collide (ω : Dir) (z : Vel × Vel) :
    (collide ω z).1 - (collide ω z).2 = (z.1 - z.2) - (2 * ⟪z.1 - z.2, ω⟫_ℝ) • (ω : Vel) := by
  simp only [collide]; module

lemma inner_collide (ω : Dir) (z : Vel × Vel) : ⟪(collide ω z).1 - (collide ω z).2, ω⟫_ℝ = -⟪z.1 - z.2, ω⟫_ℝ := by
  rw [rel_collide, inner_sub_left, real_inner_smul_left, inner_dir]; ring

/-- A collision with the same direction reverses the collision. -/
lemma collide_collide (ω : Dir) (z : Vel × Vel) : collide ω (collide ω z) = z := by
  have h := inner_collide ω z
  refine Prod.ext ?_ ?_
  · change (collide ω z).1 - ⟪(collide ω z).1 - (collide ω z).2, ω⟫_ℝ • (ω : Vel) = z.1
    rw [h]; simp only [collide]; module
  · change (collide ω z).2 + ⟪(collide ω z).1 - (collide ω z).2, ω⟫_ℝ • (ω : Vel) = z.2
    rw [h]; simp only [collide]; module

/-- Conservation of momentum. -/
lemma collide_momentum (ω : Dir) (z : Vel × Vel) : (collide ω z).1 + (collide ω z).2 = z.1 + z.2 := by
  simp only [collide]; abel

/-- Conservation of energy. -/
lemma collide_energy (ω : Dir) (z : Vel × Vel) : ‖(collide ω z).1‖ ^ 2 + ‖(collide ω z).2‖ ^ 2 = ‖z.1‖ ^ 2 + ‖z.2‖ ^ 2 := by
  simp only [collide]
  rw [norm_sub_sq_real, norm_add_sq_real, real_inner_smul_right, real_inner_smul_right, norm_smul, mem_sphere_zero_iff_norm.1 ω.2, mul_one,
    Real.norm_eq_abs, sq_abs, inner_sub_left]
  ring

/-- The relative speed is conserved. -/
lemma norm_rel_collide (ω : Dir) (z : Vel × Vel) : ‖(collide ω z).1 - (collide ω z).2‖ = ‖z.1 - z.2‖ := by
  rw [← sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _), rel_collide, norm_sub_sq_real, real_inner_smul_right, norm_smul, mem_sphere_zero_iff_norm.1 ω.2,
    mul_one, Real.norm_eq_abs, sq_abs]
  ring

lemma collide_swap (ω : Dir) (z : Vel × Vel) : collide ω z.swap = (collide ω z).swap := by
  have h : ⟪z.2 - z.1, (ω : Vel)⟫_ℝ = -⟪z.1 - z.2, (ω : Vel)⟫_ℝ := by rw [← inner_neg_left, neg_sub]
  refine Prod.ext ?_ ?_ <;> simp only [collide, Prod.fst_swap, Prod.snd_swap, h] <;> module

/-- Collisions preserve the volume of the space of pairs of velocities. -/
lemma measurePreserving_collide (ω : Dir) : MeasurePreserving (collide ω) (volume : Measure (Vel × Vel)) volume := by
  let L : Vel × Vel →ₗ[ℝ] Vel × Vel :=
    { toFun := collide ω
      map_add' := fun a b => by
        refine Prod.ext ?_ ?_ <;> simp only [collide, Prod.fst_add, Prod.snd_add, add_sub_add_comm, inner_add_left] <;> module
      map_smul' := fun c a => by
        refine Prod.ext ?_ ?_ <;>
          simp only [collide, Prod.smul_fst, Prod.smul_snd, ← smul_sub, real_inner_smul_left, RingHom.id_apply] <;> module }
  have hL : L ∘ₗ L = LinearMap.id := LinearMap.ext fun z => collide_collide ω z
  have hdet : LinearMap.det L * LinearMap.det L = 1 := by rw [← LinearMap.det_comp, hL, LinearMap.det_id]
  have h0 : LinearMap.det L ≠ 0 := fun h => by rw [h] at hdet; simp at hdet
  have habs : |(LinearMap.det L)⁻¹| = 1 := by
    rcases mul_self_eq_one_iff.1 hdet with h | h <;> rw [h] <;> norm_num
  haveI : (volume : Measure (Vel × Vel)).IsAddHaarMeasure := by rw [Measure.volume_eq_prod]; infer_instance
  refine ⟨(LinearMap.continuous_of_finiteDimensional L).measurable, ?_⟩
  have := Measure.map_linearMap_addHaar_eq_smul_addHaar (volume : Measure (Vel × Vel)) h0
  rw [habs, ENNReal.ofReal_one, one_smul] at this
  exact this

/-- The measure `dω dv dw`, for the surface measure on the unit sphere. -/
noncomputable def collisionMeasure : Measure (Dir × (Vel × Vel)) := (volume : Measure Vel).toSphere.prod volume

lemma measurable_collide : Measurable fun y : Dir × (Vel × Vel) => collide y.1 y.2 := by
  refine Continuous.measurable ?_
  unfold collide
  fun_prop

lemma measurePreserving_collision :
    MeasurePreserving (fun y : Dir × (Vel × Vel) => (y.1, collide y.1 y.2)) collisionMeasure collisionMeasure :=
  (MeasurePreserving.id _).skew_product measurable_collide (.of_forall fun ω => (measurePreserving_collide ω).map_eq)

lemma measurePreserving_exchange :
    MeasurePreserving (fun y : Dir × (Vel × Vel) => (y.1, y.2.swap)) collisionMeasure collisionMeasure :=
  (MeasurePreserving.id _).prod Measure.measurePreserving_swap

/-- The net gain `b (f(v') f(w') - f(v) f(w))` of the collisions `(v, w) → (v', w')`, with the collision kernel `b(|v - w|, |⟪v - w, ω⟫|)`. -/
noncomputable def gain (b : ℝ → ℝ → ℝ) (f : Vel → ℝ) (y : Dir × (Vel × Vel)) : ℝ :=
  b ‖y.2.1 - y.2.2‖ |⟪y.2.1 - y.2.2, (y.1 : Vel)⟫_ℝ| * (f (collide y.1 y.2).1 * f (collide y.1 y.2).2 - f y.2.1 * f y.2.2)

/-- Boltzmann's collision operator `Q(f)(v) = ∫∫ b (f(v') f(w') - f(v) f(w)) dω dw`. -/
noncomputable def collisionOperator (b : ℝ → ℝ → ℝ) (f : Vel → ℝ) (v : Vel) : ℝ :=
  ∫ y : Dir × Vel, gain b f (y.1, (v, y.2)) ∂((volume : Measure Vel).toSphere.prod volume)

lemma gain_collision (b : ℝ → ℝ → ℝ) (f : Vel → ℝ) (y : Dir × (Vel × Vel)) : gain b f (y.1, collide y.1 y.2) = -gain b f y := by
  simp only [gain, collide_collide, norm_rel_collide, inner_collide, abs_neg]; ring

lemma gain_exchange (b : ℝ → ℝ → ℝ) (f : Vel → ℝ) (y : Dir × (Vel × Vel)) : gain b f (y.1, y.2.swap) = gain b f y := by
  have h : ⟪y.2.2 - y.2.1, (y.1 : Vel)⟫_ℝ = -⟪y.2.1 - y.2.2, (y.1 : Vel)⟫_ℝ := by rw [← inner_neg_left, neg_sub]
  simp only [gain, collide_swap, Prod.fst_swap, Prod.snd_swap, h, abs_neg, norm_sub_rev y.2.2]; ring

/-- The weak form of the collision operator: `∫ Q(f) φ dv` over `dω dv dw`. -/
lemma integral_collisionOperator (b : ℝ → ℝ → ℝ) (f φ : Vel → ℝ) (h : Integrable (fun y => gain b f y * φ y.2.1) collisionMeasure) :
    Integrable (fun v => collisionOperator b f v * φ v) ∧
    ∫ v, collisionOperator b f v * φ v = ∫ y, gain b f y * φ y.2.1 ∂collisionMeasure := by
  let σ : Measure Dir := (volume : Measure Vel).toSphere
  have he : MeasurePreserving (fun y : Vel × (Dir × Vel) => (y.2.1, (y.1, y.2.2))) ((volume : Measure Vel).prod (σ.prod volume)) collisionMeasure := by
    have h1 : MeasurePreserving (MeasurableEquiv.prodAssoc.symm : Vel × (Dir × Vel) ≃ᵐ _) ((volume : Measure Vel).prod (σ.prod volume))
        (((volume : Measure Vel).prod σ).prod volume) := (measurePreserving_prodAssoc _ _ _).symm
    have h2 : MeasurePreserving (Prod.map Prod.swap id : (Vel × Dir) × Vel → _) (((volume : Measure Vel).prod σ).prod volume)
      ((σ.prod (volume : Measure Vel)).prod (volume : Measure Vel)) := Measure.measurePreserving_swap.prod (MeasurePreserving.id _)
    exact (measurePreserving_prodAssoc σ (volume : Measure Vel) (volume : Measure Vel)).comp (h2.comp h1)
  have hemb : MeasurableEmbedding (fun y : Vel × (Dir × Vel) => (y.2.1, (y.1, y.2.2))) := by
    let E : Vel × (Dir × Vel) ≃ᵐ Dir × (Vel × Vel) :=
      { toFun := fun y => (y.2.1, (y.1, y.2.2)), invFun := fun y => (y.2.1, (y.1, y.2.2)), left_inv := fun _ => rfl, right_inv := fun _ => rfl
        measurable_toFun := (measurable_fst.comp measurable_snd).prodMk (measurable_fst.prodMk (measurable_snd.comp measurable_snd))
        measurable_invFun := (measurable_fst.comp measurable_snd).prodMk (measurable_fst.prodMk (measurable_snd.comp measurable_snd)) }
    exact E.measurableEmbedding
  have h1 : Integrable (fun y : Vel × (Dir × Vel) => gain b f (y.2.1, (y.1, y.2.2)) * φ y.1) ((volume : Measure Vel).prod (σ.prod volume)) :=
    (he.integrable_comp_emb hemb).2 h
  have h2 : ∀ v, collisionOperator b f v * φ v = ∫ y : Dir × Vel, gain b f (y.1, (v, y.2)) * φ v ∂(σ.prod volume) := fun v => by
    rw [collisionOperator, integral_mul_const]
  simp only [h2]
  refine ⟨h1.integral_prod_left, ?_⟩
  rw [← he.integral_comp hemb, integral_prod _ h1]

/-- Symmetrization of the weak form. -/
lemma symmetrize (b : ℝ → ℝ → ℝ) (f φ : Vel → ℝ) (h : Integrable (fun y => gain b f y * φ y.2.1) collisionMeasure) :
    Integrable (fun y => gain b f y * (φ y.2.1 + φ y.2.2 - φ (collide y.1 y.2).1 - φ (collide y.1 y.2).2)) collisionMeasure ∧
    ∫ y, gain b f y * φ y.2.1 ∂collisionMeasure =
      1 / 4 * ∫ y, gain b f y * (φ y.2.1 + φ y.2.2 - φ (collide y.1 y.2).1 - φ (collide y.1 y.2).2) ∂collisionMeasure := by
  have e1 : MeasurableEmbedding fun y : Dir × (Vel × Vel) => (y.1, y.2.swap) :=
    ((MeasurableEquiv.refl _).prodCongr MeasurableEquiv.prodComm).measurableEmbedding
  have e2 : MeasurableEmbedding fun y : Dir × (Vel × Vel) => (y.1, collide y.1 y.2) := by
    let E : Dir × (Vel × Vel) ≃ᵐ Dir × (Vel × Vel) :=
      { toFun := fun y => (y.1, collide y.1 y.2), invFun := fun y => (y.1, collide y.1 y.2)
        left_inv := fun y => by simp [collide_collide], right_inv := fun y => by simp [collide_collide]
        measurable_toFun := measurable_fst.prodMk measurable_collide
        measurable_invFun := measurable_fst.prodMk measurable_collide }
    exact E.measurableEmbedding
  have i2 : Integrable (fun y => gain b f y * φ y.2.2) collisionMeasure :=
    ((measurePreserving_exchange.integrable_comp_emb e1).2 h).congr (.of_forall fun y => by
      simp only [Function.comp_apply, gain_exchange]; rfl)
  have a2 : ∫ y, gain b f y * φ y.2.2 ∂collisionMeasure = ∫ y, gain b f y * φ y.2.1 ∂collisionMeasure := by
    rw [← measurePreserving_exchange.integral_comp e1]
    exact integral_congr_ae (.of_forall fun y => by simp only [gain_exchange]; rfl)
  have i3 : Integrable (fun y => gain b f y * φ (collide y.1 y.2).1) collisionMeasure :=
    ((measurePreserving_collision.integrable_comp_emb e2).2 h).neg.congr (.of_forall fun y => by
      simp only [Pi.neg_apply, Function.comp_apply, gain_collision]; ring)
  have a3 : ∫ y, gain b f y * φ (collide y.1 y.2).1 ∂collisionMeasure = -∫ y, gain b f y * φ y.2.1 ∂collisionMeasure := by
    rw [← measurePreserving_collision.integral_comp e2, ← integral_neg]
    exact integral_congr_ae (.of_forall fun y => by simp only [gain_collision, collide_collide]; ring)
  have i4 : Integrable (fun y => gain b f y * φ (collide y.1 y.2).2) collisionMeasure :=
    ((measurePreserving_collision.integrable_comp_emb e2).2 i2).neg.congr (.of_forall fun y => by
      simp only [Pi.neg_apply, Function.comp_apply, gain_collision]; ring)
  have a4 : ∫ y, gain b f y * φ (collide y.1 y.2).2 ∂collisionMeasure = -∫ y, gain b f y * φ y.2.1 ∂collisionMeasure := by
    rw [← a2, ← measurePreserving_collision.integral_comp e2, ← integral_neg]
    exact integral_congr_ae (.of_forall fun y => by simp only [gain_collision, collide_collide]; ring)
  have h1 : (fun y => gain b f y * (φ y.2.1 + φ y.2.2 - φ (collide y.1 y.2).1 - φ (collide y.1 y.2).2)) =
      fun y => gain b f y * φ y.2.1 + gain b f y * φ y.2.2 - gain b f y * φ (collide y.1 y.2).1 - gain b f y * φ (collide y.1 y.2).2 := by
    funext y; ring
  rw [h1]
  have s1 : Integrable (fun y => gain b f y * φ y.2.1 + gain b f y * φ y.2.2) collisionMeasure := h.add i2
  have s2 : Integrable (fun y => gain b f y * φ y.2.1 + gain b f y * φ y.2.2 - gain b f y * φ (collide y.1 y.2).1) collisionMeasure := s1.sub i3
  refine ⟨s2.sub i4, ?_⟩
  rw [integral_sub s2 i4, integral_sub s1 i3, integral_add h i2, a2, a3, a4]; ring

/-- Boltzmann's `H`-functional `H(f) = ∫ f log f dv`, the negative of the entropy. -/
noncomputable def H (f : Vel → ℝ) : ℝ := ∫ v, f v * Real.log (f v)

/-- The entropy production
`D(f) = 1/4 ∫ b (f(v') f(w') - f(v) f(w)) (log (f(v') f(w')) - log (f(v) f(w))) dω dv dw`. -/
noncomputable def dissipation (b : ℝ → ℝ → ℝ) (f : Vel → ℝ) : ℝ :=
  1 / 4 * ∫ y, gain b f y * (Real.log (f (collide y.1 y.2).1 * f (collide y.1 y.2).2) - Real.log (f y.2.1 * f y.2.2)) ∂collisionMeasure

/-- A positive solution `f(t, v)` for `t ∈ J` of the spatially homogeneous Boltzmann equation `∂f/∂t = Q(f)` with the collision kernel `b`, regular enough for the
integrals in the theorem to exist and for differentiation under the integral sign in `H`. -/
structure IsRegularSolution (b : ℝ → ℝ → ℝ) (J : Set ℝ) (f : ℝ → Vel → ℝ) : Prop where
  pos : ∀ t ∈ J, ∀ v, 0 < f t v
  equation : ∀ t ∈ J, ∀ v, HasDerivAt (fun t => f t v) (collisionOperator b (f t) v) t
  measurable : ∀ t ∈ J, Measurable (f t)
  integrable_H : ∀ t ∈ J, Integrable fun v => f t v * Real.log (f t v)
  integrable_gain : ∀ t ∈ J, Integrable (gain b (f t)) collisionMeasure
  integrable_gain_log : ∀ t ∈ J, Integrable (fun y => gain b (f t) y * Real.log (f t y.2.1)) collisionMeasure
  dominated : ∀ t ∈ J, ∃ g : Vel → ℝ, Integrable g ∧ ∃ U ∈ 𝓝 t, U ⊆ J ∧ ∀ s ∈ U, ∀ v,
    |collisionOperator b (f s) v * (Real.log (f s v) + 1)| ≤ g v

lemma dissipation_integrand_nonneg {b : ℝ → ℝ → ℝ} (hb : ∀ r s, 0 ≤ b r s) {f : Vel → ℝ} (hf : ∀ v, 0 < f v) (y : Dir × (Vel × Vel)) :
    0 ≤ gain b f y * (Real.log (f (collide y.1 y.2).1 * f (collide y.1 y.2).2) - Real.log (f y.2.1 * f y.2.2)) := by
  have h1 := mul_pos (hf (collide y.1 y.2).1) (hf (collide y.1 y.2).2)
  have h2 := mul_pos (hf y.2.1) (hf y.2.2)
  rw [gain, mul_assoc]
  refine mul_nonneg (hb _ _) ?_
  rcases le_total (f (collide y.1 y.2).1 * f (collide y.1 y.2).2) (f y.2.1 * f y.2.2) with h | h
  · exact mul_nonneg_of_nonpos_of_nonpos (sub_nonpos.2 h) (sub_nonpos.2 (Real.log_le_log h1 h))
  · exact mul_nonneg (sub_nonneg.2 h) (sub_nonneg.2 (Real.log_le_log h2 h))

/-- Q899853, **H-theorem** (Boltzmann): let `f(t, v) > 0` be a regular solution of the spatially homogeneous Boltzmann equation on an open time interval `J`, with a nonnegative
collision kernel `b`. Then the functional `H(t) = ∫ f log f dv` has the derivative `-D(f)`, where the entropy production
`D(f) = 1/4 ∫ b (f' f'_* - f f_*) log (f' f'_* / (f f_*))` is nonnegative; so `H` does not increase with time (the entropy `-H` does not decrease). If the kernel is
positive, then `dH/dt = 0` at a time `t` only if `f(v') f(w') = f(v) f(w)` for almost all collisions (detailed balance, the condition that characterizes the
Maxwell distributions). -/
theorem h_theorem {b : ℝ → ℝ → ℝ} (hb : ∀ r s, 0 ≤ b r s) {J : Set ℝ} (hJ : IsOpen J) (hJc : J.OrdConnected) {f : ℝ → Vel → ℝ}
    (hf : IsRegularSolution b J f) :
    (∀ t ∈ J, HasDerivAt (fun t => H (f t)) (-dissipation b (f t)) t ∧ 0 ≤ dissipation b (f t)) ∧
    AntitoneOn (fun t => H (f t)) J ∧
    ((∀ r s, 0 < r → 0 < s → 0 < b r s) → ∀ t ∈ J, deriv (fun t => H (f t)) t = 0 →
      ∀ᵐ y ∂collisionMeasure, ⟪y.2.1 - y.2.2, (y.1 : Vel)⟫_ℝ ≠ 0 →
        f t (collide y.1 y.2).1 * f t (collide y.1 y.2).2 = f t y.2.1 * f t y.2.2) := by
  have hlog : ∀ t ∈ J, ∀ y : Dir × (Vel × Vel), gain b (f t) y * (Real.log (f t y.2.1) + Real.log (f t y.2.2) - Real.log (f t (collide y.1 y.2).1) -
      Real.log (f t (collide y.1 y.2).2)) =
      -(gain b (f t) y * (Real.log (f t (collide y.1 y.2).1 * f t (collide y.1 y.2).2) - Real.log (f t y.2.1 * f t y.2.2))) := fun t ht y => by
    rw [Real.log_mul (hf.pos t ht _).ne' (hf.pos t ht _).ne', Real.log_mul (hf.pos t ht _).ne' (hf.pos t ht _).ne']; ring
  have hnn : ∀ t ∈ J, 0 ≤ dissipation b (f t) := fun t ht =>
    mul_nonneg (by norm_num) (integral_nonneg fun y => dissipation_integrand_nonneg hb (hf.pos t ht) y)
  have hder : ∀ t ∈ J, HasDerivAt (fun t => H (f t)) (-dissipation b (f t)) t := fun t ht => by
    obtain ⟨g, hg, U, hU, hUJ, hbd⟩ := hf.dominated t ht
    have hone : Integrable (fun y => gain b (f t) y * (fun _ : Vel => (1 : ℝ)) y.2.1) collisionMeasure := by
      simpa using hf.integrable_gain t ht
    obtain ⟨q1, q2⟩ := integral_collisionOperator b (f t) (fun v => Real.log (f t v)) (hf.integrable_gain_log t ht)
    obtain ⟨p1, p2⟩ := integral_collisionOperator b (f t) (fun _ => 1) hone
    have h1 := (hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := volume) (bound := g) (F := fun t v => f t v * Real.log (f t v))
      (F' := fun t v => collisionOperator b (f t) v * (Real.log (f t v) + 1)) hU
      (by filter_upwards [hJ.mem_nhds ht] with s hs using (hf.integrable_H s hs).aestronglyMeasurable) (hf.integrable_H t ht)
      ((q1.add p1).aestronglyMeasurable.congr (.of_forall fun v => by simp only [Pi.add_apply]; ring))
      (.of_forall fun v s hs => hbd s hs v) hg (.of_forall fun v s hs => by
        have h2 := hf.equation s (hUJ hs) v
        refine (h2.mul (h2.log (hf.pos s (hUJ hs) v).ne')).congr_deriv ?_
        have := (hf.pos s (hUJ hs) v).ne'
        field_simp)).2
    refine h1.congr_deriv ?_
    have h3 : ∫ v, collisionOperator b (f t) v * (Real.log (f t v) + 1) =
        (∫ v, collisionOperator b (f t) v * Real.log (f t v)) + ∫ v, collisionOperator b (f t) v * 1 := by
      rw [← integral_add q1 p1]; exact integral_congr_ae (.of_forall fun v => by ring)
    rw [h3, q2, p2, (symmetrize b (f t) (fun v => Real.log (f t v)) (hf.integrable_gain_log t ht)).2, (symmetrize b (f t) (fun _ => 1) hone).2, dissipation]
    simp only [hlog t ht, integral_neg]
    simp
  refine ⟨fun t ht => ⟨hder t ht, hnn t ht⟩, ?_, fun hb0 t ht h0 => ?_⟩
  · refine antitoneOn_of_deriv_nonpos hJc.convex (fun t ht => (hder t ht).continuousAt.continuousWithinAt)
      (fun t ht => (hder t (interior_subset ht)).differentiableAt.differentiableWithinAt) fun t ht => ?_
    rw [(hder t (interior_subset ht)).deriv]
    exact neg_nonpos.2 (hnn t (interior_subset ht))
  · rw [(hder t ht).deriv, neg_eq_zero, dissipation, mul_eq_zero] at h0
    have h1 := h0.resolve_left (by norm_num)
    have hi := (symmetrize b (f t) (fun v => Real.log (f t v)) (hf.integrable_gain_log t ht)).1
    simp only [hlog t ht] at hi
    rw [integral_eq_zero_iff_of_nonneg (fun y => dissipation_integrand_nonneg hb (hf.pos t ht) y) (by simpa using hi.neg)] at h1
    filter_upwards [h1] with y hy hne
    have h2 := mul_pos (hf.pos t ht (collide y.1 y.2).1) (hf.pos t ht (collide y.1 y.2).2)
    have h3 := mul_pos (hf.pos t ht y.2.1) (hf.pos t ht y.2.2)
    have hr : 0 < ‖y.2.1 - y.2.2‖ := norm_pos_iff.2 fun h => hne (by rw [h, inner_zero_left])
    rw [Pi.zero_apply, mul_eq_zero, gain, mul_eq_zero] at hy
    rcases hy with (hy | hy) | hy
    · exact absurd hy (hb0 _ _ hr (abs_pos.2 hne)).ne'
    · exact sub_eq_zero.1 hy
    · exact Real.log_injOn_pos h2 h3 (sub_eq_zero.1 hy)

/-- The assumptions are satisfied: the Maxwell distributions `exp(-a |v|²)` are stationary regular solutions. -/
theorem maxwellian (b : ℝ → ℝ → ℝ) {a : ℝ} (ha : 0 < a) (J : Set ℝ) (hJ : IsOpen J) :
    IsRegularSolution b J fun _ v => Real.exp (-a * ‖v‖ ^ 2) := by
  have h0 : gain b (fun v => Real.exp (-a * ‖v‖ ^ 2)) = 0 := by
    funext y
    rw [gain, ← Real.exp_add, ← Real.exp_add, ← mul_add, ← mul_add, collide_energy, sub_self, mul_zero]; rfl
  have h1 : ∀ v, collisionOperator b (fun v => Real.exp (-a * ‖v‖ ^ 2)) v = 0 := fun v => by rw [collisionOperator, h0]; simp
  refine ⟨fun _ _ _ => Real.exp_pos _, fun t _ v => ?_, fun _ _ => by fun_prop, fun _ _ => ?_, fun _ _ => by rw [h0]; exact integrable_zero _ _ _,
    fun _ _ => by rw [h0]; simp, fun t ht => ⟨0, integrable_zero _ _ _, J, hJ.mem_nhds ht, subset_rfl, fun s _ v => by rw [h1]; simp⟩⟩
  · rw [h1]; exact hasDerivAt_const _ _
  · -- `|v|² exp(-a |v|²)` is dominated by a Gaussian of half the rate
    have hG : Integrable fun v : Vel => Real.exp (-(a / 2) * ‖v‖ ^ 2) := by
      have := GaussianFourier.integrable_cexp_neg_mul_sq_norm_add (V := Vel) (b := (a / 2 : ℝ)) (by simpa using half_pos ha) 0 0
      refine this.norm.congr (.of_forall fun v => ?_)
      simp only [Complex.norm_exp]
      congr 1
      simp [← Complex.ofReal_pow]
    refine (hG.const_mul 2).mono' (by fun_prop) (.of_forall fun v => ?_)
    rw [Real.log_exp, Real.norm_eq_abs, abs_mul, abs_of_pos (Real.exp_pos _), neg_mul, abs_neg, abs_of_nonneg (by positivity)]
    have h2 : a * ‖v‖ ^ 2 / 2 ≤ Real.exp (a / 2 * ‖v‖ ^ 2) := by linarith [Real.add_one_le_exp (a / 2 * ‖v‖ ^ 2)]
    have h3 : Real.exp (-(a * ‖v‖ ^ 2)) = Real.exp (-(a / 2) * ‖v‖ ^ 2) * Real.exp (-(a / 2) * ‖v‖ ^ 2) := by rw [← Real.exp_add]; congr 1; ring
    have h4 : Real.exp (-(a / 2) * ‖v‖ ^ 2) * Real.exp (a / 2 * ‖v‖ ^ 2) = 1 := by rw [← Real.exp_add]; simp
    have h5 := Real.exp_pos (-(a / 2) * ‖v‖ ^ 2)
    rw [h3]
    nlinarith [mul_le_mul_of_nonneg_left h2 h5.le]

end Thousand.HTheorem
