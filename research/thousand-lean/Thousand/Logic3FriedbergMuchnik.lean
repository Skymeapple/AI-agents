import Mathlib.Computability.TuringDegree
import Mathlib.Computability.RE
import Mathlib.Computability.PartrecCode
import Mathlib.Tactic

/-! # The Friedberg–Muchnik theorem -/

open Nat.Partrec Encodable Denumerable
open scoped Computability

namespace Thousand.Logic3FriedbergMuchnik

/-- The characteristic function of a set of natural numbers, as an oracle. -/
noncomputable def chi (B : Set ℕ) : ℕ →. ℕ := open Classical in fun n => Part.some (if n ∈ B then 1 else 0)

/-! ### The use principle -/

/-- The first `u` values of the characteristic function of `B`. -/
noncomputable def seg (B : Set ℕ) (u : ℕ) : List Bool := open Classical in (List.range u).map fun y => decide (y ∈ B)

theorem seg_get (B : Set ℕ) (u n : ℕ) (b : Bool) : (seg B u)[n]? = some b ↔ n < u ∧ (b = true ↔ n ∈ B) := by
  classical
  simp only [seg, List.getElem?_map, Option.map_eq_some_iff]
  constructor
  · rintro ⟨a, ha, rfl⟩
    obtain ⟨h, rfl⟩ := List.getElem?_eq_some_iff.1 ha
    simp at h ⊢
    exact h
  · rintro ⟨h, hb⟩
    exact ⟨n, by simp [h], by rw [Bool.eq_iff_iff, decide_eq_true_iff, hb]⟩

/-- `f` is computed from the finite parts of `B` by one partial recursive function. -/
def Good (B : Set ℕ) (f : ℕ →. ℕ) : Prop :=
  ∃ F : List Bool × ℕ →. ℕ, Partrec F ∧ (∀ u w, u ≤ w → ∀ n v, v ∈ F (seg B u, n) → v ∈ F (seg B w, n)) ∧
    ∀ n v, v ∈ f n ↔ ∃ u, v ∈ F (seg B u, n)

theorem good_of_partrec (B : Set ℕ) {f : ℕ →. ℕ} (hf : Nat.Partrec f) : Good B f :=
  ⟨fun p => f p.2, (Partrec.nat_iff.2 hf).comp Computable.snd, fun _ _ _ _ _ h => h, fun _ _ => ⟨fun h => ⟨0, h⟩, fun ⟨_, h⟩ => h⟩⟩

theorem good_oracle (B : Set ℕ) : Good B (chi B) := by
  classical
  have hF : Partrec fun p : List Bool × ℕ => (Part.ofOption (p.1[p.2]?.map fun b => bif b then 1 else 0) : Part ℕ) := by
    refine Computable.ofOption (Computable.option_map (Computable.list_getElem?.comp Computable.fst Computable.snd) ?_)
    exact (Computable.cond Computable.snd (Computable.const 1) (Computable.const 0)).to₂
  have h1 (u n v) : v ∈ (Part.ofOption ((seg B u)[n]?.map fun b => bif b then 1 else 0) : Part ℕ) ↔
      n < u ∧ v = if n ∈ B then 1 else 0 := by
    rw [Part.mem_ofOption, Option.mem_def, Option.map_eq_some_iff]
    constructor
    · rintro ⟨b, hb, rfl⟩
      have := (seg_get B u n b).1 hb
      refine ⟨this.1, ?_⟩
      by_cases h : n ∈ B
      · rw [this.2.2 h, if_pos h]; rfl
      · have : b = false := by rw [← Bool.not_eq_true]; exact fun h' => h (this.2.1 h')
        rw [this, if_neg h]; rfl
    · rintro ⟨hn, rfl⟩
      refine ⟨decide (n ∈ B), (seg_get B u n _).2 ⟨hn, by simp⟩, ?_⟩
      by_cases h : n ∈ B <;> simp [h]
  refine ⟨_, hF, fun u w huw n v h => ?_, fun n v => ?_⟩
  · have := (h1 u n v).1 h
    exact (h1 w n v).2 ⟨by omega, this.2⟩
  · constructor
    · intro h
      exact ⟨n + 1, (h1 _ _ _).2 ⟨by omega, Part.mem_some_iff.1 h⟩⟩
    · rintro ⟨u, h⟩
      exact Part.mem_some_iff.2 ((h1 _ _ _).1 h).2

