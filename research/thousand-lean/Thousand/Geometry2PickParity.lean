import Mathlib.Topology.Connected.PathConnected
import Mathlib.Topology.Instances.ZMod
import Mathlib.Analysis.Convex.Topology
import Mathlib.Analysis.Convex.Segment
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic

/-! # Crossing parity for closed polygons -/

namespace Thousand.Pick

open Filter Topology

abbrev Pt := ℝ × ℝ
abbrev Ed := Pt × Pt

/-- The segment of an edge. -/
def seg (e : Ed) : Set Pt := segment ℝ e.1 e.2

theorem mem_seg {e : Ed} {x : Pt} : x ∈ seg e ↔ ∃ t : ℝ, 0 ≤ t ∧ t ≤ 1 ∧
    x.1 = e.1.1 + t * (e.2.1 - e.1.1) ∧ x.2 = e.1.2 + t * (e.2.2 - e.1.2) := by
  rw [seg, segment_eq_image']
  constructor
  · rintro ⟨t, ⟨h1, h2⟩, rfl⟩
    exact ⟨t, h1, h2, by simp, by simp⟩
  · rintro ⟨t, h1, h2, h3, h4⟩
    exact ⟨t, ⟨h1, h2⟩, by ext <;> simp [h3, h4]⟩

theorem seg_swap (a b : Pt) : seg (a, b) = seg (b, a) := segment_symm ℝ a b

theorem isClosed_seg (e : Ed) : IsClosed (seg e) := by
  rw [seg, segment_eq_image_lineMap]
  exact (isCompact_Icc.image (by fun_prop)).isClosed

/-- The height of `x` is in the half-open range of heights of `e`. -/
def Up (e : Ed) (x : Pt) : Prop := (e.1.2 ≤ x.2 ∧ x.2 < e.2.2) ∨ (e.2.2 ≤ x.2 ∧ x.2 < e.1.2)

/-- The horizontal ray from `x` to the right crosses the edge `e`. (An edge contains its lower, but not its upper end.) -/
def Crosses (e : Ed) (x : Pt) : Prop := Up e x ∧ ∃ t : ℝ, 0 < t ∧ (x.1 + t, x.2) ∈ seg e

/-- Positive if `x` is to the left of `e`. -/
def W (e : Ed) (x : Pt) : ℝ := ((e.2.1 - e.1.1) * (x.2 - e.1.2) - (x.1 - e.1.1) * (e.2.2 - e.1.2)) * (e.2.2 - e.1.2)

theorem crosses_iff {e : Ed} {x : Pt} : Crosses e x ↔ Up e x ∧ 0 < W e x := by
  refine and_congr_right fun h => ?_
  have hd : e.2.2 - e.1.2 ≠ 0 := by rcases h with h | h <;> intro h' <;> linarith [h.1, h.2]
  have hd2 : 0 < (e.2.2 - e.1.2) ^ 2 := by positivity
  constructor
  · rintro ⟨t, ht, hs⟩
    obtain ⟨s, h1, h2, h3, h4⟩ := mem_seg.1 hs
    simp only at h3 h4
    have : W e x = t * (e.2.2 - e.1.2) ^ 2 := by
      unfold W; rw [h4, show x.1 = e.1.1 + s * (e.2.1 - e.1.1) - t by linarith]; ring
    rw [this]; positivity
  · intro hW
    refine ⟨W e x / (e.2.2 - e.1.2) ^ 2, by positivity, mem_seg.2 ⟨(x.2 - e.1.2) / (e.2.2 - e.1.2), ?_, ?_, ?_, ?_⟩⟩
    · rcases h with h | h
      · exact div_nonneg (by linarith [h.1]) (by linarith [h.1, h.2])
      · exact div_nonneg_of_nonpos (by linarith [h.2]) (by linarith [h.1, h.2])
    · rcases h with h | h
      · rw [div_le_one (by linarith [h.1, h.2])]; linarith [h.2]
      · rw [div_le_one_of_neg (by linarith [h.1, h.2])]; linarith [h.1]
    · simp only [W]; field_simp; ring
    · simp only; field_simp; ring

open Classical in
noncomputable def cr (e : Ed) (x : Pt) : ZMod 2 := if Crosses e x then 1 else 0

open Classical in
theorem cr_eq (e : Ed) (x : Pt) : cr e x = if Up e x ∧ 0 < W e x then 1 else 0 := by
  unfold cr; exact if_congr crosses_iff rfl rfl

theorem cr_swap (a b : Pt) (x : Pt) : cr (a, b) x = cr (b, a) x := by
  classical
  rw [cr_eq, cr_eq]
  have h1 : Up (a, b) x ↔ Up (b, a) x := or_comm
  have h2 : W (a, b) x = W (b, a) x := by unfold W; ring
  exact if_congr (and_congr h1 (by rw [h2])) rfl rfl

open Classical in
/-- Is the vertex `a` to the right of `x₀` and not above `x`? -/
noncomputable def sd (x₀ a x : Pt) : ZMod 2 := if a.2 ≤ x.2 ∧ x₀.1 < a.1 then 1 else 0

noncomputable def rr (x₀ : Pt) (e : Ed) (x : Pt) : ZMod 2 := cr e x + sd x₀ e.1 x + sd x₀ e.2 x

theorem two_eq (a : ZMod 2) : a + a = 0 := CharTwo.add_self_eq_zero a

theorem on_of_W {e : Ed} {x : Pt} (h : Up e x) (hW : W e x = 0) : x ∈ seg e := by
  have hd : e.2.2 - e.1.2 ≠ 0 := by rcases h with h | h <;> intro h' <;> linarith [h.1, h.2]
  have h0 := (mul_eq_zero.1 hW).resolve_right hd
  refine mem_seg.2 ⟨(x.2 - e.1.2) / (e.2.2 - e.1.2), ?_, ?_, ?_, ?_⟩
  · rcases h with h | h
    · exact div_nonneg (by linarith [h.1]) (by linarith [h.1, h.2])
    · exact div_nonneg_of_nonpos (by linarith [h.2]) (by linarith [h.1, h.2])
  · rcases h with h | h
    · rw [div_le_one (by linarith [h.1, h.2])]; linarith [h.2]
    · rw [div_le_one_of_neg (by linarith [h.1, h.2])]; linarith [h.1]
  · field_simp; linarith
  · field_simp; ring

theorem continuous_W (e : Ed) : Continuous (W e) := by unfold W; fun_prop

theorem rr_swap (x₀ a b x : Pt) : rr x₀ (a, b) x = rr x₀ (b, a) x := by
  unfold rr; rw [cr_swap]; ring

theorem ev_le {a : ℝ} {x₀ : Pt} (h : a ≠ x₀.2) : ∀ᶠ x : Pt in 𝓝 x₀, (a ≤ x.2 ↔ a ≤ x₀.2) ∧ a ≠ x.2 := by
  rcases lt_or_gt_of_ne h with h | h
  · filter_upwards [(isOpen_lt continuous_const continuous_snd).mem_nhds h] with x hx
    have hx : a < x.2 := hx
    exact ⟨⟨fun _ => h.le, fun _ => hx.le⟩, hx.ne⟩
  · filter_upwards [(isOpen_lt continuous_snd continuous_const).mem_nhds h] with x hx
    have hx : x.2 < a := hx
    exact ⟨⟨fun h' => by linarith, fun h' => by linarith⟩, hx.ne'⟩

/-- One end at the height of `x₀`. -/
theorem rr_local_aux {x₀ : Pt} {e : Ed} (h : x₀ ∉ seg e) (h1 : e.1.2 = x₀.2) (h2 : e.2.2 ≠ x₀.2) :
    ∀ᶠ x in 𝓝 x₀, rr x₀ e x = rr x₀ e x₀ := by
  have hne : e.1.1 ≠ x₀.1 := fun h' => h (by
    have : x₀ = e.1 := Prod.ext h'.symm h1.symm
    rw [this]; exact left_mem_segment ℝ _ _)
  have hW : W e x₀ = (e.1.1 - x₀.1) * (e.2.2 - e.1.2) ^ 2 := by unfold W; rw [h1]; ring
  have hd2 : 0 < (e.2.2 - e.1.2) ^ 2 := by
    have : e.2.2 - e.1.2 ≠ 0 := by rw [h1]; exact sub_ne_zero.2 h2
    positivity
  rcases lt_or_gt_of_ne hne with h3 | h3
  · have hW0 : W e x₀ < 0 := by rw [hW]; exact mul_neg_of_neg_of_pos (by linarith) hd2
    filter_upwards [(isOpen_lt (continuous_W e) continuous_const).mem_nhds hW0, ev_le h2] with x hx hx2
    have hx : W e x < 0 := hx
    simp only [rr, cr_eq, sd, hx.not_gt, hW0.not_gt, h3.not_gt, and_false, hx2.1]
  · have hW0 : 0 < W e x₀ := by rw [hW]; exact mul_pos (by linarith) hd2
    filter_upwards [(isOpen_lt (continuous_const (y := (0 : ℝ))) (continuous_W e)).mem_nhds hW0, ev_le h2] with x hx hx2
    have hx : 0 < W e x := hx
    simp only [rr, cr_eq, sd, hx, hW0, h3, and_true, hx2.1, Up]
    congr 1
    have e1 : x₀.2 < e.2.2 ↔ ¬ e.2.2 ≤ x₀.2 := not_le.symm
    have e2 : x.2 < e.2.2 ↔ ¬ e.2.2 ≤ x.2 := not_le.symm
    have e3 : x.2 < e.1.2 ↔ ¬ e.1.2 ≤ x.2 := not_le.symm
    have e4 : e.1.2 ≤ x₀.2 := h1.le
    have e5 : ¬ x₀.2 < e.1.2 := not_lt.2 h1.le
    simp only [e1, e2, e3, hx2.1, e4, e5, and_false, or_false, true_and]
    by_cases k1 : e.2.2 ≤ x₀.2 <;> by_cases k2 : e.1.2 ≤ x.2 <;> simp [k1, k2] <;> decide

