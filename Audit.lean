import Harness

/-! Kernel dependency queries for every theorem in the project. -/

-- Harness/Conflict.lean
#print axioms Harness.Conflict.inconsistent_iff_cover
#print axioms Harness.Conflict.inconsistent_of_more
#print axioms Harness.Conflict.redundant_iff_entails
#print axioms Harness.Conflict.redundant_iff_no_exclusive_veto
#print axioms Harness.Conflict.redundant_of_more
#print axioms Harness.Conflict.minimalCore_iff
#print axioms Harness.Conflict.proper_subfamily_feasible
#print axioms Harness.Conflict.prune
#print axioms Harness.Conflict.exists_minimal_core
#print axioms Harness.Conflict.two_conflict_iff
#print axioms Harness.Conflict.infinite_no_core
#print axioms Harness.Conflict.singles_not_joint
#print axioms Harness.Conflict.separated
#print axioms Harness.Conflict.overlap
#print axioms Harness.Conflict.vetoSelf_core
#print axioms Harness.Conflict.pairwise_not_joint
#print axioms Harness.Conflict.duplicate_trap

-- Harness/Example.lean
#print axioms Harness.Example.inventory_complete
#print axioms Harness.Example.gated_safe
#print axioms Harness.Example.prose_strict_and_nonempty
#print axioms Harness.Example.publish_never_admitted
#print axioms Harness.Example.wrong_scope_exposes_focused

-- Harness/Finite.lean
#print axioms Harness.Finite.allowsB_iff
#print axioms Harness.Finite.mem_violations_iff
#print axioms Harness.Finite.violations_empty_iff
#print axioms Harness.Finite.incomplete_enumeration_counterexample

-- Harness/Observation.lean
#print axioms Harness.Observation.conservative_covers
#print axioms Harness.Observation.conservative_least
#print axioms Harness.Observation.perfect_iff_constant
#print axioms Harness.Observation.indistinguishable_forces_activation
#print axioms Harness.Observation.hidden_need_no_perfect

-- Harness/Safety.lean
#print axioms Harness.Safety.safe_iff_delta
#print axioms Harness.Safety.safe_iff_coverage
#print axioms Harness.Safety.complete_sufficient
#print axioms Harness.Safety.unique_blocker_forced
#print axioms Harness.Safety.resilient_iff_double_coverage
#print axioms Harness.Safety.gate_safe_iff
#print axioms Harness.Safety.hazard_greatest
#print axioms Harness.Safety.extra_cost_iff
#print axioms Harness.Safety.residual_gate_iff
#print axioms Harness.Safety.local_replacement
#print axioms Harness.Safety.Write.risk_exact
#print axioms Harness.Safety.Write.baseline
#print axioms Harness.Safety.Write.safe_strict_gain
#print axioms Harness.Safety.Write.missed
#print axioms Harness.Safety.Write.spurious
#print axioms Harness.Safety.Overlap.idle_survives
#print axioms Harness.Safety.Overlap.blocks_leak
#print axioms Harness.Safety.Overlap.both_resilient
#print axioms Harness.Safety.Overlap.single_safe
#print axioms Harness.Safety.Overlap.draft_allowed
#print axioms Harness.Safety.Overlap.single_relaxation
#print axioms Harness.Safety.Overlap.joint_failure
#print axioms Harness.Safety.Overlap.no_greatest

-- Harness/Space.lean
#print axioms Harness.Space.strict_iff_witness
#print axioms Harness.Space.cut_strict_iff
#print axioms Harness.Space.cut_same_iff
#print axioms Harness.Space.cut_empty_iff
#print axioms Harness.Space.first_zero
#print axioms Harness.Space.first_succ
#print axioms Harness.Space.first_antitone
#print axioms Harness.Space.first_step
#print axioms Harness.Space.first_strict_iff
#print axioms Harness.Space.first_same_iff
#print axioms Harness.Space.first_empty_step_iff
#print axioms Harness.Space.first_empty_iff
#print axioms Harness.Space.finite_prefixes_not_enough
#print axioms Harness.Space.gate_on
#print axioms Harness.Space.gate_off
#print axioms Harness.Space.cut_sub_gate
#print axioms Harness.Space.gate_strict_iff
#print axioms Harness.Space.feasible_antitone
#print axioms Harness.Space.hard_sub_feasible
#print axioms Harness.Space.gain_iff
#print axioms Harness.Space.feasible_strict_iff
#print axioms Harness.Space.hard_strict_iff
#print axioms Harness.Space.graph_sub
#print axioms Harness.Space.graph_strict_iff
#print axioms Harness.Space.fixed_rules_projection
#print axioms Harness.Space.projection_can_hide_gain

-- Harness/Synthesis.lean
#print axioms Harness.Synthesis.single_strict_safe_iff
#print axioms Harness.Synthesis.observable_max_safe
#print axioms Harness.Synthesis.safety_space_agree

-- Harness/Trace.lean
#print axioms Harness.Trace.run_mono
#print axioms Harness.Trace.invariant_on_run
#print axioms Harness.Trace.invariant_all_runs_iff_one_step
#print axioms Harness.Trace.current_gate_preserves
#print axioms Harness.Trace.current_gate_safe_trace
#print axioms Harness.Trace.stale_gate_counterexample