theorem Good.pair {B : Set ℕ} {f h : ℕ →. ℕ} (hf : Good B f) (hh : Good B h) :
    Good B fun n => Nat.pair <$> f n <*> h n := by
  obtain ⟨F, hF, mF, eF⟩ := hf
  obtain ⟨H, hH, mH, eH⟩ := hh
  refine ⟨fun p => (F p).bind fun a => (H p).map fun b => Nat.pair a b, ?_, ?_, ?_⟩
  · refine hF.bind ((hH.comp Computable.fst).map ?_)
    exact (Primrec₂.natPair.to_comp.comp (Computable.snd.comp Computable.fst) Computable.snd).to₂
  · intro u w huw n v hv
    simp only [Part.mem_bind_iff, Part.mem_map_iff] at hv ⊢
    obtain ⟨a, ha, b, hb, rfl⟩ := hv
    exact ⟨a, mF u w huw _ _ ha, b, mH u w huw _ _ hb, rfl⟩
  · intro n v
    have e : (Nat.pair <$> f n <*> h n) = (f n).bind fun a => (h n).map fun b => Nat.pair a b := by
      simp [Seq.seq, Part.bind_map]
    change v ∈ (Nat.pair <$> f n <*> h n) ↔ _
    rw [e]
    simp only [Part.mem_bind_iff, Part.mem_map_iff]
    constructor
    · rintro ⟨a, ha, b, hb, rfl⟩
      obtain ⟨u, hu⟩ := (eF _ _).1 ha
      obtain ⟨w, hw⟩ := (eH _ _).1 hb
      exact ⟨max u w, a, mF _ _ (le_max_left _ _) _ _ hu, b, mH _ _ (le_max_right _ _) _ _ hw, rfl⟩
    · rintro ⟨u, a, ha, b, hb, rfl⟩
      exact ⟨a, (eF _ _).2 ⟨u, ha⟩, b, (eH _ _).2 ⟨u, hb⟩, rfl⟩

theorem Good.comp {B : Set ℕ} {f h : ℕ →. ℕ} (hf : Good B f) (hh : Good B h) :
    Good B fun n => h n >>= f := by
  obtain ⟨F, hF, mF, eF⟩ := hf
  obtain ⟨H, hH, mH, eH⟩ := hh
  refine ⟨fun p => (H p).bind fun a => F (p.1, a), ?_, ?_, ?_⟩
  · exact hH.bind (hF.comp ((Computable.fst.comp Computable.fst).pair Computable.snd))
  · intro u w huw n v hv
    simp only [Part.mem_bind_iff] at hv ⊢
    obtain ⟨a, ha, hb⟩ := hv
    exact ⟨a, mH u w huw _ _ ha, mF u w huw _ _ hb⟩
  · intro n v
    change v ∈ (h n).bind f ↔ ∃ u, v ∈ (H (seg B u, n)).bind fun a => F (seg B u, a)
    constructor
    · intro hv
      obtain ⟨a, ha, hb⟩ := Part.mem_bind_iff.1 hv
      obtain ⟨u, hu⟩ := (eH _ _).1 ha
      obtain ⟨w, hw⟩ := (eF _ _).1 hb
      exact ⟨max u w, Part.mem_bind_iff.2 ⟨a, mH _ _ (le_max_left _ _) _ _ hu, mF _ _ (le_max_right _ _) _ _ hw⟩⟩
    · rintro ⟨u, hv⟩
      obtain ⟨a, ha, hb⟩ := Part.mem_bind_iff.1 hv
      exact Part.mem_bind_iff.2 ⟨a, (eH _ _).2 ⟨u, ha⟩, (eF _ _).2 ⟨u, hb⟩⟩

theorem Good.prec {B : Set ℕ} {f h : ℕ →. ℕ} (hf : Good B f) (hh : Good B h) :
    Good B (fun p =>
        let (a, n) := Nat.unpair p
        n.rec (f a) fun y IH => do
          let i ← IH
          h (Nat.pair a (Nat.pair y i)) : ℕ →. ℕ) := by
  obtain ⟨F, hF, mF, eF⟩ := hf
  obtain ⟨H, hH, mH, eH⟩ := hh
  let R : List Bool → ℕ → ℕ → Part ℕ := fun σ a n =>
    Nat.rec (F (σ, a)) (fun y IH => IH.bind fun i => H (σ, Nat.pair a (Nat.pair y i))) n
  let r : ℕ → ℕ → Part ℕ := fun a n => Nat.rec (f a) (fun y IH => IH.bind fun i => h (Nat.pair a (Nat.pair y i))) n
  have hR1 (u w a n) (huw : u ≤ w) (v) : v ∈ R (seg B u) a n → v ∈ R (seg B w) a n := by
    induction n generalizing v with
    | zero => exact mF u w huw _ _
    | succ n ih =>
      intro hv
      obtain ⟨i, hi, hv⟩ := Part.mem_bind_iff.1 hv
      exact Part.mem_bind_iff.2 ⟨i, ih _ hi, mH u w huw _ _ hv⟩
  have hR2 (a n v) : v ∈ r a n ↔ ∃ u, v ∈ R (seg B u) a n := by
    induction n generalizing v with
    | zero => exact eF _ _
    | succ n ih =>
      constructor
      · intro hv
        obtain ⟨i, hi, hv⟩ := Part.mem_bind_iff.1 hv
        obtain ⟨u, hu⟩ := (ih _).1 hi
        obtain ⟨w, hw⟩ := (eH _ _).1 hv
        exact ⟨max u w, Part.mem_bind_iff.2 ⟨i, hR1 _ _ _ _ (le_max_left _ _) _ hu, mH _ _ (le_max_right _ _) _ _ hw⟩⟩
      · rintro ⟨u, hv⟩
        obtain ⟨i, hi, hv⟩ := Part.mem_bind_iff.1 hv
        exact Part.mem_bind_iff.2 ⟨i, (ih _).2 ⟨u, hi⟩, (eH _ _).2 ⟨u, hv⟩⟩
  have hu1 : Computable fun p : List Bool × ℕ => (Nat.unpair p.2).1 := Computable.fst.comp (Computable.unpair.comp Computable.snd)
  have hu2 : Computable fun p : List Bool × ℕ => (Nat.unpair p.2).2 := Computable.snd.comp (Computable.unpair.comp Computable.snd)
  refine ⟨fun p => R p.1 (Nat.unpair p.2).1 (Nat.unpair p.2).2, ?_, fun u w huw n v => hR1 _ _ _ _ huw _, fun n v => hR2 _ _ _⟩
  refine Partrec.nat_rec hu2 (hF.comp (Computable.fst.pair hu1)) (h := fun p yi => H (p.1, Nat.pair (Nat.unpair p.2).1 (Nat.pair yi.1 yi.2))) ?_
  refine hH.comp ((Computable.fst.comp Computable.fst).pair ?_)
  exact Primrec₂.natPair.to_comp.comp (hu1.comp Computable.fst)
    (Primrec₂.natPair.to_comp.comp (Computable.fst.comp Computable.snd) (Computable.snd.comp Computable.snd))

