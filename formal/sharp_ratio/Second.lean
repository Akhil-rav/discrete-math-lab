import Groups
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Card

namespace SharpRatio.Network
open scoped Classical
variable {V E C : Type} (G : Network V E C)

def Survive (e : E) := G.Maximal e ∧ ¬ G.Contact e ∧
    ∀ v, G.Group e v → G.Free G.Merged v

def Several (e : E) := G.Maximal e ∧ ¬ (∀ a b c d, G.Group e a →
    G.exitAt a c → G.Group e b → G.exitAt b d → a = b)

def SecondEntry (f : E) :=
  (¬ G.Wide (G.src f) ∧ G.Wide (G.dst f)) ∨
    ∃ e, G.Survive e ∧ ¬ G.Group e (G.src f) ∧ G.Group e (G.dst f)

variable {G} {e f : E} {v : V}

theorem survivorOutside (sur : G.Survive e) (mem : G.Group e v) : ¬ G.Wide v := by
  rintro (n|⟨d,mx,_,g,w,gw,nw⟩)
  · exact n (sur.2.2 _ mem)
  · have eq := separate sur.1 mx mem g
    subst d
    exact nw (sur.2.2 _ gw)

theorem classifySecond (S : G.Setup) (h : G.SecondEntry f) :
    G.Survive f ∨ G.Several f ∨ G.Entry f ∨ G.Extra f ∨
      (¬ G.Fixed f ∧ ¬ G.InternalVar f) := by
  by_cases fix : G.Fixed f
  · rcases h with ⟨out,wide⟩ | ⟨d,sur,ng,g⟩
    · by_cases m : G.Merged (G.dst f)
      · rcases m with n | ⟨d,mx,ct,g⟩
        · exact False.elim (n (.step (leftLive G.regions out) (fix.kept S)))
        · have eq := enter g (fix.kept S) (leftLive G.regions out)
            (fun src => out (G.regions.inside _ (Or.inr ⟨d,mx,ct,src⟩)))
          subst d
          by_cases many : G.Several f
          · exact Or.inr (Or.inl many)
          · exact Or.inr (Or.inr (Or.inl ⟨fix,out,f,mx,ct,g,
              Classical.byContradiction fun bad => many ⟨mx,bad⟩⟩))
      · rcases wide with n | more
        · exact False.elim (n (.step (G.regions.prefixPath _ out) ⟨fix,m⟩))
        · exact Or.inr (Or.inr (Or.inr (Or.inl ⟨fix,out,more⟩)))
    · have live : G.Live (G.src f) := Classical.byContradiction fun n =>
        sur.2.1 ⟨f,n,g⟩
      exact Or.inl ((enter g (fix.kept S) live ng).symm ▸ sur)
  · right; right; right; right
    refine ⟨fix,fun i => ?_⟩
    rcases h with ⟨out,_⟩ | ⟨d,sur,_,g⟩
    · exact out i.2.1
    · exact survivorOutside sur g i.2.2

open Finset

variable (G) [Fintype E]

theorem secondCount (S : G.Setup) :
    (univ.filter G.SecondEntry).card ≤ (univ.filter G.Survive).card +
      (univ.filter G.Several).card + 2 * (univ.filter (fun a => ¬ G.keep a)).card := by
  obtain ⟨map,inj⟩ := twoSlots S
  have slots := Fintype.card_le_of_injective map (fun _ _ => inj _ _)
  unfold AllBills Bills at slots
  simp only [Fintype.card_sum, Fintype.card_prod, Fintype.card_bool, Fintype.card_subtype] at slots
  let A := univ.filter G.Survive
  let B := univ.filter G.Several
  let D := univ.filter G.Entry
  let F := univ.filter G.Extra
  let J := univ.filter (fun f => ¬ G.Fixed f ∧ ¬ G.InternalVar f)
  have sub : univ.filter G.SecondEntry ⊆ A ∪ B ∪ D ∪ F ∪ J := by
    intro f hf
    have cases := classifySecond S (mem_filter.mp hf).2
    simp only [A,B,D,F,J,mem_union,mem_filter,mem_univ,true_and]
    grind
  have bound := card_le_card sub
  have h1 := card_union_le A B
  have h2 := card_union_le (A ∪ B) D
  have h3 := card_union_le (A ∪ B ∪ D) F
  have h4 := card_union_le (A ∪ B ∪ D ∪ F) J
  change _ ≤ A.card + B.card + _
  change D.card + F.card + J.card ≤ _ at slots
  omega

#print axioms secondCount

end SharpRatio.Network
