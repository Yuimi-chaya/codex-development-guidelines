import Std

/-!
安全规格 Q 是外部给定的状态-行动关系，不由规则或候选集反推。
B 包括任务可行性和本轮不改的其他限制；规则体 R 不读取状态。
这里的安全是全称性质，非空性是另一项独立要求。下方实例均给出存活行动。
-/
namespace Harness.Safety

variable {X A I : Type}

def Safe (F Q : X → A → Prop) : Prop :=
  ∀ s a, F s a → Q s a

def Allowed (B : X → A → Prop) (R : I → A → Prop) (P : I → X → Prop)
    (s : X) (a : A) : Prop :=
  B s a ∧ ∀ i, P i s → R i a

def Hard (B : X → A → Prop) (R : I → A → Prop) (s : X) (a : A) : Prop :=
  B s a ∧ ∀ i, R i a

variable {B Q : X → A → Prop} {R : I → A → Prop} {P : I → X → Prop}

/-- 所有硬规则保留的方案都还在，所以除了原安全性，只须检查新增部分。 -/
theorem safe_iff_delta :
    Safe (Allowed B R P) Q ↔
      Safe (Hard B R) Q ∧ Safe (fun s a => Allowed B R P s a ∧ ¬ Hard B R s a) Q := by
  constructor
  · intro h
    exact ⟨fun s a ha => h s a ⟨ha.1, fun i _ => ha.2 i⟩,
      fun s a ha => h s a ha.1⟩
  · rintro ⟨old, extra⟩ s a ha
    by_cases ho : Hard B R s a
    · exact old s a ho
    · exact extra s a ⟨ha, ho⟩

/-- 从坏方案出发，而非从已放行的方案出发：活跃规则必须击中每个坏方案。 -/
theorem safe_iff_coverage :
    Safe (Allowed B R P) Q ↔
      ∀ s a, B s a → ¬ Q s a → ∃ i, P i s ∧ ¬ R i a := by
  constructor
  · intro h s a hb bad
    apply Classical.byContradiction
    intro miss
    apply bad
    apply h s a
    refine ⟨hb, ?_⟩
    intro i pi
    exact Classical.byContradiction fun fail => miss ⟨i, pi, fail⟩
  · intro cover s a ha
    apply Classical.byContradiction
    intro bad
    obtain ⟨i, pi, fail⟩ := cover s a ha.1 bad
    exact fail (ha.2 i pi)

/-- 此规则能挡住某个本来可行的坏方案。可能同时有别的规则也能挡住它。 -/
def Risk (B : X → A → Prop) (R : I → A → Prop) (Q : X → A → Prop)
    (i : I) (s : X) : Prop :=
  ∃ a, B s a ∧ ¬ Q s a ∧ ¬ R i a

/-- 不漏报潜在风险。 -/
def Complete (P T : I → X → Prop) : Prop := ∀ i s, T i s → P i s

/-- 不误报潜在风险。 -/
def Precise (P T : I → X → Prop) : Prop := ∀ i s, P i s → T i s

/-- 逐条覆盖潜在风险足够，但可能多余；下方重叠例子否定其必要性。 -/
theorem complete_sufficient (old : Safe (Hard B R) Q)
    (hc : Complete P (Risk B R Q)) : Safe (Allowed B R P) Q := by
  intro s a ha
  apply Classical.byContradiction
  intro bad
  apply bad
  apply old s a
  refine ⟨ha.1, ?_⟩
  intro i
  apply Classical.byContradiction
  intro fail
  exact fail (ha.2 i (hc i s ⟨a, ha.1, bad, fail⟩))

/-- 单独能阻断某个坏方案的规则，任何安全策略都必须在该状态激活。 -/
theorem unique_blocker_forced (h : Safe (Allowed B R P) Q)
    {s : X} {a : A} {i : I} (hb : B s a) (bad : ¬ Q s a)
    (unique : ∀ j, ¬ R j a → j = i) : P i s := by
  obtain ⟨j, pj, fail⟩ := safe_iff_coverage.mp h s a hb bad
  exact (unique j fail) ▸ pj

/-- 对某条规则做单点失效注入：始终令其不触发，不改变其他规则。 -/
def Drop (P : I → X → Prop) (lost j : I) (s : X) : Prop :=
  j ≠ lost ∧ P j s

/-- 也检查无故障情形，避免规则索引为空时把任意系统判为容错。 -/
def Resilient (B : X → A → Prop) (R : I → A → Prop)
    (P : I → X → Prop) (Q : X → A → Prop) : Prop :=
  Safe (Allowed B R P) Q ∧ ∀ lost, Safe (Allowed B R (Drop P lost)) Q

