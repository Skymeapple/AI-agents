import Undergrad.ODELinear

/-! # Differential equations of order `n + 1` (86) -/

namespace Undergrad.ODE

open Set Filter Topology Metric

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {n : ℕ}
  {F : ℝ → (Fin (n + 1) → E) → E} {J : Set ℝ}

/-- The first-order system on `(y, y', …, y⁽ⁿ⁾)` attached to `y⁽ⁿ⁺¹⁾ = F(t, y, y', …, y⁽ⁿ⁾)`. -/
def companion (F : ℝ → (Fin (n + 1) → E) → E) (t : ℝ) (x : Fin (n + 1) → E) : Fin (n + 1) → E :=
  fun i => if h : (i : ℕ) < n then x ⟨i + 1, by omega⟩ else F t x

/-- `y` solves `y⁽ⁿ⁺¹⁾ = F(t, y, y', …, y⁽ⁿ⁾)` on `J`. -/
def SolvesOrder (F : ℝ → (Fin (n + 1) → E) → E) (J : Set ℝ) (y : ℝ → E) : Prop :=
  ∀ t ∈ J, (∀ k ≤ n, DifferentiableAt ℝ (iteratedDeriv k y) t) ∧
    iteratedDeriv (n + 1) y t = F t (fun k => iteratedDeriv k y t)

