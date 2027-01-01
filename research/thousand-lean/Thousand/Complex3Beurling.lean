import Thousand.Complex3Poisson
import Mathlib.MeasureTheory.Function.L2Space

/-!
# Beurling's theorem on the invariant subspaces of the Hardy space

The Hardy space `H²` is the closed subspace of `L²` of the circle of the functions whose Fourier coefficients of negative
index vanish. A nonzero closed subspace of `H²` that is invariant under the multiplication by `e^{ix}` is `θ H²` for an inner
function `θ`.
-/

set_option autoImplicit false

open MeasureTheory Set Filter Topology
open AddCircle (haarAddCircle)
open scoped ENNReal Real InnerProductSpace

namespace Thousand.Beurling

open Thousand.PoissonCircle

/-- The space `L²` of the circle `ℝ / 2πℤ` (with the normalised invariant measure). -/
noncomputable abbrev L2 := Lp ℂ 2 (haarAddCircle : Measure Tor)

theorem coeff_eq (f : L2) (n : ℤ) : AddCircle.fourierCoeff f n = ⟪AddCircle.fourierLp 2 n, f⟫_ℂ := by
  rw [← AddCircle.fourierBasis_repr, HilbertBasis.repr_apply_apply, AddCircle.coe_fourierBasis]

/-- The Hardy space `H²`: the functions in `L²` whose Fourier coefficients of negative index vanish. -/
noncomputable def H2 : Submodule ℂ L2 where
  carrier := {f | ∀ n : ℤ, n < 0 → AddCircle.fourierCoeff f n = 0}
  zero_mem' n _ := by rw [coeff_eq, inner_zero_right]
  add_mem' {f g} hf hg n hn := by rw [coeff_eq, inner_add_right, ← coeff_eq, ← coeff_eq, hf n hn, hg n hn, add_zero]
  smul_mem' c f hf n hn := by rw [coeff_eq, inner_smul_right, ← coeff_eq, hf n hn, mul_zero]

theorem mem_H2 {f : L2} : f ∈ H2 ↔ ∀ n : ℤ, n < 0 → AddCircle.fourierCoeff f n = 0 := Iff.rfl

/-! ### Multiplication by a function of modulus one -/

theorem memLp_mul {u : Tor → ℂ} (hm : AEStronglyMeasurable u haarAddCircle) (hu : ∀ᵐ x ∂(haarAddCircle : Measure Tor), ‖u x‖ = 1)
    (f : L2) : MemLp (fun x => u x * f x) 2 haarAddCircle :=
  (Lp.memLp f).of_le (hm.mul (Lp.aestronglyMeasurable f)) (by
    filter_upwards [hu] with x hx
    rw [norm_mul, hx, one_mul])

/-- The multiplication by a function of modulus one, an isometry of `L²`. -/
noncomputable def mulU (u : Tor → ℂ) (hm : AEStronglyMeasurable u haarAddCircle)
    (hu : ∀ᵐ x ∂(haarAddCircle : Measure Tor), ‖u x‖ = 1) : L2 →ₗᵢ[ℂ] L2 where
  toFun f := (memLp_mul hm hu f).toLp
  map_add' f g := by
    rw [← MemLp.toLp_add]
    refine MemLp.toLp_congr _ _ ?_
    filter_upwards [Lp.coeFn_add f g] with x hx
    rw [hx, Pi.add_apply, Pi.add_apply, mul_add]
  map_smul' c f := by
    rw [RingHom.id_apply, ← MemLp.toLp_const_smul]
    refine MemLp.toLp_congr _ _ ?_
    filter_upwards [Lp.coeFn_smul c f] with x hx
    rw [hx, Pi.smul_apply, Pi.smul_apply, smul_eq_mul, smul_eq_mul]; ring
  norm_map' f := by
    change ‖(memLp_mul hm hu f).toLp‖ = ‖f‖
    rw [Lp.norm_toLp, Lp.norm_def]
    congr 1
    refine eLpNorm_congr_norm_ae (hm.mul (Lp.aestronglyMeasurable f)) (Lp.aestronglyMeasurable f) ?_
    filter_upwards [hu] with x hx
    rw [norm_mul, hx, one_mul]