theorem Good.rfind {B : Set ℕ} {f : ℕ →. ℕ} (hf : Good B f) :
    Good B fun a => Nat.rfind fun n => (fun m => m = 0) <$> f (Nat.pair a n) := by
  obtain ⟨F, hF, mF, eF⟩ := hf
  refine ⟨fun p => Nat.rfind fun n => (F (p.1, Nat.pair p.2 n)).map fun m => decide (m = 0), ?_, ?_, ?_⟩
  · refine Partrec.rfind (Partrec.map (hF.comp ((Computable.fst.comp Computable.fst).pair
      (Primrec₂.natPair.to_comp.comp (Computable.snd.comp Computable.fst) Computable.snd))) ?_)
    exact ((Primrec.eq.decide.comp Primrec.snd (Primrec.const 0)).to_comp).to₂
  · intro u w huw n v hv
    have hv := Nat.mem_rfind.1 hv
    refine Nat.mem_rfind.2 ⟨?_, fun {m} hm => ?_⟩
    · obtain ⟨a, ha, h⟩ := (Part.mem_map_iff _).1 hv.1
      exact (Part.mem_map_iff _).2 ⟨a, mF _ _ huw _ _ ha, h⟩
    · obtain ⟨a, ha, h⟩ := (Part.mem_map_iff _).1 (hv.2 hm)
      exact (Part.mem_map_iff _).2 ⟨a, mF _ _ huw _ _ ha, h⟩
  · intro n v
    have key (m : ℕ) (b : Bool) : b ∈ ((fun m => decide (m = 0)) <$> f (Nat.pair n m) : Part Bool) ↔
        ∃ u, b ∈ (F (seg B u, Nat.pair n m)).map fun m => decide (m = 0) := by
      change b ∈ (f (Nat.pair n m)).map _ ↔ _
      simp only [Part.mem_map_iff]
      constructor
      · rintro ⟨a, ha, h⟩
        obtain ⟨u, hu⟩ := (eF _ _).1 ha
        exact ⟨u, a, hu, h⟩
      · rintro ⟨u, a, hu, h⟩
        exact ⟨a, (eF _ _).2 ⟨u, hu⟩, h⟩
    have mono (m : ℕ) (b : Bool) (u w) (huw : u ≤ w) (hb : b ∈ (F (seg B u, Nat.pair n m)).map fun m => decide (m = 0)) :
        b ∈ (F (seg B w, Nat.pair n m)).map fun m => decide (m = 0) := by
      obtain ⟨a, ha, h⟩ := (Part.mem_map_iff _).1 hb
      exact (Part.mem_map_iff _).2 ⟨a, mF _ _ huw _ _ ha, h⟩
    refine Nat.mem_rfind.trans ?_
    constructor
    · rintro ⟨h1, h2⟩
      obtain ⟨u₀, hu₀⟩ := (key _ _).1 h1
      have h3 : ∀ N ≤ v, ∃ u, ∀ m < N, false ∈ (F (seg B u, Nat.pair n m)).map fun m => decide (m = 0) := by
        intro N
        induction N with
        | zero => exact fun _ => ⟨0, fun m hm => absurd hm (Nat.not_lt_zero _)⟩
        | succ N ih =>
          intro hN
          obtain ⟨u, hu⟩ := ih (by omega)
          obtain ⟨w, hw⟩ := (key _ _).1 (h2 (m := N) (by omega))
          refine ⟨max u w, fun m hm => ?_⟩
          rcases Nat.lt_succ_iff_lt_or_eq.1 hm with h | rfl
          · exact mono _ _ _ _ (le_max_left _ _) (hu m h)
          · exact mono _ _ _ _ (le_max_right _ _) hw
      obtain ⟨u, hu⟩ := h3 v le_rfl
      refine ⟨max u₀ u, Nat.mem_rfind.2 ⟨mono _ _ _ _ (le_max_left _ _) hu₀, fun {m} hm => mono _ _ _ _ (le_max_right _ _) (hu m hm)⟩⟩
    · rintro ⟨u, hu⟩
      have hu := Nat.mem_rfind.1 hu
      exact ⟨(key _ _).2 ⟨u, hu.1⟩, fun {m} hm => (key _ _).2 ⟨u, hu.2 hm⟩⟩

