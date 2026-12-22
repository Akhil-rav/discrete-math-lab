import Init

/-! Lemma 7, at the level of the crossing counts for a single expansion.
The graph-to-count identities and existence of matching lifts are inputs.
A list indexes the cuts, so overlaps and repetitions are allowed. -/
namespace SharpRatio.Rounding

/-- Counts for an old shore and one matching. The difference of directional
edge counts is k times the difference of directional matching counts. -/
def Balance (k size hits : Nat) : Prop :=
  ∃ a b x y : Nat, size = a + b ∧ hits = x + y ∧ a + k*y = b + k*x

theorem small_even {k size hits : Nat} (h : Balance k size hits)
    (small : size < k) : (∃ i, size = i+i) ∧ (∃ j, hits = j+j) := by
  obtain ⟨a,b,x,y,hs,hh,eq⟩ := h
  have same : x = y := by
    by_cases lt : x < y
    · have le := Nat.mul_le_mul_left k (show x + 1 ≤ y by omega)
      rw [Nat.mul_succ] at le
      omega
    by_cases gt : y < x
    · have le := Nat.mul_le_mul_left k (show y + 1 ≤ x by omega)
      rw [Nat.mul_succ] at le
      omega
    omega
  subst y
  exact ⟨⟨a, by omega⟩, ⟨x, by omega⟩⟩

/-- A shore normalized to contain at most half the ports. The old shore
puts the whole block outside. Each index chooses a matching and a lift.
The external count changes by one per included port. A lifted matching can
gain at most one hit per included block vertex, by disjointness. -/
structure Cut (k : Nat) (I : Type) where
  p : Nat
  q : Nat
  half : 2*p ≤ k
  external : Nat
  old : Nat
  lost : Nat
  lost_le : lost ≤ p
  toggle : external + p = old + 2*lost
  oldHits : I → Nat
  hits : I → Nat
  subset : ∀ i, oldHits i ≤ old
  balance : ∀ i, Balance k old (oldHits i)
  gain : ∀ i, hits i ≤ oldHits i + p + q

variable {k T : Nat} {I : Type}

def Cut.size (c : Cut k I) : Nat :=
  c.external + ((k-1)*c.p + (k-2*c.p)*c.q)

/-- For a split cheap cut, only a single block vertex lies inside.
The borderline two-vertex possibility contradicts old boundary parity. -/
theorem classify (hk : 9 ≤ k) (c : Cut k I) (i : I)
    (cheap : c.size ≤ 2*k-3) :
    (c.p = 0 ∧ c.q = 0 ∧ c.old = c.size) ∨
    (c.p + c.q = 1 ∧ c.old + k ≤ c.size + 2 ∧ c.old < k) := by
  have toggle := c.toggle
  have lost := c.lost_le
  unfold Cut.size at *
  have small : c.p ≤ 1 := by
    apply Classical.byContradiction
    intro large
    have le := Nat.mul_le_mul_left (k-1) (show 2 ≤ c.p by omega)
    omega
  by_cases hp : c.p = 0
  · simp [hp] at cheap ⊢
    have low : c.q ≤ 1 := by
      apply Classical.byContradiction
      intro large
      have le := Nat.mul_le_mul_left k (show 2 ≤ c.q by omega)
      omega
    by_cases hq : c.q = 0
    · simp [hq]; omega
    · have one : c.q = 1 := by omega
      simp [one] at cheap ⊢
      omega
  · have one : c.p = 1 := by omega
    simp [one] at cheap ⊢
    have low : c.q ≤ 1 := by
      apply Classical.byContradiction
      intro large
      have le := Nat.mul_le_mul_left (k-2) (show 2 ≤ c.q by omega)
      omega
    by_cases hq : c.q = 0
    · simp [hq] at cheap ⊢
      omega
    · have eq : c.q = 1 := by omega
      simp [eq] at cheap
      obtain ⟨⟨j,hj⟩,_⟩ := small_even (c.balance i) (by omega)
      omega

