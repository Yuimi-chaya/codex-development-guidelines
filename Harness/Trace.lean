import Std

/-! Trace safety. A guard valid at observation time need not be valid at commit time. -/

namespace Harness.Trace

universe u v
variable {State : Type u} {Action : Type v}

inductive Run (allow : State → Action → Prop)
    (step : State → Action → State → Prop) : State → List Action → State → Prop
  | nil (s) : Run allow step s [] s
  | cons {s a t rest u} :
      allow s a → step s a t → Run allow step t rest u →
      Run allow step s (a :: rest) u

/-- Weakening the pointwise policy preserves each old run under a fixed transition
relation, including its final state and action sequence. -/
theorem run_mono {old new : State → Action → Prop}
    {step : State → Action → State → Prop} {s t : State} {as : List Action}
    (sub : ∀ x a, old x a → new x a) (hr : Run old step s as t) :
    Run new step s as t := by
  induction hr with
  | nil x => exact .nil x
  | cons ha hs _ ih => exact .cons (sub _ _ ha) hs ih

theorem invariant_on_run {allow : State → Action → Prop} {step : State → Action → State → Prop}
    {inv : State → Prop} {s t : State} {as : List Action}
    (closed : ∀ x a y, inv x → allow x a → step x a y → inv y)
    (run : Run allow step s as t) (initial : inv s) : inv t := by
  induction run with
  | nil _ => exact initial
  | cons ha hs _ ih => exact ih (closed _ _ _ initial ha hs)

/-- Preservation proof only needs reachable starts; for an inductive sufficient check,
the gate is evaluated at the actual state from which each transition executes. -/
theorem invariant_all_runs_iff_one_step {allow : State → Action → Prop}
    {step : State → Action → State → Prop} {inv : State → Prop} :
    (∀ s t as, inv s → Run allow step s as t → inv t) ↔
    (∀ s a t, inv s → allow s a → step s a t → inv t) := by
  constructor
  · intro h s a t hi ha hs
    exact h s t [a] hi (.cons ha hs (.nil t))
  · intro h s t as hi hr
    exact invariant_on_run h hr hi

structure AuthState where
  valid : Bool
  unsafeWrite : Bool

inductive Op | revoke | write

def current (s : AuthState) : Op → Prop
  | .revoke => True
  | .write => s.valid = true

def transition (s : AuthState) : Op → AuthState → Prop
  | .revoke, t => t = ⟨false, s.unsafeWrite⟩
  | .write, t => t = ⟨s.valid, !s.valid || s.unsafeWrite⟩

def clean (s : AuthState) := s.unsafeWrite = false

theorem current_gate_preserves (s t : AuthState) (op : Op)
    (hi : clean s) (ha : current s op) (hs : transition s op t) : clean t := by
  cases op with
  | revoke =>
    change t = ⟨false, s.unsafeWrite⟩ at hs
    subst t
    exact hi
  | write =>
    change s.valid = true at ha
    change t = ⟨s.valid, !s.valid || s.unsafeWrite⟩ at hs
    subst t
    simpa [clean, ha] using hi

theorem current_gate_safe_trace {s t : AuthState} {ops : List Op}
    (hi : clean s) (hr : Run current transition s ops t) : clean t :=
  invariant_on_run (fun x a y => current_gate_preserves x y a) hr hi

/-- Keeping only the initial authorization creates a nonvacuous stale-read failure:
the same starting state is clean, revoke is legal, but a later write isn't authorized. -/
theorem stale_gate_counterexample :
    let s : AuthState := ⟨true, false⟩
    let t : AuthState := ⟨false, true⟩
    clean s ∧ Run (fun _ => current s) transition s [.revoke, .write] t ∧ ¬ clean t := by
  exact ⟨rfl, .cons True.intro rfl (.cons rfl rfl (.nil _)), by intro h; cases h⟩

end Harness.Trace
