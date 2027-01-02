import Mathlib

/-!
Necessary drive for a non-racemic steady state of a mirror-symmetric network.
Statements mirror `../README.md`; affinities are in units of RT.

`x < y` are the concentrations of the minority and majority enantiomer.
Channel `j` makes one enantiomer from achiral species with net flux
`r j * (K j - conc)`. Pair reaction `k` removes one of each with net flux
`p k * (x * y - Q k)`.
-/

open Real Finset

namespace Homochirality

/-- A non-racemic steady state of a network whose autocatalytic order is at most `n`.
`rL`, `rD` are the channel coefficients seen by the minority and majority enantiomer. -/
structure SteadyState (ι κ : Type*) [Fintype ι] [Fintype κ] where
  (x y n Kmin Kmax Qmin : ℝ)
  (K rL rD : ι → ℝ)
  (p Q : κ → ℝ)
  hx : 0 < x
  hxy : x < y
  hKmin : 0 < Kmin
  hQmin : 0 < Qmin
  hK : ∀ j, Kmin ≤ K j ∧ K j ≤ Kmax
  hQ : ∀ k, Qmin ≤ Q k
  hp : ∀ k, 0 ≤ p k
  hr : ∀ j, 0 ≤ rL j
  /-- some channel is active -/
  active : ∃ j, 0 < rL j
  /-- the majority enantiomer is favoured, by at most `(y/x)^n` -/
  order : ∀ j, rL j ≤ rD j ∧ rD j ≤ (y / x) ^ n * rL j
  balL : ∑ j, rL j * (K j - x) = ∑ k, p k * (x * y - Q k)
  balD : ∑ j, rD j * (K j - y) = ∑ k, p k * (x * y - Q k)

namespace SteadyState

variable {ι κ : Type*} [Fintype ι] [Fintype κ] (s : SteadyState ι κ)

/-- Log-ratio of the enantiomers; the enantiomeric excess is `tanh (Lam / 2)`. -/
noncomputable def Lam : ℝ := log (s.y / s.x)

/-- Net loss of each enantiomer to pair reactions. -/
def M : ℝ := ∑ k, s.p k * (s.x * s.y - s.Q k)

/-- Largest affinity of a make-and-recycle cycle of one enantiomer. -/
noncomputable def A₁ : ℝ := log (s.Kmax / s.Kmin)

/-- Largest affinity of a make-two-and-annihilate cycle. -/
noncomputable def A₂ : ℝ := log (s.Kmax ^ 2 / s.Qmin)

lemma hy : 0 < s.y := s.hx.trans s.hxy
lemma hrho : 1 < s.y / s.x := (one_lt_div s.hx).2 s.hxy
lemma Lam_pos : 0 < s.Lam := log_pos s.hrho
lemma R_pos : 0 < (s.y / s.x) ^ s.n := rpow_pos_of_pos (one_pos.trans s.hrho) _

