import Thousand.Algebra2HilbertSyzygy
import Mathlib.RingTheory.NoetherNormalization
import Mathlib.RingTheory.Localization.AtPrime.Basic
import Mathlib.RingTheory.LocalRing.ResidueField.Basic
import Mathlib.LinearAlgebra.Matrix.GeneralLinearGroup.Defs
import Mathlib.LinearAlgebra.Matrix.Adjugate

/-! # The Quillen–Suslin theorem

The proof is Vaserstein's: a unimodular vector over `k[x₁, …, xₙ]` can be carried to a unit vector by an
invertible matrix. Together with Hilbert's syzygy theorem, by which projective modules are stably free, this
gives the theorem. -/

open Module Polynomial Matrix

universe u v

namespace Thousand.Algebra2QuillenSuslin

section vectors

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {R S : Type*} [CommRing R] [CommRing S]

/-- Two vectors are equivalent if an invertible matrix carries the one to the other. -/
def Eqv (f g : ι → R) : Prop := ∃ M : (Matrix ι ι R)ˣ, M.1 *ᵥ f = g

theorem Eqv.refl (f : ι → R) : Eqv f f := ⟨1, by simp⟩

theorem Eqv.symm {f g : ι → R} (h : Eqv f g) : Eqv g f := by
  obtain ⟨M, rfl⟩ := h
  exact ⟨M⁻¹, by rw [Matrix.mulVec_mulVec, ← Units.val_mul, inv_mul_cancel]; simp⟩

theorem Eqv.trans {f g h : ι → R} (h1 : Eqv f g) (h2 : Eqv g h) : Eqv f h := by
  obtain ⟨M, rfl⟩ := h1
  obtain ⟨N, rfl⟩ := h2
  exact ⟨N * M, by rw [Units.val_mul, Matrix.mulVec_mulVec]⟩

theorem Eqv.map {f g : ι → R} (h : Eqv f g) (φ : R →+* S) : Eqv (φ ∘ f) (φ ∘ g) := by
  obtain ⟨M, rfl⟩ := h
  refine ⟨Units.map (φ.mapMatrix (m := ι)).toMonoidHom M, ?_⟩
  funext i
  exact (RingHom.map_mulVec φ M.1 f i).symm

theorem Eqv.smul (f : ι → R) {c : R} (hc : IsUnit c) : Eqv f (fun i => c * f i) := by
  obtain ⟨c, rfl⟩ := hc
  refine ⟨⟨scalar ι (c : R), scalar ι ((c⁻¹ : Rˣ) : R), ?_, ?_⟩, ?_⟩
  · rw [← map_mul]; simp
  · rw [← map_mul]; simp
  · funext i; simp [Matrix.scalar_apply, Matrix.mulVec_diagonal]

/-- Multiples of one entry can be added to the others. -/
theorem Eqv.add (f : ι → R) (i : ι) (c : ι → R) (hc : c i = 0) : Eqv f (fun j => f j + c j * f i) := by
  have h (c d : ι → R) (hd : d i = 0) : (1 + vecMulVec c (Pi.single i 1)) * (1 + vecMulVec d (Pi.single i 1)) =
      1 + vecMulVec (c + d) (Pi.single i 1) := by
    rw [add_mul, mul_add, mul_add, one_mul, mul_one, one_mul, vecMulVec_mul_vecMulVec]
    simp [hd, add_vecMulVec, add_assoc, add_comm, add_left_comm]
  refine ⟨⟨1 + vecMulVec c (Pi.single i 1), 1 + vecMulVec (-c) (Pi.single i 1), ?_, ?_⟩, ?_⟩
  · rw [h _ _ (by simp [hc])]; simp
  · rw [h _ _ hc]; simp
  · funext j
    simp [Matrix.add_mulVec, vecMulVec_mulVec, mul_comm]

/-- A vector with a unit entry is equivalent to a unit vector. -/
theorem eqv_of_isUnit {f : ι → R} {i : ι} (h : IsUnit (f i)) : Eqv f (Pi.single i 1) := by
  refine Eqv.symm ?_
  have hdet : ((1 : Matrix ι ι R).updateCol i f).det = f i := by
    rw [← Matrix.cramer_apply, Matrix.cramer_one]; rfl
  have hu : IsUnit ((1 : Matrix ι ι R).updateCol i f) := (Matrix.isUnit_iff_isUnit_det _).2 (hdet ▸ h)
  refine ⟨hu.unit, ?_⟩
  funext j
  simp [Matrix.mulVec_single]

theorem eqv_single (i j : ι) : Eqv (Pi.single i 1 : ι → R) (Pi.single j 1) := by
  rcases eq_or_ne i j with rfl | hij
  · exact Eqv.refl _
  have h1 : Eqv (Pi.single i 1 + Pi.single j 1 : ι → R) (Pi.single i 1) := eqv_of_isUnit (by simp [hij])
  have h2 : Eqv (Pi.single i 1 + Pi.single j 1 : ι → R) (Pi.single j 1) := eqv_of_isUnit (by simp [hij.symm])
  exact h1.symm.trans h2

/-- Unimodular vectors. -/
def Uni (f : ι → R) : Prop := ∃ w : ι → R, w ⬝ᵥ f = 1

omit [DecidableEq ι] in
theorem Uni.map {f : ι → R} (h : Uni f) (φ : R →+* S) : Uni (φ ∘ f) := by
  obtain ⟨w, hw⟩ := h
  exact ⟨φ ∘ w, by rw [← RingHom.map_dotProduct, hw, map_one]⟩

theorem Uni.eqv {f g : ι → R} (hf : Uni f) (h : Eqv f g) : Uni g := by
  obtain ⟨w, hw⟩ := hf
  obtain ⟨M, rfl⟩ := h
  refine ⟨w ᵥ* (M⁻¹).1, ?_⟩
  rw [Matrix.dotProduct_mulVec, Matrix.vecMul_vecMul, ← Units.val_mul, inv_mul_cancel]
  simpa using hw

