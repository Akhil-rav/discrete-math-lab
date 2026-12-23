import Restricted
import Cost

namespace SharpRatio.Network
open Finset Merging
open scoped Classical
variable {V E C I : Type} [Fintype V] [Fintype E] [DecidableEq V] [DecidableEq E]
variable (G : Network V E C) (K : G.Arc → Prop)

noncomputable def shore (A : Finset G.Node) : Finset V := A.image Subtype.val

omit [Fintype V] [Fintype E] [DecidableEq E] in
theorem memShore (A : Finset G.Node) (v : G.Node) : v.val ∈ G.shore A ↔ v ∈ A := by
  simp [shore,v.property]

omit [Fintype V] [Fintype E] [DecidableEq E] in
theorem shoreInj : Function.Injective G.shore := by
  intro A B eq
  ext v
  rw [← G.memShore A v,eq,G.memShore]

omit [Fintype V] [Fintype E] [DecidableEq E] in
theorem shorePart {S : Finset G.Node} {L : Finset (Finset G.Node)} (part : partition S L) :
    partition (G.shore S) (L.image G.shore) := by
  constructor
  · intro v
    constructor
    · rintro h
      obtain ⟨a,ha,rfl⟩ := mem_image.mp h
      obtain ⟨B,hB,h⟩ := (part.1 _).mp ha
      exact ⟨_,mem_image_of_mem _ hB,(G.memShore _ _).mpr h⟩
    · rintro ⟨_,hB,h⟩
      obtain ⟨B,hBL,rfl⟩ := mem_image.mp hB
      obtain ⟨a,ha,rfl⟩ := mem_image.mp h
      exact (G.memShore _ _).mpr ((part.1 _).mpr ⟨B,hBL,ha⟩)
  constructor
  · intro _ h
    obtain ⟨B,hB,rfl⟩ := mem_image.mp h
    exact (part.2.1 B hB).image _
  intro _ h _ h' ne x hx hx'
  obtain ⟨B,hB,rfl⟩ := mem_image.mp h
  obtain ⟨D,hD,rfl⟩ := mem_image.mp h'
  obtain ⟨a,ha,rfl⟩ := mem_image.mp hx
  exact part.2.2 B hB D hD (fun eq => ne (congrArg _ eq)) a ha ((G.memShore _ _).mp hx')

theorem shoreEntries (A : Finset G.Node) :
    (incoming G (inner G univ (univ.filter G.InR)) (G.shore A)).card =
      ((G.restrictR K).entries (· ∈ A)).card := by
  rw [← card_image_of_injective _ (Subtype.val_injective (p := fun i => G.InR (G.src i) ∧ G.InR (G.dst i)))]
  congr 1
  ext e
  simp only [incoming,inner,mem_filter,mem_univ,true_and,mem_image,entries_iff]
  constructor
  · rintro ⟨⟨hs,hd⟩,a,b⟩
    let i : G.Arc := ⟨e,hs,hd⟩
    exact ⟨i,⟨fun h => b ((G.memShore _ _).mpr h),(G.memShore _ _).mp a⟩,rfl⟩
  · rintro ⟨i,⟨s,d⟩,rfl⟩
    exact ⟨i.property,(G.memShore _ _).mpr d,fun h => s ((G.memShore _ _).mp h)⟩

theorem restrictedCost (S : Finset G.Node) (L : Finset (Finset G.Node)) (part : partition S L)
    (left : (G.restrictR K).root ∉ S) {y : V} (out : ¬G.InR y)
    (bal : ∀ v ∈ S, (univ.filter (fun e => G.src e = v.val)).card =
      (univ.filter (fun e => G.dst e = v.val)).card)
    (matching : I → Finset E) (walk : ∀ i, G.Reach (· ∈ matching i) G.root y)
    (hit : ∀ t c, (G.restrictR K).exitAt t c → t ∈ S)
    {q k : ℕ} (budget : (incoming G univ (univ.filter G.InR)).card + k ≤ q) :
    ∃ D, partition (G.shore S) D ∧ Merging.separate (boundary univ G.src G.dst) D ∧
      cost (boundary univ G.src G.dst) D + L.card + 2*k ≤
      2*(q + ∑ A ∈ L, ((G.restrictR K).entries (· ∈ A)).card) ∧
      (∀ A ∈ D, (boundary univ G.src G.dst A).Nonempty) ∧
      ∀ i, ∃ A ∈ D, 2 ≤ ((matching i) ∩ boundary univ G.src G.dst A).card := by
  have h := coverCost G univ G.root y (G.shore S) (L.image G.shore) (G.shorePart part)
    (fun h => left ((G.memShore _ (G.restrictR K).root).mp h))
    (fun h => by obtain ⟨a,_,rfl⟩ := mem_image.mp h; exact out a.property)
    (fun v h => by obtain ⟨a,_,rfl⟩ := mem_image.mp h; obtain ⟨_,_,w⟩ := a.property;
                   exact G.mono w (fun _ _ => mem_univ _))
    (fun v h => by obtain ⟨a,ha,rfl⟩ := mem_image.mp h; exact bal a ha)
    matching (fun _ => subset_univ _) (fun i => by
      obtain ⟨v,p,r,c,ex⟩ := G.visitExit K (walk i) out
      exact ⟨_,(G.memShore _ _).mpr (hit v c ex),p,r⟩)
    (univ.filter G.InR) (fun v h => by obtain ⟨a,_,rfl⟩ := mem_image.mp h;
                                        exact mem_filter.mpr ⟨mem_univ _,a.property⟩) budget
  rw [card_image_of_injective _ G.shoreInj, sum_image (fun _ _ _ _ eq => G.shoreInj eq)] at h
  simpa only [G.shoreEntries K] using h

#print axioms restrictedCost
end SharpRatio.Network
