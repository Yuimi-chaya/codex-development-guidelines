import Std

/-!
# Conflicts, minimal cores, and context-sensitive redundancy

Fix a state. `B` is its original feasible set, `R i` is the allowed set of
rule `i`, and `p i` records whether the rule fires in this state. Applying
the definitions to `p := fun i => P i s` restores the state parameter.
The indices and actions need not be finite unless stated.
-/

namespace Harness.Conflict

variable {A I : Type}

def Allows (B : A → Prop) (R : I → A → Prop) (p : I → Prop) (a : A) : Prop :=
  B a ∧ ∀ i, p i → R i a

def Inconsistent (B : A → Prop) (R : I → A → Prop) (p : I → Prop) : Prop :=
  ¬ ∃ a, Allows B R p a

def without (p : I → Prop) (k i : I) : Prop := p i ∧ i ≠ k

/-- Removing just this occurrence preserves the allowed set, not merely its emptiness. -/
def Redundant (B : A → Prop) (R : I → A → Prop) (p : I → Prop) (k : I) : Prop :=
  ∀ a, Allows B R (without p k) a ↔ Allows B R p a

/-- An action for which k is the only active veto. -/
def ExclusiveVeto (B : A → Prop) (R : I → A → Prop) (p : I → Prop) (k : I) : Prop :=
  ∃ a, Allows B R (without p k) a ∧ p k ∧ ¬ R k a

/-- A minimal inconsistent family, by deletion of each active member. -/
def MinimalCore (B : A → Prop) (R : I → A → Prop) (p : I → Prop) : Prop :=
  Inconsistent B R p ∧ ∀ k, p k → ∃ a, Allows B R (without p k) a

variable {B : A → Prop} {R : I → A → Prop} {p q : I → Prop} {k : I}

/-- Conflict is coverage of the original feasible set by the active vetoes.
If B is empty this holds even without rules; require a base witness to
attribute the conflict to the rules. -/
theorem inconsistent_iff_cover :
    Inconsistent B R p ↔ ∀ a, B a → ∃ i, p i ∧ ¬ R i a := by
  constructor
  · intro bad a ha
    apply Classical.byContradiction
    intro none
    apply bad
    refine ⟨a, ha, ?_⟩
    intro i hi
    exact Classical.byContradiction (fun h => none ⟨i, hi, h⟩)
  · intro cover ok
    obtain ⟨a, ha, fits⟩ := ok
    obtain ⟨i, hi, veto⟩ := cover a ha
    exact veto (fits i hi)

theorem inconsistent_of_more (bad : Inconsistent B R p) (more : ∀ i, p i → q i) :
    Inconsistent B R q := by
  rintro ⟨a, ha, fits⟩
  exact bad ⟨a, ha, fun i hi => fits i (more i hi)⟩

theorem redundant_iff_entails :
    Redundant B R p k ↔ (p k → ∀ a, Allows B R (without p k) a → R k a) := by
  constructor
  · intro same hk a ha
    exact ((same a).mp ha).2 k hk
  · intro entails a
    constructor
    · intro ha
      refine ⟨ha.1, ?_⟩
      intro i hi
      by_cases he : i = k
      · subst i
        exact entails hi a ha
      · exact ha.2 i ⟨hi, he⟩
    · intro ha
      exact ⟨ha.1, fun i hi => ha.2 i hi.1⟩

theorem redundant_iff_no_exclusive_veto :
    Redundant B R p k ↔ ¬ ExclusiveVeto B R p k := by
  rw [redundant_iff_entails]
  constructor
  · rintro entails ⟨a, ha, hk, veto⟩
    exact veto (entails hk a ha)
  · intro no hk a ha
    exact Classical.byContradiction (fun veto => no ⟨a, ha, hk, veto⟩)

/-- While k stays active, extra rules preserve its redundancy.
Removing other rules need not do so: see `duplicate_trap`. -/
theorem redundant_of_more (hk : p k) (old : Redundant B R p k)
    (more : ∀ i, p i → q i) : Redundant B R q k := by
  apply redundant_iff_entails.mpr
  intro _ a ha
  apply redundant_iff_entails.mp old hk a
  exact ⟨ha.1, fun i hi => ha.2 i ⟨more i hi.1, hi.2⟩⟩

/-- A minimal core is exactly an inconsistent family in which every
active rule has its own witness killed by no other active rule. -/
theorem minimalCore_iff :
    MinimalCore B R p ↔ Inconsistent B R p ∧ ∀ k, p k → ExclusiveVeto B R p k := by
  constructor
  · intro h
    refine ⟨h.1, ?_⟩
    intro i hi
    obtain ⟨a, ha⟩ := h.2 i hi
    refine ⟨a, ha, hi, ?_⟩
    intro hia
    apply h.1
    refine ⟨a, ha.1, ?_⟩
    intro j hj
    by_cases e : j = i
    · subst j
      exact hia
    · exact ha.2 j ⟨hj, e⟩
  · rintro ⟨bad, essential⟩
    refine ⟨bad, ?_⟩
    intro i hi
    obtain ⟨a, ha, _⟩ := essential i hi
    exact ⟨a, ha⟩