/-- Over a local ring all unimodular vectors are equivalent to unit vectors. -/
theorem eqv_of_isLocalRing [IsLocalRing R] {f : ι → R} (h : Uni f) (i : ι) : Eqv f (Pi.single i 1) := by
  obtain ⟨w, hw⟩ := h
  obtain ⟨j, hj⟩ : ∃ j, IsUnit (f j) := by
    by_contra! hno
    have h1 : w ⬝ᵥ f ∈ IsLocalRing.maximalIdeal R :=
      Ideal.sum_mem _ fun j _ => Ideal.mul_mem_left _ _ (hno j)
    rw [hw] at h1
    exact (Ideal.ne_top_iff_one _).1 (IsLocalRing.maximalIdeal.isMaximal R).ne_top h1
  exact (eqv_of_isUnit hj).trans (eqv_single _ _)

end vectors

section horrocks

variable {A : Type*} [CommRing A] [IsLocalRing A]

omit [IsLocalRing A] in
theorem degree_C_mul_lt (c : A) {g : A[X]} {n : ℕ} (h : g.degree < n) : (C c * g).degree < n := by
  rw [degree_lt_iff_coeff_zero] at h ⊢
  intro m hm
  rw [coeff_C_mul, h m hm, mul_zero]

theorem exists_monic_lower {f : A[X]} (hf : f.Monic) {d : ℕ} (hd : f.natDegree = d + 1) :
    ∀ (t : ℕ) (g : A[X]), g.degree < (d + 1 : ℕ) → t ≤ d → IsUnit (g.coeff (d - t)) →
      ∃ a b : A[X], (a * f + b * g).degree < (d + 1 : ℕ) ∧ (a * f + b * g).coeff d = 1 := by
  have top (g : A[X]) (hg : g.degree < (d + 1 : ℕ)) (hu : IsUnit (g.coeff d)) :
      ∃ a b : A[X], (a * f + b * g).degree < (d + 1 : ℕ) ∧ (a * f + b * g).coeff d = 1 := by
    obtain ⟨c, hc⟩ := hu.exists_left_inv
    refine ⟨0, C c, ?_, ?_⟩
    · rw [zero_mul, zero_add]
      exact degree_C_mul_lt _ hg
    · rw [zero_mul, zero_add, coeff_C_mul, hc]
  intro t
  induction t with
  | zero => intro g hg _ hu; exact top g hg hu
  | succ t ih =>
    intro g hg ht hu
    by_cases hu' : IsUnit (g.coeff d)
    · exact top g hg hu'
    have h1 : (X * g - C (g.coeff d) * f).degree < ((d + 1 : ℕ) : WithBot ℕ) := by
      rw [degree_lt_iff_coeff_zero] at hg ⊢
      intro m hm
      rw [coeff_sub, coeff_C_mul]
      obtain ⟨m, rfl⟩ : ∃ l, m = l + 1 := ⟨m - 1, by omega⟩
      rw [coeff_X_mul]
      rcases eq_or_lt_of_le hm with h | h
      · obtain rfl : d = m := by omega
        have : f.coeff (d + 1) = 1 := by rw [← hd]; exact hf
        rw [this, mul_one, sub_self]
      · rw [hg m (by omega), coeff_eq_zero_of_natDegree_lt (by omega : f.natDegree < m + 1)]; simp
    have h2 : IsUnit ((X * g - C (g.coeff d) * f).coeff (d - t)) := by
      rw [coeff_sub, coeff_C_mul, show d - t = (d - (t + 1)) + 1 by omega, coeff_X_mul]
      by_contra hno
      have h3 : g.coeff d * f.coeff (d - (t + 1) + 1) ∈ IsLocalRing.maximalIdeal A :=
        Ideal.mul_mem_right _ _ hu'
      have h4 := Ideal.add_mem _ (show _ ∈ IsLocalRing.maximalIdeal A from hno) h3
      rw [sub_add_cancel] at h4
      exact h4 hu
    obtain ⟨a, b, h3, h4⟩ := ih _ h1 (by omega) h2
    refine ⟨a - b * C (g.coeff d), b * X, ?_, ?_⟩
    · rwa [show (a - b * C (g.coeff d)) * f + b * X * g = a * f + b * (X * g - C (g.coeff d) * f) by ring]
    · rwa [show (a - b * C (g.coeff d)) * f + b * X * g = a * f + b * (X * g - C (g.coeff d) * f) by ring]

