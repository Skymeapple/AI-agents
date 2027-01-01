import Discipline.EconomicsBrouwer

/-! # Existence of a competitive equilibrium in an exchange economy (70)

Kakutani's theorem is proved in `Discipline.EconomicsBrouwer`. It is applied to the correspondence that
sends prices `p` and bundles `x` to the prices that maximise the value of the excess demand of `x` and the
bundles demanded at `p` from a large box. -/

namespace Discipline.Equilibrium

open Set Filter Topology

variable {N G : Type*} [Fintype N] [Fintype G]

/-- A pure exchange economy: agents `N` with preferences on the bundles `x ≥ 0` of goods `G`
(`pref i x y`: agent `i` finds `x` at least as good as `y`) and endowments. -/
structure Economy (N G : Type*) where
  pref : N → (G → ℝ) → (G → ℝ) → Prop
  endow : N → G → ℝ

variable (e : Economy N G)

/-- The usual conditions: preferences are complete, transitive, continuous, convex and monotone, and every
agent owns something of every good. -/
structure Economy.Regular : Prop where
  total : ∀ i x y, 0 ≤ x → 0 ≤ y → e.pref i x y ∨ e.pref i y x
  trans : ∀ i x y z, 0 ≤ x → 0 ≤ y → 0 ≤ z → e.pref i x y → e.pref i y z → e.pref i x z
  upper_closed : ∀ i x, 0 ≤ x → IsClosed {z | 0 ≤ z ∧ e.pref i z x}
  lower_closed : ∀ i x, 0 ≤ x → IsClosed {z | 0 ≤ z ∧ e.pref i x z}
  convex : ∀ i x, 0 ≤ x → Convex ℝ {z | 0 ≤ z ∧ e.pref i z x}
  /-- more of every good is strictly better -/
  monotone : ∀ i x y, 0 ≤ x → (∀ g, x g < y g) → ¬ e.pref i x y
  endow_pos : ∀ i g, 0 < e.endow i g

/-- Competitive equilibrium: the prices are nonnegative and not all zero, every agent has a best
affordable bundle, demand does not exceed the endowment, and goods in excess supply are free. -/
structure Economy.Equilibrium (p : G → ℝ) (x : N → G → ℝ) : Prop where
  price_nonneg : 0 ≤ p
  price_ne : p ≠ 0
  nonneg : ∀ i, 0 ≤ x i
  budget : ∀ i, p ⬝ᵥ x i ≤ p ⬝ᵥ e.endow i
  optimal : ∀ i y, 0 ≤ y → p ⬝ᵥ y ≤ p ⬝ᵥ e.endow i → e.pref i (x i) y
  feasible : ∀ g, ∑ i, x i g ≤ ∑ i, e.endow i g
  free : ∀ g, ∑ i, x i g < ∑ i, e.endow i g → p g = 0

variable {e}

theorem continuous_val : Continuous fun z : (G → ℝ) × (G → ℝ) => z.1 ⬝ᵥ z.2 := by
  unfold dotProduct; fun_prop

theorem val_nonneg {p x : G → ℝ} (hp : 0 ≤ p) (hx : 0 ≤ x) : 0 ≤ p ⬝ᵥ x :=
  Finset.sum_nonneg fun g _ => mul_nonneg (hp g) (hx g)

/-- The demand of agent `i` at prices `p` from the bundles in `[0, M]`. Only the comparison with bundles
strictly inside the budget is asked for, which makes the graph closed. -/
def Economy.demand (e : Economy N G) (M : ℝ) (i : N) (p : G → ℝ) : Set (G → ℝ) :=
  {y | y ∈ Icc (0 : G → ℝ) (fun _ => M) ∧ p ⬝ᵥ y ≤ p ⬝ᵥ e.endow i ∧
    ∀ w ∈ Icc (0 : G → ℝ) (fun _ => M), p ⬝ᵥ w < p ⬝ᵥ e.endow i → e.pref i y w}

