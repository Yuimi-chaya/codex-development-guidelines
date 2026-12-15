import Std

/-!
# 可行空间：固定背景、逐条加约束与条件化

集合用谓词表示。所有比较共用同一行动类型、同一基础可行性与同一规则内容；
只改变启用哪些规则。前 n 条规则在这里编号为 0, …, n-1。
严格包含用「单向包含且反向包含不成立」定义，不把具体增量条件写进定义。
-/

set_option autoImplicit false
namespace Harness.Space

universe u v w
variable {A : Type u} {I : Type v} {X : Type w}

def Sub (F G : A → Prop) : Prop := ∀ a, F a → G a
def Strict (F G : A → Prop) : Prop := Sub F G ∧ ¬ Sub G F
def NoPlan (F : A → Prop) : Prop := ∀ a, ¬ F a

theorem strict_iff_witness {F G : A → Prop} (h : Sub F G) :
    Strict F G ↔ ∃ a, G a ∧ ¬ F a := by
  constructor
  · intro hs
    apply Classical.byContradiction
    intro hn
    apply hs.2
    intro a ha
    exact Classical.byContradiction fun hna => hn ⟨a, ha, hna⟩
  · rintro ⟨a, hg, hf⟩
    exact ⟨h, fun rev => hf (rev a hg)⟩

/-- B 已包含其他所有不变的约束。 -/
def cut (B R : A → Prop) (a : A) : Prop := B a ∧ R a
def gate (B R : A → Prop) (p : Prop) (a : A) : Prop := B a ∧ (p → R a)

theorem cut_strict_iff (B R : A → Prop) :
    Strict (cut B R) B ↔ ∃ a, B a ∧ ¬ R a := by
  rw [strict_iff_witness (F := cut B R) (G := B) (fun _ h => h.1)]
  constructor
  · rintro ⟨a, hb, hn⟩
    exact ⟨a, hb, fun hr => hn ⟨hb, hr⟩⟩
  · rintro ⟨a, hb, hn⟩
    exact ⟨a, hb, fun h => hn h.2⟩

theorem cut_same_iff (B R : A → Prop) : cut B R = B ↔ Sub B R := by
  constructor
  · intro h a ha
    have hb : cut B R a := h.symm ▸ ha
    exact hb.2
  · intro h
    funext a
    exact propext ⟨fun ha => ha.1, fun ha => ⟨ha, h a ha⟩⟩

theorem cut_empty_iff (B R : A → Prop) :
    NoPlan (cut B R) ↔ ∀ a, B a → ¬ R a :=
  ⟨fun h a b r => h a ⟨b, r⟩, fun h a ha => h a ha.1 ha.2⟩

/-! ## 前缀定理 -/

def first (S : A → Prop) (R : Nat → A → Prop) (n : Nat) (a : A) : Prop :=
  S a ∧ ∀ i, i < n → R i a

section Prefix
variable (S : A → Prop) (R : Nat → A → Prop) (n : Nat)

theorem first_zero : first S R 0 = S := by
  funext a
  exact propext ⟨fun h => h.1, fun h => ⟨h, fun i hi => False.elim (Nat.not_lt_zero i hi)⟩⟩

theorem first_succ : first S R (n+1) = cut (first S R n) (R n) := by
  funext a
  apply propext
  constructor
  · exact fun h => ⟨⟨h.1, fun i hi => h.2 i (Nat.lt_succ_of_lt hi)⟩, h.2 n (Nat.lt_succ_self n)⟩
  · intro h
    refine ⟨h.1.1, ?_⟩
    intro i hi
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hi) with hlt | heq
    · exact h.1.2 i hlt
    · exact heq.symm ▸ h.2

theorem first_antitone {m : Nat} (hm : m ≤ n) : Sub (first S R n) (first S R m) :=
  fun _ h => ⟨h.1, fun i hi => h.2 i (Nat.lt_of_lt_of_le hi hm)⟩

theorem first_step : Sub (first S R (n+1)) (first S R n) :=
  first_antitone S R (n+1) (Nat.le_succ n)

theorem first_strict_iff :
    Strict (first S R (n+1)) (first S R n) ↔ ∃ a, first S R n a ∧ ¬ R n a := by
  rw [first_succ, cut_strict_iff]

theorem first_same_iff :
    first S R (n+1) = first S R n ↔ Sub (first S R n) (R n) := by
  rw [first_succ, cut_same_iff]