/-- **Horrocks' theorem** for vectors: over `A[X]` with `A` local, a unimodular vector with a monic entry is
equivalent to a unit vector. -/
theorem horrocks {ι : Type*} [Fintype ι] [DecidableEq ι] (d : ℕ) : ∀ (f : ι → A[X]) (i : ι), Uni f →
    (f i).Monic → (f i).natDegree = d → Eqv f (Pi.single i 1) := by
  induction d with
  | zero =>
    intro f i _ hm hd
    refine eqv_of_isUnit ?_
    rw [hm.natDegree_eq_zero.1 hd]; exact isUnit_one
  | succ d ih =>
    intro f i hf hm hd
    -- the other entries are reduced modulo `f i`
    let g : ι → A[X] := fun j => f j + (if j = i then 0 else -(f j /ₘ f i)) * f i
    have hfg : Eqv f g := Eqv.add f i _ (by simp)
    have hgi : g i = f i := by simp [g]
    have hgj (j) (hj : j ≠ i) : (g j).degree < (d + 1 : ℕ) := by
      have h1 : g j = f j %ₘ f i := by
        simp only [g, if_neg hj]; rw [modByMonic_eq_sub_mul_div]; ring
      rw [h1, ← hd, ← degree_eq_natDegree hm.ne_zero]
      exact degree_modByMonic_lt _ hm
    have hgu : Uni g := hf.eqv hfg
    refine hfg.trans ?_
    -- some other entry has a unit coefficient
    obtain ⟨j, hj, s, hs⟩ : ∃ j, j ≠ i ∧ ∃ s, IsUnit ((g j).coeff s) := by
      by_contra! hno
      obtain ⟨w, hw⟩ := hgu.map (mapRingHom (IsLocalRing.residue A))
      rw [dotProduct, Finset.sum_eq_single i (fun j _ hj => by
        have : (mapRingHom (IsLocalRing.residue A) ∘ g) j = 0 := by
          ext s
          rw [Function.comp_apply, coe_mapRingHom, coeff_map, coeff_zero, IsLocalRing.residue_eq_zero_iff]
          exact hno j hj s
        rw [this, mul_zero]) (by simp)] at hw
      have h1 : IsUnit ((mapRingHom (IsLocalRing.residue A) ∘ g) i) := IsUnit.of_mul_eq_one_right _ hw
      rw [Function.comp_apply, coe_mapRingHom, hgi] at h1
      have h2 := natDegree_eq_zero_of_isUnit h1
      rw [hm.natDegree_map, hd] at h2
      omega
    have hsd : s ≤ d := by
      by_contra h
      rw [(degree_lt_iff_coeff_zero _ _).1 (hgj j hj) s (by omega)] at hs
      exact not_isUnit_zero hs
    by_cases hk : ∃ k, k ≠ i ∧ k ≠ j
    · obtain ⟨k, hki, hkj⟩ := hk
      obtain ⟨a, b, h1, h2⟩ := exists_monic_lower (hgi ▸ hm) (hgi.symm ▸ hd) (d - s) (g j) (hgj j hj) (by omega)
        (by rwa [show d - (d - s) = s by omega])
      -- a monic entry of degree `d` is made
      let c : A[X] := C (1 - (g k).coeff d)
      let g1 : ι → A[X] := fun l => g l + (if l = k then c * a else 0) * g i
      let g2 : ι → A[X] := fun l => g1 l + (if l = k then c * b else 0) * g1 j
      have e1 : Eqv g g1 := Eqv.add g i _ (by simp [hki.symm])
      have e2 : Eqv g1 g2 := Eqv.add g1 j _ (by simp [hkj.symm])
      have h3 : g2 k = g k + c * (a * g i + b * g j) := by
        simp only [g2, g1, if_pos rfl, if_neg hkj.symm]; simp; ring
      have h4 : (g2 k).degree < (d + 1 : ℕ) := by
        rw [h3]
        refine (degree_add_le _ _).trans_lt (max_lt (hgj k hki) ?_)
        exact degree_C_mul_lt _ h1
      have h5 : (g2 k).coeff d = 1 := by
        rw [h3, coeff_add, coeff_C_mul, h2]; ring
      have h6 : (g2 k).natDegree = d := by
        refine le_antisymm ?_ (le_natDegree_of_ne_zero (by rw [h5]; exact one_ne_zero))
        exact Nat.lt_succ_iff.1 ((natDegree_lt_iff_degree_lt fun h => by simp [h] at h5).2 h4)
      have h7 : (g2 k).Monic := by rw [Monic, leadingCoeff, h6, h5]
      exact (e1.trans e2).trans ((ih g2 k ((hgu.eqv e1).eqv e2) h7 h6).trans (eqv_single _ _))
    · -- two entries
      push Not at hk
      obtain ⟨w, hw⟩ := hgu
      have huniv : (Finset.univ : Finset ι) = {i, j} := by
        ext l
        simp only [Finset.mem_univ, Finset.mem_insert, Finset.mem_singleton, true_iff]
        by_cases h : l = i
        · exact .inl h
        · exact .inr (hk l h)
      have hsum (F : ι → A[X]) : ∑ l, F l = F i + F j := by rw [huniv, Finset.sum_pair hj.symm]
      rw [dotProduct, hsum] at hw
      -- the matrix `((w i, w j), (-g j, g i))`
      let M : Matrix ι ι A[X] := fun l m => if l = i then w m else if m = i then -g j else g i
      let N : Matrix ι ι A[X] := fun l m => if l = i then (if m = i then g i else -w j) else
        (if m = i then g j else w i)
      have hl (l : ι) : l = i ∨ l = j := by
        by_cases h : l = i
        · exact .inl h
        · exact .inr (hk l h)
      refine ⟨⟨M, N, ?_, ?_⟩, ?_⟩
      · ext1 l m
        rw [Matrix.mul_apply, hsum]
        rcases hl l with rfl | rfl <;> rcases hl m with rfl | rfl <;>
          simp only [M, N, if_pos rfl, if_neg hj, if_neg hj.symm, Matrix.one_apply_eq,
            Matrix.one_apply_ne hj, Matrix.one_apply_ne hj.symm, reduceIte] <;>
          first | ring1 | linear_combination hw
      · ext1 l m
        rw [Matrix.mul_apply, hsum]
        rcases hl l with rfl | rfl <;> rcases hl m with rfl | rfl <;>
          simp only [M, N, if_pos rfl, if_neg hj, if_neg hj.symm, Matrix.one_apply_eq,
            Matrix.one_apply_ne hj, Matrix.one_apply_ne hj.symm, reduceIte] <;>
          first | ring1 | linear_combination hw
      · funext l
        rw [Matrix.mulVec, dotProduct, hsum]
        rcases hl l with rfl | rfl
        · simpa [M] using hw
        · simp only [M, if_neg hj, reduceIte, Pi.single_eq_of_ne hj]; ring

