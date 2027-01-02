import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.Analysis.InnerProductSpace.Dual
import Mathlib.Tactic

/-! # Bang's theorem on planks -/

namespace Thousand.Plank

open Finset RealInnerProductSpace

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- The width of the set `K` in the direction of the unit vector `v`: the distance of the two supporting hyperplanes that are orthogonal to `v`. -/
noncomputable def width (K : Set E) (v : E) : ℝ := sSup ((fun x => ⟪v, x⟫) '' K) - sInf ((fun x => ⟪v, x⟫) '' K)

/-- The minimal width of `K`, over all directions. -/
noncomputable def minWidth (K : Set E) : ℝ := ⨅ v : Metric.sphere (0 : E) 1, width K v

/-- The plank between the two parallel hyperplanes `⟪u, x⟫ = a` and `⟪u, x⟫ = b`, where `u` is a unit vector; its width is `b - a`. -/
def plank (u : E) (a b : ℝ) : Set E := {x | a ≤ ⟪u, x⟫ ∧ ⟪u, x⟫ ≤ b}

/-- `K` has at least the width `w` in every direction. -/
def Wide (K : Set E) (w : ℝ) : Prop := ∀ v : E, ‖v‖ = 1 → ∃ x ∈ K, ∃ y ∈ K, w ≤ ⟪v, x⟫ - ⟪v, y⟫

theorem wide_of_minWidth {K : Set E} (hK : IsCompact K) (hne : K.Nonempty) : Wide K (minWidth K) := by
  intro v hv
  have hc : ContinuousOn (fun x => ⟪v, x⟫) K := by fun_prop
  have hi := hK.image_of_continuousOn hc
  obtain ⟨x, hx, hx'⟩ := hi.sSup_mem (hne.image _)
  obtain ⟨y, hy, hy'⟩ := hi.sInf_mem (hne.image _)
  refine ⟨x, hx, y, hy, ?_⟩
  have h1 : minWidth K ≤ width K v := by
    refine ciInf_le (f := fun v : Metric.sphere (0 : E) 1 => width K v) ⟨0, ?_⟩ ⟨v, by simpa using hv⟩
    rintro _ ⟨w, rfl⟩
    have hi := hK.image_of_continuousOn (show ContinuousOn (fun x => ⟪(w : E), x⟫) K by fun_prop)
    exact sub_nonneg.2 (csInf_le_csSup (hne.image _) hi.bddBelow hi.bddAbove)
  simp only [] at hx' hy'
  rw [hx', hy']; exact h1

variable [CompleteSpace E]