/-- 任意单规则漏触发后仍安全，当且仅当每个坏方案都有两个不同的活跃阻断者。 -/
theorem resilient_iff_double_coverage :
    Resilient B R P Q ↔
      ∀ s a, B s a → ¬ Q s a →
        ∃ i j, i ≠ j ∧ (P i s ∧ ¬ R i a) ∧ (P j s ∧ ¬ R j a) := by
  constructor
  · rintro ⟨ok, drops⟩ s a hb bad
    obtain ⟨i, pi, ri⟩ := safe_iff_coverage.mp ok s a hb bad
    obtain ⟨j, ⟨ne, pj⟩, rj⟩ := safe_iff_coverage.mp (drops i) s a hb bad
    exact ⟨i, j, Ne.symm ne, ⟨pi, ri⟩, pj, rj⟩
  · intro twice
    constructor
    · refine safe_iff_coverage.mpr ?_
      intro s a hb bad
      obtain ⟨i, _, _, hi, _⟩ := twice s a hb bad
      exact ⟨i, hi⟩
    · intro lost
      refine safe_iff_coverage.mpr ?_
      intro s a hb bad
      obtain ⟨i, j, ne, hi, hj⟩ := twice s a hb bad
      by_cases e : i = lost
      · subst lost
        exact ⟨j, ⟨Ne.symm ne, hj.1⟩, hj.2⟩
      · exact ⟨i, ⟨e, hi.1⟩, hi.2⟩

section Single
variable {r : A → Prop} {p : X → Prop}

/-- 单规则情形下 B 应当是固定其余所有规则后的剩余方案，而非未约束的全集。 -/
def Gate (B : X → A → Prop) (r : A → Prop) (p : X → Prop)
    (s : X) (a : A) : Prop :=
  B s a ∧ (p s → r a)

def Hazard (B Q : X → A → Prop) (s : X) : Prop :=
  ∃ a, B s a ∧ ¬ Q s a

/-- 先验证硬规则本身能处理全部剩余风险，然后触发器只需覆盖这些风险状态。 -/
theorem gate_safe_iff :
    Safe (Gate B r p) Q ↔
      Safe (fun s a => B s a ∧ r a) Q ∧ ∀ s, Hazard B Q s → p s := by
  constructor
  · intro ok
    constructor
    · exact fun s a h => ok s a ⟨h.1, fun _ => h.2⟩
    · rintro s ⟨a, hb, bad⟩
      apply Classical.byContradiction
      intro miss
      exact bad (ok s a ⟨hb, fun onState => (miss onState).elim⟩)
  · rintro ⟨old, detect⟩ s a ha
    apply Classical.byContradiction
    intro bad
    exact bad (old s a ⟨ha.1, ha.2 (detect s ⟨a, ha.1, bad⟩)⟩)

/-- 固定其余规则后，剩余风险触发器给出单规则族中最大的安全方案集。 -/
theorem hazard_greatest (old : Safe (fun s a => B s a ∧ r a) Q) :
    Safe (Gate B r (Hazard B Q)) Q ∧
      ∀ q, Safe (Gate B r q) Q → ∀ s a, Gate B r q s a → Gate B r (Hazard B Q) s a := by
  refine ⟨gate_safe_iff.mpr ⟨old, fun _ h => h⟩, ?_⟩
  intro q ok s a h
  exact ⟨h.1, fun hazard => h.2 ((gate_safe_iff.mp ok).2 s hazard)⟩

/-- 误报造成实际损失还要求它确实拦住了一个原本可行的方案。 -/
theorem extra_cost_iff {s : X} :
    (∃ a, Gate B r (Hazard B Q) s a ∧ ¬ Gate B r p s a) ↔
      p s ∧ ¬ Hazard B Q s ∧ ∃ a, B s a ∧ ¬ r a := by
  constructor
  · rintro ⟨a, h, excluded⟩
    have fails : ¬ r a := fun ok => excluded ⟨h.1, fun _ => ok⟩
    refine ⟨?_, fun risk => fails (h.2 risk), a, h.1, fails⟩
    apply Classical.byContradiction
    intro off
    exact excluded ⟨h.1, fun onState => (off onState).elim⟩
  · rintro ⟨onState, noRisk, a, hb, fails⟩
    exact ⟨a, ⟨hb, fun risk => (noRisk risk).elim⟩, fun h => fails (h.2 onState)⟩

end Single