theorem demand_nonempty (he : e.Regular) {M : ℝ} (hM : 0 ≤ M) (i : N) {p : G → ℝ} (hp : 0 ≤ p) :
    (e.demand M i p).Nonempty := by
  set B : Set (G → ℝ) := Icc 0 (fun _ => M) ∩ {y | p ⬝ᵥ y ≤ p ⬝ᵥ e.endow i}
  have hBc : IsCompact B := isCompact_Icc.inter_right
    (isClosed_le (continuous_val.comp (by fun_prop : Continuous fun y : G → ℝ => (p, y)))
      continuous_const)
  have h0 : (0 : G → ℝ) ∈ B := ⟨⟨le_rfl, fun _ => hM⟩, by
    simpa using val_nonneg hp fun g => (he.endow_pos i g).le⟩
  haveI : Nonempty B := ⟨⟨0, h0⟩⟩
  have hcl : ∀ w : B, IsClosed (B ∩ {y | 0 ≤ y ∧ e.pref i y w}) := fun w =>
    hBc.isClosed.inter (he.upper_closed i w w.2.1.1)
  have hrefl : ∀ x : G → ℝ, 0 ≤ x → e.pref i x x := fun x hx => (he.total i x x hx hx).elim id id
  obtain ⟨y, hy⟩ := IsCompact.nonempty_iInter_of_directed_nonempty_isCompact_isClosed
    (fun w : B => B ∩ {y | 0 ≤ y ∧ e.pref i y w})
    (fun a b => by
      rcases he.total i a b a.2.1.1 b.2.1.1 with h | h
      · exact ⟨a, Subset.rfl, fun y hy => ⟨hy.1, hy.2.1,
          he.trans i y a b hy.2.1 a.2.1.1 b.2.1.1 hy.2.2 h⟩⟩
      · exact ⟨b, fun y hy => ⟨hy.1, hy.2.1,
          he.trans i y b a hy.2.1 b.2.1.1 a.2.1.1 hy.2.2 h⟩, Subset.rfl⟩)
    (fun w => ⟨w, w.2, w.2.1.1, hrefl _ w.2.1.1⟩)
    (fun w => hBc.of_isClosed_subset (hcl w) inter_subset_left) hcl
  rw [mem_iInter] at hy
  have hyB := (hy ⟨0, h0⟩).1
  exact ⟨y, hyB.1, hyB.2, fun w hw hlt => (hy ⟨w, hw, hlt.le⟩).2.2⟩

theorem demand_convex (he : e.Regular) (M : ℝ) (i : N) (p : G → ℝ) : Convex ℝ (e.demand M i p) := by
  intro y hy z hz a b ha hb hab
  refine ⟨convex_Icc _ _ hy.1 hz.1 ha hb hab, ?_, fun w hw hlt => ?_⟩
  · rw [dotProduct_add, dotProduct_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul]
    calc _ ≤ a * (p ⬝ᵥ e.endow i) + b * (p ⬝ᵥ e.endow i) :=
          add_le_add (mul_le_mul_of_nonneg_left hy.2.1 ha) (mul_le_mul_of_nonneg_left hz.2.1 hb)
      _ = _ := by rw [← add_mul, hab, one_mul]
  · exact (he.convex i w hw.1 ⟨hy.1.1, hy.2.2 w hw hlt⟩ ⟨hz.1.1, hz.2.2 w hw hlt⟩ ha hb hab).2

