import Std

/-! A computable checker for finite, explicitly enumerated policy tables. -/
namespace Harness.Finite

universe u v
variable {Action : Type u} {Rule : Type v}

/-- Boolean policy feasibility; false triggers admit actions without a rule check. -/
def allowsB (base : Action → Bool) (trigger : Rule → Bool)
    (rule : Rule → Action → Bool) (rules : List Rule) (a : Action) : Bool :=
  base a && rules.all (fun i => !trigger i || rule i a)

theorem allowsB_iff (base : Action → Bool) (trigger : Rule → Bool)
    (rule : Rule → Action → Bool) (rules : List Rule) (a : Action) :
    allowsB base trigger rule rules a = true ↔
      base a = true ∧ ∀ i, i ∈ rules → trigger i = true → rule i a = true := by
  simp only [allowsB, Bool.and_eq_true, List.all_eq_true]
  constructor
  · rintro ⟨hb, hall⟩
    refine ⟨hb, ?_⟩
    intro i hi ht
    simpa [ht] using hall i hi
  · rintro ⟨hb, hall⟩
    refine ⟨hb, ?_⟩
    intro i hi
    cases ht : trigger i with
    | false => simp
    | true => simpa using hall i hi ht

/-- Keep the bad candidates themselves, not just a green/red indicator. -/
def violations (actions : List Action) (rules : List Rule)
    (base safe : Action → Bool) (trigger : Rule → Bool) (rule : Rule → Action → Bool) :
    List Action :=
  actions.filter (fun a => allowsB base trigger rule rules a && !safe a)

theorem mem_violations_iff {actions : List Action} {rules : List Rule}
    {base safe : Action → Bool} {trigger : Rule → Bool} {rule : Rule → Action → Bool} {a : Action} :
    a ∈ violations actions rules base safe trigger rule ↔
    a ∈ actions ∧ (base a = true ∧ ∀ i, i ∈ rules → trigger i = true → rule i a = true) ∧
      safe a = false := by
  simp only [violations, List.mem_filter, Bool.and_eq_true, Bool.not_eq_true', allowsB_iff]

/-- Global soundness on the action type requires a coverage proof, not just an empty report. -/
theorem violations_empty_iff {actions : List Action} {rules : List Rule}
    {base safe : Action → Bool} {trigger : Rule → Bool} {rule : Rule → Action → Bool}
    (complete : ∀ a, base a = true → a ∈ actions) :
    violations actions rules base safe trigger rule = [] ↔
      ∀ a, allowsB base trigger rule rules a = true → safe a = true := by
  constructor
  · intro report a ha
    obtain ⟨hb, hf⟩ := (allowsB_iff base trigger rule rules a).mp ha
    cases hs : safe a with
    | false =>
      have h := mem_violations_iff.mpr ⟨complete a hb, ⟨hb, hf⟩, hs⟩
      rw [report] at h
      cases h
    | true => rfl
  · intro h
    cases hr : violations actions rules base safe trigger rule with
    | nil => rfl
    | cons a rest =>
      have hm : a ∈ violations actions rules base safe trigger rule := by simp [hr]
      obtain ⟨_, ha, hs⟩ := mem_violations_iff.mp hm
      have he := h a ((allowsB_iff base trigger rule rules a).mpr ha)
      rw [hs] at he
      cases he

/-- A green report over a partial inventory misses the unlisted bad action. -/
theorem incomplete_enumeration_counterexample :
    violations [true] [()] (fun _ : Bool => true) id (fun _ => false) (fun _ => id) = [] ∧
    allowsB (fun _ : Bool => true) (fun _ => false) (fun (_ : Unit) => id) [()] false = true ∧
    (id false : Bool) = false := by
  exact ⟨rfl, rfl, rfl⟩

end Harness.Finite
