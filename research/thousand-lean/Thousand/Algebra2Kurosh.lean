import Mathlib.GroupTheory.CoprodI
import Mathlib.GroupTheory.Coprod.Basic
import Mathlib.GroupTheory.FreeGroup.Basic
import Mathlib.GroupTheory.GroupAction.Quotient
import Mathlib.Order.WellFounded
import Mathlib.Tactic

/-! # The Kurosh subgroup theorem

Let `H` be a subgroup of a free product `G` of groups `G i`. The group `G` acts on `Ω = G ⧸ H`. In every
orbit of `G i` on `Ω` a point nearest to the point `H` is chosen as base point; this gives a tree and with
it representatives `s ω` of the points. The factors and the free generators are read off from the tree,
and the inverse map from `H` to the abstract free product `M` is found from an action of `G` on `Ω × M`. -/

open Monoid

universe u v

namespace Thousand.Algebra2Kurosh

variable {ι : Type*} {G : ι → Type*} [∀ i, Group (G i)] (H : Subgroup (CoprodI G))

/-- The set of cosets. -/
abbrev Ω := CoprodI G ⧸ H

/-- The coset `H`. -/
def pt : Ω H := QuotientGroup.mk 1

theorem exists_list (x : CoprodI G) :
    ∃ l : List (Σ i, G i), (l.map fun a => (CoprodI.of a.2 : CoprodI G)).prod = x := by
  induction x using CoprodI.induction_on with
  | one => exact ⟨[], rfl⟩
  | of i a => exact ⟨[⟨i, a⟩], by simp⟩
  | mul x y hx hy =>
    obtain ⟨l, rfl⟩ := hx
    obtain ⟨l', rfl⟩ := hy
    exact ⟨l ++ l', by simp⟩

