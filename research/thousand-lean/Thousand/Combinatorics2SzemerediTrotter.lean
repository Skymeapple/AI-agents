import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-! # The Szemerédi–Trotter theorem

The proof goes through the crossing inequality for straight line drawings. The linear bound for drawings without crossings
is obtained by sweeping the wedges between neighbouring edges. -/

namespace Thousand.SzemerediTrotter

open Finset

/-- An edge goes from its left end `e.1` to its right end `e.2`. -/
abbrev Ed := (ℝ × ℝ) × (ℝ × ℝ)

noncomputable def slope (e : Ed) : ℝ := (e.2.2 - e.1.2) / (e.2.1 - e.1.1)

/-- The height of the line through `e` above the abscissa `t`. -/
noncomputable def ht (e : Ed) (t : ℝ) : ℝ := e.1.2 + slope e * (t - e.1.1)

theorem ht_left (e : Ed) : ht e e.1.1 = e.1.2 := by simp [ht]

theorem ht_right {e : Ed} (h : e.1.1 < e.2.1) : ht e e.2.1 = e.2.2 := by
  have : e.2.1 - e.1.1 ≠ 0 := (sub_pos.2 h).ne'
  unfold ht slope; field_simp; ring

/-- The edges `e` and `f` cross at a point inside both. -/
def Cross (e f : Ed) : Prop :=
  e ≠ f ∧ ∃ t, e.1.1 < t ∧ t < e.2.1 ∧ f.1.1 < t ∧ t < f.2.1 ∧ ht e t = ht f t

theorem Cross.symm {e f : Ed} (h : Cross e f) : Cross f e := by
  obtain ⟨h1, t, a, b, c, d, h2⟩ := h; exact ⟨h1.symm, t, c, d, a, b, h2.symm⟩

/-- Two lines that change their order meet. -/
theorem meet {e f : Ed} {s t : ℝ} (hst : s < t) (h1 : ht e s < ht f s) (h2 : ht f t < ht e t) :
    ∃ r, s < r ∧ r < t ∧ ht e r = ht f r := by
  simp only [ht] at *
  set a := slope e; set b := slope f
  have hab : 0 < a - b := by
    by_contra h
    have : (a - b) * (t - s) ≤ 0 := mul_nonpos_of_nonpos_of_nonneg (by linarith) (by linarith)
    nlinarith
  refine ⟨((f.1.2 - b * f.1.1) - (e.1.2 - a * e.1.1)) / (a - b), ?_, ?_, ?_⟩
  · rw [lt_div_iff₀ hab]; nlinarith
  · rw [div_lt_iff₀ hab]; nlinarith
  · field_simp; ring

/-- A drawing: `V` are the vertices, with distinct abscissae; no vertex lies inside an edge. -/
structure Drawing (V : Finset (ℝ × ℝ)) (E : Finset Ed) : Prop where
  inj : Set.InjOn Prod.fst (V : Set (ℝ × ℝ))
  left : ∀ e ∈ E, e.1 ∈ V
  right : ∀ e ∈ E, e.2 ∈ V
  lt : ∀ e ∈ E, e.1.1 < e.2.1
  avoid : ∀ e ∈ E, ∀ v ∈ V, e.1.1 < v.1 → v.1 < e.2.1 → ht e v.1 ≠ v.2

theorem Drawing.mono {V W : Finset (ℝ × ℝ)} {E F : Finset Ed} (h : Drawing V E) (hW : W ⊆ V) (hF : F ⊆ E)
    (h1 : ∀ e ∈ F, e.1 ∈ W) (h2 : ∀ e ∈ F, e.2 ∈ W) : Drawing W F :=
  ⟨h.inj.mono (by exact_mod_cast hW), h1, h2, fun e he => h.lt e (hF he), fun e he v hv => h.avoid e (hF he) v (hW hv)⟩

theorem ht_eq_of_slope {e f : Ed} (h : e.1 = f.1) (hs : slope e = slope f) (t : ℝ) : ht e t = ht f t := by
  unfold ht; rw [h, hs]

/-- Edges with the same left end and the same slope are equal. -/
theorem Drawing.eq_of_slope {V : Finset (ℝ × ℝ)} {E : Finset Ed} (h : Drawing V E) {e f : Ed} (he : e ∈ E) (hf : f ∈ E)
    (h1 : e.1 = f.1) (hs : slope e = slope f) : e = f := by
  have l1 := h.lt e he
  have l2 := h.lt f hf
  rcases lt_trichotomy e.2.1 f.2.1 with h2 | h2 | h2
  · exact absurd (by rw [← ht_eq_of_slope h1 hs, ht_right l1]) (h.avoid f hf e.2 (h.right e he) (by rw [← h1]; exact l1) h2)
  · exact Prod.ext h1 (h.inj (h.right e he) (h.right f hf) h2)
  · exact absurd (by rw [ht_eq_of_slope h1 hs, ht_right l2]) (h.avoid e he f.2 (h.right f hf) (by rw [h1]; exact l2) h2)