theorem good_of_recursiveIn {B : Set ℕ} {f : ℕ →. ℕ} (hf : Nat.RecursiveIn {chi B} f) : Good B f := by
  induction hf with
  | zero => exact good_of_partrec B .zero
  | succ => exact good_of_partrec B .succ
  | left => exact good_of_partrec B .left
  | right => exact good_of_partrec B .right
  | oracle g hg => rw [Set.mem_singleton_iff.1 hg]; exact good_oracle B
  | pair _ _ h1 h2 => exact h1.pair h2
  | comp _ _ h1 h2 => exact h1.comp h2
  | prec _ _ h1 h2 => exact h1.prec h2
  | rfind _ h => exact h.rfind

/-- A reduction of `A` to `B` gives a code that computes the characteristic function of `A` from finite parts of `B`. -/
theorem exists_code {A B : Set ℕ} (h : chi A ≤ᵀ chi B) :
    ∃ e : Code, ∀ n v, v ∈ chi A n ↔ ∃ u, v ∈ e.eval (encode (seg B u, n)) := by
  obtain ⟨F, hF, -, eF⟩ := good_of_recursiveIn (RecursiveIn.iff_nat.1 h)
  obtain ⟨e, he⟩ := Code.exists_code.1 hF
  refine ⟨e, fun n v => ?_⟩
  rw [eF, he]
  simp

/-! ### The construction -/

/-- The set (`0` or `1`) into which the number `x` may be put; `x` belongs to the requirement `(unpair x).1`. -/
def side (x : ℕ) : ℕ := (Nat.unpair x).1 % 2

/-- A finite stage: the numbers enumerated so far, and the satisfied requirements with their restraints. -/
abbrev State := List ℕ × List (ℕ × ℕ)

/-- The first `u` values of the characteristic function of side `i` of the finite list `D`. -/
def lseg (D : List ℕ) (i u : ℕ) : List Bool := (List.range u).map fun y => decide (y ∈ D ∧ side y = i)

/-- The condition under which requirement `k` acts with the witness `pair k m`. -/
def Acts (S : State) (k m u t : ℕ) : Prop :=
  (∀ p ∈ S.2, p.1 ≠ k) ∧ Nat.pair k m ∉ S.1 ∧ (∀ p ∈ S.2, p.1 < k → p.2 ≤ Nat.pair k m) ∧
    Code.evaln t (ofNat Code (k / 2)) (encode (lseg S.1 ((k + 1) % 2) u, Nat.pair k m)) = some 0

instance (S k m u t) : Decidable (Acts S k m u t) := by unfold Acts; infer_instance

/-- One step of the construction, with the data of the stage. -/
def step (S : State) (q : ℕ × ℕ × ℕ × ℕ) : State :=
  if Acts S q.1 q.2.1 q.2.2.1 q.2.2.2 then
    (Nat.pair q.1 q.2.1 :: S.1, (q.1, q.2.2.1) :: S.2.filter fun p => p.1 < q.1)
  else S

/-- The stages of the construction. -/
def stage (s : ℕ) : State := Nat.rec ([], []) (fun s S => step S (ofNat _ s)) s

theorem primrec_side : Primrec side :=
  Primrec.nat_mod.comp (Primrec.fst.comp Primrec.unpair) (Primrec.const 2)

theorem primrec_lseg : Primrec fun p : List ℕ × ℕ × ℕ => lseg p.1 p.2.1 p.2.2 := by
  refine Primrec.list_map (Primrec.list_range.comp (Primrec.snd.comp Primrec.snd)) ?_
  have h1 : PrimrecRel fun (L : List ℕ) (b : ℕ) => ∃ a ∈ L, a = b := PrimrecRel.exists_mem_list Primrec.eq
  have h2 : PrimrecPred fun q : (List ℕ × ℕ × ℕ) × ℕ => q.2 ∈ q.1.1 ∧ side q.2 = q.1.2.1 := by
    refine PrimrecPred.and ((h1.comp (Primrec.fst.comp Primrec.fst) Primrec.snd).of_eq fun q => by simp) ?_
    exact Primrec.eq.comp (primrec_side.comp Primrec.snd) (Primrec.fst.comp (Primrec.snd.comp Primrec.fst))
  exact h2.decide

