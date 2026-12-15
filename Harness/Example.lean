import Harness.Finite

/-! Synthetic two-state harness fixture. This makes no assumption about empirical
test effectiveness: 'unsafe' encodes this explicit project's policy contract. -/
namespace Harness.Example

inductive Plan | focused | full | publish deriving DecidableEq, Repr
inductive Scope | prose | runtime deriving DecidableEq, Repr

def inventory : List Plan := [.focused, .full, .publish]

/-- User authorized local work only. It is not a relaxation candidate. -/
def base (p : Plan) : Bool := !(p == .publish)

def fullRule (_ : Unit) (p : Plan) : Bool := p == .full
def trigger (s : Scope) (_ : Unit) : Bool := s == .runtime

/-- Independent project contract: runtime changes require full tests, no publish. -/
def contract (s : Scope) (p : Plan) : Bool :=
  match s, p with
  | _, .publish | .runtime, .focused => false
  | _, _ => true

theorem inventory_complete (p : Plan) : p ∈ inventory := by
  cases p <;> decide

theorem gated_safe (s : Scope) :
    ∀ p, Finite.allowsB base (trigger s) fullRule [()] p = true → contract s p = true := by
  apply (Finite.violations_empty_iff (actions := inventory) (safe := contract s)
    (fun p _ => inventory_complete p)).mp
  cases s <;> rfl

/-- Strictly new local plan, with an old plan still available. -/
theorem prose_strict_and_nonempty :
    Finite.allowsB base (fun _ => true) fullRule [()] .full = true ∧
    Finite.allowsB base (fun _ => true) fullRule [()] .focused = false ∧
    Finite.allowsB base (trigger .prose) fullRule [()] .focused = true :=
  ⟨rfl, rfl, rfl⟩

theorem publish_never_admitted (s : Scope) :
    Finite.allowsB base (trigger s) fullRule [()] .publish = false := rfl

/-- Misclassifying runtime work as prose creates exactly the witness to investigate. -/
theorem wrong_scope_exposes_focused :
    Finite.violations inventory [()] base (contract .runtime) (trigger .prose) fullRule =
      [.focused] := rfl

end Harness.Example
