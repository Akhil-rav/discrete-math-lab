import Charging
import Budgets
import Mathlib.Data.Fintype.Basic

namespace SharpRatio.Network
open Finset
open scoped Classical
variable {V E C : Type} (G : Network V E C) [Fintype E]

noncomputable def exits : Finset E :=
  univ.filter fun i => G.InR (G.src i) ∧ ¬ G.InR (G.dst i)

def exitTail (e : G.exits) : G.Node :=
  ⟨G.src e.val,(mem_filter.mp e.property).2.1⟩

theorem exitOnto (K : G.Arc → Prop) (v : G.Node) (c : C)
    (h : (G.restrictR K).exitAt v c) : ∃ e, G.exitTail e = v := by
  obtain ⟨i,hi,out,_⟩ := h
  exact ⟨⟨i,mem_filter.mpr ⟨mem_univ _,hi.symm ▸ v.property,out⟩⟩,Subtype.ext hi⟩

theorem restrictedBudget [DecidableEq C] (K : G.Arc → Prop) (S : (G.restrictR K).Setup) :
    G.exits.card + (univ.filter (fun a : G.Arc => ¬ K a)).card ≤
      Budgets.deficit univ G.color := by
  classical
  let inner := (univ : Finset G.Arc).image Subtype.val
  let keep := (univ.filter K).image Subtype.val
  have dis : Disjoint inner G.exits := by
    apply disjoint_left.mpr
    intro i hi ho
    obtain ⟨a,_,rfl⟩ := mem_image.mp hi
    exact (mem_filter.mp ho).2.2 a.property.2
  have sub : keep ⊆ inner := image_mono _ (filter_subset _ _)
  have reps : inner.image G.color ⊆ keep.image G.color := by
    intro c hc
    obtain ⟨i,hi,rfl⟩ := mem_image.mp hc
    obtain ⟨a,_,rfl⟩ := mem_image.mp hi
    obtain ⟨b,hb,eq⟩ := S.reps a
    exact mem_image.mpr ⟨b.val,mem_image_of_mem _ (mem_filter.mpr ⟨mem_univ _,hb⟩),eq⟩
  have blocked : G.exits.image G.color ⊆ inner.image G.color := by
    intro c hc
    obtain ⟨i,hi,rfl⟩ := mem_image.mp hc
    let t := G.exitTail ⟨i,hi⟩
    obtain ⟨A,p,w⟩ := S.rainbow t
    obtain ⟨a,_,eq⟩ := S.blocked t (G.color i) ⟨i,rfl,(mem_filter.mp hi).2.2,rfl⟩ A p w
    exact mem_image.mpr ⟨a.val,mem_image_of_mem _ (mem_univ _),eq⟩
  have h := Budgets.exit_budget univ G.color inner G.exits keep
    (subset_univ _) (subset_univ _) dis sub reps blocked
  rw [card_sdiff_of_subset sub] at h
  unfold inner keep at h
  rw [card_image_of_injective _ Subtype.val_injective,
    card_image_of_injective _ Subtype.val_injective] at h
  have := card_filter_add_card_filter_not (s := univ) K
  omega

#print axioms exitOnto
#print axioms restrictedBudget
end SharpRatio.Network
