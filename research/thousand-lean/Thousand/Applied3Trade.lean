import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Tactic

/-! # The two-by-two model of trade: Stolper–Samuelson, Rybczynski and Heckscher–Ohlin

Two goods are produced from two factors, labour (price `w`) and capital (price `r`), with constant returns to scale. Firms minimize
costs, there is perfect competition (zero profits) and both factors are fully employed. -/

namespace Thousand.Trade

open Filter Topology Set

/-- A technology with constant returns to scale. -/
structure Technology where
  /-- the pairs (labour, capital) with which one unit of the good can be produced -/
  inputs : Set (ℝ × ℝ)
  /-- the inputs per unit that the firms choose at the factor prices `w`, `r` -/
  dem : ℝ → ℝ → ℝ × ℝ
  mem : ∀ {w r}, 0 < w → 0 < r → dem w r ∈ inputs
  pos : ∀ {w r}, 0 < w → 0 < r → 0 < (dem w r).1 ∧ 0 < (dem w r).2
  /-- the choice minimizes the cost -/
  min : ∀ {w r}, 0 < w → 0 < r → ∀ v ∈ inputs, w * (dem w r).1 + r * (dem w r).2 ≤ w * v.1 + r * v.2
  /-- the choice depends continuously on the factor prices -/
  cont : ∀ {w r}, 0 < w → 0 < r → ContinuousAt (fun q : ℝ × ℝ => dem q.1 q.2) (w, r)

namespace Technology

/-- The cost of one unit. -/
def cost (T : Technology) (w r : ℝ) : ℝ := w * (T.dem w r).1 + r * (T.dem w r).2

variable (T : Technology) {w r w' r' : ℝ}

theorem cost_pos (hw : 0 < w) (hr : 0 < r) : 0 < T.cost w r := by
  have := T.pos hw hr; exact add_pos (mul_pos hw this.1) (mul_pos hr this.2)

theorem cost_le (hw : 0 < w) (hr : 0 < r) (hw' : 0 < w') (hr' : 0 < r') :
    T.cost w' r' ≤ w' * (T.dem w r).1 + r' * (T.dem w r).2 := T.min hw' hr' _ (T.mem hw hr)

theorem cost_smul {t : ℝ} (ht : 0 < t) (hw : 0 < w) (hr : 0 < r) : T.cost (t * w) (t * r) = t * T.cost w r := by
  refine le_antisymm ?_ ?_
  · refine (T.cost_le hw hr (mul_pos ht hw) (mul_pos ht hr)).trans_eq ?_; rw [cost]; ring
  · have := T.cost_le (mul_pos ht hw) (mul_pos ht hr) hw hr
    have := mul_le_mul_of_nonneg_left this ht.le
    refine this.trans_eq ?_; rw [cost]; ring

