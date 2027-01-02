import Mathlib.Topology.Algebra.InfiniteSum.ENNReal
import Mathlib.Logic.Relation
import Mathlib.Tactic

/-! # Foster's theorem on positive recurrent Markov chains -/

namespace Thousand.Foster

open Finset ENNReal

variable {S : Type*} (p : S → S → ℝ≥0∞)

/-- The operator `(A f) i = ∑ p i j * f j`, the sum over the states `j` outside of `D`: one step of the chain that is killed when it enters `D`. -/
noncomputable def step (D : Set S) (f : S → ℝ≥0∞) (i : S) : ℝ≥0∞ := by
  classical exact ∑' j, if j ∈ D then 0 else p i j * f j

/-- The probability that the chain, started in `i`, does not visit `D` at the times `1, …, n`. -/
noncomputable def avoid (D : Set S) (n : ℕ) : S → ℝ≥0∞ := (step p D)^[n] fun _ => 1

/-- The expected value of the first time `≥ 1` at which the chain, started in `i`, is in `D`: the sum over `n` of the probabilities that this time is larger than `n`. -/
noncomputable def expectedTime (D : Set S) (i : S) : ℝ≥0∞ := ∑' n, avoid p D n i

/-- The transition probabilities of a Markov chain. -/
def IsStochastic : Prop := ∀ i, ∑' j, p i j = 1

/-- The chain is irreducible: every state can be reached from every state. -/
def Irreducible : Prop := ∀ i j, Relation.ReflTransGen (fun i j => 0 < p i j) i j

/-- The chain is positive recurrent: the expected return time of every state is finite. -/
def PositiveRecurrent : Prop := ∀ i, expectedTime p {i} i < ∞

variable {p}

section step

variable (D : Set S)

theorem step_def [DecidablePred (· ∈ D)] (f : S → ℝ≥0∞) (i : S) : step p D f i = ∑' j, if j ∈ D then 0 else p i j * f j := by
  unfold step; exact tsum_congr fun j => by split_ifs <;> rfl

theorem step_mono {f g : S → ℝ≥0∞} (h : ∀ j, j ∉ D → f j ≤ g j) (i : S) : step p D f i ≤ step p D g i := by
  classical
  unfold step; refine ENNReal.tsum_le_tsum fun j => ?_
  split_ifs with hj
  · exact le_rfl
  · gcongr; exact h j hj

theorem step_add (f g : S → ℝ≥0∞) (i : S) : step p D (fun j => f j + g j) i = step p D f i + step p D g i := by
  classical
  unfold step; rw [← ENNReal.tsum_add]; exact tsum_congr fun j => by split_ifs <;> ring

theorem step_mul (c : ℝ≥0∞) (f : S → ℝ≥0∞) (i : S) : step p D (fun j => c * f j) i = c * step p D f i := by
  classical
  unfold step; rw [← ENNReal.tsum_mul_left]; exact tsum_congr fun j => by split_ifs <;> ring

