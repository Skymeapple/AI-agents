/-
Machine-checked core of "the cost of remembering": Theorem 1 of paper.md, finite-state
classical case, kT = 1.

`S` is the passive system that carries the bit. `A` is everything else (hidden or
control degrees of freedom), on which nothing is assumed.  Checked with Lean 4.27.0
and Mathlib v4.27.0; see paper.md for the command.
-/
import Mathlib

open Finset Real

namespace MemoryCost

variable {S A : Type*} [Fintype S] [Fintype A]

/-- A passive channel: jump rates `k s s'` in detailed balance with a positive
equilibrium distribution `ν`. -/
structure Passive (S : Type*) [Fintype S] where
  ν : S → ℝ
  k : S → S → ℝ
  ν_pos : ∀ s, 0 < ν s
  ν_sum : ∑ s, ν s = 1
  k_nonneg : ∀ s s', 0 ≤ k s s'
  balance : ∀ s s', ν s * k s s' = ν s' * k s' s

/-- Dirichlet form of the passive channel. -/
noncomputable def Passive.dir (P : Passive S) (f : S → ℝ) : ℝ :=
  (1 / 2) * ∑ s, ∑ s', P.ν s * P.k s s' * (f s - f s') ^ 2

/-- The relaxation rate of the passive channel is at least `g` (Poincaré inequality). -/
def Passive.HasGap (P : Passive S) (g : ℝ) : Prop :=
  ∀ f : S → ℝ, ∑ s, P.ν s * f s = 0 → g * ∑ s, P.ν s * f s ^ 2 ≤ P.dir f

/-- Schnakenberg entropy production rate of the passive channel in the joint state `p`. -/
noncomputable def Passive.ep (P : Passive S) (p : S → A → ℝ) : ℝ :=
  (1 / 2) * ∑ s, ∑ s', ∑ a,
    (p s a * P.k s s' - p s' a * P.k s' s) * log ((p s a * P.k s s') / (p s' a * P.k s' s))

/-- Marginal on the passive system. -/
def marg (p : S → A → ℝ) (s : S) : ℝ := ∑ a, p s a

/-- A strictly positive joint probability distribution. -/
structure IsState (p : S → A → ℝ) : Prop where
  pos : ∀ s a, 0 < p s a
  sum : ∑ s, marg p s = 1