theorem mulU_ae {u : Tor → ℂ} (hm : AEStronglyMeasurable u haarAddCircle)
    (hu : ∀ᵐ x ∂(haarAddCircle : Measure Tor), ‖u x‖ = 1) (f : L2) : mulU u hm hu f =ᵐ[haarAddCircle] fun x => u x * f x :=
  MemLp.coeFn_toLp (memLp_mul hm hu f)

theorem norm_fourier_apply (n : ℤ) (x : Tor) : ‖AddCircle.fourier n x‖ = 1 := by rw [AddCircle.fourier_apply, Circle.norm_coe]

/-- The multiplication by `e^{inx}`. -/
noncomputable def E (n : ℤ) : L2 →ₗᵢ[ℂ] L2 :=
  mulU (AddCircle.fourier n) (AddCircle.fourier n).continuous.aestronglyMeasurable (.of_forall (norm_fourier_apply n))

theorem E_ae (n : ℤ) (f : L2) : E n f =ᵐ[haarAddCircle] fun x => AddCircle.fourier n x * f x := mulU_ae _ _ _

theorem E_E (m n : ℤ) (f : L2) : E m (E n f) = E (m + n) f := by
  refine Lp.ext ?_
  filter_upwards [E_ae m (E n f), E_ae n f, E_ae (m + n) f] with x h1 h2 h3
  rw [h1, h2, h3, AddCircle.fourier_add, mul_assoc]

theorem E_zero (f : L2) : E 0 f = f := by
  refine Lp.ext ?_
  filter_upwards [E_ae 0 f] with x h1
  rw [h1, AddCircle.fourier_zero, one_mul]

theorem coeff_E (m n : ℤ) (f : L2) : AddCircle.fourierCoeff (E m f) n = AddCircle.fourierCoeff f (n - m) := by
  rw [AddCircle.fourierCoeff, AddCircle.fourierCoeff]
  refine integral_congr_ae ?_
  filter_upwards [E_ae m f] with x h1
  rw [h1, smul_eq_mul, smul_eq_mul, ← mul_assoc, ← AddCircle.fourier_add]; congr 2; ring_nf

theorem eq_zero_of_coeff {f : L2} (h : ∀ n, AddCircle.fourierCoeff f n = 0) : f = 0 := by
  have := AddCircle.hasSum_fourier_series_L2 f
  simp only [h, zero_smul] at this
  exact this.unique hasSum_zero

