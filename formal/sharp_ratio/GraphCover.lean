import TwoPartitions
import Balance
import CutLift

namespace SharpRatio
open Finset Hall Merging
open scoped Classical
variable {E V C : Type} [Fintype E] [Fintype V] [DecidableEq V] [DecidableEq E] [DecidableEq C]

/-- A disjoint two-hit cover by actual shores of the original bipartite graph. -/
theorem lowDeficitCover (u v : E → V) (c : E → C)
    {k s : ℕ} (hk : 3 ≤ k) (low : 2*s ≤ k-2)
    (hd : Budgets.deficit univ c = k+s)
    (left : ∀ a, (univ.filter (fun i => u i = a)).card = k)
    (right : ∀ a, (univ.filter (fun i => v i = a)).card = k)
    (avoid : Avoid u v c) :
    ∃ L, separate (CutLift.original u v) L ∧ cost (CutLift.original u v) L ≤ k+3*s ∧
      (∀ A ∈ L, (CutLift.original u v A).Nonempty) ∧
      ∀ F, Matching u v (fun _ => True) F → F.card = Fintype.card V →
        ∃ A ∈ L, 2 ≤ (F ∩ CutLift.original u v A).card := by
  classical
  obtain ⟨M,hm,sz⟩ := singletonAlmost u v c hk low hd left right avoid
  obtain ⟨x,free,blocked,walk⟩ := contraction hm sz avoid
  let G := contract u v c M x
  have bal := contractBalance hm sz free left right
  have out : ¬ G.InR none := fun ⟨P,p,w⟩ => blocked P p w
  let R := univ.filter G.InR
  have root : some x ∈ R := mem_filter.mpr ⟨mem_univ _,G.start⟩
  have eq := bal.2 R root (fun h => out (mem_filter.mp h).2)
  have flow : (incoming G univ R).card + k ≤ G.exits.card := by
    simpa [incoming,Network.exits,R,G,and_comm] using eq.ge
  let I := {F : Finset E // Matching u v (fun _=>True) F ∧ F.card = Fintype.card V}
  obtain ⟨D,dis,small,ne,hits⟩ := G.twoPartitions none out (fun i : I => i.val)
    (fun i => walk _ i.property.1 i.property.2) hd bal.1 flow
  obtain ⟨L,ds,le,pos,h⟩ := CutLift.family u v c M x D dis ne hits
  exact ⟨L,ds,le.trans small,pos,fun F hf sz => h (⟨F,hf,sz⟩ : I)⟩

#print axioms lowDeficitCover
end SharpRatio