/-- Certificate: if `t > 1` beats every channel, the pair reactions run forward. -/
lemma cert (t : ℝ) (ht : 1 < t)
    (hU : ∀ j, s.y < s.K j → (s.y / s.x) ^ s.n * (s.K j - s.y) < t * (s.K j - s.x))
    (hD : ∀ j, s.K j < s.x → t * (s.x - s.K j) < s.y - s.K j) : 0 < s.M := by
  have hxy := s.hxy
  have strict : ∀ j, 0 < s.rL j →
      s.rD j * (s.K j - s.y) < t * (s.rL j * (s.K j - s.x)) := by
    intro j hj
    obtain ⟨h1, h2⟩ := s.order j
    rcases lt_or_ge s.y (s.K j) with h | h
    · have a := mul_le_mul_of_nonneg_right h2 (sub_pos.2 h).le
      have b := mul_lt_mul_of_pos_left (hU j h) hj
      nlinarith
    · rcases lt_or_ge (s.K j) s.x with h' | h'
      · have a := mul_le_mul_of_nonneg_right h1 (sub_nonneg.2 h)
        have b := mul_lt_mul_of_pos_left (hD j h') hj
        nlinarith
      · rcases eq_or_lt_of_le h' with h'' | h''
        · rw [← h'']
          have : 0 < s.rD j * (s.y - s.x) := mul_pos (hj.trans_le h1) (sub_pos.2 hxy)
          nlinarith
        · have a : 0 ≤ s.rD j * (s.y - s.K j) :=
            mul_nonneg (hj.le.trans h1) (sub_nonneg.2 h)
          have b : 0 < t * (s.rL j * (s.K j - s.x)) :=
            mul_pos (by linarith) (mul_pos hj (sub_pos.2 h''))
          nlinarith
  have weak : ∀ j, s.rD j * (s.K j - s.y) ≤ t * (s.rL j * (s.K j - s.x)) := by
    intro j
    rcases eq_or_lt_of_le (s.hr j) with h | h
    · obtain ⟨h1, h2⟩ := s.order j
      rw [← h] at h1 h2 ⊢
      have : s.rD j = 0 := le_antisymm (by simpa using h2) h1
      simp [this]
    · exact (strict j h).le
  obtain ⟨j, hj⟩ := s.active
  have := Finset.sum_lt_sum (fun i _ => weak i) ⟨j, Finset.mem_univ j, strict j hj⟩
  rw [s.balD, ← Finset.mul_sum, s.balL] at this
  change s.M < t * s.M at this
  nlinarith

/-- Algebraic core of case II. -/
lemma coreII (hM : 0 < s.M) :
    s.y < s.Kmax ∧ s.Kmax - s.x ≤ (s.y / s.x) ^ s.n * (s.Kmax - s.y) := by
  have hxy := s.hxy
  have hR := s.R_pos
  set R := (s.y / s.x) ^ s.n
  have hyK : s.y < s.Kmax := by
    by_contra h
    push Not at h
    have : ∑ j, s.rD j * (s.K j - s.y) ≤ 0 := Finset.sum_nonpos fun j _ =>
      mul_nonpos_of_nonneg_of_nonpos ((s.hr j).trans (s.order j).1)
        (by linarith [(s.hK j).2])
    rw [s.balD] at this
    exact absurd hM (not_lt.2 this)
  refine ⟨hyK, ?_⟩
  by_contra h
  push Not at h
  have hd : 0 < s.Kmax - s.x := by linarith
  set a := R * (s.Kmax - s.y) / (s.Kmax - s.x) with ha
  have a1 : a < 1 := (div_lt_one hd).2 h
  have a0 : 0 ≤ a := div_nonneg (mul_nonneg hR.le (by linarith)) hd.le
  have haR : a * (s.Kmax - s.x) = R * (s.Kmax - s.y) := div_mul_cancel₀ _ hd.ne'
  have term : ∀ j, s.rD j * (s.K j - s.y) ≤ a * (s.rL j * (s.K j - s.x)) := by
    intro j
    obtain ⟨h1, h2⟩ := s.order j
    have h0 := s.hr j
    have hKj := (s.hK j).2
    rcases lt_or_ge s.y (s.K j) with h | h
    · have e1 : R * (s.K j - s.y) ≤ a * (s.K j - s.x) := by
        have : (s.K j - s.y) * (s.Kmax - s.x) ≤ (s.Kmax - s.y) * (s.K j - s.x) := by
          nlinarith
        have := mul_le_mul_of_nonneg_left this hR.le
        refine le_of_mul_le_mul_right ?_ hd
        calc R * (s.K j - s.y) * (s.Kmax - s.x)
            = R * ((s.K j - s.y) * (s.Kmax - s.x)) := by ring
          _ ≤ R * ((s.Kmax - s.y) * (s.K j - s.x)) := this
          _ = (R * (s.Kmax - s.y)) * (s.K j - s.x) := by ring
          _ = a * (s.K j - s.x) * (s.Kmax - s.x) := by rw [← haR]; ring
      have e2 := mul_le_mul_of_nonneg_right h2 (sub_pos.2 h).le
      have e3 := mul_le_mul_of_nonneg_left e1 h0
      nlinarith
    · have l0 : s.rD j * (s.K j - s.y) ≤ 0 :=
        mul_nonpos_of_nonneg_of_nonpos (h0.trans h1) (by linarith)
      rcases lt_or_ge (s.K j) s.x with h' | h'
      · have e1 : s.rD j * (s.K j - s.y) ≤ s.rL j * (s.K j - s.y) :=
          mul_le_mul_of_nonpos_right h1 (by linarith)
        have e2 : s.rL j * (s.K j - s.y) ≤ s.rL j * (s.K j - s.x) :=
          mul_le_mul_of_nonneg_left (by linarith) h0
        have e3 : s.rL j * (s.K j - s.x) ≤ 0 :=
          mul_nonpos_of_nonneg_of_nonpos h0 (by linarith)
        nlinarith
      · exact l0.trans (mul_nonneg a0 (mul_nonneg h0 (by linarith)))
  have := Finset.sum_le_sum fun j (_ : j ∈ Finset.univ) => term j
  rw [s.balD, ← Finset.mul_sum, s.balL] at this
  change s.M ≤ a * s.M at this
  nlinarith

/-- Algebraic core of case I. -/
lemma coreI (hM : s.M ≤ 0) :
    s.Kmin < s.x ∧ s.y < s.Kmax ∧
      (s.y - s.Kmin) * (s.Kmax - s.x) ≤
        (s.y / s.x) ^ s.n * ((s.x - s.Kmin) * (s.Kmax - s.y)) := by
  have hxy := s.hxy
  have hR := s.R_pos
  have hKx : s.Kmin < s.x := by
    by_contra h
    push Not at h
    refine absurd (s.cert ((s.y / s.x) ^ s.n + 1) (by linarith) ?_ ?_) (not_lt.2 hM)
    · intro j hj
      nlinarith
    · intro j hj
      linarith [(s.hK j).1]
  have hdx : 0 < s.x - s.Kmin := by linarith
  set b := (s.y - s.Kmin) / (s.x - s.Kmin) with hb
  have hbx : b * (s.x - s.Kmin) = s.y - s.Kmin := div_mul_cancel₀ _ hdx.ne'
  have b1 : 1 < b := (one_lt_div hdx).2 (by linarith)
  -- any t in (1, b) passes the lower test
  have low : ∀ t, 1 < t → t < b → ∀ j, s.K j < s.x → t * (s.x - s.K j) < s.y - s.K j := by
    intro t h1 h2 j hj
    have := (s.hK j).1
    have e1 : t * (s.x - s.K j) < b * (s.x - s.K j) :=
      mul_lt_mul_of_pos_right h2 (by linarith)
    have e2 : 0 ≤ (b - 1) * (s.K j - s.Kmin) := mul_nonneg (by linarith) (by linarith)
    nlinarith
  have hyK : s.y < s.Kmax := by
    by_contra h
    push Not at h
    refine absurd (s.cert ((1 + b) / 2) (by linarith) ?_
      (low _ (by linarith) (by linarith))) (not_lt.2 hM)
    intro j hj
    linarith [(s.hK j).2]
  refine ⟨hKx, hyK, ?_⟩
  by_contra h
  push Not at h
  have hd : 0 < s.Kmax - s.x := by linarith
  set R := (s.y / s.x) ^ s.n
  set a := R * (s.Kmax - s.y) / (s.Kmax - s.x) with ha
  have haR : a * (s.Kmax - s.x) = R * (s.Kmax - s.y) := div_mul_cancel₀ _ hd.ne'
  have hab : a < b := by
    rw [ha, hb, div_lt_div_iff₀ hd hdx]
    linarith
  obtain ⟨t, ht1, ht2⟩ := exists_between (max_lt hab b1)
  have hta := (le_max_left a 1).trans_lt ht1
  have ht0 := (le_max_right a 1).trans_lt ht1
  refine absurd (s.cert t ht0 ?_ (low t ht0 ht2)) (not_lt.2 hM)
  intro j hj
  have hKj := (s.hK j).2
  have e1 : R * (s.K j - s.y) ≤ a * (s.K j - s.x) := by
    have e : (s.K j - s.y) * (s.Kmax - s.x) ≤ (s.Kmax - s.y) * (s.K j - s.x) := by
      nlinarith
    have := mul_le_mul_of_nonneg_left e hR.le
    refine le_of_mul_le_mul_right ?_ hd
    calc R * (s.K j - s.y) * (s.Kmax - s.x)
        = R * ((s.K j - s.y) * (s.Kmax - s.x)) := by ring
      _ ≤ R * ((s.Kmax - s.y) * (s.K j - s.x)) := this
      _ = (R * (s.Kmax - s.y)) * (s.K j - s.x) := by ring
      _ = a * (s.K j - s.x) * (s.Kmax - s.x) := by rw [← haR]; ring
  have e2 : a * (s.K j - s.x) < t * (s.K j - s.x) :=
    mul_lt_mul_of_pos_right hta (by linarith)
  linarith

end SteadyState

/-! ### Hyperbolic inequalities -/

lemma mul_sinh_lt {c v : ℝ} (hc : 1 < c) (hv : 0 < v) : c * sinh v < sinh (c * v) := by
  have hd : ∀ t, HasDerivAt (fun t => sinh (c * t) - c * sinh t)
      (cosh (c * t) * c - c * cosh t) t := fun t => by
    have h := ((hasDerivAt_id t).const_mul c).sinh
    simpa using h.fun_sub ((hasDerivAt_sinh t).const_mul c)
  have mono : StrictMonoOn (fun t => sinh (c * t) - c * sinh t) (Set.Ici 0) := by
    apply strictMonoOn_of_deriv_pos (convex_Ici 0)
    · exact fun t _ => (hd t).continuousAt.continuousWithinAt
    · intro t ht
      rw [interior_Ici, Set.mem_Ioi] at ht
      rw [(hd t).deriv]
      have : cosh t < cosh (c * t) := by
        rw [cosh_lt_cosh, abs_of_pos ht, abs_of_pos (by positivity)]
        nlinarith
      nlinarith
  have := mono (Set.mem_Ici.2 le_rfl) (Set.mem_Ici.2 hv.le) hv
  simp only [mul_zero, sinh_zero, sub_zero] at this
  linarith

lemma sinh_add_mul_sinh_sub (u v : ℝ) :
    sinh (u + v) * sinh (u - v) = sinh u ^ 2 - sinh v ^ 2 := by
  rw [sinh_add, sinh_sub]
  nlinarith [cosh_sq u, cosh_sq v]

/-- `log (sinh (u+v) / sinh (u-v)) > 2 v coth u`. -/
lemma coth_lt_log {u v : ℝ} (hv : 0 < v) (hvu : v < u) :
    2 * v * (cosh u / sinh u) < log (sinh (u + v) / sinh (u - v)) := by
  have hu : 0 < sinh u := sinh_pos_iff.2 (hv.trans hvu)
  set c := 2 * (cosh u / sinh u) with hc
  have hd : ∀ t, 0 ≤ t → t < u → HasDerivAt
      (fun t => log (sinh (u + t)) - log (sinh (u - t)) - c * t)
      (cosh (u + t) / sinh (u + t) + cosh (u - t) / sinh (u - t) - c) t := by
    intro t h0 h1
    have p1 : sinh (u + t) ≠ 0 := (sinh_pos_iff.2 (by linarith)).ne'
    have p2 : sinh (u - t) ≠ 0 := (sinh_pos_iff.2 (by linarith)).ne'
    have a := (((hasDerivAt_id' t).const_add u).sinh).log p1
    have b := (((hasDerivAt_id' t).const_sub u).sinh).log p2
    refine ((a.fun_sub b).fun_sub ((hasDerivAt_id' t).const_mul c)).congr_deriv ?_
    ring
  have mono : StrictMonoOn
      (fun t => log (sinh (u + t)) - log (sinh (u - t)) - c * t) (Set.Ico 0 u) := by
    apply strictMonoOn_of_deriv_pos (convex_Ico 0 u)
    · exact fun t ht => (hd t ht.1 ht.2).continuousAt.continuousWithinAt
    · intro t ht
      rw [interior_Ico, Set.mem_Ioo] at ht
      rw [(hd t ht.1.le ht.2).deriv]
      have p1 : 0 < sinh (u + t) := sinh_pos_iff.2 (by linarith)
      have p2 : 0 < sinh (u - t) := sinh_pos_iff.2 (by linarith)
      have p3 : 0 < sinh t := sinh_pos_iff.2 ht.1
      have e : cosh (u + t) / sinh (u + t) + cosh (u - t) / sinh (u - t)
          = 2 * sinh u * cosh u / (sinh u ^ 2 - sinh t ^ 2) := by
        rw [div_add_div _ _ p1.ne' p2.ne', sinh_add_mul_sinh_sub]
        congr 1
        have : sinh ((u + t) + (u - t)) = sinh (2 * u) := by ring_nf
        rw [sinh_add, sinh_two_mul] at this
        linarith
      have p4 : 0 < sinh u ^ 2 - sinh t ^ 2 := by
        rw [← sinh_add_mul_sinh_sub]; positivity
      have e2 : c = 2 * sinh u * cosh u / sinh u ^ 2 := by
        rw [hc]; field_simp
      rw [e, e2, sub_pos]
      apply div_lt_div_of_pos_left _ p4 (by nlinarith)
      have := cosh_pos u
      positivity
  have := mono ⟨le_rfl, hv.trans hvu⟩ ⟨hv.le, hvu⟩ hv
  simp only [add_zero, sub_zero, sub_self, mul_zero] at this
  rw [log_div (sinh_pos_iff.2 (by linarith)).ne' (sinh_pos_iff.2 (by linarith)).ne']
  have e : 2 * v * (cosh u / sinh u) = c * v := by rw [hc]; ring
  linarith

/-- The closed form of case II in exponential variables. -/
lemma ratio_eq {n L : ℝ} (hn : 0 < n) (hL : 0 < L) :
    sinh ((n + 1) * L / 2) / sinh (n * L / 2)
      = exp (-(L / 2)) * (exp ((n + 1) * L) - 1) / (exp (n * L) - 1) := by
  have h1 : 0 < sinh (n * L / 2) := sinh_pos_iff.2 (by positivity)
  have h2 : 0 < exp (n * L) - 1 := by
    have := add_one_lt_exp (show n * L ≠ 0 by positivity)
    nlinarith [mul_pos hn hL]
  rw [div_eq_div_iff h1.ne' h2.ne', sinh_eq, sinh_eq]
  have a : exp (n * L) = exp (n * L / 2) ^ 2 := by rw [← exp_natCast_mul]; ring_nf
  have b : exp ((n + 1) * L) = exp (n * L / 2) ^ 2 * exp (L / 2) ^ 2 := by
    rw [← exp_natCast_mul, ← exp_natCast_mul, ← exp_add]; ring_nf
  have c : exp ((n + 1) * L / 2) = exp (n * L / 2) * exp (L / 2) := by
    rw [← exp_add]; ring_nf
  rw [exp_neg ((n + 1) * L / 2), exp_neg (n * L / 2), exp_neg (L / 2), a, b, c]
  have := exp_pos (n * L / 2)
  have := exp_pos (L / 2)
  field_simp

/-- Case I in logarithmic variables `x = e^a, y = e^b, Kmin = e^k, Kmax = e^q`. -/
lemma sq_bound {a b k q R : ℝ} (h1 : k < a) (h2 : a < b) (h3 : b < q)
    (h : (exp b - exp k) * (exp q - exp a) ≤ R * ((exp a - exp k) * (exp q - exp b))) :
    1 < R ∧ sinh (((q - k) + (b - a)) / 4) ^ 2 ≤ R * sinh (((q - k) - (b - a)) / 4) ^ 2 := by
  set G := exp ((a + b + k + q) / 2) with hG
  have hGp : 0 < G := exp_pos _
  have two_cosh : ∀ u v, u + v = a + b + k + q →
      exp u + exp v = G * (2 * cosh ((u - v) / 2)) := by
    intro u v huv
    rw [cosh_eq, hG, mul_div_cancel₀ _ (two_ne_zero), mul_add, ← exp_add, ← exp_add, ← huv]
    ring_nf
  have e1 := two_cosh (b + q) (k + a) (by ring)
  have e2 := two_cosh (a + q) (k + b) (by ring)
  have e3 := two_cosh (a + b) (k + q) (by ring)
  simp only [exp_add] at e1 e2 e3
  set P := cosh ((b + q - (k + a)) / 2) with hP
  set N := cosh ((a + q - (k + b)) / 2) with hN
  set W := cosh ((a + b - (k + q)) / 2) with hW
  have key : P - W ≤ R * (N - W) := by
    have l : (exp b - exp k) * (exp q - exp a) = 2 * G * (P - W) := by linarith
    have r : (exp a - exp k) * (exp q - exp b) = 2 * G * (N - W) := by linarith
    rw [l, r] at h
    have : 0 < 2 * G := by positivity
    nlinarith
  have hNP : N < P := by
    rw [hN, hP, cosh_lt_cosh, abs_of_pos (by linarith), abs_of_pos (by linarith)]
    linarith
  have hWN : W < N := by
    rw [hW, hN, cosh_lt_cosh, abs_of_pos (show 0 < (a + q - (k + b)) / 2 by linarith), abs_lt]
    constructor <;> linarith
  have hW1 : 1 ≤ W := one_le_cosh _
  have hR : 1 < R := by
    by_contra hc
    push Not at hc
    nlinarith
  refine ⟨hR, ?_⟩
  have half : ∀ z, sinh z ^ 2 = (cosh (2 * z) - 1) / 2 := by
    intro z; rw [cosh_two_mul, cosh_sq]; ring
  rw [half, half,
    show 2 * (((q - k) + (b - a)) / 4) = (b + q - (k + a)) / 2 by ring,
    show 2 * (((q - k) - (b - a)) / 4) = (a + q - (k + b)) / 2 by ring, ← hP, ← hN]
  nlinarith

namespace SteadyState

variable {ι κ : Type*} [Fintype ι] [Fintype κ] (s : SteadyState ι κ)

lemma rpow_eq (m : ℝ) : (s.y / s.x) ^ m = exp (m * s.Lam) := by
  rw [rpow_def_of_pos (one_pos.trans s.hrho), Lam, mul_comm]

/-- **Case II.** With net antagonism, the order is positive and the affinity exceeds
the closed-form bound. -/
theorem caseII (hM : 0 < s.M) :
    0 < s.n ∧
      2 * log (sinh ((s.n + 1) * s.Lam / 2) / sinh (s.n * s.Lam / 2)) < s.A₂ := by
  obtain ⟨hy, h⟩ := s.coreII hM
  have hx := s.hx
  have hxy := s.hxy
  have hL := s.Lam_pos
  have hQ0 := s.hQmin
  rw [s.rpow_eq] at h
  have hn : 0 < s.n := by
    by_contra hc
    push Not at hc
    have : exp (s.n * s.Lam) ≤ 1 := exp_le_one_iff.2 (mul_nonpos_of_nonpos_of_nonneg hc hL.le)
    nlinarith
  refine ⟨hn, ?_⟩
  -- the pair reactions run forward, so `x y` exceeds `Qmin`
  have hQ : s.Qmin < s.x * s.y := by
    by_contra hc
    push Not at hc
    exact absurd hM (not_lt.2 (Finset.sum_nonpos fun k _ =>
      mul_nonpos_of_nonneg_of_nonpos (s.hp k) (by linarith [s.hQ k])))
  have hye : s.y = s.x * exp s.Lam := by
    rw [Lam, exp_log (one_pos.trans s.hrho), mul_div_cancel₀ _ hx.ne']
  have hE : 0 < exp (s.n * s.Lam) - 1 := by
    have := one_lt_exp_iff.2 (mul_pos hn hL)
    linarith
  have hE' : 0 < exp ((s.n + 1) * s.Lam) - 1 := by
    have := one_lt_exp_iff.2 (mul_pos (by linarith : 0 < s.n + 1) hL)
    linarith
  have hmul : exp ((s.n + 1) * s.Lam) = exp (s.n * s.Lam) * exp s.Lam := by
    rw [← exp_add]; ring_nf
  have h2 : s.x * (exp ((s.n + 1) * s.Lam) - 1) ≤ s.Kmax * (exp (s.n * s.Lam) - 1) := by
    rw [hmul]; rw [hye] at h; nlinarith
  set T := sinh ((s.n + 1) * s.Lam / 2) / sinh (s.n * s.Lam / 2) with hT
  have hT0 : 0 < T := div_pos (sinh_pos_iff.2 (by positivity)) (sinh_pos_iff.2 (by positivity))
  set w := exp (s.Lam / 2) with hw
  have hw0 : 0 < w := exp_pos _
  have hw2 : w ^ 2 = exp s.Lam := by rw [hw, ← exp_natCast_mul]; ring_nf
  have h3 : T * (s.x * w) ≤ s.Kmax := by
    rw [hT, ratio_eq hn hL, exp_neg, ← hw]
    have : w⁻¹ * (exp ((s.n + 1) * s.Lam) - 1) / (exp (s.n * s.Lam) - 1) * (s.x * w)
        = s.x * (exp ((s.n + 1) * s.Lam) - 1) / (exp (s.n * s.Lam) - 1) := by
      field_simp
    rw [this, div_le_iff₀ hE]
    exact h2
  have h4 : T ^ 2 * (s.x * s.y) ≤ s.Kmax ^ 2 := by
    have : T ^ 2 * (s.x * s.y) = (T * (s.x * w)) ^ 2 := by
      rw [hye, ← hw2]; ring
    rw [this]
    exact pow_le_pow_left₀ (by positivity) h3 2
  have h5 : T ^ 2 < s.Kmax ^ 2 / s.Qmin := by
    rw [lt_div_iff₀ hQ0]
    have : 0 < T ^ 2 := by positivity
    nlinarith
  have := log_lt_log (by positivity) h5
  rw [log_pow] at this
  simpa [A₂] using this

/-- **Case II, threshold.** -/
theorem caseII_threshold (hM : 0 < s.M) : 2 * log (1 + 1 / s.n) < s.A₂ := by
  obtain ⟨hn, h⟩ := s.caseII hM
  have hL := s.Lam_pos
  refine lt_trans ?_ h
  have hb : 0 < sinh (s.n * s.Lam / 2) := sinh_pos_iff.2 (by positivity)
  have hc : 1 < 1 + 1 / s.n := by
    have : 0 < 1 / s.n := by positivity
    linarith
  have := mul_sinh_lt hc (show 0 < s.n * s.Lam / 2 by positivity)
  rw [show (1 + 1 / s.n) * (s.n * s.Lam / 2) = (s.n + 1) * s.Lam / 2 by field_simp] at this
  have := log_lt_log (by linarith) ((lt_div_iff₀ hb).2 this)
  linarith

/-- **Case I.** Without net antagonism. -/
theorem caseI (hM : s.M ≤ 0) :
    s.Lam < s.A₁ ∧
      log (sinh ((s.A₁ + s.Lam) / 4) / sinh ((s.A₁ - s.Lam) / 4)) ≤ s.n * s.Lam / 2 := by
  obtain ⟨h1, h2, h3⟩ := s.coreI hM
  have hx := s.hx
  have hy := s.hy
  have hk := s.hKmin
  have hq : 0 < s.Kmax := hy.trans h2
  have eA : s.A₁ = log s.Kmax - log s.Kmin := log_div hq.ne' hk.ne'
  have eL : s.Lam = log s.y - log s.x := log_div hy.ne' hx.ne'
  have l1 := log_lt_log hk h1
  have l2 := log_lt_log hx s.hxy
  have l3 := log_lt_log hy h2
  have hlt : s.Lam < s.A₁ := by rw [eA, eL]; linarith
  refine ⟨hlt, ?_⟩
  have := (sq_bound l1 l2 l3 (R := (s.y / s.x) ^ s.n)
    (by simpa only [exp_log hx, exp_log hy, exp_log hk, exp_log hq] using h3)).2
  rw [← eA, ← eL, s.rpow_eq] at this
  have hL := s.Lam_pos
  have p1 : 0 < sinh ((s.A₁ + s.Lam) / 4) := sinh_pos_iff.2 (by linarith)
  have p2 : 0 < sinh ((s.A₁ - s.Lam) / 4) := sinh_pos_iff.2 (by linarith)
  have h4 : (sinh ((s.A₁ + s.Lam) / 4) / sinh ((s.A₁ - s.Lam) / 4)) ^ 2
      ≤ exp (s.n * s.Lam) := by
    rw [div_pow, div_le_iff₀ (by positivity)]
    exact this
  have h5 := log_le_log (by positivity) h4
  rw [log_exp, log_pow] at h5
  push_cast at h5
  linarith

/-- **Case I, threshold.** First-order autocatalysis can never do it. -/
theorem caseI_threshold (hM : s.M ≤ 0) : 1 < s.n ∧ 4 * artanh (1 / s.n) < s.A₁ := by
  obtain ⟨h1, h2⟩ := s.caseI hM
  have hL := s.Lam_pos
  have hu : 0 < s.A₁ / 4 := by linarith
  have h3 := coth_lt_log (u := s.A₁ / 4) (v := s.Lam / 4) (by linarith) (by linarith)
  rw [← add_div, ← sub_div] at h3
  have hs : 0 < sinh (s.A₁ / 4) := sinh_pos_iff.2 hu
  have hcs := sinh_lt_cosh (s.A₁ / 4)
  have h4 : cosh (s.A₁ / 4) / sinh (s.A₁ / 4) < s.n := by nlinarith
  have hn : 1 < s.n := ((one_lt_div hs).2 hcs).trans h4
  refine ⟨hn, ?_⟩
  have hn0 : 0 < s.n := by linarith
  have h5 : 1 / s.n < tanh (s.A₁ / 4) := by
    rw [tanh_eq_sinh_div_cosh, div_lt_div_iff₀ hn0 (cosh_pos _)]
    rw [div_lt_iff₀ hs] at h4
    linarith
  have h6 := artanh_lt_artanh (by have : 0 < 1 / s.n := by positivity
                                  linarith) (tanh_lt_one _) h5
  rw [artanh_tanh] at h6
  linarith

end SteadyState

/-! ### Scope and sharpness -/

/-- Imperfectly selective autocatalysis `k [X]^n + k' [X̄]^n` meets the `order` hypothesis. -/
theorem leaky_order {x y n k k' : ℝ} (hx : 0 < x) (hxy : x < y) (hn : 0 ≤ n)
    (hk' : 0 ≤ k') (hkk : k' ≤ k) :
    k * x ^ n + k' * y ^ n ≤ k * y ^ n + k' * x ^ n ∧
      k * y ^ n + k' * x ^ n ≤ (y / x) ^ n * (k * x ^ n + k' * y ^ n) := by
  have hy := hx.trans hxy
  have h1 : x ^ n ≤ y ^ n := rpow_le_rpow hx.le hxy.le hn
  have hxn : 0 < x ^ n := rpow_pos_of_pos hx n
  refine ⟨by nlinarith, ?_⟩
  rw [div_rpow hy.le hx.le, div_mul_eq_mul_div, le_div_iff₀ hxn]
  have : x ^ n * x ^ n ≤ y ^ n * y ^ n := mul_le_mul h1 h1 hxn.le (hxn.le.trans h1)
  nlinarith

/-- **Case II is sharp**: every affinity above the bound is realised, by one channel
and one pair reaction. -/
theorem caseII_sharp {n L A : ℝ} (hn : 0 < n) (hL : 0 < L)
    (hA : 2 * log (sinh ((n + 1) * L / 2) / sinh (n * L / 2)) < A) :
    ∃ s : SteadyState (Fin 1) (Fin 1), s.n = n ∧ s.Lam = L ∧ s.A₂ = A ∧ 0 < s.M := by
  set T := sinh ((n + 1) * L / 2) / sinh (n * L / 2) with hT
  have hT0 : 0 < T := div_pos (sinh_pos_iff.2 (by positivity)) (sinh_pos_iff.2 (by positivity))
  set w := exp (L / 2) with hw
  have hw0 : 0 < w := exp_pos _
  have hw2 : exp L = w * w := by rw [hw, ← exp_add]; ring_nf
  have hw1 : 1 < w := one_lt_exp_iff.2 (by positivity)
  have hE : 0 < exp (n * L) - 1 := by
    have := one_lt_exp_iff.2 (mul_pos hn hL); linarith
  have hmul : exp ((n + 1) * L) = exp (n * L) * (w * w) := by
    rw [← hw2, ← exp_add]; ring_nf
  -- x = 1/w, y = w, K = T
  have hTe : T * w * (exp (n * L) - 1) = exp (n * L) * (w * w) - 1 := by
    rw [hT, ratio_eq hn hL, exp_neg, ← hw, ← hmul]
    field_simp
  have hQ : T ^ 2 * exp (-A) < 1 := by
    have : log (T ^ 2) < A := by rw [log_pow]; exact_mod_cast hA
    have := (log_lt_iff_lt_exp (by positivity)).1 this
    rw [exp_neg, ← div_eq_mul_inv, div_lt_one (exp_pos _)]
    exact this
  have hT1 : w⁻¹ < T := by
    have h : 1 < T * w := by
      have hww : 0 < w * w - 1 := by nlinarith
      have : 0 < (T * w - 1) * (exp (n * L) - 1) := by
        nlinarith [mul_pos (exp_pos (n * L)) hww]
      have := pos_of_mul_pos_left this hE.le
      linarith
    rw [inv_lt_iff_one_lt_mul₀ hw0]; linarith
  have hyx : w / w⁻¹ = exp L := by rw [hw2]; field_simp
  have hR : (w / w⁻¹) ^ n = exp (n * L) := by
    rw [hyx, ← exp_mul, mul_comm]
  have hd : 0 < 1 - T ^ 2 * exp (-A) := by linarith
  have hxyw : w⁻¹ * w = 1 := inv_mul_cancel₀ hw0.ne'
  refine ⟨{
    x := w⁻¹, y := w, n := n, Kmin := T, Kmax := T, Qmin := T ^ 2 * exp (-A)
    K := fun _ => T, rL := fun _ => 1, rD := fun _ => exp (n * L)
    p := fun _ => (T - w⁻¹) / (1 - T ^ 2 * exp (-A)), Q := fun _ => T ^ 2 * exp (-A)
    hx := by positivity
    hxy := (inv_lt_one_of_one_lt₀ hw1).trans hw1
    hKmin := hT0
    hQmin := by positivity
    hK := fun _ => ⟨le_rfl, le_rfl⟩
    hQ := fun _ => le_rfl
    hp := fun _ => div_nonneg (by linarith) hd.le
    hr := fun _ => zero_le_one
    active := ⟨0, one_pos⟩
    order := fun _ => ⟨by linarith, by rw [hR, mul_one]⟩
    balL := by
      simp only [Finset.univ_unique, Finset.sum_singleton, hxyw]
      rw [div_mul_cancel₀ _ hd.ne', one_mul]
    balD := by
      simp only [Finset.univ_unique, Finset.sum_singleton, hxyw]
      rw [div_mul_cancel₀ _ hd.ne']
      have : w * (exp (n * L) * (T - w)) = w * (T - w⁻¹) := by
        rw [mul_sub w T, mul_inv_cancel₀ hw0.ne']; linarith
      exact mul_left_cancel₀ hw0.ne' this }, rfl, ?_, ?_, ?_⟩
  · simp only [SteadyState.Lam]; rw [hyx, log_exp]
  · simp only [SteadyState.A₂]
    rw [show T ^ 2 / (T ^ 2 * exp (-A)) = exp A by rw [exp_neg]; field_simp, log_exp]
  · simp only [SteadyState.M, Finset.univ_unique, Finset.sum_singleton, hxyw]
    rw [div_mul_cancel₀ _ hd.ne']; linarith

/-- **Case I is sharp**: equality is attained, by two channels and no pair reaction. -/
theorem caseI_sharp {L A : ℝ} (hL : 0 < L) (hA : L < A) :
    ∃ s : SteadyState (Fin 2) (Fin 0), s.Lam = L ∧ s.A₁ = A ∧ s.M = 0 ∧
      log (sinh ((A + L) / 4) / sinh ((A - L) / 4)) = s.n * L / 2 := by
  have p1 : 0 < sinh ((A + L) / 4) := sinh_pos_iff.2 (by linarith)
  have p2 : 0 < sinh ((A - L) / 4) := sinh_pos_iff.2 (by linarith)
  obtain ⟨n, hnL⟩ : ∃ n, n * L = 2 * log (sinh ((A + L) / 4) / sinh ((A - L) / 4)) :=
    ⟨_, div_mul_cancel₀ _ hL.ne'⟩
  set u := exp (A / 2) with hu
  set w := exp (L / 2) with hw
  have hu0 : 0 < u := exp_pos _
  have hw0 : 0 < w := exp_pos _
  have hw1 : 1 < w := one_lt_exp_iff.2 (by positivity)
  have hwu : w < u := exp_lt_exp.2 (by linarith)
  have hi : u⁻¹ < w⁻¹ := (inv_lt_inv₀ hu0 hw0).2 hwu
  have hww : w⁻¹ < 1 := inv_lt_one_of_one_lt₀ hw1
  have hyx : w / w⁻¹ = exp L := by
    rw [div_inv_eq_mul, hw, ← exp_add]; ring_nf
  have hR : (w / w⁻¹) ^ n = exp (n * L) := by rw [hyx, ← exp_mul, mul_comm]
  have hS : exp (n * L) = (sinh ((A + L) / 4) / sinh ((A - L) / 4)) ^ 2 := by
    rw [hnL, ← exp_log (show 0 < (sinh ((A + L) / 4) / sinh ((A - L) / 4)) ^ 2 by positivity),
      log_pow]
    norm_num
  have half : ∀ z, sinh z ^ 2 = (cosh (2 * z) - 1) / 2 := by
    intro z; rw [cosh_two_mul, cosh_sq]; ring
  have c1 : 2 * sinh ((A + L) / 4) ^ 2 = (u * w + (u * w)⁻¹) / 2 - 1 := by
    rw [half, cosh_eq, exp_neg,
      show 2 * ((A + L) / 4) = A / 2 + L / 2 by ring, exp_add]; ring
  have c2 : 2 * sinh ((A - L) / 4) ^ 2 = (u * w⁻¹ + (u * w⁻¹)⁻¹) / 2 - 1 := by
    rw [half, cosh_eq, exp_neg,
      show 2 * ((A - L) / 4) = A / 2 - L / 2 by ring, exp_sub, div_eq_mul_inv]; ring
  have bal : (w - u⁻¹) * (u - w⁻¹) = exp (n * L) * ((w⁻¹ - u⁻¹) * (u - w)) := by
    have l : (w - u⁻¹) * (u - w⁻¹) = 4 * sinh ((A + L) / 4) ^ 2 := by
      rw [show 4 * sinh ((A + L) / 4) ^ 2 = 2 * (2 * sinh ((A + L) / 4) ^ 2) by ring, c1]
      field_simp; ring
    have r : (w⁻¹ - u⁻¹) * (u - w) = 4 * sinh ((A - L) / 4) ^ 2 := by
      rw [show 4 * sinh ((A - L) / 4) ^ 2 = 2 * (2 * sinh ((A - L) / 4) ^ 2) by ring, c2]
      field_simp; ring
    rw [l, r, hS]; field_simp
  have hE : 1 ≤ exp (n * L) := by
    rw [hS]
    refine one_le_pow₀ ((one_le_div p2).2 (sinh_le_sinh.2 (by linarith)))
  have hd : 0 < u - w⁻¹ := by linarith
  have hr : 0 < (w⁻¹ - u⁻¹) / (u - w⁻¹) := div_pos (by linarith) hd
  refine ⟨{
    x := w⁻¹, y := w, n := n, Kmin := u⁻¹, Kmax := u, Qmin := 1
    K := ![u⁻¹, u]
    rL := ![1, (w⁻¹ - u⁻¹) / (u - w⁻¹)]
    rD := ![1, exp (n * L) * ((w⁻¹ - u⁻¹) / (u - w⁻¹))]
    p := fun _ => 0, Q := fun _ => 1
    hx := by positivity
    hxy := by linarith
    hKmin := by positivity
    hQmin := one_pos
    hK := by intro j; fin_cases j <;> simp <;> linarith
    hQ := fun _ => le_rfl
    hp := fun _ => le_rfl
    hr := by intro j; fin_cases j <;> simp [hr.le]
    active := ⟨0, by simp⟩
    order := by
      intro j
      rw [hR]
      fin_cases j
      · simpa using hE
      · simpa using le_mul_of_one_le_left hr.le hE
    balL := by
      simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one,
        Finset.univ_eq_empty, Finset.sum_empty]
      rw [div_mul_cancel₀ _ hd.ne']; ring
    balD := by
      simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one,
        Finset.univ_eq_empty, Finset.sum_empty]
      have : exp (n * L) * ((w⁻¹ - u⁻¹) / (u - w⁻¹)) * (u - w) = w - u⁻¹ := by
        rw [mul_assoc, div_mul_eq_mul_div, ← mul_div_assoc, ← bal, mul_div_cancel_right₀ _ hd.ne']
      rw [this]; ring }, ?_, ?_, ?_, ?_⟩
  · simp only [SteadyState.Lam]; rw [hyx, log_exp]
  · simp only [SteadyState.A₁]
    rw [div_inv_eq_mul, hu, ← exp_add, log_exp]; ring
  · simp [SteadyState.M]
  · change _ = n * L / 2
    rw [hnL]; ring

end Homochirality

#print axioms Homochirality.SteadyState.caseI
#print axioms Homochirality.SteadyState.caseI_threshold
#print axioms Homochirality.SteadyState.caseII
#print axioms Homochirality.SteadyState.caseII_threshold
#print axioms Homochirality.leaky_order
#print axioms Homochirality.caseI_sharp
#print axioms Homochirality.caseII_sharp
