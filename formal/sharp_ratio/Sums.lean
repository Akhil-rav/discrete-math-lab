import Mathlib.Algebra.Order.BigOperators.Group.Finset
import First
import Second
namespace SharpRatio.Network
open Finset
open scoped Classical
variable {V E C : Type}
noncomputable def survivors (G : Network V E C) [Fintype E] : Finset E :=
  univ.filter fun e => G.Survive e

/-- The incoming sums are over genuine internal arcs. No arc is counted
twice, even for parallel edges distinguished only by their identities. -/
theorem secondSumEq (G : Network V E C) [Fintype E] :
    (G.entries G.Wide).card + (∑ e ∈ G.survivors, (G.entries (G.Group e)).card) =
      (univ.filter G.SecondEntry).card := by
  let a := fun e => G.entries (G.Group e)
  have mx (i) (m : i ∈ G.survivors) : G.Survive i :=
    (mem_filter.mp m).2
  have pair : (G.survivors : Set E).PairwiseDisjoint a := by
    intro i hi j hj ne
    apply Finset.disjoint_left.mpr
    intro f fi fj
    exact ne (separate (mx i hi).1 (mx j hj).1 (entries_iff.mp fi).2 (entries_iff.mp fj).2)
  have dis : Disjoint (G.entries G.Wide) (G.survivors.biUnion a) := by
    apply Finset.disjoint_left.mpr
    intro f hf h
    obtain ⟨i,hi,fi⟩ := mem_biUnion.mp h
    exact survivorOutside (mx i hi) (entries_iff.mp fi).2 (entries_iff.mp hf).2
  have eq : G.entries G.Wide ∪ G.survivors.biUnion a = univ.filter G.SecondEntry := by
    ext f
    simp only [a, survivors, mem_union, entries_iff, mem_biUnion, mem_filter, mem_univ,
      true_and, SecondEntry]
  exact (congrArg ((G.entries G.Wide).card + ·) (card_biUnion pair).symm).trans
    ((card_union_of_disjoint dis).symm.trans (congrArg Finset.card eq))

theorem secondSum (G : Network V E C) [Fintype E] (S : G.Setup) :
    (G.entries G.Wide).card + (∑ e ∈ G.survivors, (G.entries (G.Group e)).card) ≤
      G.survivors.card + (univ.filter G.Several).card + 2 * (univ.filter (fun f => ¬ G.keep f)).card :=
  G.secondSumEq.le.trans (G.secondCount S)

#print axioms secondSum
variable {X : Type} [Fintype X]

theorem exitCount (G : Network V E C) [Fintype E] (tail : X → V)
    (onto : ∀ t c, G.exitAt t c → ∃ x, tail x = t) :
    (univ.filter G.Maximal).card + (univ.filter G.Several).card ≤ Fintype.card X := by
  let mx := univ.filter G.Maximal
  let A := fun e => univ.filter (fun x => G.Group e (tail x))
  have dis : (↑mx : Set E).PairwiseDisjoint A := by
    intro i hi j hj ne
    apply disjoint_left.mpr
    intro x h g
    exact ne (separate (mem_filter.mp hi).2 (mem_filter.mp hj).2
      (mem_filter.mp h).2 (mem_filter.mp g).2)
  have sub : univ.filter G.Several ⊆ mx :=
    fun _ h => mem_filter.mpr ⟨mem_univ _, (mem_filter.mp h).2.1⟩
  have inc : ∀ e ∈ mx, 1 + (if G.Several e then 1 else 0) ≤ (A e).card := by
    intro e he
    have m : G.Maximal e := (mem_filter.mp he).2
    obtain ⟨_,t,h,r⟩ := m.1
    obtain ⟨i,hi⟩ := onto _ _ h
    have g : G.Group e t := ⟨t,_,h,r,.nil⟩
    have a : i ∈ A e := mem_filter.mpr ⟨mem_univ _,hi.symm ▸ g⟩
    split
    · rename_i many
      apply one_lt_card.mpr
      apply Classical.byContradiction
      intro no
      apply many.2
      intro v w c d gv ev gw ew
      obtain ⟨j,hj⟩ := onto _ _ ev
      obtain ⟨l,hl⟩ := onto _ _ ew
      have eq : j = l := Classical.byContradiction fun n => no
        ⟨j,mem_filter.mpr ⟨mem_univ _,hj.symm ▸ gv⟩,l,mem_filter.mpr ⟨mem_univ _,hl.symm ▸ gw⟩,n⟩
      exact hj.symm.trans ((congrArg tail eq).trans hl)
    · exact card_pos.mpr ⟨i,a⟩
  have lhs := sum_le_sum inc
  have eq : mx.filter G.Several = univ.filter G.Several := by
    ext e
    simp only [mem_filter,mem_univ,true_and]
    exact ⟨fun h => h.2, fun h => ⟨sub (mem_filter.mpr ⟨mem_univ _,h⟩),h⟩⟩
  rw [sum_add_distrib, ← sum_filter, eq, ← card_biUnion dis] at lhs
  simpa [mx] using lhs.trans (card_le_univ _)

#print axioms exitCount
end SharpRatio.Network
