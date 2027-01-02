import Mathlib.GroupTheory.QuotientGroup.Basic
import Mathlib.GroupTheory.NoncommPiCoprod
import Mathlib.Algebra.Group.Subgroup.Pointwise
import Mathlib.Order.OrderIsoNat
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Tactic

/-! # The Krull-Schmidt theorem for groups -/

namespace Thousand.AlgebraKrullSchmidt

/-- A group is indecomposable if it is nontrivial and not the (internal) direct product of two
nontrivial normal subgroups. -/
def Indecomposable (G : Type*) [Group G] : Prop :=
  Nontrivial G ∧ ∀ H K : Subgroup G, H.Normal → K.Normal → H ⊓ K = ⊥ → H ⊔ K = ⊤ → H = ⊥ ∨ K = ⊥

/-- The ascending and the descending chain condition for the normal subgroups of `G`. -/
def FiniteChains (G : Type*) [Group G] : Prop :=
  WellFoundedGT {N : Subgroup G // N.Normal} ∧ WellFoundedLT {N : Subgroup G // N.Normal}

section Fitting

variable {A : Type*} [Group A]

/-- A normal endomorphism: it commutes with all inner automorphisms. -/
def NormalEnd (f : A →* A) : Prop := ∀ g x, f (g * x * g⁻¹) = g * f x * g⁻¹

theorem NormalEnd.pow {f : A →* A} (hf : NormalEnd f) (n : ℕ) (g x : A) :
    f^[n] (g * x * g⁻¹) = g * f^[n] x * g⁻¹ := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih => rw [Function.iterate_succ_apply, Function.iterate_succ_apply, hf, ih]

/-- The `n`-th iterate as a homomorphism. -/
def iter (f : A →* A) (n : ℕ) : A →* A where
  toFun := f^[n]
  map_one' := by simp
  map_mul' := by simp [iterate_map_mul]

theorem iter_apply (f : A →* A) (n : ℕ) (x : A) : iter f n x = f^[n] x := rfl

/-- **Fitting's lemma** for groups: a normal endomorphism of an indecomposable group with chain
conditions on normal subgroups is bijective or nilpotent. -/
theorem fitting_lemma (hA : Indecomposable A) (hc : FiniteChains A) {f : A →* A} (hf : NormalEnd f) :
    Function.Bijective f ∨ ∃ n, ∀ x, f^[n] x = 1 := by
  obtain ⟨hgt, hlt⟩ := hc
  have hker (n : ℕ) : (iter f n).ker.Normal := inferInstance
  have hran (n : ℕ) : (iter f n).range.Normal := by
    refine ⟨?_⟩
    rintro _ ⟨x, rfl⟩ g
    exact ⟨g * x * g⁻¹, hf.pow n g x⟩
  let K : ℕ →o {N : Subgroup A // N.Normal} := ⟨fun n => ⟨(iter f n).ker, hker n⟩, by
    refine monotone_nat_of_le_succ fun n x hx => ?_
    have hx' : f^[n] x = 1 := hx
    change f^[n + 1] x = 1
    rw [Function.iterate_succ_apply', hx', map_one]⟩
  let R : ℕ →o {N : Subgroup A // N.Normal}ᵒᵈ := ⟨fun n => OrderDual.toDual ⟨(iter f n).range, hran n⟩, by
    refine monotone_nat_of_le_succ fun n => ?_
    rintro _ ⟨x, rfl⟩
    exact ⟨f x, rfl⟩⟩
  obtain ⟨n₁, h₁⟩ := WellFoundedGT.monotone_chain_condition K
  obtain ⟨n₂, h₂⟩ := WellFoundedGT.monotone_chain_condition R
  set n := max n₁ n₂
  have hK (x : A) (hx : f^[n + n] x = 1) : f^[n] x = 1 := by
    have h : K n = K (n + n) := (h₁ n (le_max_left _ _)).symm.trans (h₁ _ (by omega))
    have h' : (iter f n).ker = (iter f (n + n)).ker := congrArg Subtype.val h
    have : x ∈ (iter f (n + n)).ker := hx
    rw [← h'] at this; exact this
  have hR (x : A) : ∃ y, f^[n + n] y = f^[n] x := by
    have h : R n = R (n + n) := (h₂ n (le_max_right _ _)).symm.trans (h₂ _ (by omega))
    have h' : (iter f n).range = (iter f (n + n)).range := congrArg Subtype.val h
    have : f^[n] x ∈ (iter f n).range := ⟨x, rfl⟩
    rw [h'] at this; exact this
  have hinf : (iter f n).ker ⊓ (iter f n).range = ⊥ := by
    rw [eq_bot_iff]
    rintro _ ⟨hx, ⟨x, rfl⟩⟩
    have hx' : f^[n] (f^[n] x) = 1 := hx
    rw [← Function.iterate_add_apply] at hx'
    exact Subgroup.mem_bot.2 (hK x hx')
  have hsup : (iter f n).ker ⊔ (iter f n).range = ⊤ := by
    rw [eq_top_iff]
    intro x _
    obtain ⟨y, hy⟩ := hR x
    have h1 : x = x * (f^[n] y)⁻¹ * f^[n] y := by group
    rw [h1]
    refine mul_mem (Subgroup.mem_sup_left ?_) (Subgroup.mem_sup_right ⟨y, rfl⟩)
    change iter f n (x * (f^[n] y)⁻¹) = 1
    rw [map_mul, map_inv, iter_apply, iter_apply, ← Function.iterate_add_apply, hy, mul_inv_cancel]
  rcases hA.2 _ _ (hker n) (hran n) hinf hsup with h | h
  · left
    rw [h, bot_sup_eq] at hsup
    have hinj : Function.Injective (iter f n) := (MonoidHom.ker_eq_bot_iff _).1 h
    have hsur : Function.Surjective (iter f n) := MonoidHom.range_eq_top.1 hsup
    by_cases hn : n = 0
    · -- then the kernels and ranges are constant
      have hone : ∀ x, f x = 1 → x = 1 := by
        intro x hx
        have h3 : K 0 = K 1 := (by
          have := h₁ 1 (by omega); rw [← this]; congr 1; omega)
        have h' : (iter f 0).ker = (iter f 1).ker := congrArg Subtype.val h3
        have : x ∈ (iter f 1).ker := hx
        rw [← h'] at this; exact this
      have hr : ∀ x, ∃ y, f y = x := by
        intro x
        have h3 : R 0 = R 1 := (by
          have := h₂ 1 (by omega); rw [← this]; congr 1; omega)
        have h' : (iter f 0).range = (iter f 1).range := congrArg Subtype.val h3
        have : x ∈ (iter f 0).range := ⟨x, rfl⟩
        rw [h'] at this; exact this
      exact ⟨(injective_iff_map_eq_one f).2 hone, hr⟩
    · obtain ⟨m, hm⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
      constructor
      · intro x y hxy
        refine hinj ?_
        rw [iter_apply, iter_apply, hm, Function.iterate_succ_apply, Function.iterate_succ_apply, hxy]
      · intro x
        obtain ⟨y, hy⟩ := hsur x
        rw [iter_apply, hm, Function.iterate_succ_apply'] at hy
        exact ⟨_, hy⟩
  · right
    refine ⟨n, fun x => ?_⟩
    have : f^[n] x ∈ (iter f n).range := ⟨x, rfl⟩
    rw [h] at this; exact this

/-- If a product of two normal endomorphisms is an automorphism, one factor is an automorphism. -/
theorem bijective_of_mul (hA : Indecomposable A) (hc : FiniteChains A) {f g h : A →* A}
    (hf : NormalEnd f) (hg : NormalEnd g) (hh : NormalEnd h) (hfg : ∀ x, h x = f x * g x)
    (hb : Function.Bijective h) : Function.Bijective f ∨ Function.Bijective g := by
  let e : A ≃* A := MulEquiv.ofBijective h hb
  have he (x : A) : e x = h x := rfl
  have hsymm (a x : A) : e.symm (a * x * a⁻¹) = a * e.symm x * a⁻¹ := by
    rw [MulEquiv.symm_apply_eq, he, hh, ← he, e.apply_symm_apply]
  have hf' : NormalEnd (e.symm.toMonoidHom.comp f) := fun a x => by
    change e.symm (f _) = a * e.symm (f x) * a⁻¹
    rw [hf, hsymm]
  have hg' : NormalEnd (e.symm.toMonoidHom.comp g) := fun a x => by
    change e.symm (g _) = a * e.symm (g x) * a⁻¹
    rw [hg, hsymm]
  have hid (x : A) : e.symm (f x) * e.symm (g x) = x := by
    rw [← map_mul, ← hfg, ← he, e.symm_apply_apply]
  have hback (k : A →* A) (hk : Function.Bijective (e.symm.toMonoidHom.comp k)) :
      Function.Bijective k := by
    have : (k : A → A) = e ∘ (e.symm.toMonoidHom.comp k) := by
      funext x; change _ = e (e.symm (k x)); rw [e.apply_symm_apply]
    rw [this]; exact e.bijective.comp hk
  rcases fitting_lemma hA hc hf' with h1 | ⟨n, hn⟩
  · exact Or.inl (hback f h1)
  rcases fitting_lemma hA hc hg' with h1 | ⟨m, hm⟩
  · exact Or.inr (hback g h1)
  exfalso
  have hinj : Function.Injective (e.symm.toMonoidHom.comp g) := by
    rw [injective_iff_map_eq_one]
    intro x hx
    have hx' : e.symm (g x) = 1 := hx
    have h2 : (e.symm.toMonoidHom.comp f) x = x := by
      have := hid x; rw [hx', mul_one] at this; exact this
    rw [← hn x, Function.iterate_fixed h2]
  obtain ⟨x, hx⟩ := @exists_ne A hA.1 1
  exact hx (hinj.iterate m ((hm x).trans (hm 1).symm))

end Fitting

section Exchange

variable {ι κ : Type*} [DecidableEq ι] [DecidableEq κ] {A : ι → Type*} {B : κ → Type*}
  [∀ i, Group (A i)] [∀ j, Group (B j)]

/-- The projection of a product onto the factors in `S`. -/
noncomputable def proj (S : Finset κ) : (∀ j, B j) →* ∀ j, B j where
  toFun y j := if j ∈ S then y j else 1
  map_one' := by funext j; simp
  map_mul' y z := by funext j; by_cases h : j ∈ S <;> simp [h]

theorem proj_conj (S : Finset κ) (h y : ∀ j, B j) : proj S (h * y * h⁻¹) = h * proj S y * h⁻¹ := by
  funext j; by_cases hj : j ∈ S <;> simp [proj, hj]

theorem proj_insert {S : Finset κ} {j : κ} (hj : j ∉ S) (y : ∀ j, B j) :
    proj (insert j S) y = proj S y * Pi.mulSingle j (y j) := by
  funext k
  by_cases hk : k = j
  · subst hk; simp [proj, hj]
  · simp [proj, hk, Pi.mulSingle_eq_of_ne hk]

variable (e : (∀ i, A i) ≃* (∀ j, B j)) (i : ι)

/-- The composite `A i → ∏ A → ∏ B → ∏ B → ∏ A → A i` with the projection to the factors in `S`. -/
noncomputable def through (S : Finset κ) : A i →* A i :=
  (Pi.evalMonoidHom A i).comp (e.symm.toMonoidHom.comp
    ((proj S).comp (e.toMonoidHom.comp (MonoidHom.mulSingle A i))))

theorem through_apply (S : Finset κ) (x : A i) :
    through e i S x = e.symm (proj S (e (Pi.mulSingle i x))) i := rfl

theorem through_normal (S : Finset κ) : NormalEnd (through e i S) := by
  intro g x
  simp only [through_apply]
  rw [Pi.mulSingle_mul, Pi.mulSingle_mul, Pi.mulSingle_inv, map_mul e, map_mul e, map_inv e,
    proj_conj, map_mul e.symm, map_mul e.symm, map_inv e.symm, e.symm_apply_apply]
  simp

/-- The homomorphism `A i → B j`. -/
noncomputable def toB (j : κ) : A i →* B j :=
  (Pi.evalMonoidHom B j).comp (e.toMonoidHom.comp (MonoidHom.mulSingle A i))

theorem through_singleton (j : κ) (x : A i) :
    through e i {j} x = toB e.symm j i (toB e i j x) := by
  rw [through_apply]
  change _ = e.symm (Pi.mulSingle j (e (Pi.mulSingle i x) j)) i
  refine congrFun (congrArg e.symm ?_) i
  funext k
  by_cases hk : k = j
  · subst hk; simp [proj]
  · simp [proj, hk, Pi.mulSingle_eq_of_ne hk]

theorem exists_bijective [Fintype κ] (hA : Indecomposable (A i)) (hc : FiniteChains (A i)) :
    ∃ j, Function.Bijective (through e i {j}) := by
  have key : ∀ S : Finset κ, Function.Bijective (through e i S) →
      ∃ j, Function.Bijective (through e i {j}) := by
    intro S
    induction S using Finset.induction_on with
    | empty =>
      intro h
      exfalso
      obtain ⟨x, hx⟩ := @exists_ne _ hA.1 1
      refine hx (h.1 ?_)
      have : ∀ x, through e i ∅ x = 1 := fun x => by
        have h0 : proj ∅ (e (Pi.mulSingle i x)) = 1 := by funext j; simp [proj]
        rw [through_apply, h0]; simp
      rw [this, this]
    | insert j S hj ih =>
      intro h
      have hmul (x : A i) : through e i (insert j S) x = through e i S x * through e i {j} x := by
        rw [through_singleton, through_apply, proj_insert hj, map_mul]; rfl
      rcases bijective_of_mul hA hc (through_normal e i S) (through_normal e i {j})
        (through_normal e i (insert j S)) hmul h with h1 | h1
      · exact ih h1
      · exact ⟨j, h1⟩
  refine key Finset.univ ?_
  have : ∀ x, through e i Finset.univ x = x := fun x => by
    have h0 : ∀ y : ∀ j, B j, proj Finset.univ y = y := fun y => by funext j; simp [proj]
    rw [through_apply, h0, e.symm_apply_apply, Pi.mulSingle_eq_same]
  exact ⟨fun x y h => by rwa [this, this] at h, fun x => ⟨x, this x⟩⟩

theorem toB_symm_bijective {j : κ} (hA : Nontrivial (A i)) (hB : Indecomposable (B j))
    (h : Function.Bijective (through e i {j})) : Function.Bijective (toB e.symm j i) := by
  set u := toB e i j
  set v := toB e.symm j i
  have hvu : ∀ x, through e i {j} x = v (u x) := through_singleton e i j
  have hran : u.range.Normal := by
    refine ⟨?_⟩
    rintro _ ⟨x, rfl⟩ y
    set w := e.symm (Pi.mulSingle j y) with hw
    refine ⟨w i * x * (w i)⁻¹, ?_⟩
    have h1 : Pi.mulSingle i (w i * x * (w i)⁻¹) = w * Pi.mulSingle i x * w⁻¹ := by
      funext k
      by_cases hk : k = i
      · subst hk; simp
      · simp [Pi.mulSingle_eq_of_ne hk]
    change e (Pi.mulSingle i (w i * x * (w i)⁻¹)) j = y * e (Pi.mulSingle i x) j * y⁻¹
    rw [h1, map_mul, map_mul, map_inv, hw, e.apply_symm_apply]
    simp
  have hinf : u.range ⊓ v.ker = ⊥ := by
    rw [eq_bot_iff]
    rintro _ ⟨⟨x, rfl⟩, hx⟩
    have h1 : through e i {j} x = through e i {j} 1 := by rw [hvu, map_one]; exact hx
    rw [h.1 h1, map_one]; exact Subgroup.one_mem _
  have hsup : u.range ⊔ v.ker = ⊤ := by
    rw [eq_top_iff]
    intro y _
    obtain ⟨x, hx⟩ := h.2 (v y)
    rw [hvu] at hx
    have h1 : y = u x * ((u x)⁻¹ * y) := by group
    rw [h1]
    refine mul_mem (Subgroup.mem_sup_left ⟨x, rfl⟩) (Subgroup.mem_sup_right ?_)
    rw [MonoidHom.mem_ker, map_mul, map_inv, hx, inv_mul_cancel]
  rcases hB.2 _ _ hran inferInstance hinf hsup with h1 | h1
  · exfalso
    obtain ⟨x, hx⟩ := exists_ne (1 : A i)
    refine hx (h.1 ?_)
    have h2 : u x = 1 := by
      have : u x ∈ u.range := ⟨x, rfl⟩
      rw [h1] at this; exact this
    rw [hvu, hvu, h2, map_one, map_one, map_one]
  · refine ⟨(MonoidHom.ker_eq_bot_iff _).1 h1, fun x => ?_⟩
    obtain ⟨y, hy⟩ := h.2 x
    exact ⟨u y, by rw [← hvu, hy]⟩

/-- Extension by `1`. -/
noncomputable def extend (i : ι) : (∀ k : {k // k ≠ i}, A k) →* ∀ k, A k where
  toFun x k := if h : k = i then 1 else x ⟨k, h⟩
  map_one' := by funext k; by_cases h : k = i <;> simp [h]
  map_mul' x y := by funext k; by_cases h : k = i <;> simp [h]

theorem extend_same (i : ι) (x : ∀ k : {k // k ≠ i}, A k) : extend i x i = 1 := by simp [extend]

theorem extend_ne (i : ι) (x : ∀ k : {k // k ≠ i}, A k) (k : {k // k ≠ i}) : extend i x k = x k := by
  simp [extend, k.2]

/-- Cancellation: if `B j → A i` is bijective, the products of the other factors are isomorphic. -/
theorem cancel {j : κ} (h : Function.Bijective (toB e.symm j i)) :
    Nonempty ((∀ k : {k // k ≠ i}, A k) ≃* ∀ l : {l // l ≠ j}, B l) := by
  let θ : (∀ k : {k // k ≠ i}, A k) →* ∀ l : {l // l ≠ j}, B l :=
    { toFun := fun x l => e (extend i x) l
      map_one' := by funext l; simp
      map_mul' := fun x y => by funext l; simp }
  have hθ (x) (l : {l // l ≠ j}) : θ x l = e (extend i x) l := rfl
  refine ⟨MulEquiv.ofBijective θ ⟨?_, ?_⟩⟩
  · rw [injective_iff_map_eq_one]
    intro x hx
    have h1 : e (extend i x) = Pi.mulSingle j (e (extend i x) j) := by
      funext l
      by_cases hl : l = j
      · subst hl; simp
      · rw [Pi.mulSingle_eq_of_ne hl]; exact congrFun hx ⟨l, hl⟩
    have h2 : toB e.symm j i (e (extend i x) j) = 1 := by
      change e.symm (Pi.mulSingle j (e (extend i x) j)) i = 1
      rw [← h1, e.symm_apply_apply, extend_same]
    rw [(injective_iff_map_eq_one _).1 h.1 _ h2, Pi.mulSingle_one] at h1
    have h3 : extend i x = 1 := by simpa using h1
    funext k
    rw [← extend_ne i x k, h3]; rfl
  · intro y
    set w := e.symm (extend j y)
    obtain ⟨b, hb⟩ := h.2 (w i)⁻¹
    set x := w * e.symm (Pi.mulSingle j b) with hx
    have hxi : x i = 1 := by
      have : e.symm (Pi.mulSingle j b) i = (w i)⁻¹ := hb
      rw [hx, Pi.mul_apply, this, mul_inv_cancel]
    refine ⟨fun k => x k, ?_⟩
    have h1 : extend i (fun k : {k // k ≠ i} => x k) = x := by
      funext k
      by_cases hk : k = i
      · subst hk; rw [extend_same, hxi]
      · exact extend_ne i _ ⟨k, hk⟩
    funext l
    rw [hθ, h1, hx, map_mul, e.apply_symm_apply, e.apply_symm_apply, Pi.mul_apply,
      Pi.mulSingle_eq_of_ne l.2, mul_one, extend_ne]

end Exchange

/-- Uniqueness part of the Krull-Schmidt theorem: an isomorphism between two finite products of
indecomposable groups, those of the first product satisfying the chain conditions, gives a bijection
between the factors such that corresponding factors are isomorphic. -/
theorem unique_factors : ∀ (n : ℕ) {ι κ : Type} [Fintype ι] [Fintype κ] {A : ι → Type*} {B : κ → Type*}
    [∀ i, Group (A i)] [∀ j, Group (B j)], Fintype.card ι = n →
    (∀ i, Indecomposable (A i)) → (∀ i, FiniteChains (A i)) → (∀ j, Indecomposable (B j)) →
    Nonempty ((∀ i, A i) ≃* ∀ j, B j) → ∃ σ : ι ≃ κ, ∀ i, Nonempty (A i ≃* B (σ i)) := by
  classical
  intro n
  induction n with
  | zero =>
    intro ι κ _ _ A B _ _ hn hA hc hB ⟨e⟩
    have hι : IsEmpty ι := Fintype.card_eq_zero_iff.1 hn
    have hκ : IsEmpty κ := ⟨fun j => by
      obtain ⟨x, hx⟩ := @exists_ne _ (hB j).1 1
      have : e.symm (Pi.mulSingle j x) = e.symm 1 := Subsingleton.elim _ _
      have := congrFun (e.symm.injective this) j
      simp at this
      exact hx this⟩
    exact ⟨Equiv.equivOfIsEmpty ι κ, fun i => hι.elim i⟩
  | succ n ih =>
    intro ι κ _ _ A B _ _ hn hA hc hB ⟨e⟩
    have hι : Nonempty ι := Fintype.card_pos_iff.1 (by omega)
    obtain ⟨i⟩ := hι
    obtain ⟨j, hj⟩ := exists_bijective e i (hA i) (hc i)
    have hv := toB_symm_bijective e i (hA i).1 (hB j) hj
    obtain ⟨σ, hσ⟩ := ih (ι := {k // k ≠ i}) (κ := {l // l ≠ j}) (A := fun k => A k)
      (B := fun l => B l) (by rw [Fintype.card_subtype_compl]; simp [hn]) (fun k => hA k)
      (fun k => hc k) (fun l => hB l) (cancel e i hv)
    let τ : ι ≃ κ := (Equiv.optionSubtypeNe i).symm.trans
      ((Equiv.optionCongr σ).trans (Equiv.optionSubtypeNe j))
    refine ⟨τ, fun k => ?_⟩
    by_cases hk : k = i
    · subst hk
      have : τ k = j := by simp [τ]
      rw [this]
      exact ⟨(MulEquiv.ofBijective _ hv).symm⟩
    · have : τ k = σ ⟨k, hk⟩ := by simp [τ, Equiv.optionSubtypeNe_symm_of_ne hk]
      rw [this]
      exact hσ ⟨k, hk⟩

/-! ## Existence -/

section Existence

variable {G : Type*} [Group G]

theorem FiniteChains.of_injective (hG : FiniteChains G) {A : Type*} [Group A] (f : A →* G)
    (hf : Function.Injective f) (h : ∀ S : Subgroup A, S.Normal → (S.map f).Normal) :
    FiniteChains A := by
  obtain ⟨h1, h2⟩ := hG
  let F : {N : Subgroup A // N.Normal} → {N : Subgroup G // N.Normal} := fun S => ⟨S.1.map f, h _ S.2⟩
  have hF : StrictMono F := fun S T hST => (Subgroup.map_lt_map_iff_of_injective hf).2 hST
  exact ⟨hF.wellFoundedGT, hF.wellFoundedLT⟩

/-- `G` is the internal direct product of the normal subgroups `H i`: multiplication is an isomorphism
from the product of the `H i` to `G`, extending the inclusions. -/
def IsInternalProduct {ι : Type} [DecidableEq ι] (H : ι → Subgroup G) : Prop :=
  (∀ i, (H i).Normal) ∧ ∃ e : (∀ i, H i) ≃* G, ∀ i (x : H i), e (Pi.mulSingle i x) = x

/-- Every normal subgroup of `N` is normal in `G`. -/
def Hereditary (N : Subgroup G) : Prop := ∀ S : Subgroup N, S.Normal → (S.map N.subtype).Normal

/-- The version of `IsInternalProduct` for a subgroup `N`. -/
def Decomposes (N : Subgroup G) : Prop :=
  ∃ (ι : Type) (_ : Fintype ι) (_ : DecidableEq ι) (H : ι → Subgroup G),
    (∀ i, (H i).Normal) ∧ (∀ i, Indecomposable (H i)) ∧
      ∃ e : (∀ i, H i) ≃* N, ∀ i (x : H i), (e (Pi.mulSingle i x) : G) = x

theorem decomposes_sup {A B : Subgroup G} [hA : A.Normal] [hB : B.Normal] (hAB : Disjoint A B)
    (dA : Decomposes A) (dB : Decomposes B) : Decomposes (A ⊔ B) := by
  obtain ⟨ι, _, _, H, h1, h2, e, he⟩ := dA
  obtain ⟨κ, _, _, K, k1, k2, f, hf⟩ := dB
  have hcomm (a : A) (b : B) : (a : G) * b = b * a :=
    Subgroup.commute_of_normal_of_disjoint A B hA hB hAB a b a.2 b.2
  let Φ : (∀ s : ι ⊕ κ, (Sum.elim H K s : Subgroup G)) →* G :=
    { toFun := fun x => (e fun i => x (Sum.inl i) : G) * (f fun j => x (Sum.inr j) : G)
      map_one' := by
        have e1 : (e fun i => (1 : ∀ s : ι ⊕ κ, (Sum.elim H K s : Subgroup G)) (Sum.inl i)) = 1 := map_one e
        have f1 : (f fun i => (1 : ∀ s : ι ⊕ κ, (Sum.elim H K s : Subgroup G)) (Sum.inr i)) = 1 := map_one f
        rw [e1, f1]; simp
      map_mul' := fun x y => by
        have e1 : (e fun i => (x * y) (Sum.inl i)) =
          e (fun i => x (Sum.inl i)) * e (fun i => y (Sum.inl i)) := map_mul e _ _
        have f1 : (f fun i => (x * y) (Sum.inr i)) =
          f (fun i => x (Sum.inr i)) * f (fun i => y (Sum.inr i)) := map_mul f _ _
        rw [e1, f1, Subgroup.coe_mul, Subgroup.coe_mul]
        exact Commute.mul_mul_mul_comm (hcomm _ _) _ _ }
  have hinj : Function.Injective Φ := by
    rw [injective_iff_map_eq_one]
    intro x hx
    have hx' : (e fun i => x (Sum.inl i) : G) * (f fun j => x (Sum.inr j) : G) = 1 := hx
    have h3 : (e fun i => x (Sum.inl i) : G) ∈ B := by
      rw [eq_inv_of_mul_eq_one_left hx']; exact inv_mem (f _).2
    have h4 : (e fun i => x (Sum.inl i) : G) = 1 :=
      Subgroup.mem_bot.1 (hAB.le_bot ⟨(e _).2, h3⟩)
    rw [h4, one_mul] at hx'
    have h5 : (fun i => x (Sum.inl i)) = 1 := e.map_eq_one_iff.1 (Subtype.ext h4)
    have h6 : (fun i => x (Sum.inr i)) = 1 := f.map_eq_one_iff.1 (Subtype.ext hx')
    funext s
    rcases s with i | j
    · exact congrFun h5 i
    · exact congrFun h6 j
  have hran : Φ.range = A ⊔ B := by
    apply le_antisymm
    · rintro _ ⟨x, rfl⟩
      exact mul_mem (Subgroup.mem_sup_left (e _).2) (Subgroup.mem_sup_right (f _).2)
    · intro g hg
      obtain ⟨a, ha, b, hb, rfl⟩ := Subgroup.mem_sup_of_normal_left.1 hg
      refine ⟨Sum.rec (e.symm ⟨a, ha⟩) (f.symm ⟨b, hb⟩), ?_⟩
      change (e (e.symm ⟨a, ha⟩) : G) * (f (f.symm ⟨b, hb⟩) : G) = a * b
      rw [e.apply_symm_apply, f.apply_symm_apply]
  refine ⟨ι ⊕ κ, inferInstance, inferInstance, Sum.elim H K, ?_, ?_,
    (MonoidHom.ofInjective hinj).trans (MulEquiv.subgroupCongr hran), ?_⟩
  · rintro (i | j)
    exacts [h1 i, k1 j]
  · rintro (i | j)
    exacts [h2 i, k2 j]
  · rintro (i | j) x
    · change (e fun k => (Pi.mulSingle (Sum.inl i) x : ∀ s, (Sum.elim H K s : Subgroup G)) (Sum.inl k) : G) *
        (f fun k => (Pi.mulSingle (Sum.inl i) x : ∀ s, (Sum.elim H K s : Subgroup G)) (Sum.inr k) : G) = x
      have e1 : (fun k => (Pi.mulSingle (Sum.inl i) x : ∀ s, (Sum.elim H K s : Subgroup G)) (Sum.inl k)) =
          Pi.mulSingle i x := by
        funext k
        by_cases hk : k = i
        · subst hk; rw [Pi.mulSingle_eq_same]; exact (Pi.mulSingle_eq_same (M := fun i => H i) k x).symm
        · rw [Pi.mulSingle_eq_of_ne (by simpa using hk)]; exact (Pi.mulSingle_eq_of_ne (M := fun i => H i) hk x).symm
      have f1 : (fun k => (Pi.mulSingle (Sum.inl i) x : ∀ s, (Sum.elim H K s : Subgroup G)) (Sum.inr k)) = 1 := by
        funext k
        rw [Pi.mulSingle_eq_of_ne (by simp)]; rfl
      have g1 : (f 1 : G) = 1 := congrArg Subtype.val (map_one f)
      rw [e1, f1]
      exact (congrArg₂ (· * ·) (he i x) g1).trans (mul_one _)
    · change (e fun k => (Pi.mulSingle (Sum.inr j) x : ∀ s, (Sum.elim H K s : Subgroup G)) (Sum.inl k) : G) *
        (f fun k => (Pi.mulSingle (Sum.inr j) x : ∀ s, (Sum.elim H K s : Subgroup G)) (Sum.inr k) : G) = x
      have e1 : (fun k => (Pi.mulSingle (Sum.inr j) x : ∀ s, (Sum.elim H K s : Subgroup G)) (Sum.inr k)) =
          Pi.mulSingle j x := by
        funext k
        by_cases hk : k = j
        · subst hk; rw [Pi.mulSingle_eq_same]; exact (Pi.mulSingle_eq_same (M := fun j => K j) k x).symm
        · rw [Pi.mulSingle_eq_of_ne (by simpa using hk)]; exact (Pi.mulSingle_eq_of_ne (M := fun j => K j) hk x).symm
      have f1 : (fun k => (Pi.mulSingle (Sum.inr j) x : ∀ s, (Sum.elim H K s : Subgroup G)) (Sum.inl k)) = 1 := by
        funext k
        rw [Pi.mulSingle_eq_of_ne (by simp)]; rfl
      have g1 : (e 1 : G) = 1 := congrArg Subtype.val (map_one e)
      rw [e1, f1]
      exact (congrArg₂ (· * ·) g1 (hf j x)).trans (one_mul _)

/-- A direct factor of a hereditary normal subgroup is hereditary. -/
theorem hereditary_left {A B : Subgroup G} [hA : A.Normal] [hB : B.Normal] (hAB : Disjoint A B)
    (h : Hereditary (A ⊔ B)) : Hereditary A := by
  intro S hS
  have h1 : (S.map A.subtype) ≤ A := by rintro _ ⟨x, -, rfl⟩; exact x.2
  have h2 : ((S.map A.subtype).subgroupOf (A ⊔ B)).map (A ⊔ B).subtype = S.map A.subtype := by
    rw [Subgroup.subgroupOf_map_subtype, inf_eq_left]; exact h1.trans le_sup_left
  rw [← h2]
  refine h _ ⟨?_⟩
  rintro ⟨s, hs⟩ hsS ⟨g, hg⟩
  rw [Subgroup.mem_subgroupOf] at hsS ⊢
  obtain ⟨a, ha, b, hb, rfl⟩ := Subgroup.mem_sup_of_normal_left.1 hg
  obtain ⟨s', hs', rfl⟩ := hsS
  refine ⟨⟨a, ha⟩ * s' * ⟨a, ha⟩⁻¹, hS.conj_mem _ hs' _, ?_⟩
  have hc : b * s' * b⁻¹ = s' := by
    have : (s' : G) * b = b * s' :=
      Subgroup.commute_of_normal_of_disjoint A B hA hB hAB s' b s'.2 hb
    rw [← this]; group
  change a * s' * a⁻¹ = a * b * s' * (a * b)⁻¹
  calc a * s' * a⁻¹ = a * (b * s' * b⁻¹) * a⁻¹ := by rw [hc]
    _ = _ := by group

theorem decomposes (hG : FiniteChains G) (N : {N : Subgroup G // N.Normal}) :
    Hereditary N.1 → Decomposes N.1 := by
  have := hG.2
  induction N using WellFoundedLT.induction with
  | ind N ih =>
    intro hN
    have hNn := N.2
    by_cases hbot : N.1 = ⊥
    · refine ⟨Empty, inferInstance, inferInstance, fun _ => ⊥, fun i => i.elim, fun i => i.elim, ?_⟩
      rw [hbot]
      exact ⟨{ toFun := fun _ => 1, invFun := fun _ => 1, left_inv := fun _ => Subsingleton.elim _ _,
               right_inv := fun _ => Subsingleton.elim _ _, map_mul' := fun _ _ => by simp },
        fun i => i.elim⟩
    by_cases hind : Indecomposable N.1
    · refine ⟨Unit, inferInstance, inferInstance, fun _ => N.1, fun _ => N.2, fun _ => hind,
        MulEquiv.funUnique Unit N.1, fun i x => ?_⟩
      simp
    have hnt : Nontrivial N.1 := (Subgroup.nontrivial_iff_ne_bot _).2 hbot
    simp only [Indecomposable, hnt, true_and] at hind
    push Not at hind
    obtain ⟨A, B, hA, hB, hinf, hsup, hA0, hB0⟩ := hind
    have hA' := hN A hA
    have hB' := hN B hB
    have hdis : Disjoint (A.map N.1.subtype) (B.map N.1.subtype) := by
      rw [disjoint_iff, ← Subgroup.map_inf _ _ _ N.1.subtype_injective, hinf, Subgroup.map_bot]
    have hsup' : A.map N.1.subtype ⊔ B.map N.1.subtype = N.1 := by
      rw [← Subgroup.map_sup, hsup, ← MonoidHom.range_eq_map, Subgroup.range_subtype]
    have hA1 : A.map N.1.subtype ≠ ⊥ := by
      rwa [Ne, Subgroup.map_eq_bot_iff_of_injective _ N.1.subtype_injective]
    have hB1 : B.map N.1.subtype ≠ ⊥ := by
      rwa [Ne, Subgroup.map_eq_bot_iff_of_injective _ N.1.subtype_injective]
    have hltA : A.map N.1.subtype < N.1 := by
      refine lt_of_le_of_ne (le_sup_left.trans hsup'.le) fun h => hB1 ?_
      refine le_bot_iff.1 ((le_inf ?_ le_rfl).trans hdis.le_bot)
      rw [h]; exact le_sup_right.trans hsup'.le
    have hltB : B.map N.1.subtype < N.1 := by
      refine lt_of_le_of_ne (le_sup_right.trans hsup'.le) fun h => hA1 ?_
      refine le_bot_iff.1 ((le_inf le_rfl ?_).trans hdis.le_bot)
      rw [h]; exact le_sup_left.trans hsup'.le
    have hN1 : Hereditary (A.map N.1.subtype ⊔ B.map N.1.subtype) := by rw [hsup']; exact hN
    have hN2 : Hereditary (B.map N.1.subtype ⊔ A.map N.1.subtype) := by rw [sup_comm]; exact hN1
    have d := decomposes_sup hdis
      (ih ⟨_, hA'⟩ hltA (hereditary_left hdis hN1)) (ih ⟨_, hB'⟩ hltB (hereditary_left hdis.symm hN2))
    rwa [hsup'] at d

end Existence

/-- Renumbering the factors of a product. -/
theorem reindex {ι κ : Type} [DecidableEq ι] [DecidableEq κ] (A : ι → Type*) [∀ i, Group (A i)]
    (τ : κ ≃ ι) : ∃ r : (∀ k, A (τ k)) ≃* ∀ i, A i,
      ∀ k x, r (Pi.mulSingle k x) = Pi.mulSingle (τ k) x := by
  let F : (∀ i, A i) →* ∀ k, A (τ k) :=
    { toFun := fun y k => y (τ k), map_one' := rfl, map_mul' := fun _ _ => rfl }
  have hF : Function.Bijective F := by
    refine ⟨fun x y h => ?_, fun x => ?_⟩
    · funext i
      obtain ⟨k, rfl⟩ := τ.surjective i
      exact congrFun h k
    · refine ⟨Equiv.piCongrLeft A τ x, ?_⟩
      funext k
      exact Equiv.piCongrLeft_apply_apply A τ x k
  refine ⟨(MulEquiv.ofBijective F hF).symm, fun k x => ?_⟩
  rw [MulEquiv.symm_apply_eq]
  funext l
  change _ = Pi.mulSingle (τ k) x (τ l)
  by_cases hl : l = k
  · subst hl; simp
  · rw [Pi.mulSingle_eq_of_ne hl, Pi.mulSingle_eq_of_ne (by simpa using hl)]

/-- Q2226709, **Krull-Schmidt theorem**: let `G` be a group that satisfies the ascending and the
descending chain condition on normal subgroups. Then `G` is the internal direct product of finitely many
indecomposable normal subgroups, and the decomposition is unique up to order and isomorphism: for any two
such decompositions there is a bijection between the factors such that corresponding factors are
isomorphic. -/
theorem krull_schmidt {G : Type*} [Group G] (hG : FiniteChains G) :
    (∃ (n : ℕ) (H : Fin n → Subgroup G), IsInternalProduct H ∧ ∀ i, Indecomposable (H i)) ∧
    ∀ (m n : ℕ) (H : Fin m → Subgroup G) (K : Fin n → Subgroup G),
      IsInternalProduct H → (∀ i, Indecomposable (H i)) →
      IsInternalProduct K → (∀ j, Indecomposable (K j)) →
        ∃ σ : Fin m ≃ Fin n, ∀ i, Nonempty (H i ≃* K (σ i)) := by
  constructor
  · have htop : Hereditary (⊤ : Subgroup G) := fun S hS =>
      hS.map _ (fun g => ⟨⟨g, trivial⟩, rfl⟩)
    obtain ⟨ι, _, _, H, h1, h2, e, he⟩ := decomposes hG ⟨⊤, inferInstance⟩ htop
    let τ := Fintype.equivFin ι
    refine ⟨Fintype.card ι, fun k => H (τ.symm k), ⟨fun k => h1 _, ?_⟩, fun k => h2 _⟩
    obtain ⟨r, h3⟩ := reindex (fun i => H i) τ.symm
    refine ⟨r.trans (e.trans Subgroup.topEquiv), fun k x => ?_⟩
    change ((e (r (Pi.mulSingle k x)) : (⊤ : Subgroup G)) : G) = x
    rw [h3, he]
  · rintro m n H K ⟨h1, e, he⟩ hH ⟨-, f, -⟩ hK
    refine unique_factors m (by simp) hH (fun i => ?_) hK ⟨e.trans f.symm⟩
    refine hG.of_injective (H i).subtype (H i).subtype_injective fun S hS => ⟨?_⟩
    rintro _ ⟨s, hs, rfl⟩ g
    obtain ⟨y, rfl⟩ := e.surjective g
    refine ⟨y i * s * (y i)⁻¹, hS.conj_mem _ hs _, ?_⟩
    have h3 : Pi.mulSingle i (y i * s * (y i)⁻¹) = y * Pi.mulSingle i s * y⁻¹ := by
      funext k
      by_cases hk : k = i
      · subst hk; simp
      · simp [Pi.mulSingle_eq_of_ne hk]
    change ((y i * s * (y i)⁻¹ : H i) : G) = e y * (s : G) * (e y)⁻¹
    rw [← he i, h3, map_mul, map_mul, map_inv, he]

section ExchangeProperty

variable {G : Type*} [Group G]

/-- The factors of an internal product inherit the chain conditions. -/
theorem IsInternalProduct.finiteChains (hG : FiniteChains G) {ι : Type} [DecidableEq ι] {H : ι → Subgroup G}
    (hH : IsInternalProduct H) (i : ι) : FiniteChains (H i) := by
  obtain ⟨-, e, he⟩ := hH
  refine hG.of_injective (H i).subtype (H i).subtype_injective fun S hS => ⟨?_⟩
  rintro _ ⟨s, hs, rfl⟩ g
  obtain ⟨y, rfl⟩ := e.surjective g
  refine ⟨y i * s * (y i)⁻¹, hS.conj_mem _ hs _, ?_⟩
  have h3 : Pi.mulSingle i (y i * s * (y i)⁻¹) = y * Pi.mulSingle i s * y⁻¹ := by
    funext k
    by_cases hk : k = i
    · subst hk; simp
    · simp [Pi.mulSingle_eq_of_ne hk]
  change ((y i * s * (y i)⁻¹ : H i) : G) = e y * (s : G) * (e y)⁻¹
  rw [← he i, h3, map_mul, map_mul, map_inv, he]

theorem IsInternalProduct.reindex {ι κ : Type} [DecidableEq ι] [DecidableEq κ] {H : ι → Subgroup G}
    (hH : IsInternalProduct H) (τ : κ ≃ ι) : IsInternalProduct fun k => H (τ k) := by
  obtain ⟨h1, e, he⟩ := hH
  obtain ⟨r, hr⟩ := AlgebraKrullSchmidt.reindex (fun i => H i) τ
  refine ⟨fun k => h1 _, r.trans e, fun k x => ?_⟩
  change e (r (Pi.mulSingle k x)) = x
  rw [hr, he]

/-- Replacement of one factor: if the projection of the normal subgroup `N j` to the factor `M j` is
bijective, then `M j` can be replaced by `N j`. -/
theorem replace {ι : Type} [DecidableEq ι] {M N : ι → Subgroup G} (hM : ∀ i, (M i).Normal)
    (e : (∀ i, M i) ≃* G) (he : ∀ i (x : M i), e (Pi.mulSingle i x) = x) (j : ι) (hNj : (N j).Normal)
    (hN : ∀ k, k ≠ j → N k = M k) (hb : Function.Bijective fun a : N j => e.symm (a : G) j) :
    IsInternalProduct N := by
  let q : G →* M j := (Pi.evalMonoidHom (fun i => M i) j).comp e.symm.toMonoidHom
  have hq (g : G) : q g = e.symm g j := rfl
  have hone (a : N j) (ha : q a = 1) : a = 1 := hb.1 (show q a = q (1 : N j) by rw [ha]; exact (map_one q).symm)
  have hdis : Disjoint (N j) q.ker := by
    rw [disjoint_iff, eq_bot_iff]
    rintro a ⟨ha, ha'⟩
    exact Subgroup.mem_bot.2 (congrArg Subtype.val (hone ⟨a, ha⟩ ha'))
  let z : (∀ k, N k) →* ∀ k, M k :=
    { toFun := fun x k => if h : k = j then 1 else ⟨x k, hN k h ▸ (x k).2⟩
      map_one' := by funext k; by_cases h : k = j <;> simp [h]
      map_mul' := fun x y => by funext k; by_cases h : k = j <;> simp [h] }
  have hzj (x) : z x j = 1 := dif_pos rfl
  have hzk (x) (k) (h : k ≠ j) : (z x k : G) = x k := congrArg Subtype.val (dif_neg h)
  have hzq (x) : e (z x) ∈ q.ker := by rw [MonoidHom.mem_ker, hq, e.symm_apply_apply, hzj]
  have hcomm (a : N j) (x) : (a : G) * e (z x) = e (z x) * a :=
    Subgroup.commute_of_normal_of_disjoint (N j) q.ker hNj inferInstance hdis a _ a.2 (hzq x)
  let Φ : (∀ k, N k) →* G :=
    { toFun := fun x => x j * e (z x)
      map_one' := by simp
      map_mul' := fun x y => by
        rw [map_mul z, map_mul e, Pi.mul_apply, Subgroup.coe_mul]
        exact Commute.mul_mul_mul_comm (hcomm (y j) x) _ _ }
  have hΦ (x) : Φ x = x j * e (z x) := rfl
  have hinj : Function.Injective Φ := by
    rw [injective_iff_map_eq_one]
    intro x hx
    rw [hΦ] at hx
    have h1 : x j = 1 := hone _ (by
      have := congrArg q hx
      rwa [map_mul, (hzq x : q (e (z x)) = 1), mul_one, map_one] at this)
    rw [h1, Subgroup.coe_one, one_mul, e.map_eq_one_iff] at hx
    funext k
    by_cases hk : k = j
    · subst hk; exact h1
    · refine Subtype.ext ?_
      rw [← hzk x k hk, hx]; rfl
  have hsur : Function.Surjective Φ := by
    intro g
    obtain ⟨a, ha⟩ := hb.2 (q g)
    have ha' : q a = q g := ha
    set w := e.symm ((a : G)⁻¹ * g) with hw
    have hwj : w j = 1 := by
      rw [hw, ← hq, map_mul, map_inv, ha', inv_mul_cancel]
    let x : ∀ k, N k := fun k => if h : k = j then h ▸ a else ⟨w k, (hN k h).symm ▸ (w k).2⟩
    have hxj : x j = a := dif_pos rfl
    have hxk (k) (h : k ≠ j) : (x k : G) = w k := congrArg Subtype.val (dif_neg h)
    have hzx : z x = w := by
      funext k
      by_cases hk : k = j
      · subst hk; rw [hzj, hwj]
      · exact Subtype.ext ((hzk x k hk).trans (hxk k hk))
    refine ⟨x, ?_⟩
    rw [hΦ, hxj, hzx, hw, e.apply_symm_apply, mul_inv_cancel_left]
  refine ⟨fun k => ?_, MulEquiv.ofBijective Φ ⟨hinj, hsur⟩, fun k x => ?_⟩
  · by_cases hk : k = j
    · subst hk; exact hNj
    · rw [hN k hk]; exact hM k
  · change Φ (Pi.mulSingle k x) = x
    rw [hΦ]
    by_cases hk : k = j
    · subst hk
      have : z (Pi.mulSingle k x) = 1 := by
        funext l
        by_cases hl : l = k
        · subst hl; exact hzj _
        · refine Subtype.ext ((hzk _ l hl).trans ?_)
          rw [Pi.mulSingle_eq_of_ne hl]; rfl
      rw [this, map_one, mul_one, Pi.mulSingle_eq_same]
    · have : z (Pi.mulSingle k x) = Pi.mulSingle k ⟨x, hN k hk ▸ x.2⟩ := by
        funext l
        by_cases hl : l = k
        · subst hl
          refine Subtype.ext ((hzk _ l hk).trans ?_)
          rw [Pi.mulSingle_eq_same, Pi.mulSingle_eq_same]
        · rw [Pi.mulSingle_eq_of_ne hl]
          by_cases hlj : l = j
          · subst hlj; exact hzj _
          · refine Subtype.ext ((hzk _ l hlj).trans ?_)
            rw [Pi.mulSingle_eq_of_ne hl]; rfl
      rw [this, he, Pi.mulSingle_eq_of_ne (Ne.symm hk), Subgroup.coe_one, one_mul]

/-- The factors `H i` for `i < r` and `K (σ i)` for `i ≥ r`. -/
def mix {m n : ℕ} (H : Fin m → Subgroup G) (K : Fin n → Subgroup G) (σ : Fin m ≃ Fin n) (r : ℕ) (i : Fin m) :
    Subgroup G := if (i : ℕ) < r then H i else K (σ i)

/-- One exchange: a factor `H i` can replace a factor `M j`, and `M j` is not one of the other `H k`. -/
theorem exchange_step (hG : FiniteChains G) {ι : Type} [Fintype ι] [DecidableEq ι] {H M : ι → Subgroup G}
    (hH : IsInternalProduct H) (hHi : ∀ i, Indecomposable (H i)) (hM : IsInternalProduct M)
    (hMi : ∀ i, Indecomposable (M i)) (i : ι) : ∃ j, (∀ k, k ≠ i → M j ≠ H k) ∧ Nonempty (H i ≃* M j) ∧
      ∀ N : ι → Subgroup G, N j = H i → (∀ k, k ≠ j → N k = M k) → IsInternalProduct N := by
  have hc := hH.finiteChains hG i
  obtain ⟨hH1, f, hf⟩ := hH
  obtain ⟨hM1, e, he⟩ := hM
  let E := f.trans e.symm
  obtain ⟨j, hj⟩ := exists_bijective E i (hHi i) hc
  have hv := toB_symm_bijective E i (hHi i).1 (hMi j) hj
  have hu : Function.Bijective (toB E i j) := by
    have h1 : (through E i {j} : H i → H i) = toB E.symm j i ∘ toB E i j := funext (through_singleton E i j)
    rw [h1] at hj
    exact (Function.Bijective.of_comp_iff' hv _).1 hj
  have hu' (x : H i) : toB E i j x = e.symm (x : G) j := by
    change e.symm (f (Pi.mulSingle i x)) j = _
    rw [hf]
  refine ⟨j, fun k hk h => ?_, ⟨MulEquiv.ofBijective _ hu⟩, fun N h1 h2 => ?_⟩
  · obtain ⟨y, hy⟩ := @exists_ne _ (hMi j).1 1
    refine hy (hv.1 ((?_ : toB E.symm j i y = 1).trans (map_one _).symm))
    change f.symm (e (Pi.mulSingle j y)) i = 1
    have h3 : (y : G) = f (Pi.mulSingle k ⟨y, h ▸ y.2⟩) := (hf k ⟨y, h ▸ y.2⟩).symm
    rw [he, h3, f.symm_apply_apply, Pi.mulSingle_eq_of_ne (Ne.symm hk)]
  · refine replace hM1 e he j (h1 ▸ hH1 i) h2 ?_
    have h3 : (fun a : N j => e.symm (a : G) j) = toB E i j ∘ MulEquiv.subgroupCongr h1 := by
      funext a; exact (hu' (MulEquiv.subgroupCongr h1 a)).symm
    rw [h3]
    exact hu.comp (MulEquiv.bijective _)

/-- Q2226709, **Krull-Schmidt theorem**, the exchange property: let `G` be a group that satisfies the
ascending and the descending chain condition on normal subgroups, and let `G` be the internal direct product
of the indecomposable subgroups `H 0, …, H (m - 1)` and also of the indecomposable subgroups
`K 0, …, K (n - 1)`. Then the `K j` can be renumbered by a bijection `σ` such that `H i` is isomorphic to
`K (σ i)` for all `i`, and such that for every `r` the group `G` is the internal direct product of the `H i`
with `i < r` and the `K (σ i)` with `i ≥ r`. -/
theorem krull_schmidt_exchange (hG : FiniteChains G) {m n : ℕ} {H : Fin m → Subgroup G}
    {K : Fin n → Subgroup G} (hH : IsInternalProduct H) (hHi : ∀ i, Indecomposable (H i))
    (hK : IsInternalProduct K) (hKi : ∀ j, Indecomposable (K j)) :
    ∃ σ : Fin m ≃ Fin n, (∀ i, Nonempty (H i ≃* K (σ i))) ∧
      ∀ r : ℕ, IsInternalProduct fun i : Fin m => if (i : ℕ) < r then H i else K (σ i) := by
  have key : ∀ r ≤ m, ∃ σ : Fin m ≃ Fin n, (∀ i : Fin m, (i : ℕ) < r → Nonempty (H i ≃* K (σ i))) ∧
      ∀ s ≤ r, IsInternalProduct (mix H K σ s) := by
    intro r
    induction r with
    | zero =>
      intro _
      obtain ⟨σ, -⟩ := (krull_schmidt hG).2 m n H K hH hHi hK hKi
      refine ⟨σ, fun i hi => absurd hi (Nat.not_lt_zero _), fun s hs => ?_⟩
      have : mix H K σ s = fun i => K (σ i) := funext fun i => if_neg (by omega)
      rw [this]; exact hK.reindex σ
    | succ r ih =>
      intro hr
      obtain ⟨σ, h1, h2⟩ := ih (by omega)
      let i : Fin m := ⟨r, hr⟩
      have hMi (k) : Indecomposable (mix H K σ r k) := by
        by_cases hk : (k : ℕ) < r
        · rw [show mix H K σ r k = H k from if_pos hk]; exact hHi k
        · rw [show mix H K σ r k = K (σ k) from if_neg hk]; exact hKi _
      obtain ⟨j, hj, ⟨ε⟩, hrep⟩ := exchange_step hG hH hHi (h2 r le_rfl) hMi i
      have hjr : r ≤ j := by
        by_contra h
        refine hj j (fun h' => h (by rw [h'])) (if_pos (by omega))
      let τ := Equiv.swap i j
      have hτ (k : Fin m) (hk : (k : ℕ) < r) : τ k = k :=
        Equiv.swap_apply_of_ne_of_ne (fun h => by rw [h] at hk; exact lt_irrefl r hk)
          (fun h => by rw [h] at hk; omega)
      have hτ' (k : Fin m) (hk : r ≤ k) : r ≤ τ k := by
        by_contra h
        have h3 := hτ (τ k) (by omega)
        rw [Equiv.swap_apply_self] at h3
        rw [← h3] at h; omega
      have hmix (s : ℕ) (hs : s ≤ r) : mix H K (τ.trans σ) s = fun k => mix H K σ s (τ k) := by
        funext k
        unfold mix
        by_cases hk : (k : ℕ) < r
        · rw [Equiv.trans_apply, hτ k hk]
        · have := hτ' k (by omega)
          rw [if_neg (by omega), if_neg (by omega)]; rfl
      refine ⟨τ.trans σ, fun k hk => ?_, fun s hs => ?_⟩
      · by_cases hk' : (k : ℕ) < r
        · rw [Equiv.trans_apply, hτ k hk']; exact h1 k hk'
        · have hki : k = i := Fin.ext (by change (k : ℕ) = r; omega)
          rw [hki, Equiv.trans_apply, Equiv.swap_apply_left]
          have h3 : mix H K σ r j = K (σ j) := if_neg (by omega)
          exact ⟨ε.trans (MulEquiv.subgroupCongr h3)⟩
      · rcases Nat.lt_or_ge r s with h | h
        · obtain rfl : s = r + 1 := by omega
          have h3 : IsInternalProduct fun k => mix H K (τ.trans σ) (r + 1) (τ k) := by
            refine hrep _ ?_ fun k hk => ?_
            · change mix H K (τ.trans σ) (r + 1) (Equiv.swap i j j) = H i
              rw [Equiv.swap_apply_right]
              exact if_pos (Nat.lt_succ_self r)
            · have h4 : mix H K σ r k = mix H K (τ.trans σ) r (τ k) := by
                rw [hmix r le_rfl]
                change _ = mix H K σ r (Equiv.swap i j (Equiv.swap i j k))
                rw [Equiv.swap_apply_self]
              have h5 : τ k ≠ i := fun h5 => hk (by
                have := congrArg τ h5
                rwa [Equiv.swap_apply_self, Equiv.swap_apply_left] at this)
              have h6 : ((τ k : Fin m) : ℕ) ≠ r := fun h6 => h5 (Fin.ext h6)
              change mix H K (τ.trans σ) (r + 1) (τ k) = _
              rw [h4]
              exact if_congr (by omega) rfl rfl
          have h4 := h3.reindex τ
          simp only [τ, Equiv.swap_apply_self] at h4
          exact h4
        · rw [hmix s h]
          exact (h2 s h).reindex τ
  obtain ⟨σ, h1, h2⟩ := key m le_rfl
  refine ⟨σ, fun i => h1 i i.2, fun r => ?_⟩
  rcases le_total r m with h | h
  · exact h2 r h
  · have h3 : (fun i : Fin m => if (i : ℕ) < r then H i else K (σ i)) = H :=
      funext fun i => if_pos (i.2.trans_le h)
    rw [h3]; exact hH

end ExchangeProperty

/-- The chain conditions hold in particular for finite groups. -/
theorem finiteChains_of_finite (G : Type*) [Group G] [Finite G] : FiniteChains G :=
  ⟨inferInstance, inferInstance⟩

end Thousand.AlgebraKrullSchmidt
