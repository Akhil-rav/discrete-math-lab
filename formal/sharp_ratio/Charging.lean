import Init

/-! The charging lemma on a directed graph restricted to R.
Arcs have identities, so parallel copies are allowed. A palette selects
at most one arc per color. Reachability in such a palette permits walks
repeating an identical arc. No two different arcs can repeat a color. -/
namespace SharpRatio

structure Network (V E C : Type) where
  src : E → V
  dst : E → V
  color : E → C
  root : V
  exitAt : V → C → Prop
  keep : E → Prop

namespace Network
variable {V E C : Type} (G : Network V E C)

inductive Reach (A : E → Prop) (x : V) : V → Prop
  | nil : Reach A x x
  | step {e : E} : Reach A x (G.src e) → A e → Reach A x (G.dst e)

theorem mono {A B : E → Prop} {x y : V} (h : G.Reach A x y)
    (sub : ∀ e, A e → B e) : G.Reach B x y := by
  induction h with
  | nil => exact .nil
  | step _ ha ih => exact .step ih (sub _ ha)

def Palette (A : E → Prop) := ∀ a b, A a → A b → G.color a = G.color b → a = b
def Fixed (a : E) := ∀ b, G.color b = G.color a → b = a
def Live (v : V) := G.Reach G.keep G.root v
def Requires (e : E) (v : V) :=
  G.Live v ∧ ¬ G.Reach (fun i => G.keep i ∧ i ≠ e) G.root v
def Forced (f : E) (v : V) :=
  ∀ A, G.Palette A → G.Reach A G.root v → A f
def Free (M : V → Prop) (v : V) :=
  G.Reach (fun a => G.Fixed a ∧ ¬ M (G.dst a)) G.root v

/-- A retained representative of each internal color, rainbow access
to every vertex of R and the exclusion of a rainbow extension at exits. -/
structure Setup : Prop where
  distinct : G.Palette G.keep
  reps : ∀ a, ∃ e, G.keep e ∧ G.color e = G.color a
  rainbow : ∀ v, ∃ A, G.Palette A ∧ G.Reach A G.root v
  blocked : ∀ v c, G.exitAt v c → ∀ A, G.Palette A → G.Reach A G.root v →
    ∃ e, A e ∧ G.color e = c

variable {G}

theorem Fixed.kept {a : E} (h : G.Fixed a) (S : G.Setup) : G.keep a := by
  obtain ⟨e, he, hc⟩ := S.reps a
  rwa [h e hc] at he

theorem addFixed {A : E → Prop} (h : G.Palette A) :
    G.Palette (fun a => A a ∨ G.Fixed a) := by
  intro a b ha hb eq
  rcases ha with ha | ha
  · rcases hb with hb | hb
    · exact h a b ha hb eq
    · exact hb a eq
  · exact (ha b eq.symm).symm

theorem pull {f a : E} (h : G.Forced f (G.dst a)) (fixed : G.Fixed a)
    (ne : a ≠ f) : G.Forced f (G.src a) := by
  intro A hA p
  have pal : G.Palette (fun b => A b ∨ b = a) := by
    intro b c hb hc
    apply addFixed hA b c
    · exact hb.elim Or.inl (fun (eq : b = a) => Or.inr (eq.symm ▸ fixed))
    · exact hc.elim Or.inl (fun (eq : c = a) => Or.inr (eq.symm ▸ fixed))
  exact (h _ pal (.step (G.mono p (fun _ ha => Or.inl ha)) (Or.inr rfl))).resolve_right
    (Ne.symm ne)