theorem primrec_acts : PrimrecPred fun p : State × ℕ × ℕ × ℕ × ℕ => Acts p.1 p.2.1 p.2.2.1 p.2.2.2.1 p.2.2.2.2 := by
  have hk : Primrec fun p : State × ℕ × ℕ × ℕ × ℕ => p.2.1 := Primrec.fst.comp Primrec.snd
  have hm : Primrec fun p : State × ℕ × ℕ × ℕ × ℕ => p.2.2.1 := Primrec.fst.comp (Primrec.snd.comp Primrec.snd)
  have hu : Primrec fun p : State × ℕ × ℕ × ℕ × ℕ => p.2.2.2.1 :=
    Primrec.fst.comp (Primrec.snd.comp (Primrec.snd.comp Primrec.snd))
  have ht : Primrec fun p : State × ℕ × ℕ × ℕ × ℕ => p.2.2.2.2 :=
    Primrec.snd.comp (Primrec.snd.comp (Primrec.snd.comp Primrec.snd))
  have hx : Primrec fun p : State × ℕ × ℕ × ℕ × ℕ => Nat.pair p.2.1 p.2.2.1 := Primrec₂.natPair.comp hk hm
  have hD : Primrec fun p : State × ℕ × ℕ × ℕ × ℕ => p.1.1 := Primrec.fst.comp Primrec.fst
  have hR : Primrec fun p : State × ℕ × ℕ × ℕ × ℕ => p.1.2 := Primrec.snd.comp Primrec.fst
  refine PrimrecPred.and ?_ (PrimrecPred.and ?_ (PrimrecPred.and ?_ ?_))
  · have h1 : PrimrecRel fun (a : ℕ × ℕ) (k : ℕ) => a.1 ≠ k :=
      PrimrecPred.not (Primrec.eq.comp (Primrec.fst.comp Primrec.fst) Primrec.snd)
    exact (PrimrecRel.forall_mem_list h1).comp hR hk
  · have h1 : PrimrecRel fun (L : List ℕ) (b : ℕ) => ∃ a ∈ L, a = b := PrimrecRel.exists_mem_list Primrec.eq
    exact PrimrecPred.not ((h1.comp hD hx).of_eq fun q => by simp)
  · have h1 : PrimrecRel fun (a : ℕ × ℕ) (b : ℕ × ℕ) => a.1 < b.1 → a.2 ≤ b.2 := by
      have h2 : PrimrecPred fun q : (ℕ × ℕ) × (ℕ × ℕ) => ¬ q.1.1 < q.2.1 ∨ q.1.2 ≤ q.2.2 := by
        refine PrimrecPred.or (PrimrecPred.not ?_) ?_
        · exact Primrec.nat_lt.comp (Primrec.fst.comp Primrec.fst) (Primrec.fst.comp Primrec.snd)
        · exact Primrec.nat_le.comp (Primrec.snd.comp Primrec.fst) (Primrec.snd.comp Primrec.snd)
      exact h2.of_eq fun q => by tauto
    exact (PrimrecRel.forall_mem_list h1).comp hR (hk.pair hx)
  · refine Primrec.eq.comp (Code.primrec_evaln.comp ((ht.pair ?_).pair ?_)) (Primrec.const _)
    · exact (Primrec.ofNat Code).comp (Primrec.nat_div.comp hk (Primrec.const 2))
    · refine Primrec.encode.comp (Primrec.pair (primrec_lseg.comp (hD.pair (Primrec.pair ?_ hu))) hx)
      exact Primrec.nat_mod.comp (Primrec.succ.comp hk) (Primrec.const 2)

theorem primrec_step : Primrec₂ step := by
  have hk : Primrec fun p : State × ℕ × ℕ × ℕ × ℕ => p.2.1 := Primrec.fst.comp Primrec.snd
  have hm : Primrec fun p : State × ℕ × ℕ × ℕ × ℕ => p.2.2.1 := Primrec.fst.comp (Primrec.snd.comp Primrec.snd)
  have hu : Primrec fun p : State × ℕ × ℕ × ℕ × ℕ => p.2.2.2.1 :=
    Primrec.fst.comp (Primrec.snd.comp (Primrec.snd.comp Primrec.snd))
  refine Primrec.ite primrec_acts (Primrec.pair ?_ ?_) Primrec.fst
  · exact Primrec.list_cons.comp (Primrec₂.natPair.comp hk hm) (Primrec.fst.comp Primrec.fst)
  · refine Primrec.list_cons.comp (hk.pair hu) ?_
    have h1 : PrimrecRel fun (a : ℕ × ℕ) (k : ℕ) => a.1 < k := Primrec.nat_lt.comp (Primrec.fst.comp Primrec.fst) Primrec.snd
    exact (PrimrecRel.listFilter h1).comp (Primrec.snd.comp Primrec.fst) hk