/-- 固定除 i 外的全部规则得到的剩余候选集，不依赖 P i。 -/
def Rest (B : X → A → Prop) (R : I → A → Prop) (P : I → X → Prop)
    (i : I) (s : X) (a : A) : Prop :=
  B s a ∧ ∀ j, j ≠ i → P j s → R j a

/-- 在其他触发器不变时，多规则验收可化为对剩余候选加一道门。 -/
theorem residual_gate_iff {P' : I → X → Prop} {i : I}
    (fixed : ∀ j, j ≠ i → ∀ s, P j s ↔ P' j s) :
    Safe (Allowed B R P') Q ↔ Safe (Gate (Rest B R P i) (R i) (P' i)) Q := by
  constructor
  · intro ok s a ha
    apply ok s a
    refine ⟨ha.1.1, ?_⟩
    intro j pj
    by_cases e : j = i
    · subst j
      exact ha.2 pj
    · exact ha.1.2 j e ((fixed j e s).mpr pj)
  · intro ok s a ha
    exact ok s a ⟨⟨ha.1, fun j ne pj => ha.2 j ((fixed j ne s).mp pj)⟩, ha.2 i⟩

/-- 单项替换的精确回归条件。若同时改动多条，不能沿用各自测试时的剩余候选。 -/
theorem local_replacement {P' : I → X → Prop} {i : I}
    (old : Safe (Allowed B R P) Q) (fixed : ∀ j, j ≠ i → ∀ s, P j s ↔ P' j s) :
    Safe (Allowed B R P') Q ↔ ∀ s, Hazard (Rest B R P i) Q s → P' i s := by
  have prior : Safe (Gate (Rest B R P i) (R i) (P i)) Q :=
    (residual_gate_iff (i := i) (P := P) (fun _ _ _ => Iff.rfl)).mp old
  rw [residual_gate_iff fixed, gate_safe_iff]
  exact ⟨fun h => h.2, fun h => ⟨(gate_safe_iff.mp prior).1, h⟩⟩


/-! ## 非空模型一：是否允许写入

状态 true 表示只读；行动 true 表示写入，false 表示预览。
规格仅禁止只读时写入；旧规则在任何状态都禁止写入。
-/
namespace Write
def base (_ _ : Bool) : Prop := True
def rule (_ : Unit) (a : Bool) : Prop := a = false
def spec (s a : Bool) : Prop := s = true → a = false
def detect (_ : Unit) (s : Bool) : Prop := s = true
def always (_ : Unit) (_ : Bool) : Prop := True
def never (_ : Unit) (_ : Bool) : Prop := False

theorem risk_exact (i : Unit) (s : Bool) : Risk base rule spec i s ↔ detect i s := by
  constructor
  · rintro ⟨a, _, bad, _⟩
    cases s with
    | false => exact (bad fun e => Bool.noConfusion e).elim
    | true => rfl
  · intro onState
    exact ⟨true, trivial, fun h => Bool.noConfusion (h onState), Bool.noConfusion⟩

theorem baseline : Safe (Hard base rule) spec ∧ ∀ s, Hard base rule s false :=
  ⟨fun _ _ h _ => h.2 (), fun _ => ⟨trivial, fun _ => rfl⟩⟩

theorem safe_strict_gain :
    Safe (Allowed base rule detect) spec ∧
    (∀ s, Allowed base rule detect s false) ∧
    Allowed base rule detect false true ∧ ¬ Hard base rule false true :=
  ⟨fun _ _ h readOnly => h.2 () readOnly,
   fun _ => ⟨trivial, fun _ _ => rfl⟩,
   ⟨trivial, fun _ impossible => Bool.noConfusion impossible⟩,
   fun h => Bool.noConfusion (h.2 ())⟩

/-- 只保证没有误报还不够：漏报给出了具体的不安全放行。 -/
theorem missed :
    Precise never (Risk base rule spec) ∧ ¬ Complete never (Risk base rule spec) ∧
    Allowed base rule never true true ∧ ¬ Safe (Allowed base rule never) spec := by
  have leak : Allowed base rule never true true := ⟨trivial, fun _ h => h.elim⟩
  exact ⟨fun _ _ h => h.elim, fun c => c () true ((risk_exact () true).mpr rfl),
    leak, fun ok => Bool.noConfusion (ok true true leak rfl)⟩

/-- 不漏报但有误报：安全，却在允许写入的状态损失写入能力。 -/
theorem spurious :
    Complete always (Risk base rule spec) ∧ ¬ Precise always (Risk base rule spec) ∧
    Safe (Allowed base rule always) spec ∧
    Allowed base rule detect false true ∧ ¬ Allowed base rule always false true :=
  ⟨fun _ _ _ => trivial,
   fun h => Bool.noConfusion ((risk_exact () false).mp (h () false trivial)),
   fun _ _ h _ => h.2 () trivial,
   safe_strict_gain.2.2.1, fun h => Bool.noConfusion (h.2 () trivial)⟩
end Write

/-! ## 非空模型二：交叠阻断

唯一状态下有四个行动：idle、两种无害草稿和违规外发。
每条规则允许 idle 及自己一侧的草稿。两条规则都能独立阻止违规外发。
-/
namespace Overlap
inductive Act where
  | idle
  | draft (side : Bool)
  | leak

open Act

def base (_ : Unit) (_ : Act) : Prop := True
def spec (_ : Unit) (a : Act) : Prop := a ≠ leak
def rule (i : Bool) (a : Act) : Prop := a = idle ∨ a = draft i
def only (i j : Bool) (_ : Unit) : Prop := j = i
def both (_ : Bool) (_ : Unit) : Prop := True
def neither (_ : Bool) (_ : Unit) : Prop := False

theorem idle_survives (p : Bool → Unit → Prop) : Allowed base rule p () idle :=
  ⟨trivial, fun _ _ => .inl rfl⟩

theorem blocks_leak (i : Bool) : ¬ rule i leak := by
  rintro (h | h) <;> cases h

theorem both_resilient : Resilient base rule both spec := by
  constructor
  · intro s a ha e
    subst a
    exact blocks_leak true (ha.2 true trivial)
  · intro lost s a ha e
    subst a
    have ne : (!lost) ≠ lost := by cases lost <;> decide
    exact blocks_leak (!lost) (ha.2 (!lost) ⟨ne, trivial⟩)

theorem single_safe (i : Bool) : Safe (Allowed base rule (only i)) spec := by
  intro s a h e
  subst a
  exact blocks_leak i (h.2 i rfl)

theorem draft_allowed (i : Bool) : Allowed base rule (only i) () (draft i) := by
  refine ⟨trivial, ?_⟩
  intro j eq
  exact .inr (congrArg draft (Eq.symm eq))

/-- 两个单独改动都严格放宽且安全，均漏掉一条潜在风险，却不能再容忍剩下那条失效。 -/
theorem single_relaxation (i : Bool) :
    Safe (Allowed base rule (only i)) spec ∧
    (Allowed base rule (only i) () (draft i) ∧ ¬ Hard base rule () (draft i)) ∧
    ¬ Complete (only i) (Risk base rule spec) ∧ ¬ Resilient base rule (only i) spec := by
  have ne : (!i) ≠ i := by cases i <;> decide
  refine ⟨single_safe i, ⟨draft_allowed i, ?_⟩, ?_, ?_⟩
  · intro hard
    rcases hard.2 (!i) with h | h
    · cases h
    · exact ne (Act.draft.inj h).symm
  · intro hc
    exact ne (hc (!i) () ⟨leak, trivial, fun h => h rfl, blocks_leak (!i)⟩)
  · intro resilient
    have leakAfter : Allowed base rule (Drop (only i) i) () leak :=
      ⟨trivial, fun _ h => (h.1 h.2).elim⟩
    exact resilient.2 i () leak leakAfter rfl

theorem joint_failure :
    Allowed base rule neither () leak ∧ ¬ Safe (Allowed base rule neither) spec := by
  have h : Allowed base rule neither () leak := ⟨trivial, fun _ onState => onState.elim⟩
  exact ⟨h, fun ok => ok () leak h rfl⟩

/-- 最优性按放行集合的包含序定义，不按触发器数目定义。
不存在一个安全触发策略能同时保留所有安全策略放行的方案。 -/
theorem no_greatest :
    ¬ ∃ p, Safe (Allowed base rule p) spec ∧
      ∀ q, Safe (Allowed base rule q) spec →
        ∀ s a, Allowed base rule q s a → Allowed base rule p s a := by
  rintro ⟨p, safe, greatest⟩
  apply safe () leak _ rfl
  refine ⟨trivial, ?_⟩
  intro i onState
  have alt := greatest (only (!i)) (single_safe (!i)) () (draft (!i)) (draft_allowed (!i))
  rcases alt.2 i onState with h | h
  · cases h
  · have ne : (!i) ≠ i := by cases i <;> decide
    exact (ne (Act.draft.inj h)).elim
end Overlap

end Harness.Safety