/-- Fixed prefixes avoiding M can replace a prefix of a rainbow walk.
The palette may contain unused arcs, so remove the other gate explicitly. -/
theorem uniqueGate {M : V → Prop} {f g : E} (hf : G.Fixed f) (hg : G.Fixed g)
    (mf : M (G.dst f)) (mg : M (G.dst g))
    (pf : G.Free M (G.src f)) (pg : G.Free M (G.src g))
    {v : V} (S : G.Setup) (F : G.Forced f v) (J : G.Forced g v) : f = g := by
  apply Classical.byContradiction
  intro ne
  obtain ⟨A,hA,p⟩ := S.rainbow v
  let B := fun a => A a ∨ G.Fixed a
  have aux (a b : E) (ma : M (G.dst a)) (pb : G.Free M (G.src b))
      (hb : G.Fixed b) (nab : a ≠ b) :
      G.Reach (fun i => B i ∧ i ≠ a) G.root (G.dst b) := by
    refine .step (G.mono pb ?_) ⟨Or.inr hb, Ne.symm nab⟩
    intro i hi
    exact ⟨Or.inr hi.1, fun e => hi.2 (e.symm ▸ ma)⟩
  have bypass : G.Reach (fun i => B i ∧ i ≠ f) G.root v ∨
      G.Reach (fun i => B i ∧ i ≠ g) G.root v := by
    clear F J
    induction p with
    | nil => exact .inl .nil
    | @step e _ he ih =>
      by_cases ef : e = f
      · subst e
        exact .inr (aux g f mg pf hf (Ne.symm ne))
      by_cases eg : e = g
      · subst e
        exact .inl (aux f g mf pg hg ne)
      exact ih.imp (fun t => .step t ⟨Or.inl he,ef⟩) (fun t => .step t ⟨Or.inl he,eg⟩)
  have sub (a : E) : G.Palette (fun i => B i ∧ i ≠ a) :=
    fun i j hi hj => addFixed hA i j hi.1 hj.1
  cases bypass with
  | inl p => exact (F _ (sub f) p).2 rfl
  | inr p => exact (J _ (sub g) p).2 rfl

variable (G)

/-- The part of the domain requiring e that can reach t inside that domain. -/
def Trim (e : E) (t v : V) :=
  G.Requires e v ∧ G.Reach (fun i => G.keep i ∧ G.Requires e (G.src i) ∧
    G.Requires e (G.dst i)) v t

def Touched (e : E) (t : V) := ∃ j, ¬ G.Live (G.src j) ∧ G.Trim e t (G.dst j)

structure Regions (M W : V → Prop) : Prop where
  unreach : ∀ v, ¬ G.Live v → M v
  inside : ∀ v, M v → W v
  prefixPath : ∀ v, ¬ W v → G.Free M v

/-- A fixed entry into the trimmed group of a generating exit.
Maximality is unnecessary. Only the path from a contact to that exit
inside M is used. -/
def Gate (M W : V → Prop) (f : E) :=
  G.Fixed f ∧ ¬ W (G.src f) ∧ ∃ e t, G.keep e ∧ G.exitAt t (G.color e) ∧
    G.Trim e t (G.dst f) ∧ G.Touched e t ∧ (∀ v, G.Trim e t v → M v)

def Slot (M W : V → Prop) (d : E) := ¬ G.Fixed d ∧ W (G.src d) ∧ M (G.dst d)

variable {G} {M W : V → Prop}

theorem rootLive : G.Live G.root := .nil

theorem leftLive (L : G.Regions M W) {v : V} (out : ¬ W v) : G.Live v :=
  Classical.byContradiction fun n => out (L.inside _ (L.unreach _ n))

theorem fixedRep (S : G.Setup) (L : G.Regions M W) {e f : E} {t : V}
    (fix : G.Fixed f) (out : ¬ W (G.src f))
    (hit : G.Trim e t (G.dst f)) (incl : ∀ v, G.Trim e t v → M v) : f = e := by
  apply Classical.byContradiction
  intro ne
  have req : G.Requires e (G.src f) :=
    ⟨leftLive L out, fun p => hit.1.2 (.step p ⟨fix.kept S,ne⟩)⟩
  have prepend {A : E → Prop} {x y : V} (p : G.Reach A x y) (q : G.Reach A y t) :
      G.Reach A x t := by
    clear hit incl
    induction q with
    | nil => exact p
    | step _ ha ih => exact .step ih ha
  exact out (L.inside _ (incl _ ⟨req, prepend
    (.step .nil ⟨fix.kept S, req, hit.1⟩) hit.2⟩))

theorem freeNotForced {f d : E} (fix : G.Fixed f) (mf : M (G.dst f))
    (varD : ¬ G.Fixed d) (p : G.Free M (G.src d)) : ¬ G.Forced f (G.dst d) := by
  let A := fun a => a = d ∨ (G.Fixed a ∧ ¬ M (G.dst a))
  have pal : G.Palette A := by
    have one : G.Palette (fun a => a = d) := fun _ _ h j _ => h.trans j.symm
    have sub : ∀ a, A a → a = d ∨ G.Fixed a :=
      fun _ h => h.elim Or.inl (fun b => Or.inr b.1)
    exact fun a b ha hb => addFixed one a b (sub _ ha) (sub _ hb)
  intro force
  have r : A f := force A pal (.step (G.mono p (fun _ ha => Or.inr ha)) (Or.inl rfl))
  exact r.elim (fun eq => varD (eq ▸ fix)) (fun h => h.2 mf)