/-- Conversely, disabling any member of a minimal core suffices if no
outside constraints are added. -/
theorem proper_subfamily_feasible (h : MinimalCore B R p)
    (sub : ∀ i, q i → p i) (missing : ∃ i, p i ∧ ¬ q i) :
    ∃ a, Allows B R q a := by
  obtain ⟨k, hk, absent⟩ := missing
  obtain ⟨a, ha, fits⟩ := h.2 k hk
  refine ⟨a, ha, ?_⟩
  intro i hi
  exact fits i ⟨sub i hi, fun e => absent (e ▸ hi)⟩

/-- Scan a list of candidate removals once. A necessary rule remains
necessary after later deletions: its witness still passes the remaining
rules. This is an existence proof, not a satisfiability decision procedure. -/
theorem prune (xs : List I) (bad : Inconsistent B R p) :
    ∃ q, (∀ i, q i → p i) ∧ Inconsistent B R q ∧
      ∀ k, k ∈ xs → q k → ∃ a, Allows B R (without q k) a := by
  induction xs generalizing p with
  | nil => exact ⟨p, fun _ h => h, bad, fun _ h => by cases h⟩
  | cons i xs ih =>
    by_cases survives : Inconsistent B R (without p i)
    · obtain ⟨q, sub, hq, essential⟩ := ih survives
      refine ⟨q, fun j hj => (sub j hj).1, hq, ?_⟩
      intro k mem hk
      rcases List.mem_cons.mp mem with e | rest
      · exact False.elim ((sub k hk).2 e)
      · exact essential k rest hk
    · obtain ⟨q, sub, hq, essential⟩ := ih bad
      refine ⟨q, sub, hq, ?_⟩
      intro k mem hk
      rcases List.mem_cons.mp mem with e | rest
      · subst k
        apply Classical.byContradiction
        intro h
        apply survives
        exact inconsistent_of_more (p := without q i) h
          (fun j hj => ⟨sub j hj.1, hj.2⟩)
      · exact essential k rest hk

/-- Only the active family needs a finite enumeration. Duplicate indices
and inactive extras are harmless. Minimal means inclusion-minimal, not
minimum cardinality. -/
theorem exists_minimal_core (xs : List I) (cover : ∀ i, p i → i ∈ xs)
    (bad : Inconsistent B R p) :
    ∃ q, (∀ i, q i → p i) ∧ MinimalCore B R q := by
  obtain ⟨q, sub, hq, essential⟩ := prune xs bad
  exact ⟨q, sub, hq, fun k hk => essential k (cover k (sub k hk)) hk⟩

/-- With exactly two rules, each individually feasible against B but
mutually incompatible there, conflict occurs precisely when both fire. -/
theorem two_conflict_iff {T : Bool → A → Prop} {active : Bool → Prop}
    (single : ∀ i, ∃ a, B a ∧ T i a)
    (clash : ∀ a, B a → T false a → ¬ T true a) :
    Inconsistent B T active ↔ active false ∧ active true := by
  constructor
  · intro bad
    constructor
    · apply Classical.byContradiction
      intro absent
      obtain ⟨a, ha, ht⟩ := single true
      apply bad
      refine ⟨a, ha, ?_⟩
      intro i hi
      cases i with
      | false => exact False.elim (absent hi)
      | true => exact ht
    · apply Classical.byContradiction
      intro absent
      obtain ⟨a, ha, hf⟩ := single false
      apply bad
      refine ⟨a, ha, ?_⟩
      intro i hi
      cases i with
      | false => exact hf
      | true => exact False.elim (absent hi)
  · rintro ⟨f, t⟩ ⟨a, ha, fits⟩
    exact clash a ha (fits false f) (fits true t)

/-! ## Concrete and scalable countermodels -/

