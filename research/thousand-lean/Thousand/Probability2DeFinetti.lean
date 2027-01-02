import Mathlib.Probability.Kernel.CondDistrib
import Mathlib.Probability.Kernel.Composition.IntegralCompProd
import Mathlib.MeasureTheory.Constructions.Cylinders
import Mathlib.MeasureTheory.Measure.ProbabilityMeasure
import Mathlib.Logic.Equiv.Fintype
import Mathlib.Data.Nat.Pairing
import Thousand.ProbabilityCharFunTools

/-!
# De Finetti's theorem

An infinite sequence of random variables is exchangeable if and only if its law is a mixture of laws of sequences
of independent and identically distributed random variables.

Proof of the main direction. Let `κ` be the conditional distribution of `X_0` given the variables with odd index.
By exchangeability it is also the conditional distribution of every variable with even index, so the averages of
`1_S(X_i)` over odd indices converge in mean square to `κ(S)`. The probability of `X_j ∈ S_j`, `j < m`, is the
expectation of a product of such averages over disjoint blocks.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Filter Topology Set

namespace Thousand.DeFinetti

variable {E : Type*} [MeasurableSpace E]

/-- A sequence of random variables is **exchangeable** if for all `n` and all permutations `σ` of `n` elements,
`(X_{σ 0}, …, X_{σ (n-1)})` has the same law as `(X_0, …, X_{n-1})`. -/
def Exchangeable {Ω : Type*} [MeasurableSpace Ω] (X : ℕ → Ω → E) (P : Measure Ω) : Prop :=
  ∀ (n : ℕ) (σ : Equiv.Perm (Fin n)),
    P.map (fun ω (i : Fin n) => X (σ i) ω) = P.map (fun ω (i : Fin n) => X i ω)

/-! ### Invariance under injective maps of the indices -/