/-- In every direction there is a chord whose length is the lower bound of the width. -/
theorem exists_chord {K : Set E} (hK : IsCompact K) (hc : Convex ℝ K) {w : ℝ} (hw : 0 < w) (h : Wide K w) {u : E} (hu : ‖u‖ = 1) :
    ∃ a ∈ K, a + w • u ∈ K := by
  by_contra hcon
  push Not at hcon
  have hd : Disjoint K ((fun x => x + -(w • u)) '' K) := by
    rw [Set.disjoint_left]
    rintro x hx ⟨y, hy, rfl⟩
    exact hcon _ hx (by simpa using hy)
  have hK2 : IsCompact ((fun x => x + -(w • u)) '' K) := hK.image (by fun_prop)
  have hc2 : Convex ℝ ((fun x => x + -(w • u)) '' K) := by
    have := hc.translate (-(w • u)); simpa [add_comm] using this
  obtain ⟨f, s, t, h1, hst, h2⟩ := geometric_hahn_banach_compact_closed hc hK hc2 hK2.isClosed hd
  have hne : K.Nonempty := by obtain ⟨x, hx, -⟩ := h u hu; exact ⟨x, hx⟩
  obtain ⟨z, hz⟩ := hne
  have h3 : ∀ x ∈ K, ∀ y ∈ K, f x - f y < -(w * f u) := by
    intro x hx y hy
    have a := h1 x hx; have b := h2 _ ⟨y, hy, rfl⟩
    simp only [map_add, map_neg, map_smul, smul_eq_mul] at b
    linarith
  have hfu : f u < 0 := by have := h3 z hz z hz; nlinarith
  have hf0 : f ≠ 0 := by rintro rfl; simp at hfu
  let g := (InnerProductSpace.toDual ℝ E).symm f
  have hg : ∀ x, ⟪g, x⟫ = f x := fun x => InnerProductSpace.toDual_symm_apply
  have hg0 : 0 < ‖g‖ := norm_pos_iff.2 fun h => hf0 (by ext x; rw [← hg, h]; simp)
  have hbd : -f u ≤ ‖g‖ := by have := abs_real_inner_le_norm g u; rw [hu, mul_one, hg] at this; exact (neg_le_abs _).trans this
  obtain ⟨x, hx, y, hy, hxy⟩ := h (‖g‖⁻¹ • g) (by rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ hg0.ne'])
  rw [real_inner_smul_left, real_inner_smul_left, hg, hg, ← mul_sub, inv_mul_eq_div, le_div_iff₀ hg0] at hxy
  have := h3 x hx y hy
  nlinarith

/-- The points that stay in `K` when they are moved by `v` and by `-v`. -/
def shrink (K : Set E) (v : E) : Set E := {x | x + v ∈ K ∧ x - v ∈ K}

theorem shrink_wide {K : Set E} (hK : IsCompact K) (hc : Convex ℝ K) {w h : ℝ} (hh : 0 < h) (hw : 2 * h < w) (hKw : Wide K w) {u : E} (hu : ‖u‖ = 1) :
    IsCompact (shrink K (h • u)) ∧ Convex ℝ (shrink K (h • u)) ∧ Wide (shrink K (h • u)) (w - 2 * h) := by
  have hw0 : 0 < w := by linarith
  refine ⟨?_, ?_, fun v hv => ?_⟩
  · have h1 : IsCompact ((fun x => x - h • u) '' K) := hK.image (by fun_prop)
    have h2 : IsClosed {x | x - h • u ∈ K} := hK.isClosed.preimage (by fun_prop)
    convert h1.inter_right h2 using 1
    ext x
    simp only [shrink, Set.mem_setOf_eq, Set.mem_inter_iff, Set.mem_image]
    refine and_congr_left fun _ => ⟨fun h => ⟨_, h, by abel⟩, ?_⟩
    rintro ⟨y, hy, rfl⟩; simpa using hy
  · rintro x ⟨hx1, hx2⟩ y ⟨hy1, hy2⟩ s t hs ht hst
    constructor
    · have := hc hx1 hy1 hs ht hst
      have e : s • (x + h • u) + t • (y + h • u) = s • x + t • y + (s + t) • h • u := by module
      rwa [e, hst, one_smul] at this
    · have := hc hx2 hy2 hs ht hst
      have e : s • (x - h • u) + t • (y - h • u) = s • x + t • y - (s + t) • h • u := by module
      rwa [e, hst, one_smul] at this
  · obtain ⟨a, ha, hb⟩ := exists_chord hK hc hw0 hKw hu
    obtain ⟨x, hx, y, hy, hxy⟩ := hKw v hv
    have ht0 : 0 ≤ 2 * h / w := by positivity
    have ht1 : 0 ≤ 1 - 2 * h / w := by rw [sub_nonneg, div_le_one hw0]; exact hw.le
    have key : ∀ z ∈ K, (1 - 2 * h / w) • z + (2 * h / w) • a + h • u ∈ shrink K (h • u) := by
      intro z hz
      constructor
      · have := hc hz hb ht1 ht0 (by ring)
        convert this using 1
        have e : (2 * h / w) • (a + w • u) = (2 * h / w) • a + (2 * h) • u := by rw [smul_add, smul_smul, div_mul_cancel₀ _ hw0.ne']
        rw [e]; module
      · have := hc hz ha ht1 ht0 (by ring)
        convert this using 1; module
    refine ⟨_, key x hx, _, key y hy, ?_⟩
    simp only [inner_add_right, inner_smul_right]
    have h1 := mul_le_mul_of_nonneg_left hxy ht1
    have e : (1 - 2 * h / w) * w = w - 2 * h := by field_simp
    rw [e] at h1; linarith

/-- If the sum of the lengths is smaller than the width, then some translate of all the points `∑ ± h i • u i` is contained in `K`. -/
theorem exists_translate {ι : Type*} [DecidableEq ι] (u : ι → E) (h : ι → ℝ) (hu : ∀ i, ‖u i‖ = 1) (hh : ∀ i, 0 < h i) (s : Finset ι) :
    ∀ (K : Set E) (w : ℝ), IsCompact K → Convex ℝ K → K.Nonempty → Wide K w → ∑ i ∈ s, 2 * h i < w →
      ∃ x, ∀ ε : ι → ℝ, (∀ i, ε i = 1 ∨ ε i = -1) → x + ∑ i ∈ s, (ε i * h i) • u i ∈ K := by
  induction s using Finset.induction_on with
  | empty => intro K w _ _ ⟨x, hx⟩ _ _; exact ⟨x, fun _ _ => by simpa using hx⟩
  | insert a s ha ih =>
    intro K w hK hc _ hw hs
    rw [sum_insert ha] at hs
    have hp : 0 ≤ ∑ i ∈ s, 2 * h i := sum_nonneg fun i _ => by linarith [hh i]
    obtain ⟨h1, h2, h3⟩ := shrink_wide hK hc (hh a) (by linarith) hw (hu a)
    have hne : (shrink K (h a • u a)).Nonempty := by obtain ⟨x, hx, -⟩ := h3 (u a) (hu a); exact ⟨x, hx⟩
    obtain ⟨x, hx⟩ := ih _ _ h1 h2 hne h3 (by linarith)
    refine ⟨x, fun ε hε => ?_⟩
    rw [sum_insert ha]
    obtain ⟨p, q⟩ := hx ε hε
    rcases hε a with e | e
    · rw [e, one_mul]; convert p using 1; abel
    · rw [e]; convert q using 1; rw [neg_one_mul, neg_smul]; abel

omit [CompleteSpace E] in
/-- Bang's lemma: some choice of signs gives a point outside of all the planks. -/
theorem exists_signs {ι : Type*} [DecidableEq ι] (u : ι → E) (h m : ι → ℝ) (hu : ∀ i, ‖u i‖ = 1) (hh : ∀ i, 0 < h i) (s : Finset ι) :
    ∃ ε : ι → ℝ, (∀ i, ε i = 1 ∨ ε i = -1) ∧ ∀ k ∈ s, h k ≤ |⟪u k, ∑ i ∈ s, (ε i * h i) • u i⟫ - m k| := by
  let z : Finset ι → E := fun T => ∑ i ∈ s, ((if i ∈ T then (1 : ℝ) else -1) * h i) • u i
  let Φ : Finset ι → ℝ := fun T => ⟪z T, z T⟫ - 2 * ∑ i ∈ s, (if i ∈ T then (1 : ℝ) else -1) * h i * m i
  obtain ⟨T, hTm, hT⟩ := exists_max_image s.powerset Φ ⟨∅, by simp⟩
  refine ⟨fun i => if i ∈ T then 1 else -1, fun i => by by_cases h : i ∈ T <;> simp [h], fun k hk => ?_⟩
  change h k ≤ |⟪u k, z T⟫ - m k|
  -- change the sign of `k`
  have flip : ∀ e : ℝ, ∀ T' ∈ s.powerset, (∀ i ∈ s, (if i ∈ T' then (1 : ℝ) else -1) = (if i ∈ T then (1 : ℝ) else -1) + if i = k then e else 0) →
      0 ≤ -(2 * e * h k * ⟪u k, z T⟫ + e ^ 2 * h k ^ 2) + 2 * (e * h k * m k) := by
    intro e T' hT' he
    have h1 : z T' = z T + (e * h k) • u k := by
      simp only [z]
      rw [sum_congr rfl fun i hi => by rw [he i hi, add_mul, add_smul], sum_add_distrib]
      congr 1
      rw [sum_eq_single k (fun i _ hi => by simp [hi]) (fun h => absurd hk h)]; simp
    have h2 : ∑ i ∈ s, (if i ∈ T' then (1 : ℝ) else -1) * h i * m i = ∑ i ∈ s, (if i ∈ T then (1 : ℝ) else -1) * h i * m i + e * h k * m k := by
      rw [sum_congr rfl fun i hi => by rw [he i hi, add_mul, add_mul], sum_add_distrib]
      congr 1
      rw [sum_eq_single k (fun i _ hi => by simp [hi]) (fun h => absurd hk h)]; simp
    have h3 := hT T' hT'
    simp only [Φ] at h3
    rw [h1, h2] at h3
    have h4 : ⟪z T + (e * h k) • u k, z T + (e * h k) • u k⟫ = ⟪z T, z T⟫ + (2 * e * h k * ⟪u k, z T⟫ + e ^ 2 * h k ^ 2) := by
      rw [inner_add_left, inner_add_right, inner_add_right, real_inner_smul_left, real_inner_smul_right, real_inner_smul_left, real_inner_smul_right, real_inner_comm (u k) (z T), real_inner_self_eq_norm_sq (u k), hu k]
      ring
    rw [h4] at h3; linarith
  have hhk := hh k
  by_cases hkT : k ∈ T
  · have := flip (-2) (T.erase k) (mem_powerset.2 ((erase_subset _ _).trans (mem_powerset.1 hTm))) (fun i _ => by
        by_cases hi : i = k
        · subst hi; simp [hkT]; norm_num
        · simp [hi])
    refine le_trans ?_ (le_abs_self _)
    nlinarith
  · have hTs' : insert k (T ∩ s) ∈ s.powerset := by rw [mem_powerset, insert_subset_iff]; exact ⟨hk, inter_subset_right⟩
    have := flip 2 _ hTs' (fun i hi' => by
        by_cases hi : i = k
        · subst hi; simp [hkT]; norm_num
        · simp [hi, hi'])
    refine le_trans ?_ (neg_le_abs _)
    nlinarith

/-- Q7686760, **Bang's theorem** (the plank theorem, Tarski's plank problem): if a nonempty compact convex set `K` in a Euclidean space is covered by finitely many planks, that is, by the regions between two parallel hyperplanes, then the sum of the widths of the planks
is at least the minimal width of `K`. -/
theorem bang {ι : Type*} (s : Finset ι) (u : ι → E) (a b : ι → ℝ) (hu : ∀ i ∈ s, ‖u i‖ = 1) (hab : ∀ i ∈ s, a i ≤ b i) {K : Set E} (hK : IsCompact K) (hc : Convex ℝ K) (hne : K.Nonempty)
    (hcov : K ⊆ ⋃ i ∈ s, plank (u i) (a i) (b i)) : minWidth K ≤ ∑ i ∈ s, (b i - a i) := by
  classical
  by_contra hlt
  push Not at hlt
  set gap := minWidth K - ∑ i ∈ s, (b i - a i) with hgap
  have hg : 0 < gap := by linarith
  let δ : ℝ := gap / (4 * (s.card + 1))
  have hδ : 0 < δ := by positivity
  let h : s → ℝ := fun i => (b i - a i) / 2 + δ
  have hh : ∀ i, 0 < h i := fun i => by have := hab i i.2; simp only [h]; linarith
  have hu' : ∀ i : s, ‖u i‖ = 1 := fun i => hu i i.2
  have hsum : ∑ i ∈ (univ : Finset s), 2 * h i < minWidth K := by
    have e : ∑ i ∈ (univ : Finset s), 2 * h i = ∑ i ∈ s, (b i - a i + 2 * δ) := by
      rw [← sum_coe_sort s fun i => b i - a i + 2 * δ]; exact sum_congr rfl fun i _ => by simp only [h]; ring
    rw [e, sum_add_distrib, sum_const, nsmul_eq_mul]
    have : (s.card : ℝ) * (2 * δ) < gap := by
      have h1 : 4 * (s.card + 1 : ℝ) * δ = gap := by simp only [δ]; field_simp
      have h2 : (0 : ℝ) ≤ s.card := Nat.cast_nonneg _
      nlinarith
    linarith
  obtain ⟨x, hx⟩ := exists_translate (fun i : s => u i) h hu' hh univ K _ hK hc hne (wide_of_minWidth hK hne) hsum
  obtain ⟨ε, hε, hz⟩ := exists_signs (fun i : s => u i) h (fun i => (a i + b i) / 2 - ⟪u i, x⟫) hu' hh univ
  obtain ⟨i, hi, hp⟩ := Set.mem_iUnion₂.1 (hcov (hx ε hε))
  have h1 := hz ⟨i, hi⟩ (mem_univ _)
  simp only [plank, Set.mem_setOf_eq, inner_add_right] at hp
  simp only [h] at h1
  set y := ⟪u i, ∑ i : s, (ε i * ((b i - a i) / 2 + δ)) • u i⟫
  have h2 : |y - ((a i + b i) / 2 - ⟪u i, x⟫)| ≤ (b i - a i) / 2 := by rw [abs_le]; constructor <;> linarith [hp.1, hp.2]
  linarith

end Thousand.Plank
