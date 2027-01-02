import Mathlib

/-! # Arrow's theorem and the Gibbard-Satterthwaite theorem (65, 66)

Preferences are relations `r x y`, read "`x` is at least as good as `y`". -/

namespace Discipline.SocialChoice

variable {A N : Type*}

/-- A complete and transitive relation (ties are allowed). -/
structure IsWeakOrder (r : A → A → Prop) : Prop where
  total : ∀ x y, r x y ∨ r y x
  trans : ∀ x y z, r x y → r y z → r x z

/-- A complete, transitive and antisymmetric relation (no ties). -/
structure IsLinearPref (r : A → A → Prop) : Prop extends IsWeakOrder r where
  antisymm : ∀ x y, r x y → r y x → x = y

/-- Weak orders on `A`. -/
abbrev WeakOrder (A : Type*) := {r : A → A → Prop // IsWeakOrder r}

/-- Preferences without ties on `A`. -/
abbrev LinearPref (A : Type*) := {r : A → A → Prop // IsLinearPref r}

/-- Strict preference. -/
def Strict (r : A → A → Prop) (x y : A) : Prop := r x y ∧ ¬ r y x

theorem IsWeakOrder.strict_iff {r : A → A → Prop} (h : IsWeakOrder r) {x y : A} :
    Strict r x y ↔ ¬ r y x :=
  ⟨fun h1 => h1.2, fun h1 => ⟨(h.total x y).resolve_right h1, h1⟩⟩

theorem IsWeakOrder.strict_trans {r : A → A → Prop} (h : IsWeakOrder r) {x y z : A}
    (h1 : r x y) (h2 : Strict r y z) : Strict r x z :=
  ⟨h.trans _ _ _ h1 h2.1, fun h3 => h2.2 (h.trans _ _ _ h3 h1)⟩

/-- Move the alternatives of `S` above all others, changing nothing else. -/
def raise (S : Set A) (r : A → A → Prop) : A → A → Prop := fun x y =>
  (x ∈ S ∧ y ∉ S) ∨ ((x ∈ S ↔ y ∈ S) ∧ r x y)

theorem raise_weak (S : Set A) {r : A → A → Prop} (h : IsWeakOrder r) : IsWeakOrder (raise S r) := by
  constructor
  · intro x y
    have := h.total x y
    unfold raise; tauto
  · intro x y z
    have := h.trans x y z
    unfold raise; tauto

theorem raise_linear (S : Set A) {r : A → A → Prop} (h : IsLinearPref r) :
    IsLinearPref (raise S r) := by
  refine ⟨raise_weak S h.toIsWeakOrder, fun x y => ?_⟩
  have := h.antisymm x y
  unfold raise; tauto

/-! ## Arrow's theorem -/

section Arrow

variable {D : Set (A → A → Prop)}

/-- The (weak) Pareto condition: unanimous strict preferences are respected. -/
def Pareto (F : (N → D) → WeakOrder A) : Prop :=
  ∀ P x y, (∀ i, Strict (P i).1 x y) → Strict (F P).1 x y

/-- Independence of irrelevant alternatives: the social ranking of `x, y` depends only on the
individual rankings of `x, y`. -/
def IIA (F : (N → D) → WeakOrder A) : Prop :=
  ∀ P Q x y, (∀ i, ((P i).1 x y ↔ (Q i).1 x y) ∧ ((P i).1 y x ↔ (Q i).1 y x)) →
    ((F P).1 x y ↔ (F Q).1 x y)

/-- Voter `d` is a dictator: society strictly prefers whatever `d` strictly prefers. -/
def IsDictator (F : (N → D) → WeakOrder A) (d : N) : Prop :=
  ∀ P x y, Strict (P d).1 x y → Strict (F P).1 x y

/-- `G` decides `x` against `y`. -/
def Dec (F : (N → D) → WeakOrder A) (G : Set N) (x y : A) : Prop :=
  ∀ P, (∀ i ∈ G, Strict (P i).1 x y) → Strict (F P).1 x y

/-- `G` decides `x` against `y` when everybody else has the opposite preference. -/
def WDec (F : (N → D) → WeakOrder A) (G : Set N) (x y : A) : Prop :=
  ∀ P, (∀ i ∈ G, Strict (P i).1 x y) → (∀ i ∉ G, Strict (P i).1 y x) → Strict (F P).1 x y

variable {F : (N → D) → WeakOrder A}

theorem Dec.w {G : Set N} {x y : A} (h : Dec F G x y) : WDec F G x y := fun P h1 _ => h P h1

theorem IIA.strict (hI : IIA F) {P Q : N → D} {x y : A}
    (h : ∀ i, ((P i).1 x y ↔ (Q i).1 x y) ∧ ((P i).1 y x ↔ (Q i).1 y x))
    (h1 : Strict (F P).1 x y) : Strict (F Q).1 x y :=
  ⟨(hI P Q x y h).1 h1.1, fun h2 => h1.2 ((hI P Q y x fun i => (h i).symm).2 h2)⟩

theorem expand_right (hr : ∀ r ∈ D, ∀ S, raise S r ∈ D) (hP : Pareto F) (hI : IIA F) {G : Set N}
    {x y z : A} (hxy : x ≠ y) (hzx : z ≠ x) (hzy : z ≠ y) (h : WDec F G x y) : Dec F G x z := by
  classical
  intro P hG
  let Q : N → D := fun i => if i ∈ G then ⟨raise {x} (raise {y} (P i).1), hr _ (hr _ (P i).2 _) _⟩
    else ⟨raise {y} (P i).1, hr _ (P i).2 _⟩
  have h1 : Strict (F Q).1 x y := h Q
    (fun i hi => by simp [Q, hi, Strict, raise, hxy, hxy.symm])
    (fun i hi => by simp [Q, hi, Strict, raise, hxy, hxy.symm])
  have h2 : Strict (F Q).1 y z := hP Q _ _ fun i => by
    by_cases hi : i ∈ G <;> simp [Q, hi, Strict, raise, hxy, hxy.symm, hzx, hzy]
  refine hI.strict (P := Q) (fun i => ?_) ((F Q).2.strict_trans h1.1 h2)
  by_cases hi : i ∈ G
  · have := hG i hi
    unfold Strict at this
    simp [Q, hi, raise, hxy, hzx, hzy, this.1, this.2]
  · simp [Q, hi, raise, hxy, hzy]

theorem expand_left (hr : ∀ r ∈ D, ∀ S, raise S r ∈ D) (hP : Pareto F) (hI : IIA F) {G : Set N}
    {x y z : A} (hxy : x ≠ y) (hzx : z ≠ x) (hzy : z ≠ y) (h : WDec F G x y) : Dec F G z y := by
  classical
  intro P hG
  let Q : N → D := fun i => if i ∈ G then ⟨raise {z} (raise {x} (P i).1), hr _ (hr _ (P i).2 _) _⟩
    else ⟨raise {x}ᶜ (P i).1, hr _ (P i).2 _⟩
  have h1 : Strict (F Q).1 x y := h Q
    (fun i hi => by simp [Q, hi, Strict, raise, hxy, hxy.symm, hzx.symm, hzy.symm])
    (fun i hi => by simp [Q, hi, Strict, raise, hxy, hxy.symm])
  have h2 : Strict (F Q).1 z x := hP Q _ _ fun i => by
    by_cases hi : i ∈ G <;> simp [Q, hi, Strict, raise, hzx, hzx.symm]
  refine hI.strict (P := Q) (fun i => ?_) ((F Q).2.strict_trans h2.1 h1)
  by_cases hi : i ∈ G
  · have := hG i hi
    unfold Strict at this
    simp [Q, hi, raise, hxy.symm, hzx, hzy.symm, this.1, this.2]
  · simp [Q, hi, raise, hxy.symm, hzx]

theorem third (h3 : ∃ a b c : A, a ≠ b ∧ a ≠ c ∧ b ≠ c) (x y : A) : ∃ z, z ≠ x ∧ z ≠ y := by
  obtain ⟨a, b, c, hab, hac, hbc⟩ := h3
  by_contra h
  push Not at h
  have ha := h a; have hb := h b; have hc := h c
  by_cases h1 : a = x <;> by_cases h2 : b = x <;> by_cases h4 : c = x <;> simp_all

theorem expand (h3 : ∃ a b c : A, a ≠ b ∧ a ≠ c ∧ b ≠ c) (hr : ∀ r ∈ D, ∀ S, raise S r ∈ D)
    (hP : Pareto F) (hI : IIA F) {G : Set N} {x y : A} (hxy : x ≠ y) (h : WDec F G x y) {a b : A}
    (hab : a ≠ b) : Dec F G a b := by
  have hx : ∀ b, b ≠ x → Dec F G x b := fun b hb => by
    by_cases hby : b = y
    · subst hby
      obtain ⟨z, hz1, hz2⟩ := third h3 x b
      exact expand_right hr hP hI hz1.symm hxy.symm hz2.symm
        (expand_right hr hP hI hxy hz1 hz2 h).w
    · exact expand_right hr hP hI hxy hb hby h
  have hx' : ∀ a b, a ≠ x → b ≠ x → a ≠ b → Dec F G a b := fun a b ha hb hab =>
    expand_left hr hP hI hb.symm ha hab (hx b hb).w
  by_cases ha : a = x
  · subst ha; exact hx b hab.symm
  · by_cases hb : b = x
    · subst hb
      obtain ⟨z, hz1, hz2⟩ := third h3 a b
      exact expand_right hr hP hI hz1.symm hab.symm hz2.symm (hx' a z ha hz2 hz1.symm).w
    · exact hx' a b ha hb hab

/-- Arrow's theorem for any domain of ballots that is closed under moving alternatives to the top. -/
theorem arrow_domain [Finite N] (h3 : ∃ a b c : A, a ≠ b ∧ a ≠ c ∧ b ≠ c) (hne : D.Nonempty)
    (hr : ∀ r ∈ D, ∀ S, raise S r ∈ D) (hP : Pareto F) (hI : IIA F) : ∃ d, IsDictator F d := by
  classical
  haveI := Fintype.ofFinite N
  obtain ⟨r₀, hr₀⟩ := hne
  -- a smallest coalition that decides every pair
  have hex : ∃ n, ∃ G : Finset N, G.card = n ∧ ∀ a b, a ≠ b → Dec F (G : Set N) a b :=
    ⟨_, Finset.univ, rfl, fun a b _ P h => hP P a b fun i => h i (by simp)⟩
  obtain ⟨G, hGc, hG⟩ := Nat.find_spec hex
  have hmin : ∀ G' : Finset N, (∀ a b, a ≠ b → Dec F (G' : Set N) a b) → G.card ≤ G'.card :=
    fun G' h => hGc ▸ Nat.find_min' hex ⟨G', rfl, h⟩
  have h3' := h3
  obtain ⟨x, y, z, hxy, hxz, hyz⟩ := h3
  have hGne : G.Nonempty := by
    by_contra h
    rw [Finset.not_nonempty_iff_eq_empty] at h
    subst h
    have h1 := hG x y hxy (fun _ => ⟨r₀, hr₀⟩) (by simp)
    have h2 := hG y x hxy.symm (fun _ => ⟨r₀, hr₀⟩) (by simp)
    exact h1.2 h2.1
  obtain ⟨i, hi⟩ := hGne
  let rk : A → A → A → D := fun a b c =>
    ⟨raise {a} (raise {b} (raise {c} r₀)), hr _ (hr _ (hr _ hr₀ _) _) _⟩
  have rk1 : ∀ {a b c}, a ≠ b → a ≠ c → b ≠ c → Strict (rk a b c).1 a b := fun h1 h2 h3 => by
    simp [rk, Strict, raise, h1, h1.symm]
  have rk2 : ∀ {a b c}, a ≠ b → a ≠ c → b ≠ c → Strict (rk a b c).1 a c := fun h1 h2 h3 => by
    simp [rk, Strict, raise, h2, h2.symm]
  have rk3 : ∀ {a b c}, a ≠ b → a ≠ c → b ≠ c → Strict (rk a b c).1 b c := fun h1 h2 h3 => by
    simp [rk, Strict, raise, h1.symm, h2.symm, h3, h3.symm]
  let P : N → D := fun j => if j = i then rk x y z else if j ∈ G then rk z x y else rk y z x
  have agree : ∀ {a b} {Q : N → D}, (∀ j, (Strict (P j).1 a b ∧ Strict (Q j).1 a b) ∨
      (Strict (P j).1 b a ∧ Strict (Q j).1 b a)) → Strict (F P).1 a b → Strict (F Q).1 a b := by
    intro a b Q h h1
    refine hI.strict (fun j => ?_) h1
    have := h j
    unfold Strict at this; tauto
  have h1 : Strict (F P).1 x y := hG x y hxy P fun j hj => by
    by_cases hji : j = i
    · simpa [P, hji] using rk1 hxy hxz hyz
    · have hj' : j ∈ G := hj
      simpa [P, hji, hj'] using rk3 hxz.symm hyz.symm hxy
  have hsingle : WDec F ({i} : Set N) x z := by
    by_cases h2 : Strict (F P).1 x z
    · intro Q hQ1 hQ2
      refine agree (fun j => ?_) h2
      by_cases hji : j = i
      · exact Or.inl ⟨by simpa [P, hji] using rk2 hxy hxz hyz, hQ1 j hji⟩
      · refine Or.inr ⟨?_, hQ2 j hji⟩
        by_cases hj : j ∈ G
        · simpa [P, hji, hj] using rk1 hxz.symm hyz.symm hxy
        · simpa [P, hji, hj] using rk3 hyz hxy.symm hxz.symm
    · exfalso
      rw [(F P).2.strict_iff, not_not] at h2
      have h4 : Strict (F P).1 z y := (F P).2.strict_trans h2 h1
      have h5 : WDec F ((G.erase i : Finset N) : Set N) z y := by
        intro Q hQ1 hQ2
        refine agree (fun j => ?_) h4
        by_cases hj : j ∈ G.erase i
        · refine Or.inl ⟨?_, hQ1 j hj⟩
          obtain ⟨hj1, hj2⟩ := Finset.mem_erase.1 hj
          simpa [P, hj1, hj2] using rk2 hxz.symm hyz.symm hxy
        · refine Or.inr ⟨?_, hQ2 j hj⟩
          by_cases hji : j = i
          · simpa [P, hji] using rk3 hxy hxz hyz
          · have hjG : j ∉ G := fun h => hj (Finset.mem_erase.2 ⟨hji, h⟩)
            simpa [P, hji, hjG] using rk1 hyz hxy.symm hxz.symm
      have h6 := hmin (G.erase i) fun a b hab => expand h3' hr hP hI hyz.symm h5 hab
      rw [Finset.card_erase_of_mem hi] at h6
      have := Finset.card_pos.2 ⟨i, hi⟩
      omega
  refine ⟨i, fun Q a b hab => ?_⟩
  have hne : a ≠ b := by rintro rfl; exact hab.2 hab.1
  exact expand h3' hr hP hI hxz hsingle hne Q (by simpa using hab)

/-- Entry 65, **Arrow's theorem**: let `N` be a finite set of voters and let there be at least three
alternatives. A social welfare function, which assigns a complete transitive social preference to every
profile of complete transitive preferences, and which satisfies the Pareto condition and independence of
irrelevant alternatives, has a dictator. -/
theorem arrow [Finite N] (h3 : ∃ a b c : A, a ≠ b ∧ a ≠ c ∧ b ≠ c)
    (F : (N → {r : A → A → Prop | IsWeakOrder r}) → WeakOrder A) (hP : Pareto F) (hI : IIA F) :
    ∃ d, IsDictator F d :=
  arrow_domain h3 ⟨fun _ _ => True, ⟨fun _ _ => Or.inl trivial, fun _ _ _ _ _ => trivial⟩⟩
    (fun _ h S => raise_weak S h) hP hI

theorem exists_linearPref (A : Type*) : ∃ r : A → A → Prop, IsLinearPref r := by
  classical
  letI : LinearOrder A := linearOrderOfSTO (WellOrderingRel (α := A))
  exact ⟨fun x y => x ≤ y, ⟨⟨le_total, fun _ _ _ => le_trans⟩, fun _ _ => le_antisymm⟩⟩

/-- Entry 65, Arrow's theorem when the voters' preferences have no ties. -/
theorem arrow_linear [Finite N] (h3 : ∃ a b c : A, a ≠ b ∧ a ≠ c ∧ b ≠ c)
    (F : (N → {r : A → A → Prop | IsLinearPref r}) → WeakOrder A) (hP : Pareto F) (hI : IIA F) :
    ∃ d, IsDictator F d :=
  arrow_domain h3 (exists_linearPref A) (fun _ h S => raise_linear S h) hP hI

end Arrow

/-! ## The Gibbard-Satterthwaite theorem -/

section GS

/-- No voter can gain by reporting a false preference, whatever the others report. -/
def StrategyProof [DecidableEq N] (f : (N → LinearPref A) → A) : Prop :=
  ∀ (P : N → LinearPref A) (i : N) (q : LinearPref A), (P i).1 (f P) (f (Function.update P i q))

variable [DecidableEq N] {f : (N → LinearPref A) → A}

/-- Strategy-proof rules are monotone: if the chosen `x` falls below nothing new, it stays chosen. -/
theorem StrategyProof.mono [Finite N] (hf : StrategyProof f) {P Q : N → LinearPref A} {x : A}
    (hx : f P = x) (h : ∀ i y, (P i).1 x y → (Q i).1 x y) : f Q = x := by
  classical
  haveI := Fintype.ofFinite N
  have key : ∀ s : Finset N, f (fun i => if i ∈ s then Q i else P i) = x := by
    intro s
    induction s using Finset.induction_on with
    | empty => simpa using hx
    | insert i s hi ih =>
      set R : N → LinearPref A := fun j => if j ∈ s then Q j else P j with hR
      have hR' : (fun j => if j ∈ insert i s then Q j else P j) = Function.update R i (Q i) := by
        funext j
        by_cases hj : j = i
        · subst hj; simp
        · simp [hj, hR]
      rw [hR']
      have h1 := hf R i (Q i)
      have h2 := hf (Function.update R i (Q i)) i (P i)
      have hRi : R i = P i := by simp [hR, hi]
      rw [Function.update_idem, Function.update_self, ← hRi, Function.update_eq_self, ih] at h2
      rw [ih, hRi] at h1
      exact (Q i).2.antisymm _ _ h2 (h i _ h1)
  simpa using key Finset.univ

/-- The profile with the alternatives of `S` moved to the top of every ballot. -/
def raiseP (S : Set A) (P : N → LinearPref A) : N → LinearPref A :=
  fun i => ⟨raise S (P i).1, raise_linear S (P i).2⟩

/-- If everybody puts `S` on top, the choice is in `S`. -/
theorem StrategyProof.mem_top [Finite N] (hf : StrategyProof f) (hs : Function.Surjective f)
    {S : Set A} (hS : S.Nonempty) {P : N → LinearPref A}
    (hP : ∀ i, ∀ x ∈ S, ∀ y ∉ S, Strict (P i).1 x y) : f P ∈ S := by
  by_contra hn
  obtain ⟨x, hx⟩ := hS
  obtain ⟨Q, hQ⟩ := hs x
  -- move `x` to the top: still `x`; on the other hand `f P` stays chosen
  set R : N → LinearPref A := raiseP {x} P
  have h1 : f R = x := hf.mono hQ fun i y _ => by
    have := (P i).2.total x x
    by_cases hy : y = x <;> simp [R, raiseP, raise, hy, or_self_iff.1 this]
  have h2 : f R = f P := hf.mono rfl fun i y hy => by
    have hxn : f P ≠ x := fun h => hn (h ▸ hx)
    have hyx : y ≠ x := by rintro rfl; exact (hP i y hx _ hn).2 hy
    simp [R, raiseP, raise, hxn, hyx, hy]
  exact hn (h2 ▸ h1 ▸ hx)

/-- The social relation built from `f`: `x = y`, or `x` is chosen when `x, y` are moved to the top. -/
def soc (f : (N → LinearPref A) → A) (P : N → LinearPref A) (x y : A) : Prop :=
  x = y ∨ f (raiseP {x, y} P) = x

theorem raise_strict {S : Set A} {r : A → A → Prop} {x y : A} (hx : x ∈ S) (hy : y ∉ S) :
    Strict (raise S r) x y := by simp [Strict, raise, hx, hy]

theorem soc_mem [Finite N] (hf : StrategyProof f) (hs : Function.Surjective f)
    (P : N → LinearPref A) {S : Set A} (hS : S.Nonempty) : f (raiseP S P) ∈ S :=
  hf.mem_top hs hS fun _ _ hx _ hy => raise_strict hx hy

theorem soc_shrink [Finite N] (hf : StrategyProof f) {P : N → LinearPref A} {S T : Set A} {x : A}
    (hT : T ⊆ S) (hx : x ∈ T) (h : f (raiseP S P) = x) : f (raiseP T P) = x :=
  hf.mono h fun i y hy => by
    have hxS := hT hx
    have : y ∈ T → y ∈ S := fun h => hT h
    simp only [raiseP, raise, hx, hxS, true_and, true_iff] at hy ⊢
    tauto

theorem soc_weak [Finite N] (hf : StrategyProof f) (hs : Function.Surjective f)
    (P : N → LinearPref A) : IsWeakOrder (soc f P) := by
  constructor
  · intro x y
    have := soc_mem hf hs P (S := {x, y}) ⟨x, by simp⟩
    rcases this with h | h
    · exact Or.inl (Or.inr h)
    · exact Or.inr (Or.inr (by rw [Set.pair_comm]; exact h))
  · intro x y z hxy hyz
    by_cases hxz : x = z
    · exact Or.inl hxz
    rcases hxy with rfl | hxy
    · exact hyz
    rcases hyz with rfl | hyz
    · exact Or.inr hxy
    by_cases hne : x = y
    · subst hne; exact Or.inr hyz
    by_cases hne' : y = z
    · subst hne'; exact Or.inr hxy
    rcases soc_mem hf hs P (S := {x, y, z}) ⟨x, by simp⟩ with h | h | h
    · exact Or.inr (soc_shrink hf (by intro a; simp; tauto) (by simp) h)
    · have := soc_shrink hf (T := {x, y}) (by intro a; simp; tauto) (by simp) h
      exact absurd (hxy.symm.trans this) hne
    · have := soc_shrink hf (T := {y, z}) (by intro a; simp; tauto) (by simp) h
      exact absurd (hyz.symm.trans this) hne'

/-- Entry 66, **Gibbard-Satterthwaite theorem**: let `N` be a finite set of voters who have preferences
without ties over at least three alternatives. If a social choice function `f` is onto and
strategy-proof, there is a voter `d` whose most preferred alternative is always chosen. -/
theorem gibbard_satterthwaite [Finite N] (h3 : ∃ a b c : A, a ≠ b ∧ a ≠ c ∧ b ≠ c)
    (hs : Function.Surjective f) (hf : StrategyProof f) :
    ∃ d, ∀ P : N → LinearPref A, ∀ a, (P d).1 (f P) a := by
  let F : (N → {r : A → A → Prop | IsLinearPref r}) → WeakOrder A :=
    fun P => ⟨soc f P, soc_weak hf hs P⟩
  have hP : Pareto F := by
    intro P x y h
    rw [(F P).2.strict_iff]
    have hne : x ≠ y := by
      rintro rfl
      obtain ⟨a, b, c, hab, -⟩ := h3
      obtain ⟨Q, hQ⟩ := hs a
      obtain ⟨Q', hQ'⟩ := hs b
      by_cases hN : Nonempty N
      · obtain ⟨i⟩ := hN; exact (h i).2 (h i).1
      · rw [not_nonempty_iff] at hN
        exact hab (hQ.symm.trans ((congrArg f (Subsingleton.elim _ _)).trans hQ'))
    have h1 : f (raiseP {x, y} P) ∈ ({x} : Set A) := by
      refine hf.mem_top hs ⟨x, rfl⟩ fun i a ha b hb => ?_
      rw [Set.mem_singleton_iff] at ha hb
      subst ha
      have := h i
      unfold Strict at this
      by_cases hby : b = y
      · subst hby; simp [Strict, raiseP, raise, this.1, this.2]
      · simp [Strict, raiseP, raise, hb, hby]
    rintro (h2 | h2)
    · exact hne h2.symm
    · rw [Set.pair_comm] at h2
      exact hne (h1.symm.trans h2)
  have hI : IIA F := by
    have key : ∀ P Q : N → LinearPref A, ∀ x y, (∀ i, (P i).1 x y ↔ (Q i).1 x y) →
        soc f P x y → soc f Q x y := by
      rintro P Q x y h (h1 | h1)
      · exact Or.inl h1
      · refine Or.inr (hf.mono h1 fun i a ha => ?_)
        have := h i
        have hx := or_self_iff.1 ((Q i).2.total x x)
        by_cases hax : a = x
        · subst hax; simp [raiseP, raise, hx]
        · by_cases hay : a = y
          · subst hay; simpa [raiseP, raise, this] using ha
          · simp [raiseP, raise, hax, hay]
    exact fun P Q x y h => ⟨key P Q x y fun i => (h i).1, key Q P x y fun i => (h i).1.symm⟩
  obtain ⟨d, hd⟩ := arrow_linear h3 F hP hI
  refine ⟨d, fun P a => ?_⟩
  by_contra hn
  have h1 := hd P a (f P) (((P d).2.strict_iff).2 hn)
  refine h1.2 (Or.inr (hf.mono rfl fun i y hy => ?_))
  by_cases h : y = f P ∨ y = a
  · rcases h with h | h <;> subst h <;> simp [raiseP, raise, hy]
  · push Not at h
    simp [raiseP, raise, h.1, h.2]

end GS

end Discipline.SocialChoice