theorem ht_lt_iff {e f : Ed} (h : e.1 = f.1) {t : ℝ} (ht' : e.1.1 < t) : ht e t < ht f t ↔ slope e < slope f := by
  unfold ht; rw [← h, add_lt_add_iff_left, mul_lt_mul_iff_left₀ (sub_pos.2 ht')]

/-- The sweep: between the edges `f` and `e` with the same left end, `e` following `f`, no other edge can be found before the
first vertex. -/
theorem wedge {V : Finset (ℝ × ℝ)} {E : Finset Ed} (h : Drawing V E) (hc : ∀ e ∈ E, ∀ f ∈ E, ¬ Cross e f) {e f g : Ed}
    (he : e ∈ E) (hf : f ∈ E) (hg : g ∈ E) (h1 : e.1 = f.1)
    (hnext : ∀ k ∈ E, k.1 = e.1 → slope f < slope k → slope k < slope e → False) {t : ℝ} (t1 : e.1.1 < t) (t2 : t ≤ e.2.1)
    (t3 : t ≤ f.2.1) (t4 : g.1.1 < t) (t5 : t < g.2.1)
    (hempty : ∀ w ∈ V, e.1.1 < w.1 → w.1 < t → ht f w.1 ≤ w.2 → w.2 ≤ ht e w.1 → False)
    (k1 : ht f t < ht g t) (k2 : ht g t < ht e t) : False := by
  have nc1 : ∀ r, e.1.1 < r → g.1.1 < r → r < t → ht g r ≠ ht e r := fun r r1 r2 r3 hr => by
    refine hc g hg e he ⟨?_, r, r2, r3.trans t5, r1, r3.trans_le t2, hr⟩
    rintro rfl; exact k2.false
  have nc2 : ∀ r, e.1.1 < r → g.1.1 < r → r < t → ht g r ≠ ht f r := fun r r1 r2 r3 hr => by
    refine hc g hg f hf ⟨?_, r, r2, r3.trans t5, by rwa [← h1], r3.trans_le t3, hr⟩
    rintro rfl; exact k1.false
  rcases lt_or_ge e.1.1 g.1.1 with h2 | h2
  · refine hempty g.1 (h.left g hg) h2 t4 ?_ ?_
    · by_contra hlt
      rw [not_le, ← ht_left g] at hlt
      obtain ⟨r, r1, r2, r3⟩ := meet t4 hlt k1
      exact nc2 r (h2.trans r1) r1 r2 r3
    · by_contra hlt
      rw [not_le, ← ht_left g] at hlt
      obtain ⟨r, r1, r2, r3⟩ := meet t4 hlt k2
      exact nc1 r (h2.trans r1) r1 r2 r3.symm
  · have ef : ht f e.1.1 = e.1.2 := by rw [h1]; exact ht_left f
    rcases lt_trichotomy (ht g e.1.1) e.1.2 with h3 | h3 | h3
    · obtain ⟨r, r1, r2, r3⟩ := meet t1 (by rwa [ef]) k1
      exact nc2 r r1 (h2.trans_lt r1) r2 r3
    · rcases h2.lt_or_eq with h4 | h4
      · exact h.avoid g hg e.1 (h.left e he) h4 (t1.trans t5) h3
      · have h5 : g.1 = e.1 := h.inj (h.left g hg) (h.left e he) h4
        refine hnext g hg h5 ?_ ?_
        · rwa [← ht_lt_iff (h1.symm.trans h5.symm) (by rwa [← h1])]
        · rwa [← ht_lt_iff h5 t4]
    · obtain ⟨r, r1, r2, r3⟩ := meet t1 (by rwa [ht_left]) k2
      exact nc1 r r1 (h2.trans_lt r1) r2 r3.symm

/-- A drawing without crossings has at most `3 |V|` edges. -/
theorem planar {V : Finset (ℝ × ℝ)} {E : Finset Ed} (h : Drawing V E) (hc : ∀ e ∈ E, ∀ f ∈ E, ¬ Cross e f) :
    #E ≤ 3 * #V := by
  classical
  let Q : Ed → Prop := fun e => ∃ f ∈ E, f.1 = e.1 ∧ slope f < slope e
  have h1 : #(E.filter fun e => ¬ Q e) ≤ #V := by
    refine card_le_card_of_injOn Prod.fst (fun e he => h.left e (mem_filter.1 he).1) fun e he f hf hef => ?_
    obtain ⟨he, he'⟩ := mem_filter.1 he
    obtain ⟨hf, hf'⟩ := mem_filter.1 hf
    rcases lt_trichotomy (slope e) (slope f) with h1 | h1 | h1
    · exact absurd ⟨e, he, hef, h1⟩ hf'
    · exact h.eq_of_slope he hf hef h1
    · exact absurd ⟨f, hf, hef.symm, h1⟩ he'
  -- the next edge below
  have h2 : ∀ e, e ∈ E → Q e → ∃ f ∈ E, e.1 = f.1 ∧ slope f < slope e ∧
      ∀ k ∈ E, k.1 = e.1 → slope f < slope k → slope k < slope e → False := by
    rintro e he ⟨f₀, hf₀, a, b⟩
    obtain ⟨f, hf, hmax⟩ := exists_max_image (E.filter fun f => f.1 = e.1 ∧ slope f < slope e) slope
      ⟨f₀, mem_filter.2 ⟨hf₀, a, b⟩⟩
    obtain ⟨hf1, hf2, hf3⟩ := mem_filter.1 hf
    exact ⟨f, hf1, hf2.symm, hf3, fun k hk k1 k2 k3 => (hmax k (mem_filter.2 ⟨hk, k1, k3⟩)).not_gt k2⟩
  choose! N n1 n2 n3 n4 using h2
  have h3 : ∀ e, e ∈ E → Q e → ∃ w ∈ V, (e.1.1 < w.1 ∧ w.1 ≤ e.2.1 ∧ w.1 ≤ (N e).2.1 ∧ ht (N e) w.1 ≤ w.2 ∧ w.2 ≤ ht e w.1) ∧
      ∀ u ∈ V, e.1.1 < u.1 → u.1 < w.1 → ht (N e) u.1 ≤ u.2 → u.2 ≤ ht e u.1 → False := by
    intro e he hQ
    have l1 := h.lt e he
    have l2 := h.lt _ (n1 e he hQ)
    have e1 := n2 e he hQ
    obtain ⟨w, hw, hmin⟩ := exists_min_image (V.filter fun w => e.1.1 < w.1 ∧ w.1 ≤ e.2.1 ∧ w.1 ≤ (N e).2.1 ∧
      ht (N e) w.1 ≤ w.2 ∧ w.2 ≤ ht e w.1) Prod.fst (by
        rcases le_total e.2.1 (N e).2.1 with h4 | h4
        · refine ⟨e.2, mem_filter.2 ⟨h.right e he, l1, le_rfl, h4, ?_, (ht_right l1).ge⟩⟩
          rw [← ht_right l1]
          exact ((ht_lt_iff e1.symm (by rwa [← e1])).2 (n3 e he hQ)).le
        · refine ⟨(N e).2, mem_filter.2 ⟨h.right _ (n1 e he hQ), by rwa [e1], h4, le_rfl, (ht_right l2).le, ?_⟩⟩
          conv_lhs => rw [← ht_right l2]
          exact ((ht_lt_iff e1.symm l2).2 (n3 e he hQ)).le)
    obtain ⟨hw1, hw2⟩ := mem_filter.1 hw
    exact ⟨w, hw1, hw2, fun u hu u1 u2 u3 u4 => (hmin u (mem_filter.2 ⟨hu, u1, u2.le.trans hw2.2.1, u2.le.trans hw2.2.2.1,
      u3, u4⟩)).not_gt u2⟩
  choose! W w1 w2 w3 using h3
  have h4 : #(E.filter Q) ≤ #(V ×ˢ (univ : Finset Bool)) := by
    refine card_le_card_of_injOn (fun e => (W e, decide ((W e).2 < ht e (W e).1))) (fun e he => ?_) ?_
    · obtain ⟨he, he'⟩ := mem_filter.1 he
      exact mem_product.2 ⟨w1 e he he', mem_univ _⟩
    · intro e he g hg heg
      obtain ⟨he, he'⟩ := mem_filter.1 he
      obtain ⟨hg, hg'⟩ := mem_filter.1 hg
      simp only [Prod.mk.injEq, decide_eq_decide] at heg
      obtain ⟨hW, hT⟩ := heg
      obtain ⟨a1, a2, a3, a4, a5⟩ := w2 e he he'
      obtain ⟨b1, b2, b3, b4, b5⟩ := w2 g hg hg'
      have a6 := w3 e he he'
      have b6 := w3 g hg hg'
      rw [← hW] at b1 b2 b3 b4 b5 b6 hT
      by_cases ht1 : (W e).2 < ht e (W e).1
      · -- both edges are strictly above
        have ht2 := hT.1 ht1
        have a7 : (W e).1 < e.2.1 := lt_of_le_of_ne a2 fun hh => by rw [hh, ht_right (h.lt e he)] at ht1; rw [h.inj (w1 e he he') (h.right e he) hh] at ht1; exact ht1.false
        have b7 : (W e).1 < g.2.1 := lt_of_le_of_ne b2 fun hh => by rw [hh, ht_right (h.lt g hg)] at ht2; rw [h.inj (w1 e he he') (h.right g hg) hh] at ht2; exact ht2.false
        rcases lt_trichotomy (ht e (W e).1) (ht g (W e).1) with h5 | h5 | h5
        · exact (wedge h hc hg (n1 g hg hg') he (n2 g hg hg') (n4 g hg hg') b1 b2 b3 a1 a7 b6 (b4.trans_lt ht1) h5).elim
        · by_contra hne
          exact hc e he g hg ⟨hne, _, a1, a7, b1, b7, h5⟩
        · exact (wedge h hc he (n1 e he he') hg (n2 e he he') (n4 e he he') a1 a2 a3 b1 b7 a6 (a4.trans_lt ht2) h5).elim
      · -- the vertex is the right end of both edges
        have ht2 : ¬ (W e).2 < ht g (W e).1 := fun hh => ht1 (hT.2 hh)
        have e1 := le_antisymm a5 (not_lt.1 ht1)
        have g1 := le_antisymm b5 (not_lt.1 ht2)
        have s1 : ht (N e) (W e).1 < (W e).2 := by
          rw [e1]; exact (ht_lt_iff (n2 e he he').symm (by rwa [← n2 e he he'])).2 (n3 e he he')
        have s2 : ht (N g) (W e).1 < (W e).2 := by
          rw [g1]; exact (ht_lt_iff (n2 g hg hg').symm (by rwa [← n2 g hg hg'])).2 (n3 g hg hg')
        have a7 : (W e).1 < (N e).2.1 := lt_of_le_of_ne a3 fun hh => by
          rw [hh, ht_right (h.lt _ (n1 e he he')), h.inj (w1 e he he') (h.right _ (n1 e he he')) hh] at s1; exact s1.false
        have b7 : (W e).1 < (N g).2.1 := lt_of_le_of_ne b3 fun hh => by
          rw [hh, ht_right (h.lt _ (n1 g hg hg')), h.inj (w1 e he he') (h.right _ (n1 g hg hg')) hh] at s2; exact s2.false
        have a8 : (N e).1.1 < (W e).1 := by rwa [← n2 e he he']
        have b8 : (N g).1.1 < (W e).1 := by rwa [← n2 g hg hg']
        rcases lt_trichotomy (ht (N e) (W e).1) (ht (N g) (W e).1) with h5 | h5 | h5
        · exact (wedge h hc he (n1 e he he') (n1 g hg hg') (n2 e he he') (n4 e he he') a1 a2 a3 b8 b7 a6 h5 (by rwa [← e1])).elim
        · have h6 : N e = N g := by
            by_contra hne
            exact hc _ (n1 e he he') _ (n1 g hg hg') ⟨hne, _, a8, a7, b8, b7, h5⟩
          have h7 : e.1 = g.1 := (n2 e he he').trans (h6 ▸ (n2 g hg hg').symm)
          have e2 : W e = e.2 := by
            by_contra hne
            refine h.avoid e he _ (w1 e he he') a1 (lt_of_le_of_ne a2 fun hh => hne ?_) e1.symm
            exact h.inj (w1 e he he') (h.right e he) hh
          have g2 : W e = g.2 := by
            by_contra hne
            refine h.avoid g hg _ (w1 e he he') b1 (lt_of_le_of_ne b2 fun hh => hne ?_) g1.symm
            exact h.inj (w1 e he he') (h.right g hg) hh
          exact Prod.ext h7 (e2.symm.trans g2)
        · exact (wedge h hc hg (n1 g hg hg') (n1 e he he') (n2 g hg hg') (n4 g hg hg') b1 b2 b3 a8 a7 b6 h5 (by rwa [← g1])).elim
  rw [card_product, card_univ, Fintype.card_bool] at h4
  have h5 := card_filter_add_card_filter_not (s := E) Q
  omega

/-! ### The crossing inequality -/

open Classical in
/-- The ordered pairs of crossing edges. -/
noncomputable def crossings (E : Finset Ed) : Finset (Ed × Ed) := (E ×ˢ E).filter fun x => Cross x.1 x.2

theorem weak {V : Finset (ℝ × ℝ)} {E : Finset Ed} (h : Drawing V E) : #E ≤ 3 * #V + #(crossings E) := by
  classical
  induction hk : #E generalizing E with
  | zero => omega
  | succ k ih =>
    by_cases hc : ∀ e ∈ E, ∀ f ∈ E, ¬ Cross e f
    · have := planar h hc; omega
    · push Not at hc
      obtain ⟨e, he, f, hf, hef⟩ := hc
      have h1 := ih (h.mono Subset.rfl (erase_subset e E) (fun x hx => h.left x (mem_of_mem_erase hx))
        fun x hx => h.right x (mem_of_mem_erase hx)) (by rw [card_erase_of_mem he]; omega)
      have h2 : crossings (E.erase e) ⊂ crossings E := by
        refine Finset.ssubset_iff_subset_ne.2 ⟨fun x hx => ?_, fun hh => ?_⟩
        · simp only [crossings, mem_filter, mem_product, mem_erase] at hx ⊢
          exact ⟨⟨hx.1.1.2, hx.1.2.2⟩, hx.2⟩
        · have : (e, f) ∈ crossings E := by simp only [crossings, mem_filter, mem_product]; exact ⟨⟨he, hf⟩, hef⟩
          rw [← hh] at this
          simp [crossings] at this
      have := card_lt_card h2
      omega

/-- The ends of crossing edges are four points. -/
theorem Drawing.four {V : Finset (ℝ × ℝ)} {E : Finset Ed} (h : Drawing V E) {e f : Ed} (he : e ∈ E) (hf : f ∈ E)
    (hc : Cross e f) : #({e.1, e.2, f.1, f.2} : Finset (ℝ × ℝ)) = 4 := by
  obtain ⟨hne, t, a, b, c, d, hm⟩ := hc
  have l1 := h.lt e he
  have l2 := h.lt f hf
  have n1 : e.1 ≠ f.1 := fun h1 => by
    refine hne (h.eq_of_slope he hf h1 ?_)
    rcases lt_trichotomy (slope e) (slope f) with h2 | h2 | h2
    · exact absurd hm ((ht_lt_iff h1 a).2 h2).ne
    · exact h2
    · exact absurd hm.symm ((ht_lt_iff h1.symm c).2 h2).ne
  have n2 : e.2 ≠ f.2 := fun h1 => by
    have hs : slope e = slope f := by
      have e1 := ht_right l1
      have e2 := ht_right l2
      rw [← h1, ← e1] at e2
      unfold ht at e2 hm
      have h3 : (slope e - slope f) * (e.2.1 - t) = 0 := by linear_combination -hm - e2
      exact sub_eq_zero.1 ((mul_eq_zero.1 h3).resolve_right (sub_pos.2 b).ne')
    have hh : ∀ r, ht e r = ht f r := fun r => by
      unfold ht at hm ⊢; rw [hs] at hm ⊢; linear_combination hm
    rcases lt_trichotomy e.1.1 f.1.1 with h2 | h2 | h2
    · exact h.avoid e he f.1 (h.left f hf) h2 (by rw [h1]; exact l2) (by rw [hh, ht_left])
    · exact n1 (h.inj (h.left e he) (h.left f hf) h2)
    · exact h.avoid f hf e.1 (h.left e he) h2 (by rw [← h1]; exact l1) (by rw [← hh, ht_left])
  have n3 : e.1 ≠ e.2 := fun h1 => by rw [← h1] at l1; exact l1.false
  have n4 : f.1 ≠ f.2 := fun h1 => by rw [← h1] at l2; exact l2.false
  have n5 : e.1 ≠ f.2 := fun h1 => by rw [← h1] at d; exact a.not_gt d
  have n6 : e.2 ≠ f.1 := fun h1 => by rw [← h1] at c; exact b.not_gt c
  rw [card_insert_of_notMem (by simp [n1, n3, n5]), card_insert_of_notMem (by simp [n2, n6]), card_pair n4]

/-- The weight of the sets that contain `T`. -/
theorem sum_weight {α : Type*} [DecidableEq α] {V T : Finset α} (hT : T ⊆ V) (p : ℝ) :
    ∑ S ∈ V.powerset with T ⊆ S, p ^ #S * (1 - p) ^ (#V - #S) = p ^ #T := by
  have h1 : ∑ S ∈ V.powerset with T ⊆ S, p ^ #S * (1 - p) ^ (#V - #S) =
      ∑ S ∈ (V \ T).powerset, p ^ #T * (p ^ #S * (1 - p) ^ (#(V \ T) - #S)) := by
    refine sum_bij' (fun S _ => S \ T) (fun S _ => S ∪ T) ?_ ?_ ?_ ?_ ?_
    · intro S hS
      obtain ⟨hS, -⟩ := mem_filter.1 hS
      exact mem_powerset.2 (sdiff_subset_sdiff (mem_powerset.1 hS) Subset.rfl)
    · intro S hS
      exact mem_filter.2 ⟨mem_powerset.2 (union_subset ((mem_powerset.1 hS).trans sdiff_subset) hT), subset_union_right⟩
    · intro S hS
      exact sdiff_union_of_subset (mem_filter.1 hS).2
    · intro S hS
      have : Disjoint S T := disjoint_of_subset_left (mem_powerset.1 hS) sdiff_disjoint
      change (S ∪ T) \ T = S
      rw [union_sdiff_right, this.sdiff_eq_left]
    · intro S hS
      obtain ⟨hS, hS'⟩ := mem_filter.1 hS
      have a1 := card_sdiff_add_card_eq_card hS'
      have a2 := card_sdiff_add_card_eq_card hT
      have a3 : #V - #S = #(V \ T) - #(S \ T) := by omega
      rw [a3, ← a1, pow_add]; ring
  rw [h1, ← mul_sum, sum_pow_mul_eq_add_pow]; simp

theorem sampled {V : Finset (ℝ × ℝ)} {E : Finset Ed} (h : Drawing V E) {p : ℝ} (hp : 0 ≤ p) (hp1 : p ≤ 1) :
    p ^ 2 * #E ≤ 3 * (p * #V) + p ^ 4 * #(crossings E) := by
  classical
  let w : Finset (ℝ × ℝ) → ℝ := fun S => p ^ #S * (1 - p) ^ (#V - #S)
  have hw : ∀ S, 0 ≤ w S := fun S => mul_nonneg (pow_nonneg hp _) (pow_nonneg (by linarith) _)
  let F : Finset (ℝ × ℝ) → Finset Ed := fun S => E.filter fun e => ({e.1, e.2} : Finset (ℝ × ℝ)) ⊆ S
  have count : ∀ {β : Type} (A : Finset β) (T : β → Finset (ℝ × ℝ)) (k : ℕ), (∀ a ∈ A, T a ⊆ V) → (∀ a ∈ A, #(T a) = k) →
      ∑ S ∈ V.powerset, w S * #(A.filter fun a => T a ⊆ S) = p ^ k * #A := by
    intro β A T k h1 h2
    have : ∀ S ∈ V.powerset, w S * #(A.filter fun a => T a ⊆ S) = ∑ a ∈ A, if T a ⊆ S then w S else 0 := fun S _ => by
      rw [← sum_filter, sum_const, nsmul_eq_mul, mul_comm]
    rw [sum_congr rfl this, sum_comm]
    have : ∀ a ∈ A, ∑ S ∈ V.powerset, (if T a ⊆ S then w S else 0) = p ^ k := fun a ha => by
      rw [← sum_filter, sum_weight (h1 a ha), h2 a ha]
    rw [sum_congr rfl this, sum_const, nsmul_eq_mul, mul_comm]
  have c1 := count E (fun e => {e.1, e.2}) 2 (fun e he => by
    simp [insert_subset_iff, h.left e he, h.right e he]) (fun e he => card_pair fun hh => by
      have := h.lt e he; rw [hh] at this; exact this.false)
  have c2 := count V (fun v => {v}) 1 (fun v hv => by simpa using hv) (fun v _ => card_singleton v)
  have mc : ∀ x ∈ crossings E, x.1 ∈ E ∧ x.2 ∈ E ∧ Cross x.1 x.2 := fun x hx => by
    simpa [crossings, and_assoc] using hx
  have c3 := count (crossings E) (fun x => {x.1.1, x.1.2, x.2.1, x.2.2}) 4 (fun x hx => by
    obtain ⟨a, b, -⟩ := mc x hx
    simp [insert_subset_iff, h.left _ a, h.right _ a, h.left _ b, h.right _ b]) (fun x hx => by
    obtain ⟨a, b, c⟩ := mc x hx
    exact h.four a b c)
  rw [pow_one] at c2
  rw [← c1, ← c2, ← c3, mul_sum, ← sum_add_distrib]
  refine sum_le_sum fun S hS => ?_
  have h1 : Drawing S (F S) := h.mono (mem_powerset.1 hS) (filter_subset _ _)
    (fun e he => (mem_filter.1 he).2 (by simp)) fun e he => (mem_filter.1 he).2 (by simp)
  have h2 := weak h1
  have h3 : #(crossings (F S)) ≤ #((crossings E).filter fun x => ({x.1.1, x.1.2, x.2.1, x.2.2} : Finset (ℝ × ℝ)) ⊆ S) := by
    refine card_le_card fun x hx => ?_
    simp only [crossings, F, mem_filter, mem_product, insert_subset_iff, singleton_subset_iff] at hx ⊢
    tauto
  have h4 : V.filter (fun v => ({v} : Finset (ℝ × ℝ)) ⊆ S) = S := by
    ext v; simp only [mem_filter, singleton_subset_iff]
    exact ⟨fun h => h.2, fun h => ⟨mem_powerset.1 hS h, h⟩⟩
  rw [h4]
  have h5 : (#(F S) : ℝ) ≤ 3 * #S + #((crossings E).filter fun x => ({x.1.1, x.1.2, x.2.1, x.2.2} : Finset (ℝ × ℝ)) ⊆ S) := by
    exact_mod_cast h2.trans (by omega)
  have := mul_le_mul_of_nonneg_left h5 (hw S)
  linarith

theorem crossing {V : Finset (ℝ × ℝ)} {E : Finset Ed} (h : Drawing V E) (h6 : 6 * #V ≤ #E) :
    (#E : ℝ) ^ 3 ≤ 72 * (#V : ℝ) ^ 2 * #(crossings E) := by
  rcases Nat.eq_zero_or_pos #E with h0 | h0
  · rw [h0]; simp; positivity
  have hV : 0 < #V := by
    obtain ⟨e, he⟩ := card_pos.1 h0
    exact card_pos.2 ⟨_, h.left e he⟩
  have hE' : (0 : ℝ) < #E := by exact_mod_cast h0
  have hV' : (0 : ℝ) < #V := by exact_mod_cast hV
  have h6' : 6 * (#V : ℝ) ≤ #E := by exact_mod_cast h6
  have h1 := sampled h (p := 6 * #V / #E) (by positivity) (by rw [div_le_one hE']; exact h6')
  generalize (#E : ℝ) = e at *
  generalize (#V : ℝ) = n at *
  generalize (#(crossings E) : ℝ) = c at *
  have h2 : 18 * n ^ 2 / e ≤ 1296 * n ^ 4 * c / e ^ 4 := by
    have e1 : (6 * n / e) ^ 2 * e = 36 * n ^ 2 / e := by field_simp; ring
    have e2 : 3 * (6 * n / e * n) = 18 * n ^ 2 / e := by ring
    have e3 : (6 * n / e) ^ 4 * c = 1296 * n ^ 4 * c / e ^ 4 := by ring
    have e4 : 36 * n ^ 2 / e = 18 * n ^ 2 / e + 18 * n ^ 2 / e := by ring
    rw [e1, e2, e3] at h1; linarith
  rw [div_le_div_iff₀ hE' (by positivity)] at h2
  have h3 : 0 ≤ 18 * n ^ 2 * e * (72 * n ^ 2 * c - e ^ 3) := by nlinarith
  have h4 := nonneg_of_mul_nonneg_right h3 (by positivity)
  linarith

/-! ### Incidences -/

/-- The point `p` is on the line with slope `l.1` and intercept `l.2`. -/
def On (l p : ℝ × ℝ) : Prop := p.2 = l.1 * p.1 + l.2

open Classical in
/-- The pairs of neighbouring points of `P` on the line `l`. -/
noncomputable def edges (P : Finset (ℝ × ℝ)) (l : ℝ × ℝ) : Finset Ed :=
  (P ×ˢ P).filter fun e => e.1.1 < e.2.1 ∧ On l e.1 ∧ On l e.2 ∧ ∀ c ∈ P, On l c → e.1.1 < c.1 → ¬ c.1 < e.2.1

theorem mem_edges {P : Finset (ℝ × ℝ)} {l : ℝ × ℝ} {e : Ed} : e ∈ edges P l ↔ (e.1 ∈ P ∧ e.2 ∈ P) ∧
    e.1.1 < e.2.1 ∧ On l e.1 ∧ On l e.2 ∧ ∀ c ∈ P, On l c → e.1.1 < c.1 → ¬ c.1 < e.2.1 := by
  simp [edges]

theorem slope_edge {P : Finset (ℝ × ℝ)} {l : ℝ × ℝ} {e : Ed} (h : e ∈ edges P l) : slope e = l.1 := by
  obtain ⟨-, h1, h2, h3, -⟩ := mem_edges.1 h
  have : e.2.1 - e.1.1 ≠ 0 := (sub_pos.2 h1).ne'
  unfold slope; rw [div_eq_iff this, h2, h3]; ring

theorem ht_edge {P : Finset (ℝ × ℝ)} {l : ℝ × ℝ} {e : Ed} (h : e ∈ edges P l) (t : ℝ) : ht e t = l.1 * t + l.2 := by
  obtain ⟨-, h1, h2, h3, -⟩ := mem_edges.1 h
  unfold ht; rw [slope_edge h, h2]; ring

theorem line_unique {P : Finset (ℝ × ℝ)} {l l' : ℝ × ℝ} {e : Ed} (h : e ∈ edges P l) (h' : e ∈ edges P l') : l = l' := by
  have h1 := (slope_edge h).symm.trans (slope_edge h')
  have h2 := (ht_edge h 0).symm.trans (ht_edge h' 0)
  exact Prod.ext h1 (by simpa using h2)

theorem edge_unique {P : Finset (ℝ × ℝ)} (hP : Set.InjOn Prod.fst (P : Set (ℝ × ℝ))) {l : ℝ × ℝ} {e f : Ed}
    (he : e ∈ edges P l) (hf : f ∈ edges P l) {t : ℝ} (h1 : e.1.1 < t) (h2 : t < e.2.1) (h3 : f.1.1 < t) (h4 : t < f.2.1) :
    e = f := by
  obtain ⟨⟨a1, a2⟩, a3, a4, a5, a6⟩ := mem_edges.1 he
  obtain ⟨⟨b1, b2⟩, b3, b4, b5, b6⟩ := mem_edges.1 hf
  refine Prod.ext (hP a1 b1 ?_) (hP a2 b2 ?_)
  · rcases lt_trichotomy e.1.1 f.1.1 with h | h | h
    · exact absurd (h3.trans h2) (a6 _ b1 b4 h)
    · exact h
    · exact absurd (h1.trans h4) (b6 _ a1 a4 h)
  · rcases lt_trichotomy e.2.1 f.2.1 with h | h | h
    · exact absurd h (b6 _ a2 a5 (h3.trans h2))
    · exact h
    · exact absurd h (a6 _ b2 b5 (h1.trans h4))

open Classical in
theorem card_line {P : Finset (ℝ × ℝ)} (hP : Set.InjOn Prod.fst (P : Set (ℝ × ℝ))) (l : ℝ × ℝ) :
    #(P.filter (On l)) ≤ #(edges P l) + 1 := by
  rcases (P.filter (On l)).eq_empty_or_nonempty with h0 | h0
  · rw [h0]; simp
  obtain ⟨m, hm, hmax⟩ := exists_max_image _ Prod.fst h0
  have h1 : ∀ p ∈ (P.filter (On l)).erase m, ∃ q, (p, q) ∈ edges P l := by
    intro p hp
    obtain ⟨hne, hp⟩ := mem_erase.1 hp
    obtain ⟨hp1, hp2⟩ := mem_filter.1 hp
    obtain ⟨hm1, hm2⟩ := mem_filter.1 hm
    have hlt : p.1 < m.1 := lt_of_le_of_ne (hmax p hp) fun h => hne (hP hp1 hm1 h)
    obtain ⟨q, hq, hmin⟩ := exists_min_image ((P.filter (On l)).filter fun q => p.1 < q.1) Prod.fst
      ⟨m, mem_filter.2 ⟨hm, hlt⟩⟩
    obtain ⟨hq, hq3⟩ := mem_filter.1 hq
    obtain ⟨hq1, hq2⟩ := mem_filter.1 hq
    exact ⟨q, mem_edges.2 ⟨⟨hp1, hq1⟩, hq3, hp2, hq2, fun c hc hc' h2 h3 =>
      (hmin c (mem_filter.2 ⟨mem_filter.2 ⟨hc, hc'⟩, h2⟩)).not_gt h3⟩⟩
  choose! N hN using h1
  have h2 : #((P.filter (On l)).erase m) ≤ #(edges P l) :=
    card_le_card_of_injOn (fun p => (p, N p)) hN fun p _ q _ h => congrArg Prod.fst h
  rw [card_erase_of_mem hm] at h2; omega

open Classical in
/-- The theorem for lines that are not vertical and points with distinct abscissae. -/
theorem incidences (P L : Finset (ℝ × ℝ)) (hP : Set.InjOn Prod.fst (P : Set (ℝ × ℝ))) :
    (#((P ×ˢ L).filter fun x => On x.2 x.1) : ℝ) ≤ 5 * ((#P : ℝ) * #L) ^ (2 / 3 : ℝ) + 6 * #P + #L := by
  let E := L.biUnion (edges P)
  have hE : ∀ e, e ∈ E ↔ ∃ l ∈ L, e ∈ edges P l := fun e => mem_biUnion
  have hD : Drawing P E := by
    refine ⟨hP, fun e he => ?_, fun e he => ?_, fun e he => ?_, fun e he v hv h1 h2 h3 => ?_⟩ <;>
      obtain ⟨l, hl, he⟩ := (hE e).1 he
    · exact (mem_edges.1 he).1.1
    · exact (mem_edges.1 he).1.2
    · exact (mem_edges.1 he).2.1
    · rw [ht_edge he] at h3
      exact (mem_edges.1 he).2.2.2.2 v hv h3.symm h1 h2
  -- incidences and edges
  have h1 : #((P ×ˢ L).filter fun x => On x.2 x.1) ≤ #E + #L := by
    have e1 : #E = ∑ l ∈ L, #(edges P l) := card_biUnion fun l _ l' _ hne => disjoint_left.2 fun e h h' =>
      hne (line_unique h h')
    have e2 : #((P ×ˢ L).filter fun x => On x.2 x.1) = ∑ l ∈ L, #(P.filter (On l)) := by
      simp only [card_filter, sum_product_right]
    rw [e1, e2, card_eq_sum_ones L, ← sum_add_distrib]
    exact sum_le_sum fun l _ => card_line hP l
  -- crossings and pairs of lines
  have h2 : #(crossings E) ≤ #L * #L := by
    rw [← card_product]
    have hline : ∀ e, e ∈ E → ∃ l ∈ L, e ∈ edges P l := fun e => (hE e).1
    choose! ℓ l1 l2 using hline
    have mc : ∀ x ∈ crossings E, x.1 ∈ E ∧ x.2 ∈ E ∧ Cross x.1 x.2 := fun x hx => by
      simpa [crossings, and_assoc] using hx
    refine card_le_card_of_injOn (fun x => (ℓ x.1, ℓ x.2)) (fun x hx => ?_) fun x hx y hy hxy => ?_
    · obtain ⟨a, b, -⟩ := mc x hx
      exact mem_product.2 ⟨l1 _ a, l1 _ b⟩
    · obtain ⟨a, b, hne, t, t1, t2, t3, t4, t5⟩ := mc x hx
      obtain ⟨a', b', hne', t', t1', t2', t3', t4', t5'⟩ := mc y hy
      obtain ⟨h3, h4⟩ := Prod.mk.inj hxy
      have a2 := l2 _ a
      have b2 := l2 _ b
      have a2' := l2 _ a'
      have b2' := l2 _ b'
      rw [← h3] at a2'
      rw [← h4] at b2'
      have hs : (ℓ x.1).1 - (ℓ x.2).1 ≠ 0 := by
        intro h
        refine hne (edge_unique hP a2 (?_ : x.2 ∈ edges P (ℓ x.1)) t1 t2 t3 t4)
        have : ℓ x.1 = ℓ x.2 := by
          rw [ht_edge a2, ht_edge b2] at t5
          refine Prod.ext (sub_eq_zero.1 h) ?_
          linear_combination t5 - t * h
        rw [this]; exact b2
      have ht : t = t' := by
        rw [ht_edge a2, ht_edge b2] at t5
        rw [ht_edge a2', ht_edge b2'] at t5'
        have : ((ℓ x.1).1 - (ℓ x.2).1) * (t - t') = 0 := by linear_combination t5 - t5'
        exact sub_eq_zero.1 ((mul_eq_zero.1 this).resolve_left hs)
      rw [← ht] at t1' t2' t3' t4'
      exact Prod.ext (edge_unique hP a2 a2' t1 t2 t1' t2') (edge_unique hP b2 b2' t3 t4 t3' t4')
  have h1' : (#((P ×ˢ L).filter fun x => On x.2 x.1) : ℝ) ≤ #E + #L := by exact_mod_cast h1
  have h2' : (#(crossings E) : ℝ) ≤ #L * #L := by exact_mod_cast h2
  have hx : 0 ≤ ((#P : ℝ) * #L) ^ (2 / 3 : ℝ) := by positivity
  rcases le_total (6 * #P) #E with h6 | h6
  · have h3 := crossing hD h6
    have h4 : (#E : ℝ) ≤ 5 * ((#P : ℝ) * #L) ^ (2 / 3 : ℝ) := by
      rw [← pow_le_pow_iff_left₀ (by positivity) (by positivity) (show (3 : ℕ) ≠ 0 by norm_num), mul_pow, ← Real.rpow_natCast (_ ^ _),
        ← Real.rpow_mul (by positivity), show (2 / 3 : ℝ) * ((3 : ℕ) : ℝ) = ((2 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
      calc (#E : ℝ) ^ 3 ≤ 72 * (#P : ℝ) ^ 2 * #(crossings E) := h3
        _ ≤ 72 * (#P : ℝ) ^ 2 * (#L * #L) := by gcongr
        _ ≤ 5 ^ 3 * ((#P : ℝ) * #L) ^ 2 := by
          have : 0 ≤ ((#P : ℝ) * #L) ^ 2 := by positivity
          nlinarith
    have : (0 : ℝ) ≤ #P := by positivity
    linarith
  · have : (#E : ℝ) ≤ 6 * #P := by exact_mod_cast h6
    linarith

open Module in
open Classical in
/-- Q721695, **Szemerédi–Trotter theorem**: among `m` points and `n` lines in the Euclidean plane there are
`O((m n) ^ (2/3) + m + n)` incidences (pairs of a point and a line through it); explicitly, at most
`5 (m n) ^ (2/3) + 6 m + n`. -/
theorem szemeredi_trotter (P : Finset (EuclideanSpace ℝ (Fin 2))) (L : Finset (AffineSubspace ℝ (EuclideanSpace ℝ (Fin 2))))
    (hL : ∀ l ∈ L, finrank ℝ l.direction = 1) :
    (#((P ×ˢ L).filter fun x => x.1 ∈ x.2) : ℝ) ≤ 5 * ((#P : ℝ) * #L) ^ (2 / 3 : ℝ) + 6 * #P + #L := by
  have hdir : ∀ l, l ∈ L → ∃ v q : EuclideanSpace ℝ (Fin 2), v ≠ 0 ∧ ∀ p, p ∈ l ↔ ∃ c : ℝ, p - q = c • v := by
    intro l hl
    obtain ⟨q, hq⟩ : (l : Set (EuclideanSpace ℝ (Fin 2))).Nonempty := by
      by_contra hne
      have h0 : l = ⊥ := (AffineSubspace.coe_eq_bot_iff l).1 (Set.not_nonempty_iff_eq_empty.1 hne)
      have := hL _ hl
      rw [h0] at this
      rw [AffineSubspace.direction_bot, finrank_bot] at this; exact zero_ne_one this
    obtain ⟨v, hv, hv'⟩ := finrank_eq_one_iff'.1 (hL l hl)
    refine ⟨v, q, fun h => hv (Subtype.ext h), fun p => ?_⟩
    rw [← AffineSubspace.vsub_right_mem_direction_iff_mem hq, vsub_eq_sub]
    constructor
    · intro h
      obtain ⟨c, hc⟩ := hv' ⟨_, h⟩
      exact ⟨c, (congrArg Subtype.val hc).symm⟩
    · rintro ⟨c, hc⟩
      rw [hc]; exact Submodule.smul_mem _ _ v.2
  choose! v q hv hmem using hdir
  -- a direction in general position
  obtain ⟨ε, hε⟩ := Infinite.exists_notMem_finset
    (((P ×ˢ P).image (fun x => x.1 - x.2) ∪ L.image v).image fun w => -(w 0 / w 1))
  have gen : ∀ w ∈ (P ×ˢ P).image (fun x => x.1 - x.2) ∪ L.image v, w ≠ 0 → w 0 + ε * w 1 ≠ 0 := by
    intro w hw hw0 h
    have h1 : w 1 ≠ 0 := by
      intro h1
      rw [h1, mul_zero, add_zero] at h
      refine hw0 ?_
      ext i; fin_cases i
      · exact h
      · exact h1
    refine hε (mem_image.2 ⟨w, hw, ?_⟩)
    field_simp; linarith
  let φ : EuclideanSpace ℝ (Fin 2) → ℝ × ℝ := fun p => (p 0 + ε * p 1, p 1)
  have hφ : Function.Injective φ := by
    intro p p' h
    obtain ⟨h1, h2⟩ := Prod.mk.inj h
    rw [h2, add_left_inj] at h1
    ext i; fin_cases i
    · exact h1
    · exact h2
  let k : AffineSubspace ℝ (EuclideanSpace ℝ (Fin 2)) → ℝ := fun l => v l 1 / (v l 0 + ε * v l 1)
  let ψ : AffineSubspace ℝ (EuclideanSpace ℝ (Fin 2)) → ℝ × ℝ := fun l => (k l, q l 1 - k l * (q l 0 + ε * q l 1))
  have hon : ∀ l ∈ L, ∀ p, On (ψ l) (φ p) ↔ p ∈ l := by
    intro l hl p
    have h0 := gen (v l) (mem_union_right _ (mem_image_of_mem v hl)) (hv l hl)
    rw [hmem l hl]
    have hk : k l * (v l 0 + ε * v l 1) = v l 1 := div_mul_cancel₀ _ h0
    simp only [On, φ, ψ]
    constructor
    · intro h
      refine ⟨((p 0 - q l 0) + ε * (p 1 - q l 1)) / (v l 0 + ε * v l 1), ?_⟩
      have h1 : p 1 - q l 1 = ((p 0 - q l 0) + ε * (p 1 - q l 1)) / (v l 0 + ε * v l 1) * v l 1 := by
        rw [div_mul_eq_mul_div, eq_div_iff h0]
        linear_combination (v l 0 + ε * v l 1) * h + ((p 0 - q l 0) + ε * (p 1 - q l 1)) * hk
      have h2 : p 0 - q l 0 = ((p 0 - q l 0) + ε * (p 1 - q l 1)) / (v l 0 + ε * v l 1) * v l 0 := by
        have h3 : ((p 0 - q l 0) + ε * (p 1 - q l 1)) / (v l 0 + ε * v l 1) * (v l 0 + ε * v l 1) =
          (p 0 - q l 0) + ε * (p 1 - q l 1) := div_mul_cancel₀ _ h0
        linear_combination -h3 - ε * h1
      ext i; fin_cases i
      · simpa using h2
      · simpa using h1
    · rintro ⟨c, hc⟩
      have h1 : p 0 - q l 0 = c * v l 0 := by simpa using congrArg (· 0) hc
      have h2 : p 1 - q l 1 = c * v l 1 := by simpa using congrArg (· 1) hc
      linear_combination h2 - k l * h1 - k l * ε * h2 - c * hk
  have hψ : Set.InjOn ψ (L : Set (AffineSubspace ℝ (EuclideanSpace ℝ (Fin 2)))) := by
    intro l hl l' hl' h
    ext p
    rw [← hon l hl, ← hon l' hl', h]
  have hP : Set.InjOn Prod.fst ((P.image φ : Finset (ℝ × ℝ)) : Set (ℝ × ℝ)) := by
    intro a ha b hb hab
    obtain ⟨p, hp, rfl⟩ := mem_image.1 (mem_coe.1 ha)
    obtain ⟨p', hp', rfl⟩ := mem_image.1 (mem_coe.1 hb)
    by_contra hne
    refine gen (p - p') (mem_union_left _ (mem_image.2 ⟨(p, p'), mem_product.2 ⟨hp, hp'⟩, rfl⟩))
      (sub_ne_zero.2 fun h => hne (by rw [h])) ?_
    have hab : p 0 + ε * p 1 = p' 0 + ε * p' 1 := hab
    simp only [PiLp.sub_apply]; linear_combination hab
  have key := incidences (P.image φ) (L.image ψ) hP
  rw [card_image_of_injective _ hφ, card_image_of_injOn hψ] at key
  refine le_trans ?_ key
  refine Nat.cast_le.2 (card_le_card_of_injOn (fun x => (φ x.1, ψ x.2)) (fun x hx => ?_) fun x hx y hy hxy => ?_)
  · obtain ⟨h1, h2⟩ := mem_filter.1 hx
    obtain ⟨h3, h4⟩ := mem_product.1 h1
    exact mem_filter.2 ⟨mem_product.2 ⟨mem_image_of_mem φ h3, mem_image_of_mem ψ h4⟩, (hon _ h4 _).2 h2⟩
  · obtain ⟨h1, -⟩ := mem_filter.1 hx
    obtain ⟨h1', -⟩ := mem_filter.1 hy
    obtain ⟨h2, h3⟩ := Prod.mk.inj hxy
    exact Prod.ext (hφ h2) (hψ (mem_product.1 h1).2 (mem_product.1 h1').2 h3)

end Thousand.SzemerediTrotter