theorem cost_strictMono_right (hw : 0 < w) (hr : 0 < r) (h : r < r') : T.cost w r < T.cost w r' := by
  have hr' := hr.trans h
  refine (T.cost_le hw hr' hw hr).trans_lt ?_
  have := mul_lt_mul_of_pos_right h (T.pos hw hr').2
  rw [cost]; linarith

theorem cost_strictMono_left (hw : 0 < w) (hr : 0 < r) (h : w < w') : T.cost w r < T.cost w' r := by
  have hw' := hw.trans h
  refine (T.cost_le hw' hr hw hr).trans_lt ?_
  have := mul_lt_mul_of_pos_right h (T.pos hw' hr).1
  rw [cost]; linarith

/-- Shephard's lemma: the derivative of the unit cost is the input per unit. -/
theorem hasDerivAt_cost (hw : 0 < w) (hr : 0 < r) : HasDerivAt (fun w => T.cost w r) (T.dem w r).1 w := by
  rw [hasDerivAt_iff_tendsto_slope]
  have hc : Tendsto (fun v => (T.dem v r).1) (𝓝 w) (𝓝 (T.dem w r).1) :=
    (continuous_fst.tendsto _).comp ((T.cont hw hr).comp (f := fun v : ℝ => (v, r)) (by fun_prop))
  have h0 : Tendsto (fun v => |(T.dem v r).1 - (T.dem w r).1|) (𝓝[≠] w) (𝓝 0) := by
    have := (hc.sub_const (T.dem w r).1).abs
    rw [sub_self, abs_zero] at this; exact this.mono_left nhdsWithin_le_nhds
  rw [tendsto_iff_norm_sub_tendsto_zero]
  refine squeeze_zero' (.of_forall fun _ => norm_nonneg _) ?_ h0
  filter_upwards [self_mem_nhdsWithin, nhdsWithin_le_nhds (lt_mem_nhds hw)] with v hv hv0
  have a1 := T.cost_le hw hr hv0 hr
  have a2 := T.cost_le hv0 hr hw hr
  rw [Real.norm_eq_abs, slope_def_field]
  have hne : v - w ≠ 0 := sub_ne_zero.2 hv
  rw [show (T.cost v r - T.cost w r) / (v - w) - (T.dem w r).1 = (T.cost v r - T.cost w r - (T.dem w r).1 * (v - w)) / (v - w) by
    field_simp, abs_div, div_le_iff₀ (abs_pos.2 hne), ← abs_mul]
  have b1 : T.cost v r - T.cost w r - (T.dem w r).1 * (v - w) ≤ 0 := by rw [cost] at a1 ⊢; rw [cost]; linarith
  have b2 : ((T.dem v r).1 - (T.dem w r).1) * (v - w) ≤ T.cost v r - T.cost w r - (T.dem w r).1 * (v - w) := by
    rw [cost] at a2 ⊢; rw [cost]; linarith
  rw [abs_of_nonpos b1, abs_of_nonpos (b2.trans b1)]; linarith

end Technology

/-- The first good uses labour more intensively than the second one, at all factor prices: its ratio of labour to capital is
larger. -/
def LabourIntensive (T₁ T₂ : Technology) : Prop :=
  ∀ w r, 0 < w → 0 < r → (T₂.dem w r).1 / (T₂.dem w r).2 < (T₁.dem w r).1 / (T₁.dem w r).2

section

variable {T₁ T₂ : Technology} {w r w' r' : ℝ}

theorem ratio_strictMono (hT : LabourIntensive T₁ T₂) : StrictMonoOn (fun w => T₁.cost w 1 / T₂.cost w 1) (Ioi 0) := by
  have hd : ∀ w ∈ Ioi (0 : ℝ), HasDerivAt (fun w => T₁.cost w 1 / T₂.cost w 1)
      (((T₁.dem w 1).1 * T₂.cost w 1 - T₁.cost w 1 * (T₂.dem w 1).1) / T₂.cost w 1 ^ 2) w := fun w hw =>
    (T₁.hasDerivAt_cost hw one_pos).div (T₂.hasDerivAt_cost hw one_pos) (T₂.cost_pos hw one_pos).ne'
  refine strictMonoOn_of_deriv_pos (convex_Ioi 0) (fun w hw => (hd w hw).continuousAt.continuousWithinAt) ?_
  intro w hw
  rw [interior_Ioi] at hw
  rw [(hd w hw).deriv]
  refine div_pos ?_ (pow_pos (T₂.cost_pos hw one_pos) 2)
  have h := hT w 1 hw one_pos
  rw [div_lt_div_iff₀ (T₂.pos hw one_pos).2 (T₁.pos hw one_pos).2] at h
  rw [Technology.cost, Technology.cost]; nlinarith

theorem cost_eq (T : Technology) (hw : 0 < w) (hr : 0 < r) : T.cost w r = r * T.cost (w / r) 1 := by
  rw [← T.cost_smul hr (div_pos hw hr) one_pos, mul_one, mul_div_cancel₀ _ hr.ne']

theorem cost_eq' (T : Technology) (hw : 0 < w) (hr : 0 < r) : T.cost w r = w * T.cost 1 (r / w) := by
  rw [← T.cost_smul hw one_pos (div_pos hr hw), mul_one, mul_div_cancel₀ _ hw.ne']

theorem cost_ratio (hw : 0 < w) (hr : 0 < r) : T₁.cost w r / T₂.cost w r = T₁.cost (w / r) 1 / T₂.cost (w / r) 1 := by
  rw [cost_eq T₁ hw hr, cost_eq T₂ hw hr, mul_div_mul_left _ _ hr.ne']

/-- The factor prices are determined by the prices of the goods. -/
theorem factor_prices_unique (hT : LabourIntensive T₁ T₂) (hw : 0 < w) (hr : 0 < r) (hw' : 0 < w') (hr' : 0 < r')
    (h1 : T₁.cost w r = T₁.cost w' r') (h2 : T₂.cost w r = T₂.cost w' r') : w = w' ∧ r = r' := by
  have h := cost_ratio (T₁ := T₁) (T₂ := T₂) hw hr
  rw [h1, h2, cost_ratio hw' hr'] at h
  have h3 : w' / r' = w / r := (ratio_strictMono hT).injOn (div_pos hw' hr') (div_pos hw hr) h
  have h4 := cost_eq T₁ hw hr
  rw [h1, cost_eq T₁ hw' hr', h3] at h4
  have h5 := mul_right_cancel₀ (T₁.cost_pos (div_pos hw hr) one_pos).ne' h4
  rw [h5] at h3
  exact ⟨((div_left_inj' hr.ne').1 h3).symm, h5.symm⟩

/-- Q977912, **Stolper–Samuelson theorem**: in two equilibria with zero profits in both sectors, let the first good be labour-intensive and
let its price rise in comparison with the other one (`p₂' / p₂ < p₁' / p₁`). Then the wage rises by a larger factor than both prices
and the return to capital by a smaller factor than both prices. So the real return of the factor that is used intensively in the
good whose relative price rises goes up in terms of both goods, and the real return of the other factor goes down in terms of both
goods. -/
theorem stolper_samuelson (hT : LabourIntensive T₁ T₂) {p₁ p₂ p₁' p₂' : ℝ} (hw : 0 < w) (hr : 0 < r) (hw' : 0 < w') (hr' : 0 < r')
    (h1 : p₁ = T₁.cost w r) (h2 : p₂ = T₂.cost w r) (h1' : p₁' = T₁.cost w' r') (h2' : p₂' = T₂.cost w' r')
    (hp : p₂' / p₂ < p₁' / p₁) :
    r' / r < p₂' / p₂ ∧ p₁' / p₁ < w' / w ∧
      (w / p₁ < w' / p₁' ∧ w / p₂ < w' / p₂') ∧ (r' / p₁' < r / p₁ ∧ r' / p₂' < r / p₂) := by
  have q1 : 0 < p₁ := h1 ▸ T₁.cost_pos hw hr
  have q2 : 0 < p₂ := h2 ▸ T₂.cost_pos hw hr
  have q1' : 0 < p₁' := h1' ▸ T₁.cost_pos hw' hr'
  have q2' : 0 < p₂' := h2' ▸ T₂.cost_pos hw' hr'
  have h3 : p₁ / p₂ < p₁' / p₂' := by
    rw [div_lt_div_iff₀ q2 q1] at hp; rw [div_lt_div_iff₀ q2 q2']; linarith
  rw [h1, h2, h1', h2', cost_ratio hw hr, cost_ratio hw' hr'] at h3
  have h4 : w / r < w' / r' := ((ratio_strictMono hT).lt_iff_lt (div_pos hw hr) (div_pos hw' hr')).1 h3
  have h5 : r' / w' < r / w := by
    rw [div_lt_div_iff₀ hr hr'] at h4; rw [div_lt_div_iff₀ hw' hw]; linarith
  have a1 : r' / r < p₂' / p₂ := by
    rw [h2, h2', cost_eq T₂ hw hr, cost_eq T₂ hw' hr', div_lt_div_iff₀ hr (mul_pos hr (T₂.cost_pos (div_pos hw hr) one_pos))]
    have := T₂.cost_strictMono_left (div_pos hw hr) one_pos h4
    nlinarith [mul_pos hr hr']
  have a2 : p₁' / p₁ < w' / w := by
    rw [h1, h1', cost_eq' T₁ hw hr, cost_eq' T₁ hw' hr', div_lt_div_iff₀ (mul_pos hw (T₁.cost_pos one_pos (div_pos hr hw))) hw]
    have := T₁.cost_strictMono_right one_pos (div_pos hr' hw') h5
    nlinarith [mul_pos hw hw']
  have a3 := hp.trans a2
  have a4 := a1.trans hp
  refine ⟨a1, a2, ⟨?_, ?_⟩, ?_, ?_⟩
  · rw [div_lt_div_iff₀ q1 hw] at a2; rw [div_lt_div_iff₀ q1 q1']; linarith
  · rw [div_lt_div_iff₀ q2 hw] at a3; rw [div_lt_div_iff₀ q2 q2']; linarith
  · rw [div_lt_div_iff₀ hr q1] at a4; rw [div_lt_div_iff₀ q1' q1]; linarith
  · rw [div_lt_div_iff₀ hr q2] at a1; rw [div_lt_div_iff₀ q2' q2]; linarith

/-- The production side of an equilibrium of a country: at the prices `p₁, p₂` of the goods and the factor prices `w, r`, both goods are
produced with zero profit, and the endowment `L, K` with labour and capital is fully employed by the outputs `y₁, y₂`. -/
structure Production (T₁ T₂ : Technology) (p₁ p₂ L K w r y₁ y₂ : ℝ) : Prop where
  w_pos : 0 < w
  r_pos : 0 < r
  zero_profit₁ : p₁ = T₁.cost w r
  zero_profit₂ : p₂ = T₂.cost w r
  y₁_pos : 0 < y₁
  y₂_pos : 0 < y₂
  labour : (T₁.dem w r).1 * y₁ + (T₂.dem w r).1 * y₂ = L
  capital : (T₁.dem w r).2 * y₁ + (T₂.dem w r).2 * y₂ = K

/-- Q1348736, **Rybczynski theorem**: let the prices of the goods be fixed, let the first good be labour-intensive, and let the endowment with
labour grow in comparison with capital (`K' / K < L' / L`). Then the output of the labour-intensive good grows by a larger factor
than both endowments and the output of the other good by a smaller factor than both. In particular, if only labour grows, then the
output of the labour-intensive good rises more than proportionally, and the output of the other good falls. -/
theorem rybczynski (hT : LabourIntensive T₁ T₂) {p₁ p₂ L K y₁ y₂ L' K' y₁' y₂' : ℝ}
    (h : Production T₁ T₂ p₁ p₂ L K w r y₁ y₂) (h' : Production T₁ T₂ p₁ p₂ L' K' w' r' y₁' y₂') (hLK : K' / K < L' / L) :
    (L' / L < y₁' / y₁ ∧ y₂' / y₂ < K' / K) ∧ (K' = K → L' / L < y₁' / y₁ ∧ y₁ < y₁' ∧ y₂' < y₂) := by
  obtain ⟨rfl, rfl⟩ := factor_prices_unique hT h.w_pos h.r_pos h'.w_pos h'.r_pos (h.zero_profit₁.symm.trans h'.zero_profit₁)
    (h.zero_profit₂.symm.trans h'.zero_profit₂)
  obtain ⟨a1, b1⟩ := T₁.pos h.w_pos h.r_pos
  obtain ⟨a2, b2⟩ := T₂.pos h.w_pos h.r_pos
  have hi := hT w r h.w_pos h.r_pos
  rw [div_lt_div_iff₀ b2 b1] at hi
  have hy1 := h.y₁_pos
  have hy2 := h.y₂_pos
  have e1 := h.labour
  have e2 := h.capital
  have e1' := h'.labour
  have e2' := h'.capital
  generalize (T₁.dem w r).1 = a at *
  generalize (T₁.dem w r).2 = b at *
  generalize (T₂.dem w r).1 = c at *
  generalize (T₂.dem w r).2 = d at *
  have hL : 0 < L := by rw [← e1]; positivity
  have hK : 0 < K := by rw [← e2]; positivity
  -- the comparison of the two sectors
  have key : y₂' * y₁ < y₁' * y₂ := by
    rw [div_lt_div_iff₀ hK hL] at hLK
    have : (a * d - c * b) * (y₂' * y₁ - y₁' * y₂) = K' * L - L' * K := by rw [← e1, ← e2, ← e1', ← e2']; ring
    have h1 : (a * d - c * b) * (y₂' * y₁ - y₁' * y₂) < 0 := by rw [this]; linarith
    have := neg_of_mul_neg_right h1 (by linarith); linarith
  have r1 : L' / L < y₁' / y₁ := by
    rw [div_lt_div_iff₀ hL hy1, ← e1, ← e1']; nlinarith
  have r2 : y₂' / y₂ < K' / K := by
    rw [div_lt_div_iff₀ hy2 hK, ← e2, ← e2']; nlinarith
  refine ⟨⟨r1, r2⟩, fun hKK => ⟨r1, ?_, ?_⟩⟩
  · rw [hKK, div_self hK.ne'] at hLK
    exact (one_lt_div hy1).1 (hLK.trans r1)
  · rw [hKK, div_self hK.ne'] at r2
    exact (div_lt_one hy2).1 r2

/-- The bundle `x` is the unique best choice for the utility function `u` in the budget set with the income `I`. -/
def Optimal (u : ℝ × ℝ → ℝ) (p₁ p₂ I : ℝ) (x : ℝ × ℝ) : Prop :=
  (0 ≤ x.1 ∧ 0 ≤ x.2 ∧ p₁ * x.1 + p₂ * x.2 ≤ I) ∧
    ∀ z : ℝ × ℝ, 0 ≤ z.1 → 0 ≤ z.2 → p₁ * z.1 + p₂ * z.2 ≤ I → z ≠ x → u z < u x

/-- Homothetic preferences: the order of two bundles does not change if both are scaled by the same factor. -/
def Homothetic (u : ℝ × ℝ → ℝ) : Prop := ∀ x y : ℝ × ℝ, ∀ t : ℝ, 0 < t → u x < u y → u (t • x) < u (t • y)

theorem optimal_smul {u : ℝ × ℝ → ℝ} (hu : Homothetic u) {p₁ p₂ I I' : ℝ} {x x' : ℝ × ℝ} (hI : 0 < I) (hI' : 0 < I')
    (h : Optimal u p₁ p₂ I x) (h' : Optimal u p₁ p₂ I' x') : x' = (I' / I) • x := by
  by_contra hne
  have ht : 0 < I' / I := div_pos hI' hI
  obtain ⟨⟨x1, x2, xb⟩, hx⟩ := h
  obtain ⟨⟨x1', x2', xb'⟩, hx'⟩ := h'
  have b1 := hx' ((I' / I) • x) (mul_nonneg ht.le x1) (mul_nonneg ht.le x2) (by
    have := mul_le_mul_of_nonneg_left xb ht.le
    rw [div_mul_cancel₀ _ hI.ne'] at this
    simp only [Prod.smul_fst, Prod.smul_snd, smul_eq_mul]; linarith) (Ne.symm hne)
  have hs : 0 < I / I' := div_pos hI hI'
  have b2 := hx ((I / I') • x') (mul_nonneg hs.le x1') (mul_nonneg hs.le x2') (by
    have := mul_le_mul_of_nonneg_left xb' hs.le
    rw [div_mul_cancel₀ _ hI'.ne'] at this
    simp only [Prod.smul_fst, Prod.smul_snd, smul_eq_mul]; linarith) (by
    rintro h; apply hne; rw [← h, smul_smul, div_mul_div_cancel₀ hI.ne', div_self hI'.ne', one_smul])
  have b3 := hu _ _ _ ht b2
  rw [smul_smul, div_mul_div_cancel₀ hI.ne', div_self hI'.ne', one_smul] at b3
  exact lt_asymm b1 b3

/-- An equilibrium of free trade between two countries with the same technologies and the same preferences. The goods have the same
prices in both countries, factors do not move between the countries. `L, K, w, r, y, x` are labour, capital, wage, return to
capital, output and consumption; a prime denotes the second country. -/
structure TradeEquilibrium (T₁ T₂ : Technology) (u : ℝ × ℝ → ℝ) (p₁ p₂ L K w r L' K' w' r' : ℝ) (y x y' x' : ℝ × ℝ) : Prop where
  prod : Production T₁ T₂ p₁ p₂ L K w r y.1 y.2
  prod' : Production T₁ T₂ p₁ p₂ L' K' w' r' y'.1 y'.2
  /-- the consumers spend the income of the factors of their country -/
  cons : Optimal u p₁ p₂ (w * L + r * K) x
  cons' : Optimal u p₁ p₂ (w' * L' + r' * K') x'
  /-- the world markets are cleared -/
  clear : x + x' = y + y'

/-- Q1143540, **Heckscher–Ohlin theorem**: two countries have the same technologies with constant returns (two goods, two factors, no
reversal of the factor intensities) and the same homothetic preferences, and trade freely. If the first country is relatively
abundant in labour, then it exports the labour-intensive good and imports the capital-intensive good. -/
theorem heckscher_ohlin (hT : LabourIntensive T₁ T₂) {u : ℝ × ℝ → ℝ} (hu : Homothetic u) {p₁ p₂ L K L' K' : ℝ} {y x y' x' : ℝ × ℝ}
    (h : TradeEquilibrium T₁ T₂ u p₁ p₂ L K w r L' K' w' r' y x y' x') (hLK : L' / K' < L / K) : x.1 < y.1 ∧ y.2 < x.2 := by
  obtain ⟨P, P', C, C', hc⟩ := h
  have pos : ∀ {L K w r y₁ y₂ : ℝ}, Production T₁ T₂ p₁ p₂ L K w r y₁ y₂ → 0 < L ∧ 0 < K ∧ w * L + r * K = p₁ * y₁ + p₂ * y₂ := by
    intro L K w r y₁ y₂ P
    obtain ⟨a1, b1⟩ := T₁.pos P.w_pos P.r_pos
    obtain ⟨a2, b2⟩ := T₂.pos P.w_pos P.r_pos
    have := P.y₁_pos
    have := P.y₂_pos
    refine ⟨by rw [← P.labour]; positivity, by rw [← P.capital]; positivity, ?_⟩
    rw [P.zero_profit₁, P.zero_profit₂, ← P.labour, ← P.capital, Technology.cost, Technology.cost]; ring
  obtain ⟨hL, hK, hI⟩ := pos P
  obtain ⟨hL', hK', hI'⟩ := pos P'
  have q1 : 0 < p₁ := P.zero_profit₁ ▸ T₁.cost_pos P.w_pos P.r_pos
  have q2 : 0 < p₂ := P.zero_profit₂ ▸ T₂.cost_pos P.w_pos P.r_pos
  have hR := (rybczynski hT P' P (by rw [div_lt_div_iff₀ hK' hL']; rw [div_lt_div_iff₀ hK' hK] at hLK; linarith)).1
  have hR2 : y.2 / y'.2 < y.1 / y'.1 := hR.2.trans ((by
    rw [div_lt_div_iff₀ hK' hL']; rw [div_lt_div_iff₀ hK' hK] at hLK; linarith : K / K' < L / L').trans hR.1)
  rw [div_lt_div_iff₀ P'.y₂_pos P'.y₁_pos] at hR2
  have i1 : 0 < p₁ * y.1 + p₂ * y.2 := by have := P.y₁_pos; have := P.y₂_pos; positivity
  have i2 : 0 < p₁ * y'.1 + p₂ * y'.2 := by have := P'.y₁_pos; have := P'.y₂_pos; positivity
  rw [hI] at C; rw [hI'] at C'
  have hx := optimal_smul hu i1 i2 C C'
  have c1 : x.1 + x'.1 = y.1 + y'.1 := congrArg Prod.fst hc
  have c2 : x.2 + x'.2 = y.2 + y'.2 := congrArg Prod.snd hc
  have b1 := C.1.2.2
  have b2 := C'.1.2.2
  have hb : p₁ * x.1 + p₂ * x.2 = p₁ * y.1 + p₂ * y.2 := by
    have : p₁ * (x.1 + x'.1) + p₂ * (x.2 + x'.2) = p₁ * (y.1 + y'.1) + p₂ * (y.2 + y'.2) := by rw [c1, c2]
    linarith
  set I := p₁ * y.1 + p₂ * y.2 with hIdef
  set I' := p₁ * y'.1 + p₂ * y'.2 with hIdef'
  have x1 : x'.1 = I' / I * x.1 := by rw [hx]; rfl
  have x2 : x'.2 = I' / I * x.2 := by rw [hx]; rfl
  have d1 : x.1 * (I + I') = I * (y.1 + y'.1) := by
    rw [← c1, x1]; field_simp
  have d2 : x.2 * (I + I') = I * (y.2 + y'.2) := by
    rw [← c2, x2]; field_simp
  have hs : 0 < I + I' := by positivity
  constructor
  · have : (y.1 - x.1) * (I + I') = p₂ * (y.1 * y'.2 - y.2 * y'.1) := by
      rw [sub_mul, d1, hIdef, hIdef']; ring
    have h1 : 0 < (y.1 - x.1) * (I + I') := by rw [this]; exact mul_pos q2 (by linarith)
    linarith [pos_of_mul_pos_left h1 hs.le]
  · have : (x.2 - y.2) * (I + I') = p₁ * (y.1 * y'.2 - y.2 * y'.1) := by
      rw [sub_mul, d2, hIdef, hIdef']; ring
    have h1 : 0 < (x.2 - y.2) * (I + I') := by rw [this]; exact mul_pos q1 (by linarith)
    linarith [pos_of_mul_pos_left h1 hs.le]

end

/-! ### The model has an equilibrium -/

/-- Fixed input coefficients. -/
def fixed (a b : ℝ) (ha : 0 < a) (hb : 0 < b) : Technology where
  inputs := {(a, b)}
  dem _ _ := (a, b)
  mem _ _ := rfl
  pos _ _ := ⟨ha, hb⟩
  min _ _ v hv := by rw [mem_singleton_iff.1 hv]
  cont _ _ := continuousAt_const

/-- An example that satisfies all assumptions of the Heckscher–Ohlin theorem: fixed coefficients and perfect complements. -/
theorem example_equilibrium : LabourIntensive (fixed 2 1 two_pos one_pos) (fixed 1 2 one_pos two_pos) ∧
    Homothetic (fun x => min x.1 x.2) ∧
    TradeEquilibrium (fixed 2 1 two_pos one_pos) (fixed 1 2 one_pos two_pos) (fun x => min x.1 x.2) 3 3 5 4 1 1 4 5 1 1
      (2, 1) (3 / 2, 3 / 2) (1, 2) (3 / 2, 3 / 2) := by
  have opt : Optimal (fun x => min x.1 x.2) 3 3 9 (3 / 2, 3 / 2) := by
    refine ⟨⟨by norm_num, by norm_num, by norm_num⟩, fun z h1 h2 h3 h4 => ?_⟩
    simp only [min_self]
    by_contra hc
    rw [not_lt, le_min_iff] at hc
    exact h4 (Prod.ext (by simp only; linarith [hc.1, hc.2]) (by simp only; linarith [hc.1, hc.2]))
  refine ⟨fun w r _ _ => by simp only [fixed]; norm_num, fun x y t ht h => ?_, ⟨?_, ?_, ?_, ?_, ?_⟩⟩
  · simp only [Prod.smul_fst, Prod.smul_snd, smul_eq_mul, ← mul_min_of_nonneg _ _ ht.le]
    exact mul_lt_mul_of_pos_left h ht
  · constructor <;> norm_num [fixed, Technology.cost]
  · constructor <;> norm_num [fixed, Technology.cost]
  · convert opt using 1; norm_num
  · convert opt using 1; norm_num
  · ext <;> norm_num

end Thousand.Trade
