import Thousand.AnalysisFenchelMoreau
import Mathlib.Topology.Baire.Lemmas
import Mathlib.Topology.Baire.CompleteMetrizable
import Mathlib.Topology.Instances.EReal.Lemmas
import Mathlib.Analysis.Convex.Topology
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Analysis.Normed.Operator.Basic

/-! # Fenchel's duality theorem -/

open Filter Topology Set Thousand.FenchelMoreau

namespace Thousand.FenchelDuality

variable {X Y : Type*} [NormedAddCommGroup X] [NormedSpace ℝ X] [NormedAddCommGroup Y] [NormedSpace ℝ Y]

/-- The value of the primal problem, `inf_x (f x + g (A x))`. -/
noncomputable def primal (f : X → EReal) (g : Y → EReal) (A : X →L[ℝ] Y) : EReal := ⨅ x, f x + g (A x)

/-- The dual objective `-f*(A* y) - g*(-y)`. -/
noncomputable def dualObj (f : X → EReal) (g : Y → EReal) (A : X →L[ℝ] Y) (y : StrongDual ℝ Y) : EReal :=
  -conjugate f (y ∘L A) - conjugate g (-y)

/-- The value of the dual problem, `sup_y (-f*(A* y) - g*(-y))`. -/
noncomputable def dual (f : X → EReal) (g : Y → EReal) (A : X →L[ℝ] Y) : EReal := ⨆ y, dualObj f g A y

/-- The algebraic interior of a set. -/
def core (D : Set Y) : Set Y := {y | ∀ h, ∃ t₀ > (0 : ℝ), ∀ t ∈ Icc 0 t₀, y + t • h ∈ D}

lemma exists_real {a : EReal} (h1 : a ≠ ⊥) (h2 : a ≠ ⊤) : ∃ r : ℝ, a = r := ⟨a.toReal, (EReal.coe_toReal h2 h1).symm⟩

lemma add_le_iff {a b : EReal} (ha : a ≠ ⊥) (hb : b ≠ ⊥) (r : ℝ) :
    a + b ≤ r ↔ ∃ s t : ℝ, a ≤ s ∧ b ≤ t ∧ s + t ≤ r := by
  constructor
  · intro h
    have ha' : a ≠ ⊤ := by rintro rfl; rw [EReal.top_add_of_ne_bot hb] at h; exact EReal.coe_ne_top r (top_le_iff.1 h)
    have hb' : b ≠ ⊤ := by rintro rfl; rw [EReal.add_top_of_ne_bot ha] at h; exact EReal.coe_ne_top r (top_le_iff.1 h)
    obtain ⟨s, rfl⟩ := exists_real ha ha'
    obtain ⟨t, rfl⟩ := exists_real hb hb'
    exact ⟨s, t, le_rfl, le_rfl, by exact_mod_cast h⟩
  · rintro ⟨s, t, h1, h2, h3⟩
    exact (add_le_add h1 h2).trans (by exact_mod_cast h3)

/-- **Weak duality**. -/
theorem weak_duality {f : X → EReal} {g : Y → EReal} (hf : ∀ x, f x ≠ ⊥) (hg : ∀ y, g y ≠ ⊥) (A : X →L[ℝ] Y) :
    dual f g A ≤ primal f g A := by
  refine iSup_le fun y => le_iInf fun x => ?_
  by_cases h1 : f x = ⊤
  · rw [h1, EReal.top_add_of_ne_bot (hg _)]; exact le_top
  by_cases h2 : g (A x) = ⊤
  · rw [h2, EReal.add_top_of_ne_bot (hf _)]; exact le_top
  obtain ⟨s, hs⟩ := exists_real (hf x) h1
  obtain ⟨t, ht⟩ := exists_real (hg _) h2
  have h3 : ((y (A x) - s : ℝ) : EReal) ≤ conjugate f (y ∘L A) := by
    have := le_iSup (fun x => (((y ∘L A) x : ℝ) : EReal) - f x) x
    simp only [hs, ← EReal.coe_sub] at this; exact this
  have h4 : ((-y (A x) - t : ℝ) : EReal) ≤ conjugate g (-y) := by
    have := le_iSup (fun z => (((-y) z : ℝ) : EReal) - g z) (A x)
    simp only [ht, ← EReal.coe_sub] at this; exact this
  rw [dualObj, sub_eq_add_neg]
  refine (add_le_add (EReal.neg_le_neg_iff.2 h3) (EReal.neg_le_neg_iff.2 h4)).trans (le_of_eq ?_)
  rw [hs, ht, ← EReal.coe_neg, ← EReal.coe_neg, ← EReal.coe_add, ← EReal.coe_add]
  congr 1; ring

