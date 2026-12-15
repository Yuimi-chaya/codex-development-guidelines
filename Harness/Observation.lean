import Std

/-! A state-only trigger cannot distinguish states that have the same observation.
This module examines what can be guaranteed without assuming a perfect detector. -/

namespace Harness.Observation

universe u v
variable {State : Type u} {View : Type v}

/-- All truly needed states must activate the trigger. -/
def Covers (observe : State → View) (need : State → Prop) (gate : View → Prop) : Prop :=
  ∀ s, need s → gate (observe s)

/-- No activation outside the actual need. -/
def Precise (observe : State → View) (need : State → Prop) (gate : View → Prop) : Prop :=
  ∀ s, gate (observe s) → need s

/-- Conservative trigger: at least one possible state with this view needs the rule. -/
def conservative (observe : State → View) (need : State → Prop) (v : View) : Prop :=
  ∃ s, observe s = v ∧ need s

theorem conservative_covers (observe : State → View) (need : State → Prop) :
    Covers observe need (conservative observe need) := by
  intro s hs
  exact ⟨s, rfl, hs⟩

/-- Least activation set among all covering gates (even for unrealizable views). -/
theorem conservative_least {observe : State → View} {need : State → Prop}
    {gate : View → Prop} (h : Covers observe need gate) :
    ∀ v, conservative observe need v → gate v := by
  rintro v ⟨s, rfl, hs⟩
  exact h s hs

/-- Exact detection exists iff need is constant within each observation class.
This is semantic, not a claim that the gate can be computed. -/
theorem perfect_iff_constant (observe : State → View) (need : State → Prop) :
    (∃ gate, Covers observe need gate ∧ Precise observe need gate) ↔
    (∀ s t, observe s = observe t → (need s ↔ need t)) := by
  constructor
  · rintro ⟨gate, hc, hp⟩ s t eq
    constructor
    · intro hs
      exact hp t (eq ▸ hc s hs)
    · intro ht
      exact hp s (eq.symm ▸ hc t ht)
  · intro h
    refine ⟨conservative observe need, conservative_covers observe need, ?_⟩
    rintro t ⟨s, eq, hs⟩
    exact (h s t eq).mp hs

theorem indistinguishable_forces_activation {observe : State → View}
    {need : State → Prop} {gate : View → Prop} {s t : State}
    (cover : Covers observe need gate) (eq : observe s = observe t) (hs : need s) :
    gate (observe t) := eq ▸ cover s hs

/-- An unavailable authorization signal and a real authorization must not be conflated. -/
theorem hidden_need_no_perfect :
    ¬ (∃ gate : Unit → Prop,
      Covers (fun _ : Bool => ()) (fun b => b = true) gate ∧
      Precise (fun _ : Bool => ()) (fun b => b = true) gate) := by
  rintro ⟨gate, hc, hp⟩
  have bad : (false : Bool) = true := hp false (hc true rfl)
  cases bad

end Harness.Observation
