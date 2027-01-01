import Thousand.Geometry2PickTriangle
import Mathlib.Analysis.LocallyConvex.Separation

/-! # Pick's theorem

A simple polygon with more than three vertices is cut along a diagonal. All statements about the interior are derived from the
parity of the number of crossings, which is constant on connected sets that do not meet the polygon. -/

namespace Thousand.Pick

open MeasureTheory Filter Topology

/-! ### Paths -/

/-- The edges of the path through `a` and the points of the list. -/
def pe : Pt → List Pt → List Ed
  | _, [] => []
  | a, b :: l => (a, b) :: pe b l

theorem pe_cons (a b : Pt) (l : List Pt) : pe a (b :: l) = (a, b) :: pe b l := rfl
theorem pe_nil (a : Pt) : pe a [] = [] := rfl

theorem pe_append (a b : Pt) (l m : List Pt) : pe a (l ++ b :: m) = pe a (l ++ [b]) ++ pe b m := by
  induction l generalizing a with
  | nil => rfl
  | cons d l ih => simp only [List.cons_append, pe_cons, ih]

theorem pe_ends {a : Pt} {l : List Pt} {e : Ed} (h : e ∈ pe a l) : e.1 ∈ a :: l ∧ e.2 ∈ l := by
  induction l generalizing a with
  | nil => simp [pe] at h
  | cons b l ih =>
    rw [pe_cons, List.mem_cons] at h
    rcases h with rfl | h
    · simp
    · have := ih h
      exact ⟨List.mem_cons_of_mem _ this.1, List.mem_cons_of_mem _ this.2⟩

theorem pe_fst {a b : Pt} {l : List Pt} {e : Ed} (h : e ∈ pe a (l ++ [b])) : e.1 ∈ a :: l := by
  induction l generalizing a with
  | nil => simp [pe] at h; simp [h]
  | cons d l ih =>
    rw [List.cons_append, pe_cons, List.mem_cons] at h
    rcases h with rfl | h
    · simp
    · exact List.mem_cons_of_mem _ (ih h)

theorem pe_vertex {a : Pt} {l : List Pt} {v : Pt} (h : v ∈ l) : ∃ e ∈ pe a l, e.2 = v := by
  induction l generalizing a with
  | nil => simp at h
  | cons b l ih =>
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨(a, v), by simp [pe], rfl⟩
    · obtain ⟨e, he, h⟩ := ih (a := b) h
      exact ⟨e, List.mem_cons_of_mem _ he, h⟩

theorem pe_sum (f : Pt → ZMod 2) (a b : Pt) (l : List Pt) :
    ((pe a (l ++ [b])).map fun e => f e.1 + f e.2).sum = f a + f b := by
  induction l generalizing a with
  | nil => simp [pe]
  | cons d l ih =>
    rw [List.cons_append, pe_cons, List.map_cons, List.sum_cons, ih]
    linear_combination two_eq (f d)

/-- The edges of the closed polygon with the vertices `a :: l`. -/
def cyc (a : Pt) (l : List Pt) : List Ed := pe a (l ++ [a])

theorem cl_cyc (a : Pt) (l : List Pt) : Cl (cyc a l) := fun f => by rw [cyc, pe_sum, two_eq]

theorem cyc_rot (a v : Pt) (A B : List Pt) : (cyc a (A ++ v :: B)).Perm (cyc v (B ++ a :: A)) := by
  have h1 : cyc a (A ++ v :: B) = pe a (A ++ [v]) ++ pe v (B ++ [a]) := by
    rw [cyc, List.append_assoc, List.cons_append, pe_append]
  have h2 : cyc v (B ++ a :: A) = pe v (B ++ [a]) ++ pe a (A ++ [v]) := by
    rw [cyc, List.append_assoc, List.cons_append, pe_append]
  rw [h1, h2]; exact List.perm_append_comm

/-- Two edges meet at most in common ends. -/
def G (e f : Ed) : Prop := ∀ x ∈ seg e, x ∈ seg f → (x = e.1 ∨ x = e.2) ∧ (x = f.1 ∨ x = f.2)

theorem G_symm : Symmetric G := fun _ _ h x hx hx' => (h x hx' hx).symm

instance : Std.Symm G := ⟨fun _ _ h => G_symm h⟩

/-- The closed polygon with the vertices `a :: l` is simple. -/
structure Simp (a : Pt) (l : List Pt) : Prop where
  nodup : (a :: l).Nodup
  len : 2 ≤ l.length
  pw : (cyc a l).Pairwise G

theorem Simp.rot {a v : Pt} {A B : List Pt} (h : Simp a (A ++ v :: B)) : Simp v (B ++ a :: A) where
  nodup := by
    have : (v :: (B ++ a :: A)).Perm (a :: (A ++ v :: B)) :=
      (List.perm_append_comm (l₁ := v :: B) (l₂ := a :: A))
    exact this.nodup_iff.2 h.nodup
  len := by have := h.len; simp at this ⊢; omega
  pw := ((cyc_rot a v A B).pairwise_iff (fun h => G_symm h)).1 h.pw

theorem left_mem (e : Ed) : e.1 ∈ seg e := left_mem_segment ℝ _ _
theorem right_mem (e : Ed) : e.2 ∈ seg e := right_mem_segment ℝ _ _

