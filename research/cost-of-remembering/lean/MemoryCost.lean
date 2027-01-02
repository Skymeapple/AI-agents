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
