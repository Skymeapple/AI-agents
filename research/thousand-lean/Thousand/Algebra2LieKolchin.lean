import Mathlib.LinearAlgebra.Matrix.GeneralLinearGroup.Defs
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.LinearAlgebra.Eigenspace.Minpoly
import Mathlib.LinearAlgebra.Eigenspace.Triangularizable
import Mathlib.GroupTheory.Solvable
import Mathlib.Topology.Connected.Basic
import Mathlib.RingTheory.Adjoin.Basic
import Mathlib.Tactic

/-! # The Lie–Kolchin theorem -/

open Matrix Set
open scoped commutatorElement

namespace Thousand.Algebra2LieKolchin

variable {n m : Type*} [Fintype n] [DecidableEq n] [Fintype m] [DecidableEq m] {k : Type*} [Field k]

/-- The regular functions on `GL n k`: the functions that are polynomials in the entries of `g` and of
`g⁻¹`. (By Cramer's rule these are the polynomials in the entries of `g` and in `1 / det g`.) -/
def regular (n k : Type*) [Fintype n] [DecidableEq n] [Field k] : Subalgebra k (GL n k → k) :=
  Algebra.adjoin k ({f | ∃ i j, f = fun g => g.1 i j} ∪ {f | ∃ i j, f = fun g => g⁻¹.1 i j})

/-- The **Zariski topology** of `GL n k`: the sets on which a regular function does not vanish form a base;
so the closed sets are the sets of common zeros of regular functions. -/
instance zariski : TopologicalSpace (GL n k) :=
  TopologicalSpace.generateFrom {U | ∃ f ∈ regular n k, U = {g | f g ≠ 0}}

theorem entry_regular (i j : n) : (fun g : GL n k => g.1 i j) ∈ regular n k :=
  Algebra.subset_adjoin (.inl ⟨i, j, rfl⟩)

theorem inv_entry_regular (i j : n) : (fun g : GL n k => g⁻¹.1 i j) ∈ regular n k :=
  Algebra.subset_adjoin (.inr ⟨i, j, rfl⟩)

theorem const_regular (c : k) : (fun _ : GL n k => c) ∈ regular n k := (regular n k).algebraMap_mem c

theorem sum_regular {ι : Type*} (s : Finset ι) {f : ι → GL n k → k} (h : ∀ i ∈ s, f i ∈ regular n k) :
    (fun g => ∑ i ∈ s, f i g) ∈ regular n k := by
  convert (regular n k).sum_mem h using 1
  ext g; simp

theorem isClosed_zero {f : GL n k → k} (hf : f ∈ regular n k) : IsClosed {g | f g = 0} := by
  rw [← isOpen_compl_iff]
  exact TopologicalSpace.isOpen_generateFrom_of_mem ⟨f, hf, rfl⟩

/-- A map is continuous if the entries of `φ g` and `(φ g)⁻¹` are regular functions of `g`. -/
theorem continuous_of_regular {φ : GL n k → GL m k} (h1 : ∀ i j, (fun g => (φ g).1 i j) ∈ regular n k)
    (h2 : ∀ i j, (fun g => (φ g)⁻¹.1 i j) ∈ regular n k) : Continuous φ := by
  refine continuous_generateFrom_iff.2 ?_
  rintro _ ⟨f, hf, rfl⟩
  refine TopologicalSpace.isOpen_generateFrom_of_mem ⟨f ∘ φ, ?_, rfl⟩
  induction hf using Algebra.adjoin_induction with
  | mem f hf =>
    rcases hf with ⟨i, j, rfl⟩ | ⟨i, j, rfl⟩
    · exact h1 i j
    · exact h2 i j
  | algebraMap c => exact const_regular c
  | add f g _ _ hf hg => exact add_mem hf hg
  | mul f g _ _ hf hg => exact mul_mem hf hg

theorem mul_regular {p q : GL n k → Matrix m m k} (h1 : ∀ i j, (fun g => p g i j) ∈ regular n k)
    (h2 : ∀ i j, (fun g => q g i j) ∈ regular n k) (i j : m) :
    (fun g => (p g * q g) i j) ∈ regular n k := by
  simp only [Matrix.mul_apply]
  exact sum_regular _ fun l _ => mul_mem (h1 i l) (h2 l j)

theorem continuous_mul_left' (a : GL n k) : Continuous fun g : GL n k => a * g := by
  refine continuous_of_regular ?_ ?_
  · exact mul_regular (p := fun _ => a.1) (fun _ _ => const_regular _) entry_regular
  · simp only [_root_.mul_inv_rev]
    exact mul_regular (q := fun _ => a⁻¹.1) inv_entry_regular fun _ _ => const_regular _

theorem continuous_commutator (b : GL n k) : Continuous fun g : GL n k => g * b * g⁻¹ * b⁻¹ := by
  have h (a b : GL n k) (i j : n) : (fun g : GL n k => (g * a * g⁻¹ * b).1 i j) ∈ regular n k :=
    mul_regular (q := fun _ => b.1)
      (mul_regular (mul_regular (q := fun _ => a.1) entry_regular fun _ _ => const_regular _)
        inv_entry_regular) (fun _ _ => const_regular _) i j
  have h' (a b : GL n k) (i j : n) : (fun g : GL n k => (b * (g * a * g⁻¹)).1 i j) ∈ regular n k :=
    mul_regular (p := fun _ => b.1) (fun _ _ => const_regular _)
      (mul_regular (mul_regular (q := fun _ => a.1) entry_regular fun _ _ => const_regular _)
        inv_entry_regular) i j
  refine continuous_of_regular (h b b⁻¹) fun i j => ?_
  have e : (fun g : GL n k => (g * b * g⁻¹ * b⁻¹)⁻¹.1 i j) = fun g => (b * (g * b⁻¹ * g⁻¹)).1 i j := by
    funext g; congr 2; group
  rw [e]; exact h' b⁻¹ b i j

/-- The commutator subgroup of a connected group is connected. -/
theorem commutator_connected {G : Subgroup (GL n k)} (hG : IsPreconnected (G : Set (GL n k))) :
    IsPreconnected ((⁅G, G⁆ : Subgroup (GL n k)) : Set (GL n k)) := by
  -- every element is joined with `1` by a connected subset
  refine isPreconnected_of_forall 1 fun x hx => ?_
  rw [SetLike.mem_coe, Subgroup.commutator_def] at hx
  induction hx using Subgroup.closure_induction_left with
  | one => exact ⟨{1}, by simpa using one_mem _, rfl, rfl, isPreconnected_singleton⟩
  | mul_left x hx y hy ih =>
    obtain ⟨t, ht, h1, hyt, hc⟩ := ih
    obtain ⟨a, ha, b, hb, rfl⟩ := hx
    refine ⟨(fun g => g * b * g⁻¹ * b⁻¹) '' G ∪ (fun g => ⁅a, b⁆ * g) '' t, ?_, .inl ⟨1, G.one_mem, by group⟩,
      .inr ⟨y, hyt, rfl⟩, ?_⟩
    · rintro _ (⟨g, hg, rfl⟩ | ⟨g, hg, rfl⟩)
      · exact Subgroup.commutator_mem_commutator hg hb
      · exact mul_mem (Subgroup.commutator_mem_commutator ha hb) (ht hg)
    · exact IsPreconnected.union ⁅a, b⁆ ⟨a, ha, rfl⟩ ⟨1, h1, mul_one _⟩
        (hG.image _ (continuous_commutator b).continuousOn) (hc.image _ (continuous_mul_left' _).continuousOn)
  | inv_mul_cancel x hx y hy ih =>
    obtain ⟨t, ht, h1, hyt, hc⟩ := ih
    obtain ⟨a, ha, b, hb, rfl⟩ := hx
    refine ⟨(fun g => g * a * g⁻¹ * a⁻¹) '' G ∪ (fun g => ⁅a, b⁆⁻¹ * g) '' t, ?_, .inl ⟨1, G.one_mem, by group⟩,
      .inr ⟨y, hyt, rfl⟩, ?_⟩
    · rintro _ (⟨g, hg, rfl⟩ | ⟨g, hg, rfl⟩)
      · exact Subgroup.commutator_mem_commutator hg ha
      · exact mul_mem (inv_mem (Subgroup.commutator_mem_commutator ha hb)) (ht hg)
    · refine IsPreconnected.union ⁅a, b⁆⁻¹ ⟨b, hb, ?_⟩ ⟨1, h1, mul_one _⟩
        (hG.image _ (continuous_commutator a).continuousOn) (hc.image _ (continuous_mul_left' _).continuousOn)
      rw [commutatorElement_inv]; rfl

/-- A function with finitely many values on a connected set, all of whose level sets are closed, is
constant. -/
theorem constant_of_finite {X : Type*} [TopologicalSpace X] {s : Set X} (hs : IsPreconnected s) {f : X → k}
    (hf : (f '' s).Finite) (Z : k → Set X) (hZ : ∀ c, IsClosed (Z c)) (h : ∀ x ∈ s, ∀ c, x ∈ Z c ↔ f x = c)
    {x y : X} (hx : x ∈ s) (hy : y ∈ s) : f x = f y := by
  by_contra hne
  have hc2 : IsClosed (⋃ c ∈ f '' s \ {f x}, Z c) := (hf.subset diff_subset).isClosed_biUnion fun c _ => hZ c
  obtain ⟨z, hz, h1, h2⟩ := isPreconnected_closed_iff.1 hs (Z (f x)) _ (hZ _) hc2 (fun z hz => by
    by_cases hzx : f z = f x
    · exact .inl ((h z hz _).2 hzx)
    · exact .inr (mem_biUnion ⟨⟨z, hz, rfl⟩, hzx⟩ ((h z hz _).2 rfl)))
    ⟨x, hx, (h x hx _).2 rfl⟩ ⟨y, hy, mem_biUnion ⟨⟨y, hy, rfl⟩, fun h => hne h.symm⟩ ((h y hy _).2 rfl)⟩
  obtain ⟨c, ⟨_, hc⟩, hzc⟩ := mem_iUnion₂.1 h2
  exact hc (((h z hz c).1 hzc).symm.trans ((h z hz _).1 h1))

/-- The action of `GL n k` on vectors. -/
abbrev act (g : GL n k) : Module.End k (n → k) := Matrix.mulVecLin g.1

theorem act_mul (g h : GL n k) (v : n → k) : act (g * h) v = act g (act h v) := by
  simp [act, Matrix.mulVec_mulVec]

theorem act_ne_zero (g : GL n k) {v : n → k} (hv : v ≠ 0) : act g v ≠ 0 := by
  intro h
  have := act_mul g⁻¹ g v
  rw [h, map_zero, inv_mul_cancel] at this
  exact hv (by simpa [act] using this)

/-- The condition `A g v = c B g v` is closed in `g`. -/
theorem isClosed_eqn (A B : Matrix n n k) (v w : n → k) :
    IsClosed {g : GL n k | A.mulVec (g.1.mulVec v) = B.mulVec (g.1.mulVec w)} := by
  have h (A : Matrix n n k) (v : n → k) (i : n) :
      (fun g : GL n k => A.mulVec (g.1.mulVec v) i) ∈ regular n k := by
    simp only [Matrix.mulVec, dotProduct]
    exact sum_regular _ fun j _ => mul_mem (const_regular _)
      (sum_regular _ fun l _ => mul_mem (entry_regular _ _) (const_regular _))
  have e : {g : GL n k | A.mulVec (g.1.mulVec v) = B.mulVec (g.1.mulVec w)} =
      ⋂ i, {g | A.mulVec (g.1.mulVec v) i - B.mulVec (g.1.mulVec w) i = 0} := by
    ext g; simp [funext_iff, sub_eq_zero]
  rw [e]
  exact isClosed_iInter fun i => isClosed_zero (sub_mem (h A v i) (h B w i))

/-- Commuting operators on a nonzero invariant subspace have a common eigenvector. -/
theorem exists_common_of_commute [IsAlgClosed k] {V : Type*} [AddCommGroup V] [Module k V]
    [FiniteDimensional k V] (S : Set (Module.End k V)) (d : ℕ) : ∀ W : Submodule k V,
    Module.finrank k W = d → W ≠ ⊥ → (∀ a ∈ S, ∀ v ∈ W, a v ∈ W) →
    (∀ a ∈ S, ∀ b ∈ S, ∀ v ∈ W, a (b v) = b (a v)) → ∃ v ∈ W, v ≠ 0 ∧ ∀ a ∈ S, ∃ c : k, a v = c • v := by
  induction d using Nat.strong_induction_on with
  | _ d ih =>
    intro W hd hW hinv hcomm
    by_cases hall : ∀ a ∈ S, ∃ c : k, ∀ v ∈ W, a v = c • v
    · obtain ⟨v, hv, hv0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hW
      exact ⟨v, hv, hv0, fun a ha => (hall a ha).imp fun c hc => hc v hv⟩
    · push Not at hall
      obtain ⟨b, hb, hbc⟩ := hall
      have : Nontrivial W := Submodule.nontrivial_iff_ne_bot.2 hW
      obtain ⟨c, hc⟩ := Module.End.exists_eigenvalue (LinearMap.restrict b (hinv b hb))
      obtain ⟨u, hu, hu0⟩ := hc.exists_hasEigenvector
      let U : Submodule k V := W ⊓ LinearMap.ker (b - c • 1)
      have memU (v : V) : v ∈ U ↔ v ∈ W ∧ b v = c • v := by
        simp [U, LinearMap.mem_ker, sub_eq_zero]
      have hUW : U < W := by
        refine lt_of_le_of_ne inf_le_left fun h => ?_
        obtain ⟨v, hv, hne⟩ := hbc c
        rw [← h] at hv
        exact hne ((memU v).1 hv).2
      obtain ⟨v, hv, h⟩ := ih _ (hd ▸ Submodule.finrank_lt_finrank_of_lt hUW) U rfl (by
        intro h
        have h1 : (u : V) ∈ U := (memU _).2 ⟨u.2, by
          have := Module.End.mem_eigenspace_iff.1 hu
          exact congrArg Subtype.val this⟩
        rw [h] at h1
        exact hu0 (Subtype.ext h1))
        (fun a ha v hv => (memU _).2 ⟨hinv a ha v ((memU v).1 hv).1, by
          rw [← hcomm a ha b hb v ((memU v).1 hv).1, ((memU v).1 hv).2, map_smul]⟩)
        (fun a ha a' ha' v hv => hcomm a ha a' ha' v ((memU v).1 hv).1)
      exact ⟨v, ((memU v).1 hv).1, h⟩

theorem step [IsAlgClosed k] {G : Subgroup (GL n k)} (hG : IsPreconnected (G : Set (GL n k)))
    (h : ∃ v : n → k, v ≠ 0 ∧ ∀ g ∈ ⁅G, G⁆, ∃ c : k, act g v = c • v) :
    ∃ v : n → k, v ≠ 0 ∧ ∀ g ∈ G, ∃ c : k, act g v = c • v := by
  obtain ⟨v, hv0, hv⟩ := h
  choose! χ hχ using hv
  have smul_inj {c d : k} {w : n → k} (hw : w ≠ 0) (h : c • w = d • w) : c = d :=
    smul_left_injective k hw h
  have hfin (g : GL n k) : {c : k | ∃ w : n → k, w ≠ 0 ∧ act g w = c • w}.Finite := by
    refine (Module.End.finite_hasEigenvalue (act g)).subset fun c ⟨w, hw, h⟩ => ?_
    exact Module.End.hasEigenvalue_of_hasEigenvector ⟨Module.End.mem_eigenspace_iff.2 h, hw⟩
  have hconj (g : GL n k) (hg : g ∈ G) (x : GL n k) (hx : x ∈ ⁅G, G⁆) : g⁻¹ * x * g ∈ ⁅G, G⁆ := by
    have h1 : ⁅g⁻¹, x⁆ ∈ ⁅G, G⁆ := Subgroup.commutator_mem_commutator (inv_mem hg)
      (Subgroup.commutator_le_self G hx)
    have := mul_mem h1 hx
    convert this using 1
    rw [commutatorElement_def]; group
  -- the weight `χ` is invariant under conjugation
  have hinv (x : GL n k) (hx : x ∈ ⁅G, G⁆) (g : GL n k) (hg : g ∈ G) : χ (g⁻¹ * x * g) = χ x := by
    have e (g : GL n k) (hg : g ∈ G) : act x (act g v) = χ (g⁻¹ * x * g) • act g v := by
      rw [← map_smul, ← hχ _ (hconj g hg x hx), ← act_mul, ← act_mul]
      congr 2; group
    have := constant_of_finite hG (f := fun g => χ (g⁻¹ * x * g))
      ((hfin x).subset (by rintro _ ⟨g, hg, rfl⟩; exact ⟨_, act_ne_zero g hv0, e g hg⟩))
      (fun c => {g | x.1.mulVec (g.1.mulVec v) = (1 : Matrix n n k).mulVec (g.1.mulVec (c • v))})
      (fun c => isClosed_eqn _ _ _ _) (fun g hg c => by
        have h1 := e g hg
        change x.1.mulVec (g.1.mulVec v) = _ at h1
        rw [mem_setOf_eq, h1, Matrix.one_mulVec, Matrix.mulVec_smul]
        exact ⟨smul_inj (act_ne_zero g hv0), fun h => by rw [h]; rfl⟩) hg G.one_mem
    simpa using this
  -- the weight space
  let W : Submodule k (n → k) := ⨅ x ∈ ⁅G, G⁆, LinearMap.ker (act x - χ x • 1)
  have memW (w : n → k) : w ∈ W ↔ ∀ x ∈ ⁅G, G⁆, act x w = χ x • w := by
    simp [W, Submodule.mem_iInf, LinearMap.mem_ker, sub_eq_zero]
  have hW : W ≠ ⊥ := fun h => hv0 (by
    have : v ∈ W := (memW v).2 hχ
    rw [h] at this; exact this)
  have hstab (g : GL n k) (hg : g ∈ G) (w : n → k) (hw : w ∈ W) : act g w ∈ W := by
    refine (memW _).2 fun x hx => ?_
    have := (memW w).1 hw _ (hconj g hg x hx)
    rw [hinv x hx g hg] at this
    rw [← map_smul, ← this, ← act_mul, ← act_mul]
    congr 2; group
  have hcomm (a : GL n k) (ha : a ∈ G) (b : GL n k) (hb : b ∈ G) (w : n → k) (hw : w ∈ W) :
      act a (act b w) = act b (act a w) := by
    have e (a : GL n k) (ha : a ∈ G) (w : n → k) (hw : w ∈ W) :
        act a (act b w) = χ ⁅a, b⁆ • act b (act a w) := by
      rw [← (memW _).1 (hstab b hb _ (hstab a ha w hw)) _ (Subgroup.commutator_mem_commutator ha hb)]
      rw [← act_mul, ← act_mul, ← act_mul, commutatorElement_def]
      congr 2; group
    -- an eigenvector of `b` in `W`
    have : Nontrivial W := Submodule.nontrivial_iff_ne_bot.2 hW
    obtain ⟨c, hc⟩ := Module.End.exists_eigenvalue (LinearMap.restrict (act b) (hstab b hb))
    obtain ⟨⟨u, huW⟩, hu, hu0⟩ := hc.exists_hasEigenvector
    have hu' : act b u = c • u := congrArg Subtype.val (Module.End.mem_eigenspace_iff.1 hu)
    have hu0' : u ≠ 0 := fun h => hu0 (Subtype.ext h)
    have hc0 : c ≠ 0 := by rintro rfl; exact act_ne_zero b hu0' (by rw [hu', zero_smul])
    have hχ0 (a : GL n k) (ha : a ∈ G) : χ ⁅a, b⁆ ≠ 0 := by
      intro h0
      have := e a ha u huW
      rw [h0, zero_smul] at this
      exact act_ne_zero a (act_ne_zero b hu0') this
    have h1 := constant_of_finite hG (f := fun a => χ ⁅a, b⁆)
      (((hfin b).image fun t => t⁻¹ * c).subset (by
        rintro _ ⟨a, ha, rfl⟩
        refine ⟨(χ ⁅a, b⁆)⁻¹ * c, ⟨act a u, act_ne_zero a hu0', ?_⟩, ?_⟩
        · have := e a ha u huW
          rw [hu', map_smul] at this
          rw [mul_smul, this, smul_smul, inv_mul_cancel₀ (hχ0 a ha), one_smul]
        · have := hχ0 a ha
          field_simp))
      (fun t => {a | (1 : Matrix n n k).mulVec (a.1.mulVec (act b u)) = b.1.mulVec (a.1.mulVec (t • u))})
      (fun c => isClosed_eqn _ _ _ _) (fun a ha t => by
        have h1 := e a ha u huW
        change a.1.mulVec (act b u) = _ at h1
        rw [mem_setOf_eq, Matrix.one_mulVec, h1, Matrix.mulVec_smul, Matrix.mulVec_smul]
        exact ⟨smul_inj (act_ne_zero b (act_ne_zero a hu0')), fun h => by rw [h]; rfl⟩) ha G.one_mem
    have h2 : χ ⁅(1 : GL n k), b⁆ = 1 := by
      have := e 1 G.one_mem u huW
      refine smul_inj (act_ne_zero b (act_ne_zero 1 hu0')) ?_
      rw [← this, one_smul, ← act_mul, ← act_mul, one_mul, mul_one]
    rw [e a ha w hw, show χ ⁅a, b⁆ = 1 from h1.trans h2, one_smul]
  obtain ⟨w, -, hw0, hw⟩ := exists_common_of_commute (act '' (G : Set (GL n k))) _ W rfl hW
    (by rintro _ ⟨a, ha, rfl⟩; exact hstab a ha)
    (by rintro _ ⟨a, ha, rfl⟩ _ ⟨b, hb, rfl⟩; exact hcomm a ha b hb)
  exact ⟨w, hw0, fun g hg => hw _ ⟨g, hg, rfl⟩⟩

theorem exists_eigenvector_aux [IsAlgClosed k] [Nonempty n] (d : ℕ) : ∀ G : Subgroup (GL n k),
    IsPreconnected (G : Set (GL n k)) → (Subgroup.derivedSeries G d).map G.subtype = ⊥ →
    ∃ v : n → k, v ≠ 0 ∧ ∀ g ∈ G, ∃ c : k, act g v = c • v := by
  induction d with
  | zero =>
    intro G _ h
    rw [Subgroup.derivedSeries_zero, ← MonoidHom.range_eq_map, Subgroup.range_subtype] at h
    subst h
    obtain ⟨v, hv⟩ := exists_ne (0 : n → k)
    exact ⟨v, hv, fun g hg => ⟨1, by rw [Subgroup.mem_bot.1 hg]; simp [act]⟩⟩
  | succ d ih =>
    intro G hG h
    refine step hG (ih _ (commutator_connected hG) (le_bot_iff.1 (le_trans ?_ h.le)))
    -- the derived series of `[G, G]` is that of `G` shifted by one
    have key (j : ℕ) : (Subgroup.derivedSeries (⁅G, G⁆ : Subgroup (GL n k)) j).map (Subgroup.subtype _) ≤
        (Subgroup.derivedSeries G (j + 1)).map G.subtype := by
      induction j with
      | zero =>
        rw [Subgroup.derivedSeries_zero, ← MonoidHom.range_eq_map, Subgroup.range_subtype, zero_add,
          Subgroup.derivedSeries_one, commutator_def, Subgroup.map_commutator, ← MonoidHom.range_eq_map,
          Subgroup.range_subtype]
      | succ j ihj =>
        rw [Subgroup.derivedSeries_succ, Subgroup.map_commutator, Subgroup.derivedSeries_succ _ (j + 1),
          Subgroup.map_commutator]
        exact Subgroup.commutator_mono ihj ihj
    exact key d

/-- Q3527113, **Lie–Kolchin theorem** for linear groups: let `k` be algebraically closed, `n ≥ 1`, and let
`G` be a subgroup of `GL n k` that is solvable and connected in the Zariski topology. Then the elements of
`G` have a common eigenvector. -/
theorem lie_kolchin [IsAlgClosed k] [Nonempty n] (G : Subgroup (GL n k)) [Group.IsSolvable G]
    (hG : IsConnected (G : Set (GL n k))) :
    ∃ v : n → k, v ≠ 0 ∧ ∀ g ∈ G, ∃ c : k, g.1.mulVec v = c • v := by
  obtain ⟨d, hd⟩ := Group.IsSolvable.solvable (G := G)
  exact exists_eigenvector_aux d G hG.isPreconnected (by rw [hd, Subgroup.map_bot])

/-- Q3527113, **Lie–Kolchin theorem** for representations: let `G` be a connected solvable linear algebraic
group over an algebraically closed field `k`, that is, a subgroup of some `GL n k` with these properties,
and let `ρ : G → GL m k`, `m ≥ 1`, be a representation whose matrix entries are (restrictions of) regular
functions. Then there is a line in `k ^ m` that is invariant under `G`. -/
theorem lie_kolchin_representation [IsAlgClosed k] [Nonempty m] (G : Subgroup (GL n k))
    [Group.IsSolvable G] (hG : IsConnected (G : Set (GL n k))) (ρ : G →* GL m k)
    (hρ : ∀ i j, ∃ f ∈ regular n k, ∀ g : G, (ρ g).1 i j = f g) :
    ∃ v : m → k, v ≠ 0 ∧ ∀ g : G, ∃ c : k, (ρ g).1.mulVec v = c • v := by
  -- the composition of a regular function with `ρ` is the restriction of a regular function
  have hinv : ∀ f ∈ regular n k, (fun g => f g⁻¹) ∈ regular n k := by
    intro f hf
    induction hf using Algebra.adjoin_induction with
    | mem f hf =>
      rcases hf with ⟨i, j, rfl⟩ | ⟨i, j, rfl⟩
      · exact inv_entry_regular i j
      · simpa using entry_regular i j
    | algebraMap c => exact const_regular c
    | add f g _ _ hf hg => exact add_mem hf hg
    | mul f g _ _ hf hg => exact mul_mem hf hg
  have hcomp : ∀ F ∈ regular m k, ∃ f ∈ regular n k, ∀ g : G, F (ρ g) = f g := by
    intro F hF
    induction hF using Algebra.adjoin_induction with
    | mem F hF =>
      rcases hF with ⟨i, j, rfl⟩ | ⟨i, j, rfl⟩
      · exact hρ i j
      · obtain ⟨f, hf, h⟩ := hρ i j
        refine ⟨_, hinv f hf, fun g => ?_⟩
        change (ρ g)⁻¹.1 i j = _
        rw [← map_inv, h]; rfl
    | algebraMap c => exact ⟨_, const_regular c, fun _ => rfl⟩
    | add F F' _ _ h1 h2 =>
      obtain ⟨f, hf, h⟩ := h1
      obtain ⟨f', hf', h'⟩ := h2
      exact ⟨_, add_mem hf hf', fun g => by simp [h, h']⟩
    | mul F F' _ _ h1 h2 =>
      obtain ⟨f, hf, h⟩ := h1
      obtain ⟨f', hf', h'⟩ := h2
      exact ⟨_, mul_mem hf hf', fun g => by simp [h, h']⟩
  have hcont : Continuous ρ := by
    refine continuous_generateFrom_iff.2 ?_
    rintro _ ⟨F, hF, rfl⟩
    obtain ⟨f, hf, h⟩ := hcomp F hF
    have : ρ ⁻¹' {g | F g ≠ 0} = Subtype.val ⁻¹' {g | f g ≠ 0} := by ext g; simp [h]
    rw [this]
    have ho : IsOpen {g | f g ≠ 0} := TopologicalSpace.isOpen_generateFrom_of_mem ⟨f, hf, rfl⟩
    exact ho.preimage continuous_subtype_val
  have hsol : Group.IsSolvable ρ.range :=
    Group.isSolvable_of_surjective ρ.rangeRestrict_surjective
  have hconn : IsConnected (ρ.range : Set (GL m k)) := by
    have : ConnectedSpace G := isConnected_iff_connectedSpace.1 hG
    rw [MonoidHom.coe_range]
    exact isConnected_range hcont
  obtain ⟨v, hv, h⟩ := lie_kolchin ρ.range hconn
  refine ⟨v, hv, fun g => ?_⟩
  have hg : ρ g ∈ ρ.range := ⟨g, rfl⟩
  exact h _ hg

end Thousand.Algebra2LieKolchin