/-- A vertex lies only on its own edges. -/
theorem Simp.vertex {a : Pt} {l : List Pt} (h : Simp a l) {v : Pt} (hv : v ∈ a :: l) {e : Ed} (he : e ∈ cyc a l)
    (hve : v ∈ seg e) : v = e.1 ∨ v = e.2 := by
  obtain ⟨f, hf, hf'⟩ := pe_vertex (a := a) (l := l ++ [a]) (v := v) (by
    rcases List.mem_cons.1 hv with rfl | hv
    · simp
    · simp [hv])
  by_cases hfe : f = e
  · subst hfe; exact .inr hf'.symm
  · exact (h.pw.forall hf he hfe v (hf' ▸ right_mem f) hve).2

theorem Simp.meet {a : Pt} {l : List Pt} (h : Simp a l) {e f : Ed} (he : e ∈ cyc a l) (hf : f ∈ cyc a l) (hne : e ≠ f) : G e f :=
  h.pw.forall he hf hne

/-! ### The parity along a path -/

theorem seg_sub {e : Ed} {x y : Pt} (hx : x ∈ seg e) (hy : y ∈ seg e) : seg (x, y) ⊆ seg e :=
  (convex_segment e.1 e.2).segment_subset hx hy

theorem half {K : List Ed} (hK : Cl K) {p q x : Pt} (hx : x ∈ seg (p, q)) (hxp : x ≠ p)
    (h : ∀ y ∈ seg (p, q), y ≠ p → y ∉ bd K) : par K x = par K q := by
  refine par_seg hK fun y hy => h y (seg_sub hx (right_mem (p, q)) hy) ?_
  rintro rfl
  obtain ⟨t, t0, t1, h1, h2⟩ := mem_seg.1 hx
  obtain ⟨s, s0, s1, h3, h4⟩ := mem_seg.1 hy
  simp only at h1 h2 h3 h4
  have e1 : (t + s * (1 - t)) * (q.1 - y.1) = 0 := by linear_combination -h3 + (s - 1) * h1
  have e2 : (t + s * (1 - t)) * (q.2 - y.2) = 0 := by linear_combination -h4 + (s - 1) * h2
  rcases mul_eq_zero.1 e1 with h5 | h5
  · have : t = 0 := by nlinarith [mul_nonneg s0 (sub_nonneg.2 t1)]
    exact hxp (Prod.ext (by rw [h1, this]; ring) (by rw [h2, this]; ring))
  · rcases mul_eq_zero.1 e2 with h6 | h6
    · have : t = 0 := by nlinarith [mul_nonneg s0 (sub_nonneg.2 t1)]
      exact hxp (Prod.ext (by rw [h1, this]; ring) (by rw [h2, this]; ring))
    · exact hxp (Prod.ext (by rw [h1, h5]; ring) (by rw [h2, h6]; ring))

theorem path_z {K : List Ed} (hK : Cl K) {z : Pt} (A : List Pt) (u : Pt) (hz : z ∉ u :: A)
    (hv : ∀ e ∈ pe u (A ++ [z]), z ∈ seg e → z = e.1 ∨ z = e.2)
    (h : ∀ x ∈ bd (pe u (A ++ [z])), x ≠ z → x ∉ bd K) : ∀ x ∈ bd (pe u (A ++ [z])), x ≠ z → par K x = par K u := by
  induction A generalizing u with
  | nil =>
    intro x hx hxz
    have e : pe u ([] ++ [z]) = [(u, z)] := rfl
    rw [e, bd_cons, bd_nil, Set.union_empty] at hx h
    exact half hK (p := z) (q := u) (by rwa [seg_swap]) hxz fun y hy => h y (by rwa [seg_swap])
  | cons b A ih =>
    intro x hx hxz
    rw [List.cons_append, pe_cons, bd_cons] at hx h
    rw [List.cons_append, pe_cons] at hv
    have hz' : z ∉ b :: A := fun h' => hz (List.mem_cons_of_mem _ h')
    have hub : ∀ y ∈ seg (u, b), par K y = par K u := by
      refine fun y hy => par_seg hK fun w hw => ?_
      have hw := seg_sub hy (left_mem (u, b)) hw
      refine h w (.inl hw) ?_
      rintro rfl
      rcases hv _ List.mem_cons_self hw with h1 | h1
      · exact hz (by rw [h1]; exact List.mem_cons_self)
      · exact hz' (by rw [h1]; exact List.mem_cons_self)
    rcases hx with hx | hx
    · exact hub x hx
    · rw [ih b hz' (fun e he => hv e (List.mem_cons_of_mem _ he)) (fun x hx => h x (.inr hx)) x hx hxz]
      exact hub b (right_mem (u, b))

theorem open_path {K : List Ed} (hK : Cl K) {v z u : Pt} (A : List Pt) (hz : z ∉ u :: A) (hvv : v ∉ u :: A) (hvz : v ≠ z)
    (hv : ∀ e ∈ pe v (u :: A ++ [z]), z ∈ seg e → z = e.1 ∨ z = e.2)
    (hv' : ∀ e ∈ pe v (u :: A ++ [z]), v ∈ seg e → v = e.1 ∨ v = e.2)
    (h : ∀ x ∈ bd (pe v (u :: A ++ [z])), x ≠ v → x ≠ z → x ∉ bd K) :
    ∀ x ∈ bd (pe v (u :: A ++ [z])), x ≠ v → x ≠ z → par K x = par K u := by
  intro x hx hxv hxz
  rw [List.cons_append, pe_cons] at hv hv' hx h
  rw [bd_cons] at hx h
  have hzu : z ≠ u := fun h' => hz (by rw [h']; exact List.mem_cons_self)
  rcases hx with hx | hx
  · refine half hK hx hxv fun y hy hyv => h y (.inl hy) hyv ?_
    rintro rfl
    rcases hv _ List.mem_cons_self hy with h1 | h1
    · exact hyv h1
    · exact hzu h1
  · refine path_z hK A u hz (fun e he => hv e (List.mem_cons_of_mem _ he)) (fun y hy hyz => h y (.inr hy) ?_ hyz) x hx hxz
    rintro rfl
    obtain ⟨e, he, hy⟩ := hy
    rcases hv' e (List.mem_cons_of_mem _ he) hy with h1 | h1
    · exact hvv (h1 ▸ pe_fst he)
    · have := (pe_ends he).2
      rw [← h1, List.mem_append, List.mem_singleton] at this
      rcases this with h2 | h2
      · exact hvv (List.mem_cons_of_mem _ h2)
      · exact hvz h2

/-! ### The two parts are disjoint -/

theorem exists_low (g : Pt) (K : List Ed) : ∃ m : ℝ, ∀ e ∈ K, m < lin g e.1 ∧ m < lin g e.2 := by
  induction K with
  | nil => exact ⟨0, by simp⟩
  | cons e K ih =>
    obtain ⟨m, hm⟩ := ih
    refine ⟨min m (min (lin g e.1) (lin g e.2) - 1), fun f hf => ?_⟩
    rcases List.mem_cons.1 hf with rfl | hf
    · have h1 := min_le_right m (min (lin g f.1) (lin g f.2) - 1)
      have h2 := min_le_left (lin g f.1) (lin g f.2)
      have h3 := min_le_right (lin g f.1) (lin g f.2)
      constructor <;> linarith
    · exact ⟨(min_le_left _ _).trans_lt (hm f hf).1, (min_le_left _ _).trans_lt (hm f hf).2⟩

theorem exists_dir {e : Ed} {x : Pt} (hx : x ∉ seg e) :
    ∃ g : Pt, 0 < g.1 ^ 2 + g.2 ^ 2 ∧ ∀ t : ℝ, 0 ≤ t → (x.1 - t * g.1, x.2 - t * g.2) ∉ seg e := by
  obtain ⟨f, u, h1, h2⟩ := geometric_hahn_banach_point_closed (convex_segment e.1 e.2) (isClosed_seg e) hx
  have hf : ∀ y : Pt, f y = y.1 * f (1, 0) + y.2 * f (0, 1) := fun y => by
    have : y = y.1 • ((1, 0) : Pt) + y.2 • ((0, 1) : Pt) := by ext <;> simp
    conv_lhs => rw [this]
    rw [map_add, map_smul, map_smul]; rfl
  refine ⟨(f (1, 0), f (0, 1)), ?_, fun t ht hmem => ?_⟩
  · by_contra h0
    have a1 : f (1, 0) = 0 := by nlinarith [sq_nonneg (f (1, 0)), sq_nonneg (f (0, 1))]
    have a2 : f (0, 1) = 0 := by nlinarith [sq_nonneg (f (1, 0)), sq_nonneg (f (0, 1))]
    have h3 := h2 _ (left_mem e)
    rw [hf] at h1 h3
    rw [a1, a2] at h1 h3; linarith
  · have h3 := h2 _ hmem
    rw [hf] at h1 h3
    simp only at h3
    nlinarith [mul_nonneg ht (sq_nonneg (f (1, 0))), mul_nonneg ht (sq_nonneg (f (0, 1)))]

theorem disj {K₁ K₂ C₁ C₂ : List Ed} {e : Ed} (k1 : Cl K₁) (k2 : Cl K₂) (b1 : bd K₁ = bd C₁ ∪ seg e) (b2 : bd K₂ = bd C₂ ∪ seg e)
    (h12 : ∀ x ∈ bd C₁, x ∈ bd C₂ → x ∈ seg e) (p1 : ∀ x ∈ bd C₁, x ∉ seg e → par K₂ x = 0)
    (p2 : ∀ x ∈ bd C₂, x ∉ seg e → par K₁ x = 0) {x : Pt} (x1 : x ∈ inn K₁) (x2 : x ∈ inn K₂) : False := by
  obtain ⟨n1, o1⟩ := x1
  obtain ⟨n2, o2⟩ := x2
  rw [b1, Set.mem_union, not_or] at n1
  rw [b2, Set.mem_union, not_or] at n2
  obtain ⟨g, hg, hray⟩ := exists_dir n1.2
  let r : ℝ → Pt := fun t => (x.1 - t * g.1, x.2 - t * g.2)
  have hr0 : r 0 = x := by simp [r]
  have hrc : Continuous r := by fun_prop
  have hseg : ∀ t : ℝ, 0 ≤ t → ∀ y ∈ seg (x, r t), ∃ s, 0 ≤ s ∧ s ≤ t ∧ y = r s := by
    intro t ht y hy
    obtain ⟨s, s0, s1, h1, h2⟩ := mem_seg.1 hy
    refine ⟨s * t, mul_nonneg s0 ht, by nlinarith, Prod.ext ?_ ?_⟩
    · rw [h1]; simp only [r]; ring
    · rw [h2]; simp only [r]; ring
  let H : Set ℝ := Set.Ici 0 ∩ r ⁻¹' (bd C₁ ∪ bd C₂)
  have hHc : IsClosed H := isClosed_Ici.inter (((isClosed_bd C₁).union (isClosed_bd C₂)).preimage hrc)
  rcases H.eq_empty_or_nonempty with hH | hH
  · obtain ⟨m, hm⟩ := exists_low g K₁
    let t := (|lin g x| + |m|) / (g.1 ^ 2 + g.2 ^ 2)
    have ht : 0 ≤ t := by positivity
    have h1 : par K₁ x = par K₁ (r t) := by
      refine par_seg k1 fun y hy hy' => ?_
      obtain ⟨s, s0, -, rfl⟩ := hseg t ht y hy
      rw [b1] at hy'
      rcases hy' with hy' | hy'
      · have : s ∈ H := ⟨s0, .inl hy'⟩
        rw [hH] at this; exact this
      · exact hray s s0 hy'
    have h2 : lin g (r t) = lin g x - (|lin g x| + |m|) := by
      have : lin g (r t) = lin g x - t * (g.1 ^ 2 + g.2 ^ 2) := by simp only [lin, r]; ring
      rw [this, div_mul_cancel₀ _ hg.ne']
    have h3 : par K₁ (r t) = 0 := par_half k1 (g := g) fun f hf => by
      have := hm f hf
      have := le_abs_self (lin g x)
      have := neg_abs_le m
      rw [h2]; constructor <;> linarith
    rw [o1, h3] at h1; exact absurd h1 (by decide)
  · have hbdd : BddBelow H := ⟨0, fun t ht => ht.1⟩
    obtain ⟨t0, ht0⟩ := hHc.csInf_mem hH hbdd
    set t := sInf H
    have t0 : 0 ≤ t := t0
    have hmin : ∀ s ∈ H, s ≤ t → s = t := fun s hs h => le_antisymm h (csInf_le hbdd hs)
    have hy : r t ∉ seg e := hray t t0
    rcases ht0 with h1 | h1
    · have h2 : par K₂ x = par K₂ (r t) := by
        refine par_seg k2 fun y hy' hy2 => ?_
        obtain ⟨s, s0, s1, rfl⟩ := hseg t t0 y hy'
        rw [b2] at hy2
        rcases hy2 with hy2 | hy2
        · have h3 := hmin s ⟨s0, .inr hy2⟩ s1
          rw [h3] at hy2
          exact hy (h12 _ h1 hy2)
        · exact hray s s0 hy2
      rw [o2, p1 _ h1 hy] at h2; exact absurd h2 (by decide)
    · have h2 : par K₁ x = par K₁ (r t) := by
        refine par_seg k1 fun y hy' hy2 => ?_
        obtain ⟨s, s0, s1, rfl⟩ := hseg t t0 y hy'
        rw [b1] at hy2
        rcases hy2 with hy2 | hy2
        · have h3 := hmin s ⟨s0, .inl hy2⟩ s1
          rw [h3] at hy2
          exact hy (h12 _ hy2 h1)
        · exact hray s s0 hy2
      rw [o1, p2 _ h1 hy] at h2; exact absurd h2 (by decide)

/-! ### Cutting along a diagonal -/

theorem isOpen_inn {K : List Ed} (hK : Cl K) : IsOpen (inn K) := by
  rw [isOpen_iff_mem_nhds]
  rintro x ⟨h1, h2⟩
  filter_upwards [(isClosed_bd K).isOpen_compl.mem_nhds h1, par_local hK h1] with y h3 h4
  exact ⟨h3, h4.trans h2⟩

theorem volume_seg (e : Ed) : volume (seg e) = 0 := by
  have : (volume : Measure (ℝ × ℝ)).IsAddHaarMeasure := by rw [Measure.volume_eq_prod]; infer_instance
  have h : seg e ⊆ (fun x => e.1 + x) '' (lm (e.2 - e.1) 0 '' Set.univ) := by
    intro x hx
    obtain ⟨t, -, -, h1, h2⟩ := mem_seg.1 hx
    refine ⟨_, ⟨(t, 0), trivial, rfl⟩, ?_⟩
    rw [lm_apply]
    exact Prod.ext (by simp [h1, mul_comm]) (by simp [h2, mul_comm])
  refine measure_mono_null h ?_
  rw [Set.image_add_left, measure_preimage_add, Measure.addHaar_image_linearMap, lm_det]
  simp

theorem vertex_bd {a : Pt} {l : List Pt} {v : Pt} (hv : v ∈ a :: l) : v ∈ bd (cyc a l) := by
  obtain ⟨f, hf, hf'⟩ := pe_vertex (a := a) (l := l ++ [a]) (v := v) (by
    rcases List.mem_cons.1 hv with rfl | hv
    · simp
    · simp [hv])
  exact ⟨f, hf, hf' ▸ right_mem f⟩

theorem latt_union (S T : Set Pt) : latt (S ∪ T) = latt S ∪ latt T := rfl

theorem cut {v z : ℤ × ℤ} {A B : List Pt} (hS : Simp (c v) (A ++ c z :: B)) (hA : A ≠ []) (hB : B ≠ [])
    (hch : ∀ x ∈ seg (c v, c z), x ∈ bd (cyc (c v) (A ++ c z :: B)) → x = c v ∨ x = c z)
    (p1 : ∀ x ∈ bd (pe (c v) (A ++ [c z])), x ≠ c v → x ≠ c z → par (cyc (c z) (B ++ [c v])) x = 0)
    (p2 : ∀ x ∈ bd (pe (c z) (B ++ [c v])), x ≠ c v → x ≠ c z → par (cyc (c v) (A ++ [c z])) x = 0)
    (ih1 : Simp (c v) (A ++ [c z]) → IsPick (inn (cyc (c v) (A ++ [c z]))) (bd (cyc (c v) (A ++ [c z]))))
    (ih2 : Simp (c z) (B ++ [c v]) → IsPick (inn (cyc (c z) (B ++ [c v]))) (bd (cyc (c z) (B ++ [c v])))) :
    IsPick (inn (cyc (c v) (A ++ c z :: B))) (bd (cyc (c v) (A ++ c z :: B))) := by
  set K := cyc (c v) (A ++ c z :: B) with hK
  set K₁ := cyc (c v) (A ++ [c z]) with hK1
  set K₂ := cyc (c z) (B ++ [c v]) with hK2
  set C₁ := pe (c v) (A ++ [c z]) with hC1
  set C₂ := pe (c z) (B ++ [c v]) with hC2
  have k0 : K = C₁ ++ C₂ := by rw [hK, cyc, List.append_assoc, List.cons_append, pe_append]
  have k1 : K₁ = C₁ ++ [(c z, c v)] := by rw [hK1, cyc, List.append_assoc, List.singleton_append, pe_append]; rfl
  have k2 : K₂ = C₂ ++ [(c v, c z)] := by rw [hK2, cyc, List.append_assoc, List.singleton_append, pe_append]; rfl
  have c0 : Cl K := cl_cyc _ _
  have c1 : Cl K₁ := cl_cyc _ _
  have c2 : Cl K₂ := cl_cyc _ _
  have b0 : bd K = bd C₁ ∪ bd C₂ := by rw [k0, bd_append]
  have b1 : bd K₁ = bd C₁ ∪ seg (c v, c z) := by rw [k1, bd_append, bd_cons, bd_nil, Set.union_empty, seg_swap]
  have b2 : bd K₂ = bd C₂ ∪ seg (c v, c z) := by rw [k2, bd_append, bd_cons, bd_nil, Set.union_empty]
  have hpar : ∀ x, par K x = par K₁ x + par K₂ x := fun x => by
    rw [k0, k1, k2, par_append, par_append, par_append, par_cons, par_cons, par_nil, cr_swap (c z)]
    linear_combination -two_eq (cr (c v, c z) x)
  have nd := hS.nodup
  have hvz : c v ≠ c z := fun h => by
    rw [List.nodup_cons] at nd; exact nd.1 (by rw [h]; simp)
  have vK : c v ∈ bd K := vertex_bd (by simp)
  have zK : c z ∈ bd K := vertex_bd (by simp)
  have m1 : ∀ e ∈ C₁, e ∈ K := fun e he => by rw [k0]; exact List.mem_append_left _ he
  have m2 : ∀ e ∈ C₂, e ∈ K := fun e he => by rw [k0]; exact List.mem_append_right _ he
  have pw := hS.pw
  rw [← hK, k0, List.pairwise_append] at pw
  have h12 : ∀ x ∈ bd C₁, x ∈ bd C₂ → x = c v ∨ x = c z := by
    rintro x ⟨e, he, hx⟩ ⟨f, hf, hx'⟩
    obtain ⟨h1, h2⟩ := pw.2.2 e he f hf x hx hx'
    have a1 : x ∈ c v :: (A ++ [c z]) := by
      rcases h1 with rfl | rfl
      · exact (pe_ends he).1
      · exact List.mem_cons_of_mem _ (pe_ends he).2
    have a2 : x ∈ c z :: (B ++ [c v]) := by
      rcases h2 with rfl | rfl
      · exact (pe_ends hf).1
      · exact List.mem_cons_of_mem _ (pe_ends hf).2
    simp only [List.mem_cons, List.mem_append, List.not_mem_nil, or_false] at a1 a2
    by_contra hc
    rw [not_or] at hc
    have a1 : x ∈ A := by tauto
    have a2 : x ∈ B := by tauto
    have := (List.nodup_append.1 (List.nodup_cons.1 nd).2).2.2 x a1 x (List.mem_cons_of_mem _ a2)
    exact this rfl
  have ve : ∀ x, x = c v ∨ x = c z → ∀ e ∈ K, x ∈ seg e → x = e.1 ∨ x = e.2 := fun x hx e he hxe =>
    hS.vertex (by rcases hx with rfl | rfl <;> simp) he hxe
  have hG : ∀ e ∈ K, G e (c v, c z) := fun e he x hx hx' => by
    have h1 := hch x hx' ⟨e, he, hx⟩
    exact ⟨ve x h1 e he hx, h1⟩
  have hG' : ∀ e ∈ K, G e (c z, c v) := fun e he x hx hx' => by
    have := hG e he x hx (by rwa [seg_swap]); exact ⟨this.1, this.2.symm⟩
  have s1 : Simp (c v) (A ++ [c z]) := by
    refine ⟨nd.sublist ?_, ?_, ?_⟩
    · exact List.Sublist.cons_cons _ ((List.Sublist.refl A).append (List.singleton_sublist.2 List.mem_cons_self))
    · have := List.length_pos_iff.2 hA; simp; omega
    · rw [← hK1, k1, List.pairwise_append]
      exact ⟨pw.1, List.pairwise_singleton _ _, fun e he f hf => by
        rw [List.mem_singleton] at hf; subst hf; exact hG' e (m1 e he)⟩
  have s2 : Simp (c z) (B ++ [c v]) := by
    refine ⟨?_, ?_, ?_⟩
    · have : (c z :: (B ++ [c v])).Sublist (c z :: (B ++ c v :: A)) :=
        List.Sublist.cons_cons _ ((List.Sublist.refl B).append (List.singleton_sublist.2 List.mem_cons_self))
      exact hS.rot.nodup.sublist this
    · have := List.length_pos_iff.2 hB; simp; omega
    · rw [← hK2, k2, List.pairwise_append]
      exact ⟨pw.2.1, List.pairwise_singleton _ _, fun e he f hf => by
        rw [List.mem_singleton] at hf; subst hf; exact hG e (m2 e he)⟩
  have vD : c v ∈ seg (c v, c z) := left_mem _
  have zD : c z ∈ seg (c v, c z) := right_mem _
  have off : ∀ x, x ∉ seg (c v, c z) → x ≠ c v ∧ x ≠ c z := fun x hx => ⟨fun h => hx (h ▸ vD), fun h => hx (h ▸ zD)⟩
  have hdisj : ∀ x, x ∈ inn K₁ → x ∈ inn K₂ → False := fun x => disj c1 c2 b1 b2
    (fun x h h' => by rcases h12 x h h' with rfl | rfl; exacts [vD, zD])
    (fun x h h' => p1 x h (off x h').1 (off x h').2) (fun x h h' => p2 x h (off x h').1 (off x h').2)
  have zo : ∀ a : ZMod 2, a = 0 ∨ a = 1 := by decide
  have sub1 : inn K₁ ⊆ inn K := by
    rintro x ⟨h1, h2⟩
    rw [b1, Set.mem_union, not_or] at h1
    have h3 : x ∉ bd C₂ := fun h3 => by
      have := p2 x h3 (off x h1.2).1 (off x h1.2).2
      rw [this] at h2; exact absurd h2 (by decide)
    have h4 : x ∉ bd K₂ := by rw [b2]; exact fun h => h.elim h3 h1.2
    refine ⟨by rw [b0]; exact fun h => h.elim h1.1 h3, ?_⟩
    rcases zo (par K₂ x) with h5 | h5
    · rw [hpar, h2, h5, add_zero]
    · exact (hdisj x ⟨by rw [b1]; exact fun h => h.elim h1.1 h1.2, h2⟩ ⟨h4, h5⟩).elim
  have sub2 : inn K₂ ⊆ inn K := by
    rintro x ⟨h1, h2⟩
    rw [b2, Set.mem_union, not_or] at h1
    have h3 : x ∉ bd C₁ := fun h3 => by
      have := p1 x h3 (off x h1.2).1 (off x h1.2).2
      rw [this] at h2; exact absurd h2 (by decide)
    have h4 : x ∉ bd K₁ := by rw [b1]; exact fun h => h.elim h3 h1.2
    refine ⟨by rw [b0]; exact fun h => h.elim h3 h1.1, ?_⟩
    rcases zo (par K₁ x) with h5 | h5
    · rw [hpar, h2, h5, zero_add]
    · exact (hdisj x ⟨h4, h5⟩ ⟨by rw [b2]; exact fun h => h.elim h1.1 h1.2, h2⟩).elim
  have sub3 : seg (c v, c z) \ {c v, c z} ⊆ inn K := by
    rintro x ⟨hx, hx'⟩
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff, not_or] at hx'
    have h1 : x ∉ bd K := fun h => (hch x hx h).elim hx'.1 hx'.2
    have h2 : Cl ((c z, c v) :: C₁) := fun f => by
      have := c1 f
      rw [k1, List.map_append, List.sum_append] at this
      simp only [List.map_cons, List.sum_cons, List.map_nil, List.sum_nil] at this ⊢
      linear_combination this
    have hx1 : x ∉ bd C₁ := fun h => h1 (by rw [b0]; exact .inl h)
    obtain ⟨y, hy, y1, y2, y3⟩ := jump h2 (y := x) (by rwa [seg_swap]) hx'.2 hx'.1 hx1 (par_local c0 h1)
    have hy : par K y = par K x := hy
    refine ⟨h1, ?_⟩
    rw [← hy]
    refine (sub1 ⟨?_, ?_⟩).2
    · rw [b1, seg_swap]; exact fun h => h.elim y2 y1
    · rw [← y3, k1]; exact par_perm List.perm_append_comm y
  have hI : inn K = inn K₁ ∪ inn K₂ ∪ seg (c v, c z) \ {c v, c z} := by
    refine Set.Subset.antisymm ?_ (Set.union_subset (Set.union_subset sub1 sub2) sub3)
    rintro x ⟨h1, h2⟩
    by_cases hx : x ∈ seg (c v, c z)
    · refine .inr ⟨hx, ?_⟩
      rintro (rfl | rfl)
      exacts [h1 vK, h1 zK]
    · rw [b0, Set.mem_union, not_or] at h1
      have n1 : x ∉ bd K₁ := by rw [b1]; exact fun h => h.elim h1.1 hx
      have n2 : x ∉ bd K₂ := by rw [b2]; exact fun h => h.elim h1.2 hx
      rcases zo (par K₁ x) with h5 | h5
      · rw [hpar, h5, zero_add] at h2; exact .inl (.inr ⟨n2, h2⟩)
      · exact .inl (.inl ⟨n1, h5⟩)
  obtain ⟨f1, g1, v1, e1⟩ := ih1 s1
  obtain ⟨f2, g2, v2, e2⟩ := ih2 s2
  -- area
  have hvol : volume (inn K) = volume (inn K₁) + volume (inn K₂) := by
    have h0 : volume (seg (c v, c z) \ {c v, c z}) = 0 := measure_mono_null Set.sdiff_subset (volume_seg _)
    rw [hI, measure_congr (union_ae_eq_left_of_ae_eq_empty (ae_eq_empty.2 h0)), measure_union (Set.disjoint_left.2 fun x h h' => hdisj x h h') (isOpen_inn c2).measurableSet]
  -- lattice points
  set D := latt (seg (c v, c z)) with hD
  have lp : latt {c v, c z} = {v, z} := by
    ext w; simp only [latt, Set.mem_setOf_eq, Set.mem_insert_iff, Set.mem_singleton_iff, c_inj.eq_iff]
  rw [b1, latt_union] at g1 e1
  rw [b2, latt_union] at g2 e2
  have fC1 := g1.subset Set.subset_union_left
  have fC2 := g2.subset Set.subset_union_left
  have fD := g1.subset Set.subset_union_right
  have hvz' : v ≠ z := fun h => hvz (by rw [h])
  have vD' : v ∈ D := vD
  have zD' : z ∈ D := zD
  have mem1 : c v ∈ bd C₁ ∧ c z ∈ bd C₁ := by
    constructor
    · obtain ⟨a, A', rfl⟩ := List.exists_cons_of_ne_nil hA
      exact ⟨_, by rw [hC1, List.cons_append, pe_cons]; exact List.mem_cons_self, left_mem _⟩
    · obtain ⟨f, hf, hf'⟩ := pe_vertex (a := c v) (l := A ++ [c z]) (v := c z) (by simp)
      exact ⟨f, hf, hf' ▸ right_mem f⟩
  have mem2 : c v ∈ bd C₂ ∧ c z ∈ bd C₂ := by
    constructor
    · obtain ⟨f, hf, hf'⟩ := pe_vertex (a := c z) (l := B ++ [c v]) (v := c v) (by simp)
      exact ⟨f, hf, hf' ▸ right_mem f⟩
    · obtain ⟨a, A', rfl⟩ := List.exists_cons_of_ne_nil hB
      exact ⟨_, by rw [hC2, List.cons_append, pe_cons]; exact List.mem_cons_self, left_mem _⟩
  have i1 : latt (bd C₁) ∩ D = {v, z} := by
    rw [← lp]; ext w
    constructor
    · rintro ⟨h, h'⟩; exact hch _ h' (by rw [b0]; exact .inl h)
    · intro h
      have h : c w = c v ∨ c w = c z := h
      change c w ∈ bd C₁ ∧ c w ∈ seg (c v, c z)
      rcases h with h | h <;> rw [h]
      exacts [⟨mem1.1, vD⟩, ⟨mem1.2, zD⟩]
  have i2 : latt (bd C₂) ∩ D = {v, z} := by
    rw [← lp]; ext w
    constructor
    · rintro ⟨h, h'⟩; exact hch _ h' (by rw [b0]; exact .inr h)
    · intro h
      have h : c w = c v ∨ c w = c z := h
      change c w ∈ bd C₂ ∧ c w ∈ seg (c v, c z)
      rcases h with h | h <;> rw [h]
      exacts [⟨mem2.1, vD⟩, ⟨mem2.2, zD⟩]
  have i0 : latt (bd C₁) ∩ latt (bd C₂) = {v, z} := by
    rw [← lp]; ext w
    constructor
    · rintro ⟨h, h'⟩; exact h12 _ h h'
    · intro h
      have h : c w = c v ∨ c w = c z := h
      change c w ∈ bd C₁ ∧ c w ∈ bd C₂
      rcases h with h | h <;> rw [h]
      exacts [⟨mem1.1, mem2.1⟩, ⟨mem1.2, mem2.2⟩]
  have n1 := Set.ncard_union_add_ncard_inter _ _ fC1 fD
  have n2 := Set.ncard_union_add_ncard_inter _ _ fC2 fD
  have n0 := Set.ncard_union_add_ncard_inter _ _ fC1 fC2
  rw [i1, Set.ncard_pair hvz'] at n1
  rw [i2, Set.ncard_pair hvz'] at n2
  rw [i0, Set.ncard_pair hvz'] at n0
  have nD : (D \ {v, z}).ncard + 2 = D.ncard := by
    rw [← Set.ncard_pair hvz']
    exact Set.ncard_sdiff_add_ncard_of_subset (Set.insert_subset vD' (Set.singleton_subset_iff.2 zD')) fD
  have lI : latt (inn K) = latt (inn K₁) ∪ latt (inn K₂) ∪ D \ {v, z} := by
    rw [hI, latt_union, latt_union, ← lp]; rfl
  have nI : (latt (inn K)).ncard = (latt (inn K₁)).ncard + (latt (inn K₂)).ncard + (D \ {v, z}).ncard := by
    rw [lI, Set.ncard_union_eq _ (f1.union f2) fD.sdiff, Set.ncard_union_eq _ f1 f2]
    · exact Set.disjoint_left.2 fun w h h' => hdisj _ h h'
    · refine Set.disjoint_left.2 fun w h h' => ?_
      have h' : c w ∈ seg (c v, c z) := h'.1
      rcases h with h | h
      · exact h.1 (by rw [b1]; exact .inr h')
      · exact h.1 (by rw [b2]; exact .inr h')
  refine ⟨by rw [lI]; exact (f1.union f2).union fD.sdiff, by rw [b0]; exact fC1.union fC2, ?_, ?_⟩
  · rw [hvol]; exact ENNReal.add_ne_top.2 ⟨v1, v2⟩
  · rw [hvol, ENNReal.toReal_add v1 v2, e1, e2, nI, b0, latt_union]
    have n1' : ((latt (bd C₁) ∪ D).ncard : ℝ) + 2 = (latt (bd C₁)).ncard + D.ncard := by exact_mod_cast n1
    have n2' : ((latt (bd C₂) ∪ D).ncard : ℝ) + 2 = (latt (bd C₂)).ncard + D.ncard := by exact_mod_cast n2
    have n0' : ((latt (bd C₁) ∪ latt (bd C₂)).ncard : ℝ) + 2 = (latt (bd C₁)).ncard + (latt (bd C₂)).ncard := by exact_mod_cast n0
    have nD' : ((D \ {v, z}).ncard : ℝ) + 2 = D.ncard := by exact_mod_cast nD
    push_cast; linarith

/-! ### Finding a diagonal -/

/-- Affine coordinates with the origin `v`: `x = v + al x • (u - v) + be x • (w - v)`. -/
noncomputable def al (v u w x : Pt) : ℝ := o v x w / o v u w
noncomputable def be (v u w x : Pt) : ℝ := o v u x / o v u w

section
variable {v u w : Pt}

theorem al_line {x y q : Pt} {t : ℝ} (h1 : q.1 = x.1 + t * (y.1 - x.1)) (h2 : q.2 = x.2 + t * (y.2 - x.2)) :
    al v u w q = (1 - t) * al v u w x + t * al v u w y ∧ be v u w q = (1 - t) * be v u w x + t * be v u w y := by
  unfold al be; constructor <;> rw [← mul_div_assoc, ← mul_div_assoc, ← add_div] <;> congr 1 <;> unfold o <;> rw [h1, h2] <;> ring

theorem al_of (hD : o v u w ≠ 0) {q : Pt} {a b : ℝ} (h1 : q.1 = v.1 + a * (u.1 - v.1) + b * (w.1 - v.1))
    (h2 : q.2 = v.2 + a * (u.2 - v.2) + b * (w.2 - v.2)) : al v u w q = a ∧ be v u w q = b := by
  unfold al be; constructor <;> rw [div_eq_iff hD] <;> unfold o <;> rw [h1, h2] <;> ring

theorem coord (hD : o v u w ≠ 0) (q : Pt) : q.1 = v.1 + al v u w q * (u.1 - v.1) + be v u w q * (w.1 - v.1) ∧
    q.2 = v.2 + al v u w q * (u.2 - v.2) + be v u w q * (w.2 - v.2) := by
  unfold al be; constructor <;> field_simp <;> unfold o <;> ring

theorem coord_v (hD : o v u w ≠ 0) : al v u w v = 0 ∧ be v u w v = 0 := al_of hD (by ring) (by ring)
theorem coord_u (hD : o v u w ≠ 0) : al v u w u = 1 ∧ be v u w u = 0 := al_of hD (by ring) (by ring)
theorem coord_w (hD : o v u w ≠ 0) : al v u w w = 0 ∧ be v u w w = 1 := al_of hD (by ring) (by ring)

theorem coord_ext (hD : o v u w ≠ 0) {p q : Pt} (h1 : al v u w p = al v u w q) (h2 : be v u w p = be v u w q) : p = q := by
  obtain ⟨a1, a2⟩ := coord hD p
  obtain ⟨b1, b2⟩ := coord hD q
  rw [h1, h2] at a1 a2
  exact Prod.ext (a1.trans b1.symm) (a2.trans b2.symm)

theorem coord_swap (hD : o v u w ≠ 0) (q : Pt) : al v w u q = be v u w q ∧ be v w u q = al v u w q := by
  obtain ⟨h1, h2⟩ := coord hD q
  exact al_of (by rw [o_swap]; exact neg_ne_zero.2 hD) (by rw [h1]; ring) (by rw [h2]; ring)

theorem mem_vu (hD : o v u w ≠ 0) {q : Pt} (h1 : 0 ≤ al v u w q) (h2 : al v u w q ≤ 1) (h3 : be v u w q = 0) : q ∈ seg (v, u) := by
  obtain ⟨a1, a2⟩ := coord hD q
  exact mem_seg.2 ⟨_, h1, h2, by rw [h3] at a1; simpa using a1, by rw [h3] at a2; simpa using a2⟩

theorem mem_wv (hD : o v u w ≠ 0) {q : Pt} (h1 : 0 ≤ be v u w q) (h2 : be v u w q ≤ 1) (h3 : al v u w q = 0) : q ∈ seg (w, v) := by
  obtain ⟨a1, a2⟩ := coord hD q
  rw [seg_swap]
  exact mem_seg.2 ⟨_, h1, h2, by rw [h3] at a1; simpa using a1, by rw [h3] at a2; simpa using a2⟩

theorem mem_uw (hD : o v u w ≠ 0) {q : Pt} (h1 : 0 ≤ al v u w q) (h2 : 0 ≤ be v u w q) (h3 : al v u w q + be v u w q = 1) :
    q ∈ seg (u, w) := by
  obtain ⟨a1, a2⟩ := coord hD q
  have h4 : al v u w q = 1 - be v u w q := by linarith
  exact mem_seg.2 ⟨be v u w q, h2, by linarith, by rw [a1, h4]; ring, by rw [a2, h4]; ring⟩

/-- A segment that enters the triangle `v u w` from the region on the same side of `u w` meets one of the sides at `v`. -/
theorem enter (hD : o v u w ≠ 0) {x q : Pt} (h1 : al v u w x + be v u w x < 1) (h2 : ¬ (0 ≤ al v u w x ∧ 0 ≤ be v u w x))
    (h3 : 0 ≤ al v u w q) (h4 : 0 ≤ be v u w q) (h5 : al v u w q + be v u w q ≤ 1) :
    ∃ q' ∈ seg (x, q), (q' ∈ seg (v, u) ∨ q' ∈ seg (w, v)) ∧ (q' = u ∨ q' = w → q' = q) := by
  let r : ℝ → Pt := fun s => (x.1 + s * (q.1 - x.1), x.2 + s * (q.2 - x.2))
  have hr : ∀ s, al v u w (r s) = (1 - s) * al v u w x + s * al v u w q ∧ be v u w (r s) = (1 - s) * be v u w x + s * be v u w q :=
    fun s => al_line rfl rfl
  let m : ℝ → ℝ := fun s => min ((1 - s) * al v u w x + s * al v u w q) ((1 - s) * be v u w x + s * be v u w q)
  have hm : Continuous m := by fun_prop
  have m0 : m 0 ≤ 0 := by
    simp only [m, sub_zero, one_mul, zero_mul, add_zero]
    by_contra h
    rw [not_le, lt_min_iff] at h
    exact h2 ⟨h.1.le, h.2.le⟩
  have m1 : 0 ≤ m 1 := by simp only [m, sub_self, zero_mul, one_mul, zero_add]; exact le_min h3 h4
  obtain ⟨s, ⟨s0, s1⟩, hs⟩ := intermediate_value_Icc zero_le_one hm.continuousOn ⟨m0, m1⟩
  have hs : min (al v u w (r s)) (be v u w (r s)) = 0 := by rw [(hr s).1, (hr s).2]; exact hs
  have hsum : al v u w (r s) + be v u w (r s) = (1 - s) * (al v u w x + be v u w x) + s * (al v u w q + be v u w q) := by
    rw [(hr s).1, (hr s).2]; ring
  have hle : al v u w (r s) + be v u w (r s) ≤ 1 := by
    rw [hsum]; nlinarith [mul_nonneg (sub_nonneg.2 s1) (sub_pos.2 h1).le, mul_nonneg s0 (sub_nonneg.2 h5)]
  refine ⟨r s, mem_seg.2 ⟨s, s0, s1, rfl, rfl⟩, ?_, fun h => ?_⟩
  · have a0 : 0 ≤ al v u w (r s) := hs ▸ min_le_left _ _
    have b0 : 0 ≤ be v u w (r s) := hs ▸ min_le_right _ _
    rcases min_choice (al v u w (r s)) (be v u w (r s)) with h | h <;> rw [hs] at h
    · exact .inr (mem_wv hD b0 (by linarith) h.symm)
    · exact .inl (mem_vu hD a0 (by linarith) h.symm)
  · have h6 : al v u w (r s) + be v u w (r s) = 1 := by
      rcases h with h | h <;> rw [h]
      · rw [(coord_u hD).1, (coord_u hD).2, add_zero]
      · rw [(coord_w hD).1, (coord_w hD).2, zero_add]
    have h7 : s = 1 := by
      by_contra hne
      have : 0 < 1 - s := sub_pos.2 (lt_of_le_of_ne s1 hne)
      rw [hsum] at h6
      nlinarith [mul_pos this (sub_pos.2 h1), mul_nonneg s0 (sub_nonneg.2 h5)]
    rw [h7]; exact Prod.ext (by simp [r]) (by simp [r])

/-- Near the extreme vertex `v` the side `v u` is outside the polygon with the corner `w v z`. -/
theorem corner {K : List Ed} {R : Set Pt} (hK : Cl K) {z g : Pt} (hD : o v u w ≠ 0) (hR : IsClosed R) (vR : v ∉ R)
    (hb : ∀ x ∈ bd K, x ∈ R ∨ x ∈ seg (v, z) ∨ x ∈ seg (v, w)) (bz : 0 < be v u w z)
    (hg : ∀ e ∈ K, lin g v ≤ lin g e.1 ∧ lin g v ≤ lin g e.2) (hgw : lin g v < lin g w) :
    ∃ y ∈ seg (v, u), y ≠ v ∧ be v u w y = 0 ∧ par K y = 0 := by
  obtain ⟨r, r0, hr⟩ := Metric.isOpen_iff.1 hR.isOpen_compl v vR
  let y : ℝ → Pt := fun ε => (v.1 + ε * (u.1 - v.1), v.2 + ε * (u.2 - v.2))
  let y' : ℝ → Pt := fun ε => (v.1 - ε * (w.1 - v.1), v.2 - ε * (w.2 - v.2))
  have l1 : Tendsto y (𝓝[>] 0) (𝓝 v) := by
    have : ContinuousAt y 0 := Continuous.continuousAt (by fun_prop)
    have h := this.tendsto
    rw [show y 0 = v by simp [y]] at h
    exact h.mono_left nhdsWithin_le_nhds
  have l2 : Tendsto y' (𝓝[>] 0) (𝓝 v) := by
    have : ContinuousAt y' 0 := Continuous.continuousAt (by fun_prop)
    have h := this.tendsto
    rw [show y' 0 = v by simp [y']] at h
    exact h.mono_left nhdsWithin_le_nhds
  obtain ⟨ε, ⟨⟨e0, e1⟩, h1⟩, h2⟩ := (((show ∀ᶠ ε : ℝ in 𝓝[>] 0, ε ∈ Set.Ioo (0 : ℝ) 1 from Ioo_mem_nhdsGT (zero_lt_one' ℝ)).and
    (l1.eventually (show ∀ᶠ p in 𝓝 v, p ∈ Metric.ball v r from Metric.ball_mem_nhds v r0))).and
    (l2.eventually (show ∀ᶠ p in 𝓝 v, p ∈ Metric.ball v r from Metric.ball_mem_nhds v r0))).exists
  have cy := al_of hD (q := y ε) (a := ε) (b := 0) (by simp [y]) (by simp [y])
  have cy' := al_of hD (q := y' ε) (a := 0) (b := -ε) (by simp only [y']; ring) (by simp only [y']; ring)
  refine ⟨y ε, mem_seg.2 ⟨ε, e0.le, e1.le, rfl, rfl⟩, fun h => ?_, cy.2, ?_⟩
  · rw [h, (coord_v hD).1] at cy; exact e0.ne cy.1
  have h3 : par K (y ε) = par K (y' ε) := by
    refine par_seg hK fun p hp hp' => ?_
    have hpb : p ∈ Metric.ball v r := (convex_ball v r).segment_subset h1 h2 hp
    obtain ⟨s, s0, s1, p1, p2⟩ := mem_seg.1 hp
    obtain ⟨c1, c2⟩ := al_line (v := v) (u := u) (w := w) p1 p2
    simp only [cy.1, cy.2, cy'.1, cy'.2] at c1 c2
    rcases hb p hp' with h | h | h
    · exact hr hpb h
    · obtain ⟨t, t0, t1, q1, q2⟩ := mem_seg.1 h
      obtain ⟨d1, d2⟩ := al_line (v := v) (u := u) (w := w) q1 q2
      simp only [coord_v hD, mul_zero, zero_add] at d1 d2
      have h4 : t * be v u w z = -(s * ε) := by linarith
      have h5 : 0 ≤ t * be v u w z := mul_nonneg t0 bz.le
      have h6 : 0 ≤ s * ε := mul_nonneg s0 e0.le
      have h7 : t = 0 := (mul_eq_zero.1 (show t * be v u w z = 0 by linarith)).resolve_right bz.ne'
      have h8 : s = 0 := (mul_eq_zero.1 (show s * ε = 0 by linarith)).resolve_right e0.ne'
      rw [h7] at d1; rw [h8] at c1; linarith
    · obtain ⟨t, t0, t1, q1, q2⟩ := mem_seg.1 h
      obtain ⟨d1, d2⟩ := al_line (v := v) (u := u) (w := w) q1 q2
      simp only [coord_v hD, coord_w hD, mul_zero, zero_add, mul_one] at d1 d2
      have h4 : (1 - s) * ε = 0 := by linarith
      have h5 : 1 - s = 0 := (mul_eq_zero.1 h4).resolve_right e0.ne'
      have h6 : s = 1 := by linarith
      rw [h6] at c2; linarith
  rw [h3]
  refine par_half hK (g := g) fun e he => ?_
  have h4 : lin g (y' ε) = lin g v - ε * (lin g w - lin g v) := by simp only [lin, y']; ring
  have := mul_pos e0 (sub_pos.2 hgw)
  have := hg e he
  rw [h4]; constructor <;> linarith

theorem par_tri_out (hD : o v u w ≠ 0) {x : Pt} (h : al v u w x < 0 ∨ be v u w x < 0 ∨ 1 < al v u w x + be v u w x) :
    par (tri w v u) x = 0 := by
  have e1 : o v u x = be v u w x * o v u w := by unfold be; rw [div_mul_cancel₀ _ hD]
  have e2 : o w v x = al v u w x * o v u w := by unfold al; rw [div_mul_cancel₀ _ hD]; unfold o; ring
  have e3 : o u w x = (1 - (al v u w x + be v u w x)) * o v u w := by
    have := o_sum v u w x
    rw [e1, e2] at this; linarith
  rcases lt_or_gt_of_ne hD with hD | hD
  · rw [(tri_swap w v u).1]
    have hD' : 0 < o w u v := by rw [show o w u v = -o v u w by unfold o; ring]; linarith
    refine par_tri_zero hD' ?_
    rw [show o w u x = -o u w x by unfold o; ring, show o u v x = -o v u x by unfold o; ring,
      show o v w x = -o w v x by unfold o; ring, e1, e2, e3]
    rcases h with h | h | h
    · exact .inr (.inr (by nlinarith [mul_pos_of_neg_of_neg h hD]))
    · exact .inr (.inl (by nlinarith [mul_pos_of_neg_of_neg h hD]))
    · exact .inl (by nlinarith [mul_pos_of_neg_of_neg (show 1 - (al v u w x + be v u w x) < 0 by linarith) hD])
  · have hD' : 0 < o w v u := by
      rw [show o w v u = o v u w by unfold o; ring]; exact hD
    refine par_tri_zero hD' ?_
    rw [e1, e2, e3]
    rcases h with h | h | h
    · exact .inl (by nlinarith [mul_neg_of_neg_of_pos h hD])
    · exact .inr (.inl (by nlinarith [mul_neg_of_neg_of_pos h hD]))
    · exact .inr (.inr (by nlinarith [mul_neg_of_neg_of_pos (show 1 - (al v u w x + be v u w x) < 0 by linarith) hD]))

end
/-! ### The induction step -/

theorem ends_u {u w : Pt} {M : List Pt} (nd : (u :: (M ++ [w])).Nodup) (hM : M ≠ []) {e : Ed} (he : e ∈ pe u (M ++ [w]))
    (h1 : e.1 = u) (h2 : e.2 = w) : False := by
  obtain ⟨m, M, rfl⟩ := List.exists_cons_of_ne_nil hM
  rw [List.cons_append, pe_cons, List.mem_cons] at he
  rw [List.cons_append] at nd
  rcases he with rfl | he
  · simp only at h2
    rw [h2] at nd; simp at nd
  · have := (pe_fst he)
    rw [h1] at this
    have h3 := (List.nodup_cons.1 nd).1
    apply h3
    rcases List.mem_cons.1 this with h | h
    · rw [h]; exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (List.mem_append_left _ h)

set_option maxHeartbeats 1600000 in
-- a long case analysis
theorem step {v u w : ℤ × ℤ} {M : List Pt} (lat : ∀ x ∈ M, x ∈ Set.range c) (hS : Simp (c v) (c u :: (M ++ [c w])))
    {g : Pt} (hg : ∀ x ∈ c u :: (M ++ [c w]), lin g (c v) < lin g x)
    (IH : ∀ (a : ℤ × ℤ) (l : List Pt), l.length < M.length + 2 → (∀ x ∈ l, x ∈ Set.range c) → Simp (c a) l →
      IsPick (inn (cyc (c a) l)) (bd (cyc (c a) l))) :
    IsPick (inn (cyc (c v) (c u :: (M ++ [c w])))) (bd (cyc (c v) (c u :: (M ++ [c w])))) := by
  have nd := hS.nodup
  have hgu := hg (c u) List.mem_cons_self
  have hgw := hg (c w) (by simp)
  have hK : cyc (c v) (c u :: (M ++ [c w])) = (c v, c u) :: (pe (c u) (M ++ [c w]) ++ [(c w, c v)]) := by
    rw [cyc, List.cons_append, pe_cons, List.append_assoc, List.singleton_append, pe_append]; rfl
  have e1 : (c v, c u) ∈ cyc (c v) (c u :: (M ++ [c w])) := by rw [hK]; simp
  have e2 : (c w, c v) ∈ cyc (c v) (c u :: (M ++ [c w])) := by rw [hK]; simp
  have e3 : ∀ e ∈ pe (c u) (M ++ [c w]), e ∈ cyc (c v) (c u :: (M ++ [c w])) := fun e he => by rw [hK]; simp [he]
  obtain ⟨nv, nd'⟩ := List.nodup_cons.1 nd
  have vu : c v ≠ c u := fun h => nv (by rw [h]; simp)
  have vw : c v ≠ c w := fun h => nv (by rw [h]; simp)
  have uw : c u ≠ c w := fun h => (List.nodup_cons.1 nd').1 (by rw [h]; simp)
  -- the corner at `v` is not flat
  have hD : o (c v) (c u) (c w) ≠ 0 := by
    intro h0
    have h0' : ((c u).1 - (c v).1) * ((c w).2 - (c v).2) - ((c u).2 - (c v).2) * ((c w).1 - (c v).1) = 0 := h0
    have a1 : (lin g (c u) - lin g (c v)) * ((c w).1 - (c v).1) = (lin g (c w) - lin g (c v)) * ((c u).1 - (c v).1) := by
      unfold lin; linear_combination -g.2 * h0'
    have a2 : (lin g (c u) - lin g (c v)) * ((c w).2 - (c v).2) = (lin g (c w) - lin g (c v)) * ((c u).2 - (c v).2) := by
      unfold lin; linear_combination g.1 * h0'
    have pu := sub_pos.2 hgu
    have pw := sub_pos.2 hgw
    have hne : (c v, c u) ≠ (c w, c v) := fun h => vw (Prod.mk.inj h).1
    rcases le_total (lin g (c w) - lin g (c v)) (lin g (c u) - lin g (c v)) with h1 | h1
    · have : c w ∈ seg (c v, c u) := by
        refine mem_seg.2 ⟨(lin g (c w) - lin g (c v)) / (lin g (c u) - lin g (c v)), by positivity, by rwa [div_le_one pu], ?_, ?_⟩
        · simp only; rw [div_mul_eq_mul_div, ← a1, mul_div_cancel_left₀ _ pu.ne']; ring
        · simp only; rw [div_mul_eq_mul_div, ← a2, mul_div_cancel_left₀ _ pu.ne']; ring
      rcases (hS.meet e1 e2 hne _ this (left_mem (c w, c v))).1 with h | h
      · exact vw h.symm
      · exact uw h.symm
    · have : c u ∈ seg (c w, c v) := by
        rw [seg_swap]
        refine mem_seg.2 ⟨(lin g (c u) - lin g (c v)) / (lin g (c w) - lin g (c v)), by positivity, by rwa [div_le_one pw], ?_, ?_⟩
        · simp only; rw [div_mul_eq_mul_div, a1, mul_div_cancel_left₀ _ pw.ne']; ring
        · simp only; rw [div_mul_eq_mul_div, a2, mul_div_cancel_left₀ _ pw.ne']; ring
      rcases (hS.meet e1 e2 hne _ (right_mem (c v, c u)) this).2 with h | h
      · exact uw h
      · exact vu h.symm
  rcases eq_or_ne M [] with rfl | hM
  · have : cyc (c v) (c u :: ([] ++ [c w])) = tri (c v) (c u) (c w) := rfl
    rw [this]
    exact pick_tri fun h => hD (by rw [o_c, h, Int.cast_zero])
  set α := al (c v) (c u) (c w) with hα
  set β := be (c v) (c u) (c w) with hβ
  obtain ⟨αv, βv⟩ := coord_v hD
  obtain ⟨αu, βu⟩ := coord_u hD
  obtain ⟨αw, βw⟩ := coord_w hD
  rw [← hα] at αv αu αw
  rw [← hβ] at βv βu βw
  -- the other edges do not meet the two sides at `v`
  have side : ∀ e ∈ pe (c u) (M ++ [c w]), ∀ q ∈ seg e, (q ∈ seg (c v, c u) ∨ q ∈ seg (c w, c v)) → q = c u ∨ q = c w := by
    intro e he q hq h
    have n1 : c v ≠ e.1 := fun h => nv (by rw [h]; exact (pe_ends he).1)
    have n2 : c v ≠ e.2 := fun h => nv (by rw [h]; exact List.mem_cons_of_mem _ (pe_ends he).2)
    rcases h with h | h
    · obtain ⟨h1, h2⟩ := hS.meet (e3 e he) e1 (fun h => n1 (by rw [h])) q hq h
      rcases h2 with rfl | rfl
      · rcases h1 with h1 | h1
        exacts [(n1 h1).elim, (n2 h1).elim]
      · exact .inl rfl
    · obtain ⟨h1, h2⟩ := hS.meet (e3 e he) e2 (fun h => n2 (by rw [h])) q hq h
      rcases h2 with rfl | rfl
      · exact .inr rfl
      · rcases h1 with h1 | h1
        exacts [(n1 h1).elim, (n2 h1).elim]
  -- an edge that enters the triangle ends there
  have ent : ∀ e ∈ pe (c u) (M ++ [c w]), ∀ x, (x = e.1 ∨ x = e.2) → α x + β x < 1 → ¬ (0 ≤ α x ∧ 0 ≤ β x) →
      ∀ q ∈ seg e, 0 ≤ α q → 0 ≤ β q → α q + β q ≤ 1 → q = c u ∨ q = c w := by
    intro e he x hx h1 h2 q hq h3 h4 h5
    obtain ⟨q', k1, k2, k3⟩ := enter hD h1 h2 h3 h4 h5
    have hxe : x ∈ seg e := by rcases hx with rfl | rfl; exacts [left_mem e, right_mem e]
    have := side e he q' (seg_sub hxe hq k1) k2
    rw [← k3 this]; exact this
  have vtx : ∀ e ∈ pe (c u) (M ++ [c w]), ∀ x, (x = e.1 ∨ x = e.2) → x = c u ∨ x ∈ M ∨ x = c w := by
    intro e he x hx
    have : x ∈ c u :: (M ++ [c w]) := by
      rcases hx with rfl | rfl
      exacts [(pe_ends he).1, List.mem_cons_of_mem _ (pe_ends he).2]
    simpa using this
  classical
  by_cases hT : ∃ z ∈ M, 0 ≤ α z ∧ 0 ≤ β z ∧ α z + β z ≤ 1
  · -- a vertex in the triangle
    obtain ⟨z, hz, hmin⟩ := Finset.exists_min_image (M.toFinset.filter fun z => 0 ≤ α z ∧ 0 ≤ β z ∧ α z + β z ≤ 1)
      (fun z => α z + β z) (by obtain ⟨z, h1, h2⟩ := hT; exact ⟨z, Finset.mem_filter.2 ⟨List.mem_toFinset.2 h1, h2⟩⟩)
    obtain ⟨hzM, z1, z2, z3⟩ := Finset.mem_filter.1 hz
    rw [List.mem_toFinset] at hzM
    obtain ⟨z, rfl⟩ := lat z hzM
    obtain ⟨M₁, M₂, rfl⟩ := List.append_of_mem hzM
    have zv : c z ≠ c v := fun h => nv (by rw [← h]; simp)
    have zu : c z ≠ c u := fun h => (List.nodup_cons.1 nd').1 (by rw [← h]; simp)
    have zw : c z ≠ c w := fun h => by
      have := (List.nodup_append.1 (List.nodup_cons.1 nd').2).2.2 (c z) (by simp) (c w) (by simp)
      exact this h
    have zmem : c z ∈ c v :: c u :: ((M₁ ++ c z :: M₂) ++ [c w]) := by simp
    have bz : 0 < β (c z) := lt_of_le_of_ne z2 fun h => by
      rcases hS.vertex zmem e1 (mem_vu hD z1 (by linarith) h.symm) with h | h
      exacts [zv h, zu h]
    have az : 0 < α (c z) := lt_of_le_of_ne z1 fun h => by
      rcases hS.vertex zmem e2 (mem_wv hD z2 (by linarith) h.symm) with h | h
      exacts [zw h, zv h]
    have hl : c u :: ((M₁ ++ c z :: M₂) ++ [c w]) = (c u :: M₁) ++ c z :: (M₂ ++ [c w]) := by simp
    have chord : ∀ x ∈ seg (c v, c z), x ∈ bd (cyc (c v) (c u :: ((M₁ ++ c z :: M₂) ++ [c w]))) → x = c v ∨ x = c z := by
      intro q hq hq'
      obtain ⟨t, t0, t1, q1, q2⟩ := mem_seg.1 hq
      obtain ⟨d1, d2⟩ := al_line (v := c v) (u := c u) (w := c w) q1 q2
      simp only [← hα, ← hβ, αv, βv, mul_zero, zero_add] at d1 d2
      have hq0 : t = 0 → q = c v := fun h => Prod.ext (by rw [q1, h]; ring) (by rw [q2, h]; ring)
      have hq1 : t = 1 → q = c z := fun h => Prod.ext (by rw [q1, h]; ring) (by rw [q2, h]; ring)
      rw [hK, bd_cons, bd_append, bd_cons, bd_nil, Set.union_empty] at hq'
      rcases hq' with h | ⟨e, he, h⟩ | h
      · obtain ⟨s, s0, s1, r1, r2⟩ := mem_seg.1 h
        obtain ⟨f1, f2⟩ := al_line (v := c v) (u := c u) (w := c w) r1 r2
        simp only [← hα, ← hβ, βv, βu, mul_zero, zero_add] at f2
        rw [f2] at d2
        exact .inl (hq0 ((mul_eq_zero.1 d2.symm).resolve_right bz.ne'))
      · right
        by_contra hne
        have ht : t < 1 := lt_of_le_of_ne t1 fun h => hne (hq1 h)
        have hlt : α q + β q < α (c z) + β (c z) := by rw [d1, d2]; nlinarith
        obtain ⟨s, s0, s1, r1, r2⟩ := mem_seg.1 h
        obtain ⟨f1, f2⟩ := al_line (v := c v) (u := c u) (w := c w) r1 r2
        simp only [← hα, ← hβ] at f1 f2
        obtain ⟨x, hx, hxl⟩ : ∃ x, (x = e.1 ∨ x = e.2) ∧ α x + β x < α (c z) + β (c z) := by
          by_contra hc
          push Not at hc
          have h1 := hc e.1 (.inl rfl)
          have h2 := hc e.2 (.inr rfl)
          rw [f1, f2] at hlt
          nlinarith [mul_nonneg (sub_nonneg.2 s1) (sub_nonneg.2 h1), mul_nonneg s0 (sub_nonneg.2 h2)]
        have hxc : ¬ (0 ≤ α x ∧ 0 ≤ β x) := by
          intro hc
          rcases vtx e he x hx with rfl | h3 | rfl
          · rw [αu, βu] at hxl; linarith
          · have := hmin x (Finset.mem_filter.2 ⟨List.mem_toFinset.2 h3, hc.1, hc.2, by linarith⟩)
            linarith
          · rw [αw, βw] at hxl; linarith
        have := ent e he x hx (by linarith) hxc q h (by rw [d1]; positivity) (by rw [d2]; positivity) (by linarith)
        rcases this with rfl | rfl
        · rw [αu, βu] at hlt; linarith
        · rw [αw, βw] at hlt; linarith
      · obtain ⟨s, s0, s1, r1, r2⟩ := mem_seg.1 h
        obtain ⟨f1, f2⟩ := al_line (v := c v) (u := c u) (w := c w) r1 r2
        simp only [← hα, ← hβ, αv, αw, mul_zero, zero_add] at f1
        rw [f1] at d1
        exact .inl (hq0 ((mul_eq_zero.1 d1.symm).resolve_right az.ne'))
    rw [hl] at hS chord hg ⊢
    have nvz : ∀ x ∈ (c u :: M₁) ++ c z :: (M₂ ++ [c w]), x ≠ c v := fun x hx h => by
      rw [← hl] at hx; exact nv (h ▸ hx)
    have hKC : cyc (c v) ((c u :: M₁) ++ c z :: (M₂ ++ [c w])) =
        pe (c v) ((c u :: M₁) ++ [c z]) ++ pe (c z) ((M₂ ++ [c w]) ++ [c v]) := by
      rw [cyc, List.append_assoc]; exact pe_append _ _ _ _
    have k1 : cyc (c v) ((c u :: M₁) ++ [c z]) = pe (c v) ((c u :: M₁) ++ [c z]) ++ [(c z, c v)] := by
      rw [cyc, List.append_assoc, List.singleton_append, pe_append]; rfl
    have k2 : cyc (c z) ((M₂ ++ [c w]) ++ [c v]) = pe (c z) ((M₂ ++ [c w]) ++ [c v]) ++ [(c v, c z)] := by
      rw [cyc, List.append_assoc, List.singleton_append, pe_append]; rfl
    have nd2 := hS.nodup
    have meet12 : ∀ x ∈ bd (pe (c v) ((c u :: M₁) ++ [c z])), x ∈ bd (pe (c z) ((M₂ ++ [c w]) ++ [c v])) → x = c v ∨ x = c z := by
      rintro x ⟨e, he, hx⟩ ⟨f, hf, hx'⟩
      have pw := hS.pw
      rw [hKC, List.pairwise_append] at pw
      obtain ⟨h1, h2⟩ := pw.2.2 e he f hf x hx hx'
      have a1 : x ∈ c v :: ((c u :: M₁) ++ [c z]) := by
        rcases h1 with rfl | rfl
        · exact (pe_ends he).1
        · exact List.mem_cons_of_mem _ (pe_ends he).2
      have a2 : x ∈ c z :: ((M₂ ++ [c w]) ++ [c v]) := by
        rcases h2 with rfl | rfl
        · exact (pe_ends hf).1
        · exact List.mem_cons_of_mem _ (pe_ends hf).2
      by_contra hc
      rw [not_or] at hc
      have a1 : x ∈ c u :: M₁ := by
        rw [List.mem_cons, List.mem_append, List.mem_singleton] at a1; tauto
      have a2 : x ∈ M₂ ++ [c w] := by
        rw [List.mem_cons, List.mem_append, List.mem_singleton] at a2; tauto
      exact (List.nodup_append.1 (List.nodup_cons.1 nd2).2).2.2 x a1 x (List.mem_cons_of_mem _ a2) rfl
    have m1 : ∀ e ∈ pe (c v) ((c u :: M₁) ++ [c z]), e ∈ cyc (c v) ((c u :: M₁) ++ c z :: (M₂ ++ [c w])) := fun e he => by
      rw [hKC]; exact List.mem_append_left _ he
    have m2 : ∀ e ∈ pe (c z) ((M₂ ++ [c w]) ++ [c v]), e ∈ cyc (c v) ((c u :: M₁) ++ c z :: (M₂ ++ [c w])) := fun e he => by
      rw [hKC]; exact List.mem_append_right _ he
    have vz : ∀ x, x = c v ∨ x = c z → ∀ e ∈ cyc (c v) ((c u :: M₁) ++ c z :: (M₂ ++ [c w])), x ∈ seg e → x = e.1 ∨ x = e.2 :=
      fun x hx e he hxe => hS.vertex (by rcases hx with rfl | rfl <;> simp) he hxe
    have low : ∀ x ∈ c v :: ((c u :: M₁) ++ c z :: (M₂ ++ [c w])), lin g (c v) ≤ lin g x := fun x hx => by
      rcases List.mem_cons.1 hx with rfl | hx
      exacts [le_rfl, (hg x hx).le]
    refine cut hS (by simp) (by simp) chord ?_ ?_ (IH v _ (by simp) ?_) (IH z _ (by simp; omega) ?_)
    · -- the first part is outside the second polygon
      have R : ∃ y ∈ seg (c v, c u), y ≠ c v ∧ β y = 0 ∧ par (cyc (c z) ((M₂ ++ [c w]) ++ [c v])) y = 0 := by
        refine corner (R := bd (pe (c z) (M₂ ++ [c w]))) (cl_cyc _ _) (z := c z) (g := g) hD (isClosed_bd _) ?_ ?_ bz ?_ hgw
        · rintro ⟨e, he, h⟩
          have he' : e ∈ pe (c z) ((M₂ ++ [c w]) ++ [c v]) := by
            rw [List.append_assoc, List.singleton_append, pe_append]; exact List.mem_append_left _ he
          rcases vz _ (.inl rfl) e (m2 e he') h with h | h
          · refine nvz e.1 (List.mem_append_right _ ?_) h.symm
            exact (pe_ends he).1
          · refine nvz e.2 (List.mem_append_right _ ?_) h.symm
            exact List.mem_cons_of_mem _ (pe_ends he).2
        · intro x hx
          rw [k2, bd_append, bd_cons, bd_nil, Set.union_empty, List.append_assoc, List.singleton_append, pe_append, bd_append] at hx
          rcases hx with (hx | hx) | hx
          · exact .inl hx
          · have e : pe (c w) [c v] = [(c w, c v)] := rfl
            rw [e, bd_cons, bd_nil, Set.union_empty, seg_swap] at hx
            exact .inr (.inr hx)
          · exact .inr (.inl hx)
        · intro e he
          have h1 := pe_ends he
          have hsub : ∀ x, x ∈ c z :: (((M₂ ++ [c w]) ++ [c v]) ++ [c z]) → x ∈ c v :: ((c u :: M₁) ++ c z :: (M₂ ++ [c w])) := by
            intro x hx; simp only [List.mem_cons, List.mem_append, List.not_mem_nil, or_false] at hx ⊢; tauto
          exact ⟨low _ (hsub _ h1.1), low _ (hsub _ (List.mem_cons_of_mem _ h1.2))⟩
      obtain ⟨y, hy, yv, yb, yp⟩ := R
      have hop := open_path (K := cyc (c z) ((M₂ ++ [c w]) ++ [c v])) (cl_cyc _ _) (v := c v) (z := c z) (u := c u) M₁
        (fun h => (List.nodup_append.1 (List.nodup_cons.1 nd2).2).2.2 _ h _ List.mem_cons_self rfl)
        (fun h => nvz _ (List.mem_append_left _ h) rfl) zv.symm (fun e he h => vz _ (.inr rfl) e (m1 e he) h)
        (fun e he h => vz _ (.inl rfl) e (m1 e he) h) (fun x hx xv xz hx' => by
          rw [k2, bd_append, bd_cons, bd_nil, Set.union_empty] at hx'
          rcases hx' with hx' | hx'
          · exact (meet12 x hx hx').elim xv xz
          · have : x ∈ bd (cyc (c v) ((c u :: M₁) ++ c z :: (M₂ ++ [c w]))) := by rw [hKC, bd_append]; exact .inl hx
            exact (chord x hx' this).elim xv xz)
      intro x hx xv xz
      rw [hop x hx xv xz, ← hop y ⟨_, by rw [List.cons_append, pe_cons]; exact List.mem_cons_self, hy⟩ yv
        (fun h => by rw [h] at yb; exact bz.ne' yb), yp]
    · -- the second part is outside the first polygon
      have hD' : o (c v) (c w) (c u) ≠ 0 := by rw [o_swap]; exact neg_ne_zero.2 hD
      have R : ∃ y ∈ seg (c v, c w), y ≠ c v ∧ be (c v) (c w) (c u) y = 0 ∧ par (cyc (c v) ((c u :: M₁) ++ [c z])) y = 0 := by
        refine corner (R := bd (pe (c u) (M₁ ++ [c z]))) (cl_cyc _ _) (z := c z) (g := g) hD' (isClosed_bd _) ?_ ?_
          (by rw [(coord_swap hD _).2]; exact az) ?_ hgu
        · rintro ⟨e, he, h⟩
          have he' : e ∈ pe (c v) ((c u :: M₁) ++ [c z]) := by
            rw [List.cons_append, pe_cons]; exact List.mem_cons_of_mem _ he
          have hsub : ∀ x, x ∈ c u :: (M₁ ++ [c z]) → x ∈ (c u :: M₁) ++ c z :: (M₂ ++ [c w]) := by
            intro x hx; simp only [List.mem_cons, List.mem_append, List.not_mem_nil, or_false] at hx ⊢; tauto
          rcases vz _ (.inl rfl) e (m1 e he') h with h | h
          · exact nvz e.1 (hsub _ (pe_ends he).1) h.symm
          · exact nvz e.2 (hsub _ (List.mem_cons_of_mem _ (pe_ends he).2)) h.symm
        · intro x hx
          rw [k1, bd_append, bd_cons, bd_nil, Set.union_empty, List.cons_append, pe_cons, bd_cons] at hx
          rcases hx with (hx | hx) | hx
          · exact .inr (.inr hx)
          · exact .inl hx
          · rw [seg_swap] at hx; exact .inr (.inl hx)
        · intro e he
          have h1 := pe_ends he
          have hsub : ∀ x, x ∈ c v :: (((c u :: M₁) ++ [c z]) ++ [c v]) → x ∈ c v :: ((c u :: M₁) ++ c z :: (M₂ ++ [c w])) := by
            intro x hx; simp only [List.mem_cons, List.mem_append, List.not_mem_nil, or_false] at hx ⊢; tauto
          exact ⟨low _ (hsub _ h1.1), low _ (hsub _ (List.mem_cons_of_mem _ h1.2))⟩
      obtain ⟨y, hy, yv, yb, yp⟩ := R
      obtain ⟨b, B, hB⟩ : ∃ b B, M₂ ++ [c w] = b :: B := List.exists_cons_of_ne_nil (by simp)
      have nd3 : (c z :: (M₂ ++ [c w])).Nodup := (List.nodup_append.1 (List.nodup_cons.1 nd2).2).2.1
      have hop := open_path (K := cyc (c v) ((c u :: M₁) ++ [c z])) (cl_cyc _ _) (v := c z) (z := c v) (u := b) B
        (fun h => nvz _ (List.mem_append_right _ (List.mem_cons_of_mem _ (by rw [hB]; exact h))) rfl)
        (fun h => (List.nodup_cons.1 nd3).1 (by rw [hB]; exact h)) zv
        (fun e he h => vz _ (.inl rfl) e (m2 e (by rw [hB]; exact he)) h)
        (fun e he h => vz _ (.inr rfl) e (m2 e (by rw [hB]; exact he)) h) (fun x hx xz xv hx' => by
          rw [← hB] at hx
          rw [k1, bd_append, bd_cons, bd_nil, Set.union_empty, seg_swap] at hx'
          rcases hx' with hx' | hx'
          · exact (meet12 x hx' hx).elim xv xz
          · have : x ∈ bd (cyc (c v) ((c u :: M₁) ++ c z :: (M₂ ++ [c w]))) := by rw [hKC, bd_append]; exact .inr hx
            exact (chord x hx' this).elim xv xz)
      rw [← hB] at hop
      intro x hx xv xz
      rw [hop x hx xz xv, ← hop y ⟨(c w, c v), by
        rw [List.append_assoc, List.singleton_append, pe_append]; exact List.mem_append_right _ (by simp [pe]), by
        rwa [seg_swap]⟩ (fun h => by rw [h, (coord_swap hD _).2] at yb; exact az.ne' yb) yv, yp]
    · intro x hx
      simp only [List.mem_cons, List.mem_append, List.not_mem_nil, or_false] at hx
      rcases hx with (rfl | hx) | rfl
      exacts [⟨_, rfl⟩, lat x (by simp [hx]), ⟨_, rfl⟩]
    · intro x hx
      simp only [List.mem_cons, List.mem_append, List.not_mem_nil, or_false] at hx
      rcases hx with (hx | rfl) | rfl
      exacts [lat x (by simp [hx]), ⟨_, rfl⟩, ⟨_, rfl⟩]
  · -- no vertex in the triangle
    push Not at hT
    have far : ∀ e ∈ pe (c u) (M ++ [c w]), ∀ x, (x = e.1 ∨ x = e.2) → x ≠ c u → x ≠ c w → 0 ≤ α x → 0 ≤ β x → 1 < α x + β x := by
      intro e he x hx h1 h2 h3 h4
      rcases vtx e he x hx with h | h | h
      exacts [(h1 h).elim, hT x h h3 h4, (h2 h).elim]
    -- the edges do not meet the triangle
    have key : ∀ e ∈ pe (c u) (M ++ [c w]), ∀ q ∈ seg e, 0 ≤ α q → 0 ≤ β q → α q + β q ≤ 1 → q = c u ∨ q = c w := by
      intro e he q hq h3 h4 h5
      by_contra hne
      rw [not_or] at hne
      have hge : ∀ x, (x = e.1 ∨ x = e.2) → 1 ≤ α x + β x := by
        intro x hx
        by_contra hlt
        rw [not_le] at hlt
        have hxu : x ≠ c u := fun h => by rw [h, αu, βu] at hlt; linarith
        have hxw : x ≠ c w := fun h => by rw [h, αw, βw] at hlt; linarith
        have hc : ¬ (0 ≤ α x ∧ 0 ≤ β x) := fun hc => by linarith [far e he x hx hxu hxw hc.1 hc.2]
        exact (ent e he x hx hlt hc q hq h3 h4 h5).elim hne.1 hne.2
      obtain ⟨s, s0, s1, r1, r2⟩ := mem_seg.1 hq
      obtain ⟨f1, f2⟩ := al_line (v := c v) (u := c u) (w := c w) r1 r2
      simp only [← hα, ← hβ] at f1 f2
      have g1 := hge e.1 (.inl rfl)
      have g2 := hge e.2 (.inr rfl)
      have p1 := mul_nonneg (sub_nonneg.2 s1) (sub_nonneg.2 g1)
      have p2 := mul_nonneg s0 (sub_nonneg.2 g2)
      have hq1 : α q + β q = 1 := by rw [f1, f2] at h5 ⊢; nlinarith
      have z1 : (1 - s) * (α e.1 + β e.1 - 1) = 0 := by rw [f1, f2] at hq1; nlinarith
      have z2 : s * (α e.2 + β e.2 - 1) = 0 := by rw [f1, f2] at hq1; nlinarith
      have inT : ∀ x, (x = e.1 ∨ x = e.2) → x ≠ q := by
        rintro x hx rfl
        linarith [far e he x hx hne.1 hne.2 h3 h4]
      have s0' : s ≠ 0 := fun h => inT e.1 (.inl rfl) (Prod.ext (by rw [r1, h]; ring) (by rw [r2, h]; ring))
      have s1' : 1 - s ≠ 0 := fun h => inT e.2 (.inr rfl) (by
        have h : s = 1 := by linarith
        exact Prod.ext (by rw [r1, h]; ring) (by rw [r2, h]; ring))
      have y1 : α e.1 + β e.1 = 1 := by linarith [(mul_eq_zero.1 z1).resolve_left s1']
      have y2 : α e.2 + β e.2 = 1 := by linarith [(mul_eq_zero.1 z2).resolve_left s0']
      have out : ∀ x, (x = e.1 ∨ x = e.2) → α x + β x = 1 → β x ≤ 0 ∨ 1 ≤ β x := by
        intro x hx h
        by_contra hc
        rw [not_or, not_le, not_le] at hc
        have hxu : x ≠ c u := fun h => by rw [h, βu] at hc; linarith [hc.1]
        have hxw : x ≠ c w := fun h => by rw [h, βw] at hc; linarith [hc.2]
        linarith [far e he x hx hxu hxw (by linarith) hc.1.le]
      have bq0 : 0 < β q := lt_of_le_of_ne h4 fun h => hne.1 (coord_ext hD (by rw [← hα, αu]; linarith) (by rw [← hβ, βu]; exact h.symm))
      have bq1 : β q < 1 := lt_of_le_of_ne (by linarith) fun h => hne.2 (coord_ext hD (by rw [← hα, αw]; linarith) (by rw [← hβ, βw]; exact h))
      have sp : 0 < s := lt_of_le_of_ne s0 s0'.symm
      have sp' : 0 < 1 - s := lt_of_le_of_ne (sub_nonneg.2 s1) s1'.symm
      have both : (β e.1 ≤ 0 ∧ 1 ≤ β e.2) ∨ (1 ≤ β e.1 ∧ β e.2 ≤ 0) := by
        rcases out e.1 (.inl rfl) y1 with h | h <;> rcases out e.2 (.inr rfl) y2 with h' | h'
        · exfalso; rw [f2] at bq0; nlinarith
        · exact .inl ⟨h, h'⟩
        · exact .inr ⟨h, h'⟩
        · exfalso; rw [f2] at bq1; nlinarith
      -- `u` and `w` are on the edge
      have on : ∀ t, 0 ≤ t → t ≤ 1 → ∃ p ∈ seg e, α p = 1 - t ∧ β p = t := by
        intro t t0 t1
        have hd : β e.2 - β e.1 ≠ 0 := by rcases both with h | h <;> intro h' <;> linarith [h.1, h.2]
        refine ⟨(e.1.1 + (t - β e.1) / (β e.2 - β e.1) * (e.2.1 - e.1.1), e.1.2 + (t - β e.1) / (β e.2 - β e.1) * (e.2.2 - e.1.2)),
          mem_seg.2 ⟨(t - β e.1) / (β e.2 - β e.1), ?_, ?_, rfl, rfl⟩, ?_⟩
        · rcases both with h | h
          · exact div_nonneg (by linarith [h.1]) (by linarith [h.1, h.2])
          · exact div_nonneg_of_nonpos (by linarith [h.1]) (by linarith [h.1, h.2])
        · rcases both with h | h
          · rw [div_le_one (by linarith [h.1, h.2])]; linarith [h.2]
          · rw [div_le_one_of_neg (by linarith [h.1, h.2])]; linarith [h.2]
        · obtain ⟨f1, f2⟩ := al_line (v := c v) (u := c u) (w := c w) (x := e.1) (y := e.2)
            (q := (e.1.1 + (t - β e.1) / (β e.2 - β e.1) * (e.2.1 - e.1.1), e.1.2 + (t - β e.1) / (β e.2 - β e.1) * (e.2.2 - e.1.2)))
            rfl rfl
          simp only [← hα, ← hβ] at f1 f2
          have a1 : α e.1 = 1 - β e.1 := by linarith
          have a2 : α e.2 = 1 - β e.2 := by linarith
          rw [f1, f2, a1, a2]
          constructor <;> field_simp <;> ring
      obtain ⟨p, hp, p1, p2⟩ := on 0 le_rfl zero_le_one
      obtain ⟨p', hp', p1', p2'⟩ := on 1 zero_le_one le_rfl
      have hpu : p = c u := coord_ext hD (by rw [← hα, αu, p1]; ring) (by rw [← hβ, βu, p2])
      have hpw : p' = c w := coord_ext hD (by rw [← hα, αw, p1']; ring) (by rw [← hβ, βw, p2'])
      rw [hpu] at hp
      rw [hpw] at hp'
      have w1 := hS.vertex (by simp) (e3 e he) hp
      have w2 := hS.vertex (by simp) (e3 e he) hp'
      have wn : e.1 ≠ c w := fun h => by
        have := pe_fst he
        rw [h] at this
        have h3 := nd'
        rw [← List.cons_append] at h3
        exact (List.nodup_append.1 h3).2.2 _ this _ (List.mem_singleton_self _) rfl
      have w2 : c w = e.2 := w2.resolve_left fun h => wn h.symm
      have w1 : c u = e.1 := w1.resolve_right fun h => uw (h.trans w2.symm)
      exact ends_u nd' hM he w1.symm w2.symm
    have hS' : Simp (c u) (M ++ c w :: [c v]) := by
      have := Simp.rot (a := c v) (v := c u) (A := []) (B := M ++ [c w]) hS
      simpa using this
    have hperm : (cyc (c v) (c u :: (M ++ [c w]))).Perm (cyc (c u) (M ++ c w :: [c v])) := by
      have := cyc_rot (c v) (c u) [] (M ++ [c w])
      simpa using this
    have hinn : inn (cyc (c v) (c u :: (M ++ [c w]))) = inn (cyc (c u) (M ++ c w :: [c v])) := by
      ext x; simp only [inn, Set.mem_setOf_eq, bd_perm hperm, par_perm hperm]
    have on_uw : ∀ q ∈ seg (c u, c w), 0 ≤ α q ∧ 0 ≤ β q ∧ α q + β q = 1 := by
      intro q hq
      obtain ⟨t, t0, t1, q1, q2⟩ := mem_seg.1 hq
      obtain ⟨d1, d2⟩ := al_line (v := c v) (u := c u) (w := c w) q1 q2
      simp only [← hα, ← hβ, αu, βu, αw, βw] at d1 d2
      exact ⟨by linarith, by linarith, by linarith⟩
    have chord : ∀ x ∈ seg (c u, c w), x ∈ bd (cyc (c u) (M ++ c w :: [c v])) → x = c u ∨ x = c w := by
      intro q hq hq'
      obtain ⟨a1, a2, a3⟩ := on_uw q hq
      rw [← bd_perm hperm, hK, bd_cons, bd_append, bd_cons, bd_nil, Set.union_empty] at hq'
      rcases hq' with h | ⟨e, he, h⟩ | h
      · obtain ⟨s, s0, s1, r1, r2⟩ := mem_seg.1 h
        obtain ⟨f1, f2⟩ := al_line (v := c v) (u := c u) (w := c w) r1 r2
        simp only [← hα, ← hβ, βv, βu, mul_zero, zero_add] at f2
        exact .inl (coord_ext hD (by rw [← hα, αu]; linarith) (by rw [← hβ, βu]; exact f2))
      · exact key e he q h a1 a2 a3.le
      · obtain ⟨s, s0, s1, r1, r2⟩ := mem_seg.1 h
        obtain ⟨f1, f2⟩ := al_line (v := c v) (u := c u) (w := c w) r1 r2
        simp only [← hα, ← hβ, αv, αw, mul_zero, zero_add] at f1
        exact .inr (coord_ext hD (by rw [← hα, αw]; exact f1) (by rw [← hβ, βw]; linarith))
    rw [hinn, bd_perm hperm]
    have hKC : cyc (c u) (M ++ c w :: [c v]) = pe (c u) (M ++ [c w]) ++ pe (c w) ([c v] ++ [c u]) := by
      rw [cyc, List.append_assoc, List.cons_append, pe_append]
    have k1 : cyc (c u) (M ++ [c w]) = pe (c u) (M ++ [c w]) ++ [(c w, c u)] := by
      rw [cyc, List.append_assoc, List.singleton_append, pe_append]; rfl
    have m2 : ∀ e ∈ pe (c w) ([c v] ++ [c u]), e ∈ cyc (c u) (M ++ c w :: [c v]) := fun e he => by
      rw [hKC]; exact List.mem_append_right _ he
    have vz : ∀ x, x = c u ∨ x = c w → ∀ e ∈ cyc (c u) (M ++ c w :: [c v]), x ∈ seg e → x = e.1 ∨ x = e.2 :=
      fun x hx e he hxe => hS'.vertex (by rcases hx with rfl | rfl <;> simp) he hxe
    have two : ∀ x ∈ bd (pe (c w) ([c v] ++ [c u])), x ∈ seg (c v, c u) ∨ x ∈ seg (c w, c v) := by
      intro x hx
      have e : pe (c w) ([c v] ++ [c u]) = [(c w, c v), (c v, c u)] := rfl
      rw [e, bd_cons, bd_cons, bd_nil, Set.union_empty] at hx
      exact hx.symm
    refine cut hS' hM (by simp) chord ?_ ?_ (IH u _ (by simp) ?_) (IH w _ ?_ ?_)
    · rintro x ⟨e, he, hx⟩ xu xw
      have e' : cyc (c w) ([c v] ++ [c u]) = tri (c w) (c v) (c u) := rfl
      rw [e']
      refine par_tri_out hD ?_
      by_contra hc
      rw [not_or, not_or, not_lt, not_lt, not_lt] at hc
      exact (key e he x hx hc.1 hc.2.1 hc.2.2).elim xu xw
    · have hop := open_path (K := cyc (c u) (M ++ [c w])) (cl_cyc _ _) (v := c w) (z := c u) (u := c v) []
        (by simpa using vu.symm) (by simpa using vw.symm) uw.symm (fun e he h => vz _ (.inl rfl) e (m2 e he) h)
        (fun e he h => vz _ (.inr rfl) e (m2 e he) h) (fun x hx xw xu hx' => by
          rw [k1, bd_append, bd_cons, bd_nil, Set.union_empty, seg_swap] at hx'
          rcases hx' with ⟨e, he, hx'⟩ | hx'
          · exact (side e he x hx' (two x hx)).elim xu xw
          · have : x ∈ bd (cyc (c u) (M ++ c w :: [c v])) := by rw [hKC, bd_append]; exact .inr hx
            exact (chord x hx' this).elim xu xw)
      intro x hx xu xw
      rw [hop x hx xw xu]
      refine par_half (cl_cyc _ _) (g := g) fun e he => ?_
      have h1 := pe_ends he
      have hsub : ∀ x, x ∈ c u :: ((M ++ [c w]) ++ [c u]) → x ∈ c u :: (M ++ [c w]) := by
        intro x hx; simp only [List.mem_cons, List.mem_append, List.not_mem_nil, or_false] at hx ⊢; tauto
      exact ⟨hg _ (hsub _ h1.1), hg _ (hsub _ (List.mem_cons_of_mem _ h1.2))⟩
    · intro x hx
      simp only [List.mem_append, List.mem_cons, List.not_mem_nil, or_false] at hx
      rcases hx with hx | rfl
      exacts [lat x hx, ⟨_, rfl⟩]
    · have := List.length_pos_iff.2 hM
      simp; omega
    · intro x hx
      simp only [List.mem_append, List.mem_cons, List.not_mem_nil, or_false] at hx
      rcases hx with rfl | rfl
      exacts [⟨_, rfl⟩, ⟨_, rfl⟩]

/-- The theorem for lists of vertices. -/
theorem pick_list (n : ℕ) : ∀ (a : ℤ × ℤ) (l : List Pt), l.length = n → (∀ x ∈ l, x ∈ Set.range c) → Simp (c a) l →
    IsPick (inn (cyc (c a) l)) (bd (cyc (c a) l)) := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    intro a l hl lat hS
    classical
    -- a direction that separates the vertices
    let V := (c a :: l).toFinset
    obtain ⟨ε, hε⟩ := Infinite.exists_notMem_finset ((V ×ˢ V).image fun x => -((x.1.1 - x.2.1) / (x.1.2 - x.2.2)))
    let g : Pt := (1, ε)
    have sep : ∀ x ∈ V, ∀ y ∈ V, lin g x = lin g y → x = y := by
      intro x hx y hy h
      have h : (x.1 - y.1) + ε * (x.2 - y.2) = 0 := by simp only [lin, g] at h; linarith
      by_cases h2 : x.2 - y.2 = 0
      · rw [h2, mul_zero, add_zero] at h
        exact Prod.ext (sub_eq_zero.1 h) (sub_eq_zero.1 h2)
      · refine absurd (Finset.mem_image.2 ⟨(x, y), Finset.mem_product.2 ⟨hx, hy⟩, ?_⟩) hε
        simp only; field_simp; linarith
    obtain ⟨v, hv, hmin⟩ := Finset.exists_min_image V (lin g) ⟨c a, by simp [V]⟩
    have hlt : ∀ x ∈ c a :: l, x ≠ v → lin g v < lin g x := fun x hx hne =>
      lt_of_le_of_ne (hmin x (List.mem_toFinset.2 hx)) fun h => hne (sep v hv x (List.mem_toFinset.2 hx) h).symm
    have hv : v ∈ c a :: l := List.mem_toFinset.1 hv
    have lat' : ∀ x ∈ c a :: l, x ∈ Set.range c := fun x hx => by
      rcases List.mem_cons.1 hx with rfl | hx
      exacts [⟨_, rfl⟩, lat x hx]
    -- start at `v`
    obtain ⟨l', hp, hl', hS', hm⟩ : ∃ l', (cyc (c a) l).Perm (cyc v l') ∧ l'.length = n ∧ Simp v l' ∧ ∀ x ∈ l', x ∈ c a :: l := by
      rcases List.mem_cons.1 hv with rfl | hv
      · exact ⟨l, List.Perm.refl _, hl, hS, fun x hx => List.mem_cons_of_mem _ hx⟩
      · obtain ⟨A, B, rfl⟩ := List.append_of_mem hv
        refine ⟨B ++ c a :: A, cyc_rot _ _ _ _, ?_, hS.rot, fun x hx => ?_⟩
        · simp at hl ⊢; omega
        · simp only [List.mem_cons, List.mem_append] at hx ⊢; tauto
    have hinn : inn (cyc (c a) l) = inn (cyc v l') := by
      ext x; simp only [inn, Set.mem_setOf_eq, bd_perm hp, par_perm hp]
    rw [hinn, bd_perm hp]
    obtain ⟨v, rfl⟩ := lat' v hv
    obtain ⟨u, l₁, rfl⟩ : ∃ u l₁, l' = u :: l₁ := List.exists_cons_of_ne_nil fun h => by have := hS'.len; rw [h] at this; simp at this
    obtain ⟨M, w, rfl⟩ : ∃ M w, l₁ = M ++ [w] := by
      rcases List.eq_nil_or_concat l₁ with h | ⟨M, w, h⟩
      · have := hS'.len; rw [h] at this; simp at this
      · exact ⟨M, w, by simpa using h⟩
    obtain ⟨u, rfl⟩ := lat' u (hm u (by simp))
    obtain ⟨w, rfl⟩ := lat' w (hm w (by simp))
    refine step (g := g) (fun x hx => lat' x (hm x (by simp [hx]))) hS' (fun x hx => hlt x (hm x hx) ?_) fun b l hb => ih l.length ?_ b l rfl
    · rintro rfl
      exact (List.nodup_cons.1 hS'.nodup).1 hx
    · simp at hl'; omega

/-! ### The theorem -/

/-- The closed polygon with the vertices `p 0, p 1, …` (in this order) is simple: the vertices are different, and two different
edges have no common points apart from common ends. -/
structure IsSimplePolygon {n : ℕ} [NeZero n] (p : Fin n → ℝ × ℝ) : Prop where
  three_le : 3 ≤ n
  injective : Function.Injective p
  inter : ∀ i j, i ≠ j → segment ℝ (p i) (p (i + 1)) ∩ segment ℝ (p j) (p (j + 1)) ⊆ {p i, p (i + 1)} ∩ {p j, p (j + 1)}

/-- The polygon itself: the union of its edges. -/
def boundary {n : ℕ} [NeZero n] (p : Fin n → ℝ × ℝ) : Set (ℝ × ℝ) := ⋃ i, segment ℝ (p i) (p (i + 1))

open Classical in
/-- The interior of a polygon, by the even-odd rule: the points not on the polygon for which the horizontal ray to the right
crosses an odd number of edges. (An edge contains its lower, but not its upper end, see `Crosses`.) -/
def interior {n : ℕ} [NeZero n] (p : Fin n → ℝ × ℝ) : Set (ℝ × ℝ) :=
  {x | x ∉ boundary p ∧ Odd (Finset.univ.filter fun i => Crosses (p i, p (i + 1)) x).card}

theorem pe_getElem (a : Pt) (l : List Pt) : (pe a l).length = l.length ∧
    ∀ i (h : i < (pe a l).length) (h' : i < l.length), (pe a l)[i] = ((a :: l)[i]'(by simp; omega), l[i]) := by
  induction l generalizing a with
  | nil => simp [pe]
  | cons b l ih =>
    refine ⟨by simp [pe_cons, (ih b).1], fun i h h' => ?_⟩
    cases i with
    | zero => rfl
    | succ i => simp only [pe_cons, List.getElem_cons_succ]; exact (ih b).2 i _ _

theorem edges_eq {n : ℕ} [NeZero n] (p : Fin n → Pt) : ∃ l, List.ofFn p = p 0 :: l ∧
    cyc (p 0) l = List.ofFn fun i => (p i, p (i + 1)) := by
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by have := NeZero.ne n; omega⟩
  refine ⟨List.ofFn fun i : Fin m => p i.succ, by rw [List.ofFn_succ], ?_⟩
  obtain ⟨h1, h2⟩ := pe_getElem (p 0) ((List.ofFn fun i : Fin m => p i.succ) ++ [p 0])
  refine List.ext_getElem (by rw [cyc, h1]; simp) fun i h h' => ?_
  have hi : i < m + 1 := by simpa using h'
  refine (h2 i h (by simpa using hi)).trans ?_
  rw [List.getElem_ofFn]
  refine Prod.ext ?_ ?_
  · simp only
    cases i with
    | zero => rfl
    | succ i =>
      rw [List.getElem_cons_succ, List.getElem_append_left (by simp; omega), List.getElem_ofFn]; rfl
  · simp only
    rcases Nat.lt_or_ge i m with h3 | h3
    · rw [List.getElem_append_left (by simpa using h3), List.getElem_ofFn]
      congr 1
      ext; rw [Fin.val_add_one_of_lt (by rw [Fin.lt_def]; simpa using h3)]; rfl
    · obtain rfl : i = m := by omega
      rw [List.getElem_append_right (by simp)]
      simp only [List.length_ofFn, Nat.sub_self, List.getElem_cons_zero]
      congr 1
      exact (Fin.last_add_one i).symm

theorem edges_sets {n : ℕ} [NeZero n] (p : Fin n → Pt) : ∃ l, List.ofFn p = p 0 :: l ∧
    (cyc (p 0) l = List.ofFn fun i => (p i, p (i + 1))) ∧ bd (cyc (p 0) l) = boundary p ∧ inn (cyc (p 0) l) = interior p := by
  classical
  obtain ⟨l, h1, h2⟩ := edges_eq p
  have hbd : bd (cyc (p 0) l) = boundary p := by
    rw [h2]; ext x
    simp only [bd, boundary, List.mem_ofFn, Set.mem_setOf_eq, Set.mem_iUnion, exists_exists_eq_and]; rfl
  refine ⟨l, h1, h2, hbd, ?_⟩
  ext x
  simp only [inn, interior, Set.mem_setOf_eq, hbd]
  refine and_congr_right fun _ => ?_
  rw [h2, par, List.map_ofFn, List.sum_ofFn, ← ZMod.natCast_eq_one_iff_odd, Finset.card_filter]
  push_cast
  simp only [Function.comp, cr]

/-- The interior is a union of connected components of the complement of the polygon: a connected set that does not meet the
polygon and has a point in the interior is contained in the interior. -/
theorem subset_interior {n : ℕ} [NeZero n] (p : Fin n → ℝ × ℝ) {S : Set (ℝ × ℝ)} (hS : IsPreconnected S)
    (h : Disjoint S (boundary p)) {x : ℝ × ℝ} (hx : x ∈ S) (hx' : x ∈ interior p) : S ⊆ interior p := by
  obtain ⟨l, -, -, hbd, hinn⟩ := edges_sets p
  rw [← hinn] at hx' ⊢
  rw [← hbd] at h
  have h1 : ∀ y ∈ S, y ∉ bd (cyc (p 0) l) := fun y hy => Set.disjoint_left.1 h hy
  exact fun y hy => ⟨h1 y hy, (par_const (cl_cyc _ _) hS h1 hy hx).trans hx'.2⟩

/-- Points that a line separates from the polygon are not in the interior. In particular the interior is contained in the
convex hull of the polygon. -/
theorem notMem_interior {n : ℕ} [NeZero n] (p : Fin n → ℝ × ℝ) {a b : ℝ} {x : ℝ × ℝ}
    (h : ∀ i, a * x.1 + b * x.2 < a * (p i).1 + b * (p i).2) : x ∉ interior p := by
  obtain ⟨l, -, h2, -, hinn⟩ := edges_sets p
  rw [← hinn]
  intro hx
  have := par_half (cl_cyc (p 0) l) (g := (a, b)) (x := x) fun e he => by
    rw [h2, List.mem_ofFn] at he
    obtain ⟨i, rfl⟩ := he
    exact ⟨h i, h (i + 1)⟩
  rw [hx.2] at this; exact absurd this (by decide)

/-- Q646523, **Pick's theorem**: let `p 0, …, p (n-1)` be points with integer coordinates that are the consecutive vertices of a
simple closed polygon. Then there are finitely many lattice points in the interior and on the boundary, and the area of the
interior is `I + B / 2 - 1`, where `I` and `B` are the numbers of lattice points in the interior and on the boundary. -/
theorem pick {n : ℕ} [NeZero n] (p : Fin n → ℤ × ℤ) (hp : IsSimplePolygon fun i => ((p i).1, (p i).2)) :
    let I : Set (ℤ × ℤ) := {z | ((z.1 : ℝ), (z.2 : ℝ)) ∈ interior fun i => (((p i).1 : ℝ), ((p i).2 : ℝ))}
    let B : Set (ℤ × ℤ) := {z | ((z.1 : ℝ), (z.2 : ℝ)) ∈ boundary fun i => (((p i).1 : ℝ), ((p i).2 : ℝ))}
    I.Finite ∧ B.Finite ∧
      volume (interior fun i => (((p i).1 : ℝ), ((p i).2 : ℝ))) = ENNReal.ofReal (I.ncard + B.ncard / 2 - 1) := by
  obtain ⟨l, h1, h2, hbd, hinn⟩ := edges_sets fun i => c (p i)
  have hS : Simp (c (p 0)) l := by
    refine ⟨?_, ?_, ?_⟩
    · rw [← h1]; exact List.nodup_ofFn.2 hp.injective
    · have := congrArg List.length h1
      have := hp.three_le
      simp at *; omega
    · rw [h2, List.pairwise_ofFn]
      intro i j hij x hx hx'
      have := hp.inter i j hij.ne ⟨hx, hx'⟩
      exact this
  have lat : ∀ x ∈ l, x ∈ Set.range c := fun x hx => by
    have : x ∈ List.ofFn fun i => c (p i) := by rw [h1]; exact List.mem_cons_of_mem _ hx
    obtain ⟨i, rfl⟩ := List.mem_ofFn.1 this
    exact ⟨_, rfl⟩
  obtain ⟨f1, f2, f3, f4⟩ := pick_list _ (p 0) l rfl lat hS
  rw [hinn] at f1 f3 f4
  rw [hbd] at f2 f4
  change _ ∧ _ ∧ volume (interior fun i => c (p i)) = _
  refine ⟨f1, f2, ?_⟩
  rw [← ENNReal.ofReal_toReal f3, f4]; rfl

end Thousand.Pick
