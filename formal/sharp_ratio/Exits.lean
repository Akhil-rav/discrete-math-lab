import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Basic
import Groups

namespace SharpRatio.Network
open Finset
variable {V E C : Type} {G : Network V E C}

theorem retainedExit (S : G.Setup) {v : V} {c : C}
    (ex : G.exitAt v c) (live : G.Live v) :
    ∃ e, G.Generator e ∧ G.Requires e v := by
  obtain ⟨e,he,col⟩ := S.blocked v c ex G.keep S.distinct live
  have req : G.Requires e v := by
    refine ⟨live, ?_⟩
    intro bypass
    obtain ⟨a,ha,eq⟩ := S.blocked v c ex (fun i => G.keep i ∧ i ≠ e)
      (fun i j hi hj => S.distinct i j hi.1 hj.1) bypass
    exact ha.2 (S.distinct a e ha.1 he (eq.trans col.symm))
  exact ⟨e,⟨he,v,col.symm ▸ ex,req⟩,req⟩

variable [Fintype V] [Fintype E]

theorem exitGroup (S : G.Setup) {v : V} {c : C}
    (ex : G.exitAt v c) (live : G.Live v) :
    ∃ e, G.Maximal e ∧ G.Group e v := by
  classical
  obtain ⟨i,hi,require⟩ := retainedExit S ex live
  let candidates := univ.filter (fun e => G.Generator e ∧ G.Requires e v)
  let dom := fun e => univ.filter (G.Requires e)
  have mem (e : E) : e ∈ candidates ↔ G.Generator e ∧ G.Requires e v := by
    simp [candidates]
  obtain ⟨e,he,largest⟩ := exists_max_image candidates (fun a => (dom a).card)
    ⟨i,(mem i).mpr ⟨hi,require⟩⟩
  obtain ⟨gen,r⟩ := (mem e).mp he
  refine ⟨e,⟨gen,?_⟩,v,c,ex,r,.nil⟩
  intro a ha inc z hz
  have le := largest a ((mem a).mpr ⟨ha,inc v r⟩)
  have sub : dom e ⊆ dom a := by
    intro u hu
    exact mem_filter.mpr ⟨mem_univ _,inc _ (mem_filter.mp hu).2⟩
  have eq := eq_of_subset_of_card_le sub le
  have h : z ∈ dom e := eq.symm ▸ (show z ∈ dom a from mem_filter.mpr ⟨mem_univ _,hz⟩)
  exact (mem_filter.mp h).2

/-- Exit tails are covered by either of the two systems of shores.
This does not assume that the unreachable set is nonempty. -/
theorem exitBoth (S : G.Setup) {v : V} {c : C} (ex : G.exitAt v c) :
    (G.Merged v ∨ ∃ e, G.Maximal e ∧ ¬ G.Contact e ∧ G.Group e v) ∧
    (G.Wide v ∨ ∃ e, G.Maximal e ∧ ¬ G.Contact e ∧ G.Group e v ∧
      ∀ w, G.Group e w → G.Free G.Merged w) := by
  by_cases m : G.Merged v
  · exact ⟨Or.inl m, Or.inl (G.regions.inside _ m)⟩
  have lv : G.Live v := Classical.byContradiction fun h => m (Or.inl h)
  obtain ⟨e,mx,g⟩ := exitGroup S ex lv
  have nt : ¬ G.Contact e := fun h => m (Or.inr ⟨e,mx,h,g⟩)
  refine ⟨Or.inr ⟨e,mx,nt,g⟩,?_⟩
  by_cases w : G.Wide v
  · exact Or.inl w
  exact Or.inr ⟨e,mx,nt,g,fun u hu => Classical.byContradiction fun n =>
    w (Or.inr ⟨e,mx,nt,g,u,hu,n⟩)⟩

#print axioms retainedExit
#print axioms exitGroup
#print axioms exitBoth
end SharpRatio.Network
