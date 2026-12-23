import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Groups

namespace SharpRatio.Network
open Finset
variable {V E C : Type} {G : Network V E C} {f e : E}

/-- Entries with both ends in R. When U is empty the merged region is empty. -/
def FirstEntry (G : Network V E C) (f : E) : Prop :=
  (¬ G.Merged (G.src f) ∧ G.Merged (G.dst f)) ∨
    ∃ e, G.Maximal e ∧ ¬ G.Contact e ∧ ¬ G.Group e (G.src f) ∧ G.Group e (G.dst f)

theorem mergedKept (out : ¬ G.Merged (G.src f)) (into : G.Merged (G.dst f))
    (keep : G.keep f) : G.Maximal f ∧ G.Contact f := by
  have live : G.Live (G.src f) := Classical.byContradiction fun no => out (.inl no)
  rcases into with no | ⟨e,mx,touched,h⟩
  · exact False.elim (no (.step live keep))
  · have ne : ¬ G.Group e (G.src f) := fun g => out (.inr ⟨e,mx,touched,g⟩)
    have eq := enter h keep live ne
    subst f
    exact ⟨mx,touched⟩

theorem untouchedKept (nt : ¬ G.Contact e) (out : ¬ G.Group e (G.src f))
    (into : G.Group e (G.dst f)) (keep : G.keep f) : f = e := by
  have live : G.Live (G.src f) := Classical.byContradiction fun no => nt ⟨f,no,into⟩
  exact enter into keep live out

theorem firstKept (ent : G.FirstEntry f) (keep : G.keep f) : G.Maximal f := by
  rcases ent with ⟨out,into⟩ | ⟨e,mx,nt,out,into⟩
  · exact (mergedKept out into keep).1
  · exact (untouchedKept nt out into keep).symm ▸ mx

theorem allLiveEntry (live : ∀ v, G.Live v) :
    G.FirstEntry f ↔ ∃ e, G.Maximal e ∧ ¬ G.Group e (G.src f) ∧ G.Group e (G.dst f) := by
  have no (e : E) : ¬ G.Contact e := fun ⟨j,un,_⟩ => un (live (G.src j))
  constructor
  · rintro (⟨_,un | ⟨e,_,c,_⟩⟩ | ⟨e,mx,_,out,h⟩)
    · exact False.elim (un (live _))
    · exact False.elim (no e c)
    · exact ⟨e,mx,out,h⟩
  · rintro ⟨e,mx,out,h⟩
    exact .inr ⟨e,mx,no e,out,h⟩

open scoped Classical in
theorem firstCount (G : Network V E C) [Fintype E] :
    (univ.filter G.FirstEntry).card ≤
      (univ.filter G.Maximal).card + (univ.filter (fun f => ¬ G.keep f)).card := by
  apply le_trans _ (card_union_le _ _)
  apply card_le_card
  intro f hf
  by_cases keep : G.keep f
  · exact mem_union.mpr (.inl (mem_filter.mpr ⟨mem_univ _,firstKept (mem_filter.mp hf).2 keep⟩))
  · exact mem_union.mpr (.inr (mem_filter.mpr ⟨mem_univ _,keep⟩))

#print axioms firstKept
#print axioms allLiveEntry
#print axioms firstCount
open scoped Classical

noncomputable def entries (G : Network V E C) [Fintype E] (A : V → Prop) : Finset E :=
  univ.filter fun i => ¬ A (G.src i) ∧ A (G.dst i)

theorem entries_iff [Fintype E] {A : V → Prop} :
    f ∈ G.entries A ↔ ¬ A (G.src f) ∧ A (G.dst f) := by
  simp [entries]

noncomputable def untouched (G : Network V E C) [Fintype E] : Finset E :=
  univ.filter fun e => G.Maximal e ∧ ¬ G.Contact e

/-- The incoming sums are over genuine internal arcs. No arc is counted
twice, even for parallel edges distinguished only by their identities. -/
theorem firstSumEq (G : Network V E C) [Fintype E] :
    (G.entries G.Merged).card + (∑ e ∈ G.untouched, (G.entries (G.Group e)).card) =
      (univ.filter G.FirstEntry).card := by
  let a := fun e => G.entries (G.Group e)
  have mx (i) (m : i ∈ G.untouched) : G.Maximal i ∧ ¬ G.Contact i :=
    (mem_filter.mp m).2
  have pair : (G.untouched : Set E).PairwiseDisjoint a := by
    intro i hi j hj ne
    apply Finset.disjoint_left.mpr
    intro f fi fj
    exact ne (separate (mx i hi).1 (mx j hj).1 (entries_iff.mp fi).2 (entries_iff.mp fj).2)
  have dis : Disjoint (G.entries G.Merged) (G.untouched.biUnion a) := by
    apply Finset.disjoint_left.mpr
    intro f hf h
    obtain ⟨i,hi,fi⟩ := mem_biUnion.mp h
    exact outsideMerged (mx i hi).1 (mx i hi).2 (entries_iff.mp fi).2 (entries_iff.mp hf).2
  have eq : G.entries G.Merged ∪ G.untouched.biUnion a = univ.filter G.FirstEntry := by
    ext f
    simp only [a, untouched, mem_union, entries_iff, mem_biUnion, mem_filter, mem_univ,
      true_and, FirstEntry, and_assoc]
  exact (congrArg ((G.entries G.Merged).card + ·) (card_biUnion pair).symm).trans
    ((card_union_of_disjoint dis).symm.trans (congrArg Finset.card eq))

theorem firstSum (G : Network V E C) [Fintype E] :
    (G.entries G.Merged).card + (∑ e ∈ G.untouched, (G.entries (G.Group e)).card) ≤
      (univ.filter G.Maximal).card + (univ.filter (fun f => ¬ G.keep f)).card :=
  G.firstSumEq.le.trans G.firstCount

#print axioms firstSum
end SharpRatio.Network