theorem primrec_stage : Primrec stage :=
  Primrec.nat_rec' Primrec.id (Primrec.const _) (primrec_step.comp (Primrec.snd.comp Primrec.snd)
    ((Primrec.ofNat _).comp (Primrec.fst.comp Primrec.snd))).to₂

/-- The two sets that are constructed. -/
def C (i : ℕ) : Set ℕ := {x | side x = i ∧ ∃ s, x ∈ (stage s).1}

theorem re_C (i : ℕ) : REPred (· ∈ C i) := by
  have h1 : PrimrecRel fun (L : List ℕ) (b : ℕ) => ∃ a ∈ L, a = b := PrimrecRel.exists_mem_list Primrec.eq
  have h2 : PrimrecRel fun (x s : ℕ) => side x = i ∧ x ∈ (stage s).1 := by
    refine PrimrecPred.and (Primrec.eq.comp (primrec_side.comp Primrec.fst) (Primrec.const i)) ?_
    exact (h1.comp (Primrec.fst.comp (primrec_stage.comp Primrec.snd)) Primrec.fst).of_eq fun q => by simp
  have h3 : Partrec fun x : ℕ => Nat.rfind fun s => Part.some (decide (side x = i ∧ x ∈ (stage s).1)) :=
    Partrec.rfind h2.decide.to_comp.partrec
  refine h3.dom_re.of_eq fun x => ?_
  refine Nat.rfind_dom'.trans ?_
  simp [C]

/-! ### The verification -/

/-- Requirement `k` acts at stage `s`. -/
def ActsAt (s k : ℕ) : Prop :=
  (ofNat (ℕ × ℕ × ℕ × ℕ) s).1 = k ∧ Acts (stage s) (ofNat (ℕ × ℕ × ℕ × ℕ) s).1 (ofNat (ℕ × ℕ × ℕ × ℕ) s).2.1
    (ofNat (ℕ × ℕ × ℕ × ℕ) s).2.2.1 (ofNat (ℕ × ℕ × ℕ × ℕ) s).2.2.2

theorem stage_act {s k : ℕ} (h : ActsAt s k) : ∃ m u t, Acts (stage s) k m u t ∧
    stage (s + 1) = (Nat.pair k m :: (stage s).1, (k, u) :: (stage s).2.filter fun p => p.1 < k) := by
  obtain ⟨rfl, h⟩ := h
  exact ⟨_, _, _, h, if_pos h⟩

theorem stage_cases (s : ℕ) : (∃ k, ActsAt s k) ∨ stage (s + 1) = stage s := by
  by_cases h : ActsAt s (ofNat (ℕ × ℕ × ℕ × ℕ) s).1
  · exact Or.inl ⟨_, h⟩
  · exact Or.inr (if_neg fun h' => h ⟨rfl, h'⟩)

theorem mem_mono {x s t : ℕ} (hst : s ≤ t) (h : x ∈ (stage s).1) : x ∈ (stage t).1 := by
  induction t, hst using Nat.le_induction with
  | base => exact h
  | succ t _ ih =>
    rcases stage_cases t with ⟨k, hk⟩ | h
    · obtain ⟨m, u, t', -, e⟩ := stage_act hk
      rw [e]; exact List.mem_cons_of_mem _ ih
    · rw [h]; exact ih

theorem side_pair (k m : ℕ) : side (Nat.pair k m) = k % 2 := by simp [side]

theorem lseg_eq {D D' : List ℕ} {i u : ℕ} (h : ∀ y < u, side y = i → (y ∈ D ↔ y ∈ D')) : lseg D i u = lseg D' i u := by
  refine List.map_congr_left fun y hy => ?_
  have hy := List.mem_range.1 hy
  rw [decide_eq_decide]
  constructor
  · rintro ⟨h1, h2⟩; exact ⟨(h y hy h2).1 h1, h2⟩
  · rintro ⟨h1, h2⟩; exact ⟨(h y hy h2).2 h1, h2⟩

theorem lseg_cons {D : List ℕ} {i u x : ℕ} (h : u ≤ x ∨ side x ≠ i) : lseg (x :: D) i u = lseg D i u := by
  refine lseg_eq fun y hy hyi => ?_
  rw [List.mem_cons, or_iff_right]
  rintro rfl
  rcases h with h | h
  · omega
  · exact h hyi