/-- Entry 86, **reduction to first order**, from the equation to the system: the successive
derivatives of a solution solve the companion system. -/
theorem SolvesOrder.companion {y : ℝ → E} (h : SolvesOrder F J y) {t : ℝ} (ht : t ∈ J) :
    HasDerivAt (fun t (k : Fin (n + 1)) => iteratedDeriv k y t)
      (ODE.companion F t (fun k => iteratedDeriv k y t)) t := by
  rw [hasDerivAt_pi]
  intro i
  have h1 := ((h t ht).1 i (by omega)).hasDerivAt
  rw [← iteratedDeriv_succ] at h1
  by_cases hi : (i : ℕ) < n
  · simpa [ODE.companion, hi] using h1
  · have hi' : (i : ℕ) = n := by omega
    simp only [ODE.companion, hi, dite_false]
    rw [hi', (h t ht).2] at h1
    rw [hi']; exact h1

/-- Entry 86, **reduction to first order**, from the system to the equation: the first component of a
solution of the companion system on an open set solves the equation, and the other
components are its derivatives. -/
theorem companion_solves {x : ℝ → Fin (n + 1) → E} (hJ : IsOpen J)
    (h : ∀ t ∈ J, HasDerivAt x (ODE.companion F t (x t)) t) :
    (∀ t ∈ J, ∀ k : Fin (n + 1), iteratedDeriv k (fun t => x t 0) t = x t k) ∧
      SolvesOrder F J (fun t => x t 0) := by
  have h1 : ∀ k (hk : k < n + 1), ∀ t ∈ J, iteratedDeriv k (fun t => x t 0) t = x t ⟨k, hk⟩ := by
    intro k
    induction k with
    | zero => intro _ t _; rw [iteratedDeriv_zero]; rfl
    | succ k ih =>
      intro hk t ht
      have he : iteratedDeriv k (fun t => x t 0) =ᶠ[𝓝 t] fun t => x t ⟨k, by omega⟩ := by
        filter_upwards [hJ.mem_nhds ht] with s hs using ih (by omega) s hs
      rw [iteratedDeriv_succ, he.deriv_eq]
      have h2 := (hasDerivAt_pi.1 (h t ht)) ⟨k, by omega⟩
      have hk' : k < n := by omega
      simpa [ODE.companion, hk'] using h2.deriv
  have h3 : ∀ k (hk : k < n + 1), ∀ t ∈ J, HasDerivAt (iteratedDeriv k (fun t => x t 0))
      (ODE.companion F t (x t) ⟨k, hk⟩) t := fun k hk t ht => by
    have he : iteratedDeriv k (fun t => x t 0) =ᶠ[𝓝 t] fun t => x t ⟨k, hk⟩ := by
      filter_upwards [hJ.mem_nhds ht] with s hs using h1 k hk s hs
    exact ((hasDerivAt_pi.1 (h t ht)) ⟨k, hk⟩).congr_of_eventuallyEq he
  refine ⟨fun t ht k => h1 k k.2 t ht, fun t ht =>
    ⟨fun k hk => (h3 k (by omega) t ht).differentiableAt, ?_⟩⟩
  rw [iteratedDeriv_succ, (h3 n (by omega) t ht).deriv]
  have : (fun k : Fin (n + 1) => iteratedDeriv k (fun t => x t 0) t) = x t :=
    funext fun k => h1 k k.2 t ht
  rw [this]
  simp [ODE.companion]

/-- The companion field satisfies the hypotheses of the Cauchy-Lipschitz theorem when `F` does. -/
theorem companion_field {D : Set (ℝ × (Fin (n + 1) → E))} (hD : IsOpen D)
    (hc : ContinuousOn (Function.uncurry F) D)
    (hl : ∀ p ∈ D, ∃ ε > 0, ∃ K : NNReal, ∀ t ∈ ball p.1 ε, LipschitzOnWith K (F t) (ball p.2 ε)) :
    Field (ODE.companion F) D where
  isOpen := hD
  cont := by
    rw [continuousOn_pi]
    intro i
    by_cases hi : (i : ℕ) < n
    · simp only [Function.uncurry_def, ODE.companion, hi, dite_true]; fun_prop
    · simpa only [Function.uncurry_def, ODE.companion, hi, dite_false] using hc
  lip := fun p hp => by
    obtain ⟨ε, hε, K, hK⟩ := hl p hp
    refine ⟨ε, hε, max K 1, fun t ht => LipschitzOnWith.of_dist_le_mul fun x hx y hy => ?_⟩
    rw [dist_pi_le_iff (by positivity)]
    intro i
    by_cases hi : (i : ℕ) < n
    · simp only [ODE.companion, hi, dite_true]
      calc _ ≤ dist x y := dist_le_pi_dist x y _
        _ ≤ _ := le_mul_of_one_le_left dist_nonneg (by exact_mod_cast le_max_right K 1)
    · simp only [ODE.companion, hi, dite_false]
      exact ((hK t ht).dist_le_mul x hx y hy).trans
        (mul_le_mul_of_nonneg_right (by exact_mod_cast le_max_left K 1) dist_nonneg)

/-- Entry 86, **Cauchy-Lipschitz theorem for equations of order `n + 1`**. For `F` continuous and locally
Lipschitz in `(y, …, y⁽ⁿ⁾)` on an open set `D`, and initial data `(t₀, c) ∈ D`, there is a
solution with `y⁽ᵏ⁾(t₀) = cₖ` on an open interval `J` that extends all other solutions. -/
theorem order_exists_maximal [CompleteSpace E] {D : Set (ℝ × (Fin (n + 1) → E))} (hD : IsOpen D)
    (hc : ContinuousOn (Function.uncurry F) D)
    (hl : ∀ p ∈ D, ∃ ε > 0, ∃ K : NNReal, ∀ t ∈ ball p.1 ε, LipschitzOnWith K (F t) (ball p.2 ε))
    {t₀ : ℝ} {c : Fin (n + 1) → E} (h₀ : (t₀, c) ∈ D) :
    ∃ J y, IsOpen J ∧ J.OrdConnected ∧ t₀ ∈ J ∧ (∀ k : Fin (n + 1), iteratedDeriv k y t₀ = c k) ∧
      (∀ t ∈ J, (t, fun k : Fin (n + 1) => iteratedDeriv k y t) ∈ D) ∧ SolvesOrder F J y ∧
      ∀ J' z, IsOpen J' → J'.OrdConnected → t₀ ∈ J' →
        (∀ k : Fin (n + 1), iteratedDeriv k z t₀ = c k) →
        (∀ t ∈ J', (t, fun k : Fin (n + 1) => iteratedDeriv k z t) ∈ D) → SolvesOrder F J' z →
        J' ⊆ J ∧ EqOn z y J' := by
  obtain ⟨J, x, h⟩ := exists_maximal (companion_field hD hc hl) h₀
  obtain ⟨h1, h2⟩ := companion_solves h.1.isOpen h.1.deriv
  refine ⟨J, fun t => x t 0, h.1.isOpen, h.1.conn, h.1.mem, fun k => ?_, fun t ht => ?_, h2,
    fun J' z hJ' hc' ht' hz0 hzD hz => ?_⟩
  · rw [h1 _ h.1.mem, h.1.init]
  · rw [show (fun k : Fin (n + 1) => iteratedDeriv k (fun t => x t 0) t) = x t from
      funext fun k => h1 t ht k]
    exact h.1.graph t ht
  · obtain ⟨h3, h4⟩ := h.2 J' (fun t k => iteratedDeriv k z t)
      ⟨hJ', hc', ht', funext hz0, hzD, fun t ht => hz.companion ht⟩
    refine ⟨h3, fun t ht => ?_⟩
    have := congrFun (h4 ht) 0
    simpa using this

/-- The companion system of a linear equation is linear. -/
def companionCLM (a : Fin (n + 1) → E →L[ℝ] E) : (Fin (n + 1) → E) →L[ℝ] (Fin (n + 1) → E) :=
  ContinuousLinearMap.pi fun i => if h : (i : ℕ) < n
    then ContinuousLinearMap.proj (φ := fun _ : Fin (n + 1) => E) ⟨i + 1, by omega⟩
    else ∑ k, (a k).comp (ContinuousLinearMap.proj (φ := fun _ : Fin (n + 1) => E) k)

/-- Entry 86, **linear equations of order `n + 1`**: if the coefficients `aₖ` and `b` are continuous on
the open interval `I`, then `y⁽ⁿ⁺¹⁾ = ∑ aₖ(t) y⁽ᵏ⁾ + b(t)` has, for any initial data at `t₀ ∈ I`, a
solution on all of `I`, and it is unique there. -/
theorem order_linear [FiniteDimensional ℝ E] {I : Set ℝ} (hI : IsOpen I) (hIc : I.OrdConnected)
    {a : Fin (n + 1) → ℝ → E →L[ℝ] E} {b : ℝ → E} (ha : ∀ k, ContinuousOn (a k) I)
    (hb : ContinuousOn b I) {t₀ : ℝ} (ht₀ : t₀ ∈ I) (c : Fin (n + 1) → E) :
    ∃ y, ((∀ k : Fin (n + 1), iteratedDeriv k y t₀ = c k) ∧
        SolvesOrder (fun t x => ∑ k, a k t (x k) + b t) I y) ∧
      ∀ z, (∀ k : Fin (n + 1), iteratedDeriv k z t₀ = c k) →
        SolvesOrder (fun t x => ∑ k, a k t (x k) + b t) I z → EqOn z y I := by
  set F : ℝ → (Fin (n + 1) → E) → E := fun t x => ∑ k, a k t (x k) + b t with hF
  let A : ℝ → (Fin (n + 1) → E) →L[ℝ] (Fin (n + 1) → E) := fun t => companionCLM fun k => a k t
  let B : ℝ → Fin (n + 1) → E := fun t i => if (i : ℕ) < n then 0 else b t
  have hAB : ∀ t x, ODE.companion F t x = A t x + B t := fun t x => by
    funext i
    by_cases hi : (i : ℕ) < n
    · simp [ODE.companion, A, B, companionCLM, hi]
    · simp [ODE.companion, A, B, companionCLM, hi, hF]
  have hA : ContinuousOn A I := by
    let P : Fin (n + 1) → (Fin (n + 1) → E) →L[ℝ] E := fun k =>
      ContinuousLinearMap.proj (φ := fun _ : Fin (n + 1) => E) k
    let J : E →L[ℝ] (Fin (n + 1) → E) :=
      ContinuousLinearMap.single ℝ (fun _ : Fin (n + 1) => E) (Fin.last n)
    have hA' : A = fun t => companionCLM (fun _ : Fin (n + 1) => (0 : E →L[ℝ] E)) +
        ∑ k, J ∘L (a k t ∘L P k) := by
      funext t
      ext x i
      by_cases hi : (i : ℕ) < n
      · have hi' : i ≠ Fin.last n := fun h => by simp [h] at hi
        simp [A, J, P, companionCLM, hi, Finset.sum_apply, Pi.single_eq_of_ne hi']
      · have hi' : i = Fin.last n := Fin.ext (by simp; omega)
        subst hi'
        simp [A, J, P, companionCLM, Finset.sum_apply]
    rw [hA']
    exact continuousOn_const.add (continuousOn_finsetSum _ fun k _ =>
      continuousOn_const.clm_comp ((ha k).clm_comp continuousOn_const))
  have hB : ContinuousOn B I := by
    rw [continuousOn_pi]
    intro i
    by_cases hi : (i : ℕ) < n
    · simpa [B, hi] using continuousOn_const
    · simpa [B, hi] using hb
  obtain ⟨x, h0, h⟩ := linear_exists hI hIc hA hB ht₀ c
  obtain ⟨h1, h2⟩ := companion_solves (F := F) hI fun t ht => by rw [hAB]; exact h t ht
  refine ⟨fun t => x t 0, ⟨fun k => by rw [h1 _ ht₀, h0], h2⟩, fun z hz0 hz t ht => ?_⟩
  have h3 := linear_unique hI hIc hA hB ht₀
    (fun t ht => by have := hz.companion ht; rw [hAB] at this; exact this) h
    ((funext hz0).trans h0.symm) ht
  simpa using congrFun h3 0

end Undergrad.ODE