/-- The epigraph of the value function of the perturbed problems `inf_x (f x + g (A x + u))`. -/
def valueSet (f : X → EReal) (g : Y → EReal) (A : X →L[ℝ] Y) : Set (Y × ℝ) :=
  {p | ∃ x, ∃ s t : ℝ, f x ≤ s ∧ g (A x + p.1) ≤ t ∧ s + t ≤ p.2}

lemma convex_valueSet {f : X → EReal} {g : Y → EReal} (hf : Convex ℝ (epigraph f)) (hg : Convex ℝ (epigraph g))
    (A : X →L[ℝ] Y) : Convex ℝ (valueSet f g A) := by
  rintro ⟨u, r⟩ ⟨x, s, t, h1, h2, h3⟩ ⟨u', r'⟩ ⟨x', s', t', h1', h2', h3'⟩ a b ha hb hab
  refine ⟨a • x + b • x', a • s + b • s', a • t + b • t', hf (x := (x, s)) h1 (y := (x', s')) h1' ha hb hab, ?_, ?_⟩
  · have h := hg (x := (A x + u, t)) h2 (y := (A x' + u', t')) h2' ha hb hab
    have e : A (a • x + b • x') + (a • u + b • u') = a • (A x + u) + b • (A x' + u') := by
      rw [map_add, map_smul, map_smul]; module
    change g (A (a • x + b • x') + (a • u + b • u')) ≤ _
    rw [e]; exact h
  · have e1 := mul_le_mul_of_nonneg_left h3 ha
    have e2 := mul_le_mul_of_nonneg_left h3' hb
    change a * s + b * s' + (a * t + b * t') ≤ a * r + b * r'
    linarith

/-- Strong duality with attainment, when the perturbed problems have values bounded above near `0`. -/
theorem strong_of_bounded {f : X → EReal} {g : Y → EReal} (hf : ∀ x, f x ≠ ⊥) (hg : ∀ y, g y ≠ ⊥)
    (hfc : Convex ℝ (epigraph f)) (hgc : Convex ℝ (epigraph g)) (A : X →L[ℝ] Y) {R δ : ℝ} (hδ : 0 < δ)
    (hb : ∀ u : Y, ‖u‖ < δ → (u, R) ∈ valueSet f g A) :
    primal f g A = dual f g A ∧ (dual f g A ≠ ⊥ → ∃ y, dualObj f g A y = dual f g A) := by
  have hweak := weak_duality hf hg A
  have hval : ∀ r : ℝ, (0, r) ∈ valueSet f g A → primal f g A ≤ r := by
    rintro r ⟨x, s, t, h1, h2, h3⟩
    rw [add_zero] at h2
    exact (iInf_le _ x).trans ((add_le_iff (hf _) (hg _) r).2 ⟨s, t, h1, h2, h3⟩)
  have htop : primal f g A ≠ ⊤ := ne_top_of_le_ne_top (EReal.coe_ne_top R) (hval R (hb 0 (by simpa using hδ)))
  by_cases hbot : primal f g A = ⊥
  · have : dual f g A = ⊥ := le_bot_iff.1 (hbot ▸ hweak)
    exact ⟨by rw [hbot, this], fun h => absurd this h⟩
  obtain ⟨m, hm⟩ := exists_real hbot htop
  suffices hex : ∃ y, primal f g A ≤ dualObj f g A y by
    obtain ⟨y, hy⟩ := hex
    have h1 : dualObj f g A y ≤ dual f g A := le_iSup (dualObj f g A) y
    have h2 : primal f g A = dual f g A := le_antisymm (hy.trans h1) hweak
    exact ⟨h2, fun _ => ⟨y, le_antisymm h1 (h2 ▸ hy)⟩⟩
  set V := valueSet f g A with hV
  have hVc : Convex ℝ V := convex_valueSet hfc hgc A
  have hup : ∀ u r r', (u, r) ∈ V → r ≤ r' → (u, r') ∈ V := by
    rintro u r r' ⟨x, s, t, h1, h2, h3⟩ h
    exact ⟨x, s, t, h1, h2, h3.trans h⟩
  have hsub : Metric.ball (0 : Y) δ ×ˢ Ioi R ⊆ interior V :=
    interior_maximal (fun p hp => hup p.1 R p.2 (hb p.1 (by simpa using hp.1)) (le_of_lt hp.2))
      (Metric.isOpen_ball.prod isOpen_Ioi)
  have hint : (0, R + 1) ∈ interior V := hsub ⟨Metric.mem_ball_self hδ, by simp⟩
  have hnot : ((0 : Y), m) ∉ interior V := by
    intro h
    have h1 : Tendsto (fun t : ℝ => ((0 : Y), t)) (𝓝 m) (𝓝 (0, m)) := (by fun_prop : Continuous fun t : ℝ => ((0 : Y), t)).tendsto m
    have h2 : ∀ᶠ t in 𝓝[<] m, ((0 : Y), t) ∈ V :=
      (h1.mono_left nhdsWithin_le_nhds).eventually (mem_interior_iff_mem_nhds.1 h)
    obtain ⟨t, h3, h4⟩ := (h2.and self_mem_nhdsWithin).exists
    have h5 := hval t h3
    rw [hm, EReal.coe_le_coe_iff] at h5
    exact absurd h4 (not_lt.2 h5)
  obtain ⟨F, hF⟩ := geometric_hahn_banach_open_point hVc.interior isOpen_interior hnot
  have hFV : ∀ p ∈ V, F p ≤ F (0, m) := by
    intro p hp
    have h1 : p ∈ closure (interior V) := by
      rw [hVc.closure_interior_eq_closure_of_nonempty_interior ⟨_, hint⟩]; exact subset_closure hp
    exact closure_minimal (fun q hq => (hF q hq).le) (isClosed_le F.continuous continuous_const) h1
  set w : StrongDual ℝ Y := F ∘L ContinuousLinearMap.inl ℝ Y ℝ with hw
  set β : ℝ := F (0, 1) with hβ
  have hFe : ∀ u r, F (u, r) = w u + β * r := by
    intro u r
    have : ((u, r) : Y × ℝ) = (u, 0) + r • (0, 1) := by ext <;> simp
    rw [this, map_add, map_smul, smul_eq_mul, mul_comm]; rfl
  have hβ0 : β < 0 := by
    have h1 := hF _ hint
    rw [hFe, hFe, map_zero, zero_add, zero_add] at h1
    have h2 := hval _ (interior_subset hint)
    rw [hm, EReal.coe_le_coe_iff] at h2
    nlinarith
  refine ⟨β⁻¹ • w, ?_⟩
  have hkey : ∀ x s z t, f x ≤ ((s : ℝ) : EReal) → g z ≤ ((t : ℝ) : EReal) →
      m ≤ (s - (β⁻¹ • w) (A x)) + (t + (β⁻¹ • w) z) := by
    intro x s z t h1 h2
    have h3 := hFV (z - A x, s + t) ⟨x, s, t, h1, by rw [add_sub_cancel]; exact h2, le_rfl⟩
    rw [hFe, hFe, map_zero, zero_add, map_sub] at h3
    change m ≤ (s - β⁻¹ * w (A x)) + (t + β⁻¹ * w z)
    have h4 := mul_le_mul_of_nonpos_left h3 (inv_lt_zero.2 hβ0).le
    rw [← mul_assoc, inv_mul_cancel₀ hβ0.ne, one_mul, mul_add, ← mul_assoc, inv_mul_cancel₀ hβ0.ne, one_mul, mul_sub] at h4
    linarith
  -- a point of each domain
  obtain ⟨x₀, s₀, t₀, h1, h2, -⟩ := hb 0 (by simpa using hδ)
  have hcf : conjugate f ((β⁻¹ • w) ∘L A) ≤ ((t₀ + (β⁻¹ • w) (A x₀ + 0) - m : ℝ) : EReal) := by
    rw [conjugate_le_iff]
    intro x
    by_cases hx : f x = ⊤
    · rw [hx]; exact le_top
    obtain ⟨s, hs⟩ := exists_real (hf x) hx
    rw [hs, EReal.coe_le_coe_iff]
    have := hkey x s _ t₀ hs.le h2
    change (β⁻¹ • w) (A x) - _ ≤ s
    linarith
  have hcfb : conjugate f ((β⁻¹ • w) ∘L A) ≠ ⊥ := by
    intro h
    have h3 := le_iSup (fun x => ((((β⁻¹ • w) ∘L A) x : ℝ) : EReal) - f x) x₀
    change _ ≤ conjugate f _ at h3
    rw [h, le_bot_iff] at h3
    obtain ⟨s, hs⟩ := exists_real (hf x₀) (ne_top_of_le_ne_top (EReal.coe_ne_top _) h1)
    simp only [hs, ← EReal.coe_sub] at h3
    exact EReal.coe_ne_bot _ h3
  obtain ⟨c, hc⟩ := exists_real hcfb (ne_top_of_le_ne_top (EReal.coe_ne_top _) hcf)
  have hcg : conjugate g (-(β⁻¹ • w)) ≤ ((-c - m : ℝ) : EReal) := by
    rw [conjugate_le_iff]
    intro z
    by_cases hz : g z = ⊤
    · rw [hz]; exact le_top
    obtain ⟨t, ht⟩ := exists_real (hg z) hz
    rw [ht, EReal.coe_le_coe_iff]
    change -(β⁻¹ • w) z - _ ≤ t
    have h3 : conjugate f ((β⁻¹ • w) ∘L A) ≤ ((t + (β⁻¹ • w) z - m : ℝ) : EReal) := by
      rw [conjugate_le_iff]
      intro x
      by_cases hx : f x = ⊤
      · rw [hx]; exact le_top
      obtain ⟨s, hs⟩ := exists_real (hf x) hx
      rw [hs, EReal.coe_le_coe_iff]
      have := hkey x s z t hs.le ht.le
      change (β⁻¹ • w) (A x) - _ ≤ s
      linarith
    rw [hc, EReal.coe_le_coe_iff] at h3
    linarith
  rw [dualObj, hc, hm, sub_eq_add_neg]
  refine le_trans (le_of_eq ?_) (add_le_add le_rfl (EReal.neg_le_neg_iff.2 hcg))
  rw [← EReal.coe_neg, ← EReal.coe_neg, ← EReal.coe_add]
  congr 1; ring

/-- The open mapping argument: under the condition on the algebraic interior the perturbed problems have values bounded
above near `0`. -/
theorem bounded_of_core [CompleteSpace X] [CompleteSpace Y] {f : X → EReal} {g : Y → EReal} (hf : ∀ x, f x ≠ ⊥)
    (hg : ∀ y, g y ≠ ⊥) (hfc : Convex ℝ (epigraph f)) (hgc : Convex ℝ (epigraph g)) (hfl : LowerSemicontinuous f)
    (hgl : LowerSemicontinuous g) (A : X →L[ℝ] Y)
    (hcore : (0 : Y) ∈ core {u | ∃ x z, f x ≠ ⊤ ∧ g z ≠ ⊤ ∧ u = z - A x}) :
    ∃ R δ : ℝ, 0 < δ ∧ ∀ u : Y, ‖u‖ < δ → (u, R) ∈ valueSet f g A := by
  -- a closed convex set of triples
  let W : Set (X × Y × ℝ) := {p | f p.1 + g (A p.1 + p.2.1) ≤ (p.2.2 : EReal)}
  have hWiff : ∀ x u r, (x, u, r) ∈ W ↔ ∃ s t : ℝ, f x ≤ s ∧ g (A x + u) ≤ t ∧ s + t ≤ r := fun x u r =>
    add_le_iff (hf _) (hg _) r
  have hWcl : IsClosed W := by
    have hl : LowerSemicontinuous fun p : X × Y => f p.1 + g (A p.1 + p.2) :=
      (hfl.comp continuous_fst).add'
        (hgl.comp (by fun_prop : Continuous fun p : X × Y => A p.1 + p.2)) fun p =>
        EReal.continuousAt_add (Or.inr (hg _)) (Or.inl (hf _))
    exact hl.isClosed_epigraph.preimage (f := fun p : X × Y × ℝ => ((p.1, p.2.1), (p.2.2 : EReal)))
      (by exact (continuous_fst.prodMk continuous_snd.fst).prodMk (continuous_coe_real_ereal.comp continuous_snd.snd))
  have hWc : Convex ℝ W := by
    rintro ⟨x, u, r⟩ h ⟨x', u', r'⟩ h' a b ha hb hab
    obtain ⟨s, t, h1, h2, h3⟩ := (hWiff _ _ _).1 h
    obtain ⟨s', t', h1', h2', h3'⟩ := (hWiff _ _ _).1 h'
    refine (hWiff _ _ _).2 ⟨a • s + b • s', a • t + b • t', hfc (x := (x, s)) h1 (y := (x', s')) h1' ha hb hab, ?_, ?_⟩
    · have h := hgc (x := (A x + u, t)) h2 (y := (A x' + u', t')) h2' ha hb hab
      have e : A (a • x + b • x') + (a • u + b • u') = a • (A x + u) + b • (A x' + u') := by
        rw [map_add, map_smul, map_smul]; module
      change g (A (a • x + b • x') + (a • u + b • u')) ≤ _
      rw [e]; exact h
    · have e1 := mul_le_mul_of_nonneg_left h3 ha
      have e2 := mul_le_mul_of_nonneg_left h3' hb
      change a * s + b * s' + (a * t + b * t') ≤ a * r + b * r'
      linarith
  let D : ℕ → Set Y := fun n => {u | ∃ x, ‖x‖ ≤ n ∧ (x, u, (n : ℝ)) ∈ W}
  have hDm : ∀ {m n : ℕ}, m ≤ n → D m ⊆ D n := by
    rintro m n hmn u ⟨x, hx, h⟩
    have h1 : (m : ℝ) ≤ n := by exact_mod_cast hmn
    obtain ⟨s, t, h2, h3, h4⟩ := (hWiff _ _ _).1 h
    exact ⟨x, hx.trans h1, (hWiff _ _ _).2 ⟨s, t, h2, h3, h4.trans h1⟩⟩
  have hDc : ∀ n, Convex ℝ (D n) := by
    rintro n u ⟨x, hx, h⟩ u' ⟨x', hx', h'⟩ a b ha hb hab
    refine ⟨a • x + b • x', ?_, ?_⟩
    · have := (convex_closedBall (0 : X) (n : ℝ)) (x := x) (by simpa using hx) (y := x') (by simpa using hx') ha hb hab
      simpa using this
    · have := hWc h h' ha hb hab
      have e : a • (n : ℝ) + b • (n : ℝ) = n := by rw [← add_smul, hab, one_smul]
      simpa only [Prod.smul_mk, Prod.mk_add_mk, e] using this
  have hmem : ∀ u : Y, (∃ x z, f x ≠ ⊤ ∧ g z ≠ ⊤ ∧ u = z - A x) → ∃ n, u ∈ D n := by
    rintro u ⟨x, z, h1, h2, rfl⟩
    obtain ⟨s, hs⟩ := exists_real (hf x) h1
    obtain ⟨t, ht⟩ := exists_real (hg z) h2
    obtain ⟨n, hn⟩ := exists_nat_ge (max ‖x‖ (s + t))
    exact ⟨n, x, (le_max_left _ _).trans hn, (hWiff _ _ _).2 ⟨s, t, hs.le, by rw [add_sub_cancel]; exact ht.le,
      (le_max_right _ _).trans hn⟩⟩
  obtain ⟨n₀, hn₀⟩ : ∃ n, (0 : Y) ∈ D n := hmem 0 (by
    obtain ⟨t₀, ht₀, h⟩ := hcore 0
    simpa using h 0 ⟨le_rfl, ht₀.le⟩)
  have habs : ∀ h : Y, ∃ n, ∃ t₀ > (0 : ℝ), ∀ t ∈ Icc 0 t₀, t • h ∈ D n := by
    intro h
    obtain ⟨t₀, ht₀, h1⟩ := hcore h
    obtain ⟨n, hn⟩ := hmem _ (h1 t₀ ⟨ht₀.le, le_rfl⟩)
    rw [zero_add] at hn
    refine ⟨max n n₀, t₀, ht₀, fun t ht => ?_⟩
    have h2 := (hDc (max n n₀)) (hDm (le_max_left _ _) hn) (hDm (le_max_right _ _) hn₀)
      (div_nonneg ht.1 ht₀.le) (sub_nonneg.2 ((div_le_one ht₀).2 ht.2)) (by ring)
    rwa [smul_zero, add_zero, smul_smul, div_mul_cancel₀ _ ht₀.ne'] at h2
  -- Baire
  obtain ⟨k, hk⟩ : ∃ k : ℕ, (interior ((fun y : Y => ((k : ℝ) + 1)⁻¹ • y) ⁻¹' closure (D k))).Nonempty := by
    refine nonempty_interior_of_iUnion_of_closed (fun k => isClosed_closure.preimage (by fun_prop))
      (eq_univ_of_forall fun h => ?_)
    obtain ⟨n, t₀, ht₀, h1⟩ := habs h
    obtain ⟨k, hk⟩ := exists_nat_one_div_lt ht₀
    refine mem_iUnion.2 ⟨max n k, subset_closure (hDm (le_max_left n k) (h1 _ ⟨by positivity, ?_⟩))⟩
    refine le_trans ?_ hk.le
    rw [one_div]
    have : (k : ℝ) ≤ (max n k : ℕ) := by exact_mod_cast le_max_right n k
    gcongr
  have hint : ∃ u₀, u₀ ∈ interior (closure (D k)) := by
    obtain ⟨y, hy⟩ := hk
    have hne : ((k : ℝ) + 1)⁻¹ ≠ 0 := by positivity
    refine ⟨((k : ℝ) + 1)⁻¹ • y, ?_⟩
    have h1 := (Homeomorph.smulOfNeZero (((k : ℝ) + 1)⁻¹) hne (α := Y)).preimage_interior (closure (D k))
    have h2 : y ∈ (Homeomorph.smulOfNeZero (((k : ℝ) + 1)⁻¹) hne (α := Y)) ⁻¹' interior (closure (D k)) := by
      rw [h1]; exact hy
    exact h2
  obtain ⟨u₀, hu₀⟩ := hint
  obtain ⟨N, hN⟩ : ∃ N, (0 : Y) ∈ interior (closure (D N)) := by
    obtain ⟨n, t₀, ht₀, h1⟩ := habs (-u₀)
    refine ⟨max k n, ?_⟩
    have h2 : t₀ • (-u₀) ∈ closure (D (max k n)) := subset_closure (hDm (le_max_right _ _) (h1 _ ⟨ht₀.le, le_rfl⟩))
    have h3 : u₀ ∈ interior (closure (D (max k n))) := interior_mono (closure_mono (hDm (le_max_left _ _))) hu₀
    have h4 := (hDc (max k n)).closure.combo_interior_self_mem_interior h3 h2
      (show 0 < t₀ / (1 + t₀) by positivity) (show 0 ≤ 1 / (1 + t₀) by positivity) (by field_simp; ring)
    convert h4 using 1
    rw [smul_neg, smul_neg, smul_smul, ← sub_eq_add_neg, ← sub_smul]
    rw [show t₀ / (1 + t₀) - 1 / (1 + t₀) * t₀ = 0 by ring, zero_smul]
  obtain ⟨ρ, hρ, hball⟩ := Metric.mem_nhds_iff.1 (mem_interior_iff_mem_nhds.1 hN)
  -- successive approximation
  have happ : ∀ v : Y, ‖v‖ < ρ → ∃ u ∈ D N, ‖v - u‖ < ρ / 2 := by
    intro v hv
    have h1 : v ∈ closure (D N) := hball (by simpa using hv)
    obtain ⟨u, hu, h2⟩ := Metric.mem_closure_iff.1 h1 _ (half_pos hρ)
    exact ⟨u, hu, by rw [← dist_eq_norm]; exact h2⟩
  refine ⟨N, ρ / 2, half_pos hρ, fun u hu => ?_⟩
  let B := {v : Y // ‖v‖ < ρ}
  choose d hdD hd using fun v : B => happ v.1 v.2
  have hstep : ∀ v : B, ‖(2 : ℝ) • (v.1 - d v)‖ < ρ := fun v => by
    rw [norm_smul, Real.norm_of_nonneg zero_le_two]; linarith [hd v]
  let v : ℕ → B := fun n => Nat.rec ⟨(2 : ℝ) • u, by rw [norm_smul, Real.norm_of_nonneg zero_le_two]; linarith⟩
    (fun _ w => ⟨(2 : ℝ) • (w.1 - d w), hstep w⟩) n
  have hv0 : (v 0).1 = (2 : ℝ) • u := rfl
  have hvs : ∀ n, (v (n + 1)).1 = (2 : ℝ) • ((v n).1 - d (v n)) := fun n => rfl
  choose x hx hxW using fun n => hdD (v n)
  have hxs : Summable fun n : ℕ => (1 / 2 : ℝ) ^ (n + 1) • x n := by
    refine Summable.of_norm_bounded (g := fun n : ℕ => (1 / 2 : ℝ) ^ n * N)
      ((summable_geometric_of_lt_one (by norm_num) (by norm_num)).mul_right _) fun n => ?_
    rw [norm_smul, Real.norm_of_nonneg (by positivity), pow_succ]
    have h1 := hx n
    have h2 : (0 : ℝ) < (1 / 2) ^ n := by positivity
    have h3 : (0 : ℝ) ≤ N := Nat.cast_nonneg N
    nlinarith [mul_le_mul_of_nonneg_left h1 h2.le, mul_nonneg h2.le h3]
  have hpart : ∀ n : ℕ, ∀ z ∈ W, (∑ i ∈ Finset.range n, (1 / 2 : ℝ) ^ (i + 1) • (x i, d (v i), (N : ℝ))) +
      (1 / 2 : ℝ) ^ n • z ∈ W := by
    intro n
    induction n with
    | zero => intro z hz; simpa using hz
    | succ n ih =>
      intro z hz
      have h1 := hWc (hxW n) hz (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num)
      have h2 := ih _ h1
      rw [Finset.sum_range_succ, add_assoc]
      convert h2 using 2
      rw [smul_add, smul_smul, smul_smul, ← pow_succ]
  have husum : ∀ n : ℕ, ∑ i ∈ Finset.range n, (1 / 2 : ℝ) ^ (i + 1) • d (v i) = u - (1 / 2 : ℝ) ^ (n + 1) • (v n).1 := by
    intro n
    induction n with
    | zero => rw [hv0, smul_smul]; simp
    | succ n ih =>
      rw [Finset.sum_range_succ, ih, hvs, smul_smul, pow_succ (1 / 2 : ℝ) (n + 1), mul_assoc,
        show (1 / 2 : ℝ) * 2 = 1 by norm_num, mul_one, smul_sub]
      abel
  have hpow : Tendsto (fun n : ℕ => (1 / 2 : ℝ) ^ n) atTop (𝓝 0) :=
    tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
  have hlimu : Tendsto (fun n : ℕ => ∑ i ∈ Finset.range n, (1 / 2 : ℝ) ^ (i + 1) • d (v i)) atTop (𝓝 u) := by
    simp only [husum]
    have h1 : Tendsto (fun n : ℕ => (1 / 2 : ℝ) ^ (n + 1) • (v n).1) atTop (𝓝 0) := by
      refine squeeze_zero_norm (a := fun n : ℕ => (1 / 2 : ℝ) ^ n * ρ) (fun n => ?_) (by simpa using hpow.mul_const ρ)
      rw [norm_smul, Real.norm_of_nonneg (by positivity), pow_succ]
      have h2 : (0 : ℝ) < (1 / 2) ^ n := by positivity
      nlinarith [(v n).2, mul_le_mul_of_nonneg_left (v n).2.le h2.le, mul_pos h2 hρ]
    simpa using h1.const_sub u
  have hlimN : Tendsto (fun n : ℕ => ∑ i ∈ Finset.range n, (1 / 2 : ℝ) ^ (i + 1) • (N : ℝ)) atTop (𝓝 N) := by
    have h1 : ∀ n : ℕ, ∑ i ∈ Finset.range n, (1 / 2 : ℝ) ^ (i + 1) • (N : ℝ) = N - (1 / 2 : ℝ) ^ n * N := by
      intro n
      induction n with
      | zero => simp
      | succ n ih => rw [Finset.sum_range_succ, ih, smul_eq_mul, pow_succ]; ring
    simp only [h1]
    simpa using (hpow.mul_const (N : ℝ)).const_sub (N : ℝ)
  have hlim : Tendsto (fun n : ℕ => (∑ i ∈ Finset.range n, (1 / 2 : ℝ) ^ (i + 1) • (x i, d (v i), (N : ℝ))) +
      (1 / 2 : ℝ) ^ n • (x 0, d (v 0), (N : ℝ))) atTop (𝓝 (∑' n : ℕ, (1 / 2 : ℝ) ^ (n + 1) • x n, u, (N : ℝ))) := by
    have h1 := hxs.hasSum.tendsto_sum_nat.prodMk_nhds (hlimu.prodMk_nhds hlimN)
    have h2 := h1.add (hpow.smul_const (x 0, d (v 0), (N : ℝ)))
    rw [zero_smul, add_zero] at h2
    refine h2.congr fun n => ?_
    congr 1
    simp only [Prod.smul_mk]
    rw [Prod.ext_iff, Prod.ext_iff]
    simp [Prod.fst_sum, Prod.snd_sum]
  have hfinal := hWcl.mem_of_tendsto hlim (Eventually.of_forall fun n => hpart n _ (hxW 0))
  obtain ⟨s, t, h1, h2, h3⟩ := (hWiff _ _ _).1 hfinal
  exact ⟨_, s, t, h1, h2, h3⟩

/-- Q5443003, **Fenchel's duality theorem**: let `X`, `Y` be real Banach spaces, `f : X → ℝ ∪ {+∞}` and
`g : Y → ℝ ∪ {+∞}` convex functions and `A : X → Y` a bounded linear map. The values of the Fenchel problems
`p* = inf_x (f x + g (A x))` and `d* = sup_y (-f*(A* y) - g*(-y))` satisfy weak duality `d* ≤ p*`. If one of the following
conditions holds, then `p* = d*`, and the supremum is attained if it is not `-∞`:
* `f` and `g` are lower semicontinuous and `0` is in the algebraic interior of `dom g - A (dom f)`;
* there is a point `x` with `f x < ∞` such that `g` is finite and continuous at `A x`. -/
theorem fenchel_duality [CompleteSpace X] [CompleteSpace Y] {f : X → EReal} {g : Y → EReal} (hf : ∀ x, f x ≠ ⊥)
    (hg : ∀ y, g y ≠ ⊥) (hfc : Convex ℝ (epigraph f)) (hgc : Convex ℝ (epigraph g)) (A : X →L[ℝ] Y) :
    dual f g A ≤ primal f g A ∧
    (((LowerSemicontinuous f ∧ LowerSemicontinuous g ∧ (0 : Y) ∈ core {u | ∃ x z, f x ≠ ⊤ ∧ g z ≠ ⊤ ∧ u = z - A x}) ∨
        ∃ x, f x ≠ ⊤ ∧ g (A x) ≠ ⊤ ∧ ContinuousAt g (A x)) →
      primal f g A = dual f g A ∧ (dual f g A ≠ ⊥ → ∃ y, dualObj f g A y = dual f g A)) := by
  refine ⟨weak_duality hf hg A, ?_⟩
  rintro (⟨h1, h2, h3⟩ | ⟨x, h1, h2, h3⟩)
  · obtain ⟨R, δ, hδ, h⟩ := bounded_of_core hf hg hfc hgc h1 h2 A h3
    exact strong_of_bounded hf hg hfc hgc A hδ h
  · obtain ⟨s, hs⟩ := exists_real (hf x) h1
    obtain ⟨t, ht⟩ := exists_real (hg _) h2
    have h4 : ∀ᶠ z in 𝓝 (A x), g z < ((t + 1 : ℝ) : EReal) := h3.eventually (gt_mem_nhds (by
      rw [ht, EReal.coe_lt_coe_iff]; linarith))
    obtain ⟨δ, hδ, h5⟩ := Metric.eventually_nhds_iff.1 h4
    refine strong_of_bounded hf hg hfc hgc A (R := s + (t + 1)) hδ fun u hu => ?_
    exact ⟨x, s, t + 1, hs.le, (h5 (by simpa [dist_eq_norm] using hu)).le, le_rfl⟩

end Thousand.FenchelDuality