/-- The computations that satisfied requirements rely on are still valid. -/
theorem invariant (s : ℕ) : ∀ p ∈ (stage s).2, ∃ m, Nat.pair p.1 m ∈ (stage s).1 ∧
    0 ∈ (ofNat Code (p.1 / 2)).eval (encode (lseg (stage s).1 ((p.1 + 1) % 2) p.2, Nat.pair p.1 m)) := by
  induction s with
  | zero => intro p hp; exact absurd hp (List.not_mem_nil)
  | succ s ih =>
    rcases stage_cases s with ⟨k, hk⟩ | h
    · obtain ⟨m, u, t, ha, e⟩ := stage_act hk
      rw [e]
      intro p hp
      rcases List.mem_cons.1 hp with rfl | hp
      · refine ⟨m, List.mem_cons_self, ?_⟩
        rw [lseg_cons (Or.inr (by rw [side_pair]; dsimp only; omega))]
        exact Code.evaln_sound (Option.mem_def.2 ha.2.2.2)
      · obtain ⟨hp, hpk⟩ := List.mem_filter.1 hp
        have hpk : p.1 < k := by simpa using hpk
        obtain ⟨m', h1, h2⟩ := ih p hp
        refine ⟨m', List.mem_cons_of_mem _ h1, ?_⟩
        rw [lseg_cons (Or.inl (ha.2.2.1 p hp hpk))]
        exact h2
    · rw [h]; exact ih

theorem persists {s k u : ℕ} (h : (k, u) ∈ (stage s).2) {t : ℕ} (hst : s ≤ t) (hn : ∀ r ≥ s, ∀ j < k, ¬ ActsAt r j) :
    (k, u) ∈ (stage t).2 := by
  induction t, hst using Nat.le_induction with
  | base => exact h
  | succ t hst ih =>
    rcases stage_cases t with ⟨j, hj⟩ | h
    · obtain ⟨m, u', t', ha, e⟩ := stage_act hj
      have h1 : ¬ j < k := fun h => hn t hst j h hj
      have h2 : k ≠ j := ha.1 _ ih
      rw [e]
      exact List.mem_cons_of_mem _ (List.mem_filter.2 ⟨ih, by simp; omega⟩)
    · rw [h]; exact ih

/-- Every requirement acts only finitely often. -/
theorem finite_injury (k : ℕ) : ∃ t, ∀ s ≥ t, ∀ j < k, ¬ ActsAt s j := by
  induction k with
  | zero => exact ⟨0, fun _ _ j hj => absurd hj (Nat.not_lt_zero j)⟩
  | succ k ih =>
    obtain ⟨t, ht⟩ := ih
    by_cases h : ∃ s ≥ t, ActsAt s k
    · obtain ⟨s, hs, hk⟩ := h
      obtain ⟨m, u, t', -, e⟩ := stage_act hk
      have h1 : (k, u) ∈ (stage (s + 1)).2 := by rw [e]; exact List.mem_cons_self
      refine ⟨s + 1, fun r hr j hj hrj => ?_⟩
      rcases Nat.lt_succ_iff_lt_or_eq.1 hj with hj | rfl
      · exact ht r (by omega) j hj hrj
      · have h2 := persists h1 hr fun r hr => ht r (by omega)
        obtain ⟨_, _, _, ha, -⟩ := stage_act hrj
        exact ha.1 _ h2 rfl
    · push Not at h
      refine ⟨t, fun s hs j hj => ?_⟩
      rcases Nat.lt_succ_iff_lt_or_eq.1 hj with hj | rfl
      · exact ht s hs j hj
      · exact h s hs

theorem stabilises (i u : ℕ) : ∃ t, ∀ s ≥ t, lseg (stage s).1 i u = seg (C i) u := by
  classical
  have h (y : ℕ) : ∃ s, (∃ r, y ∈ (stage r).1) → y ∈ (stage s).1 := by
    by_cases h : ∃ r, y ∈ (stage r).1
    · obtain ⟨r, hr⟩ := h; exact ⟨r, fun _ => hr⟩
    · exact ⟨0, fun h' => absurd h' h⟩
  choose f hf using h
  refine ⟨(Finset.range u).sup f, fun s hs => List.map_congr_left fun y hy => ?_⟩
  have hy : f y ≤ s := (Finset.le_sup (f := f) (Finset.mem_range.2 (List.mem_range.1 hy))).trans hs
  rw [decide_eq_decide]
  exact ⟨fun h => ⟨h.2, s, h.1⟩, fun h => ⟨mem_mono hy (hf y h.2), h.1⟩⟩