theorem rr_local {x₀ : Pt} {e : Ed} (h : x₀ ∉ seg e) : ∀ᶠ x in 𝓝 x₀, rr x₀ e x = rr x₀ e x₀ := by
  by_cases h1 : e.1.2 = x₀.2 <;> by_cases h2 : e.2.2 = x₀.2
  · refine Eventually.of_forall fun x => ?_
    have hU : ∀ x, ¬ Up e x := fun x hx => by rcases hx with hx | hx <;> linarith [hx.1, hx.2]
    have h3 : x₀.1 < e.1.1 ↔ x₀.1 < e.2.1 := by
      by_contra hc
      apply h
      have hd : e.2.1 - e.1.1 ≠ 0 := fun h' => hc (by rw [show e.2.1 = e.1.1 by linarith])
      refine mem_seg.2 ⟨(x₀.1 - e.1.1) / (e.2.1 - e.1.1), ?_, ?_, by field_simp; ring, by rw [h1, h2]; ring⟩
      · by_cases h4 : x₀.1 < e.1.1
        · have h5 : ¬ x₀.1 < e.2.1 := fun h5 => hc ⟨fun _ => h5, fun _ => h4⟩
          exact div_nonneg_of_nonpos (by linarith) (by linarith)
        · have h5 : x₀.1 < e.2.1 := by by_contra h5; exact hc ⟨fun h6 => absurd h6 h4, fun h6 => absurd h6 h5⟩
          exact div_nonneg (by linarith) (by linarith)
      · by_cases h4 : x₀.1 < e.1.1
        · have h5 : ¬ x₀.1 < e.2.1 := fun h5 => hc ⟨fun _ => h5, fun _ => h4⟩
          rw [div_le_one_of_neg (by linarith)]; linarith
        · have h5 : x₀.1 < e.2.1 := by by_contra h5; exact hc ⟨fun h6 => absurd h6 h4, fun h6 => absurd h6 h5⟩
          rw [div_le_one (by linarith)]; linarith
    simp only [rr, cr_eq, hU, false_and, if_false, zero_add, sd, h3, h1, h2, two_eq]
  · exact rr_local_aux h h1 h2
  · have := rr_local_aux (e := (e.2, e.1)) (by rwa [seg_swap]) h2 h1
    simpa only [rr_swap x₀ e.2 e.1] using this
  · by_cases hU : Up e x₀
    · have hW : W e x₀ ≠ 0 := fun h' => h (on_of_W hU h')
      have hs : ∀ᶠ x in 𝓝 x₀, (0 < W e x ↔ 0 < W e x₀) := by
        rcases lt_or_gt_of_ne hW with h3 | h3
        · filter_upwards [(isOpen_lt (continuous_W e) continuous_const).mem_nhds h3] with x hx
          have hx : W e x < 0 := hx
          exact ⟨fun h => absurd h hx.not_gt, fun h => absurd h h3.not_gt⟩
        · filter_upwards [(isOpen_lt (continuous_const (y := (0 : ℝ))) (continuous_W e)).mem_nhds h3] with x hx
          have hx : 0 < W e x := hx
          exact ⟨fun _ => h3, fun _ => hx⟩
      filter_upwards [hs, ev_le h1, ev_le h2] with x a b c
      simp only [rr, cr_eq, sd, Up, a, b.1, c.1, ← not_le]
    · filter_upwards [ev_le h1, ev_le h2] with x b c
      have hU' : ¬ Up e x := by simpa only [Up, b.1, c.1, ← not_le] using hU
      simp only [rr, cr_eq, sd, hU, hU', false_and, b.1, c.1]

/-! ### Lists of edges -/

/-- The parity of the number of crossings. -/
noncomputable def par (K : List Ed) (x : Pt) : ZMod 2 := (K.map fun e => cr e x).sum

/-- The union of the edges. -/
def bd (K : List Ed) : Set Pt := {x | ∃ e ∈ K, x ∈ seg e}

/-- Every point is the end of an even number of edges. -/
def Cl (K : List Ed) : Prop := ∀ f : Pt → ZMod 2, (K.map fun e => f e.1 + f e.2).sum = 0

theorem par_append (K K' : List Ed) (x : Pt) : par (K ++ K') x = par K x + par K' x := by simp [par]
theorem par_cons (e : Ed) (K : List Ed) (x : Pt) : par (e :: K) x = cr e x + par K x := by simp [par]
theorem par_nil (x : Pt) : par [] x = 0 := rfl
theorem par_perm {K K' : List Ed} (h : K.Perm K') (x : Pt) : par K x = par K' x := (h.map _).sum_eq
theorem bd_perm {K K' : List Ed} (h : K.Perm K') : bd K = bd K' := by ext x; simp [bd, h.mem_iff]
theorem bd_append (K K' : List Ed) : bd (K ++ K') = bd K ∪ bd K' := by
  ext x; simp only [bd, List.mem_append, Set.mem_setOf_eq, Set.mem_union, or_and_right, exists_or]
theorem bd_cons (e : Ed) (K : List Ed) : bd (e :: K) = seg e ∪ bd K := by
  ext x; simp only [bd, List.mem_cons, Set.mem_setOf_eq, Set.mem_union, or_and_right, exists_or, exists_eq_left]
theorem bd_nil : bd [] = ∅ := by ext; simp [bd]

theorem isClosed_bd (K : List Ed) : IsClosed (bd K) := by
  induction K with
  | nil => rw [bd_nil]; exact isClosed_empty
  | cons e K ih => rw [bd_cons]; exact (isClosed_seg e).union ih

theorem sum_rr (K : List Ed) (h : Cl K) (x₀ x : Pt) : (K.map fun e => rr x₀ e x).sum = par K x := by
  have h1 := h fun a => sd x₀ a x
  have : ∀ K : List Ed, (K.map fun e => rr x₀ e x).sum = par K x + (K.map fun e => sd x₀ e.1 x + sd x₀ e.2 x).sum := by
    intro K
    induction K with
    | nil => simp [par]
    | cons e K ih => rw [List.map_cons, List.sum_cons, par_cons, ih, List.map_cons, List.sum_cons, rr]; ring
  rw [this, h1, add_zero]

theorem sum_rr_local {K : List Ed} {x₀ : Pt} (h : x₀ ∉ bd K) :
    ∀ᶠ x in 𝓝 x₀, (K.map fun e => rr x₀ e x).sum = (K.map fun e => rr x₀ e x₀).sum := by
  induction K with
  | nil => simp
  | cons e K ih =>
    rw [bd_cons, Set.mem_union, not_or] at h
    filter_upwards [rr_local h.1, ih h.2] with x h1 h2
    simp only [List.map_cons, List.sum_cons, h1, h2]

theorem par_local {K : List Ed} (hK : Cl K) {x₀ : Pt} (h : x₀ ∉ bd K) : ∀ᶠ x in 𝓝 x₀, par K x = par K x₀ := by
  filter_upwards [sum_rr_local h] with x hx
  rwa [sum_rr K hK, sum_rr K hK] at hx

/-- The parity is constant on connected sets that do not meet the polygon. -/
theorem par_const {K : List Ed} (hK : Cl K) {S : Set Pt} (hS : IsPreconnected S) (h : ∀ x ∈ S, x ∉ bd K) {x y : Pt}
    (hx : x ∈ S) (hy : y ∈ S) : par K x = par K y := by
  refine hS.constant (f := par K) (fun z hz => ?_) hx hy
  exact (continuousAt_const.congr (Filter.EventuallyEq.symm (par_local hK (h z hz)))).continuousWithinAt

theorem par_seg {K : List Ed} (hK : Cl K) {x y : Pt} (h : ∀ z ∈ seg (x, y), z ∉ bd K) : par K x = par K y :=
  par_const hK (convex_segment x y).isPreconnected h (left_mem_segment ℝ x y) (right_mem_segment ℝ x y)

theorem exists_bound (K : List Ed) : ∃ M : ℝ, ∀ e ∈ K, |e.1.2| ≤ M ∧ |e.2.2| ≤ M := by
  induction K with
  | nil => exact ⟨0, by simp⟩
  | cons e K ih =>
    obtain ⟨M, hM⟩ := ih
    refine ⟨max M (max |e.1.2| |e.2.2|), fun f hf => ?_⟩
    rcases List.mem_cons.1 hf with rfl | hf
    · exact ⟨(le_max_left _ _).trans (le_max_right _ _), (le_max_right _ _).trans (le_max_right _ _)⟩
    · exact ⟨(hM f hf).1.trans (le_max_left _ _), (hM f hf).2.trans (le_max_left _ _)⟩

theorem par_far {K : List Ed} {M : ℝ} (hM : ∀ e ∈ K, |e.1.2| ≤ M ∧ |e.2.2| ≤ M) {x : Pt} (hx : M < |x.2|) : par K x = 0 := by
  induction K with
  | nil => rfl
  | cons e K ih =>
    rw [par_cons, ih fun f hf => hM f (List.mem_cons_of_mem _ hf), add_zero, cr_eq, if_neg]
    rintro ⟨hU, -⟩
    obtain ⟨h1, h2⟩ := hM e List.mem_cons_self
    rw [abs_le] at h1 h2
    rcases lt_abs.1 hx with h | h <;> rcases hU with hU | hU <;> linarith [hU.1, hU.2, h1.1, h1.2, h2.1, h2.2]

/-- A linear function. -/
def lin (g x : Pt) : ℝ := g.1 * x.1 + g.2 * x.2

theorem lin_seg {g : Pt} {e : Ed} {x : Pt} {m : ℝ} (hx : x ∈ seg e) (h1 : m < lin g e.1) (h2 : m < lin g e.2) :
    m < lin g x := by
  obtain ⟨t, t0, t1, h3, h4⟩ := mem_seg.1 hx
  have : lin g x = (1 - t) * lin g e.1 + t * lin g e.2 := by unfold lin; rw [h3, h4]; ring
  rw [this]
  rcases t0.eq_or_lt with rfl | t0
  · simpa using h1
  · nlinarith [mul_pos t0 (sub_pos.2 h2), mul_nonneg (sub_nonneg.2 t1) (sub_pos.2 h1).le]

/-- Outside a half plane that contains the polygon the parity is 0. -/
theorem par_half {K : List Ed} (hK : Cl K) {g x : Pt} (h : ∀ e ∈ K, lin g x < lin g e.1 ∧ lin g x < lin g e.2) :
    par K x = 0 := by
  obtain ⟨M, hM⟩ := exists_bound K
  obtain ⟨δ, h1, h2⟩ : ∃ δ : ℝ, δ ≠ 0 ∧ g.2 * δ ≤ 0 := by
    by_cases h0 : g.2 = 0
    · exact ⟨1, one_ne_zero, by rw [h0, zero_mul]⟩
    · exact ⟨-g.2, neg_ne_zero.2 h0, by nlinarith [sq_nonneg g.2]⟩
  let t := (|M| + |x.2| + 1) / |δ|
  have hδ : 0 < |δ| := abs_pos.2 h1
  have ht : 0 ≤ t := by positivity
  have h3 : par K x = par K (x.1, x.2 + t * δ) := by
    refine par_seg hK ?_
    rintro z hz ⟨e, he, hze⟩
    have h4 := lin_seg hze (h e he).1 (h e he).2
    obtain ⟨s, s0, -, e1, e2⟩ := mem_seg.1 hz
    simp only at e1 e2
    have : lin g z = lin g x + s * t * (g.2 * δ) := by unfold lin; rw [e1, e2]; ring
    have := mul_nonpos_of_nonneg_of_nonpos (mul_nonneg s0 ht) h2
    linarith
  rw [h3]
  refine par_far hM ?_
  have h4 : |t * δ| = |M| + |x.2| + 1 := by rw [abs_mul, abs_of_nonneg ht, div_mul_cancel₀ _ hδ.ne']
  have h5 := abs_sub_abs_le_abs_sub (t * δ) (-x.2)
  rw [abs_neg, h4, sub_neg_eq_add, add_comm (t * δ)] at h5
  have := le_abs_self M
  simp only; linarith

/-- The parity changes at an edge. -/
theorem jump {K : List Ed} {e : Ed} (hK : Cl (e :: K)) {y : Pt} (hy : y ∈ seg e) (h1 : y ≠ e.1) (h2 : y ≠ e.2) (hy' : y ∉ bd K)
    {U : Set Pt} (hU : U ∈ 𝓝 y) : ∃ x ∈ U, x ∉ seg e ∧ x ∉ bd K ∧ par (e :: K) x = 1 := by
  obtain ⟨t, t0, t1, e1, e2⟩ := mem_seg.1 hy
  have t0 : 0 < t := lt_of_le_of_ne t0 fun h => h1 (Prod.ext (by rw [e1, ← h]; ring) (by rw [e2, ← h]; ring))
  have t1 : t < 1 := lt_of_le_of_ne t1 fun h => h2 (Prod.ext (by rw [e1, h]; ring) (by rw [e2, h]; ring))
  -- two points on the two sides
  have two : ∀ᶠ δ : ℝ in 𝓝[>] 0, ∃ d : Pt, (d = (δ, 0) ∨ d = (0, δ)) ∧ y + d ∉ seg e ∧ y - d ∉ seg e ∧
      rr y e (y + d) + rr y e (y - d) = 1 := by
    by_cases hd : e.2.2 = e.1.2
    · have hne : e.2.1 - e.1.1 ≠ 0 := fun h => h1 (Prod.ext (by rw [e1, h]; ring) (by rw [e2, hd]; ring))
      filter_upwards [self_mem_nhdsWithin] with δ hδ
      have hδ : 0 < δ := hδ
      have y2 : y.2 = e.1.2 := by rw [e2, hd]; ring
      have hoff : ∀ x : Pt, x.2 ≠ e.1.2 → x ∉ seg e := fun x hx h => by
        obtain ⟨s, -, -, -, h⟩ := mem_seg.1 h
        exact hx (by rw [h, hd]; ring)
      have hU : ∀ x, ¬ Up e x := fun x hx => by rcases hx with hx | hx <;> linarith [hx.1, hx.2]
      refine ⟨(0, δ), .inr rfl, hoff _ (by simp [y2, hδ.ne']), hoff _ (by simp [y2, hδ.ne']), ?_⟩
      have a1 : e.1.2 ≤ (y + (0, δ)).2 := by simp [y2, hδ.le]
      have a2 : ¬ e.1.2 ≤ (y - (0, δ)).2 := by simp [y2, hδ]
      simp only [rr, cr_eq, hU, false_and, if_false, zero_add, sd, hd, a1, a2, true_and, add_zero]
      rcases lt_or_gt_of_ne hne with h | h
      · have b1 : y.1 < e.1.1 := by rw [e1]; nlinarith
        have b2 : ¬ y.1 < e.2.1 := by rw [e1]; nlinarith
        simp [b1, b2]
      · have b1 : ¬ y.1 < e.1.1 := by rw [e1]; nlinarith
        have b2 : y.1 < e.2.1 := by rw [e1]; nlinarith
        simp [b1, b2]
    · have hd' : e.2.2 - e.1.2 ≠ 0 := sub_ne_zero.2 hd
      have hd2 : 0 < (e.2.2 - e.1.2) ^ 2 := by positivity
      filter_upwards [self_mem_nhdsWithin] with δ hδ
      have hδ : 0 < δ := hδ
      have hUp : ∀ x : Pt, x.2 = y.2 → Up e x := fun x hx => by
        unfold Up; rw [hx, e2]
        rcases lt_or_gt_of_ne hd' with h | h
        · right; constructor <;> nlinarith
        · left; constructor <;> nlinarith
      have w1 : W e (y + (δ, 0)) = -δ * (e.2.2 - e.1.2) ^ 2 := by unfold W; simp only [Prod.fst_add, Prod.snd_add]; rw [e1, e2]; ring
      have w2 : W e (y - (δ, 0)) = δ * (e.2.2 - e.1.2) ^ 2 := by unfold W; simp only [Prod.fst_sub, Prod.snd_sub]; rw [e1, e2]; ring
      have w1' : W e (y + (δ, 0)) < 0 := by rw [w1]; nlinarith
      have w2' : 0 < W e (y - (δ, 0)) := by rw [w2]; positivity
      have hoff : ∀ x : Pt, W e x ≠ 0 → x ∉ seg e := fun x hx h => by
        obtain ⟨s, -, -, h3, h4⟩ := mem_seg.1 h
        exact hx (by unfold W; rw [h3, h4]; ring)
      refine ⟨(δ, 0), .inl rfl, hoff _ w1'.ne, hoff _ w2'.ne', ?_⟩
      have c1 : ∀ a, sd y a (y + (δ, 0)) = sd y a y := fun a => by simp [sd]
      have c2 : ∀ a, sd y a (y - (δ, 0)) = sd y a y := fun a => by simp [sd]
      simp only [rr, c1, c2, cr_eq, hUp (y + (δ, 0)) (by simp), hUp (y - (δ, 0)) (by simp), w1'.not_gt, w2', and_false, and_self,
        if_true, if_false]
      linear_combination two_eq (sd y e.1 y) + two_eq (sd y e.2 y)
  have near : ∀ᶠ x in 𝓝 y, x ∈ U ∧ x ∉ bd K ∧ (K.map fun e => rr y e x).sum = (K.map fun e => rr y e y).sum :=
    (show ∀ᶠ x in 𝓝 y, x ∈ U from hU).and ((show ∀ᶠ x in 𝓝 y, x ∉ bd K from (isClosed_bd K).isOpen_compl.mem_nhds hy').and (sum_rr_local hy'))
  have lim : ∀ s : ℝ, ∀ d : Pt, Tendsto (fun δ : ℝ => y + δ • (s • d)) (𝓝[>] 0) (𝓝 y) := fun s d => by
    have : ContinuousAt (fun δ : ℝ => y + δ • (s • d)) 0 := by fun_prop
    have h := this.tendsto
    simp only [zero_smul, add_zero] at h
    exact h.mono_left nhdsWithin_le_nhds
  obtain ⟨δ, ⟨d, hd, n1, n2, hs⟩, a1, a2, a3, a4⟩ := (two.and (((lim 1 (1, 0)).eventually near).and (((lim (-1) (1, 0)).eventually near).and
    (((lim 1 (0, 1)).eventually near).and ((lim (-1) (0, 1)).eventually near))))).exists
  have b : (y + d ∈ U ∧ y + d ∉ bd K ∧ (K.map fun e => rr y e (y + d)).sum = (K.map fun e => rr y e y).sum) ∧
      (y - d ∈ U ∧ y - d ∉ bd K ∧ (K.map fun e => rr y e (y - d)).sum = (K.map fun e => rr y e y).sum) := by
    rcases hd with rfl | rfl
    · constructor
      · convert a1 using 3 <;> simp
      · convert a2 using 3 <;> simp [sub_eq_add_neg]
    · constructor
      · convert a3 using 3 <;> simp
      · convert a4 using 3 <;> simp [sub_eq_add_neg]
  obtain ⟨⟨b1, b2, b3⟩, b4, b5, b6⟩ := b
  have c1 := sum_rr _ hK y (y + d)
  have c2 := sum_rr _ hK y (y - d)
  rw [List.map_cons, List.sum_cons, b3] at c1
  rw [List.map_cons, List.sum_cons, b6] at c2
  have c3 : par (e :: K) (y + d) + par (e :: K) (y - d) = 1 := by
    rw [← c1, ← c2]; linear_combination hs + two_eq (K.map fun e => rr y e y).sum
  rcases (show ∀ a : ZMod 2, a = 0 ∨ a = 1 by decide) (par (e :: K) (y + d)) with h | h
  · exact ⟨y - d, b4, n2, b5, by rw [h, zero_add] at c3; exact c3⟩
  · exact ⟨y + d, b1, n1, b2, h⟩

end Thousand.Pick
