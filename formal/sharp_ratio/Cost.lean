import PathCover
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset

namespace SharpRatio.Merging
open Finset
variable {V E C I : Type} [DecidableEq V] [DecidableEq E]
    (G : Network V E C) (edges : Finset E)

def inner (R : Finset V) := edges.filter fun e => G.src e ∈ R ∧ G.dst e ∈ R

/-- External entries to different parts cannot be the same arc,
since its head belongs to just one part. -/
theorem entrySum (R S : Finset V) (L : Finset (Finset V))
    (part : partition S L) (sub : S ⊆ R) :
    (∑ A ∈ L, (incoming G edges A).card) ≤ (incoming G edges R).card +
      ∑ A ∈ L, (incoming G (inner G edges R) A).card := by
  let ext := fun A : Finset V => (incoming G edges R).filter fun i => G.dst i ∈ A
  have dis : (↑L : Set (Finset V)).PairwiseDisjoint ext := by
    intro A ha B hb ne
    exact disjoint_left.mpr fun i hi hj =>
      part.2.2 A ha B hb ne _ (mem_filter.mp hi).2 (mem_filter.mp hj).2
  have total : (∑ A ∈ L, (ext A).card) ≤ (incoming G edges R).card := by
    rw [← card_biUnion dis]
    apply card_le_card
    intro i hi
    obtain ⟨_,_,h⟩ := mem_biUnion.mp hi
    exact (mem_filter.mp h).1
  refine le_trans ?_ (Nat.add_le_add_right total _)
  rw [← sum_add_distrib]
  apply sum_le_sum
  intro A ha
  refine le_trans (card_le_card ?_) (card_union_le (ext A) (incoming G (inner G edges R) A))
  intro i hi
  obtain ⟨he,hd,hs⟩ := mem_filter.mp hi
  have dst := sub ((part.1 _).mpr ⟨A,ha,hd⟩)
  by_cases h : G.src i ∈ R
  · exact mem_union_right _ (mem_filter.mpr ⟨mem_filter.mpr ⟨he,h,dst⟩,hd,hs⟩)
  exact mem_union_left _ (mem_filter.mpr ⟨mem_filter.mpr ⟨he,dst,h⟩,hd⟩)

/-- The discount uses the original partition size, even if some
parts subsequently merge to make the boundaries disjoint. -/
theorem coverCost (x y : V) (S : Finset V) (L : Finset (Finset V))
    (part : partition S L) (left : x ∉ S) (right : y ∉ S)
    (reachable : ∀ v ∈ S, G.Reach (· ∈ edges) x v)
    (bal : ∀ v ∈ S, (edges.filter (fun e => G.src e = v)).card =
      (edges.filter (fun e => G.dst e = v)).card)
    (matching : I → Finset E) (valid : ∀ i, matching i ⊆ edges)
    (visit : ∀ i, ∃ w ∈ S, G.Reach (· ∈ matching i) x w ∧
      G.Reach (· ∈ matching i) w y)
    (R : Finset V) (sub : S ⊆ R) {q k : ℕ}
    (budget : (incoming G edges R).card + k ≤ q) :
    ∃ D, partition S D ∧ separate (boundary edges G.src G.dst) D ∧
      cost (boundary edges G.src G.dst) D + L.card + 2*k ≤
        2*(q + ∑ A ∈ L, (incoming G (inner G edges R) A).card) ∧
      (∀ A ∈ D, (boundary edges G.src G.dst A).Nonempty) ∧
      ∀ i, ∃ A ∈ D, 2 ≤ ((matching i) ∩ boundary edges G.src G.dst A).card := by
  obtain ⟨D,hp,dis,c,ne,hits⟩ :=
    lemma3 G edges x y S L part left right reachable bal matching valid visit
  refine ⟨D,hp,dis,?_,ne,hits⟩
  have eq : (∑ A ∈ L, (2*(incoming G edges A).card-1)) + L.card =
      2 * ∑ A ∈ L, (incoming G edges A).card := by
    rw [show L.card = ∑ _A ∈ L, (1 : ℕ) by simp, ← sum_add_distrib, mul_sum]
    apply sum_congr rfl
    intro A ha
    obtain ⟨v,hv⟩ := part.2.1 A ha
    have hs := (part.1 v).mpr ⟨A,ha,hv⟩
    obtain ⟨e,he,s,d⟩ := crossing G edges (reachable v hs) (· ∈ A)
      (fun h => left ((part.1 x).mpr ⟨A,ha,h⟩)) hv
    have pos : 0 < (incoming G edges A).card :=
      card_pos.mpr ⟨e,mem_filter.mpr ⟨he,d,s⟩⟩
    omega
  have total := entrySum G edges R S L part sub
  omega

#print axioms entrySum
#print axioms coverCost
end SharpRatio.Merging