/-- `(a - b) ln (a / b) ≥ 4 (√a - √b)²`. -/
lemma four_sq_le (a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
    4 * (√a - √b) ^ 2 ≤ (a - b) * log (a / b) := by
  wlog h : b ≤ a generalizing a b
  · have := this b a hb ha (le_of_not_ge h)
    have e : log (b / a) = - log (a / b) := by rw [← log_inv, inv_div]
    rw [e] at this
    nlinarith
  have hu := sqrt_pos.2 ha
  have hv := sqrt_pos.2 hb
  have huv : √b ≤ √a := sqrt_le_sqrt h
  have hl : log (a / b) = 2 * log (√a / √b) := by
    rw [← sqrt_div ha.le, log_sqrt (by positivity)]; ring
  have key := le_log_one_add_of_nonneg (x := √a / √b - 1)
    (by rw [sub_nonneg, le_div_iff₀ hv]; linarith)
  have e1 : 1 + (√a / √b - 1) = √a / √b := by ring
  have e2 : 2 * (√a / √b - 1) / (√a / √b - 1 + 2) = 2 * (√a - √b) / (√a + √b) := by
    have h1 : √a / √b - 1 + 2 = (√a + √b) / √b := by field_simp; ring
    have h2 : √a / √b - 1 = (√a - √b) / √b := by field_simp
    rw [h1, h2]; field_simp
  rw [e1, e2, div_le_iff₀ (by positivity)] at key
  have ea := sq_sqrt ha.le
  have eb := sq_sqrt hb.le
  have : (a - b) = (√a - √b) * (√a + √b) := by nlinarith
  rw [hl, this]
  nlinarith [mul_le_mul_of_nonneg_left key (sub_nonneg.2 huv)]

/-- Cauchy–Schwarz for square roots of sums. -/
lemma sum_sqrt_mul_le {ι : Type*} (t : Finset ι) (x y : ι → ℝ) (hx : ∀ i, 0 ≤ x i)
    (hy : ∀ i, 0 ≤ y i) : ∑ i ∈ t, √(x i * y i) ≤ √((∑ i ∈ t, x i) * ∑ i ∈ t, y i) := by
  apply le_sqrt_of_sq_le
  have := sum_mul_sq_le_sq_mul_sq t (fun i => √(x i)) (fun i => √(y i))
  simpa [sq_sqrt, hx, hy, sqrt_mul] using this

/-- Ignoring hidden variables can only lower the square-root distance. -/
lemma coarse (x y : A → ℝ) (hx : ∀ i, 0 ≤ x i) (hy : ∀ i, 0 ≤ y i) :
    (√(∑ a, x a) - √(∑ a, y a)) ^ 2 ≤ ∑ a, (√(x a) - √(y a)) ^ 2 := by
  have h := sum_sqrt_mul_le univ x y hx hy
  have hX : 0 ≤ ∑ a, x a := sum_nonneg fun i _ => hx i
  have hY : 0 ≤ ∑ a, y a := sum_nonneg fun i _ => hy i
  have e : ∑ a, (√(x a) - √(y a)) ^ 2
      = ∑ a, x a + ∑ a, y a - 2 * ∑ a, √(x a * y a) := by
    rw [mul_sum, ← sum_add_distrib, ← sum_sub_distrib]
    refine sum_congr rfl fun a _ => ?_
    rw [sqrt_mul (hx a), sub_sq, sq_sqrt (hx a), sq_sqrt (hy a)]; ring
  rw [e, sub_sq, sq_sqrt hX, sq_sqrt hY]
  rw [sqrt_mul hX] at h
  linarith

lemma dir_nonneg (P : Passive S) (f : S → ℝ) : 0 ≤ P.dir f :=
  mul_nonneg (by norm_num) (sum_nonneg fun s _ => sum_nonneg fun s' _ =>
    mul_nonneg (mul_nonneg (P.ν_pos s).le (P.k_nonneg s s')) (sq_nonneg _))

/-- Entropy production is at least four times the Dirichlet form of `√(p(·, a)/ν)`,
summed over the hidden states `a`. -/
theorem ep_ge_sum_dir (P : Passive S) (p : S → A → ℝ) (hp : ∀ s a, 0 < p s a) :
    4 * ∑ a, P.dir (fun s => √(p s a / P.ν s)) ≤ P.ep p := by
  have e : 4 * ∑ a, P.dir (fun s => √(p s a / P.ν s)) = (1 / 2) * ∑ s, ∑ s', ∑ a,
      P.ν s * P.k s s' * (4 * (√(p s a / P.ν s) - √(p s' a / P.ν s')) ^ 2) := by
    unfold Passive.dir
    rw [← mul_sum, mul_left_comm, mul_sum]
    congr 1
    simp_rw [mul_sum]
    rw [sum_comm]
    refine sum_congr rfl fun s _ => ?_
    rw [sum_comm]
    exact sum_congr rfl fun s' _ => sum_congr rfl fun a _ => by ring
  rw [e]
  unfold Passive.ep
  refine mul_le_mul_of_nonneg_left (sum_le_sum fun s _ => sum_le_sum fun s' _ =>
    sum_le_sum fun a _ => ?_) (by norm_num)
  have hs := P.ν_pos s
  have hs' := P.ν_pos s'
  have c0 : 0 ≤ P.ν s * P.k s s' := mul_nonneg hs.le (P.k_nonneg s s')
  have h4 := four_sq_le _ _ (div_pos (hp s a) hs) (div_pos (hp s' a) hs')
  refine (mul_le_mul_of_nonneg_left h4 c0).trans (le_of_eq ?_)
  have b := P.balance s s'
  have f1 : P.ν s * P.k s s' * (p s a / P.ν s - p s' a / P.ν s')
      = p s a * P.k s s' - p s' a * P.k s' s := by
    have : P.k s' s = P.ν s * P.k s s' / P.ν s' := by rw [b]; field_simp
    rw [this]; field_simp
  rw [← mul_assoc, f1]
  rcases (P.k_nonneg s s').eq_or_lt with hk | hk
  · have : P.k s' s = 0 := by
      rw [← hk, mul_zero] at b
      exact (mul_eq_zero.1 b.symm).resolve_left hs'.ne'
    simp [← hk, this]
  · congr 2
    have : P.k s' s = P.ν s * P.k s s' / P.ν s' := by rw [b]; field_simp
    rw [this]; field_simp

/-- The same with the marginal on `S`: ignoring hidden variables can only lower the cost. -/
theorem ep_ge_dir (P : Passive S) (p : S → A → ℝ) (hp : ∀ s a, 0 < p s a) :
    4 * P.dir (fun s => √(marg p s / P.ν s)) ≤ P.ep p := by
  refine le_trans ?_ (ep_ge_sum_dir P p hp)
  refine mul_le_mul_of_nonneg_left ?_ (by norm_num)
  unfold Passive.dir
  rw [← mul_sum]
  conv_rhs => rw [sum_comm]
  refine mul_le_mul_of_nonneg_left (sum_le_sum fun s _ => ?_) (by norm_num)
  rw [sum_comm]
  refine sum_le_sum fun s' _ => ?_
  rw [← mul_sum]
  refine mul_le_mul_of_nonneg_left ?_ (mul_nonneg (P.ν_pos s).le (P.k_nonneg s s'))
  have hc := coarse (fun a => p s a / P.ν s) (fun a => p s' a / P.ν s')
    (fun a => (div_pos (hp s a) (P.ν_pos s)).le) (fun a => (div_pos (hp s' a) (P.ν_pos s')).le)
  simpa only [← sum_div] using hc

/-- Two nonnegative weights `u`, `v` on `S` cannot both be smooth: their Dirichlet forms add
up to at least `g` times (smaller total weight minus overlap). -/
theorem dir_add_ge (P : Passive S) {g : ℝ} (hg : 0 ≤ g) (hP : P.HasGap g)
    (u v : S → ℝ) (mp : ∀ s, 0 ≤ u s) (mq : ∀ s, 0 ≤ v s) :
    g * (min (∑ s, u s) (∑ s, v s) - ∑ s, √(u s * v s))
      ≤ P.dir (fun s => √(u s / P.ν s)) + P.dir (fun s => √(v s / P.ν s)) := by
  set c := ∑ s, √(u s * v s) with hc
  set f : S → ℝ := fun s => √(u s / P.ν s) with hf
  set h : S → ℝ := fun s => √(v s / P.ν s) with hh
  set α := ∑ s, P.ν s * h s with hα
  set β := ∑ s, P.ν s * f s with hβ
  have hα0 : 0 ≤ α := sum_nonneg fun s _ => mul_nonneg (P.ν_pos s).le (sqrt_nonneg _)
  have hβ0 : 0 ≤ β := sum_nonneg fun s _ => mul_nonneg (P.ν_pos s).le (sqrt_nonneg _)
  have ff : ∑ s, P.ν s * f s ^ 2 = ∑ s, u s := by
    refine sum_congr rfl fun s _ => ?_
    have := P.ν_pos s
    rw [hf]; dsimp only; rw [sq_sqrt (div_nonneg (mp s) this.le)]; field_simp
  have hh1 : ∑ s, P.ν s * h s ^ 2 = ∑ s, v s := by
    refine sum_congr rfl fun s _ => ?_
    have := P.ν_pos s
    rw [hh]; dsimp only; rw [sq_sqrt (div_nonneg (mq s) this.le)]; field_simp
  have fh : ∑ s, P.ν s * (f s * h s) = c := by
    refine sum_congr rfl fun s _ => ?_
    have n := P.ν_pos s
    rw [hf, hh]; dsimp only
    rw [← sqrt_mul (div_nonneg (mp s) n.le), div_mul_div_comm, sqrt_div (mul_nonneg (mp s) (mq s)),
      sqrt_mul_self n.le]
    field_simp
  have mean : ∑ s, P.ν s * (α * f s - β * h s) = 0 := by
    have : ∑ s, P.ν s * (α * f s - β * h s) = α * β - β * α := by
      conv_rhs => rw [hβ, mul_sum]
      rw [← hβ]
      conv_rhs => enter [2]; rw [hα, mul_sum]
      rw [← sum_sub_distrib]
      exact sum_congr rfl fun s _ => by ring
    rw [this]; ring
  have norm : ∑ s, P.ν s * (α * f s - β * h s) ^ 2 =
      α ^ 2 * ∑ s, u s + β ^ 2 * ∑ s, v s - 2 * α * β * c := by
    have : ∑ s, P.ν s * (α * f s - β * h s) ^ 2
        = α ^ 2 * ∑ s, P.ν s * f s ^ 2 + β ^ 2 * ∑ s, P.ν s * h s ^ 2
          - 2 * α * β * ∑ s, P.ν s * (f s * h s) := by
      rw [mul_sum, mul_sum, mul_sum, ← sum_add_distrib, ← sum_sub_distrib]
      exact sum_congr rfl fun s _ => by ring
    rw [this, ff, hh1, fh]
  have dirle : P.dir (fun s => α * f s - β * h s) ≤ (α ^ 2 + β ^ 2) * (P.dir f + P.dir h) := by
    unfold Passive.dir
    rw [← mul_add (1 / 2 : ℝ), mul_left_comm, ← sum_add_distrib, mul_sum _ _ (α ^ 2 + β ^ 2)]
    have half : (0 : ℝ) ≤ 1 / 2 := by norm_num
    refine mul_le_mul_of_nonneg_left (sum_le_sum fun s _ => ?_) half
    rw [← sum_add_distrib, mul_sum]
    refine sum_le_sum fun s' _ => ?_
    have c0 := mul_nonneg (P.ν_pos s).le (P.k_nonneg s s')
    have := mul_nonneg c0 (sq_nonneg (β * (f s - f s') + α * (h s - h s')))
    linear_combination this
  have gap := hP _ mean
  rw [norm] at gap
  have c0 : 0 ≤ c := sum_nonneg fun s _ => sqrt_nonneg _
  have d0 := add_nonneg (dir_nonneg P f) (dir_nonneg P h)
  rcases (add_nonneg (sq_nonneg α) (sq_nonneg β)).eq_or_lt with h0 | h0
  · -- both vanish only if `u = v = 0`
    have b0 : β = 0 := by nlinarith [sq_nonneg α, sq_nonneg β]
    have z := (sum_eq_zero_iff_of_nonneg
      (fun s _ => mul_nonneg (P.ν_pos s).le (sqrt_nonneg _))).1 (hβ ▸ b0)
    have u0 : ∑ s, u s = 0 := by
      rw [← ff]
      refine sum_eq_zero fun s hs => ?_
      have := (mul_eq_zero.1 (z s hs)).resolve_left (P.ν_pos s).ne'
      have fs : f s = 0 := this
      rw [fs]; ring
    have := min_le_left (∑ s, u s) (∑ s, v s)
    nlinarith
  · have m1 := mul_le_mul_of_nonneg_left (min_le_left (∑ s, u s) (∑ s, v s)) (sq_nonneg α)
    have m2 := mul_le_mul_of_nonneg_left (min_le_right (∑ s, u s) (∑ s, v s)) (sq_nonneg β)
    have m3 := mul_nonneg c0 (sq_nonneg (α - β))
    have low : (α ^ 2 + β ^ 2) * (g * (min (∑ s, u s) (∑ s, v s) - c))
        ≤ (α ^ 2 + β ^ 2) * (P.dir f + P.dir h) := by
      have : (α ^ 2 + β ^ 2) * (min (∑ s, u s) (∑ s, v s) - c)
          ≤ α ^ 2 * ∑ s, u s + β ^ 2 * ∑ s, v s - 2 * α * β * c := by nlinarith
      have := mul_le_mul_of_nonneg_left this hg
      linarith
    exact le_of_mul_le_mul_left low h0

/-- **Instantaneous bound.** For any two joint states, whatever drives them, the passive
channel dissipates in total at least `4 g (1 - c)`, with `c` the overlap of the marginals. -/
theorem ep_add_ge (P : Passive S) {g : ℝ} (hg : 0 ≤ g) (hP : P.HasGap g)
    (p q : S → A → ℝ) (hp : IsState p) (hq : IsState q) :
    4 * g * (1 - ∑ s, √(marg p s * marg q s)) ≤ P.ep p + P.ep q := by
  have d := dir_add_ge P hg hP (marg p) (marg q)
    (fun s => sum_nonneg fun a _ => (hp.pos s a).le) (fun s => sum_nonneg fun a _ => (hq.pos s a).le)
  rw [hp.sum, hq.sum, min_self] at d
  linarith [ep_ge_dir P p hp.pos, ep_ge_dir P q hq.pos]

/-- **Instantaneous bound with a helpful controller.** Here the overlap is that of the joint
states, and the price is reduced by what the hidden part alone knows about the bit. -/
theorem ep_add_ge_joint (P : Passive S) {g : ℝ} (hg : 0 ≤ g) (hP : P.HasGap g)
    (p q : S → A → ℝ) (hp : IsState p) (hq : IsState q) :
    4 * g * (∑ a, min (∑ s, p s a) (∑ s, q s a) - ∑ x : S × A, √(p x.1 x.2 * q x.1 x.2))
      ≤ P.ep p + P.ep q := by
  have d : ∀ a, _ := fun a => dir_add_ge P hg hP (fun s => p s a) (fun s => q s a)
    (fun s => (hp.pos s a).le) (fun s => (hq.pos s a).le)
  have e := sum_le_sum fun a (_ : a ∈ univ) => d a
  rw [← mul_sum, sum_sub_distrib, sum_add_distrib] at e
  rw [Fintype.sum_prod_type_right]
  linarith [ep_ge_sum_dir P p hp.pos, ep_ge_sum_dir P q hq.pos]

/-- If some yes/no reading of `S` tells the two states apart with mean error at most
`ε ≤ 1/2`, then their overlap is at most `2 √(ε (1 - ε))`. -/
theorem overlap_le (μ μ' : S → ℝ) (h0 : ∀ s, 0 ≤ μ s) (h1 : ∀ s, 0 ≤ μ' s)
    (s0 : ∑ s, μ s = 1) (s1 : ∑ s, μ' s = 1) (D : Finset S) [DecidableEq S] {ε : ℝ}
    (hε : ε ≤ 1 / 2) (herr : ((∑ s ∈ Dᶜ, μ s) + ∑ s ∈ D, μ' s) / 2 ≤ ε) :
    ∑ s, √(μ s * μ' s) ≤ 2 * √(ε * (1 - ε)) := by
  have t0 := sum_add_sum_compl D μ
  have t1 := sum_add_sum_compl D μ'
  have tc := sum_add_sum_compl D (fun s => √(μ s * μ' s))
  have l1 := sum_sqrt_mul_le D μ μ' h0 h1
  have l2 := sum_sqrt_mul_le Dᶜ μ μ' h0 h1
  have p1 : 0 ≤ ∑ s ∈ D, μ s := sum_nonneg fun s _ => h0 s
  have p2 : 0 ≤ ∑ s ∈ D, μ' s := sum_nonneg fun s _ => h1 s
  have p3 : 0 ≤ ∑ s ∈ Dᶜ, μ s := sum_nonneg fun s _ => h0 s
  have p4 : 0 ≤ ∑ s ∈ Dᶜ, μ' s := sum_nonneg fun s _ => h1 s
  set a := ∑ s ∈ D, μ s
  set b := ∑ s ∈ D, μ' s
  have ea : ∑ s ∈ Dᶜ, μ s = 1 - a := by linarith
  have eb : ∑ s ∈ Dᶜ, μ' s = 1 - b := by linarith
  rw [ea] at l2 p3 herr
  rw [eb] at l2 p4
  rw [← tc]
  have q1 := sq_sqrt (mul_nonneg p1 p2)
  have q2 := sq_sqrt (mul_nonneg p3 p4)
  have cross : 2 * (√(a * b) * √((1 - a) * (1 - b))) ≤ a * (1 - a) + b * (1 - b) := by
    rw [← sqrt_mul (mul_nonneg p1 p2),
      show a * b * ((1 - a) * (1 - b)) = (a * (1 - a)) * (b * (1 - b)) by ring,
      sqrt_mul (mul_nonneg p1 p3)]
    have := two_mul_le_add_sq (√(a * (1 - a))) (√(b * (1 - b)))
    rw [sq_sqrt (mul_nonneg p1 p3), sq_sqrt (mul_nonneg p2 p4)] at this
    linarith
  have sqb : (√(a * b) + √((1 - a) * (1 - b))) ^ 2 ≤ 4 * (ε * (1 - ε)) := by
    have hab : 1 - 2 * ε ≤ a - b := by linarith
    nlinarith
  have hnn := (sq_nonneg (√(a * b) + √((1 - a) * (1 - b)))).trans sqb
  have : √(a * b) + √((1 - a) * (1 - b)) ≤ √(4 * (ε * (1 - ε))) := le_sqrt_of_sq_le sqb
  have e4 : √(4 * (ε * (1 - ε))) = 2 * √(ε * (1 - ε)) := by
    rw [sqrt_mul (by norm_num : (0 : ℝ) ≤ 4), show (4 : ℝ) = 2 ^ 2 by norm_num,
      sqrt_sq (by norm_num : (0 : ℝ) ≤ 2)]
  rw [e4] at this
  linarith

/-- **Main theorem.** Two histories (the stored bit is 0 or 1) over `[0, T]`, arbitrary in
time.  `σ₀`, `σ₁` are the total entropy production rates, assumed only to be at least that
of the passive channel (all other channels obey the second law).  If at every time the bit
can be read from `S` with mean error at most `ε`, then the average of the two total
dissipations is at least `2 g T (1 - 2 √(ε (1 - ε)))`. -/
theorem cost_of_remembering (P : Passive S) [DecidableEq S] {g ε T : ℝ} (hg : 0 ≤ g)
    (hP : P.HasGap g) (hT : 0 ≤ T) (hε : ε ≤ 1 / 2)
    (p₀ p₁ : ℝ → S → A → ℝ) (h₀ : ∀ t, IsState (p₀ t)) (h₁ : ∀ t, IsState (p₁ t))
    (D : ℝ → Finset S)
    (herr : ∀ t, ((∑ s ∈ (D t)ᶜ, marg (p₀ t) s) + ∑ s ∈ D t, marg (p₁ t) s) / 2 ≤ ε)
    (σ₀ σ₁ : ℝ → ℝ) (hσ₀ : ∀ t, P.ep (p₀ t) ≤ σ₀ t) (hσ₁ : ∀ t, P.ep (p₁ t) ≤ σ₁ t)
    (i₀ : IntervalIntegrable σ₀ MeasureTheory.volume 0 T)
    (i₁ : IntervalIntegrable σ₁ MeasureTheory.volume 0 T) :
    2 * g * T * (1 - 2 * √(ε * (1 - ε)))
      ≤ ((∫ t in (0 : ℝ)..T, σ₀ t) + ∫ t in (0 : ℝ)..T, σ₁ t) / 2 := by
  have pt : ∀ t, 4 * g * (1 - 2 * √(ε * (1 - ε))) ≤ σ₀ t + σ₁ t := fun t => by
    have a := ep_add_ge P hg hP _ _ (h₀ t) (h₁ t)
    have b := overlap_le (marg (p₀ t)) (marg (p₁ t))
      (fun s => sum_nonneg fun a _ => ((h₀ t).pos s a).le)
      (fun s => sum_nonneg fun a _ => ((h₁ t).pos s a).le) (h₀ t).sum (h₁ t).sum (D t) hε (herr t)
    have := mul_le_mul_of_nonneg_left b (by linarith : (0 : ℝ) ≤ 4 * g)
    linarith [hσ₀ t, hσ₁ t]
  have m := intervalIntegral.integral_mono_on hT
    (intervalIntegrable_const (c := 4 * g * (1 - 2 * √(ε * (1 - ε))))) (i₀.add i₁)
    (fun t _ => pt t)
  rw [intervalIntegral.integral_add i₀ i₁, intervalIntegral.integral_const, smul_eq_mul] at m
  linarith

/-- If no guess from the hidden part alone has mean error below `εA`, the two hidden marginals
share at least `2 εA` of their weight. -/
lemma blind_le [DecidableEq A] {εA : ℝ} (p q : S → A → ℝ) (hblind : ∀ B : Finset A,
    εA ≤ ((∑ a ∈ Bᶜ, ∑ s, p s a) + ∑ a ∈ B, ∑ s, q s a) / 2) :
    2 * εA ≤ ∑ a, min (∑ s, p s a) (∑ s, q s a) := by
  have hb := hblind (univ.filter fun a => ∑ s, q s a ≤ ∑ s, p s a)
  have e : ∑ a, min (∑ s, p s a) (∑ s, q s a)
      = (∑ a ∈ (univ.filter fun a => ∑ s, q s a ≤ ∑ s, p s a)ᶜ, ∑ s, p s a)
        + ∑ a ∈ univ.filter (fun a => ∑ s, q s a ≤ ∑ s, p s a), ∑ s, q s a := by
    rw [← sum_compl_add_sum (univ.filter fun a => ∑ s, q s a ≤ ∑ s, p s a)]
    congr 1
    · refine sum_congr rfl fun a ha => min_eq_left ?_
      simp only [mem_compl, mem_filter, mem_univ, true_and, not_le] at ha
      exact ha.le
    · refine sum_congr rfl fun a ha => min_eq_right ?_
      simpa using ha
  rw [e]; linarith

/-- **Main theorem, helpful controller.** Now the bit only has to be readable, with mean error
at most `ε`, from `S` and the hidden part together, for instance when a noise-free controller
logs corrections instead of applying them.  If the hidden part alone cannot guess the bit with
mean error below `εA`, the average dissipation is at least
`2 g T (2 εA - 2 √(ε (1 - ε)))`; a controller that knows nothing has `εA = 1/2`. -/
theorem cost_of_remembering_joint (P : Passive S) [DecidableEq S] [DecidableEq A]
    {g ε εA T : ℝ} (hg : 0 ≤ g) (hP : P.HasGap g) (hT : 0 ≤ T) (hε : ε ≤ 1 / 2)
    (p₀ p₁ : ℝ → S → A → ℝ) (h₀ : ∀ t, IsState (p₀ t)) (h₁ : ∀ t, IsState (p₁ t))
    (D : ℝ → Finset (S × A))
    (herr : ∀ t, ((∑ x ∈ (D t)ᶜ, p₀ t x.1 x.2) + ∑ x ∈ D t, p₁ t x.1 x.2) / 2 ≤ ε)
    (hblind : ∀ t, ∀ B : Finset A,
      εA ≤ ((∑ a ∈ Bᶜ, ∑ s, p₀ t s a) + ∑ a ∈ B, ∑ s, p₁ t s a) / 2)
    (σ₀ σ₁ : ℝ → ℝ) (hσ₀ : ∀ t, P.ep (p₀ t) ≤ σ₀ t) (hσ₁ : ∀ t, P.ep (p₁ t) ≤ σ₁ t)
    (i₀ : IntervalIntegrable σ₀ MeasureTheory.volume 0 T)
    (i₁ : IntervalIntegrable σ₁ MeasureTheory.volume 0 T) :
    2 * g * T * (2 * εA - 2 * √(ε * (1 - ε)))
      ≤ ((∫ t in (0 : ℝ)..T, σ₀ t) + ∫ t in (0 : ℝ)..T, σ₁ t) / 2 := by
  have pt : ∀ t, 4 * g * (2 * εA - 2 * √(ε * (1 - ε))) ≤ σ₀ t + σ₁ t := fun t => by
    have a := ep_add_ge_joint P hg hP _ _ (h₀ t) (h₁ t)
    have b := overlap_le (fun x : S × A => p₀ t x.1 x.2) (fun x : S × A => p₁ t x.1 x.2)
      (fun x => ((h₀ t).pos _ _).le) (fun x => ((h₁ t).pos _ _).le)
      (by rw [Fintype.sum_prod_type]; exact (h₀ t).sum)
      (by rw [Fintype.sum_prod_type]; exact (h₁ t).sum) (D t) hε (herr t)
    have m := blind_le (p₀ t) (p₁ t) (hblind t)
    have := mul_le_mul_of_nonneg_left (sub_le_sub m b) (by linarith : (0 : ℝ) ≤ 4 * g)
    linarith [hσ₀ t, hσ₁ t]
  have m := intervalIntegral.integral_mono_on hT
    (intervalIntegrable_const (c := 4 * g * (2 * εA - 2 * √(ε * (1 - ε))))) (i₀.add i₁)
    (fun t _ => pt t)
  rw [intervalIntegral.integral_add i₀ i₁, intervalIntegral.integral_const, smul_eq_mul] at m
  linarith

/-- Entropy production of the jumps of `S` when the hidden state `a` sets the whole energy
landscape: for each `a` the rates are in detailed balance with their own equilibrium. Repair by
changing levels or barriers acts through these same thermal jumps. -/
noncomputable def epControlled (P : A → Passive S) (p : S → A → ℝ) : ℝ :=
  ∑ a, (P a).ep fun s (_ : Unit) => p s a

/-- **Shared heat bath.** As `cost_of_remembering_joint`, but the rates of `S` may depend in any
way on time and on the controller state `a`; `g` is a relaxation rate valid for every frozen
controller state. Nothing is assumed about separate repair channels. -/
theorem cost_of_remembering_shared_bath (P : ℝ → A → Passive S) [DecidableEq S] [DecidableEq A]
    {g ε εA T : ℝ} (hg : 0 ≤ g) (hP : ∀ t a, (P t a).HasGap g) (hT : 0 ≤ T) (hε : ε ≤ 1 / 2)
    (p₀ p₁ : ℝ → S → A → ℝ) (h₀ : ∀ t, IsState (p₀ t)) (h₁ : ∀ t, IsState (p₁ t))
    (D : ℝ → Finset (S × A))
    (herr : ∀ t, ((∑ x ∈ (D t)ᶜ, p₀ t x.1 x.2) + ∑ x ∈ D t, p₁ t x.1 x.2) / 2 ≤ ε)
    (hblind : ∀ t, ∀ B : Finset A,
      εA ≤ ((∑ a ∈ Bᶜ, ∑ s, p₀ t s a) + ∑ a ∈ B, ∑ s, p₁ t s a) / 2)
    (σ₀ σ₁ : ℝ → ℝ) (hσ₀ : ∀ t, epControlled (P t) (p₀ t) ≤ σ₀ t)
    (hσ₁ : ∀ t, epControlled (P t) (p₁ t) ≤ σ₁ t)
    (i₀ : IntervalIntegrable σ₀ MeasureTheory.volume 0 T)
    (i₁ : IntervalIntegrable σ₁ MeasureTheory.volume 0 T) :
    2 * g * T * (2 * εA - 2 * √(ε * (1 - ε)))
      ≤ ((∫ t in (0 : ℝ)..T, σ₀ t) + ∫ t in (0 : ℝ)..T, σ₁ t) / 2 := by
  have pt : ∀ t, 4 * g * (2 * εA - 2 * √(ε * (1 - ε))) ≤ σ₀ t + σ₁ t := fun t => by
    have one : ∀ a, 4 * (g * (min (∑ s, p₀ t s a) (∑ s, p₁ t s a) - ∑ s, √(p₀ t s a * p₁ t s a)))
        ≤ (P t a).ep (fun s (_ : Unit) => p₀ t s a) + (P t a).ep (fun s (_ : Unit) => p₁ t s a) :=
      fun a => by
        have d := dir_add_ge (P t a) hg (hP t a) (fun s => p₀ t s a) (fun s => p₁ t s a)
          (fun s => ((h₀ t).pos s a).le) (fun s => ((h₁ t).pos s a).le)
        have e₀ := ep_ge_sum_dir (P t a) (fun s (_ : Unit) => p₀ t s a) fun s _ => (h₀ t).pos s a
        have e₁ := ep_ge_sum_dir (P t a) (fun s (_ : Unit) => p₁ t s a) fun s _ => (h₁ t).pos s a
        simp only [univ_unique, sum_singleton] at e₀ e₁
        linarith
    have a := sum_le_sum fun a (_ : a ∈ univ) => one a
    rw [← mul_sum, ← mul_sum, sum_sub_distrib, sum_add_distrib] at a
    have b := overlap_le (fun x : S × A => p₀ t x.1 x.2) (fun x : S × A => p₁ t x.1 x.2)
      (fun x => ((h₀ t).pos _ _).le) (fun x => ((h₁ t).pos _ _).le)
      (by rw [Fintype.sum_prod_type]; exact (h₀ t).sum)
      (by rw [Fintype.sum_prod_type]; exact (h₁ t).sum) (D t) hε (herr t)
    rw [Fintype.sum_prod_type_right] at b
    have m := blind_le (p₀ t) (p₁ t) (hblind t)
    have := mul_le_mul_of_nonneg_left (sub_le_sub m b) (by linarith : (0 : ℝ) ≤ 4 * g)
    have u₀ := hσ₀ t
    have u₁ := hσ₁ t
    unfold epControlled at u₀ u₁
    linarith
  have m := intervalIntegral.integral_mono_on hT
    (intervalIntegrable_const (c := 4 * g * (2 * εA - 2 * √(ε * (1 - ε))))) (i₀.add i₁)
    (fun t _ => pt t)
  rw [intervalIntegral.integral_add i₀ i₁, intervalIntegral.integral_const, smul_eq_mul] at m
  linarith

/-! ### Many noisy parts, no detailed balance -/

/-- Arbitrary jump rates with a positive stationary distribution `ν`; detailed balance is not
assumed. A jump and its reverse are both possible or both impossible (otherwise the entropy
production is infinite). -/
structure Channel (S : Type*) [Fintype S] where
  ν : S → ℝ
  k : S → S → ℝ
  ν_pos : ∀ s, 0 < ν s
  k_nonneg : ∀ s s', 0 ≤ k s s'
  stat : ∀ s, ∑ s', ν s * k s s' = ∑ s', ν s' * k s' s
  both : ∀ s s', k s s' = 0 → k s' s = 0

noncomputable def Channel.dir (P : Channel S) (f : S → ℝ) : ℝ :=
  (1 / 2) * ∑ s, ∑ s', P.ν s * P.k s s' * (f s - f s') ^ 2

def Channel.HasGap (P : Channel S) (g : ℝ) : Prop :=
  ∀ f : S → ℝ, ∑ s, P.ν s * f s = 0 → g * ∑ s, P.ν s * f s ^ 2 ≤ P.dir f

/-- Schnakenberg entropy production rate. -/
noncomputable def Channel.ep (P : Channel S) (p : S → ℝ) : ℝ :=
  (1 / 2) * ∑ s, ∑ s',
    (p s * P.k s s' - p s' * P.k s' s) * log ((p s * P.k s s') / (p s' * P.k s' s))

/-- Lemma 1 without detailed balance, with the same constant 4. -/
theorem Channel.ep_ge_dir (P : Channel S) (p : S → ℝ) (hp : ∀ s, 0 < p s) :
    4 * P.dir (fun s => √(p s / P.ν s)) ≤ P.ep p := by
  set f : S → ℝ := fun s => √(p s / P.ν s) with hf
  have f0 : ∀ s, 0 ≤ f s := fun s => sqrt_nonneg _
  have pf : ∀ s, p s = P.ν s * f s ^ 2 := fun s => by
    have := P.ν_pos s
    rw [hf]; dsimp only; rw [sq_sqrt (div_nonneg (hp s).le this.le)]; field_simp
  set B : S → S → ℝ := fun s s' => P.ν s * P.k s s' with hB
  have B0 : ∀ s s', 0 ≤ B s s' := fun s s' => mul_nonneg (P.ν_pos s).le (P.k_nonneg s s')
  -- each edge
  have edge : ∀ s s', 4 * (B s s' * f s ^ 2 + B s' s * f s' ^ 2
      - (B s s' + B s' s) * (f s * f s')) ≤
      (p s * P.k s s' - p s' * P.k s' s) * log ((p s * P.k s s') / (p s' * P.k s' s)) := by
    intro s s'
    have e1 : p s * P.k s s' = B s s' * f s ^ 2 := by rw [pf s]; ring
    have e2 : p s' * P.k s' s = B s' s * f s' ^ 2 := by rw [pf s']; ring
    rcases (P.k_nonneg s s').eq_or_lt with h | h
    · have h' := P.both s s' h.symm
      simp [hB, ← h, h']
    · have h' : 0 < P.k s' s := lt_of_le_of_ne (P.k_nonneg s' s)
        fun z => h.ne' (P.both s' s z.symm)
      have x0 := mul_pos (hp s) h
      have y0 := mul_pos (hp s') h'
      refine le_trans ?_ (four_sq_le _ _ x0 y0)
      have am : √(p s * P.k s s') * √(p s' * P.k s' s)
          ≤ (B s s' + B s' s) / 2 * (f s * f s') := by
        rw [e1, e2, sqrt_mul (B0 _ _), sqrt_mul (B0 _ _), sqrt_sq (f0 _), sqrt_sq (f0 _)]
        have := two_mul_le_add_sq (√(B s s')) (√(B s' s))
        rw [sq_sqrt (B0 _ _), sq_sqrt (B0 _ _)] at this
        have := mul_le_mul_of_nonneg_right this (mul_nonneg (f0 s) (f0 s'))
        linarith
      rw [sub_sq, sq_sqrt x0.le, sq_sqrt y0.le]
      linarith
  have tot := sum_le_sum fun s (_ : s ∈ univ) => sum_le_sum fun s' (_ : s' ∈ univ) => edge s s'
  have out : ∑ s, ∑ s', B s' s * f s ^ 2 = ∑ s, ∑ s', B s s' * f s ^ 2 := by
    refine sum_congr rfl fun s _ => ?_
    rw [← sum_mul, ← sum_mul]
    congr 1
    exact (P.stat s).symm
  have sw : ∑ s, ∑ s', B s' s * f s' ^ 2 = ∑ s, ∑ s', B s s' * f s ^ 2 := sum_comm
  have sw2 : ∑ s, ∑ s', B s s' * f s' ^ 2 = ∑ s, ∑ s', B s s' * f s ^ 2 := by
    rw [sum_comm]; exact out
  have sw3 : ∑ s, ∑ s', B s' s * (f s * f s') = ∑ s, ∑ s', B s s' * (f s * f s') := by
    rw [sum_comm]
    exact sum_congr rfl fun s _ => sum_congr rfl fun s' _ => by ring
  have lhs : ∑ s, ∑ s', 4 * (B s s' * f s ^ 2 + B s' s * f s' ^ 2
      - (B s s' + B s' s) * (f s * f s')) = 8 * P.dir f := by
    have a : ∑ s, ∑ s', 4 * (B s s' * f s ^ 2 + B s' s * f s' ^ 2
        - (B s s' + B s' s) * (f s * f s')) = 4 * (∑ s, ∑ s', B s s' * f s ^ 2
        + ∑ s, ∑ s', B s' s * f s' ^ 2 - ∑ s, ∑ s', B s s' * (f s * f s')
        - ∑ s, ∑ s', B s' s * (f s * f s')) := by
      simp only [mul_sum, ← sum_add_distrib, ← sum_sub_distrib]
      exact sum_congr rfl fun s _ => sum_congr rfl fun s' _ => by ring
    have b : P.dir f = (1 / 2) * (∑ s, ∑ s', B s s' * f s ^ 2
        + ∑ s, ∑ s', B s s' * f s' ^ 2 - 2 * ∑ s, ∑ s', B s s' * (f s * f s')) := by
      unfold Channel.dir
      congr 1
      simp only [mul_sum, ← sum_add_distrib, ← sum_sub_distrib]
      exact sum_congr rfl fun s _ => sum_congr rfl fun s' _ => by simp only [hB]; ring
    rw [a, b, sw, sw2, sw3]; ring
  rw [lhs] at tot
  unfold Channel.ep
  linarith

lemma quad_low {α β c e m M : ℝ} (hα : 0 < α) (hβ : 0 < β) (e0 : 0 ≤ e) (em : e ≤ m)
    (hM : m ≤ M) (cle : c ≤ √(e * (m + M - e))) :
    (α ^ 2 + β ^ 2) * (m - √(e * (2 * m - e))) ≤ α ^ 2 * m + β ^ 2 * M - 2 * α * β * c := by
  set r := √(e * (2 * m - e)) with hr
  have r0 : 0 ≤ r := sqrt_nonneg _
  have r2 : r ^ 2 = e * (2 * m - e) := sq_sqrt (mul_nonneg e0 (by linarith))
  have er : e ≤ r := le_sqrt_of_sq_le (by nlinarith)
  have d0 : 0 ≤ M - m := by linarith
  have cr : c ≤ √r * √(r + (M - m)) := by
    rw [← sqrt_mul r0]
    refine cle.trans (sqrt_le_sqrt ?_)
    nlinarith [mul_le_mul_of_nonneg_right er d0]
  have s1 := sq_sqrt r0
  have s2 := sq_sqrt (add_nonneg r0 d0)
  have k := sq_nonneg (α * √r - β * √(r + (M - m)))
  have k2 := mul_le_mul_of_nonneg_left cr (mul_pos hα hβ).le
  have k3 : (α * √r - β * √(r + (M - m))) ^ 2
      = α ^ 2 * r + β ^ 2 * (r + (M - m)) - 2 * (α * β * (√r * √(r + (M - m)))) := by
    rw [sub_sq, mul_pow, mul_pow, s1, s2]; ring
  rw [k3] at k
  linarith

/-- Sharp form of Lemma 2, in terms of guessing: `m` is the smaller weight and `e = ∑ min (u, v)`.
The bound is positive as soon as looking at `S` improves the guess (`e < m`). -/
theorem Channel.dir_add_ge (P : Channel S) {g : ℝ} (hg : 0 ≤ g) (hP : P.HasGap g)
    (u v : S → ℝ) (hu : ∀ s, 0 < u s) (hv : ∀ s, 0 < v s) [Nonempty S]
    (huv : ∑ s, u s ≤ ∑ s, v s) :
    g * (∑ s, u s - √((∑ s, min (u s) (v s)) * (2 * ∑ s, u s - ∑ s, min (u s) (v s))))
      ≤ P.dir (fun s => √(u s / P.ν s)) + P.dir (fun s => √(v s / P.ν s)) := by
  set m := ∑ s, u s with hm
  set M := ∑ s, v s with hM
  set e := ∑ s, min (u s) (v s) with he
  set c := ∑ s, √(u s * v s) with hc
  set f : S → ℝ := fun s => √(u s / P.ν s) with hf
  set h : S → ℝ := fun s => √(v s / P.ν s) with hh
  set α := ∑ s, P.ν s * h s with hα
  set β := ∑ s, P.ν s * f s with hβ
  have hα0 : 0 < α := sum_pos (fun s _ => mul_pos (P.ν_pos s)
    (sqrt_pos.2 (div_pos (hv s) (P.ν_pos s)))) univ_nonempty
  have hβ0 : 0 < β := sum_pos (fun s _ => mul_pos (P.ν_pos s)
    (sqrt_pos.2 (div_pos (hu s) (P.ν_pos s)))) univ_nonempty
  have e0 : 0 ≤ e := sum_nonneg fun s _ => le_min (hu s).le (hv s).le
  have em : e ≤ m := sum_le_sum fun s _ => min_le_left _ _
  have maxsum : ∑ s, max (u s) (v s) = m + M - e := by
    rw [hm, hM, he, ← sum_add_distrib, ← sum_sub_distrib]
    exact sum_congr rfl fun s _ => by linarith [min_add_max (u s) (v s)]
  have cle : c ≤ √(e * (m + M - e)) := by
    have := sum_sqrt_mul_le univ (fun s => min (u s) (v s)) (fun s => max (u s) (v s))
      (fun s => le_min (hu s).le (hv s).le) (fun s => le_max_of_le_left (hu s).le)
    simp only [min_mul_max] at this
    rwa [maxsum] at this
  have ff : ∑ s, P.ν s * f s ^ 2 = m := by
    refine sum_congr rfl fun s _ => ?_
    have := P.ν_pos s
    rw [hf]; dsimp only; rw [sq_sqrt (div_nonneg (hu s).le this.le)]; field_simp
  have hh1 : ∑ s, P.ν s * h s ^ 2 = M := by
    refine sum_congr rfl fun s _ => ?_
    have := P.ν_pos s
    rw [hh]; dsimp only; rw [sq_sqrt (div_nonneg (hv s).le this.le)]; field_simp
  have fh : ∑ s, P.ν s * (f s * h s) = c := by
    refine sum_congr rfl fun s _ => ?_
    have n := P.ν_pos s
    rw [hf, hh]; dsimp only
    rw [← sqrt_mul (div_nonneg (hu s).le n.le), div_mul_div_comm,
      sqrt_div (mul_nonneg (hu s).le (hv s).le), sqrt_mul_self n.le]
    field_simp
  have mean : ∑ s, P.ν s * (α * f s - β * h s) = 0 := by
    have : ∑ s, P.ν s * (α * f s - β * h s)
        = α * ∑ s, P.ν s * f s - β * ∑ s, P.ν s * h s := by
      rw [mul_sum, mul_sum, ← sum_sub_distrib]
      exact sum_congr rfl fun s _ => by ring
    rw [this, ← hα, ← hβ]; ring
  have norm : ∑ s, P.ν s * (α * f s - β * h s) ^ 2 = α ^ 2 * m + β ^ 2 * M - 2 * α * β * c := by
    have : ∑ s, P.ν s * (α * f s - β * h s) ^ 2
        = α ^ 2 * ∑ s, P.ν s * f s ^ 2 + β ^ 2 * ∑ s, P.ν s * h s ^ 2
          - 2 * α * β * ∑ s, P.ν s * (f s * h s) := by
      rw [mul_sum, mul_sum, mul_sum, ← sum_add_distrib, ← sum_sub_distrib]
      exact sum_congr rfl fun s _ => by ring
    rw [this, ff, hh1, fh]
  have dirle : P.dir (fun s => α * f s - β * h s) ≤ (α ^ 2 + β ^ 2) * (P.dir f + P.dir h) := by
    unfold Channel.dir
    rw [← mul_add (1 / 2 : ℝ), mul_left_comm, ← sum_add_distrib, mul_sum _ _ (α ^ 2 + β ^ 2)]
    have half : (0 : ℝ) ≤ 1 / 2 := by norm_num
    refine mul_le_mul_of_nonneg_left (sum_le_sum fun s _ => ?_) half
    rw [← sum_add_distrib, mul_sum]
    refine sum_le_sum fun s' _ => ?_
    have c0 := mul_nonneg (P.ν_pos s).le (P.k_nonneg s s')
    have := mul_nonneg c0 (sq_nonneg (β * (f s - f s') + α * (h s - h s')))
    linear_combination this
  have gap := hP _ mean
  rw [norm] at gap
  have quad := quad_low hα0 hβ0 e0 em huv cle
  have low := mul_le_mul_of_nonneg_left quad hg
  have pos : 0 < α ^ 2 + β ^ 2 := by positivity
  refine le_of_mul_le_mul_left ?_ pos
  refine le_trans (le_of_eq ?_) (low.trans (gap.trans dirle))
  ring

/-- Least mean error when the stored bit is guessed from a variable with laws `p`, `q`. -/
noncomputable def guess {Ω : Type*} [Fintype Ω] (p q : Ω → ℝ) : ℝ := (∑ x, min (p x) (q x)) / 2

/-- One part `S`, whose rates depend in any way on the state `a` of everything else. -/
theorem part_cost [Nonempty S] (P : A → Channel S) {g : ℝ} (hg : 0 ≤ g)
    (hP : ∀ a, (P a).HasGap g) (p q : S × A → ℝ) (hp : ∀ x, 0 < p x) (hq : ∀ x, 0 < q x) :
    4 * g * (guess (fun a => ∑ s, p (s, a)) (fun a => ∑ s, q (s, a))
        - √(guess p q * (2 * guess (fun a => ∑ s, p (s, a)) (fun a => ∑ s, q (s, a)) - guess p q)))
      ≤ ((∑ a, (P a).ep fun s => p (s, a)) + ∑ a, (P a).ep fun s => q (s, a)) / 2 := by
  set m : A → ℝ := fun a => min (∑ s, p (s, a)) (∑ s, q (s, a)) with hm
  set e : A → ℝ := fun a => ∑ s, min (p (s, a)) (q (s, a)) with he
  have e0 : ∀ a, 0 ≤ e a := fun a => sum_nonneg fun s _ => le_min (hp _).le (hq _).le
  have em : ∀ a, e a ≤ m a := fun a => le_min (sum_le_sum fun s _ => min_le_left _ _)
    (sum_le_sum fun s _ => min_le_right _ _)
  have one : ∀ a, 4 * (g * (m a - √(e a * (2 * m a - e a))))
      ≤ (P a).ep (fun s => p (s, a)) + (P a).ep fun s => q (s, a) := fun a => by
    have x := (P a).ep_ge_dir (fun s => p (s, a)) fun s => hp _
    have y := (P a).ep_ge_dir (fun s => q (s, a)) fun s => hq _
    rcases le_total (∑ s, p (s, a)) (∑ s, q (s, a)) with h | h
    · have d := (P a).dir_add_ge hg (hP a) (fun s => p (s, a)) (fun s => q (s, a))
        (fun s => hp _) (fun s => hq _) h
      simp only [hm, he, min_eq_left h]
      linarith
    · have d := (P a).dir_add_ge hg (hP a) (fun s => q (s, a)) (fun s => p (s, a))
        (fun s => hq _) (fun s => hp _) h
      simp only [hm, he, min_eq_right h]
      simp only [min_comm (q _) (p _)] at d
      linarith
  have tot := sum_le_sum fun a (_ : a ∈ univ) => one a
  rw [← mul_sum, ← mul_sum, sum_sub_distrib, sum_add_distrib] at tot
  have cs := sum_sqrt_mul_le univ e (fun a => 2 * m a - e a) e0 (fun a => by linarith [e0 a, em a])
  rw [sum_sub_distrib, ← mul_sum] at cs
  have gE : guess p q = (∑ a, e a) / 2 := by
    unfold guess; rw [Fintype.sum_prod_type_right]
  have gM : guess (fun a => ∑ s, p (s, a)) (fun a => ∑ s, q (s, a)) = (∑ a, m a) / 2 := rfl
  have half : √((∑ a, e a) / 2 * (2 * ((∑ a, m a) / 2) - (∑ a, e a) / 2))
      = √((∑ a, e a) * (2 * ∑ a, m a - ∑ a, e a)) / 2 := by
    rw [show (∑ a, e a) / 2 * (2 * ((∑ a, m a) / 2) - (∑ a, e a) / 2)
      = ((∑ a, e a) * (2 * ∑ a, m a - ∑ a, e a)) / 2 ^ 2 by ring,
      sqrt_div' _ (by positivity), sqrt_sq (by norm_num)]
  rw [gE, gM, half]
  have := mul_le_mul_of_nonneg_left cs hg
  nlinarith

/-- **What a free memory must look like.** A device with configurations `Ω` is made of parts
`i`; `split i` separates part `i` from the rest. The jumps of part `i` have rates that depend in
any way on the rest, and relaxation rate at least `g i` while the rest is frozen. Then the mean
entropy production rate is at least the sum over the parts of
`4 g i (e i - √(e (2 e i - e)))`, where `e` is the least error when the whole device is read and
`e i` the least error when part `i` is left out. Each term is positive unless part `i` is
redundant (`e i = e`). -/
theorem cost_of_irredundance {ι Ω : Type*} [Fintype ι] [Fintype Ω] {X R : ι → Type*}
    [∀ i, Fintype (X i)] [∀ i, Nonempty (X i)] [∀ i, Fintype (R i)]
    (split : ∀ i, Ω ≃ X i × R i) (P : ∀ i, R i → Channel (X i)) (g : ι → ℝ) (hg : ∀ i, 0 ≤ g i)
    (hP : ∀ i r, (P i r).HasGap (g i)) (p q : Ω → ℝ) (hp : ∀ x, 0 < p x) (hq : ∀ x, 0 < q x)
    (σ₀ σ₁ : ℝ)
    (h₀ : ∑ i, ∑ r, (P i r).ep (fun s => p ((split i).symm (s, r))) ≤ σ₀)
    (h₁ : ∑ i, ∑ r, (P i r).ep (fun s => q ((split i).symm (s, r))) ≤ σ₁) :
    ∑ i, 4 * g i * (guess (fun r => ∑ s, p ((split i).symm (s, r)))
          (fun r => ∑ s, q ((split i).symm (s, r)))
        - √(guess p q * (2 * guess (fun r => ∑ s, p ((split i).symm (s, r)))
          (fun r => ∑ s, q ((split i).symm (s, r))) - guess p q)))
      ≤ (σ₀ + σ₁) / 2 := by
  have one := fun i => part_cost (P i) (hg i) (hP i) (fun x => p ((split i).symm x))
    (fun x => q ((split i).symm x)) (fun x => hp _) (fun x => hq _)
  have ge : ∀ i, guess (fun x => p ((split i).symm x)) (fun x => q ((split i).symm x))
      = guess p q := fun i => by
    unfold guess
    rw [Equiv.sum_comp (split i).symm (fun x => min (p x) (q x))]
  simp only [ge] at one
  refine (sum_le_sum fun i (_ : i ∈ univ) => one i).trans ?_
  rw [← sum_div, sum_add_distrib]
  linarith

/-! ### Devices whose dynamics does not know the bit: the linear law -/

noncomputable def up (t : ℝ) : ℝ := min 1 (max 0 t)

lemma up_nonneg (t : ℝ) : 0 ≤ up t := le_min zero_le_one (le_max_left _ _)

lemma up_mul (t : ℝ) : up t * up (-t) = 0 := by
  unfold up
  rcases le_total t 0 with h | h
  · rw [max_eq_left h]; simp
  · rw [max_eq_left (by linarith : -t ≤ 0)]; simp

lemma up_add (t : ℝ) : up t + up (-t) ≤ 1 := by
  unfold up
  rcases le_total t 0 with h | h
  · rw [max_eq_left h]; simp
  · rw [max_eq_left (by linarith : -t ≤ 0)]; simp

lemma up_mono {s t : ℝ} (h : s ≤ t) : up s ≤ up t := min_le_min le_rfl (max_le_max le_rfl h)

lemma up_diff (t : ℝ) : up t - up (-t) = max (-1) (min 1 t) := by
  unfold up
  rcases le_total t 0 with h | h
  · rw [max_eq_left h, max_eq_right (by linarith : 0 ≤ -t), min_eq_right (by linarith : t ≤ 1),
      min_eq_right (zero_le_one' ℝ)]
    rcases le_total 1 (-t) with c | c
    · rw [min_eq_left c, max_eq_left (by linarith)]; ring
    · rw [min_eq_right c, max_eq_right (by linarith)]; ring
  · rw [max_eq_right h, max_eq_left (by linarith : -t ≤ 0), min_eq_right (zero_le_one' ℝ),
      max_eq_right (by linarith [le_min zero_le_one h] : -1 ≤ min 1 t)]
    simp

lemma up_sub_le {s t : ℝ} (h : s ≤ t) : (up t - up s) + (up (-s) - up (-t)) ≤ t - s := by
  have a : max (-1) (min 1 t) ≤ max (-1) (min 1 s) + (t - s) := by
    refine max_le ?_ ?_
    · linarith [le_max_left (-1) (min 1 s)]
    · rcases le_total 1 s with c | c
      · rw [min_eq_left c]
        linarith [le_max_right (-1 : ℝ) 1, min_le_left 1 t]
      · rw [min_eq_right c]
        linarith [le_max_right (-1) s, min_le_right 1 t]
  rw [← up_diff, ← up_diff] at a
  linarith

lemma up_sq (s t : ℝ) : (up s - up t) ^ 2 + (up (-s) - up (-t)) ^ 2 ≤ (s - t) ^ 2 := by
  wlog h : s ≤ t generalizing s t
  · have := this t s (le_of_not_ge h)
    linarith [sq_nonneg (s - t), (by ring : (up t - up s) ^ 2 = (up s - up t) ^ 2),
      (by ring : (up (-t) - up (-s)) ^ 2 = (up (-s) - up (-t)) ^ 2),
      (by ring : (t - s) ^ 2 = (s - t) ^ 2)]
  have a := sub_nonneg.2 (up_mono h)
  have b := sub_nonneg.2 (up_mono (neg_le_neg h))
  have c := up_sub_le h
  have d := mul_self_le_mul_self (add_nonneg a b) c
  nlinarith [mul_nonneg a b]

lemma young {θ : ℝ} (hθ : 0 < θ) (a b : ℝ) :
    (a + b) ^ 2 ≤ (1 + θ) * a ^ 2 + (1 + 1 / θ) * b ^ 2 := by
  have : (1 + θ) * a ^ 2 + (1 + 1 / θ) * b ^ 2 - (a + b) ^ 2 = (θ * a - b) ^ 2 / θ := by
    field_simp; ring
  linarith [div_nonneg (sq_nonneg (θ * a - b)) hθ.le]

/-- Cutting `f` into the part where the bit looks like 0 and the part where it looks like 1. -/
lemma edge_cut {θ : ℝ} (hθ : 0 < θ) (f f' s t : ℝ) :
    (f * up s - f' * up t) ^ 2 + (f * up (-s) - f' * up (-t)) ^ 2
      ≤ (1 + θ) * (f - f') ^ 2 + (1 + 1 / θ) * ((f ^ 2 + f' ^ 2) / 2 * (s - t) ^ 2) := by
  have y₁ := young hθ ((up s + up t) / 2 * (f - f')) ((f + f') / 2 * (up s - up t))
  have y₂ := young hθ ((up (-s) + up (-t)) / 2 * (f - f')) ((f + f') / 2 * (up (-s) - up (-t)))
  have e₁ : (up s + up t) / 2 * (f - f') + (f + f') / 2 * (up s - up t)
      = f * up s - f' * up t := by ring
  have e₂ : (up (-s) + up (-t)) / 2 * (f - f') + (f + f') / 2 * (up (-s) - up (-t))
      = f * up (-s) - f' * up (-t) := by ring
  rw [e₁] at y₁
  rw [e₂] at y₂
  have w : ((up s + up t) / 2) ^ 2 + ((up (-s) + up (-t)) / 2) ^ 2 ≤ 1 := by
    have n₁ := up_nonneg s
    have n₂ := up_nonneg t
    have n₃ := up_nonneg (-s)
    have n₄ := up_nonneg (-t)
    have q : (up s + up t) / 2 + (up (-s) + up (-t)) / 2 ≤ 1 := by linarith [up_add s, up_add t]
    have q2 := mul_self_le_mul_self (by positivity) q
    nlinarith [mul_nonneg (add_nonneg n₁ n₂) (add_nonneg n₃ n₄)]
  have m : ((f + f') / 2) ^ 2 ≤ (f ^ 2 + f' ^ 2) / 2 := by nlinarith [sq_nonneg (f - f')]
  have k₁ := mul_le_mul_of_nonneg_right w (sq_nonneg (f - f'))
  have k₂ := mul_le_mul m (up_sq s t) (by positivity) (by positivity)
  have h₁ : 0 ≤ 1 + θ := by linarith
  have h₂ : 0 ≤ 1 + 1 / θ := by positivity
  have k₃ := mul_le_mul_of_nonneg_left k₁ h₁
  have k₄ := mul_le_mul_of_nonneg_left k₂ h₂
  linarith

/-- Rate at which the jumps of `S` wash out the bit: `∑ p̄ k (Δφ)²`, with `p̄` the mean of the two
laws and `φ = (p - q) / (p + q)`. If the dynamics of the whole device is the same for both values
of the bit, its time integral is at most 1 (paper.md; that step is not checked here). -/
noncomputable def washout (P : A → Passive S) (p q : S → A → ℝ) : ℝ :=
  ∑ a, ∑ s, ∑ s', (p s a + q s a) / 2 * (P a).k s s' *
    ((p s a - q s a) / (p s a + q s a) - (p s' a - q s' a) / (p s' a + q s' a)) ^ 2

/-- One controller state. -/
lemma linear_one (P : Passive S) {g η θ : ℝ} (hg : 0 ≤ g) (hP : P.HasGap g) (hη : 0 < η)
    (hθ : 0 < θ) (p q : S → ℝ) (hp : ∀ s, 0 < p s) (hq : ∀ s, 0 < q s) :
    g * ((min (∑ s, p s) (∑ s, q s) - ∑ s, min (p s) (q s)) / 2 - η * ∑ s, (p s + q s) / 2)
      ≤ (1 + θ) * ((P.dir (fun s => √(p s / P.ν s)) + P.dir (fun s => √(q s / P.ν s))) / 2)
        + (1 + 1 / θ) / (2 * η ^ 2) * ∑ s, ∑ s', (p s + q s) / 2 * P.k s s' *
          ((p s - q s) / (p s + q s) - (p s' - q s') / (p s' + q s')) ^ 2 := by
  set r : S → ℝ := fun s => (p s + q s) / 2 with hr
  have r0 : ∀ s, 0 < r s := fun s => by have := hp s; have := hq s; simp only [hr]; linarith
  set φ : S → ℝ := fun s => (p s - q s) / (p s + q s) with hφ
  set f : S → ℝ := fun s => √(r s / P.ν s) with hf
  set u : S → ℝ := fun s => r s * up (φ s / η) ^ 2 with hu
  set v : S → ℝ := fun s => r s * up (-(φ s / η)) ^ 2 with hv
  have ru : ∀ s, √(u s / P.ν s) = f s * up (φ s / η) := fun s => by
    simp only [hu, hf]
    rw [mul_div_right_comm, sqrt_mul (div_pos (r0 s) (P.ν_pos s)).le, sqrt_sq (up_nonneg _)]
  have rv : ∀ s, √(v s / P.ν s) = f s * up (-(φ s / η)) := fun s => by
    simp only [hv, hf]
    rw [mul_div_right_comm, sqrt_mul (div_pos (r0 s) (P.ν_pos s)).le, sqrt_sq (up_nonneg _)]
  have uv : ∀ s, √(u s * v s) = 0 := fun s => by
    have : u s * v s = 0 := by
      simp only [hu, hv]
      have := up_mul (φ s / η)
      calc _ = r s ^ 2 * (up (φ s / η) * up (-(φ s / η))) ^ 2 := by ring
        _ = 0 := by rw [this]; ring
    rw [this, sqrt_zero]
  have cut := _root_.MemoryCost.dir_add_ge P hg hP u v (fun s => mul_nonneg (r0 s).le (sq_nonneg _))
    (fun s => mul_nonneg (r0 s).le (sq_nonneg _))
  simp only [uv, sum_const_zero, sub_zero, ru, rv] at cut
  -- cutting costs little
  have cost : P.dir (fun s => f s * up (φ s / η)) + P.dir (fun s => f s * up (-(φ s / η)))
      ≤ (1 + θ) * P.dir f + (1 + 1 / θ) / (2 * η ^ 2) * ∑ s, ∑ s', r s * P.k s s' *
        (φ s - φ s') ^ 2 := by
    have fs : ∀ s, P.ν s * f s ^ 2 = r s := fun s => by
      have := P.ν_pos s
      simp only [hf]
      rw [sq_sqrt (div_pos (r0 s) this).le]; field_simp
    have sym : ∑ s, ∑ s', P.ν s * P.k s s' * ((f s ^ 2 + f s' ^ 2) / 2 * (φ s / η - φ s' / η) ^ 2)
        = (∑ s, ∑ s', r s * P.k s s' * (φ s - φ s') ^ 2) / η ^ 2 := by
      have a : ∑ s, ∑ s', P.ν s * P.k s s' * (f s' ^ 2 * (φ s / η - φ s' / η) ^ 2)
          = ∑ s, ∑ s', P.ν s * P.k s s' * (f s ^ 2 * (φ s / η - φ s' / η) ^ 2) := by
        rw [sum_comm]
        refine sum_congr rfl fun s _ => sum_congr rfl fun s' _ => ?_
        rw [P.balance s' s]; ring
      have b : ∑ s, ∑ s', P.ν s * P.k s s' * (f s ^ 2 * (φ s / η - φ s' / η) ^ 2)
          = (∑ s, ∑ s', r s * P.k s s' * (φ s - φ s') ^ 2) / η ^ 2 := by
        simp only [sum_div]
        refine sum_congr rfl fun s _ => sum_congr rfl fun s' _ => ?_
        rw [← fs s]; field_simp
      have c : ∑ s, ∑ s', P.ν s * P.k s s' * ((f s ^ 2 + f s' ^ 2) / 2 * (φ s / η - φ s' / η) ^ 2)
          = (∑ s, ∑ s', P.ν s * P.k s s' * (f s ^ 2 * (φ s / η - φ s' / η) ^ 2)
            + ∑ s, ∑ s', P.ν s * P.k s s' * (f s' ^ 2 * (φ s / η - φ s' / η) ^ 2)) / 2 := by
        simp only [← sum_add_distrib, sum_div]
        exact sum_congr rfl fun s _ => sum_congr rfl fun s' _ => by ring
      rw [c, a, b]; ring
    have tot := sum_le_sum fun s (_ : s ∈ univ) => sum_le_sum fun s' (_ : s' ∈ univ) =>
      mul_le_mul_of_nonneg_left (edge_cut hθ (f s) (f s') (φ s / η) (φ s' / η))
        (mul_nonneg (P.ν_pos s).le (P.k_nonneg s s'))
    have l : ∑ s, ∑ s', P.ν s * P.k s s' * ((1 + θ) * (f s - f s') ^ 2
        + (1 + 1 / θ) * ((f s ^ 2 + f s' ^ 2) / 2 * (φ s / η - φ s' / η) ^ 2))
        = (1 + θ) * (∑ s, ∑ s', P.ν s * P.k s s' * (f s - f s') ^ 2)
          + (1 + 1 / θ) * ((∑ s, ∑ s', r s * P.k s s' * (φ s - φ s') ^ 2) / η ^ 2) := by
      rw [← sym]
      simp only [mul_sum, ← sum_add_distrib]
      exact sum_congr rfl fun s _ => sum_congr rfl fun s' _ => by ring
    rw [l] at tot
    simp only [mul_add, sum_add_distrib] at tot
    have z : (1 + 1 / θ) / (2 * η ^ 2) * ∑ s, ∑ s', r s * P.k s s' * (φ s - φ s') ^ 2
        = (1 / 2) * ((1 + 1 / θ) * ((∑ s, ∑ s', r s * P.k s s' * (φ s - φ s') ^ 2) / η ^ 2)) := by
      field_simp
    rw [z]
    unfold Passive.dir
    linarith
  -- averaging the two laws does not raise the Dirichlet form
  have avg : P.dir f ≤ (P.dir (fun s => √(p s / P.ν s)) + P.dir (fun s => √(q s / P.ν s))) / 2 := by
    unfold Passive.dir
    rw [← mul_add (1 / 2 : ℝ), mul_div_assoc, ← sum_add_distrib, sum_div]
    refine mul_le_mul_of_nonneg_left (sum_le_sum fun s _ => ?_) (by norm_num)
    rw [← sum_add_distrib, sum_div]
    refine sum_le_sum fun s' _ => ?_
    have c0 := mul_nonneg (P.ν_pos s).le (P.k_nonneg s s')
    have hc := coarse (fun b : Bool => (if b then p s else q s) / P.ν s / 2)
      (fun b : Bool => (if b then p s' else q s') / P.ν s' / 2)
      (fun b => by cases b <;> simp <;> [have := hq s; have := hp s] <;> have := P.ν_pos s <;>
        positivity)
      (fun b => by cases b <;> simp <;> [have := hq s'; have := hp s'] <;> have := P.ν_pos s' <;>
        positivity)
    simp only [Fintype.sum_bool, if_true, Bool.false_eq_true, if_false] at hc
    have e : ∀ s, p s / P.ν s / 2 + q s / P.ν s / 2 = r s / P.ν s := fun s => by
      simp only [hr]; ring
    have h2 : ∀ x y : ℝ, 0 ≤ x → 0 ≤ y → (√(x / 2) - √(y / 2)) ^ 2 = (√x - √y) ^ 2 / 2 :=
      fun x y hx hy => by
        rw [sqrt_div hx, sqrt_div hy, ← sub_div, div_pow, sq_sqrt (by norm_num)]
    rw [e, e, h2 _ _ (div_pos (hp s) (P.ν_pos s)).le (div_pos (hp s') (P.ν_pos s')).le,
      h2 _ _ (div_pos (hq s) (P.ν_pos s)).le (div_pos (hq s') (P.ν_pos s')).le] at hc
    have := mul_le_mul_of_nonneg_left hc c0
    simp only [hf]
    linarith
  -- what the cut knows about the bit
  have pu : ∀ s, (p s - min (p s) (q s)) / 2 - η * r s ≤ u s := fun s => by
    have hs : p s + q s = 2 * r s := by simp only [hr]; ring
    have h0 := r0 s
    have pq : p s - q s = 2 * r s * φ s := by
      simp only [hφ]; rw [hs]; field_simp
    rcases le_total (p s) (q s) with h | h
    · rw [min_eq_left h]
      have : 0 ≤ u s := mul_nonneg h0.le (sq_nonneg _)
      nlinarith [mul_pos hη h0]
    · rw [min_eq_right h, pq]
      have φ0 : 0 ≤ φ s := div_nonneg (by linarith) (by linarith)
      have φ1 : φ s ≤ 1 := by simp only [hφ]; rw [div_le_one (by linarith)]; linarith [hq s]
      have : φ s - η ≤ up (φ s / η) ^ 2 := by
        rcases le_total (φ s) η with h' | h'
        · nlinarith [sq_nonneg (up (φ s / η))]
        · have : up (φ s / η) = 1 := by
            unfold up
            rw [max_eq_right (by positivity), min_eq_left ((one_le_div hη).2 h')]
          rw [this]; linarith
      have := mul_le_mul_of_nonneg_left this h0.le
      simp only [hu]; linarith
  have pv : ∀ s, (q s - min (p s) (q s)) / 2 - η * r s ≤ v s := fun s => by
    have hs : p s + q s = 2 * r s := by simp only [hr]; ring
    have h0 := r0 s
    have pq : p s - q s = 2 * r s * φ s := by
      simp only [hφ]; rw [hs]; field_simp
    rcases le_total (q s) (p s) with h | h
    · rw [min_eq_right h]
      have : 0 ≤ v s := mul_nonneg h0.le (sq_nonneg _)
      nlinarith [mul_pos hη h0]
    · rw [min_eq_left h]
      have φ0 : 0 ≤ -φ s := by
        simp only [hφ]; rw [← neg_div]; exact div_nonneg (by linarith) (by linarith [hp s, hq s])
      have φ1 : -φ s ≤ 1 := by
        simp only [hφ]; rw [← neg_div, div_le_one (by linarith)]; linarith [hp s]
      have : -φ s - η ≤ up (-(φ s / η)) ^ 2 := by
        rcases le_total (-φ s) η with h' | h'
        · nlinarith [sq_nonneg (up (-(φ s / η)))]
        · have : up (-(φ s / η)) = 1 := by
            unfold up
            rw [← neg_div, max_eq_right (by positivity), min_eq_left ((one_le_div hη).2 h')]
          rw [this]; linarith
      have := mul_le_mul_of_nonneg_left this h0.le
      simp only [hv]; linarith
  have su := sum_le_sum fun s (_ : s ∈ univ) => pu s
  have sv := sum_le_sum fun s (_ : s ∈ univ) => pv s
  rw [sum_sub_distrib, ← sum_div, sum_sub_distrib, ← mul_sum] at su sv
  have know : (min (∑ s, p s) (∑ s, q s) - ∑ s, min (p s) (q s)) / 2 - η * ∑ s, r s
      ≤ min (∑ s, u s) (∑ s, v s) := by
    refine le_min ?_ ?_
    · linarith [min_le_left (∑ s, p s) (∑ s, q s)]
    · linarith [min_le_right (∑ s, p s) (∑ s, q s)]
  have a₁ := mul_le_mul_of_nonneg_left know hg
  have a₂ := mul_le_mul_of_nonneg_left avg (by linarith : (0 : ℝ) ≤ 1 + θ)
  linarith

/-- **Linear law, instantaneous core.** `g (e_A - e - η) ≤ (1 + θ) σ / 4 + (1 + 1/θ) / (2 η²) w`
for all `η > 0` and `θ > 0`: `σ` is the mean entropy production rate of the jumps of `S`, `w`
the washout rate, `e_A` and `e` the least errors without and with `S`. When the integral of `w`
stays bounded, `σ` is over long times on average at least
`4 g (e_A - e)`, provided the time average of `e_A - e` stays away from zero. -/
theorem linear_law (P : A → Passive S) {g η θ : ℝ} (hg : 0 ≤ g) (hP : ∀ a, (P a).HasGap g)
    (hη : 0 < η) (hθ : 0 < θ) (p q : S → A → ℝ) (hp : IsState p) (hq : IsState q) :
    g * ((∑ a, min (∑ s, p s a) (∑ s, q s a)) / 2 - (∑ a, ∑ s, min (p s a) (q s a)) / 2 - η)
      ≤ (1 + θ) / 4 * ((epControlled P p + epControlled P q) / 2)
        + (1 + 1 / θ) / (2 * η ^ 2) * washout P p q := by
  have one := fun a => linear_one (P a) hg (hP a) hη hθ (fun s => p s a) (fun s => q s a)
    (fun s => hp.pos s a) (fun s => hq.pos s a)
  have tot := sum_le_sum fun a (_ : a ∈ univ) => one a
  have e₀ := sum_le_sum fun a (_ : a ∈ univ) =>
    ep_ge_sum_dir (P a) (fun s (_ : Unit) => p s a) fun s _ => hp.pos s a
  have e₁ := sum_le_sum fun a (_ : a ∈ univ) =>
    ep_ge_sum_dir (P a) (fun s (_ : Unit) => q s a) fun s _ => hq.pos s a
  simp only [univ_unique, sum_singleton, ← mul_sum] at e₀ e₁
  rw [← mul_sum, sum_sub_distrib, ← sum_div, sum_sub_distrib, ← mul_sum, sum_add_distrib,
    ← mul_sum, ← mul_sum, ← sum_div, sum_add_distrib] at tot
  have n : ∑ a, ∑ s, (p s a + q s a) / 2 = 1 := by
    have a := hp.sum
    have b := hq.sum
    unfold marg at a b
    rw [sum_comm] at a b
    simp only [← sum_div, sum_add_distrib]
    linarith
  rw [n] at tot
  have t := mul_le_mul_of_nonneg_left (add_le_add e₀ e₁) (by linarith : (0 : ℝ) ≤ (1 + θ) / 8)
  unfold epControlled washout
  linarith

/-- The hypotheses can be met: the symmetric two-state unit has gap exactly `2 ℓ`. -/
noncomputable def unit (l : ℝ) (hl : 0 ≤ l) : Passive Bool where
  ν _ := 1 / 2
  k s s' := if s = s' then 0 else l
  ν_pos _ := by norm_num
  ν_sum := by simp
  k_nonneg s s' := by split_ifs <;> simp [hl]
  balance s s' := by simp [eq_comm]

lemma unit_gap (l : ℝ) (hl : 0 ≤ l) : (unit l hl).HasGap (2 * l) := by
  intro f hf
  simp [unit, Passive.dir] at hf ⊢
  have : f true = - f false := by linarith
  rw [this]
  nlinarith

end MemoryCost

#print axioms MemoryCost.cost_of_remembering
#print axioms MemoryCost.cost_of_remembering_joint
#print axioms MemoryCost.cost_of_remembering_shared_bath
#print axioms MemoryCost.cost_of_irredundance
#print axioms MemoryCost.linear_law