theorem suffixPull {A : E → Prop} {P : V → Prop} {x y : V}
    (p : G.Reach A x y) (py : P y)
    (back : ∀ i, A i → G.Reach A (G.dst i) y → P (G.dst i) → P (G.src i)) :
    P x := by
  have aux {v : V} (q : G.Reach A x v) :
      G.Reach A v y → P v → P x := by
    induction q with
    | nil => exact fun _ hv => hv
    | @step i _ ha ih =>
      intro trail force
      have ext : G.Reach A (G.src i) y := by
        clear back py p ih
        induction trail with
        | nil => exact .step .nil ha
        | step _ hb prev => exact .step prev hb
      exact ih ext (back i ha trail force)
  exact aux p .nil py

/-- Pull the forced entry back through the contact into the unreachable
region. In the absence of a slot every traversed arc would be fixed. -/
theorem chargeExists (S : G.Setup) (L : G.Regions M W) {f : E} (gate : G.Gate M W f) :
    ∃ d, G.Slot M W d ∧ G.Forced f (G.dst d) := by
  obtain ⟨fix,out,e,t,_,ex,hit,⟨j,un,contact⟩,incl⟩ := gate
  have mf := incl _ hit
  have eq := fixedRep S L fix out hit incl
  subst e
  have forced : G.Forced f t := by
    intro A hA p
    obtain ⟨a,ha,he⟩ := S.blocked t _ ex A hA p
    rwa [fix a he] at ha
  apply Classical.byContradiction
  intro none
  have back (i : E) (mi : M (G.dst i)) (force : G.Forced f (G.dst i)) :
      G.Fixed i := by
    apply Classical.byContradiction
    intro varI
    have wi : W (G.src i) := Classical.byContradiction fun no =>
      freeNotForced fix mf varI (L.prefixPath _ no) force
    exact none ⟨i, ⟨varI,wi,mi⟩, force⟩
  have atContact : G.Forced f (G.dst j) := by
    refine suffixPull (P := G.Forced f) contact.2 forced ?_
    intro i hi trail force
    have m := incl _ ⟨hi.2.2, trail⟩
    have src := incl _ ⟨hi.2.1, ?_⟩
    · exact pull force (back i m force) (fun h => out (h ▸ L.inside _ src))
    · clear ex forced incl hit contact
      induction trail with
      | nil => exact .step .nil hi
      | step _ hb prev => exact .step prev hb
  have uj : G.Forced f (G.src j) :=
    pull atContact (back j (incl _ contact) atContact)
      (fun h => out (h ▸ L.inside _ (L.unreach _ un)))
  obtain ⟨A,_,p⟩ := S.rainbow (G.src j)
  have absurdPath {v : V} (path : G.Reach A G.root v) :
      ¬ G.Live v → G.Forced f v → False := by
    induction path with
    | nil => exact fun no _ => no rootLive
    | @step i _ _ ih =>
      intro no force
      have hi := back i (L.unreach _ no) force
      have ne : i ≠ f := fun h => no (h.symm ▸ hit.1.1)
      exact ih (fun live => no (.step live (hi.kept S))) (pull force hi ne)
  exact absurdPath p un uj

theorem gateHead {f : E} (g : G.Gate M W f) : M (G.dst f) := by
  obtain ⟨_,_,_,_,_,_,hit,_,incl⟩ := g
  exact incl _ hit