end horrocks

section patching

variable {A K : Type u} [CommRing A] [CommRing K]

/-- The substitution `Y ↦ d Y` in `A[X][Y]`. -/
noncomputable def sc (d : A) : A[X][X] →+* A[X][X] := eval₂RingHom C (C (C d) * X)

theorem sc_C (d : A) (p : A[X]) : sc d (C p) = C p := eval₂_C _ _

theorem sc_X (d : A) : sc d X = C (C d) * X := eval₂_X _ _

/-- The extension of a ring homomorphism to `A[X][Y]`. -/
noncomputable def ext2 (φ : A →+* K) : A[X][X] →+* K[X][X] := mapRingHom (mapRingHom φ)

theorem ext2_CC (φ : A →+* K) (d : A) : ext2 φ (C (C d)) = C (C (φ d)) := by simp [ext2]

theorem ext2_sc (φ : A →+* K) (d : A) (q : A[X][X]) : ext2 φ (sc d q) = sc (φ d) (ext2 φ q) := by
  have : (ext2 φ).comp (sc d) = (sc (φ d)).comp (ext2 φ) := by
    refine Polynomial.ringHom_ext (fun p => ?_) ?_
    · simp only [RingHom.comp_apply, sc_C]
      have : ext2 φ (C p) = C (p.map φ) := by simp [ext2]
      rw [this, sc_C]
    · simp only [RingHom.comp_apply, sc_X, map_mul, ext2_CC]
      have : ext2 φ X = X := by simp [ext2]
      rw [this, sc_X]
  exact RingHom.congr_fun this q

theorem ext2_injective {φ : A →+* K} (hφ : Function.Injective φ) : Function.Injective (ext2 φ) :=
  map_injective _ (map_injective _ hφ)

variable (S : Submonoid A) [Algebra A K] [IsLocalization S K]