/-- An integrable function with vanishing Fourier coefficients vanishes almost everywhere. -/
theorem ae_zero_of_coeff {g : Tor → ℂ} (hg : Integrable g haarAddCircle)
    (h : ∀ n : ℤ, ∫ t, AddCircle.fourier n t * g t ∂haarAddCircle = 0) : g =ᵐ[haarAddCircle] 0 := by
  filter_upwards [tendsto_PI hg] with x hx
  refine tendsto_nhds_unique hx (tendsto_const_nhds.congr' ?_)
  filter_upwards [Ico_mem_nhdsLT (show (0 : ℝ) < 1 by norm_num)] with r hr
  have h1 := hasSum_PI hr.1 hr.2 hg x
  simp only [h, mul_zero] at h1
  exact hasSum_zero.unique h1

/-- A subspace of `L²` is invariant under the shift if it contains `e^{ix} f(x)` together with `f`. -/
def ShiftInvariant (M : Submodule ℂ L2) : Prop :=
  ∀ f ∈ M, ∀ g : L2, (g =ᵐ[haarAddCircle] fun x => e x * f x) → g ∈ M

/-- An inner function (given by its boundary values): a function in `H²` of modulus one almost everywhere. -/
structure IsInner (θ : Tor → ℂ) : Prop where
  measurable : AEStronglyMeasurable θ haarAddCircle
  norm_eq : ∀ᵐ x ∂(haarAddCircle : Measure Tor), ‖θ x‖ = 1
  coeff : ∀ n : ℤ, n < 0 → AddCircle.fourierCoeff θ n = 0

theorem ShiftInvariant.E_mem {M : Submodule ℂ L2} (h : ShiftInvariant M) (n : ℕ) {f : L2} (hf : f ∈ M) : E n f ∈ M := by
  induction n with
  | zero => rw [Nat.cast_zero, E_zero]; exact hf
  | succ n ih =>
    refine h _ ih _ ?_
    rw [Nat.cast_succ, add_comm, ← E_E]
    filter_upwards [E_ae 1 (E n f)] with x hx
    rw [hx, fourier_eq, zpow_one]

/-- `θ H²` is contained in a closed invariant subspace that contains `θ`. -/
theorem mulU_mem {M : Submodule ℂ L2} (hM : IsClosed (M : Set L2)) (h : ShiftInvariant M) {f : L2} (hf : f ∈ M)
    (hu : ∀ᵐ x ∂(haarAddCircle : Measure Tor), ‖f x‖ = 1) {k : L2} (hk : k ∈ H2) :
    mulU f (Lp.aestronglyMeasurable f) hu k ∈ M := by
  have h1 := (AddCircle.hasSum_fourier_series_L2 k).mapL (mulU f (Lp.aestronglyMeasurable f) hu).toContinuousLinearMap
  refine hM.mem_of_tendsto h1 (.of_forall fun s => M.sum_mem fun n _ => ?_)
  rw [map_smul]
  by_cases hn : n < 0
  · rw [hk n hn, zero_smul]; exact M.zero_mem
  · obtain ⟨m, rfl⟩ := Int.eq_ofNat_of_zero_le (not_lt.1 hn)
    refine M.smul_mem _ ?_
    have h2 : (mulU f (Lp.aestronglyMeasurable f) hu).toContinuousLinearMap (AddCircle.fourierLp 2 (m : ℤ)) = E m f := by
      refine Lp.ext ?_
      filter_upwards [mulU_ae (Lp.aestronglyMeasurable f) hu (AddCircle.fourierLp 2 (m : ℤ)), E_ae m f,
        AddCircle.coeFn_fourierLp (T := 2 * π) 2 (m : ℤ)] with x a b c
      rw [b]; refine a.trans ?_
      rw [c, mul_comm]
    rw [h2]; exact h.E_mem m hf

/-- Q3527017, **Beurling-Lax theorem**: a closed nonzero subspace `M` of the Hardy space `H²` of the unit circle that is
invariant under the shift `f ↦ e^{ix} f` is of the form `θ H²`, where `θ` is an inner function: the boundary function of a function
in `H²` with `|θ| = 1` almost everywhere. -/
theorem beurling {M : Submodule ℂ L2} (hM : IsClosed (M : Set L2)) (hMH : M ≤ H2) (h : ShiftInvariant M) (h0 : M ≠ ⊥) :
    ∃ θ : Tor → ℂ, IsInner θ ∧ ∀ g : L2, g ∈ M ↔ ∃ k ∈ H2, g =ᵐ[haarAddCircle] fun x => θ x * k x := by
  have hME : M.map (E 1).toLinearMap ≤ M := by
    rintro _ ⟨f, hf, rfl⟩; exact h.E_mem 1 hf
  -- the shift is not surjective on `M`
  have hne : ¬M ≤ M.map (E 1).toLinearMap := by
    intro hle
    have h1 (n : ℕ) : ∀ g ∈ M, ∃ k ∈ M, g = E n k := by
      induction n with
      | zero => exact fun g hg => ⟨g, hg, by rw [Nat.cast_zero, E_zero]⟩
      | succ n ih =>
        intro g hg
        obtain ⟨k, hk, rfl⟩ := ih g hg
        obtain ⟨k', hk', rfl⟩ := hle hk
        exact ⟨k', hk', by change E n (E 1 k') = _; rw [E_E, Nat.cast_succ]⟩
    refine h0 ((Submodule.eq_bot_iff _).2 fun g hg => eq_zero_of_coeff fun n => ?_)
    obtain ⟨k, hk, rfl⟩ := h1 (n.toNat + 1) g hg
    rw [coeff_E]; exact hMH hk _ (by omega)
  obtain ⟨g, hg, hgE⟩ := SetLike.not_le_iff_exists.1 hne
  have hMc : IsComplete (M : Set L2) := hM.isComplete
  haveI : CompleteSpace (M.map (E 1).toLinearMap) := by
    refine IsComplete.completeSpace_coe ?_
    rw [Submodule.map_coe]
    exact (E 1).isometry.isUniformInducing.isComplete_iff.2 hMc
  -- a vector of `M` orthogonal to the shifted space
  set f₀ := g - (M.map (E 1).toLinearMap).starProjection g with hf₀
  have hf₀M : f₀ ∈ M := M.sub_mem hg (hME (Submodule.starProjection_apply_mem _ _))
  have hf₀0 : f₀ ≠ 0 := fun h1 => hgE (by rw [sub_eq_zero.1 h1]; exact Submodule.starProjection_apply_mem _ _)
  have hf₀o : ∀ k ∈ M.map (E 1).toLinearMap, ⟪k, f₀⟫_ℂ = 0 := fun k hk =>
    (Submodule.sub_starProjection_mem_orthogonal g) k hk
  set f : L2 := ((‖f₀‖⁻¹ : ℝ) : ℂ) • f₀ with hf
  have hfM : f ∈ M := M.smul_mem _ hf₀M
  have hfn : ‖f‖ = 1 := by
    rw [hf, norm_smul, Complex.norm_real, norm_inv, norm_norm, inv_mul_cancel₀ (norm_ne_zero_iff.2 hf₀0)]
  have hfo (k : L2) (hk : k ∈ M) (n : ℕ) : ⟪E ((n : ℤ) + 1) k, f⟫_ℂ = 0 := by
    rw [hf, inner_smul_right, hf₀o, mul_zero]
    exact ⟨E n k, h.E_mem n hk, by change E 1 (E n k) = _; rw [E_E, add_comm]⟩
  -- `|f| = 1`
  have hfi : Integrable (fun x => (‖f x‖ ^ 2 : ℂ)) haarAddCircle := by
    have := (Lp.memLp f).integrable_norm_pow (by norm_num)
    exact_mod_cast this.ofReal (𝕜 := ℂ)
  have c1 (n : ℕ) : ∫ x, AddCircle.fourier (-((n : ℤ) + 1)) x * (‖f x‖ ^ 2 : ℂ) ∂haarAddCircle = 0 := by
    rw [← hfo f hfM n, L2.inner_def]
    refine integral_congr_ae ?_
    filter_upwards [E_ae ((n : ℤ) + 1) f] with x hx
    rw [hx, RCLike.inner_apply, map_mul, ← AddCircle.fourier_neg, ← Complex.mul_conj']; ring
  have c2 (n : ℕ) : ∫ x, AddCircle.fourier ((n : ℤ) + 1) x * (‖f x‖ ^ 2 : ℂ) ∂haarAddCircle = 0 := by
    have h2 := congrArg (starRingEnd ℂ) (c1 n)
    rw [← integral_conj, map_zero] at h2
    rw [← h2]; congr 1; ext x
    rw [map_mul, ← AddCircle.fourier_neg, neg_neg, map_pow, Complex.conj_ofReal]
  have c0 : ∫ x, AddCircle.fourier 0 x * (‖f x‖ ^ 2 : ℂ) ∂haarAddCircle = 1 := by
    have h2 : ⟪f, f⟫_ℂ = 1 := by rw [inner_self_eq_norm_sq_to_K, hfn]; norm_num
    rw [← h2, L2.inner_def]; congr 1; ext x
    rw [AddCircle.fourier_zero, one_mul, RCLike.inner_apply, ← Complex.mul_conj']
  have hu : ∀ᵐ x ∂(haarAddCircle : Measure Tor), ‖f x‖ = 1 := by
    have h1 := ae_zero_of_coeff (g := fun x => (‖f x‖ ^ 2 : ℂ) - 1) (hfi.sub (integrable_const _)) fun n => by
      have hi : Integrable (fun x => AddCircle.fourier n x * (‖f x‖ ^ 2 : ℂ)) haarAddCircle :=
        hfi.bdd_mul (c := 1) (AddCircle.fourier n).continuous.aestronglyMeasurable (.of_forall fun x => (norm_fourier_apply n x).le)
      have hi' : Integrable (fun x : Tor => AddCircle.fourier n x) haarAddCircle :=
        (AddCircle.fourier n).continuous.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
      simp only [mul_sub, mul_one]
      rw [integral_sub hi hi']
      have hz (hn : n ≠ 0) : ∫ x : Tor, AddCircle.fourier n x ∂haarAddCircle = 0 :=
        integral_eq_zero_of_add_right_eq_neg (μ := haarAddCircle) (AddCircle.fourier_add_half_inv_index hn Real.two_pi_pos)
      rcases lt_trichotomy n 0 with hn | hn | hn
      · obtain ⟨m, rfl⟩ : ∃ m : ℕ, n = -((m : ℤ) + 1) := ⟨(-n - 1).toNat, by omega⟩
        rw [c1, hz hn.ne, sub_zero]
      · subst hn; rw [c0]; simp
      · obtain ⟨m, rfl⟩ : ∃ m : ℕ, n = (m : ℤ) + 1 := ⟨(n - 1).toNat, by omega⟩
        rw [c2, hz hn.ne', sub_zero]
    filter_upwards [h1] with x hx
    have h3 : ((‖f x‖ ^ 2 : ℝ) : ℂ) = ((1 : ℝ) : ℂ) := by push_cast; exact sub_eq_zero.1 hx
    exact (pow_eq_one_iff_of_nonneg (norm_nonneg _) two_ne_zero).1 (Complex.ofReal_injective h3)
  refine ⟨f, ⟨Lp.aestronglyMeasurable f, hu, hMH hfM⟩, fun g => ⟨fun hg => ?_, ?_⟩⟩
  · have hu' : ∀ᵐ x ∂(haarAddCircle : Measure Tor), ‖starRingEnd ℂ (f x)‖ = 1 := by
      filter_upwards [hu] with x hx
      rw [RCLike.norm_conj, hx]
    have hm' : AEStronglyMeasurable (fun x => starRingEnd ℂ (f x)) haarAddCircle :=
      Complex.continuous_conj.comp_aestronglyMeasurable (Lp.aestronglyMeasurable f)
    refine ⟨mulU _ hm' hu' g, fun n hn => ?_, ?_⟩
    · obtain ⟨m, rfl⟩ : ∃ m : ℕ, n = -((m : ℤ) + 1) := ⟨(-n - 1).toNat, by omega⟩
      have h2 := congrArg (starRingEnd ℂ) (hfo g hg m)
      rw [inner_conj_symm, map_zero, L2.inner_def] at h2
      rw [← h2, AddCircle.fourierCoeff]
      refine integral_congr_ae ?_
      filter_upwards [mulU_ae hm' hu' g, E_ae ((m : ℤ) + 1) g] with x a b
      rw [a, b, RCLike.inner_apply, smul_eq_mul, neg_neg]; ring
    · filter_upwards [mulU_ae hm' hu' g, hu] with x a b
      rw [a, ← mul_assoc, Complex.mul_conj', b]; simp
  · rintro ⟨k, hk, hgk⟩
    have : g = mulU f (Lp.aestronglyMeasurable f) hu k := Lp.ext (hgk.trans (mulU_ae _ _ _).symm)
    rw [this]; exact mulU_mem hM h hfM hu hk

theorem isClosed_H2 : IsClosed (H2 : Set L2) := by
  have : (H2 : Set L2) = ⋂ n : ℤ, ⋂ _ : n < 0, {f : L2 | ⟪AddCircle.fourierLp 2 n, f⟫_ℂ = 0} := by
    ext f
    simp only [mem_iInter, SetLike.mem_coe, mem_H2, coeff_eq]; rfl
  rw [this]
  exact isClosed_iInter fun n => isClosed_iInter fun _ => isClosed_eq (by fun_prop) continuous_const

theorem shiftInvariant_H2 : ShiftInvariant H2 := by
  intro f hf g hg n hn
  have h1 : g = E 1 f := Lp.ext (hg.trans (by
    filter_upwards [E_ae 1 f] with x hx
    rw [hx, fourier_eq, zpow_one]))
  rw [h1, coeff_E]; exact hf _ (by omega)

/-- The converse of Beurling's theorem: for every inner function `θ` the set `θ H²` is a closed nonzero subspace of `H²` that is
invariant under the shift. -/
theorem beurling_converse {θ : Tor → ℂ} (hθ : IsInner θ) :
    ∃ M : Submodule ℂ L2, IsClosed (M : Set L2) ∧ M ≤ H2 ∧ ShiftInvariant M ∧ M ≠ ⊥ ∧
      ∀ g : L2, g ∈ M ↔ ∃ k ∈ H2, g =ᵐ[haarAddCircle] fun x => θ x * k x := by
  have hmem (g : L2) : g ∈ H2.map (mulU θ hθ.measurable hθ.norm_eq).toLinearMap ↔
      ∃ k ∈ H2, g =ᵐ[haarAddCircle] fun x => θ x * k x :=
    ⟨fun ⟨k, hk, h⟩ => ⟨k, hk, h ▸ mulU_ae hθ.measurable hθ.norm_eq k⟩,
      fun ⟨k, hk, h⟩ => ⟨k, hk, Lp.ext ((mulU_ae hθ.measurable hθ.norm_eq k).trans h.symm)⟩⟩
  have hθ2 : MemLp θ 2 haarAddCircle :=
    (memLp_const (1 : ℂ)).of_le hθ.measurable (by filter_upwards [hθ.norm_eq] with x hx; rw [hx, norm_one])
  have hf : (hθ2.toLp : L2) =ᵐ[haarAddCircle] θ := MemLp.coeFn_toLp hθ2
  have hfH : (hθ2.toLp : L2) ∈ H2 := fun n hn => by
    rw [AddCircle.fourierCoeff_congr_ae hf]; exact hθ.coeff n hn
  have hfu : ∀ᵐ x ∂(haarAddCircle : Measure Tor), ‖(hθ2.toLp : L2) x‖ = 1 := by
    filter_upwards [hf, hθ.norm_eq] with x a b
    rw [a, b]
  refine ⟨_, ?_, ?_, ?_, ?_, hmem⟩
  · rw [Submodule.map_coe]
    exact (mulU θ hθ.measurable hθ.norm_eq).isometry.isClosedEmbedding.isClosedMap _ isClosed_H2
  · intro g hg
    obtain ⟨k, hk, h⟩ := (hmem g).1 hg
    have h2 : g = mulU _ (Lp.aestronglyMeasurable (hθ2.toLp : L2)) hfu k := Lp.ext (by
      filter_upwards [h, hf, mulU_ae (Lp.aestronglyMeasurable (hθ2.toLp : L2)) hfu k] with x a b c
      rw [a, c, b])
    rw [h2]; exact mulU_mem isClosed_H2 shiftInvariant_H2 hfH hfu hk
  · intro f hf g hg
    obtain ⟨k, hk, h⟩ := (hmem f).1 hf
    refine (hmem g).2 ⟨E 1 k, shiftInvariant_H2.E_mem 1 hk, ?_⟩
    filter_upwards [hg, h, E_ae 1 k] with x a b c
    rw [a, b, c, fourier_eq, zpow_one]; ring
  · intro h0
    have h1 : (hθ2.toLp : L2) ∈ H2.map (mulU θ hθ.measurable hθ.norm_eq).toLinearMap := by
      refine (hmem _).2 ⟨AddCircle.fourierLp 2 0, fun n hn => ?_, ?_⟩
      · rw [coeff_eq, (AddCircle.orthonormal_fourier (T := 2 * π)).2 hn.ne]
      · filter_upwards [hf, AddCircle.coeFn_fourierLp (T := 2 * π) 2 0] with x a b
        rw [a, b, AddCircle.fourier_zero, mul_one]
    rw [h0, Submodule.mem_bot] at h1
    have h2 : ∀ᵐ x ∂(haarAddCircle : Measure Tor), False := by
      filter_upwards [hfu, Lp.coeFn_zero ℂ 2 (haarAddCircle : Measure Tor)] with x a b
      rw [h1, b] at a; simp at a
    rw [ae_iff] at h2; simp at h2

end Thousand.Beurling