/-- Lemma 4 for generating exits, including the actual injective assignment. -/
theorem lemma4 (S : G.Setup) (L : G.Regions M W) :
    ∃ assign : {f // G.Gate M W f} → {d // G.Slot M W d},
      (∀ f, G.Forced f.val (G.dst (assign f).val)) ∧
      ∀ f g, assign f = assign g → f = g := by
  let pick := fun f : {f // G.Gate M W f} => chargeExists S L f.property
  let assign : {f // G.Gate M W f} → {d // G.Slot M W d} :=
    fun f => ⟨Classical.choose (pick f), (Classical.choose_spec (pick f)).1⟩
  have need (f) : G.Forced f.val (G.dst (assign f).val) :=
    (Classical.choose_spec (pick f)).2
  refine ⟨assign, need, ?_⟩
  intro f g same
  apply Subtype.ext
  exact uniqueGate f.property.1 g.property.1 (gateHead f.property) (gateHead g.property)
    (L.prefixPath _ f.property.2.1) (L.prefixPath _ g.property.2.1) S
    (need f) (same.symm ▸ need g)

#print axioms fixedRep
#print axioms uniqueGate
#print axioms chargeExists
#print axioms lemma4

/-! Build M and W from the maximal required sets, without assuming
the charging property or assuming that a gate represents its exit. -/
variable (G)

def Generator (e : E) := G.keep e ∧ ∃ t, G.exitAt t (G.color e) ∧ G.Requires e t
def Maximal (e : E) := G.Generator e ∧ ∀ a, G.Generator a →
    (∀ v, G.Requires e v → G.Requires a v) → ∀ v, G.Requires a v → G.Requires e v
def Group (e : E) (v : V) := ∃ t c, G.exitAt t c ∧ G.Trim e t v
def Contact (e : E) := ∃ j, ¬ G.Live (G.src j) ∧ G.Group e (G.dst j)
def Merged (v : V) := ¬ G.Live v ∨ ∃ e, G.Maximal e ∧ G.Contact e ∧ G.Group e v
def Wide (v : V) := ¬ G.Free G.Merged v ∨
    ∃ e, G.Maximal e ∧ ¬ G.Contact e ∧ G.Group e v ∧
      ∃ u, G.Group e u ∧ ¬ G.Free G.Merged u

/-- Even several exits at the same tail are allowed here. -/
def Entry (f : E) := G.Fixed f ∧ ¬ G.Wide (G.src f) ∧ ∃ e,
    G.Maximal e ∧ G.Contact e ∧ G.Group e (G.dst f) ∧
    ∀ a b c d, G.Group e a → G.exitAt a c → G.Group e b → G.exitAt b d → a = b

theorem regions : G.Regions G.Merged G.Wide := by
  refine ⟨fun _ n => Or.inl n, ?_, fun _ no =>
    Classical.byContradiction (fun h => no (Or.inl h))⟩
  intro v mv
  left
  intro p
  cases p with
  | nil =>
    rcases mv with n | ⟨e,_,_,t,c,_,req,_⟩
    · exact n rootLive
    · exact req.2 .nil
  | step _ ha => exact ha.2 mv

theorem entryGate {f : E} (hf : G.Entry f) : G.Gate G.Merged G.Wide f := by
  obtain ⟨fix,out,e,mx,cnt,hd,sole⟩ := hf
  obtain ⟨he,t,exitT,req⟩ := mx.1
  have gt : G.Group e t := ⟨t,_,exitT,req,.nil⟩
  have trim (v) (h : G.Group e v) : G.Trim e t v := by
    obtain ⟨u,c,ex,r,p⟩ := h
    have ru : G.Requires e u := by
      cases p with
      | nil => exact r
      | step _ ha => exact ha.2.2
    have gu : G.Group e u := ⟨u,c,ex,ru,.nil⟩
    have eq := sole u t c _ gu ex gt exitT
    exact eq ▸ (show G.Trim e u v from ⟨r,p⟩)
  refine ⟨fix,out,e,t,he,exitT,trim _ hd,?_,?_⟩
  · obtain ⟨j,un,gj⟩ := cnt
    exact ⟨j,un,trim _ gj⟩
  · exact fun v h => Or.inr ⟨e,mx,cnt,t,_,exitT,h⟩

def Assignment := ∃ assign : {f // G.Entry f} → {d // G.Slot G.Merged G.Wide d},
    (∀ f, G.Forced f.val (G.dst (assign f).val)) ∧
    ∀ f g, assign f = assign g → f = g

theorem charging (s : G.Setup) : G.Assignment := by
  obtain ⟨assign,force,inj⟩ := lemma4 s G.regions
  let lift := fun f : {f // G.Entry f} =>
    (⟨f.val, G.entryGate f.property⟩ : {f // G.Gate G.Merged G.Wide f})
  exact ⟨fun f => assign (lift f), fun f => force (lift f),
    fun f g eq => Subtype.ext (congrArg (fun z : {i // G.Gate G.Merged G.Wide i} => z.val) (inj (lift f) (lift g) eq))⟩

#print axioms charging

/-! Construct the internal network from an arbitrary ambient digraph.
Only src, dst, root and color of the ambient network are used. -/
def InR (v : V) := ∃ A, G.Palette A ∧ G.Reach A G.root v
abbrev Node := {v // G.InR v}
abbrev Arc := {e // G.InR (G.src e) ∧ G.InR (G.dst e)}

theorem start : G.InR G.root :=
  ⟨fun _ => False, fun _ _ h => False.elim h, .nil⟩

def restrictR (K : G.Arc → Prop) : Network G.Node G.Arc C where
  src e := ⟨G.src e.val, e.property.1⟩
  dst e := ⟨G.dst e.val, e.property.2⟩
  color e := G.color e.val
  root := ⟨G.root,G.start⟩
  keep := K
  exitAt v c := ∃ i, G.src i = v.val ∧ ¬ G.InR (G.dst i) ∧ G.color i = c

theorem restrictWalk (K : G.Arc → Prop) {A : E → Prop} (h : G.Palette A)
    {v : V} (p : G.Reach A G.root v) :
    (G.restrictR K).Reach (fun e => A e.val) (G.restrictR K).root
      ⟨v,⟨A,h,p⟩⟩ := by
  induction p with
  | nil => exact .nil
  | @step i prev hi ih =>
    let e : G.Arc := ⟨i, ⟨A,h,prev⟩, ⟨A,h,.step prev hi⟩⟩
    exact Reach.step (e:=e) ih hi

theorem projectWalk (K : G.Arc → Prop) {A : G.Arc → Prop} {v : G.Node}
    (p : (G.restrictR K).Reach A (G.restrictR K).root v) :
    G.Reach (fun i => ∃ a, A a ∧ a.val = i) G.root v.val := by
  induction p with
  | nil => exact .nil
  | @step e _ ha ih => exact Reach.step (e:=e.val) ih ⟨e,ha,rfl⟩

theorem restrictedSetup (K : G.Arc → Prop)
    (pal : (G.restrictR K).Palette K)
    (rep : ∀ a : G.Arc, ∃ e, K e ∧ G.color e.val = G.color a.val) :
    (G.restrictR K).Setup := by
  refine ⟨pal,rep,?_,?_⟩
  · rintro ⟨v,A,h,p⟩
    exact ⟨fun e => A e.val, fun a b ha hb eq =>
      Subtype.ext (h a.val b.val ha hb eq), G.restrictWalk K h p⟩
  · rintro v c ⟨i,src,out,col⟩ A h p
    apply Classical.byContradiction
    intro no
    let B := fun j => (∃ a, A a ∧ a.val = j) ∨ j = i
    have good : G.Palette B := by
      intro a b ha hb eq
      rcases ha with ⟨a',aa,rfl⟩ | rfl <;> rcases hb with ⟨b',bb,rfl⟩ | rfl
      · exact congrArg Subtype.val (h a' b' aa bb eq)
      · exact False.elim (no ⟨a',aa,eq.trans col⟩)
      · exact False.elim (no ⟨b',bb,eq.symm.trans col⟩)
      · rfl
    have pre : G.Reach B G.root (G.src i) := by
      rw [src]
      exact G.mono (G.projectWalk K p) (fun _ ha => Or.inl ha)
    exact out ⟨B,good,.step pre (Or.inr rfl)⟩

/-- For every ambient graph and every selection of one representative
per internal color, construct an injection for the actual regions. -/
theorem lemma4_graph (K : G.Arc → Prop)
    (pal : (G.restrictR K).Palette K)
    (rep : ∀ a : G.Arc, ∃ e, K e ∧ G.color e.val = G.color a.val) :
    (G.restrictR K).Assignment :=
  (G.restrictR K).charging (G.restrictedSetup K pal rep)

#print axioms lemma4_graph

/-! Relate palette reachability to vertex-simple paths with distinct
colors. Both lists run backwards, with the terminal vertex first. -/
inductive Path : V → List V → List E → Prop
  | nil : Path G.root [G.root] []
  | snoc {vtx : List V} {es : List E} {e : E} :
    Path (G.src e) vtx es → G.dst e ∉ vtx →
    Path (G.dst e) (G.dst e :: vtx) (e :: es)

theorem Path.heads {D : Network V E C} {v vs es} (p : D.Path v vs es) :
    ∀ a ∈ es, D.dst a ∈ vs := by
  induction p with
  | nil => simp
  | snoc _ _ ih =>
    intro a ha
    rcases List.mem_cons.mp ha with eq | mem
    · subst a; exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (ih a mem)

theorem pathOfReach {A : E → Prop} (h : G.Palette A)
    {v} (p : G.Reach A G.root v) :
    ∃ vs es, G.Path v vs es ∧ (es.map G.color).Nodup ∧ (∀ a ∈ es, A a) := by
  induction p with
  | nil => exact ⟨_,_,.nil,by simp,by simp⟩
  | @step e _ he ih =>
    obtain ⟨vs,es,path,nd,mem⟩ := ih
    by_cases seen : G.dst e ∈ vs
    · generalize G.src e = u at path
      induction path with
      | nil =>
        simp at seen
        rw [seen]
        exact ⟨_,_,.nil,nd,mem⟩
      | snoc old fresh ind =>
        rcases List.mem_cons.mp seen with eq | prev
        · rw [eq]
          exact ⟨_,_,.snoc old fresh,nd,mem⟩
        · exact ind (List.nodup_cons.mp nd).2 (fun b a => mem b (List.mem_cons_of_mem _ a)) prev
    · refine ⟨_,_,Path.snoc (e:=e) path seen,?_,?_⟩
      · rw [List.map_cons,List.nodup_cons]
        refine ⟨?_,nd⟩
        intro rep
        obtain ⟨a,ha,eq⟩ := List.mem_map.mp rep
        exact seen ((h a e (mem a ha) he eq) ▸ path.heads a ha)
      · intro a ha
        exact (List.mem_cons.mp ha).elim (fun eq => eq.symm ▸ he) (mem a)

theorem reachable_iff (v : V) :
    G.InR v ↔ ∃ vs es, G.Path v vs es ∧ (es.map G.color).Nodup := by
  constructor
  · rintro ⟨A,h,p⟩
    obtain ⟨_,_,path,nd,_⟩ := G.pathOfReach h p
    exact ⟨_,_,path,nd⟩
  · rintro ⟨vs,es,path,nd⟩
    refine ⟨fun a => a ∈ es,?_,?_⟩
    · clear path
      induction es with
      | nil => intro a b ha; cases ha
      | cons e es ih =>
        rw [List.map_cons,List.nodup_cons] at nd
        intro a b ha hb eq
        rcases List.mem_cons.mp ha with rfl | aa <;> rcases List.mem_cons.mp hb with rfl | bb
        · rfl
        · exact False.elim (nd.1 (List.mem_map.mpr ⟨_,bb,eq.symm⟩))
        · exact False.elim (nd.1 (List.mem_map.mpr ⟨_,aa,eq⟩))
        · exact ih nd.2 a b aa bb eq
    · clear nd
      induction path with
      | nil => exact .nil
      | snoc _ _ ih =>
        exact .step (G.mono ih (fun _ h => List.mem_cons_of_mem _ h)) List.mem_cons_self

#print axioms reachable_iff

theorem chooseRepresentatives :
    ∃ K : G.Arc → Prop, (G.restrictR K).Palette K ∧
      (∀ a : G.Arc, ∃ e, K e ∧ G.color e.val = G.color a.val) ∧
      (G.restrictR K).Assignment := by
  let used := fun c => ∃ a : G.Arc, G.color a.val = c
  let pick := fun c : {c // used c} => Classical.choose c.property
  let code := fun a : G.Arc => (⟨G.color a.val,a,rfl⟩ : {c // used c})
  let K := fun a => pick (code a) = a
  have col (a) : G.color (pick (code a)).val = G.color a.val :=
    Classical.choose_spec (code a).property
  have pal : (G.restrictR K).Palette K := by
    intro a b ha hb eq
    have same : code a = code b := Subtype.ext eq
    exact (Eq.symm ha).trans ((congrArg pick same).trans hb)
  have rep (a : G.Arc) : ∃ e, K e ∧ G.color e.val = G.color a.val :=
    ⟨pick (code a),congrArg pick (show code (pick (code a)) = code a from
      Subtype.ext (col a)),col a⟩
  exact ⟨K,pal,rep,G.lemma4_graph K pal rep⟩

#print axioms chooseRepresentatives

end Network
end SharpRatio