theorem joint_eq {Ω : Type*} [MeasurableSpace Ω] {X : ℕ → Ω → E} {P : Measure Ω} (hX : ∀ n, Measurable (X n))
    (h : Exchangeable X P) {m : ℕ} {φ : Fin m → ℕ} (hφ : Function.Injective φ) :
    P.map (fun ω i => X (φ i) ω) = P.map (fun ω (i : Fin m) => X i ω) := by
  classical
  obtain ⟨N, hN1, hN2⟩ : ∃ N, m ≤ N ∧ ∀ i, φ i < N :=
    ⟨m + ∑ i, φ i + 1, by omega, fun i => by
      have := Finset.single_le_sum (f := φ) (fun _ _ => Nat.zero_le _) (Finset.mem_univ i); omega⟩
  set a : Fin m → Fin N := Fin.castLE hN1
  set b : Fin m → Fin N := fun i => ⟨φ i, hN2 i⟩
  have ha : Function.Injective a := Fin.castLE_injective hN1
  have hb : Function.Injective b := fun i j hij => hφ (by simpa [b] using hij)
  let e : {x // x ∈ range a} ≃ {x // x ∈ range b} := (Equiv.ofInjective a ha).symm.trans (Equiv.ofInjective b hb)
  have hσ (i : Fin m) : e.extendSubtype (a i) = b i := by
    rw [e.extendSubtype_apply_of_mem _ (mem_range_self i)]
    simp only [e, Equiv.trans_apply]
    rw [Equiv.ofInjective_symm_apply ha i]; rfl
  have h1 := congrArg (Measure.map fun (x : Fin N → E) (i : Fin m) => x (a i)) (h N e.extendSubtype)
  have hpm : Measurable fun (x : Fin N → E) (i : Fin m) => x (a i) := by fun_prop
  rw [Measure.map_map hpm (by fun_prop), Measure.map_map hpm (by fun_prop)] at h1
  have e1 : (fun (x : Fin N → E) (i : Fin m) => x (a i)) ∘ (fun ω (i : Fin N) => X (e.extendSubtype i) ω) =
      fun ω i => X (φ i) ω := by
    funext ω i
    simp only [Function.comp_apply, hσ, b]
  rw [e1] at h1
  exact h1

/-- Invariance of a measure on the space of sequences under injective maps of the indices. -/
def Invariant (μ : Measure (ℕ → E)) : Prop :=
  ∀ e : ℕ → ℕ, Function.Injective e → μ.map (fun x n => x (e n)) = μ

theorem invariant_of_exchangeable {Ω : Type*} [MeasurableSpace Ω] {X : ℕ → Ω → E} {P : Measure Ω}
    [IsProbabilityMeasure P] (hX : ∀ n, Measurable (X n)) (h : Exchangeable X P) :
    Invariant (P.map fun ω n => X n ω) := by
  intro e he
  have hXm : Measurable fun ω n => X n ω := measurable_pi_iff.2 hX
  have hem : Measurable fun (x : ℕ → E) n => x (e n) := by fun_prop
  haveI : IsFiniteMeasure ((P.map fun ω n => X n ω).map fun (x : ℕ → E) n => x (e n)) := inferInstance
  refine ext_of_generate_finite (measurableCylinders fun _ : ℕ => E) generateFrom_measurableCylinders.symm
    isPiSystem_measurableCylinders ?_ (by simp)
  intro s hs
  have hsm := MeasurableSet.of_mem_measurableCylinders hs
  obtain ⟨I, S, hS, rfl⟩ := (mem_measurableCylinders s).1 hs
  obtain ⟨m, hm⟩ : ∃ m, ∀ i ∈ I, i < m := ⟨I.sup id + 1, fun i hi => Nat.lt_succ_of_le (Finset.le_sup (f := id) hi)⟩
  have hq : Measurable fun (y : Fin m → E) (i : I) => y ⟨i, hm i i.2⟩ := by fun_prop
  have h1 := joint_eq hX h (φ := fun i : Fin m => e i) (he.comp Fin.val_injective)
  have h2 := congrArg (fun ν : Measure (Fin m → E) => ν ((fun (y : Fin m → E) (i : I) => y ⟨i, hm i i.2⟩) ⁻¹' S)) h1
  rw [Measure.map_apply (by fun_prop) (hq hS), Measure.map_apply (by fun_prop) (hq hS)] at h2
  rw [Measure.map_map hem hXm, Measure.map_apply (hem.comp hXm) hsm, Measure.map_apply hXm hsm]
  exact h2

/-! ### The conditional distribution -/

section
variable {μ : Measure (ℕ → E)} [IsProbabilityMeasure μ]

/-- The indicator function of `S` with real values. -/
noncomputable def ind (S : Set E) (y : E) : ℝ := S.indicator (fun _ => 1) y

theorem ind_nonneg (S : Set E) (y : E) : 0 ≤ ind S y := indicator_nonneg (fun _ _ => zero_le_one) _

theorem ind_le_one (S : Set E) (y : E) : ind S y ≤ 1 := by
  unfold ind; by_cases h : y ∈ S <;> simp [h]

theorem measurable_ind {S : Set E} (hS : MeasurableSet S) : Measurable (ind S) := measurable_const.indicator hS

/-- The variables with odd indices. -/
def odds (x : ℕ → E) (n : ℕ) : E := x (2 * n + 1)

theorem measurable_odds : Measurable (odds : (ℕ → E) → ℕ → E) := by unfold odds; fun_prop

theorem integrable_of_bdd {α : Type*} [MeasurableSpace α] {ν : Measure α} [IsFiniteMeasure ν] {f : α → ℝ}
    (hf : Measurable f) {C : ℝ} (hC : ∀ a, |f a| ≤ C) : Integrable f ν :=
  Integrable.of_bound hf.aestronglyMeasurable C (.of_forall hC)

theorem inv_integral (hμ : Invariant μ) {e : ℕ → ℕ} (he : Function.Injective e) {F : (ℕ → E) → ℝ}
    (hF : Measurable F) : ∫ x, F (fun n => x (e n)) ∂μ = ∫ x, F x ∂μ := by
  have hem : Measurable fun (x : ℕ → E) n => x (e n) := by fun_prop
  conv_rhs => rw [← hμ e he]
  rw [integral_map hem.aemeasurable hF.aestronglyMeasurable]

/-- Every injective map from a finite set of indices extends to an injective map. -/
theorem exists_extend {m : ℕ} {φ : Fin m → ℕ} (hφ : Function.Injective φ) :
    ∃ e : ℕ → ℕ, Function.Injective e ∧ ∀ i : Fin m, e i = φ i := by
  set M := ∑ i, φ i + 1
  have hM (i : Fin m) : φ i < M := by
    have := Finset.single_le_sum (f := φ) (fun _ _ => Nat.zero_le _) (Finset.mem_univ i); omega
  refine ⟨fun k => if h : k < m then φ ⟨k, h⟩ else k + M, fun i j hij => ?_, fun i => by simp⟩
  simp only at hij
  split_ifs at hij with h1 h2 h2
  · simpa using hφ hij
  · have := hM ⟨i, h1⟩; omega
  · have := hM ⟨j, h2⟩; omega
  · omega

variable [StandardBorelSpace E] [Nonempty E]

/-- The conditional distribution of `x 0` given the variables with odd indices. -/
noncomputable def cond (μ : Measure (ℕ → E)) [IsProbabilityMeasure μ] : Kernel (ℕ → E) E :=
  condDistrib (fun x : ℕ → E => x 0) odds μ

instance : IsMarkovKernel (cond μ) := by unfold cond; infer_instance

/-- The conditional probability of `S`. -/
noncomputable def cp (μ : Measure (ℕ → E)) [IsProbabilityMeasure μ] (S : Set E) (x : ℕ → E) : ℝ :=
  (cond μ (odds x)).real S

theorem measurable_cp {S : Set E} (hS : MeasurableSet S) : Measurable (cp μ S) :=
  (((cond μ).measurable_coe hS).comp measurable_odds).ennreal_toReal

theorem cp_nonneg (S : Set E) (x : ℕ → E) : 0 ≤ cp μ S x := measureReal_nonneg

theorem cp_le_one (S : Set E) (x : ℕ → E) : cp μ S x ≤ 1 := measureReal_le_one

theorem integral_ind_mul (hμ : Invariant μ) {S : Set E} (hS : MeasurableSet S) {u : (ℕ → E) → ℝ}
    (hu : Measurable u) {C : ℝ} (hC : ∀ y, |u y| ≤ C) (i : ℕ) :
    ∫ x, ind S (x (2 * i)) * u (odds x) ∂μ = ∫ x, cp μ S x * u (odds x) ∂μ := by
  have hC0 : 0 ≤ C := (abs_nonneg _).trans (hC (fun _ => Classical.arbitrary E))
  have h0 : ∫ x, ind S (x 0) * u (odds x) ∂μ = ∫ x, cp μ S x * u (odds x) ∂μ := by
    have h1 := compProd_map_condDistrib (μ := μ) (X := odds) (Y := fun x : ℕ → E => x 0)
      measurable_odds.aemeasurable (measurable_pi_apply 0).aemeasurable
    have hF : Measurable fun p : (ℕ → E) × E => ind S p.2 * u p.1 :=
      ((measurable_ind hS).comp measurable_snd).mul (hu.comp measurable_fst)
    have hFb (p : (ℕ → E) × E) : |ind S p.2 * u p.1| ≤ 1 * C := by
      rw [abs_mul, abs_of_nonneg (ind_nonneg _ _)]
      exact mul_le_mul (ind_le_one _ _) (hC _) (abs_nonneg _) zero_le_one
    have hpair : Measurable fun x : ℕ → E => (odds x, x 0) := measurable_odds.prodMk (measurable_pi_apply 0)
    calc ∫ x, ind S (x 0) * u (odds x) ∂μ
        = ∫ p, ind S p.2 * u p.1 ∂(μ.map fun x => (odds x, x 0)) := by
          rw [integral_map hpair.aemeasurable hF.aestronglyMeasurable]
      _ = ∫ y, ∫ z, ind S z * u y ∂(cond μ y) ∂(μ.map odds) := by
          rw [← h1, Measure.integral_compProd (integrable_of_bdd hF hFb)]; rfl
      _ = ∫ y, (cond μ y).real S * u y ∂(μ.map odds) := by
          refine integral_congr_ae (.of_forall fun y => ?_)
          simp only
          rw [integral_mul_const]
          congr 1
          unfold ind
          rw [integral_indicator_const _ hS, smul_eq_mul, mul_one]
      _ = _ := by
          rw [integral_map measurable_odds.aemeasurable]
          · rfl
          · exact ((((cond μ).measurable_coe hS).ennreal_toReal).mul hu).aestronglyMeasurable
  rw [← h0, ← inv_integral hμ (Equiv.swap 0 (2 * i)).injective (F := fun x => ind S (x 0) * u (odds x))]
  · refine integral_congr_ae (.of_forall fun x => ?_)
    have h1 : odds (fun n => x (Equiv.swap 0 (2 * i) n)) = odds x := by
      funext n
      simp only [odds]
      rw [Equiv.swap_apply_of_ne_of_ne (by omega) (by omega)]
    simp only [h1, Equiv.swap_apply_left]
  · exact ((measurable_ind hS).comp (measurable_pi_apply 0)).mul (hu.comp measurable_odds)

/-! ### Averages -/

omit [StandardBorelSpace E] [Nonempty E] in
theorem variance_bound (hμ : Invariant μ) {S : Set E} (hS : MeasurableSet S) {ι : Type*} [Fintype ι]
    {φ : ι → ℕ} (hφ : Function.Injective φ) {w : ι → ℝ} (hw : ∑ i, w i = 0) :
    ∫ x, (∑ i, w i * ind S (x (φ i))) ^ 2 ∂μ ≤ ∑ i, w i ^ 2 := by
  classical
  set c₁ := ∫ x : ℕ → E, ind S (x 0) * ind S (x 0) ∂μ with hc₁
  set c₂ := ∫ x : ℕ → E, ind S (x 0) * ind S (x 1) ∂μ with hc₂
  have hmi (i : ℕ) : Measurable fun x : ℕ → E => ind S (x i) := (measurable_ind hS).comp (measurable_pi_apply i)
  have hm2 (i j : ℕ) : Measurable fun x : ℕ → E => ind S (x i) * ind S (x j) := (hmi i).mul (hmi j)
  have hb (i j : ℕ) (x : ℕ → E) : |ind S (x i) * ind S (x j)| ≤ 1 := by
    rw [abs_of_nonneg (mul_nonneg (ind_nonneg _ _) (ind_nonneg _ _))]
    exact mul_le_one₀ (ind_le_one _ _) (ind_nonneg _ _) (ind_le_one _ _)
  have hint (i j : ℕ) : Integrable (fun x : ℕ → E => ind S (x i) * ind S (x j)) μ :=
    integrable_of_bdd ((hmi i).mul (hmi j)) (hb i j)
  have hij (i j : ι) : ∫ x, ind S (x (φ i)) * ind S (x (φ j)) ∂μ = c₂ + if i = j then c₁ - c₂ else 0 := by
    split_ifs with h
    · subst h
      rw [add_sub_cancel, hc₁, ← inv_integral hμ (Equiv.swap 0 (φ i)).injective (hm2 0 0)]
      simp
    · obtain ⟨e, he, he'⟩ := exists_extend (φ := ![φ i, φ j]) (by
        intro a b hab
        fin_cases a <;> fin_cases b <;> simp_all [hφ.eq_iff, eq_comm])
      have h0 := he' 0
      have h1 := he' 1
      simp at h0 h1
      rw [add_zero, hc₂, ← inv_integral hμ he (hm2 0 1)]
      simp only [h0, h1]
  have hc1 : c₁ - c₂ ≤ 1 := by
    have h1 : c₁ ≤ 1 := by
      calc c₁ ≤ ∫ _x : ℕ → E, (1 : ℝ) ∂μ :=
            integral_mono (hint 0 0) (integrable_const _) fun x => (le_abs_self _).trans (hb 0 0 x)
        _ = 1 := by simp
    have h2 : 0 ≤ c₂ := integral_nonneg fun x => mul_nonneg (ind_nonneg _ _) (ind_nonneg _ _)
    linarith
  have h1 (x : ℕ → E) : (∑ i, w i * ind S (x (φ i))) ^ 2 =
      ∑ i, ∑ j, w i * w j * (ind S (x (φ i)) * ind S (x (φ j))) := by
    rw [sq, Finset.sum_mul_sum]
    exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
  simp_rw [h1]
  rw [integral_finsetSum _ fun i _ => integrable_finsetSum _ fun j _ => (hint _ _).const_mul _]
  simp_rw [integral_finsetSum _ fun j _ => (hint _ _).const_mul _, integral_const_mul, hij, mul_add,
    Finset.sum_add_distrib]
  have h2 : ∑ i, ∑ j, w i * w j * c₂ = 0 := by
    simp_rw [← Finset.sum_mul, ← Finset.mul_sum, hw]; simp
  have h3 : ∑ i, ∑ j, w i * w j * (if i = j then c₁ - c₂ else 0) = (c₁ - c₂) * ∑ i, w i ^ 2 := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    simp; ring
  rw [h2, h3, zero_add]
  exact mul_le_of_le_one_left (Finset.sum_nonneg fun _ _ => sq_nonneg _) hc1

/-- The average of the indicator of `S` over the `j`-th block of `n` odd indices. -/
noncomputable def avg (S : Set E) (n j : ℕ) (x : ℕ → E) : ℝ :=
  (∑ r : Fin n, ind S (x (2 * Nat.pair j r + 1))) / n

omit [StandardBorelSpace E] [Nonempty E] in
theorem measurable_avg {S : Set E} (hS : MeasurableSet S) (n j : ℕ) : Measurable (avg S n j) :=
  (Finset.measurable_sum _ fun _ _ => (measurable_ind hS).comp (measurable_pi_apply _)).div_const _

omit [StandardBorelSpace E] [Nonempty E] in
theorem avg_nonneg (S : Set E) (n j : ℕ) (x : ℕ → E) : 0 ≤ avg S n j x :=
  div_nonneg (Finset.sum_nonneg fun _ _ => ind_nonneg _ _) (Nat.cast_nonneg _)

omit [StandardBorelSpace E] [Nonempty E] in
theorem avg_le_one (S : Set E) (n j : ℕ) (x : ℕ → E) : avg S n j x ≤ 1 := by
  refine div_le_one_of_le₀ ?_ (Nat.cast_nonneg _)
  calc ∑ r : Fin n, ind S (x (2 * Nat.pair j r + 1)) ≤ ∑ _r : Fin n, (1 : ℝ) :=
        Finset.sum_le_sum fun _ _ => ind_le_one _ _
    _ = n := by simp

/-- The averages converge to the conditional probability in mean square. -/
theorem sq_dist_le (hμ : Invariant μ) {S : Set E} (hS : MeasurableSet S) {n : ℕ} (hn : 0 < n) (j : ℕ) :
    ∫ x, (cp μ S x - avg S n j x) ^ 2 ∂μ ≤ 2 / n := by
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  -- the average over even indices
  set A : (ℕ → E) → ℝ := fun x => (∑ r : Fin n, ind S (x (2 * r))) / n with hA
  have hAm : Measurable A :=
    (Finset.measurable_sum _ fun _ _ => (measurable_ind hS).comp (measurable_pi_apply _)).div_const _
  have hA0 (x) : 0 ≤ A x := div_nonneg (Finset.sum_nonneg fun _ _ => ind_nonneg _ _) (Nat.cast_nonneg _)
  have hA1 (x) : A x ≤ 1 := by
    refine div_le_one_of_le₀ ?_ (Nat.cast_nonneg _)
    calc ∑ r : Fin n, ind S (x (2 * r)) ≤ ∑ _r : Fin n, (1 : ℝ) := Finset.sum_le_sum fun _ _ => ind_le_one _ _
      _ = n := by simp
  have hgm := measurable_cp (μ := μ) hS
  have hBm := measurable_avg hS n j
  have hg0 := cp_nonneg (μ := μ) S
  have hg1 := cp_le_one (μ := μ) S
  have hB0 := avg_nonneg S n j
  have hB1 := avg_le_one S n j
  have hvar : ∫ x, (A x - avg S n j x) ^ 2 ∂μ ≤ 2 / n := by
    have h := variance_bound hμ hS (ι := Fin n ⊕ Fin n)
      (φ := Sum.elim (fun r => 2 * (r : ℕ)) (fun r => 2 * Nat.pair j r + 1)) (by
        rintro (a | a) (b | b) hab
        · simp at hab; simp [Fin.ext_iff, hab]
        · simp at hab; omega
        · simp at hab; omega
        · simp [Nat.pair_eq_pair] at hab; simp [Fin.ext_iff, hab])
      (w := Sum.elim (fun _ => 1 / (n : ℝ)) (fun _ => -(1 / (n : ℝ)))) (by simp)
    have h2 : ∑ i : Fin n ⊕ Fin n, Sum.elim (fun _ => 1 / (n : ℝ)) (fun _ => -(1 / (n : ℝ))) i ^ 2 = 2 / n := by
      simp; field_simp; ring
    rw [h2] at h
    refine le_of_eq_of_le (integral_congr_ae (.of_forall fun x => ?_)) h
    simp only [Fintype.sum_sum_type, Sum.elim_inl, Sum.elim_inr, hA, avg]
    congr 1
    rw [← Finset.mul_sum, ← Finset.mul_sum]; ring
  -- the scalar product with a function of the odd variables
  have hD : ∫ x, A x * (cp μ S x - avg S n j x) ∂μ = ∫ x, cp μ S x * (cp μ S x - avg S n j x) ∂μ := by
    set u : (ℕ → E) → ℝ := fun y => (cond μ y).real S - (∑ r : Fin n, ind S (y (Nat.pair j r))) / n with hu
    have hum : Measurable u := (((cond μ).measurable_coe hS).ennreal_toReal).sub
      ((Finset.measurable_sum _ fun _ _ => (measurable_ind hS).comp (measurable_pi_apply _)).div_const _)
    have hub (y) : |u y| ≤ 1 := by
      have h1 : 0 ≤ (∑ r : Fin n, ind S (y (Nat.pair j r))) / n :=
        div_nonneg (Finset.sum_nonneg fun _ _ => ind_nonneg _ _) (Nat.cast_nonneg _)
      have h2 : (∑ r : Fin n, ind S (y (Nat.pair j r))) / n ≤ 1 := by
        refine div_le_one_of_le₀ ?_ (Nat.cast_nonneg _)
        calc ∑ r : Fin n, ind S (y (Nat.pair j r)) ≤ ∑ _r : Fin n, (1 : ℝ) :=
              Finset.sum_le_sum fun _ _ => ind_le_one _ _
          _ = n := by simp
      have h3 : 0 ≤ (cond μ y).real S := measureReal_nonneg
      have h4 : (cond μ y).real S ≤ 1 := measureReal_le_one
      rw [hu, abs_le]; constructor <;> simp only <;> linarith
    have hux (x) : cp μ S x - avg S n j x = u (odds x) := rfl
    simp_rw [hux]
    have h1 (x : ℕ → E) : A x * u (odds x) = (∑ r : Fin n, ind S (x (2 * r)) * u (odds x)) / n := by
      rw [hA]; simp only; rw [← Finset.sum_mul]; ring
    simp_rw [h1]
    have hi (r : Fin n) : Integrable (fun x => ind S (x (2 * r)) * u (odds x)) μ := by
      refine integrable_of_bdd (((measurable_ind hS).comp (measurable_pi_apply _)).mul (hum.comp measurable_odds))
        (C := 1 * 1) fun x => ?_
      rw [abs_mul, abs_of_nonneg (ind_nonneg _ _)]
      exact mul_le_mul (ind_le_one _ _) (hub _) (abs_nonneg _) zero_le_one
    rw [integral_div, integral_finsetSum _ fun r _ => hi r,
      Finset.sum_congr rfl fun (r : Fin n) _ => integral_ind_mul hμ hS hum hub (r : ℕ)]
    simp; field_simp
  have hi1 : Integrable (fun x => (cp μ S x - avg S n j x) ^ 2) μ :=
    integrable_of_bdd ((hgm.sub hBm).pow_const 2) (C := 1) fun x => by
      rw [abs_of_nonneg (sq_nonneg _), sq_le_one_iff_abs_le_one, abs_le]
      constructor <;> linarith [hg0 x, hg1 x, hB0 x, hB1 x]
  have hi2 : Integrable (fun x => (A x - avg S n j x) ^ 2) μ :=
    integrable_of_bdd ((hAm.sub hBm).pow_const 2) (C := 1) fun x => by
      rw [abs_of_nonneg (sq_nonneg _), sq_le_one_iff_abs_le_one, abs_le]
      constructor <;> linarith [hA0 x, hA1 x, hB0 x, hB1 x]
  have hi3 : Integrable (fun x => A x * (cp μ S x - avg S n j x)) μ :=
    integrable_of_bdd (hAm.mul (hgm.sub hBm)) (C := 1 * 1) fun x => by
      rw [abs_mul, abs_of_nonneg (hA0 x)]
      refine mul_le_mul (hA1 x) (abs_le.2 ?_) (abs_nonneg _) zero_le_one
      constructor <;> linarith [hg0 x, hg1 x, hB0 x, hB1 x]
  have hi4 : Integrable (fun x => cp μ S x * (cp μ S x - avg S n j x)) μ :=
    integrable_of_bdd (hgm.mul (hgm.sub hBm)) (C := 1 * 1) fun x => by
      rw [abs_mul, abs_of_nonneg (hg0 x)]
      refine mul_le_mul (hg1 x) (abs_le.2 ?_) (abs_nonneg _) zero_le_one
      constructor <;> linarith [hg0 x, hg1 x, hB0 x, hB1 x]
  have h5 : 0 ≤ ∫ x, (A x - avg S n j x) ^ 2 - (cp μ S x - avg S n j x) ^ 2 -
      2 * (A x * (cp μ S x - avg S n j x) - cp μ S x * (cp μ S x - avg S n j x)) ∂μ := by
    refine integral_nonneg fun x => ?_
    show 0 ≤ (A x - avg S n j x) ^ 2 - (cp μ S x - avg S n j x) ^ 2 -
      2 * (A x * (cp μ S x - avg S n j x) - cp μ S x * (cp μ S x - avg S n j x))
    nlinarith [sq_nonneg (A x - cp μ S x)]
  have e1 := integral_sub (hi2.sub hi1) ((hi3.sub hi4).const_mul 2)
  have e2 := integral_sub hi2 hi1
  have e3 := integral_sub hi3 hi4
  simp only [Pi.sub_apply] at e1 e2 e3
  rw [e1, e2, integral_const_mul, e3, hD, sub_self, mul_zero, sub_zero] at h5
  linarith

omit [StandardBorelSpace E] [Nonempty E] in
/-- The expectation of a product of averages over disjoint blocks. -/
theorem integral_prod_avg (hμ : Invariant μ) {m : ℕ} {S : Fin m → Set E} (hS : ∀ i, MeasurableSet (S i))
    {n : ℕ} (hn : 0 < n) :
    ∫ x, ∏ i, avg (S i) n i x ∂μ = ∫ x, ∏ i, ind (S i) (x i) ∂μ := by
  classical
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  have hmi (i : Fin m) (k : ℕ) : Measurable fun x : ℕ → E => ind (S i) (x k) :=
    (measurable_ind (hS i)).comp (measurable_pi_apply k)
  have hmp (φ : Fin m → ℕ) : Measurable fun x : ℕ → E => ∏ i, ind (S i) (x (φ i)) :=
    Finset.measurable_prod _ fun i _ => hmi i _
  have hterm (p : Fin m → Fin n) : ∫ x, ∏ i, ind (S i) (x (2 * Nat.pair i (p i) + 1)) ∂μ =
      ∫ x, ∏ i, ind (S i) (x i) ∂μ := by
    obtain ⟨e, he, he'⟩ := exists_extend (φ := fun i : Fin m => 2 * Nat.pair i (p i) + 1) (by
      intro a b hab
      simp [Nat.pair_eq_pair] at hab
      exact Fin.ext hab.1)
    rw [← inv_integral hμ he (F := fun x => ∏ i : Fin m, ind (S i) (x i)) (hmp fun i => i)]
    simp only [he']
  have h1 (x : ℕ → E) : ∏ i, avg (S i) n i x =
      (∑ p : Fin m → Fin n, ∏ i, ind (S i) (x (2 * Nat.pair i (p i) + 1))) / (n : ℝ) ^ m := by
    simp only [avg]
    rw [Finset.prod_div_distrib, Finset.prod_univ_sum, Fintype.piFinset_univ]
    simp
  simp_rw [h1]
  have hi (p : Fin m → Fin n) : Integrable (fun x : ℕ → E => ∏ i, ind (S i) (x (2 * Nat.pair i (p i) + 1))) μ :=
    integrable_of_bdd (hmp _) (C := 1) fun x => by
      rw [abs_of_nonneg (Finset.prod_nonneg fun _ _ => ind_nonneg _ _)]
      exact Finset.prod_le_one₀ (fun _ _ => ind_nonneg _ _) fun _ _ => ind_le_one _ _
  rw [integral_div, integral_finsetSum _ fun p _ => hi p, Finset.sum_congr rfl fun p _ => hterm p]
  simp; field_simp

/-- The mixture formula on the space of sequences. -/
theorem mixture (hμ : Invariant μ) {m : ℕ} {S : Fin m → Set E} (hS : ∀ i, MeasurableSet (S i)) :
    ∫ x, ∏ i, ind (S i) (x i) ∂μ = ∫ x, ∏ i, cp μ (S i) x ∂μ := by
  have key : ∀ n : ℕ, 0 < n →
      |∫ x, ∏ i, ind (S i) (x i) ∂μ - ∫ x, ∏ i, cp μ (S i) x ∂μ| ≤ m * √(2 / n) := by
    intro n hn
    have hm1 : Measurable fun x : ℕ → E => ∏ i, avg (S i) n i x :=
      Finset.measurable_prod _ fun i _ => measurable_avg (hS i) n i
    have hm2 : Measurable fun x : ℕ → E => ∏ i, cp μ (S i) x :=
      Finset.measurable_prod _ fun i _ => measurable_cp (hS i)
    have hi1 : Integrable (fun x : ℕ → E => ∏ i, avg (S i) n i x) μ := integrable_of_bdd hm1 (C := 1) fun x => by
      rw [abs_of_nonneg (Finset.prod_nonneg fun _ _ => avg_nonneg _ _ _ _)]
      exact Finset.prod_le_one₀ (fun _ _ => avg_nonneg _ _ _ _) fun _ _ => avg_le_one _ _ _ _
    have hi2 : Integrable (fun x : ℕ → E => ∏ i, cp μ (S i) x) μ := integrable_of_bdd hm2 (C := 1) fun x => by
      rw [abs_of_nonneg (Finset.prod_nonneg fun _ _ => cp_nonneg _ _)]
      exact Finset.prod_le_one₀ (fun _ _ => cp_nonneg _ _) fun _ _ => cp_le_one _ _
    have hdm (i : Fin m) : Measurable fun x => avg (S i) n i x - cp μ (S i) x :=
      (measurable_avg (hS i) n i).sub (measurable_cp (hS i))
    have hdb (i : Fin m) (x) : |avg (S i) n i x - cp μ (S i) x| ≤ 1 := by
      rw [abs_le]
      constructor <;> linarith [avg_nonneg (S i) n i x, avg_le_one (S i) n i x, cp_nonneg (μ := μ) (S i) x,
        cp_le_one (μ := μ) (S i) x]
    have hdi (i : Fin m) : Integrable (fun x => |avg (S i) n i x - cp μ (S i) x|) μ :=
      (integrable_of_bdd (hdm i) (hdb i)).abs
    have hone (i : Fin m) : ∫ x, |avg (S i) n i x - cp μ (S i) x| ∂μ ≤ √(2 / n) := by
      refine Real.le_sqrt_of_sq_le ?_
      set a := ∫ x, |avg (S i) n i x - cp μ (S i) x| ∂μ
      have h1 : 0 ≤ ∫ x, (|avg (S i) n i x - cp μ (S i) x| - a) ^ 2 ∂μ := integral_nonneg fun _ => sq_nonneg _
      have hi3 : Integrable (fun x => (cp μ (S i) x - avg (S i) n i x) ^ 2) μ := by
        refine integrable_of_bdd (((measurable_cp (hS i)).sub (measurable_avg (hS i) n i)).pow_const 2) (C := 1)
          fun x => ?_
        rw [abs_of_nonneg (sq_nonneg _), sq_le_one_iff_abs_le_one, abs_sub_comm]
        exact hdb i x
      have h2 (x) : (|avg (S i) n i x - cp μ (S i) x| - a) ^ 2 =
          (cp μ (S i) x - avg (S i) n i x) ^ 2 - 2 * a * |avg (S i) n i x - cp μ (S i) x| + a ^ 2 := by
        rw [sub_sq, sq_abs]; ring
      simp_rw [h2] at h1
      have e1 := integral_add (hi3.sub ((hdi i).const_mul (2 * a))) (integrable_const (μ := μ) (a ^ 2))
      have e2 := integral_sub hi3 ((hdi i).const_mul (2 * a))
      simp only [Pi.sub_apply] at e1 e2
      rw [e1, e2, integral_const_mul] at h1
      simp only [integral_const, probReal_univ, one_smul] at h1
      have h3 := sq_dist_le hμ (hS i) hn i
      have h4 : ∫ x, |avg (S i) n i x - cp μ (S i) x| ∂μ = a := rfl
      rw [h4] at h1
      nlinarith
    rw [← integral_prod_avg hμ hS hn, ← integral_sub hi1 hi2, ← Real.norm_eq_abs]
    calc _ ≤ ∫ x, ∑ i, |avg (S i) n i x - cp μ (S i) x| ∂μ := by
          refine norm_integral_le_of_norm_le (integrable_finsetSum _ fun i _ => hdi i) (.of_forall fun x => ?_)
          have h := CharFunTools.norm_prod_sub_prod_le Finset.univ
            (a := fun i : Fin m => ((avg (S i) n i x : ℝ) : ℂ)) (b := fun i => ((cp μ (S i) x : ℝ) : ℂ))
            (fun i _ => by rw [Complex.norm_real, Real.norm_of_nonneg (avg_nonneg _ _ _ _)]; exact avg_le_one _ _ _ _)
            (fun i _ => by rw [Complex.norm_real, Real.norm_of_nonneg (cp_nonneg _ _)]; exact cp_le_one _ _)
          simp only [← Complex.ofReal_prod, ← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs] at h
          exact h
      _ = ∑ i, ∫ x, |avg (S i) n i x - cp μ (S i) x| ∂μ := integral_finsetSum _ fun i _ => hdi i
      _ ≤ ∑ _i : Fin m, √(2 / n) := Finset.sum_le_sum fun i _ => hone i
      _ = _ := by simp
  have hlim : Tendsto (fun n : ℕ => (m : ℝ) * √(2 / n)) atTop (𝓝 0) := by
    have h1 : Tendsto (fun n : ℕ => (2 : ℝ) / n) atTop (𝓝 0) := tendsto_const_div_atTop_nhds_zero_nat 2
    have h2 := ((Real.continuous_sqrt.tendsto 0).comp h1).const_mul (m : ℝ)
    simpa using h2
  have h := ge_of_tendsto hlim ((eventually_gt_atTop 0).mono key)
  exact sub_eq_zero.1 (abs_nonpos_iff.1 h)

end

/-! ### The theorem -/

/-- Q4408070, **De Finetti's theorem** (main direction, for random variables with values in a standard Borel space
such as `ℝ`): the law of an infinite exchangeable sequence is a mixture of product laws. There is a probability
measure `ν` on the space of probability measures on `E` such that
`P(X_0 ∈ S_0, …, X_{m-1} ∈ S_{m-1}) = ∫ q(S_0) ⋯ q(S_{m-1}) dν(q)` for all `m` and all measurable sets `S_i`. -/
theorem de_finetti {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} [IsProbabilityMeasure P] [StandardBorelSpace E]
    {X : ℕ → Ω → E} (hX : ∀ n, Measurable (X n)) (h : Exchangeable X P) :
    ∃ ν : Measure (ProbabilityMeasure E), IsProbabilityMeasure ν ∧
      ∀ (m : ℕ) (S : Fin m → Set E), (∀ i, MeasurableSet (S i)) →
        P (⋂ i : Fin m, X i ⁻¹' S i) = ∫⁻ q, ∏ i, (q : Measure E) (S i) ∂ν := by
  have hXm : Measurable fun ω n => X n ω := measurable_pi_iff.2 hX
  have hne : Nonempty Ω := P.nonempty_of_neZero
  haveI : Nonempty E := ⟨X 0 hne.some⟩
  set μ := P.map fun ω n => X n ω with hμdef
  have hμ : Invariant μ := invariant_of_exchangeable hX h
  let q : (ℕ → E) → ProbabilityMeasure E := fun x => ⟨cond μ (odds x), inferInstance⟩
  have hq : Measurable q := ((cond μ).measurable.comp measurable_odds).subtype_mk
  refine ⟨μ.map q, inferInstance, fun m S hS => ?_⟩
  have hF : Measurable fun q : ProbabilityMeasure E => ∏ i, (q : Measure E) (S i) :=
    Finset.measurable_prod _ fun i _ => (Measure.measurable_coe (hS i)).comp measurable_subtype_coe
  rw [lintegral_map hF hq]
  have hset : MeasurableSet {x : ℕ → E | ∀ i : Fin m, x i ∈ S i} := by
    simp only [setOf_forall]
    exact MeasurableSet.iInter fun i => (measurable_pi_apply _) (hS i)
  have h1 : P (⋂ i : Fin m, X i ⁻¹' S i) = μ {x | ∀ i : Fin m, x i ∈ S i} := by
    rw [hμdef, Measure.map_apply hXm hset]
    congr 1; ext ω; simp
  have h2 : ∫ x, ∏ i, ind (S i) (x i) ∂μ = μ.real {x | ∀ i : Fin m, x i ∈ S i} := by
    rw [← integral_indicator_one hset]
    refine integral_congr_ae (.of_forall fun x => ?_)
    simp only
    by_cases hx : x ∈ {x : ℕ → E | ∀ i : Fin m, x i ∈ S i}
    · rw [indicator_of_mem hx, Pi.one_apply]
      exact Finset.prod_eq_one fun i _ => indicator_of_mem (hx i) _
    · rw [indicator_of_notMem hx]
      obtain ⟨i, hi⟩ := not_forall.1 hx
      exact Finset.prod_eq_zero (Finset.mem_univ i) (indicator_of_notMem hi _)
  have h3 : ∫⁻ x, ∏ i, (q x : Measure E) (S i) ∂μ = ENNReal.ofReal (∫ x, ∏ i, cp μ (S i) x ∂μ) := by
    have hm2 : Measurable fun x : ℕ → E => ∏ i, cp μ (S i) x :=
      Finset.measurable_prod _ fun i _ => measurable_cp (hS i)
    rw [ofReal_integral_eq_lintegral_ofReal]
    · refine lintegral_congr fun x => ?_
      rw [ENNReal.ofReal_prod_of_nonneg fun i _ => cp_nonneg _ _]
      refine Finset.prod_congr rfl fun i _ => ?_
      exact (ofReal_measureReal (measure_ne_top _ _)).symm
    · refine integrable_of_bdd hm2 (C := 1) fun x => ?_
      rw [abs_of_nonneg (Finset.prod_nonneg fun _ _ => cp_nonneg _ _)]
      exact Finset.prod_le_one₀ (fun _ _ => cp_nonneg _ _) fun _ _ => cp_le_one _ _
    · exact .of_forall fun x => Finset.prod_nonneg fun _ _ => cp_nonneg _ _
  rw [h1, h3, ← mixture hμ hS, h2, ofReal_measureReal (measure_ne_top _ _)]

/-- **De Finetti's theorem** (easy direction): if the law of the sequence is a mixture of product laws, then the
sequence is exchangeable. -/
theorem exchangeable_of_mixture {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} [IsProbabilityMeasure P]
    {X : ℕ → Ω → E} (hX : ∀ n, Measurable (X n)) (ν : Measure (ProbabilityMeasure E))
    (h : ∀ (m : ℕ) (S : Fin m → Set E), (∀ i, MeasurableSet (S i)) →
        P (⋂ i : Fin m, X i ⁻¹' S i) = ∫⁻ q, ∏ i, (q : Measure E) (S i) ∂ν) : Exchangeable X P := by
  intro n σ
  have hm (τ : Equiv.Perm (Fin n)) : Measurable fun ω (i : Fin n) => X (τ i) ω := measurable_pi_iff.2 fun i => hX _
  have hm1 : Measurable fun ω (i : Fin n) => X i ω := hm 1
  haveI : IsFiniteMeasure (P.map fun ω (i : Fin n) => X (σ i) ω) := inferInstance
  refine ext_of_generate_finite _ generateFrom_pi.symm isPiSystem_pi ?_ (by simp)
  rintro _ ⟨S, hS, rfl⟩
  have hS' : ∀ i, MeasurableSet (S i) := fun i => hS i (mem_univ i)
  rw [Measure.map_apply (hm σ) (MeasurableSet.univ_pi hS'), Measure.map_apply hm1 (MeasurableSet.univ_pi hS')]
  have e1 : (fun ω (i : Fin n) => X i ω) ⁻¹' univ.pi S = ⋂ i : Fin n, X i ⁻¹' S i := by ext; simp
  have e2 : (fun ω (i : Fin n) => X (σ i) ω) ⁻¹' univ.pi S = ⋂ i : Fin n, X i ⁻¹' S (σ.symm i) := by
    ext ω
    simp only [mem_preimage, Set.mem_pi, mem_univ, true_imp_iff, mem_iInter]
    exact ⟨fun h i => by simpa using h (σ.symm i), fun h i => by simpa using h (σ i)⟩
  rw [e1, e2, h n S hS', h n _ fun i => hS' _]
  exact lintegral_congr fun q => Equiv.prod_comp σ.symm fun i => (q : Measure E) (S i)

/-- **De Finetti's theorem** for random variables with two values: if `X` is an exchangeable sequence with values in
`{true, false}`, then there is a probability measure `ν` on `[0, 1]` such that the probability of every pattern
`x_0, …, x_{m-1}` with `k` successes is `∫ θ^k (1-θ)^(m-k) dν(θ)`. -/
theorem de_finetti_binary {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} [IsProbabilityMeasure P]
    {X : ℕ → Ω → Bool} (hX : ∀ n, Measurable (X n)) (h : Exchangeable X P) :
    ∃ ν : Measure ℝ, IsProbabilityMeasure ν ∧ ν (Icc 0 1)ᶜ = 0 ∧ ∀ (m : ℕ) (x : Fin m → Bool),
      P.real {ω | ∀ i : Fin m, X i ω = x i} =
        ∫ θ, θ ^ (Finset.univ.filter fun i => x i = true).card *
          (1 - θ) ^ (Finset.univ.filter fun i => x i = false).card ∂ν := by
  obtain ⟨ν, hν, hmix⟩ := de_finetti hX h
  let p : ProbabilityMeasure Bool → ℝ := fun q => (q : Measure Bool).real {true}
  have hp : Measurable p :=
    ((Measure.measurable_coe (measurableSet_singleton true)).comp measurable_subtype_coe).ennreal_toReal
  have hp01 (q) : p q ∈ Icc (0 : ℝ) 1 := ⟨measureReal_nonneg, measureReal_le_one⟩
  have hfalse (q : ProbabilityMeasure Bool) : (q : Measure Bool).real {false} = 1 - p q := by
    have h1 : ({false} : Set Bool) = {true}ᶜ := by ext b; cases b <;> simp
    rw [h1, probReal_compl_eq_one_sub (measurableSet_singleton _)]
  refine ⟨ν.map p, inferInstance, ?_, fun m x => ?_⟩
  · rw [Measure.map_apply hp measurableSet_Icc.compl]
    have : p ⁻¹' (Icc 0 1)ᶜ = ∅ := by ext q; simpa using hp01 q
    rw [this, measure_empty]
  · have h1 := hmix m (fun i => {x i}) fun i => measurableSet_singleton _
    have e1 : (⋂ i : Fin m, X i ⁻¹' {x i}) = {ω | ∀ i : Fin m, X i ω = x i} := by ext; simp
    have hc : Continuous fun θ : ℝ => θ ^ (Finset.univ.filter fun i => x i = true).card *
          (1 - θ) ^ (Finset.univ.filter fun i => x i = false).card := by fun_prop
    rw [e1] at h1
    rw [integral_map hp.aemeasurable hc.aestronglyMeasurable, measureReal_def, h1,
      integral_eq_lintegral_of_nonneg_ae]
    · congr 1
      refine lintegral_congr fun q => ?_
      have h2 : p q ^ (Finset.univ.filter fun i => x i = true).card *
          (1 - p q) ^ (Finset.univ.filter fun i => x i = false).card = ∏ i, (q : Measure Bool).real {x i} := by
        rw [← Finset.prod_filter_mul_prod_filter_not Finset.univ (fun i => x i = true)]
        congr 1
        · rw [Finset.prod_congr rfl (g := fun _ => p q), Finset.prod_const]
          intro i hi
          rw [(Finset.mem_filter.1 hi).2]
        · have e3 : (Finset.univ.filter fun i => ¬ x i = true) = Finset.univ.filter fun i => x i = false := by
            ext i; simp
          rw [e3, Finset.prod_congr rfl (g := fun _ => 1 - p q), Finset.prod_const]
          intro i hi
          rw [(Finset.mem_filter.1 hi).2, hfalse]
      rw [h2, ENNReal.ofReal_prod_of_nonneg fun i _ => measureReal_nonneg]
      exact Finset.prod_congr rfl fun i _ => (ofReal_measureReal (measure_ne_top _ _)).symm
    · exact .of_forall fun q => mul_nonneg (pow_nonneg (hp01 q).1 _) (pow_nonneg (by linarith [(hp01 q).2]) _)
    · exact (hc.measurable.comp hp).aestronglyMeasurable

end Thousand.DeFinetti