/-- The distance from the coset `H`. -/
theorem exists_dist : ∃ d : Ω H → ℕ, ∀ ω, ω ≠ pt H → ∃ (i : ι) (a : G i),
    d ((CoprodI.of a : CoprodI G) • ω) < d ω := by
  classical
  have hex (ω : Ω H) : ∃ n, ∃ l : List (Σ i, G i), l.length = n ∧
      (l.map fun a => (CoprodI.of a.2 : CoprodI G)).prod • pt H = ω := by
    obtain ⟨x, rfl⟩ := QuotientGroup.mk_surjective ω
    obtain ⟨l, rfl⟩ := exists_list x
    exact ⟨_, l, rfl, by simp [pt, MulAction.Quotient.smul_mk]⟩
  refine ⟨fun ω => Nat.find (hex ω), fun ω hω => ?_⟩
  obtain ⟨l, hl, h⟩ := Nat.find_spec (hex ω)
  match l, hl, h with
  | [], _, h => exact (hω (by simpa using h.symm)).elim
  | ⟨i, a⟩ :: l, hl, h =>
    refine ⟨i, a⁻¹, ?_⟩
    change _ < Nat.find (hex ω)
    rw [← hl]
    refine lt_of_le_of_lt (Nat.find_min' (hex _) ⟨l, rfl, ?_⟩) (by simp)
    rw [← h, smul_smul]
    simp

/-- The choices: for every `i` and every point `ω` a base point `β i ω` of its orbit under `G i` and an
element `g i ω` that carries it to `ω`; a tree, which is given by the branch `p ω` in which one goes from
`ω` towards the point `H`; and the representatives `s ω` read off from it. -/
structure Tree where
  d : Ω H → ℕ
  β : ι → Ω H → Ω H
  g : ∀ i, Ω H → G i
  p : Ω H → ι
  s : Ω H → CoprodI G
  β_smul : ∀ i (a : G i) ω, β i ((CoprodI.of a : CoprodI G) • ω) = β i ω
  g_smul : ∀ i ω, (CoprodI.of (g i ω) : CoprodI G) • β i ω = ω
  g_base : ∀ i ω, β i ω = ω → g i ω = 1
  d_lt : ∀ ω, ω ≠ pt H → d (β (p ω) ω) < d ω
  s_pt : s (pt H) = 1
  s_eq : ∀ ω, ω ≠ pt H → s ω = CoprodI.of (g (p ω) ω) * s (β (p ω) ω)

theorem exists_tree [Nonempty ι] : Nonempty (Tree H) := by
  classical
  obtain ⟨d, hd⟩ := exists_dist H
  let O (i : ι) (ω : Ω H) : Set (Ω H) := {ω' | ∃ a : G i, (CoprodI.of a : CoprodI G) • ω = ω'}
  have hO (i ω) : (O i ω).Nonempty := ⟨_, 1, rfl⟩
  have hO' (i) (a : G i) (ω) : O i ((CoprodI.of a : CoprodI G) • ω) = O i ω := by
    ext ω'
    constructor
    · rintro ⟨b, rfl⟩; exact ⟨b * a, by rw [map_mul, mul_smul]⟩
    · rintro ⟨b, rfl⟩; exact ⟨b * a⁻¹, by rw [map_mul, mul_smul, map_inv, inv_smul_smul]⟩
  let pick (S : Set (Ω H)) : Ω H := if h : S.Nonempty then (measure d).wf.min S h else pt H
  have hpick {S : Set (Ω H)} (h : S.Nonempty) : pick S ∈ S := by
    simp only [pick, dif_pos h]; exact WellFounded.min_mem _ _ _
  have hpick' {S : Set (Ω H)} {ω : Ω H} (h : ω ∈ S) : d (pick S) ≤ d ω := by
    have h1 : pick S = (measure d).wf.min S ⟨ω, h⟩ := dif_pos ⟨ω, h⟩
    rw [h1]
    exact not_lt.1 (WellFounded.not_lt_min (measure d).wf S h)
  let β (i : ι) (ω : Ω H) : Ω H := pick (O i ω)
  have hβ (i) (a : G i) (ω) : β i ((CoprodI.of a : CoprodI G) • ω) = β i ω := congrArg pick (hO' i a ω)
  have hg (i : ι) (ω : Ω H) : ∃ a : G i, (CoprodI.of a : CoprodI G) • β i ω = ω ∧ (β i ω = ω → a = 1) := by
    by_cases h : β i ω = ω
    · exact ⟨1, by rw [map_one, one_smul, h], fun _ => rfl⟩
    · obtain ⟨a, ha⟩ := hpick (hO i ω)
      exact ⟨a⁻¹, by rw [map_inv, inv_smul_eq_iff]; exact ha.symm, fun h' => (h h').elim⟩
  choose g hg hg' using hg
  have hp (ω : Ω H) : ∃ i, ω ≠ pt H → d (β i ω) < d ω := by
    by_cases h : ω = pt H
    · exact ⟨Classical.arbitrary ι, fun h' => (h' h).elim⟩
    · obtain ⟨i, a, ha⟩ := hd ω h
      exact ⟨i, fun _ => lt_of_le_of_lt (hpick' ⟨a, rfl⟩) ha⟩
  choose p hp using hp
  let s : Ω H → CoprodI G := (measure d).wf.fix fun ω r =>
    if h : ω = pt H then 1 else CoprodI.of (g (p ω) ω) * r (β (p ω) ω) (hp ω h)
  have hs (ω) : s ω = if h : ω = pt H then 1 else CoprodI.of (g (p ω) ω) * s (β (p ω) ω) :=
    (measure d).wf.fix_eq _ ω
  exact ⟨⟨d, β, g, p, s, hβ, hg, hg', hp, by rw [hs, dif_pos rfl], fun ω h => by rw [hs, dif_neg h]⟩⟩

variable {H} (T : Tree H)

namespace Tree

theorem β_β (i : ι) (ω : Ω H) : T.β i (T.β i ω) = T.β i ω := by
  conv_rhs => rw [← T.g_smul i ω, T.β_smul]

theorem s_smul (ω : Ω H) : T.s ω • pt H = ω := by
  obtain ⟨n, hn⟩ : ∃ n, T.d ω = n := ⟨_, rfl⟩
  induction n using Nat.strong_induction_on generalizing ω with
  | _ n ih =>
  by_cases h : ω = pt H
  · rw [h, T.s_pt, one_smul]
  · rw [T.s_eq ω h, mul_smul, ih _ (hn ▸ T.d_lt ω h) _ rfl, T.g_smul]

theorem smul_pt_iff (x : CoprodI G) : x • pt H = pt H ↔ x ∈ H := by
  rw [pt, MulAction.Quotient.smul_mk, smul_eq_mul, mul_one, eq_comm, QuotientGroup.eq, inv_one, one_mul]

/-- An element that carries `ω` to `ω'` gives an element of `H`. -/
theorem mem_H {x : CoprodI G} {ω ω' : Ω H} (h : x • ω = ω') : (T.s ω')⁻¹ * x * T.s ω ∈ H := by
  rw [← smul_pt_iff, mul_smul, mul_smul, s_smul, h, inv_smul_eq_iff, s_smul]

/-- The index set of the factors: the base points. -/
abbrev J : Type _ := {j : ι × Ω H // T.β j.1 j.2 = j.2}

/-- The representatives of the double cosets. -/
def x (j : T.J) : CoprodI G := (T.s j.1.2)⁻¹

/-- The factor `H ∩ x (G i) x⁻¹`, as a subgroup of `H`. -/
def K (j : T.J) : Subgroup H :=
  ((CoprodI.of : G j.1.1 →* CoprodI G).range.map (MulAut.conj (T.x j)).toMonoidHom).subgroupOf H

/-- The index set of the free generators: the edges outside of the tree. -/
abbrev E : Type _ := {e : ι × Ω H // T.β e.1 e.2 ≠ e.2 ∧ (e.2 ≠ pt H → e.1 ≠ T.p e.2)}

/-- The element of `H` of an edge. -/
def y (i : ι) (ω : Ω H) : H := ⟨(T.s ω)⁻¹ * CoprodI.of (T.g i ω) * T.s (T.β i ω), T.mem_H (T.g_smul i ω)⟩

/-- The abstract free product. -/
def M : Type _ := Coprod (FreeGroup T.E) (CoprodI fun j => T.K j)

noncomputable instance : Group T.M := inferInstanceAs (Group (Coprod (FreeGroup T.E) (CoprodI fun j => T.K j)))

/-- The inclusion of the free group. -/
def inl : FreeGroup T.E →* T.M := Coprod.inl

/-- The inclusion of the other factors. -/
def inr (j : T.J) : T.K j →* T.M := (Coprod.inr : _ →* Coprod (FreeGroup T.E) (CoprodI fun j => T.K j)).comp (CoprodI.of (M := fun j => T.K j))

/-- The canonical map. -/
def Φ : T.M →* H :=
  Coprod.lift (FreeGroup.lift fun e : T.E => T.y e.1.1 e.1.2) (CoprodI.lift fun j => (T.K j).subtype)

theorem Φ_inl (e : T.E) : T.Φ (T.inl (FreeGroup.of e)) = T.y e.1.1 e.1.2 :=
  (Coprod.lift_apply_inl _ _ _).trans FreeGroup.lift_apply_of

theorem Φ_inr (j : T.J) (k : T.K j) : T.Φ (T.inr j k) = k :=
  (Coprod.lift_apply_inr _ _ _).trans (CoprodI.lift_of (M := fun j => T.K j) _ _)

open Classical in
/-- The generator of an edge, or `1` if it is in the tree. -/
noncomputable def Y (i : ι) (ω : Ω H) : T.M :=
  if h : T.β i ω ≠ ω ∧ (ω ≠ pt H → i ≠ T.p ω) then T.inl (FreeGroup.of ⟨(i, ω), h⟩) else 1

theorem Y_base {i : ι} {ω : Ω H} (h : T.β i ω = ω) : T.Y i ω = 1 := by
  rw [Y, dif_neg]; simp [h]

theorem Y_tree {ω : Ω H} (h : ω ≠ pt H) : T.Y (T.p ω) ω = 1 := by
  rw [Y, dif_neg]; simp [h]

theorem Φ_Y (i : ι) (ω : Ω H) : T.Φ (T.Y i ω) = T.y i ω := by
  by_cases h : T.β i ω = ω
  · rw [T.Y_base h, map_one]
    refine Subtype.ext ?_
    change 1 = (T.s ω)⁻¹ * CoprodI.of (T.g i ω) * T.s (T.β i ω)
    rw [T.g_base i ω h, h]; simp
  by_cases h' : ω ≠ pt H ∧ i = T.p ω
  · obtain ⟨h1, rfl⟩ := h'
    rw [T.Y_tree h1, map_one]
    refine Subtype.ext ?_
    change 1 = (T.s ω)⁻¹ * CoprodI.of (T.g _ ω) * T.s (T.β _ ω)
    rw [mul_assoc, ← T.s_eq ω h1, inv_mul_cancel]
  · rw [Y, dif_pos ⟨h, fun h1 h2 => h' ⟨h1, h2⟩⟩, Φ_inl]

/-- The element of the factor `K j` that is given by an element of the stabilizer of a base point. -/
def el (i : ι) (ω : Ω H) (h : T.β i ω = ω) (b : G i) (hb : (CoprodI.of b : CoprodI G) • ω = ω) :
    T.K ⟨(i, ω), h⟩ :=
  ⟨⟨(T.s ω)⁻¹ * CoprodI.of b * T.s ω, T.mem_H hb⟩, by
    rw [K, Subgroup.mem_subgroupOf]
    exact ⟨_, ⟨b, rfl⟩, by simp [x]⟩⟩

theorem el_surjective (j : T.J) (k : T.K j) : ∃ (b : G j.1.1) (hb : (CoprodI.of b : CoprodI G) • j.1.2 = j.1.2),
    T.el j.1.1 j.1.2 j.2 b hb = k := by
  obtain ⟨⟨k, hk⟩, hk'⟩ := k
  obtain ⟨_, ⟨b, rfl⟩, hb⟩ := Subgroup.mem_subgroupOf.1 hk'
  have h1 : k = (T.s j.1.2)⁻¹ * CoprodI.of b * T.s j.1.2 := hb.symm.trans (by simp [x])
  have h2 : (CoprodI.of b : CoprodI G) • j.1.2 = j.1.2 := by
    have := (smul_pt_iff _).2 hk
    rwa [h1, mul_smul, mul_smul, s_smul, inv_smul_eq_iff, s_smul] at this
  exact ⟨b, h2, Subtype.ext (Subtype.ext h1.symm)⟩

open Classical in
/-- The same in the free product, extended by `1`. -/
noncomputable def θ (i : ι) (ω : Ω H) (b : G i) : T.M :=
  if h : T.β i ω = ω ∧ (CoprodI.of b : CoprodI G) • ω = ω then
    T.inr ⟨(i, ω), h.1⟩ (T.el i ω h.1 b h.2) else 1

theorem θ_one (i : ι) (ω : Ω H) : T.θ i ω 1 = 1 := by
  rw [θ]
  split_ifs with h
  · have : T.el i ω h.1 1 h.2 = 1 := Subtype.ext (Subtype.ext (by simp [el]))
    rw [this, map_one]
  · rfl

theorem θ_mul {i : ι} {ω : Ω H} (h : T.β i ω = ω) {b b' : G i} (hb : (CoprodI.of b : CoprodI G) • ω = ω)
    (hb' : (CoprodI.of b' : CoprodI G) • ω = ω) : T.θ i ω (b * b') = T.θ i ω b * T.θ i ω b' := by
  have h3 : (CoprodI.of (b * b') : CoprodI G) • ω = ω := by rw [map_mul, mul_smul, hb', hb]
  rw [θ, θ, θ, dif_pos ⟨h, h3⟩, dif_pos ⟨h, hb⟩, dif_pos ⟨h, hb'⟩, ← map_mul]
  congr 1
  exact Subtype.ext (Subtype.ext (by simp [el, mul_assoc]))

theorem Φ_θ {i : ι} {ω : Ω H} (h : T.β i ω = ω) {b : G i} (hb : (CoprodI.of b : CoprodI G) • ω = ω) :
    (T.Φ (T.θ i ω b) : CoprodI G) = (T.s ω)⁻¹ * CoprodI.of b * T.s ω := by
  rw [θ, dif_pos ⟨h, hb⟩, Φ_inr]; rfl

/-- The element of `G i` that corrects `a` to an element of the stabilizer of the base point. -/
def γ (i : ι) (a : G i) (ω : Ω H) : G i :=
  (T.g i ((CoprodI.of a : CoprodI G) • ω))⁻¹ * a * T.g i ω

theorem γ_smul (i : ι) (a : G i) (ω : Ω H) :
    (CoprodI.of (T.γ i a ω) : CoprodI G) • T.β i ω = T.β i ω := by
  rw [γ, map_mul, map_mul, mul_smul, mul_smul, T.g_smul, map_inv, inv_smul_eq_iff]
  conv_rhs => rw [← T.β_smul i a ω, T.g_smul]

/-- The cocycle of `G i`. -/
noncomputable def c (i : ι) (a : G i) (ω : Ω H) : T.M :=
  T.Y i ((CoprodI.of a : CoprodI G) • ω) * T.θ i (T.β i ω) (T.γ i a ω) * (T.Y i ω)⁻¹

theorem c_one (i : ι) (ω : Ω H) : T.c i 1 ω = 1 := by
  rw [c, γ, map_one, one_smul, mul_one, inv_mul_cancel, θ_one, mul_one]
  exact mul_inv_cancel (T.Y i ω)

theorem c_mul (i : ι) (a b : G i) (ω : Ω H) :
    T.c i (a * b) ω = T.c i a ((CoprodI.of b : CoprodI G) • ω) * T.c i b ω := by
  have h1 : T.γ i (a * b) ω = T.γ i a ((CoprodI.of b : CoprodI G) • ω) * T.γ i b ω := by
    simp only [γ, map_mul, mul_smul]; group
  have h2 := T.γ_smul i a ((CoprodI.of b : CoprodI G) • ω)
  rw [T.β_smul] at h2
  rw [c, c, c, h1, T.β_smul, T.θ_mul (T.β_β i ω) h2 (T.γ_smul i b ω), map_mul, mul_smul]
  group

theorem Φ_c (i : ι) (a : G i) (ω : Ω H) : (T.Φ (T.c i a ω) : CoprodI G) =
    (T.s ((CoprodI.of a : CoprodI G) • ω))⁻¹ * CoprodI.of a * T.s ω := by
  rw [c, map_mul, map_mul, map_inv, Φ_Y, Φ_Y, Subgroup.coe_mul, Subgroup.coe_mul, Subgroup.coe_inv,
    T.Φ_θ (T.β_β i ω) (T.γ_smul i a ω)]
  simp only [y, γ, T.β_smul, map_mul, map_inv]
  group

/-- The action of `G i` on `Ω × M`. -/
noncomputable def act (i : ι) : G i →* Equiv.Perm (Ω H × T.M) :=
  MonoidHom.toHomPerm
    { toFun := fun a q => ((CoprodI.of a : CoprodI G) • q.1, T.c i a q.1 * q.2)
      map_one' := by
        funext q
        exact Prod.ext (by rw [map_one, one_smul]; rfl) (by rw [c_one, one_mul]; rfl)
      map_mul' := fun a b => by
        funext q
        refine Prod.ext ?_ ?_
        · change _ = (CoprodI.of a : CoprodI G) • (CoprodI.of b : CoprodI G) • q.1
          rw [map_mul, mul_smul]
        · change _ = T.c i a ((CoprodI.of b : CoprodI G) • q.1) * (T.c i b q.1 * q.2)
          rw [c_mul, mul_assoc] }

theorem act_apply (i : ι) (a : G i) (q : Ω H × T.M) :
    T.act i a q = ((CoprodI.of a : CoprodI G) • q.1, T.c i a q.1 * q.2) := rfl

/-- The action of `G` on `Ω × M`. -/
noncomputable def Act : CoprodI G →* Equiv.Perm (Ω H × T.M) := CoprodI.lift T.act

/-- The cocycle of `G`. -/
noncomputable def C (x : CoprodI G) (ω : Ω H) : T.M := (T.Act x (ω, 1)).2

theorem Act_apply (x : CoprodI G) : ∀ q, T.Act x q = (x • q.1, T.C x q.1 * q.2) := by
  induction x using CoprodI.induction_on with
  | one => intro q; simp [C]
  | of i a => intro q; simp [C, Act, act_apply]
  | mul x y hx hy =>
    intro q
    have h (q) : T.Act (x * y) q = (x • y • q.1, T.C x (y • q.1) * (T.C y q.1 * q.2)) := by
      rw [map_mul, Equiv.Perm.mul_apply, hy, hx]
    have h2 : T.C (x * y) q.1 = T.C x (y • q.1) * T.C y q.1 := by rw [C, h]; simp
    rw [h, h2, mul_smul, mul_assoc]

theorem C_mul (x y : CoprodI G) (ω : Ω H) : T.C (x * y) ω = T.C x (y • ω) * T.C y ω := by
  rw [C, map_mul, Equiv.Perm.mul_apply, Act_apply, Act_apply]; simp

theorem C_one (ω : Ω H) : T.C 1 ω = 1 := by simp [C]

theorem C_of (i : ι) (a : G i) (ω : Ω H) : T.C (CoprodI.of a) ω = T.c i a ω := by
  simp [C, Act, act_apply]

theorem C_inv (x : CoprodI G) (ω : Ω H) : T.C x⁻¹ (x • ω) = (T.C x ω)⁻¹ :=
  eq_inv_of_mul_eq_one_left ((T.C_mul _ _ _).symm.trans (by rw [inv_mul_cancel, C_one]))

theorem Φ_C (x : CoprodI G) : ∀ ω, (T.Φ (T.C x ω) : CoprodI G) = (T.s (x • ω))⁻¹ * x * T.s ω := by
  induction x using CoprodI.induction_on with
  | one => intro ω; simp [C_one]
  | of i a => intro ω; rw [C_of, Φ_c]
  | mul x y hx hy =>
    intro ω
    rw [C_mul, map_mul, Subgroup.coe_mul, hx, hy, mul_smul]; group

theorem c_g (i : ι) (ω : Ω H) : T.c i (T.g i ω) (T.β i ω) = T.Y i ω := by
  have h : T.γ i (T.g i ω) (T.β i ω) = 1 := by
    rw [γ, T.g_smul, T.g_base i _ (T.β_β i ω)]; simp
  rw [c, h, θ_one, T.g_smul, T.Y_base (T.β_β i ω)]; simp

theorem C_s (ω : Ω H) : T.C (T.s ω) (pt H) = 1 := by
  obtain ⟨n, hn⟩ : ∃ n, T.d ω = n := ⟨_, rfl⟩
  induction n using Nat.strong_induction_on generalizing ω with
  | _ n ih =>
  by_cases h : ω = pt H
  · rw [h, T.s_pt, C_one]
  · rw [T.s_eq ω h, C_mul, ih _ (hn ▸ T.d_lt ω h) _ rfl, s_smul, C_of, c_g, T.Y_tree h, mul_one]

theorem C_conj {x : CoprodI G} {ω ω' : Ω H} (h : x • ω = ω') :
    T.C ((T.s ω')⁻¹ * x * T.s ω) (pt H) = T.C x ω := by
  have h1 := T.C_inv (T.s ω') (pt H)
  rw [s_smul, C_s, inv_one] at h1
  rw [C_mul, C_mul, C_s, s_smul, h, h1]; simp

/-- The inverse map. -/
noncomputable def Ψ : H →* T.M where
  toFun h := T.C h (pt H)
  map_one' := T.C_one _
  map_mul' h h' := by
    rw [Subgroup.coe_mul, C_mul, (smul_pt_iff _).2 h'.2]

theorem Φ_Ψ (h : H) : T.Φ (T.Ψ h) = h := by
  refine Subtype.ext ((T.Φ_C h (pt H)).trans ?_)
  rw [(smul_pt_iff _).2 h.2, T.s_pt]; simp

theorem Ψ_Φ : T.Ψ.comp T.Φ = MonoidHom.id T.M := by
  refine Coprod.hom_ext ?_ ?_
  · refine FreeGroup.ext_hom _ _ fun e => ?_
    have h2 : T.Y e.1.1 e.1.2 = T.inl (FreeGroup.of e) := by rw [Y, dif_pos e.2]
    change T.Ψ (T.Φ (T.inl (FreeGroup.of e))) = T.inl (FreeGroup.of e)
    rw [Φ_inl, ← h2]
    change T.C ((T.s e.1.2)⁻¹ * CoprodI.of (T.g e.1.1 e.1.2) * T.s (T.β e.1.1 e.1.2)) (pt H) = _
    rw [C_conj _ (T.g_smul _ _), C_of, c_g]
  · refine CoprodI.ext_hom _ _ fun j => MonoidHom.ext fun k => ?_
    obtain ⟨b, hb, rfl⟩ := T.el_surjective j k
    change T.Ψ (T.Φ (T.inr j (T.el j.1.1 j.1.2 j.2 b hb))) = T.inr j (T.el j.1.1 j.1.2 j.2 b hb)
    rw [Φ_inr]
    change T.C ((T.s j.1.2)⁻¹ * CoprodI.of b * T.s j.1.2) (pt H) = _
    rw [C_conj _ hb, C_of, c, hb, T.Y_base j.2, γ, hb, T.g_base _ _ j.2, j.2]
    simp only [inv_one, one_mul, mul_one]
    rw [θ, dif_pos ⟨j.2, hb⟩]

theorem Φ_bijective : Function.Bijective T.Φ :=
  ⟨Function.LeftInverse.injective (g := T.Ψ) fun m => DFunLike.congr_fun T.Ψ_Φ m,
    Function.RightInverse.surjective (g := T.Ψ) T.Φ_Ψ⟩

/-- The elements `x j` represent the double cosets. -/
theorem x_unique (i : ι) (z : CoprodI G) :
    ∃! j : T.J, ∃ h : j.1.1 = i, ∃ k ∈ H, ∃ a : G i, z = k * T.x j * CoprodI.of a := by
  have hz (ω : Ω H) (a : G i) : (∃ k ∈ H, z = k * (T.s ω)⁻¹ * CoprodI.of a) ↔
      z⁻¹ • pt H = (CoprodI.of a⁻¹ : CoprodI G) • ω := by
    constructor
    · rintro ⟨k, hk, rfl⟩
      have : k⁻¹ • pt H = pt H := (smul_pt_iff _).2 (inv_mem hk)
      simp [mul_smul, this, s_smul]
    · intro h
      refine ⟨z * CoprodI.of a⁻¹ * T.s ω, ?_, by simp [mul_assoc]⟩
      rw [← smul_pt_iff, mul_smul, mul_smul, s_smul, ← h, smul_inv_smul]
  refine ⟨⟨(i, T.β i (z⁻¹ • pt H)), T.β_β _ _⟩, ⟨rfl, ?_⟩, ?_⟩
  · have := (hz (T.β i (z⁻¹ • pt H)) (T.g i (z⁻¹ • pt H))⁻¹).2 (by rw [inv_inv, T.g_smul])
    obtain ⟨k, hk, h⟩ := this
    exact ⟨k, hk, _, h⟩
  · rintro ⟨⟨i', ω⟩, hω⟩ ⟨h, k, hk, a, h'⟩
    obtain rfl : i' = i := h
    have h1 := (hz ω a).1 ⟨k, hk, h'⟩
    refine Subtype.ext (Prod.ext rfl ?_)
    change ω = T.β i' (z⁻¹ • pt H)
    rw [h1, T.β_smul]; exact hω.symm

end Tree

/-- Q6446396, **Kurosh subgroup theorem**: let `H` be a subgroup of the free product `G` of the groups
`G i`. Then `H` is the free product of a free group, with a basis `y`, and of the subgroups
`H ∩ x j (G (k j)) (x j)⁻¹` for a family of elements `x j` of `G` and indices `k j`; and here the `x j` with
`k j = i` are a system of representatives of the double cosets `H \ G / G i`, for every `i`. That `H` is
the free product means that the canonical map from the abstract free product to `H` is bijective. -/
theorem kurosh_subgroup {ι : Type u} {G : ι → Type v} [∀ i, Group (G i)] (H : Subgroup (CoprodI G)) :
    ∃ (J : Type (max u v)) (k : J → ι) (x : J → CoprodI G) (E : Type (max u v)) (y : E → H),
      (∀ (i : ι) (z : CoprodI G), ∃! j : J, ∃ _ : k j = i, ∃ h ∈ H, ∃ a : G i,
        z = h * x j * CoprodI.of a) ∧
      Function.Bijective (Coprod.lift (FreeGroup.lift y) (CoprodI.lift fun j =>
        (((CoprodI.of : G (k j) →* CoprodI G).range.map
          (MulAut.conj (x j)).toMonoidHom).subgroupOf H).subtype)) := by
  rcases isEmpty_or_nonempty ι with h | h
  · have h1 (z : CoprodI G) : z = 1 := by
      induction z using CoprodI.induction_on with
      | one => rfl
      | of i a => exact (IsEmpty.false i).elim
      | mul x y hx hy => rw [hx, hy, one_mul]
    refine ⟨PEmpty, PEmpty.elim, PEmpty.elim, PEmpty, PEmpty.elim, fun i => isEmptyElim i, ?_, ?_⟩
    · intro a b _
      have h2 : MonoidHom.id (Coprod (FreeGroup PEmpty) (CoprodI fun j : PEmpty =>
          (((CoprodI.of : G (PEmpty.elim j) →* CoprodI G).range.map
            (MulAut.conj (PEmpty.elim j)).toMonoidHom).subgroupOf H))) = 1 :=
        Coprod.hom_ext (FreeGroup.ext_hom _ _ fun e => e.elim) (CoprodI.ext_hom _ _ fun j => j.elim)
      exact (DFunLike.congr_fun h2 a).trans (DFunLike.congr_fun h2 b).symm
    · exact fun z => ⟨1, Subtype.ext ((h1 _).trans (h1 _).symm)⟩
  · obtain ⟨T⟩ := exists_tree H
    exact ⟨T.J, fun j => j.1.1, T.x, T.E, fun e => T.y e.1.1 e.1.2, T.x_unique, T.Φ_bijective⟩

end Thousand.Algebra2Kurosh