theorem first_empty_step_iff :
    NoPlan (first S R (n+1)) ↔ ∀ a, first S R n a → ¬ R n a := by
  rw [first_succ, cut_empty_iff]

/-- 每个基础方案都被某条规则排除；不同方案可以由不同规则排除。 -/
theorem first_empty_iff :
    NoPlan (first S R n) ↔ ∀ a, S a → ∃ i, i < n ∧ ¬ R i a := by
  constructor
  · intro h a ha
    apply Classical.byContradiction
    intro hn
    exact h a ⟨ha, fun i hi => Classical.byContradiction fun hr => hn ⟨i, hi, hr⟩⟩
  · intro h a ha
    obtain ⟨i, hi, hn⟩ := h a ha.1
    exact hn (ha.2 i hi)

end Prefix

/-- 每个有限版本都有方案，不保证存在能满足所有版本的同一方案。 -/
theorem finite_prefixes_not_enough :
    (∀ n, ∃ a, first (fun _ : Nat => True) (fun i a => i < a) n a) ∧
    ¬ (∃ a : Nat, ∀ i : Nat, i < a) := by
  constructor
  · exact fun n => ⟨n, trivial, fun _ h => h⟩
  · rintro ⟨a, h⟩
    exact Nat.lt_irrefl a (h a)

/-! ## 单条条件化；触发与否不改变背景约束 -/

section One
variable (B R : A → Prop) {p : Prop}

theorem gate_on (hp : p) : gate B R p = cut B R := by
  funext a
  exact propext ⟨fun h => ⟨h.1, h.2 hp⟩, fun h => ⟨h.1, fun _ => h.2⟩⟩

theorem gate_off (hp : ¬ p) : gate B R p = B := by
  funext a
  exact propext ⟨fun h => h.1, fun h => ⟨h, fun h' => False.elim (hp h')⟩⟩

theorem cut_sub_gate (p : Prop) : Sub (cut B R) (gate B R p) :=
  fun _ h => ⟨h.1, fun _ => h.2⟩

theorem gate_strict_iff (p : Prop) :
    Strict (cut B R) (gate B R p) ↔ (¬ p ∧ ∃ a, B a ∧ ¬ R a) := by
  constructor
  · intro hs
    have hn : ¬ p := fun hp => hs.2 (by rw [gate_on B R hp]; exact fun _ h => h)
    rw [gate_off B R hn, cut_strict_iff] at hs
    exact ⟨hn, hs⟩
  · rintro ⟨hn, h⟩
    rw [gate_off B R hn, cut_strict_iff]
    exact h

end One

/-! ## 任意多条规则；Q ⊆ P 即新策略只停用部分旧规则 -/

def feasible (S : A → Prop) (R : I → A → Prop) (P : I → Prop) (a : A) : Prop :=
  S a ∧ ∀ i, P i → R i a

section Family
variable (S : A → Prop) (R : I → A → Prop) {P Q : I → Prop}

theorem feasible_antitone (h : Sub Q P) : Sub (feasible S R P) (feasible S R Q) :=
  fun _ ha => ⟨ha.1, fun i hi => ha.2 i (h i hi)⟩

theorem hard_sub_feasible (Q : I → Prop) :
    Sub (feasible S R (fun _ => True)) (feasible S R Q) :=
  feasible_antitone S R (fun _ _ => trivial)

/-- 逐行动的精确增量。不要求 Q ⊆ P；若不是单向放松，还要反向检查损失。 -/
theorem gain_iff (P Q : I → Prop) (a : A) :
    (feasible S R Q a ∧ ¬ feasible S R P a) ↔
    (feasible S R Q a ∧ ∃ i, P i ∧ ¬ Q i ∧ ¬ R i a) := by
  constructor
  · rintro ⟨hq, hn⟩
    refine ⟨hq, ?_⟩
    apply Classical.byContradiction
    intro h
    apply hn
    refine ⟨hq.1, ?_⟩
    intro i hi
    exact Classical.byContradiction fun hr => h ⟨i, hi, fun q => hr (hq.2 i q), hr⟩
  · rintro ⟨hq, i, hi, _, hn⟩
    exact ⟨hq, fun hp => hn (hp.2 i hi)⟩

theorem feasible_strict_iff (h : Sub Q P) :
    Strict (feasible S R P) (feasible S R Q) ↔
    ∃ a, feasible S R Q a ∧ ∃ i, P i ∧ ¬ Q i ∧ ¬ R i a := by
  rw [strict_iff_witness (feasible_antitone S R h)]
  exact exists_congr (gain_iff S R P Q)