/-- Finite coverage cannot be dropped in general. With unbounded lower
bounds on a natural number, the whole family is inconsistent but no
subfamily is minimally inconsistent. -/
theorem infinite_no_core :
    Inconsistent (fun _ => True) (fun i a : Nat => i ≤ a) (fun _ => True) ∧
    ¬ ∃ q, MinimalCore (fun _ => True) (fun i a : Nat => i ≤ a) q := by
  constructor
  · rintro ⟨a, _, fits⟩
    exact Nat.not_succ_le_self a (fits (a + 1) trivial)
  · rintro ⟨q, bad, essential⟩
    obtain ⟨k, hk, _⟩ := inconsistent_iff_cover.mp bad 0 trivial
    obtain ⟨a, _, fits⟩ := essential k hk
    apply bad
    refine ⟨a + k, trivial, ?_⟩
    intro i hi
    by_cases e : i = k
    · subst i
      exact Nat.le_add_left k a
    · exact Nat.le_trans (fits i ⟨hi, e⟩) (Nat.le_add_right a k)

def demand (i a : Bool) : Prop := a = i

theorem singles_not_joint :
    (∀ i, ∃ a, demand i a) ∧ Inconsistent (fun _ => True) demand (fun _ => True) := by
  refine ⟨fun i => ⟨i, rfl⟩, ?_⟩
  rintro ⟨a, _, fits⟩
  have e : false = true := Eq.trans (Eq.symm (fits false trivial)) (fits true trivial)
  cases e

/-- In state s require only the matching rule. The unique solution matches
the independently specified action goal a = s. Both states have a solution. -/
theorem separated (s : Bool) :
    (∃ a, Allows (fun _ => True) demand (fun i => i = s) a) ∧
    ∀ a, Allows (fun _ => True) demand (fun i => i = s) a ↔ a = s := by
  refine ⟨⟨s, trivial, fun _ e => e.symm⟩, ?_⟩
  intro a
  exact ⟨fun ha => ha.2 s rfl, fun e => ⟨trivial, fun _ hi => e.trans hi.symm⟩⟩

/-- One overlapping trigger is enough to reintroduce the conflict. -/
theorem overlap (s : Bool) :
    Inconsistent (fun _ => True) demand (fun i => i = s ∨ i = true) ↔ s = false := by
  rw [two_conflict_iff (T := demand) (fun i => ⟨i, trivial, rfl⟩)
    (fun _ _ hf ht => Bool.false_ne_true (Eq.trans (Eq.symm hf) ht))]
  cases s <;> simp

/-- For any index type, give each rule a distinct action to reject.
Specializing to n indices yields a minimal n-way conflict, for arbitrary n. -/
def vetoSelf (i a : I) : Prop := a ≠ i

theorem vetoSelf_core (J : Type) :
    MinimalCore (fun _ => True) (@vetoSelf J) (fun _ => True) := by
  constructor
  · rintro ⟨a, _, fits⟩
    exact fits a trivial rfl
  · intro i _
    exact ⟨i, trivial, fun _ hj => Ne.symm hj.2⟩

inductive Option3 where
  | x | y | z
  deriving DecidableEq

open Option3 in
theorem pairwise_not_joint :
    (∀ i j : Option3, ∃ a, vetoSelf i a ∧ vetoSelf j a) ∧
    Inconsistent (fun _ => True) (@vetoSelf Option3) (fun _ => True) := by
  refine ⟨?_, (vetoSelf_core Option3).1⟩
  intro i j
  unfold vetoSelf
  cases i <;> cases j <;>
    first | exact ⟨x, by decide, by decide⟩
          | exact ⟨y, by decide, by decide⟩
          | exact ⟨z, by decide, by decide⟩

/-- Two occurrences of the same constraint; the full system is feasible.
Each is individually redundant, but removing both releases a forbidden action.
After removing either one, the remaining occurrence is no longer redundant. -/
def duplicate (_ : Bool) (a : Bool) : Prop := a = true

theorem duplicate_trap :
    Allows (fun _ => True) duplicate (fun _ => True) true ∧
    (∀ k, Redundant (fun _ => True) duplicate (fun _ => True) k) ∧
    (∀ k, ¬ Redundant (fun _ => True) duplicate (without (fun _ => True) (!k)) k) ∧
    Allows (fun _ => True) duplicate (fun _ => False) false ∧
    ¬ Allows (fun _ => True) duplicate (fun _ => True) false := by
  refine ⟨⟨trivial, fun _ _ => rfl⟩, ?_, ?_, ⟨trivial, fun _ h => h.elim⟩, ?_⟩
  · intro k
    apply redundant_iff_entails.mpr
    intro _ a ha
    exact ha.2 (!k) ⟨trivial, by cases k <;> decide⟩
  · intro k same
    apply redundant_iff_no_exclusive_veto.mp same
    refine ⟨false, ⟨trivial, ?_⟩, ⟨trivial, by cases k <;> decide⟩, Bool.false_ne_true⟩
    intro i hi
    obtain ⟨⟨_, h1⟩, h2⟩ := hi
    cases k <;> cases i <;> simp_all
  · intro ha
    exact Bool.false_ne_true (ha.2 false trivial)

end Harness.Conflict
