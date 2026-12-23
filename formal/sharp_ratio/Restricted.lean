import Exits
import Sums

namespace SharpRatio.Network
open Finset
open scoped Classical
variable {V E C : Type} (G : Network V E C)

/-- The walk itself need not be rainbow. Stop the prefix on the first
exit, so every prefix arc used before this point is internal. -/
theorem firstExit (K : G.Arc → Prop) {A : E → Prop} {y : V}
    (walk : G.Reach A G.root y) (out : ¬ G.InR y) :
    ∃ i : E, A i ∧ ¬ G.InR (G.dst i) ∧ ∃ h : G.InR (G.src i),
      (G.restrictR K).Reach (fun e => A e.val) (G.restrictR K).root ⟨G.src i,h⟩ ∧
      G.Reach A (G.dst i) y := by
  suffices H : (∃ h : G.InR y,
        (G.restrictR K).Reach (fun e => A e.val) (G.restrictR K).root ⟨y,h⟩) ∨
      (∃ i : E, A i ∧ ¬ G.InR (G.dst i) ∧ ∃ h : G.InR (G.src i),
        (G.restrictR K).Reach (fun e => A e.val) (G.restrictR K).root ⟨G.src i,h⟩ ∧
        G.Reach A (G.dst i) y) from H.resolve_left (fun h => out h.choose)
  clear out
  induction walk with
  | nil => exact .inl ⟨G.start,.nil⟩
  | @step e _ he ih =>
    rcases ih with ⟨src,p⟩ | ⟨i,hi,ho,h,p,q⟩
    · by_cases dst : G.InR (G.dst e)
      · exact .inl ⟨dst, .step (e := (⟨e,src,dst⟩ : G.Arc)) p he⟩
      · exact .inr ⟨e,he,dst,src,p,.nil⟩
    · exact .inr ⟨i,hi,ho,h,p,.step q he⟩

theorem visitExit (K : G.Arc → Prop) {A : E → Prop} {y : V}
    (walk : G.Reach A G.root y) (out : ¬ G.InR y) :
    ∃ v : G.Node, G.Reach A G.root v.val ∧ G.Reach A v.val y ∧
      ∃ c, (G.restrictR K).exitAt v c := by
  obtain ⟨i,hi,ho,h,p,q⟩ := G.firstExit K walk out
  refine ⟨⟨G.src i,h⟩, G.mono (G.projectWalk K p) ?_, ?_, G.color i,i,rfl,ho,rfl⟩
  · rintro _ ⟨e,he,rfl⟩
    exact he
  · have start : G.Reach A (G.src i) (G.dst i) := .step .nil hi
    clear walk out
    induction q with
    | nil => exact start
    | step _ ha ih => exact .step ih ha

theorem visitBoth (K : G.Arc → Prop) [Fintype G.Node] [Fintype G.Arc]
    (S : (G.restrictR K).Setup) {A : E → Prop} {y : V}
    (walk : G.Reach A G.root y) (out : ¬ G.InR y) :
    ∃ v : G.Node, G.Reach A G.root v.val ∧ G.Reach A v.val y ∧
      ((G.restrictR K).Merged v ∨ ∃ e ∈ (G.restrictR K).untouched, (G.restrictR K).Group e v) ∧
      ((G.restrictR K).Wide v ∨ ∃ e ∈ (G.restrictR K).survivors, (G.restrictR K).Group e v) := by
  obtain ⟨v,p,q,c,ex⟩ := G.visitExit K walk out
  obtain ⟨a,b⟩ := exitBoth S ex
  refine ⟨v,p,q,?_,?_⟩
  · rcases a with m | ⟨e,m,n,g⟩
    · exact .inl m
    · exact .inr ⟨e,mem_filter.mpr ⟨mem_univ _,m,n⟩,g⟩
  · rcases b with m | ⟨e,m,n,g,f⟩
    · exact .inl m
    · exact .inr ⟨e,mem_filter.mpr ⟨mem_univ _,m,n,f⟩,g⟩

#print axioms firstExit
#print axioms visitExit
#print axioms visitBoth
end SharpRatio.Network