theorem hard_strict_iff (Q : I → Prop) :
    Strict (feasible S R (fun _ => True)) (feasible S R Q) ↔
    ∃ a, feasible S R Q a ∧ ∃ i, ¬ Q i ∧ ¬ R i a := by
  simpa only [true_and] using
    (feasible_strict_iff S R (P := fun _ => True) (Q := Q) (fun _ _ => trivial))

end Family

/-! ## 全局比较：保留状态标签，防止把不同场景中的相同行动混为一谈 -/

def graph (S : X → A → Prop) (R : X → I → A → Prop) (P : X → I → Prop)
    (z : X × A) : Prop := feasible (S z.1) (R z.1) (P z.1) z.2

section Graph
variable (S : X → A → Prop) (R : X → I → A → Prop) (P : X → I → Prop)

theorem graph_sub : Sub (graph S R (fun _ _ => True)) (graph S R P) :=
  fun z => hard_sub_feasible (S z.1) (R z.1) (P z.1) z.2

theorem graph_strict_iff :
    Strict (graph S R (fun _ _ => True)) (graph S R P) ↔
    ∃ x a, feasible (S x) (R x) (P x) a ∧ ∃ i, ¬ P x i ∧ ¬ R x i a := by
  rw [strict_iff_witness (graph_sub S R P)]
  constructor
  · rintro ⟨⟨x, a⟩, ha⟩
    obtain ⟨hf, i, _, hn, hr⟩ := (gain_iff (S x) (R x) (fun _ => True) (P x) a).mp ha
    exact ⟨x, a, hf, i, hn, hr⟩
  · rintro ⟨x, a, hf, i, hn, hr⟩
    exact ⟨(x, a), hf, fun h => hr (h.2 i trivial)⟩

/-- 在原始模型 Rᵢ(a) 下，若某行动新增，它不可能在别的状态满足全部硬规则。 -/
theorem fixed_rules_projection (T : I → A → Prop) :
    Strict (graph S (fun _ => T) (fun _ _ => True)) (graph S (fun _ => T) P) ↔
    Strict (fun a => ∃ x, feasible (S x) T (fun _ => True) a)
           (fun a => ∃ x, feasible (S x) T (P x) a) := by
  have sub : Sub (fun a => ∃ x, feasible (S x) T (fun _ => True) a)
                 (fun a => ∃ x, feasible (S x) T (P x) a) := by
    rintro a ⟨x, h⟩
    exact ⟨x, hard_sub_feasible _ _ _ _ h⟩
  rw [graph_strict_iff, strict_iff_witness sub]
  constructor
  · rintro ⟨x, a, hf, i, _, hr⟩
    refine ⟨a, ⟨x, hf⟩, ?_⟩
    rintro ⟨y, hy⟩
    exact hr (hy.2 i trivial)
  · rintro ⟨a, ⟨x, hf⟩, hn⟩
    have h : ¬ feasible (S x) T (fun _ => True) a := fun h => hn ⟨x, h⟩
    obtain ⟨_, i, _, hi, hr⟩ := (gain_iff _ _ _ _ _).mp ⟨hf, h⟩
    exact ⟨x, a, hf, i, hi, hr⟩

end Graph

/-- 若改成 Rᵢ(s,a)，仅统计曾在哪个状态可用过的行动会漏报真实增量。
    硬规则要求动作等于当前状态。仅在 true 时触发后，(false,true) 新增。 -/
theorem projection_can_hide_gain :
    let S := fun (_ _ : Bool) => True
    let R := fun (x : Bool) (_ : Unit) (a : Bool) => a = x
    let P := fun (x : Bool) (_ : Unit) => x = true
    Strict (graph S R (fun _ _ => True)) (graph S R P) ∧
    (∀ a, (∃ x, feasible (S x) (R x) (fun _ => True) a) ↔
          (∃ x, feasible (S x) (R x) (P x) a)) := by
  intro S R P
  constructor
  · apply (graph_strict_iff S R P).mpr
    exact ⟨false, true, ⟨trivial, fun _ h => by cases h⟩, (), by decide, by decide⟩
  · intro a
    exact ⟨fun _ => ⟨a, trivial, fun _ _ => rfl⟩, fun _ => ⟨a, trivial, fun _ _ => rfl⟩⟩

end Harness.Space