include S in
theorem exists_denominator (q : K[X][X]) :
    ∃ c ∈ S, ∃ p : A[X][X], ext2 (algebraMap A K) p = C (C (algebraMap A K c)) * q := by
  have add (q q' : K[X][X])
      (h : ∃ c ∈ S, ∃ p : A[X][X], ext2 (algebraMap A K) p = C (C (algebraMap A K c)) * q)
      (h' : ∃ c ∈ S, ∃ p : A[X][X], ext2 (algebraMap A K) p = C (C (algebraMap A K c)) * q') :
      ∃ c ∈ S, ∃ p : A[X][X], ext2 (algebraMap A K) p = C (C (algebraMap A K c)) * (q + q') := by
    obtain ⟨c, hc, p, hp⟩ := h
    obtain ⟨c', hc', p', hp'⟩ := h'
    refine ⟨c * c', S.mul_mem hc hc', C (C c') * p + C (C c) * p', ?_⟩
    simp only [map_add, map_mul, hp, hp', ext2_CC]; ring
  induction q using Polynomial.induction_on' with
  | add q q' h h' => exact add q q' h h'
  | monomial n q =>
    induction q using Polynomial.induction_on' with
    | add q q' h h' => rw [map_add]; exact add _ _ h h'
    | monomial m k =>
      obtain ⟨⟨a, c⟩, hac⟩ := IsLocalization.surj S k
      refine ⟨c, c.2, monomial n (monomial m a), ?_⟩
      simp only [ext2, coe_mapRingHom, map_monomial, C_mul_monomial]
      rw [← hac, mul_comm]

include S in
/-- If `q` has constant term `1` or `0`, then `q (c Y)` has no denominators for some `c`. -/
theorem exists_sc (q : K[X][X]) (p₀ : A[X]) (h : q.coeff 0 = p₀.map (algebraMap A K)) :
    ∃ c ∈ S, ∀ e : A, ∃ p : A[X][X], ext2 (algebraMap A K) p = sc (algebraMap A K (c * e)) q := by
  obtain ⟨c, hc, p, hp⟩ := exists_denominator (K := K) S (divX q)
  refine ⟨c, hc, fun e => ⟨C p₀ + C (C e) * X * sc (c * e) p, ?_⟩⟩
  have h1 : ext2 (algebraMap A K) (C p₀) = C (q.coeff 0) := by rw [h]; simp [ext2]
  have h2 : ext2 (algebraMap A K) X = X := by simp [ext2]
  conv_rhs => rw [← divX_mul_X_add q]
  simp only [map_add, map_mul, h1, h2, ext2_sc, hp, ext2_CC, sc_C, sc_X]
  ring

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- `f` with `p` substituted for the variable. -/
noncomputable def sub (f : ι → A[X]) (p : A[X]) : ι → A[X] := fun i => (f i).comp p

theorem exists_common {κ : Type*} [Finite κ] (P : κ → A → Prop) (h : ∀ k, ∃ c ∈ S, ∀ e, P k (c * e)) :
    ∃ c ∈ S, ∀ k, P k c := by
  have := Fintype.ofFinite κ
  classical
  choose c hc h using h
  refine ⟨∏ k, c k, S.prod_mem fun k _ => hc k, fun k => ?_⟩
  rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ k)]
  exact h k _

include S in
/-- Vaserstein's lemma: equivalence of `f` and `f(0)` over a localization. -/
theorem exists_shift (hinj : Function.Injective (algebraMap A K)) (f : ι → A[X])
    (h : Eqv (mapRingHom (algebraMap A K) ∘ f) (mapRingHom (algebraMap A K) ∘ fun i => C ((f i).eval 0))) :
    ∃ c ∈ S, ∀ s t : A[X], Eqv (sub f (s + C c * t)) (sub f s) := by
  obtain ⟨M, hM⟩ := h
  -- `M(X)⁻¹ M(X + Y)`
  let α : K[X] →+* K[X][X] := C
  let β : K[X] →+* K[X][X] := eval₂RingHom (C.comp C) (C X + X)
  let ε : K[X][X] →+* K[X] := evalRingHom 0
  have hεα : ε.comp α = RingHom.id _ := by ext <;> simp [ε, α]
  have hεβ : ε.comp β = RingHom.id _ := by ext <;> simp [ε, β]
  let Mα := Units.map (α.mapMatrix (m := ι)).toMonoidHom M
  let Mβ := Units.map (β.mapMatrix (m := ι)).toMonoidHom M
  let G : (Matrix ι ι K[X][X])ˣ := Mα⁻¹ * Mβ
  have hε (N : (Matrix ι ι K[X][X])ˣ) (hN : Units.map (ε.mapMatrix (m := ι)).toMonoidHom N = 1) (i j : ι) :
      (N.1 i j).coeff 0 = ((1 : Matrix ι ι A[X]) i j).map (algebraMap A K) := by
    have h1 := congrArg (fun U : (Matrix ι ι K[X])ˣ => U.1 i j) hN
    have h2 : (N.1 i j).coeff 0 = (1 : Matrix ι ι K[X]) i j := by
      rw [coeff_zero_eq_eval_zero]; exact h1
    rw [h2, Matrix.one_apply, Matrix.one_apply]; split_ifs <;> simp
  have hα : Units.map (ε.mapMatrix (m := ι)).toMonoidHom Mα = M := by
    refine Units.ext (Matrix.ext fun i j => ?_); exact RingHom.congr_fun hεα _
  have hβ : Units.map (ε.mapMatrix (m := ι)).toMonoidHom Mβ = M := by
    refine Units.ext (Matrix.ext fun i j => ?_); exact RingHom.congr_fun hεβ _
  have hG : Units.map (ε.mapMatrix (m := ι)).toMonoidHom G = 1 := by
    rw [map_mul, map_inv, hα, hβ, inv_mul_cancel]
  have hG' : Units.map (ε.mapMatrix (m := ι)).toMonoidHom G⁻¹ = 1 := by rw [map_inv, hG, inv_one]
  obtain ⟨c, hc, h⟩ := exists_common S
    (fun (k : Bool × ι × ι) c => ∃ p : A[X][X], ext2 (algebraMap A K) p =
      sc (algebraMap A K c) ((if k.1 then G else G⁻¹).1 k.2.1 k.2.2)) (by
      rintro ⟨b, i, j⟩
      refine exists_sc (K := K) S _ ((1 : Matrix ι ι A[X]) i j) ?_
      cases b
      · exact hε _ hG' i j
      · exact hε _ hG i j)
  choose P hP using h
  let P1 : Matrix ι ι A[X][X] := .of fun i j => P (true, i, j)
  let P2 : Matrix ι ι A[X][X] := .of fun i j => P (false, i, j)
  have e1 : (ext2 (algebraMap A K)).mapMatrix P1 = (sc (algebraMap A K c)).mapMatrix G.1 := by
    ext1 i j; exact hP (true, i, j)
  have e2 : (ext2 (algebraMap A K)).mapMatrix P2 = (sc (algebraMap A K c)).mapMatrix (G⁻¹).1 := by
    ext1 i j; exact hP (false, i, j)
  have hinj2 : Function.Injective ((ext2 (algebraMap A K)).mapMatrix (m := ι)) :=
    Matrix.map_injective (ext2_injective hinj)
  have h12 : P1 * P2 = 1 := hinj2 (by
    rw [map_mul, e1, e2, ← map_mul, ← Units.val_mul, mul_inv_cancel, Units.val_one, map_one, map_one])
  have h21 : P2 * P1 = 1 := hinj2 (by
    rw [map_mul, e1, e2, ← map_mul, ← Units.val_mul, inv_mul_cancel, Units.val_one, map_one, map_one])
  refine ⟨c, hc, fun s t => ?_⟩
  -- the relation over `A[X][Y]`
  let fβ : ι → A[X][X] := fun i => eval₂ (C.comp C) (C X + C (C c) * X) (f i)
  have hrel : P1 *ᵥ fβ = fun i => C (f i) := by
    have h1 : G.1 *ᵥ (β ∘ (mapRingHom (algebraMap A K) ∘ f)) = α ∘ (mapRingHom (algebraMap A K) ∘ f) := by
      have h2 : Mβ.1 *ᵥ (β ∘ (mapRingHom (algebraMap A K) ∘ f)) =
          Mα.1 *ᵥ (α ∘ (mapRingHom (algebraMap A K) ∘ f)) := by
        have h3 : Mβ.1 *ᵥ (β ∘ (mapRingHom (algebraMap A K) ∘ f)) =
            β ∘ (mapRingHom (algebraMap A K) ∘ fun i => C ((f i).eval 0)) := by
          rw [← hM]; funext i; exact (RingHom.map_mulVec β M.1 _ i).symm
        have h4 : Mα.1 *ᵥ (α ∘ (mapRingHom (algebraMap A K) ∘ f)) =
            α ∘ (mapRingHom (algebraMap A K) ∘ fun i => C ((f i).eval 0)) := by
          rw [← hM]; funext i; exact (RingHom.map_mulVec α M.1 _ i).symm
        rw [h3, h4]; funext i; simp [α, β]
      rw [Units.val_mul, ← Matrix.mulVec_mulVec, h2, Matrix.mulVec_mulVec, ← Units.val_mul, inv_mul_cancel]
      simp
    funext i
    refine ext2_injective hinj ?_
    rw [RingHom.map_mulVec, show P1.map (ext2 (algebraMap A K)) = G.1.map (sc (algebraMap A K c)) from e1]
    have h5 : ext2 (algebraMap A K) ∘ fβ =
        sc (algebraMap A K c) ∘ (β ∘ (mapRingHom (algebraMap A K) ∘ f)) := by
      funext j
      have : (ext2 (algebraMap A K)).comp (eval₂RingHom (C.comp C) (C X + C (C c) * X)) =
          (sc (algebraMap A K c)).comp (β.comp (mapRingHom (algebraMap A K))) := by
        refine Polynomial.ringHom_ext (fun a => ?_) ?_
        · simp [ext2, β, sc]
        · simp [ext2, β, sc]
      exact RingHom.congr_fun this (f j)
    rw [h5, ← RingHom.map_mulVec, h1]
    simp [α, sc_C, ext2]
  -- specialization
  let σ : A[X][X] →+* A[X] := eval₂RingHom (compRingHom s) t
  refine ⟨⟨σ.mapMatrix P1, σ.mapMatrix P2, by rw [← map_mul, h12, map_one], by rw [← map_mul, h21, map_one]⟩, ?_⟩
  have h6 : sub f (s + C c * t) = σ ∘ fβ := by
    funext i
    have : (compRingHom (s + C c * t) : A[X] →+* A[X]) = σ.comp (eval₂RingHom (C.comp C) (C X + C (C c) * X)) := by
      refine Polynomial.ringHom_ext (fun a => ?_) ?_
      · simp [σ]
      · simp [σ]
    exact RingHom.congr_fun this (f i)
  rw [h6]
  funext i
  refine (RingHom.map_mulVec σ P1 fβ i).symm.trans ?_
  rw [hrel]; simp [σ, sub]

/-- The local-global principle: if `f` is equivalent to `f(0)` over the localizations at all maximal ideals,
then it is so over `A[X]`. -/
theorem eqv_of_local [IsDomain A] (f : ι → A[X])
    (h : ∀ (p : Ideal A) [p.IsMaximal], Eqv (mapRingHom (algebraMap A (Localization.AtPrime p)) ∘ f)
      (mapRingHom (algebraMap A (Localization.AtPrime p)) ∘ fun i => C ((f i).eval 0))) :
    Eqv f (fun i => C ((f i).eval 0)) := by
  let J : Ideal A :=
    { carrier := {c | ∀ s t : A[X], Eqv (sub f (s + C c * t)) (sub f s)}
      zero_mem' := fun s t => by rw [C_0, zero_mul, add_zero]; exact Eqv.refl _
      add_mem' := fun {c d} hc hd s t => by
        have := (hd (s + C c * t) t).trans (hc s t)
        rwa [show s + C c * t + C d * t = s + C (c + d) * t by rw [C_add]; ring] at this
      smul_mem' := fun a c hc s t => by
        have := hc s (C a * t)
        rwa [show s + C c * (C a * t) = s + C (a • c) * t by rw [smul_eq_mul, C_mul]; ring] at this }
  have hJ : J = ⊤ := by
    by_contra hJ
    obtain ⟨p, hp, hJp⟩ := Ideal.exists_le_maximal J hJ
    obtain ⟨c, hc, h1⟩ := exists_shift (K := Localization.AtPrime p) p.primeCompl
      (IsLocalization.injective _ p.primeCompl_le_nonZeroDivisors) f (h p)
    exact hc (hJp h1)
  have h1 : (1 : A) ∈ J := hJ ▸ Submodule.mem_top
  have h2 := h1 0 X
  have h3 : sub f (0 + C 1 * X) = f := by funext i; simp [sub]
  have h4 : sub f 0 = fun i => C ((f i).eval 0) := by funext i; simp [sub]
  rwa [h3, h4] at h2

/-- A unimodular vector over `A[X]` with a monic entry is equivalent to its value at `0`. -/
theorem eqv_eval_zero [IsDomain A] (f : ι → A[X]) (hf : Uni f) (i : ι) (hi : (f i).Monic) :
    Eqv f (fun i => C ((f i).eval 0)) := by
  refine eqv_of_local f fun p _ => ?_
  have h1 := horrocks _ (mapRingHom (algebraMap A (Localization.AtPrime p)) ∘ f) i (hf.map _) (hi.map _) rfl
  refine h1.trans (Eqv.symm ?_)
  have h2 : Uni (algebraMap A (Localization.AtPrime p) ∘ (evalRingHom 0 ∘ f)) := (hf.map _).map _
  have h3 := (eqv_of_isLocalRing h2 i).map (C : Localization.AtPrime p →+* (Localization.AtPrime p)[X])
  convert h3 using 1
  · funext j; simp
  · funext j
    by_cases hj : j = i
    · subst hj; simp
    · simp [hj]

end patching

section main

/-- All unimodular vectors over `R` are equivalent to unit vectors. -/
def AllUni (R : Type u) [CommRing R] : Prop := ∀ (n : ℕ) (f : Fin (n + 1) → R), Uni f → Eqv f (Pi.single 0 1)

theorem AllUni.equiv {R S : Type u} [CommRing R] [CommRing S] (e : R ≃+* S) (h : AllUni R) : AllUni S := by
  intro n f hf
  have h1 := (h n _ (hf.map e.symm.toRingHom)).map e.toRingHom
  convert h1 using 1
  · funext i; exact (e.apply_symm_apply (f i)).symm
  · funext i
    by_cases hi : i = 0
    · subst hi; simp
    · simp [hi]

/-- Unimodular vectors over polynomial rings are equivalent to unit vectors. -/
theorem allUni_mvPolynomial (k : Type u) [Field k] (n : ℕ) : AllUni (MvPolynomial (Fin n) k) := by
  induction n with
  | zero =>
    refine AllUni.equiv (MvPolynomial.isEmptyAlgEquiv k (Fin 0)).symm.toRingEquiv fun m f hf => ?_
    exact eqv_of_isLocalRing hf 0
  | succ n ih =>
    intro m f hf
    obtain ⟨i, hi⟩ : ∃ i, f i ≠ 0 := by
      by_contra! h
      obtain ⟨w, hw⟩ := hf
      simp [dotProduct, h] at hw
    let θ : MvPolynomial (Fin (n + 1)) k ≃+* (MvPolynomial (Fin n) k)[X] :=
      ((NoetherNormalization.varChange (f i)).trans (MvPolynomial.finSuccEquiv k n)).toRingEquiv
    have hu : IsUnit (θ (f i)).leadingCoeff := NoetherNormalization.varChange_leadingCoeff_isUnit (f i) hi
    obtain ⟨c, hc⟩ := hu.exists_left_inv
    have hcu : IsUnit c := IsUnit.of_mul_eq_one _ hc
    let g : Fin (m + 1) → (MvPolynomial (Fin n) k)[X] := θ.toRingHom ∘ f
    let g' : Fin (m + 1) → (MvPolynomial (Fin n) k)[X] := fun j => C c * g j
    have h1 : Eqv g g' := Eqv.smul g (hcu.map C)
    have hg' : Uni g' := (hf.map _).eqv h1
    have hm : (g' i).Monic := by
      change (C c * g i).leadingCoeff = 1
      rw [leadingCoeff_mul, leadingCoeff_C]; exact hc
    have h2 := eqv_eval_zero g' hg' i hm
    have h3 := (ih m _ (hg'.map (evalRingHom 0))).map (C : MvPolynomial (Fin n) k →+* (MvPolynomial (Fin n) k)[X])
    have h4 : Eqv g ((C : MvPolynomial (Fin n) k →+* (MvPolynomial (Fin n) k)[X]) ∘ Pi.single 0 1) :=
      (h1.trans h2).trans h3
    have h5 := h4.map θ.symm.toRingHom
    convert h5 using 1
    · funext j; exact (θ.symm_apply_apply (f j)).symm
    · funext j
      by_cases hj : j = 0
      · subst hj; simp
      · simp [hj]

variable {R : Type u} [CommRing R] [Nontrivial R]

/-- A module `P` with `P ⊕ R` free of finite rank is free. -/
theorem free_of_prod (hR : AllUni R) {P : Type v} [AddCommGroup P] [Module R P] {l : ℕ}
    (e : (P × R) ≃ₗ[R] (Fin l → R)) : Module.Free R P := by
  match l, e with
  | 0, e =>
    have := e.injective.subsingleton
    have h1 : ((0 : P), (1 : R)) = (0, 0) := Subsingleton.elim _ _
    exact (one_ne_zero (congrArg Prod.snd h1)).elim
  | l + 1, e =>
  let π : (Fin (l + 1) → R) →ₗ[R] R := LinearMap.snd R P R ∘ₗ e.symm.toLinearMap
  let f : Fin (l + 1) → R := fun i => π (Pi.single i 1)
  have hπ (x) : π x = x ⬝ᵥ f := by
    conv_lhs => rw [pi_eq_sum_univ x, map_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [map_smul, smul_eq_mul]
    congr 2
    funext j; simp [Pi.single_apply, eq_comm]
  have hf : Uni f := ⟨e (0, 1), by rw [← hπ]; simp [π]⟩
  obtain ⟨M, hM⟩ := hR l f hf
  -- the kernel of `π` in new coordinates is `y 0 = 0`
  let φ : (Fin l → R) →ₗ[R] (Fin (l + 1) → R) :=
    { toFun := fun y => Fin.cons 0 y ᵥ* M.1
      map_add' := fun y z => by
        rw [← Matrix.add_vecMul]; congr 1
        funext i; refine Fin.cases ?_ (fun i => ?_) i <;> simp
      map_smul' := fun c y => by
        rw [RingHom.id_apply, ← Matrix.smul_vecMul]; congr 1
        funext i; refine Fin.cases ?_ (fun i => ?_) i <;> simp }
  have hφ (y) : π (φ y) = 0 := by
    rw [hπ]
    change (Fin.cons 0 y ᵥ* M.1) ⬝ᵥ f = 0
    rw [← Matrix.dotProduct_mulVec, hM]; simp
  let ψ : (Fin l → R) →ₗ[R] P := LinearMap.fst R P R ∘ₗ e.symm.toLinearMap ∘ₗ φ
  have hψ (y) : e.symm (φ y) = (ψ y, 0) := Prod.ext rfl (hφ y)
  refine Module.Free.of_equiv (LinearEquiv.ofBijective ψ ⟨?_, ?_⟩)
  · rw [injective_iff_map_eq_zero]
    intro y hy
    have h1 : φ y = 0 := e.symm.injective (by rw [hψ, hy, map_zero]; rfl)
    have h2 : (Fin.cons 0 y : Fin (l + 1) → R) = 0 := by
      have h3 := congrArg (· ᵥ* (M⁻¹).1) h1
      change (Fin.cons 0 y ᵥ* M.1) ᵥ* (M⁻¹).1 = 0 ᵥ* (M⁻¹).1 at h3
      rwa [Matrix.vecMul_vecMul, ← Units.val_mul, mul_inv_cancel, Units.val_one, Matrix.vecMul_one,
        Matrix.zero_vecMul] at h3
    funext i
    simpa using congrFun h2 i.succ
  · intro x
    let z : Fin (l + 1) → R := e (x, 0) ᵥ* (M⁻¹).1
    have hz : z ᵥ* M.1 = e (x, 0) := by
      rw [Matrix.vecMul_vecMul, ← Units.val_mul, inv_mul_cancel, Units.val_one, Matrix.vecMul_one]
    have hz0 : z 0 = 0 := by
      have h1 : π (e (x, 0)) = 0 := by simp [π]
      rw [hπ, ← hz, ← Matrix.dotProduct_mulVec, hM] at h1
      simpa using h1
    have h2 : φ (fun i => z i.succ) = e (x, 0) := by
      rw [← hz]
      change Fin.cons 0 _ ᵥ* M.1 = _
      congr 1
      funext i; refine Fin.cases ?_ (fun i => ?_) i <;> simp [hz0]
    refine ⟨fun i => z i.succ, ?_⟩
    have h3 := hψ fun i => z i.succ
    rw [h2, e.symm_apply_apply] at h3
    exact (congrArg Prod.fst h3).symm

/-- Stably free modules are free. -/
theorem free_of_stably (hR : AllUni R) (m : ℕ) : ∀ {P : Type v} [AddCommGroup P] [Module R P] {l : ℕ}
    (_ : (P × (Fin m → R)) ≃ₗ[R] (Fin l → R)), Module.Free R P := by
  induction m with
  | zero =>
    intro P _ _ l e
    exact Module.Free.of_equiv (e.symm.trans LinearEquiv.prodUnique)
  | succ m ih =>
    intro P _ _ l e
    let e' : ((P × (Fin m → R)) × R) ≃ₗ[R] (Fin l → R) :=
      ((LinearEquiv.prodAssoc R P (Fin m → R) R).trans
        ((LinearEquiv.refl R P).prodCongr ((LinearEquiv.prodComm R _ _).trans
          (Fin.consLinearEquiv R (fun _ : Fin (m + 1) => R))))).trans e
    have h1 := free_of_prod hR e'
    have h2 : Module.Finite R ((P × (Fin m → R)) × R) := Module.Finite.equiv e'.symm
    have h3 : Module.Finite R (P × (Fin m → R)) :=
      Module.Finite.of_surjective (LinearMap.fst R (P × (Fin m → R)) R) LinearMap.fst_surjective
    exact ih (Module.finBasis R (P × (Fin m → R))).equivFun

/-- Projective modules with finite free resolutions are stably free. -/
theorem stably_of_FR {n : ℕ} : ∀ {P : Type u} [AddCommGroup P] [Module R P] [Module.Projective R P],
    Algebra2HilbertSyzygy.FR R n P → ∃ m l, Nonempty ((P × (Fin m → R)) ≃ₗ[R] (Fin l → R)) := by
  induction n with
  | zero =>
    rintro P _ _ _ ⟨_, _⟩
    exact ⟨0, _, ⟨LinearEquiv.prodUnique.trans (Module.finBasis R P).equivFun⟩⟩
  | succ n ih =>
    rintro P _ _ _ ⟨a, f, hf, h⟩
    obtain ⟨s, hs⟩ := Module.projective_lifting_property f LinearMap.id hf
    have hs' (x) : f (s x) = x := LinearMap.congr_fun hs x
    let K := LinearMap.ker f
    let e : (P × K) ≃ₗ[R] (Fin a → R) := LinearEquiv.ofBijective (s.coprod K.subtype) (by
      constructor
      · rw [injective_iff_map_eq_zero]
        rintro ⟨x, y⟩ hxy
        have h0 : s x + y = 0 := hxy
        have h1 : x = 0 := by
          have := congrArg f h0
          rwa [map_add, hs', show f y = 0 from y.2, add_zero, map_zero] at this
        subst h1
        rw [map_zero, zero_add] at h0
        exact Prod.ext rfl (Subtype.ext h0)
      · intro z
        exact ⟨(f z, ⟨z - s (f z), by rw [LinearMap.mem_ker, map_sub, hs', sub_self]⟩), by simp⟩)
    have : Module.Projective R K := Module.Projective.of_split
      (LinearMap.inr R P K |> fun i => e.toLinearMap ∘ₗ i) (LinearMap.snd R P K ∘ₗ e.symm.toLinearMap) (by
        ext1 x; simp)
    obtain ⟨m, l, ⟨e'⟩⟩ := ih h
    refine ⟨l, a + m, ⟨?_⟩⟩
    exact ((LinearEquiv.refl R P).prodCongr e'.symm).trans
      ((LinearEquiv.prodAssoc R P K _).symm.trans ((e.prodCongr (LinearEquiv.refl R _)).trans
        ((LinearEquiv.sumArrowLequivProdArrow (Fin a) (Fin m) R R).symm.trans
          (LinearEquiv.funCongrLeft R R finSumFinEquiv.symm))))

/-- Q7272004, **Quillen–Suslin theorem**: every finitely generated projective module over a polynomial ring
`k[x₁, …, xₙ]` over a field `k` is free. -/
theorem quillen_suslin (k : Type u) [Field k] (n : ℕ) (P : Type v) [AddCommGroup P]
    [Module (MvPolynomial (Fin n) k) P] [Module.Finite (MvPolynomial (Fin n) k) P]
    [Module.Projective (MvPolynomial (Fin n) k) P] : Module.Free (MvPolynomial (Fin n) k) P := by
  obtain ⟨a, f, hf⟩ := Module.Finite.exists_fin' (MvPolynomial (Fin n) k) P
  let e := f.quotKerEquivOfSurjective hf
  have : Module.Projective (MvPolynomial (Fin n) k) ((Fin a → MvPolynomial (Fin n) k) ⧸ LinearMap.ker f) :=
    Module.Projective.of_equiv e.symm
  obtain ⟨m, l, ⟨e'⟩⟩ := stably_of_FR (Algebra2HilbertSyzygy.FR.mvPolynomial k n
    ((Fin a → MvPolynomial (Fin n) k) ⧸ LinearMap.ker f))
  have := free_of_stably (allUni_mvPolynomial k n) m e'
  exact Module.Free.of_equiv e

end main

end Thousand.Algebra2QuillenSuslin
