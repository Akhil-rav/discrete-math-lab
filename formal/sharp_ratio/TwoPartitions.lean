import Parts
import ApplyCost
import Assembly
import ExitBudget

namespace SharpRatio.Network
open Finset Merging
open scoped Classical
variable {V E C I : Type} [Fintype V] [Fintype E] [DecidableEq V] [DecidableEq E] [DecidableEq C]

theorem twoPartitions (G : Network V E C) (y : V) (out : ¬ G.InR y)
    (matching : I → Finset E) (walk : ∀ i, G.Reach (· ∈ matching i) G.root y)
    {k s : ℕ} (hd : Budgets.deficit univ G.color = k+s)
    (bal : ∀ z, z ≠ G.root → z ≠ y → (univ.filter (fun e => G.src e = z)).card =
      (univ.filter (fun e => G.dst e = z)).card)
    (flux : (incoming G univ (univ.filter G.InR)).card + k ≤ G.exits.card) :
    ∃ D, Merging.separate (boundary univ G.src G.dst) D ∧
      cost (boundary univ G.src G.dst) D ≤ k+3*s ∧
      (∀ A ∈ D, (boundary univ G.src G.dst A).Nonempty) ∧
      ∀ i, ∃ A ∈ D, 2 ≤ (matching i ∩ boundary univ G.src G.dst A).card := by
  classical
  obtain ⟨K,p,rep,_⟩ := G.chooseRepresentatives
  let H := G.restrictR K
  have setup : H.Setup := G.restrictedSetup K p rep
  have budget := G.restrictedBudget K setup
  rw [hd] at budget
  have bgt : Fintype.card G.exits + (univ.filter (fun e => ¬ H.keep e)).card ≤ k+s := by
    simpa [H,restrictR] using budget
  by_contra no
  let d := k+3*s+1
  have estimate (S : Finset G.Node) (L : Finset (Finset G.Node)) (part : partition S L)
      (root : H.root ∉ S) (hit : ∀ t c, H.exitAt t c → t ∈ S) :
      d + L.card + 2*k ≤ 2*(G.exits.card + ∑ A ∈ L, (H.entries (· ∈ A)).card) := by
    have balance (t : G.Node) (ht : t ∈ S) := bal t.val
      (fun h => root ((Subtype.ext h : t = H.root) ▸ ht))
      (fun h => out (h ▸ t.property))
    obtain ⟨D,_,ds,h,ne,hits⟩ := G.restrictedCost K S L part root out balance matching walk hit flux
    have large : ¬ cost (boundary univ G.src G.dst) D ≤ k+3*s :=
      fun small => no ⟨D,ds,small,ne,hits⟩
    change _ ≤ 2*(G.exits.card + ∑ A ∈ L, (H.entries (· ∈ A)).card) at h
    dsimp [d]
    omega
  have groupRoot (e) : ¬ H.Group e H.root := fun h => (groupReq h).2 .nil
  have notMerged : ¬ H.Merged H.root := by
    rintro (h|⟨e,_,_,g⟩)
    · exact h .nil
    · exact groupRoot e g
  have notWide : ¬ H.Wide H.root := by
    rintro (h|⟨e,_,_,g,_⟩)
    · exact h .nil
    · exact groupRoot e g
  by_cases live : ∀ t, H.Live t
  · obtain ⟨L,part,n,sum⟩ := H.liveParts
    have bound := estimate _ L part (by
      intro h; obtain ⟨e,_,he⟩ := (mem_filter.mp h).2; exact groupRoot e he) (by
      intro t c ex
      obtain ⟨e,m,g⟩ := exitGroup setup ex (live t)
      exact mem_filter.mpr ⟨mem_univ _,e,mem_filter.mpr ⟨mem_univ _,m⟩,g⟩)
    rw [n,sum] at bound
    have ec := H.exitCount G.exitTail (G.exitOnto K)
    have le := SharpRatio.liveBound (X := G.exits) H live bgt (by omega) (by simpa [maximalList] using bound)
    dsimp [d] at le
    omega
  push Not at live
  obtain ⟨L,part,n,sum⟩ := H.firstParts live
  obtain ⟨L',part',n',sum'⟩ := H.secondParts live
  have first := estimate _ L part (by
    intro h; rcases (mem_filter.mp h).2 with m|⟨e,_,g⟩
    · exact notMerged m
    · exact groupRoot _ g) (by
    intro t c ex
    rcases (exitBoth setup ex).1 with m|⟨e,m,n,g⟩
    · exact mem_filter.mpr ⟨mem_univ _,.inl m⟩
    · exact mem_filter.mpr ⟨mem_univ _,.inr ⟨e,mem_filter.mpr ⟨mem_univ _,m,n⟩,g⟩⟩)
  have second := estimate _ L' part' (by
    intro h; rcases (mem_filter.mp h).2 with w|⟨e,_,g⟩
    · exact notWide w
    · exact groupRoot _ g) (by
    intro t c ex
    rcases (exitBoth setup ex).2 with w|⟨e,m,n,g,f⟩
    · exact mem_filter.mpr ⟨mem_univ _,.inl w⟩
    · exact mem_filter.mpr ⟨mem_univ _,.inr ⟨e,mem_filter.mpr ⟨mem_univ _,m,n,f⟩,g⟩⟩)
  rw [n,sum] at first
  rw [n',sum'] at second
  have le := SharpRatio.directedBound H setup G.exitTail (G.exitOnto K) bgt
    (δ := d) (by simpa [Nat.add_assoc] using first) (by simpa [Nat.add_assoc] using second)
  dsimp [d] at le
  omega

#print axioms twoPartitions
end SharpRatio.Network
