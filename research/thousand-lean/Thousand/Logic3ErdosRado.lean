import Mathlib.SetTheory.Cardinal.Pigeonhole
import Mathlib.SetTheory.Cardinal.Continuum
import Mathlib.Tactic

/-! # The Erdős–Rado theorem -/

open Cardinal Set

universe u

namespace Thousand.Logic3ErdosRado

/-- The iterated exponential: `exp 0 κ = κ` and `exp (r + 1) κ = 2 ^ exp r κ`. -/
noncomputable def exp : ℕ → Cardinal.{u} → Cardinal.{u}
  | 0, κ => κ
  | r + 1, κ => 2 ^ exp r κ

theorem aleph0_le_exp {κ : Cardinal.{u}} (h : ℵ₀ ≤ κ) : ∀ r, ℵ₀ ≤ exp r κ
  | 0 => h
  | r + 1 => (aleph0_le_exp h r).trans (cantor _).le

theorem le_exp (κ : Cardinal.{u}) : ∀ r, κ ≤ exp r κ
  | 0 => le_rfl
  | r + 1 => (le_exp κ r).trans (cantor _).le

/-- Recursion on a well-ordered type with a step that only looks at earlier values. -/
theorem exists_rec {W V : Type*} [LinearOrder W] [WellFoundedLT W] [Nonempty V] (p : W → (W → V) → V)
    (hp : ∀ a g g', (∀ b < a, g b = g' b) → p a g = p a g') : ∃ w : W → V, ∀ a, w a = p a w := by
  classical
  let w : W → V := wellFounded_lt.fix fun a g => p a fun b => if h : b < a then g b h else Classical.arbitrary V
  refine ⟨w, fun a => ?_⟩
  have h1 : w a = p a fun b => if _ : b < a then w b else Classical.arbitrary V := wellFounded_lt.fix_eq _ a
  rw [h1]
  exact hp _ _ _ fun b hb => dif_pos hb

theorem mk_finset_le (α : Type u) : #(Finset α) ≤ max ℵ₀ #α := by
  classical
  exact (mk_le_of_surjective (f := fun l : List α => l.toFinset) List.toFinset_surjective).trans (mk_list_le_max α)

section step

variable {V K W : Type u} [LinearOrder W] [WellFoundedLT W]

/-- `x` is a new vertex and it has the colours `t`. -/
def Good [DecidableEq V] (f : Finset V → K) (a : W) (t : Finset W → K) (g : W → V) (x : V) : Prop :=
  (∀ b < a, g b ≠ x) ∧ ∀ s : Finset W, (∀ b ∈ s, b < a) → f (insert x (s.image g)) = t s

theorem good_congr [DecidableEq V] (f : Finset V → K) {a : W} {t t' : Finset W → K} {g g' : W → V}
    (hg : ∀ b < a, g b = g' b) (ht : ∀ s : Finset W, (∀ b ∈ s, b < a) → t s = t' s) :
    Good f a t g = Good f a t' g' := by
  funext x
  have h1 (s : Finset W) (hs : ∀ b ∈ s, b < a) : s.image g = s.image g' :=
    Finset.image_congr fun b hb => hg b (hs b hb)
  refine propext (and_congr (forall₂_congr fun b hb => by rw [hg b hb]) (forall₂_congr fun s hs => ?_))
  rw [h1 s hs, ht s hs]

open Classical in
/-- A chosen vertex with the given colours. -/
noncomputable def pick (v₀ : V) (P : V → Prop) : V := if h : ∃ x, P x then h.choose else v₀

theorem pick_spec (v₀ : V) {P : V → Prop} (h : ∃ x, P x) : P (pick v₀ P) := by
  rw [pick, dif_pos h]; exact h.choose_spec