theorem step_tsum (f : ℕ → S → ℝ≥0∞) (i : S) : step p D (fun j => ∑' n, f n j) i = ∑' n, step p D (f n) i := by
  classical
  unfold step; rw [ENNReal.tsum_comm]; refine tsum_congr fun j => ?_
  split_ifs
  · simp
  · rw [ENNReal.tsum_mul_left]

theorem step_sum (f : ℕ → S → ℝ≥0∞) (N : ℕ) (i : S) : step p D (fun j => ∑ n ∈ range N, f n j) i = ∑ n ∈ range N, step p D (f n) i := by
  induction N with
  | zero => classical simp [step]
  | succ N ih => simp_rw [sum_range_succ]; rw [step_add, ih]

theorem step_one_le (hp : IsStochastic p) (i : S) : step p D (fun _ => 1) i ≤ 1 := by
  classical
  refine le_trans ?_ (hp i).le; unfold step; refine ENNReal.tsum_le_tsum fun j => ?_
  split_ifs <;> simp

theorem le_step {f : S → ℝ≥0∞} {i j : S} (hj : j ∉ D) : p i j * f j ≤ step p D f i := by
  classical
  unfold step; refine le_trans ?_ (ENNReal.le_tsum j); rw [if_neg hj]

end step

theorem avoid_succ (D : Set S) (n : ℕ) : avoid p D (n + 1) = step p D (avoid p D n) := Function.iterate_succ_apply' _ _ _

theorem avoid_le (hp : IsStochastic p) (D : Set S) (n : ℕ) (i : S) : avoid p D n i ≤ 1 := by
  induction n generalizing i with
  | zero => exact le_rfl
  | succ n ih => rw [avoid_succ]; exact (step_mono D (fun j _ => ih j) i).trans (step_one_le D hp i)

theorem expectedTime_eq (D : Set S) (i : S) : expectedTime p D i = 1 + step p D (expectedTime p D) i := by
  have : expectedTime p D = fun j => ∑' n, avoid p D n j := rfl
  rw [this, step_tsum]
  have h := tsum_eq_zero_add' (f := fun n => avoid p D n i) ENNReal.summable
  refine h.trans ?_
  simp_rw [avoid_succ]; rfl

/-- The expected value of the minimum of `N` and the first time `≥ 1` in `D`. -/
noncomputable def trunc (p : S → S → ℝ≥0∞) (D : Set S) (N : ℕ) (i : S) : ℝ≥0∞ := ∑ n ∈ range N, avoid p D n i

theorem trunc_succ (D : Set S) (N : ℕ) (i : S) : trunc p D (N + 1) i = 1 + step p D (trunc p D N) i := by
  have : trunc p D N = fun j => ∑ n ∈ range N, avoid p D n j := rfl
  rw [this, step_sum]
  simp_rw [trunc, sum_range_succ', avoid_succ]; rw [add_comm]; rfl

theorem trunc_le (hp : IsStochastic p) (D : Set S) (N : ℕ) (i : S) : trunc p D N i ≤ N := by
  refine (sum_le_sum fun n _ => avoid_le hp D n i).trans ?_; simp

/-- A function that drops by one outside of `D` bounds the expected time to `D`. -/
theorem trunc_le_of_drift {D : Set S} {f : S → ℝ≥0∞} (h : ∀ i, i ∉ D → 1 + step p D f i ≤ f i) (N : ℕ) : ∀ i, i ∉ D → trunc p D N i ≤ f i := by
  induction N with
  | zero => intro i _; simp [trunc]
  | succ N ih => intro i hi; rw [trunc_succ]; exact le_trans (by gcongr; exact step_mono D ih i) (h i hi)

theorem expectedTime_le_of_trunc {D : Set S} {i : S} {c : ℝ≥0∞} (h : ∀ N, trunc p D N i ≤ c) : expectedTime p D i ≤ c := by
  rw [expectedTime, ENNReal.tsum_eq_iSup_nat]; exact iSup_le h

/-- From every state, there is a positive probability to reach `a`. -/
theorem exists_avoid_lt (hp : IsStochastic p) (hirr : Irreducible p) (a i : S) : ∃ n, avoid p {a} n i < 1 := by
  classical
  have key : ∀ i k, 0 < p i k → (k = a ∨ ∃ n, avoid p {a} n k < 1) → ∃ n, avoid p {a} n i < 1 := by
    intro i k hik hk
    obtain ⟨n, hn⟩ : ∃ n, k = a ∨ avoid p {a} n k < 1 := by rcases hk with h | ⟨n, h⟩; exacts [⟨0, .inl h⟩, ⟨n, .inr h⟩]
    refine ⟨n + 1, ?_⟩
    rw [avoid_succ, ← hp i]
    have hik' : p i k ≠ ∞ := ne_top_of_le_ne_top one_ne_top (hp i ▸ ENNReal.le_tsum k)
    unfold step
    refine ENNReal.tsum_lt_tsum (i := k) ?_ (fun j => ?_) ?_
    · refine ne_top_of_le_ne_top one_ne_top (le_trans (ENNReal.tsum_le_tsum fun j => ?_) (hp i).le)
      split_ifs
      · exact zero_le
      · exact mul_le_of_le_one_right' (avoid_le hp _ _ _)
    · split_ifs
      · exact zero_le
      · exact mul_le_of_le_one_right' (avoid_le hp _ _ _)
    · split_ifs with h
      · exact hik
      · have := ENNReal.mul_lt_mul_right hik.ne' hik' (hn.resolve_left (by simpa using h))
        simpa using this
  have h1 : ∀ j, j = a ∨ ∃ n, avoid p {a} n j < 1 := by
    intro j
    induction hirr j a using Relation.ReflTransGen.head_induction_on with
    | refl => exact .inl rfl
    | head h _ ih => exact .inr (key _ _ h ih)
  obtain ⟨k, hk⟩ : ∃ k, 0 < p i k := by
    by_contra h
    push Not at h
    have := hp i
    rw [ENNReal.tsum_eq_zero.2 fun k => le_zero_iff.1 (h k)] at this; simp at this
  exact key i k hk (h1 k)

/-- Q5473576, **Foster's theorem**: an irreducible Markov chain on a set `S` of states with the transition probabilities `p i j` is positive recurrent if and only if there are a function `V : S → [0, ∞)`, a finite set `F` of states and `ε > 0`, such that the expected value
`∑ j, p i j * V j` of `V` after one step is finite for `i ∈ F`, and at most `V i - ε` for `i ∉ F`. -/
theorem foster (hp : IsStochastic p) (hirr : Irreducible p) :
    PositiveRecurrent p ↔ ∃ (V : S → NNReal) (F : Finset S) (ε : NNReal), 0 < ε ∧ (∀ i ∈ F, ∑' j, p i j * V j < ∞) ∧ ∀ i ∉ F, ∑' j, p i j * V j + ε ≤ V i := by
  classical
  constructor
  · intro h
    rcases isEmpty_or_nonempty S with hS | ⟨⟨a⟩⟩
    · exact ⟨fun _ => 0, ∅, 1, one_pos, by simp, fun i => hS.elim i⟩
    have fin : ∀ i, expectedTime p {a} i < ∞ := by
      intro i
      induction hirr a i with
      | refl => exact h a
      | tail _ hjk ih =>
        rename_i j k _
        by_cases hk : k = a
        · rw [hk]; exact h a
        rw [expectedTime_eq] at ih
        have h1 := (le_step (p := p) {a} (f := expectedTime p {a}) (i := j) (j := k) (by simpa using hk)).trans_lt (lt_of_le_of_lt le_add_self ih)
        rcases ENNReal.mul_lt_top_iff.1 h1 with h | h | h
        · exact h.2
        · exact absurd h hjk.ne'
        · rw [h]; exact zero_lt_top
    let V : S → NNReal := fun i => if i = a then 0 else (expectedTime p {a} i).toNNReal
    have hV : ∀ i, ∑' j, p i j * V j + 1 = expectedTime p {a} i := by
      intro i
      rw [expectedTime_eq, add_comm]; congr 1
      unfold step; refine tsum_congr fun j => ?_
      by_cases hj : j = a
      · simp [V, hj]
      · simp [V, hj, ENNReal.coe_toNNReal (fin j).ne]
    refine ⟨V, {a}, 1, one_pos, fun i _ => lt_of_le_of_lt le_self_add ((hV i).trans_lt (fin i)), fun i hi => ?_⟩
    have hi' : i ≠ a := by simpa using hi
    rw [ENNReal.coe_one, hV]; simp [V, hi', ENNReal.coe_toNNReal (fin i).ne]
  · rintro ⟨V, F, ε, hε, h1, h2⟩ a
    have hε' : (ε : ℝ≥0∞) ≠ 0 := by simpa using hε.ne'
    let M : S → ℝ≥0∞ := expectedTime p (F : Set S)
    have hdr : ∀ i, step p (F : Set S) (fun j => (ε : ℝ≥0∞)⁻¹ * V j) i ≤ (ε : ℝ≥0∞)⁻¹ * ∑' j, p i j * V j := by
      intro i; rw [step_mul]; gcongr; unfold step
      exact ENNReal.tsum_le_tsum fun j => by split_ifs <;> simp
    have M1 : ∀ i, i ∉ (F : Set S) → M i ≤ (ε : ℝ≥0∞)⁻¹ * V i := fun i hi => expectedTime_le_of_trunc fun N => trunc_le_of_drift (fun i hi => by
      calc _ ≤ 1 + (ε : ℝ≥0∞)⁻¹ * ∑' j, p i j * V j := by gcongr; exact hdr i
        _ = (ε : ℝ≥0∞)⁻¹ * (∑' j, p i j * V j + ε) := by rw [mul_add, ENNReal.inv_mul_cancel hε' coe_ne_top, add_comm]
        _ ≤ _ := by gcongr; exact h2 i hi) N i hi
    have M2 : ∀ i, M i < ∞ := by
      intro i
      by_cases hi : i ∈ F
      · change expectedTime p _ i < ∞
        rw [expectedTime_eq]
        refine ENNReal.add_lt_top.2 ⟨one_lt_top, ((step_mono _ M1 i).trans (hdr i)).trans_lt (ENNReal.mul_lt_top (by simpa using hε) (h1 i hi))⟩
      · exact (M1 i hi).trans_lt (ENNReal.mul_lt_top (by simpa using hε) coe_lt_top)
    let B : ℝ≥0∞ := ∑ j ∈ F, M j
    have hB : B < ∞ := ENNReal.sum_lt_top.2 fun j _ => M2 j
    have PM : ∀ i, ∑' j, p i j * M j ≤ M i + B := by
      intro i
      have e : ∀ j, p i j * M j ≤ (if j ∈ (F : Set S) then 0 else p i j * M j) + p i j * B := by
        intro j
        split_ifs with hj
        · rw [zero_add]; gcongr; exact single_le_sum (f := M) (fun _ _ => zero_le) hj
        · exact le_self_add
      refine (ENNReal.tsum_le_tsum e).trans ?_
      rw [ENNReal.tsum_add, ENNReal.tsum_mul_right, hp i, one_mul]
      gcongr
      change _ ≤ expectedTime p _ i
      rw [expectedTime_eq, step_def]; exact le_add_self
    -- the truncated expected time to `a`
    have T1 : ∀ N K, (∀ j ∈ F, ∀ n ≤ N, trunc p {a} n j ≤ K) → ∀ j, trunc p {a} N j ≤ M j + K := by
      intro N
      induction N with
      | zero => intro K _ j; simp [trunc]
      | succ N ih =>
        intro K hK j
        rw [trunc_succ]
        have h3 := ih K fun j hj n hn => hK j hj n (hn.trans N.le_succ)
        calc _ ≤ 1 + ∑' k, ((if k ∈ (F : Set S) then 0 else p j k * M k) + p j k * K) := by
              gcongr; unfold step; refine ENNReal.tsum_le_tsum fun k => ?_
              by_cases hk : k ∈ (F : Set S)
              · rw [if_pos hk, zero_add]; split_ifs
                · exact zero_le
                · gcongr; exact hK k hk N N.le_succ
              · rw [if_neg hk]; split_ifs
                · exact zero_le
                · rw [← mul_add]; gcongr; exact h3 k
          _ = _ := by
              rw [ENNReal.tsum_add, ENNReal.tsum_mul_right, hp j, one_mul, ← add_assoc]
              congr 1; change _ = expectedTime p _ j; rw [expectedTime_eq, step_def]
    have T2 : ∀ N ℓ i, trunc p {a} N i ≤ ℓ + (step p {a})^[ℓ] (trunc p {a} N) i := by
      intro N ℓ
      have mono : ∀ n i, trunc p {a} n i ≤ trunc p {a} (n + 1) i := fun n i => by rw [trunc, trunc, sum_range_succ]; exact le_self_add
      induction ℓ with
      | zero => intro i; simp
      | succ ℓ ih =>
        intro i
        refine (mono N i).trans ?_
        rw [trunc_succ, Function.iterate_succ_apply']
        calc _ ≤ 1 + step p {a} (fun j => (ℓ : ℝ≥0∞) * 1 + (step p {a})^[ℓ] (trunc p {a} N) j) i := by
              gcongr; exact step_mono _ (fun j _ => by rw [mul_one]; exact ih j) i
          _ = 1 + (ℓ * step p {a} (fun _ => 1) i + step p {a} ((step p {a})^[ℓ] (trunc p {a} N)) i) := by rw [step_add, step_mul]
          _ ≤ 1 + (ℓ * 1 + step p {a} ((step p {a})^[ℓ] (trunc p {a} N)) i) := by gcongr; exact step_one_le _ hp i
          _ = _ := by push_cast; ring
    have T3 : ∀ K ℓ i, (step p {a})^[ℓ] (fun j => M j + K) i ≤ M i + ℓ * B + K * avoid p {a} ℓ i := by
      intro K ℓ
      induction ℓ with
      | zero => intro i; simp [avoid]
      | succ ℓ ih =>
        intro i
        rw [Function.iterate_succ_apply', avoid_succ]
        calc _ ≤ step p {a} (fun j => (M j + ℓ * B * 1) + K * avoid p {a} ℓ j) i := step_mono _ (fun j _ => by rw [mul_one]; exact ih j) i
          _ = step p {a} M i + ℓ * B * step p {a} (fun _ => 1) i + K * step p {a} (avoid p {a} ℓ) i := by rw [step_add, step_add, step_mul, step_mul]
          _ ≤ (M i + B) + ℓ * B * 1 + K * step p {a} (avoid p {a} ℓ) i := by
              gcongr
              · refine le_trans ?_ (PM i); unfold step; exact ENNReal.tsum_le_tsum fun j => by split_ifs <;> simp
              · exact step_one_le _ hp i
          _ = _ := by push_cast; ring
    choose ℓ hℓ using exists_avoid_lt hp hirr a
    let C : S → ℝ≥0∞ := fun i => ℓ i + (M i + ℓ i * B)
    have hC : ∀ i, C i < ∞ := fun i => ENNReal.add_lt_top.2 ⟨natCast_lt_top _, ENNReal.add_lt_top.2 ⟨M2 i, ENNReal.mul_lt_top (natCast_lt_top _) hB⟩⟩
    let Q : ℝ≥0∞ := ∑ i ∈ F, C i / (1 - avoid p {a} (ℓ i) i)
    have hQ : Q < ∞ := ENNReal.sum_lt_top.2 fun i _ => ENNReal.div_lt_top (hC i).ne (tsub_pos_of_lt (hℓ i)).ne'
    have bound : ∀ N, ∀ j ∈ F, trunc p {a} N j ≤ Q := by
      intro N j hj
      obtain ⟨i, hi, hmax⟩ := exists_max_image F (trunc p {a} N) ⟨j, hj⟩
      refine (hmax j hj).trans ?_
      have mono : ∀ j, Monotone fun n => trunc p {a} n j := fun j => monotone_nat_of_le_succ fun n => by rw [trunc, trunc, sum_range_succ]; exact le_self_add
      set K := trunc p {a} N i
      have hK : K ≠ ∞ := ne_top_of_le_ne_top (natCast_ne_top N) (trunc_le hp _ _ _)
      have h3 := T1 N K fun j hj n hn => (mono j hn).trans (hmax j hj)
      have h4 : K ≤ C i + K * avoid p {a} (ℓ i) i := by
        refine (T2 N (ℓ i) i).trans ?_
        have it : ∀ n (f g : S → ℝ≥0∞), (∀ j, f j ≤ g j) → ∀ j, (step p {a})^[n] f j ≤ (step p {a})^[n] g j := by
          intro n f g hfg
          induction n with
          | zero => exact hfg
          | succ n ih => intro j; rw [Function.iterate_succ_apply', Function.iterate_succ_apply']; exact step_mono _ (fun j _ => ih j) j
        have := (it (ℓ i) _ _ h3 i).trans (T3 K (ℓ i) i)
        calc _ ≤ (ℓ i : ℝ≥0∞) + (M i + ℓ i * B + K * avoid p {a} (ℓ i) i) := by gcongr
          _ = _ := by simp only [C]; ring
      have h5 : K * (1 - avoid p {a} (ℓ i) i) ≤ C i := by
        rw [ENNReal.mul_sub (fun _ _ => hK), mul_one]; exact tsub_le_iff_right.2 h4
      have h6 : K ≤ C i / (1 - avoid p {a} (ℓ i) i) := (ENNReal.le_div_iff_mul_le (.inl (tsub_pos_of_lt (hℓ i)).ne') (.inl (ne_top_of_le_ne_top one_ne_top tsub_le_self))).2 h5
      exact h6.trans (single_le_sum (f := fun i => C i / (1 - avoid p {a} (ℓ i) i)) (fun _ _ => zero_le) hi)
    refine (expectedTime_le_of_trunc fun N => T1 N Q (fun j hj n _ => bound n j hj) a).trans_lt (ENNReal.add_lt_top.2 ⟨M2 a, hQ⟩)

end Thousand.Foster