/-- Every requirement is met. -/
theorem requirement (k : ℕ) : ¬ ∀ n v, v ∈ chi (C (k % 2)) n ↔
    ∃ u, v ∈ (ofNat Code (k / 2)).eval (encode (seg (C ((k + 1) % 2)) u, n)) := by
  classical
  intro H
  obtain ⟨t, ht⟩ := finite_injury k
  by_cases h : ∃ s ≥ t, ∃ u, (k, u) ∈ (stage s).2
  · obtain ⟨s, hs, u, hu⟩ := h
    obtain ⟨t', ht'⟩ := stabilises ((k + 1) % 2) u
    have h1 := persists hu (le_max_left s t') fun r hr => ht r (by omega)
    obtain ⟨m, hm, h2⟩ := invariant _ _ h1
    dsimp only at hm h2
    rw [ht' _ (le_max_right _ _)] at h2
    have h3 := Part.mem_some_iff.1 ((H _ _).2 ⟨u, h2⟩)
    rw [if_pos (show Nat.pair k m ∈ C (k % 2) from ⟨side_pair k m, _, hm⟩)] at h3
    exact absurd h3 (by decide)
  · push Not at h
    have hna (s) (hs : s ≥ t) : ¬ ActsAt s k := fun hk => by
      obtain ⟨m, u, t', -, e⟩ := stage_act hk
      exact h (s + 1) (by omega) u (by rw [e]; exact List.mem_cons_self)
    obtain ⟨M, hM⟩ : ∃ M, (∀ x ∈ (stage t).1, x < M) ∧ ∀ p ∈ (stage t).2, p.2 ≤ M := by
      refine ⟨(stage t).1.sum + ((stage t).2.map Prod.snd).sum + 1, fun x hx => ?_, fun p hp => ?_⟩
      · have := List.le_sum_of_mem hx; omega
      · have := List.le_sum_of_mem (List.mem_map_of_mem (f := Prod.snd) hp); omega
    have hx : M ≤ Nat.pair k M := Nat.right_le_pair k M
    have hinv (s) (hs : t ≤ s) : Nat.pair k M ∉ (stage s).1 ∧ ∀ p ∈ (stage s).2, p.1 < k → p.2 ≤ Nat.pair k M := by
      induction s, hs using Nat.le_induction with
      | base => exact ⟨fun h => absurd (hM.1 _ h) (not_lt.2 hx), fun p hp _ => (hM.2 p hp).trans hx⟩
      | succ s hs ih =>
        rcases stage_cases s with ⟨j, hj⟩ | h
        · obtain ⟨m, u, t', -, e⟩ := stage_act hj
          have h1 : ¬ j < k := fun h => ht s hs j h hj
          have h2 : j ≠ k := by rintro rfl; exact hna s hs hj
          rw [e]
          constructor
          · intro h
            rcases List.mem_cons.1 h with h | h
            · exact h2 (Nat.pair_eq_pair.1 h).1.symm
            · exact ih.1 h
          · intro p hp hpk
            rcases List.mem_cons.1 hp with rfl | hp
            · exact absurd hpk h1
            · exact ih.2 p (List.mem_filter.1 hp).1 hpk
        · rw [h]; exact ih
    have h3 : Nat.pair k M ∉ C (k % 2) := by
      rintro ⟨-, s, hs⟩
      exact (hinv (max s t) (le_max_right _ _)).1 (mem_mono (le_max_left _ _) hs)
    obtain ⟨u, hu⟩ := (H (Nat.pair k M) 0).1 (Part.mem_some_iff.2 (by rw [if_neg h3]))
    obtain ⟨t₀, ht₀⟩ := Code.evaln_complete.1 hu
    obtain ⟨t₁, ht₁⟩ := stabilises ((k + 1) % 2) u
    set T := max t₀ (max t t₁) with hT
    set s := encode (k, M, u, T) with hs
    have hsT : T ≤ s := by
      rw [hs]
      simp only [Encodable.encode_prod_val, encode_nat]
      exact (Nat.right_le_pair u T).trans ((Nat.right_le_pair M _).trans (Nat.right_le_pair k _))
    have e : ofNat (ℕ × ℕ × ℕ × ℕ) s = (k, M, u, T) := ofNat_encode _
    refine hna s (by omega) ⟨by rw [e], ?_⟩
    rw [e]
    refine ⟨fun p hp hpk => h s (by omega) p.2 (by
      have hpk : p.1 = k := hpk
      rw [← hpk]; exact hp), (hinv s (by omega)).1, (hinv s (by omega)).2, ?_⟩
    dsimp only
    rw [ht₁ s (by omega)]
    exact Code.evaln_mono (le_max_left _ _) ht₀

/-- Q111982312, **Friedberg–Muchnik theorem**: there are two recursively enumerable sets of natural numbers neither of which
is Turing reducible to the other. -/
theorem friedberg_muchnik : ∃ A B : Set ℕ, REPred (· ∈ A) ∧ REPred (· ∈ B) ∧ ¬ chi A ≤ᵀ chi B ∧ ¬ chi B ≤ᵀ chi A := by
  refine ⟨C 0, C 1, re_C 0, re_C 1, fun h => ?_, fun h => ?_⟩
  · obtain ⟨e, he⟩ := exists_code h
    refine requirement (2 * encode e) ?_
    rw [show 2 * encode e % 2 = 0 by omega, show (2 * encode e + 1) % 2 = 1 by omega,
      show 2 * encode e / 2 = encode e by omega, ofNat_encode]
    exact he
  · obtain ⟨e, he⟩ := exists_code h
    refine requirement (2 * encode e + 1) ?_
    rw [show (2 * encode e + 1) % 2 = 1 by omega, show (2 * encode e + 1 + 1) % 2 = 0 by omega,
      show (2 * encode e + 1) / 2 = encode e by omega, ofNat_encode]
    exact he

end Thousand.Logic3FriedbergMuchnik
