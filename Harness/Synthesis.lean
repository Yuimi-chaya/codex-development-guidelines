import Harness.Space
import Harness.Safety
import Harness.Observation

/-! Glue: reconcile one-state feasibility with state/action safety and observable gating. -/
namespace Harness.Synthesis

variable {S A V : Type}

/-- State-only repair criterion: can we safely loosen a single rule strictly somewhere?
The original policy must satisfy the separately given safety specification. A state
can be switched off iff all its base actions are safe; strict gain additionally needs
a base action it would normally reject. -/
theorem single_strict_safe_iff (B Q : S → A → Prop) (R : A → Prop)
    (old : ∀ s a, B s a → R a → Q s a) :
    (∃ p : S → Prop,
      (∀ s a, Space.gate (B s) R (p s) a → Q s a) ∧
      (∃ s, Space.Strict (Space.cut (B s) R) (Space.gate (B s) R (p s)))) ↔
    (∃ s, (∀ a, B s a → Q s a) ∧ ∃ a, B s a ∧ ¬ R a) := by
  constructor
  · rintro ⟨p, safe, s, strict⟩
    obtain ⟨hoff, witness⟩ := (Space.gate_strict_iff (B s) R (p s)).mp strict
    exact ⟨s, fun a hb => safe s a ⟨hb, fun hp => False.elim (hoff hp)⟩, witness⟩
  · rintro ⟨s, hall, witness⟩
    let p : S → Prop := fun t => ∃ a, B t a ∧ ¬ Q t a
    refine ⟨p, ?_, s, (Space.gate_strict_iff (B s) R (p s)).mpr ⟨?_, witness⟩⟩
    · intro t a ha
      apply Classical.byContradiction
      intro hn
      exact hn (old t a ha.1 (ha.2 ⟨a, ha.1, hn⟩))
    · rintro ⟨a, hb, hn⟩
      exact hn (hall a hb)

/-- Given only a view, the conservative gate is the least restrictive safe gate
among all gates using the same view and same single rule. -/
theorem observable_max_safe (B Q : S → A → Prop) (R : A → Prop)
    (obs : S → V) (old : ∀ s a, B s a → R a → Q s a) :
    let need : S → Prop := fun s => ∃ a, B s a ∧ ¬ Q s a
    let best := Observation.conservative obs need
    (∀ s a, Space.gate (B s) R (best (obs s)) a → Q s a) ∧
    (∀ gate : V → Prop, (∀ s a, Space.gate (B s) R (gate (obs s)) a → Q s a) →
      ∀ s, Space.Sub (Space.gate (B s) R (gate (obs s)))
        (Space.gate (B s) R (best (obs s)))) := by
  dsimp only
  constructor
  · intro s a ha
    apply Classical.byContradiction
    intro hn
    exact hn (old s a ha.1 (ha.2 ⟨s, rfl, a, ha.1, hn⟩))
  · intro gate safe
    have cover : Observation.Covers obs (fun s => ∃ a, B s a ∧ ¬ Q s a) gate := by
      rintro s ⟨a, hb, hn⟩
      apply Classical.byContradiction
      intro no
      exact hn (safe s a ⟨hb, fun g => False.elim (no g)⟩)
    intro s a ha
    exact ⟨ha.1, fun p => ha.2 (Observation.conservative_least cover (obs s) p)⟩

/-- Alignment of the generalized state/action graph with the original safety model. -/
theorem safety_space_agree {I : Type} (B : S → A → Prop) (R : I → A → Prop)
    (P : I → S → Prop) (s : S) (a : A) :
    Safety.Allowed B R P s a ↔ Space.graph B (fun _ => R) (fun t i => P i t) (s, a) :=
  Iff.rfl

end Harness.Synthesis