theorem preserve (hk : 9 ≤ k) (c : Cut k I) (i : I)
    (cheap : c.size ≤ 2*k-3) (hit : 2 ≤ c.hits i) :
    2 ≤ c.oldHits i ∧ c.old ≤ c.size ∧ 2 ≤ c.old := by
  have gain := c.gain i
  have subset := c.subset i
  rcases classify hk c i cheap with ⟨hp,hq,hs⟩ | ⟨one,le,lt⟩
  · omega
  · obtain ⟨_,⟨j,hj⟩⟩ := small_even (c.balance i) lt
    omega

/-- A cover of indexed matchings by rows of intersection counts. -/
def Covers (hits : Cut k I → I → Nat) (cs : List (Cut k I)) : Prop :=
  ∀ i, ∃ c ∈ cs, 2 ≤ hits c i

def Cost (size : Cut k I → Nat) (cs : List (Cut k I)) : Nat :=
  (cs.map fun c => size c - 1).sum

private theorem individual {cs : List (Cut k I)} {c : Cut k I} (m : c ∈ cs) :
    c.size ≤ Cost Cut.size cs + 1 := by
  induction cs with
  | nil => simp at m
  | cons a cs ih =>
    have eq : Cost Cut.size (a::cs) = a.size - 1 + Cost Cut.size cs := by
      simp [Cost]
    rcases List.mem_cons.mp m with h | h
    · subst a; omega
    · have := ih h
      omega

private theorem total {cs : List (Cut k I)}
    (bound : ∀ c ∈ cs, c.old ≤ c.size) :
    Cost Cut.old cs ≤ Cost Cut.size cs := by
  induction cs with
  | nil => exact Nat.le_refl _
  | cons a cs ih =>
    have le := bound a (by simp)
    have rest := ih (fun c m => bound c (List.mem_cons_of_mem a m))
    simp only [Cost, List.map_cons, List.sum_cons] at *
    omega

/-- For nonempty I indexing all old matchings with a chosen lift each,
a cheaper cover rounds to a cheaper-than-T old cover. Empty rounded
boundaries are allowed as inert rows of zero cost. -/
theorem round_cover [Nonempty I] (hk : 9 ≤ k) (cap : T ≤ 2*k-3)
    (cs : List (Cut k I)) (cover : Covers Cut.hits cs)
    (cheap : Cost Cut.size cs < T) :
    Covers Cut.oldHits cs ∧ Cost Cut.old cs ≤ Cost Cut.size cs := by
  have low (c : Cut k I) (m : c ∈ cs) : c.size ≤ 2*k-3 := by
    have := individual m
    omega
  constructor
  · intro i
    obtain ⟨c,m,hit⟩ := cover i
    exact ⟨c,m,(preserve hk c i (low c m) hit).1⟩
  · apply total
    intro c m
    obtain ⟨i⟩ := ‹Nonempty I›
    rcases classify hk c i (low c m) with ⟨_,_,eq⟩ | ⟨_,le,_⟩ <;> omega

/-- A lower bound on the projected cost transfers to the expanded cost.
The hypothesis permits repeated cuts, overlaps and inert rows. -/
theorem lower_bound [Nonempty I] (hk : 9 ≤ k) (cap : T ≤ 2*k-3)
    (cs : List (Cut k I)) (cover : Covers Cut.hits cs)
    (oldBound : Covers Cut.oldHits cs → T ≤ Cost Cut.old cs) :
    T ≤ Cost Cut.size cs := by
  by_cases h : Cost Cut.size cs < T
  · obtain ⟨projected,le⟩ := round_cover hk cap cs cover h
    exact Nat.le_trans (oldBound projected) le
  · omega

#print axioms round_cover
#print axioms lower_bound
#print axioms preserve
#print axioms small_even
#print axioms classify
end SharpRatio.Rounding