theorem demand_closed (he : e.Regular) (M : ℝ) (i : N) :
    IsClosed {z : (G → ℝ) × (G → ℝ) | z.2 ∈ e.demand M i z.1} := by
  have hc : ∀ w : G → ℝ, Continuous fun z : (G → ℝ) × (G → ℝ) => z.1 ⬝ᵥ w := fun w =>
    continuous_val.comp (by fun_prop : Continuous fun z : (G → ℝ) × (G → ℝ) => (z.1, w))
  have h : {z : (G → ℝ) × (G → ℝ) | z.2 ∈ e.demand M i z.1} =
      Prod.snd ⁻¹' Icc (0 : G → ℝ) (fun _ => M) ∩ ({z | z.1 ⬝ᵥ z.2 ≤ z.1 ⬝ᵥ e.endow i} ∩
        ⋂ w ∈ Icc (0 : G → ℝ) (fun _ => M),
          ({z | z.1 ⬝ᵥ e.endow i ≤ z.1 ⬝ᵥ w} ∪ Prod.snd ⁻¹' {y | 0 ≤ y ∧ e.pref i y w})) := by
    ext z
    simp only [Economy.demand, mem_setOf_eq, mem_inter_iff, mem_preimage, mem_iInter, mem_union]
    refine and_congr_right fun h1 => and_congr_right fun _ => forall₂_congr fun w _ => ?_
    rw [← not_lt, or_iff_not_imp_left, not_not]
    exact ⟨fun h hlt => ⟨h1.1, h hlt⟩, fun h hlt => (h hlt).2⟩
  rw [h]
  refine (isClosed_Icc.preimage continuous_snd).inter ((isClosed_le continuous_val (hc _)).inter
    (isClosed_biInter fun w hw => (isClosed_le (hc _) (hc _)).union
      ((he.upper_closed i w hw.1).preimage continuous_snd)))

/-- A bundle demanded from the box that lies well inside the box is a best affordable bundle. -/
theorem demand_optimal (he : e.Regular) {S : ℝ} {i : N} {p x : G → ℝ} (hp : 0 ≤ p)
    (hp1 : ∑ g, p g = 1) (hx : x ∈ e.demand (S + 1) i p) (hxS : ∀ g, x g ≤ S) {y : G → ℝ} (hy : 0 ≤ y)
    (hyb : p ⬝ᵥ y ≤ p ⬝ᵥ e.endow i) : e.pref i x y := by
  by_contra hno
  have hx0 : 0 ≤ x := hx.1.1
  have hw : 0 < p ⬝ᵥ e.endow i := by
    obtain ⟨g, -, hg⟩ := Finset.exists_ne_zero_of_sum_ne_zero (hp1.trans_ne one_ne_zero)
    exact Finset.sum_pos' (fun g _ => mul_nonneg (hp g) (he.endow_pos i g).le)
      ⟨g, Finset.mem_univ _, mul_pos (lt_of_le_of_ne (hp g) (Ne.symm hg)) (he.endow_pos i g)⟩
  -- a slightly smaller bundle than `y` is still better than `x`, and strictly inside the budget
  obtain ⟨s, hs0, hs1, hs⟩ : ∃ s : ℝ, 0 < s ∧ s < 1 ∧ ¬ e.pref i x ((1 - s) • y) := by
    have hcont : Continuous fun s : ℝ => (1 - s) • y := by fun_prop
    have h1 : ∀ᶠ s in 𝓝 (0 : ℝ), (1 - s) • y ∈ {z | 0 ≤ z ∧ e.pref i x z}ᶜ :=
      hcont.continuousAt.eventually_mem ((he.lower_closed i x hx0).isOpen_compl.mem_nhds (by
        simp only [sub_zero, one_smul]; exact fun h => hno h.2))
    have h2 : ∀ᶠ s in 𝓝[>] (0 : ℝ), (1 - s) • y ∈ {z | 0 ≤ z ∧ e.pref i x z}ᶜ :=
      h1.filter_mono nhdsWithin_le_nhds
    obtain ⟨s, h3, h4⟩ := (h2.and (Ioo_mem_nhdsGT one_pos)).exists
    exact ⟨s, h4.1, h4.2, fun h => h3 ⟨smul_nonneg (by linarith [h4.2]) hy, h⟩⟩
  set y' := (1 - s) • y with hy'
  have hy'0 : 0 ≤ y' := smul_nonneg (by linarith) hy
  have hy'x : e.pref i y' x := (he.total i x y' hx0 hy'0).resolve_left hs
  have hy'b : p ⬝ᵥ y' < p ⬝ᵥ e.endow i := by
    rw [hy', dotProduct_smul, smul_eq_mul]
    nlinarith [val_nonneg hp hy]
  -- move from `x` a little towards it, and add a little of everything
  set Y := ∑ g, y' g
  have hY0 : 0 ≤ Y := Finset.sum_nonneg fun g _ => hy'0 g
  have hY : ∀ g, y' g ≤ Y := fun g => Finset.single_le_sum (fun g _ => hy'0 g) (Finset.mem_univ g)
  set t : ℝ := 1 / (2 * (Y + 1)) with ht
  have ht0 : 0 < t := by positivity
  have htY : t * (Y + 1) = 1 / 2 := by rw [ht]; field_simp
  have ht1 : t ≤ 1 := by nlinarith
  set ε : ℝ := min (1 / 2) (t * (p ⬝ᵥ e.endow i - p ⬝ᵥ y') / 2)
  have hη : 0 < t * (p ⬝ᵥ e.endow i - p ⬝ᵥ y') := mul_pos ht0 (by linarith)
  have hε0 : 0 < ε := lt_min (by norm_num) (by linarith)
  have hε1 : ε ≤ 1 / 2 := min_le_left _ _
  have hε2 : ε ≤ t * (p ⬝ᵥ e.endow i - p ⬝ᵥ y') / 2 := min_le_right _ _
  set z := (1 - t) • x + t • y'
  have hrefl : e.pref i x x := (he.total i x x hx0 hx0).elim id id
  have hz := he.convex i x hx0 ⟨hx0, hrefl⟩ ⟨hy'0, hy'x⟩ (by linarith : 0 ≤ 1 - t) ht0.le (by ring)
  have hz0 : 0 ≤ z := hz.1
  let z' : G → ℝ := fun g => z g + ε
  have hz'0 : 0 ≤ z' := fun g => add_nonneg (hz0 g) hε0.le
  have hz'v : p ⬝ᵥ z' = (1 - t) * (p ⬝ᵥ x) + t * (p ⬝ᵥ y') + ε := by
    have h1 : p ⬝ᵥ z' = p ⬝ᵥ z + ε := by
      simp only [dotProduct, z', mul_add, Finset.sum_add_distrib]
      rw [← Finset.sum_mul, hp1, one_mul]
    rw [h1, dotProduct_add, dotProduct_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul]
  have hz'b : z' ∈ Icc (0 : G → ℝ) fun _ => S + 1 := by
    refine ⟨hz'0, fun g => ?_⟩
    change (1 - t) * x g + t * y' g + ε ≤ S + 1
    have h1 : (1 - t) * x g ≤ (1 - t) * S := mul_le_mul_of_nonneg_left (hxS g) (by linarith)
    have h2 : t * y' g ≤ t * Y := mul_le_mul_of_nonneg_left (hY g) ht0.le
    have h3 : 0 ≤ S := (hx0 g).trans (hxS g)
    nlinarith [mul_nonneg ht0.le h3]
  have h1 := hx.2.2 z' hz'b (by
    rw [hz'v]
    nlinarith [mul_le_mul_of_nonneg_left hx.2.1 (by linarith : 0 ≤ 1 - t)])
  exact he.monotone i z z' hz0 (fun g => lt_add_of_pos_right _ hε0)
    (he.trans i z x z' hz0 hx0 hz'0 hz.2 h1)

/-- Entry 70, **existence of a competitive equilibrium**: a pure exchange economy with finitely many
agents and goods, whose preferences are complete, transitive, continuous, convex and monotone and in which
every agent owns a positive amount of every good, has a competitive equilibrium. -/
theorem exists_equilibrium [Nonempty G] (he : e.Regular) : ∃ p x, e.Equilibrium p x := by
  classical
  let S : ℝ := ∑ i, ∑ g, e.endow i g
  have hS0 : 0 ≤ S := Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun g _ => (he.endow_pos i g).le
  let Z : (N → G → ℝ) → G → ℝ := fun x => ∑ i, x i - ∑ i, e.endow i
  have hZc : Continuous Z := by fun_prop
  let K : Set ((G → ℝ) × (N → G → ℝ)) := stdSimplex ℝ G ×ˢ Icc 0 (fun _ _ => S + 1)
  let F : (G → ℝ) × (N → G → ℝ) → Set ((G → ℝ) × (N → G → ℝ)) := fun a =>
    {b | (b.1 ∈ stdSimplex ℝ G ∧ ∀ r ∈ stdSimplex ℝ G, r ⬝ᵥ Z a.2 ≤ b.1 ⬝ᵥ Z a.2) ∧
      ∀ i, b.2 i ∈ e.demand (S + 1) i a.1}
  have hne : (stdSimplex ℝ G).Nonempty := ⟨_, single_mem_stdSimplex ℝ (Classical.arbitrary G)⟩
  obtain ⟨⟨p, x⟩, ⟨hp, -⟩, ⟨-, hmax⟩, hdem⟩ := Brouwer.kakutani (K := K) (F := F)
    ((isCompact_stdSimplex ℝ G).prod isCompact_Icc) ((convex_stdSimplex ℝ G).prod (convex_Icc _ _))
    (hne.prod ⟨0, le_rfl, fun _ _ => by positivity⟩)
    (fun a ha => by
      obtain ⟨q, hq, hq'⟩ := (isCompact_stdSimplex ℝ G).exists_isMaxOn hne
        (f := fun q => q ⬝ᵥ Z a.2)
        (continuous_val.comp (by fun_prop : Continuous fun q : G → ℝ => (q, Z a.2))).continuousOn
      choose y hy using fun i => demand_nonempty he (by linarith : 0 ≤ S + 1) i (p := a.1) ha.1.1
      exact ⟨(q, y), ⟨hq, fun r hr => hq' hr⟩, hy⟩)
    (fun a _ b hb => ⟨hb.1.1, fun i => (hb.2 i).1.1, fun i => (hb.2 i).1.2⟩)
    (fun a _ b hb c hc s t hs ht hst => by
      refine ⟨⟨convex_stdSimplex ℝ G hb.1.1 hc.1.1 hs ht hst, fun r hr => ?_⟩, fun i =>
        demand_convex he _ i _ (hb.2 i) (hc.2 i) hs ht hst⟩
      change _ ≤ (s • b.1 + t • c.1) ⬝ᵥ Z a.2
      rw [add_dotProduct, smul_dotProduct, smul_dotProduct, smul_eq_mul, smul_eq_mul]
      calc r ⬝ᵥ Z a.2 = s * (r ⬝ᵥ Z a.2) + t * (r ⬝ᵥ Z a.2) := by rw [← add_mul, hst, one_mul]
        _ ≤ _ := add_le_add (mul_le_mul_of_nonneg_left (hb.1.2 r hr) hs)
          (mul_le_mul_of_nonneg_left (hc.1.2 r hr) ht))
    (by
      have h1 : IsClosed K := (isClosed_stdSimplex ℝ G).prod isClosed_Icc
      have h2 : ∀ r : G → ℝ, IsClosed {z : ((G → ℝ) × (N → G → ℝ)) × ((G → ℝ) × (N → G → ℝ)) |
          r ⬝ᵥ Z z.1.2 ≤ z.2.1 ⬝ᵥ Z z.1.2} := fun r =>
        isClosed_le
          (continuous_val.comp (by fun_prop : Continuous
            fun z : ((G → ℝ) × (N → G → ℝ)) × ((G → ℝ) × (N → G → ℝ)) => (r, Z z.1.2)))
          (continuous_val.comp (by fun_prop : Continuous
            fun z : ((G → ℝ) × (N → G → ℝ)) × ((G → ℝ) × (N → G → ℝ)) => (z.2.1, Z z.1.2)))
      have h3 : ∀ i, IsClosed {z : ((G → ℝ) × (N → G → ℝ)) × ((G → ℝ) × (N → G → ℝ)) |
          z.2.2 i ∈ e.demand (S + 1) i z.1.1} := fun i =>
        (demand_closed he (S + 1) i).preimage (by fun_prop : Continuous
          fun z : ((G → ℝ) × (N → G → ℝ)) × ((G → ℝ) × (N → G → ℝ)) => (z.1.1, z.2.2 i))
      have h4 := (h1.preimage continuous_fst).inter ((((isClosed_stdSimplex ℝ G).preimage
        (continuous_fst.comp continuous_snd)).inter
        (isClosed_biInter fun r (_ : r ∈ stdSimplex ℝ G) => h2 r)).inter (isClosed_iInter h3))
      convert h4 using 1
      ext z
      simp [F])
  have hdem : ∀ i, x i ∈ e.demand (S + 1) i p := hdem
  have hmax : ∀ r ∈ stdSimplex ℝ G, r ⬝ᵥ Z x ≤ p ⬝ᵥ Z x := hmax
  have hx0 : ∀ i, 0 ≤ x i := fun i => (hdem i).1.1
  have hval : ∀ q : G → ℝ, q ⬝ᵥ Z x = ∑ i, (q ⬝ᵥ x i - q ⬝ᵥ e.endow i) := fun q => by
    simp only [Z]
    rw [dotProduct_sub, dotProduct_sum, dotProduct_sum, Finset.sum_sub_distrib]
  -- Walras' law, as an inequality, gives feasibility
  have hwal : p ⬝ᵥ Z x ≤ 0 := by
    rw [hval]; exact Finset.sum_nonpos fun i _ => sub_nonpos.2 (hdem i).2.1
  have hZ : ∀ g, Z x g ≤ 0 := fun g => by
    have := hmax _ (single_mem_stdSimplex ℝ g)
    rw [single_dotProduct, one_mul] at this
    exact this.trans hwal
  have hZg : ∀ g, Z x g = ∑ i, x i g - ∑ i, e.endow i g := fun g => by
    simp [Z, Finset.sum_apply]
  have hfeas : ∀ g, ∑ i, x i g ≤ ∑ i, e.endow i g := fun g => by
    have := hZ g; rw [hZg] at this; linarith
  have hxS : ∀ i g, x i g ≤ S := fun i g =>
    calc x i g ≤ ∑ j, x j g := Finset.single_le_sum (fun j _ => hx0 j g) (Finset.mem_univ i)
      _ ≤ ∑ j, e.endow j g := hfeas g
      _ ≤ S := Finset.sum_le_sum fun j _ =>
          Finset.single_le_sum (fun g _ => (he.endow_pos j g).le) (Finset.mem_univ g)
  have hopt : ∀ i y, 0 ≤ y → p ⬝ᵥ y ≤ p ⬝ᵥ e.endow i → e.pref i (x i) y := fun i y hy hb =>
    demand_optimal he hp.1 hp.2 (hdem i) (hxS i) hy hb
  -- the whole budget is spent
  have hspend : ∀ i, p ⬝ᵥ x i = p ⬝ᵥ e.endow i := fun i => by
    refine le_antisymm (hdem i).2.1 (not_lt.1 fun hlt => ?_)
    set δ := p ⬝ᵥ e.endow i - p ⬝ᵥ x i
    have hδ : 0 < δ := sub_pos.2 hlt
    refine he.monotone i (x i) (fun g => x i g + δ) (hx0 i) (fun g => lt_add_of_pos_right _ hδ)
      (hopt i _ (fun g => add_nonneg (hx0 i g) hδ.le) (le_of_eq ?_))
    have : p ⬝ᵥ (fun g => x i g + δ) = p ⬝ᵥ x i + δ := by
      simp only [dotProduct, mul_add, Finset.sum_add_distrib]
      rw [← Finset.sum_mul, hp.2, one_mul]
    rw [this]; simp only [δ]; ring
  have hwal0 : ∑ g, p g * Z x g = 0 := by
    change p ⬝ᵥ Z x = 0
    rw [hval]; exact Finset.sum_eq_zero fun i _ => sub_eq_zero.2 (hspend i)
  refine ⟨p, x, hp.1, fun h => ?_, hx0, fun i => (hdem i).2.1, hopt, hfeas, fun g hg => ?_⟩
  · have := hp.2; simp [h] at this
  · have h1 := (Finset.sum_eq_zero_iff_of_nonpos fun g _ =>
      mul_nonpos_of_nonneg_of_nonpos (hp.1 g) (hZ g)).1 hwal0 g (Finset.mem_univ g)
    refine (mul_eq_zero.1 h1).resolve_right fun h => ?_
    rw [hZg] at h; linarith

/-- Entry 70: if moreover more of any single good is strictly better for some agent, all equilibrium
prices are positive and demand equals the endowment. -/
theorem Economy.Equilibrium.clears {p : G → ℝ} {x : N → G → ℝ} (h : e.Equilibrium p x)
    (hm : ∃ i, ∀ x y : G → ℝ, 0 ≤ x → x < y → ¬ e.pref i x y) :
    (∀ g, 0 < p g) ∧ ∑ i, x i = ∑ i, e.endow i := by
  classical
  obtain ⟨i, hi⟩ := hm
  have hpos : ∀ g, 0 < p g := fun g => by
    refine lt_of_le_of_ne (h.price_nonneg g) fun h0 => ?_
    have hlt : x i < x i + Pi.single g 1 := lt_add_of_pos_right _ (Pi.single_pos.2 one_pos)
    refine hi _ _ (h.nonneg i) hlt (h.optimal i _ ((h.nonneg i).trans hlt.le) ?_)
    rw [dotProduct_add, dotProduct_single, ← h0, zero_mul, add_zero]
    exact h.budget i
  refine ⟨hpos, funext fun g => ?_⟩
  rw [Finset.sum_apply, Finset.sum_apply]
  exact (h.feasible g).eq_of_not_lt fun hlt => (hpos g).ne' (h.free g hlt)

variable (e) in
/-- Strictly convex preferences: if `y` is at least as good as `x ≠ y`, every proper mixture of the two is
strictly better than `x`. -/
def Economy.StrictlyConvex : Prop :=
  ∀ i x y, 0 ≤ x → 0 ≤ y → x ≠ y → e.pref i y x → ∀ t : ℝ, 0 < t → t < 1 →
    ¬ e.pref i x ((1 - t) • x + t • y)

/-- With strictly convex preferences, more of any single good is strictly better. -/
theorem strongly_monotone (he : e.Regular) (hs : e.StrictlyConvex) (i : N) (x y : G → ℝ) (hx : 0 ≤ x)
    (hxy : x < y) : ¬ e.pref i x y := by
  -- by continuity, `y ≥ x` is at least as good as `x`
  have weak : ∀ x y : G → ℝ, 0 ≤ x → x ≤ y → e.pref i y x := by
    intro x y hx hxy
    have hy := hx.trans hxy
    have ht : Tendsto (fun n : ℕ => y + fun _ : G => 1 / ((n : ℝ) + 1)) atTop (𝓝 y) := by
      have : Tendsto (fun n : ℕ => fun _ : G => 1 / ((n : ℝ) + 1)) atTop (𝓝 0) :=
        tendsto_pi_nhds.2 fun _ => tendsto_one_div_add_atTop_nhds_zero_nat
      simpa using this.const_add y
    refine ((he.upper_closed i x hx).mem_of_tendsto ht (.of_forall fun n => ?_)).2
    have hp : (0 : ℝ) < 1 / ((n : ℝ) + 1) := by positivity
    have hz : 0 ≤ y + fun _ : G => 1 / ((n : ℝ) + 1) := fun g => add_nonneg (hy g) hp.le
    exact ⟨hz, (he.total i _ x hz hx).resolve_right (he.monotone i x _ hx fun g => by
      have := hxy g; simp only [Pi.add_apply]; linarith)⟩
  intro h
  have hy := hx.trans hxy.le
  set m : G → ℝ := (1 - 1 / 2 : ℝ) • x + (1 / 2 : ℝ) • y with hm
  have hmg : ∀ g, m g = (x g + y g) / 2 := fun g => by
    simp only [hm, Pi.add_apply, Pi.smul_apply, smul_eq_mul]; ring
  have hm0 : 0 ≤ m := fun g => by
    have h1 : 0 ≤ x g := hx g
    have h2 : 0 ≤ y g := hy g
    rw [hmg, Pi.zero_apply]; linarith
  have hmy : m ≤ y := fun g => by rw [hmg]; linarith [hxy.le g]
  exact hs i x y hx hy hxy.ne (weak x y hx hxy.le) (1 / 2) (by norm_num) (by norm_num)
    (he.trans i x y m hx hy hm0 h (weak m y hm0 hmy))

/-- Entry 70, **existence of a competitive equilibrium with strictly convex preferences**: if there is at
least one agent and the preferences are moreover strictly convex, there is an equilibrium in which all
prices are positive and demand equals the endowment. -/
theorem exists_equilibrium_strict [Nonempty G] [Nonempty N] (he : e.Regular) (hs : e.StrictlyConvex) :
    ∃ p x, e.Equilibrium p x ∧ (∀ g, 0 < p g) ∧ ∑ i, x i = ∑ i, e.endow i := by
  obtain ⟨p, x, h⟩ := exists_equilibrium he
  obtain ⟨i⟩ := ‹Nonempty N›
  exact ⟨p, x, h, h.clears ⟨i, strongly_monotone he hs i⟩⟩

/-- All conditions, strict convexity included, are satisfiable: the utility `∑ √(x g)`. -/
example [Nonempty G] : ∃ e : Economy N G, e.Regular ∧ e.StrictlyConvex := by
  let u : (G → ℝ) → ℝ := fun x => ∑ g, √(x g)
  have huc : Continuous u := by fun_prop
  have hconc : ∀ x y : G → ℝ, 0 ≤ x → 0 ≤ y → ∀ a b : ℝ, 0 ≤ a → 0 ≤ b → a + b = 1 →
      a * u x + b * u y ≤ u (a • x + b • y) := fun x y hx hy a b ha hb hab => by
    simp only [u, Finset.mul_sum, ← Finset.sum_add_distrib]
    exact Finset.sum_le_sum fun g _ => Real.strictConcaveOn_sqrt.concaveOn.2 (hx g) (hy g) ha hb hab
  refine ⟨⟨fun _ x y => u y ≤ u x, fun _ _ => 1⟩, ⟨fun _ x y _ _ => le_total _ _,
    fun _ x y z _ _ _ h1 h2 => h2.trans h1,
    fun _ x _ => (isClosed_le continuous_const continuous_id).inter (isClosed_le continuous_const huc),
    fun _ x _ => (isClosed_le continuous_const continuous_id).inter (isClosed_le huc continuous_const),
    fun _ x _ y hy z hz a b ha hb hab =>
      ⟨add_nonneg (smul_nonneg ha hy.1) (smul_nonneg hb hz.1), ?_⟩,
    fun _ x y hx h => not_le.2 (Finset.sum_lt_sum_of_nonempty Finset.univ_nonempty fun g _ =>
      Real.sqrt_lt_sqrt (hx g) (h g)), fun _ _ => one_pos⟩, ?_⟩
  · calc u x = a * u x + b * u x := by rw [← add_mul, hab, one_mul]
      _ ≤ a * u y + b * u z :=
        add_le_add (mul_le_mul_of_nonneg_left hy.2 ha) (mul_le_mul_of_nonneg_left hz.2 hb)
      _ ≤ _ := hconc y z hy.1 hz.1 a b ha hb hab
  · intro _ x y hx hy hne hxy t ht0 ht1
    have hxy : u x ≤ u y := hxy
    refine not_le.2 ?_
    obtain ⟨g, hg⟩ := Function.ne_iff.1 hne
    have h1 : (1 - t) * u x + t * u y < u ((1 - t) • x + t • y) := by
      simp only [u, Finset.mul_sum, ← Finset.sum_add_distrib]
      exact Finset.sum_lt_sum
        (fun g _ => Real.strictConcaveOn_sqrt.concaveOn.2 (hx g) (hy g) (by linarith) ht0.le (by ring))
        ⟨g, Finset.mem_univ g, Real.strictConcaveOn_sqrt.2 (hx g) (hy g) hg (by linarith) ht0 (by ring)⟩
    nlinarith

/-- The conditions are satisfiable: preferences by the total amount of all goods. -/
example [Nonempty G] : (⟨fun _ x y => ∑ g, y g ≤ ∑ g, x g, fun _ _ => 1⟩ : Economy N G).Regular where
  total _ x y _ _ := le_total _ _
  trans _ x y z _ _ _ h1 h2 := h2.trans h1
  upper_closed _ x _ := (isClosed_le continuous_const continuous_id).inter
    (isClosed_le continuous_const
      (by fun_prop : Continuous fun z : G → ℝ => ∑ g, z g))
  lower_closed _ x _ := (isClosed_le continuous_const continuous_id).inter
    (isClosed_le (by fun_prop : Continuous fun z : G → ℝ => ∑ g, z g) continuous_const)
  convex _ x _ := by
    intro y hy z hz a b ha hb hab
    refine ⟨add_nonneg (smul_nonneg ha hy.1) (smul_nonneg hb hz.1), ?_⟩
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, Finset.sum_add_distrib, ← Finset.mul_sum]
    calc ∑ g, x g = a * ∑ g, x g + b * ∑ g, x g := by rw [← add_mul, hab, one_mul]
      _ ≤ _ := add_le_add (mul_le_mul_of_nonneg_left hy.2 ha) (mul_le_mul_of_nonneg_left hz.2 hb)
  monotone _ x y _ h := not_le.2 (Finset.sum_lt_sum_of_nonempty Finset.univ_nonempty fun g _ => h g)
  endow_pos _ _ := one_pos

end Discipline.Equilibrium