/-- An end-homogeneous sequence of length `λ⁺` in a set with more than `2 ^ λ` elements. -/
theorem exists_sequence [DecidableEq V] {l : Cardinal.{u}} (hl : ℵ₀ ≤ l) (hK : #K ≤ l) (hV : 2 ^ l < #V)
    (hW : #W = Order.succ l) (hIio : ∀ a : W, #(Iio a) ≤ l) (f : Finset V → K) :
    ∃ (w : W → V) (u : V), Function.Injective w ∧ ∀ a (s : Finset W), (∀ b ∈ s, b < a) →
      f (insert (w a) (s.image w)) = f (insert u (s.image w)) := by
  classical
  have hne : Nonempty V := by
    rw [← mk_ne_zero_iff]; exact (bot_le.trans_lt hV).ne'
  let v₀ : V := Classical.arbitrary V
  let k₀ : K := f ∅
  have hΦ (t : W → Finset W → K) : ∃ w : W → V, ∀ a, w a = pick v₀ (Good f a (t a) w) :=
    exists_rec (fun a w => pick v₀ (Good f a (t a) w)) fun a g g' h => by
      simp only [good_congr f h fun _ _ => rfl]
  choose Φ hΦ using hΦ
  -- `Φ t a` depends only on a small part of `t`
  have hloc (t t' : W → Finset W → K) (a : W)
      (h : ∀ b ≤ a, ∀ s : Finset W, (∀ c ∈ s, c < b) → t b s = t' b s) : Φ t a = Φ t' a := by
    revert h
    refine WellFoundedLT.induction (motive := fun a => (∀ b ≤ a, ∀ s : Finset W, (∀ c ∈ s, c < b) →
      t b s = t' b s) → Φ t a = Φ t' a) a fun a ih h => ?_
    rw [hΦ t a, hΦ t' a, good_congr f (fun b hb => ih b hb fun c hc => h c (hc.trans hb.le)) (h a le_rfl)]
  let D := Σ a : W, ((Iic a × Finset (Iic a)) → K)
  let ext : D → W → Finset W → K := fun d b s =>
    if h : b ≤ d.1 then d.2 (⟨b, h⟩, s.subtype (· ∈ Iic d.1)) else k₀
  have hIic (a : W) : #(Iic a) ≤ l := by
    rw [← Iio_insert]
    exact (mk_insert_le).trans (add_le_of_le hl (hIio a) (one_le_aleph0.trans hl))
  have hD : #D ≤ 2 ^ l := by
    rw [mk_sigma]
    refine (sum_le_mk_mul_iSup _).trans (mul_le_of_le (hl.trans (cantor l).le) ?_ (ciSup_le' fun a => ?_))
    · rw [hW]; exact Order.succ_le_of_lt (cantor l)
    · have h1 : #(Iic a × Finset (Iic a)) ≤ l := by
        rw [mk_prod, lift_id, lift_id]
        exact mul_le_of_le hl (hIic a) ((mk_finset_le _).trans (max_le hl (hIic a)))
      have hK0 : #K ≠ 0 := mk_ne_zero_iff.2 ⟨k₀⟩
      calc #((Iic a × Finset (Iic a)) → K) = #K ^ #(Iic a × Finset (Iic a)) := by rw [power_def]
        _ ≤ l ^ l := (power_le_power_left hK0 h1).trans (power_le_power_right hK)
        _ = 2 ^ l := power_self_eq hl
  obtain ⟨u, hu⟩ : ∃ u, u ∉ range fun d : D => Φ (ext d) d.1 := by
    by_contra! h
    exact absurd ((mk_le_of_surjective (f := fun d : D => Φ (ext d) d.1) h).trans hD) (not_le.2 hV)
  have hu' (t a) : Φ t a ≠ u := by
    intro h
    refine hu ⟨⟨a, fun q => t q.1 (q.2.map (Function.Embedding.subtype _))⟩, ?_⟩
    rw [← h]
    refine hloc _ _ _ fun b hb s hs => ?_
    change (if h : b ≤ a then _ else _) = _
    rw [dif_pos hb]
    change t b _ = t b s
    congr 1
    rw [Finset.subtype_map]
    exact Finset.filter_true_of_mem fun c hc => (hs c hc).le.trans hb
  -- the sequence with the colours of `u`
  obtain ⟨w, hw⟩ := exists_rec (W := W) (V := V) (fun a w => pick v₀ (Good f a (fun s => f (insert u (s.image w))) w))
    fun a g g' h => by
      refine congrArg (pick v₀) (good_congr f h fun s hs => ?_)
      have h1 : s.image g = s.image g' := Finset.image_congr fun b hb => h b (hs b hb)
      rw [h1]
  have hwΦ (a) : w a = Φ (fun _ s => f (insert u (s.image w))) a := by
    refine WellFoundedLT.induction (motive := fun a => w a = Φ (fun _ s => f (insert u (s.image w))) a) a
      fun a ih => ?_
    rw [hw a, hΦ _ a, good_congr f ih fun _ _ => rfl]
  have hgood (a) : Good f a (fun s => f (insert u (s.image w))) w (w a) := by
    have h1 := pick_spec v₀ (P := Good f a (fun s => f (insert u (s.image w))) w)
      ⟨u, fun b _ => by rw [hwΦ b]; exact hu' _ _, fun _ _ => rfl⟩
    rw [← hw a] at h1
    exact h1
  refine ⟨w, u, fun a b hab => ?_, fun a s hs => (hgood a).2 s hs⟩
  by_contra hne
  rcases lt_or_gt_of_ne hne with h | h
  · exact (hgood b).1 a h hab
  · exact (hgood a).1 b h hab.symm

end step

theorem main (r : ℕ) {κ : Cardinal.{u}} (hκ : ℵ₀ ≤ κ) {K : Type u} (hK : #K ≤ κ) : ∀ {V : Type u}
    (_ : exp r κ < #V) (f : Finset V → K), ∃ (H : Set V) (c : K), #H = Order.succ κ ∧
      ∀ s : Finset V, (s : Set V) ⊆ H → s.card = r + 1 → f s = c := by
  classical
  induction r with
  | zero =>
    intro V hV f
    have hreg := isRegular_succ hκ
    obtain ⟨c, hc⟩ := infinite_pigeonhole_card (fun v => f {v}) (Order.succ κ) (Order.succ_le_of_lt hV)
      hreg.aleph0_le (by rw [hreg.cof_ord]; exact Order.lt_succ_of_le hK)
    obtain ⟨H, hH, hH'⟩ := le_mk_iff_exists_subset.1 hc
    refine ⟨H, c, hH', fun s hs h => ?_⟩
    obtain ⟨v, rfl⟩ := Finset.card_eq_one.1 h
    exact hH (hs (Finset.mem_coe.2 (Finset.mem_singleton_self v)))
  | succ r ih =>
    intro V hV f
    let W := (Order.succ (exp r κ)).ord.ToType
    have hW : #W = Order.succ (exp r κ) := mk_ord_toType _
    have hIio (a : W) : #(Iio a) ≤ exp r κ := by
      have := mk_Iio_lt a (by rw [mk_ord_toType, Ordinal.type_toType])
      rw [hW] at this
      exact Order.lt_succ_iff.1 this
    obtain ⟨w, u, hw, hwu⟩ := exists_sequence (aleph0_le_exp hκ r) (hK.trans (le_exp κ r)) hV hW hIio f
    obtain ⟨H, c, hH, hc⟩ := ih (V := W) (by rw [hW]; exact Order.lt_succ _) fun s => f (insert u (s.image w))
    refine ⟨w '' H, c, by rw [mk_image_eq hw, hH], fun s hs hcard => ?_⟩
    obtain ⟨s', hs', rfl⟩ := Finset.subset_set_image_iff.1 hs
    rw [Finset.card_image_of_injective _ hw] at hcard
    have hne : s'.Nonempty := Finset.card_pos.1 (by omega)
    have hmax := s'.max'_mem hne
    rw [← Finset.insert_erase hmax, Finset.image_insert,
      hwu _ _ fun b hb => lt_of_le_of_ne (s'.le_max' b (Finset.mem_of_mem_erase hb)) (Finset.ne_of_mem_erase hb)]
    exact hc _ (fun b hb => hs' (Finset.mem_of_mem_erase hb)) (by rw [Finset.card_erase_of_mem hmax]; omega)

/-- Q1366581, **Erdős–Rado theorem**: let `κ` be an infinite cardinal, `r` a natural number and `V` a set with more
than `exp r κ` elements, where `exp 0 κ = κ` and `exp (r + 1) κ = 2 ^ exp r κ`. If the subsets of `V` with `r + 1`
elements are coloured with at most `κ` colours, then there is a subset `H` of `V` of cardinality `κ⁺` all of whose
subsets with `r + 1` elements have the same colour. In the arrow notation: `(exp r κ)⁺ → (κ⁺)^(r+1)_κ`. -/
theorem erdos_rado (r : ℕ) {κ : Cardinal.{u}} (hκ : ℵ₀ ≤ κ) {K V : Type u} (hK : #K ≤ κ) (hV : exp r κ < #V)
    (f : {s : Finset V // s.card = r + 1} → K) :
    ∃ (H : Set V) (c : K), #H = Order.succ κ ∧ ∀ s, (s.1 : Set V) ⊆ H → f s = c := by
  classical
  haveI : Infinite V := infinite_iff.2 ((aleph0_le_exp hκ r).trans hV.le)
  obtain ⟨s₀, hs₀⟩ := Infinite.exists_subset_card_eq V (r + 1)
  obtain ⟨H, c, hH, hc⟩ := main r hκ hK hV fun s => if h : s.card = r + 1 then f ⟨s, h⟩ else f ⟨s₀, hs₀⟩
  refine ⟨H, c, hH, fun s hs => ?_⟩
  have := hc s.1 hs s.2
  rwa [dif_pos s.2] at this

/-- The case of pairs and countably many colours: `(2 ^ ℵ₀)⁺ → (ℵ₁)²_ℵ₀`. -/
theorem erdos_rado_pairs {K V : Type u} (hK : #K ≤ ℵ₀) (hV : 𝔠 < #V) (f : {s : Finset V // s.card = 2} → K) :
    ∃ (H : Set V) (c : K), #H = ℵ₁ ∧ ∀ s, (s.1 : Set V) ⊆ H → f s = c := by
  have := erdos_rado 1 le_rfl hK (by rw [exp, exp, Cardinal.two_power_aleph0]; exact hV) f
  rwa [succ_aleph0] at this

end Thousand.Logic3ErdosRado
