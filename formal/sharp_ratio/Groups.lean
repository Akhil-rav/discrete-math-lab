import Charging

namespace SharpRatio.Network
variable {V E C : Type} {G : Network V E C} {e f : E} {v : V}

theorem pullReq (r : G.Requires e (G.dst f)) (hf : G.keep f)
    (live : G.Live (G.src f)) (ne : f ≠ e) : G.Requires e (G.src f) :=
  ⟨live, fun p => r.2 (.step p ⟨hf,ne⟩)⟩

theorem before (a : G.Requires e v) (b : G.Requires f v) (ne : e ≠ f) :
    G.Requires e (G.src f) ∨ G.Requires f (G.src e) := by
  have l := a.1
  unfold Live at l
  induction l with
  | nil => exact False.elim (a.2 .nil)
  | @step d p keep ih =>
    by_cases de : d = e
    · subst d; exact .inr (pullReq b keep p ne)
    by_cases df : d = f
    · subst d; exact .inl (pullReq a keep p ne.symm)
    exact ih (pullReq a keep p de) (pullReq b keep p df)

theorem transReq (a : G.Requires e (G.src f)) (b : G.Requires f v) :
    G.Requires e v := by
  refine ⟨b.1, fun p => b.2 ?_⟩
  clear b
  induction p with
  | nil => exact .nil
  | @step i path hi ih =>
    refine .step ih ⟨hi.1,?_⟩
    intro eq
    subst i
    exact a.2 path

theorem laminar (a : G.Requires e v) (b : G.Requires f v) :
    (∀ z, G.Requires e z → G.Requires f z) ∨
    (∀ z, G.Requires f z → G.Requires e z) := by
  by_cases eq : e = f
  · subst f; exact .inl (fun _ h => h)
  exact (before a b eq).elim (fun h => .inr (fun _ => transReq h))
    (fun h => .inl (fun _ => transReq h))

theorem notSelf : ¬ G.Requires e (G.src e) := by
  intro a
  have l := a.1
  have aux {u} (p : G.Reach G.keep G.root u) :
      G.Reach (fun i => G.keep i ∧ i ≠ e) G.root u := by
    induction p with
    | nil => exact .nil
    | @step d _ hd ih =>
      refine .step ih ⟨hd,?_⟩
      intro eq
      subst d
      exact a.2 ih
  exact a.2 (aux l)

theorem groupReq (m : G.Group e v) : G.Requires e v := by
  obtain ⟨_,_,_,r,_⟩ := m
  exact r

theorem separate (a : G.Maximal e) (b : G.Maximal f)
    (u : G.Group e v) (w : G.Group f v) : e = f := by
  apply Classical.byContradiction
  intro ne
  rcases before (groupReq u) (groupReq w) ne with h | h
  · exact notSelf (b.2 e a.1 (fun _ => transReq h) _ h)
  · exact notSelf (a.2 f b.1 (fun _ => transReq h) _ h)

theorem enter (h : G.Group e (G.dst f)) (hf : G.keep f)
    (l : G.Live (G.src f)) (out : ¬ G.Group e (G.src f)) : f = e := by
  apply Classical.byContradiction
  intro ne
  have r := pullReq (groupReq h) hf l ne
  obtain ⟨t,c,ex,rd,p⟩ := h
  apply out
  refine ⟨t,c,ex,r,?_⟩
  clear ex
  induction p with
  | nil => exact .step .nil ⟨hf,r,rd⟩
  | step _ ha ih => exact .step ih ha

#print axioms laminar
#print axioms separate
#print axioms enter
theorem outsideMerged (mx : G.Maximal e) (nt : ¬ G.Contact e)
    (g : G.Group e v) : ¬ G.Merged v := by
  rintro (n | ⟨d,m,t,r⟩)
  · exact n (groupReq g).1
  · have eq := separate mx m g r
    subst d
    exact nt t

/-- For absorbed groups, an entering fixed arc forces an internal variable
arc. Induct along a retained path to a node that is not freely reachable. -/
def Extra (G : Network V E C) (f : E) :=
  G.Fixed f ∧ ¬ G.Wide (G.src f) ∧ ∃ e, G.Maximal e ∧ ¬ G.Contact e ∧
    G.Group e (G.dst f) ∧ ∃ v, G.Group e v ∧ ¬ G.Free G.Merged v

theorem extraSlot (S : G.Setup) (ex : G.Extra f) :
    ∃ d, ¬ G.Fixed d ∧ G.Wide (G.src d) ∧ G.Wide (G.dst d) ∧
      ¬ G.Merged (G.dst d) ∧ G.Group f (G.dst d) := by
  obtain ⟨fix,out,e,mx,nt,head,bad⟩ := ex
  have wide {v} (h : G.Group e v) : G.Wide v := Or.inr ⟨e,mx,nt,h,bad⟩
  have eq := enter head (fix.kept S) (leftLive G.regions out) (fun h => out (wide h))
  subst e
  have free := G.regions.prefixPath _ out
  apply Classical.byContradiction
  intro no
  have allFree {u} (p : G.Reach G.keep G.root u) (inside : G.Group f u) :
      G.Free G.Merged u := by
    induction p with
    | nil => exact .nil
    | @step i prev hi ih =>
      have m := outsideMerged mx nt inside
      by_cases b : G.Group f (G.src i)
      · have fi : G.Fixed i := Classical.byContradiction fun nf =>
          no ⟨i,nf,wide b,wide inside,m,inside⟩
        exact .step (ih b) ⟨fi,m⟩
      · have eq := enter inside hi prev b
        subst i
        exact .step free ⟨fix,m⟩
  obtain ⟨v,g,n⟩ := bad
  exact n (allFree (groupReq g).1 g)

theorem extraMax (S : G.Setup) (ex : G.Extra f) : G.Maximal f := by
  obtain ⟨fix,out,e,mx,nt,head,bad⟩ := ex
  have eq := enter head (fix.kept S) (leftLive G.regions out)
    (fun h => out (Or.inr ⟨e,mx,nt,h,bad⟩))
  exact eq.symm ▸ mx

def InternalVar (G : Network V E C) (d : E) :=
  ¬ G.Fixed d ∧ G.Wide (G.src d) ∧ G.Wide (G.dst d)

theorem extraInjection (S : G.Setup) :
    ∃ charge : {f // G.Extra f} → {d // G.InternalVar d},
    (∀ f, ¬ G.Merged (G.dst (charge f).val)) ∧
    ∀ f g, charge f = charge g → f = g := by
  let pick := fun f : {f // G.Extra f} => extraSlot S f.property
  let d := fun f => Classical.choose (pick f)
  have hp := fun f => Classical.choose_spec (pick f)
  let c : {f // G.Extra f} → {a // G.InternalVar a} :=
    fun f => ⟨d f, (hp f).1, (hp f).2.1, (hp f).2.2.1⟩
  refine ⟨c, fun f => (hp f).2.2.2.1, ?_⟩
  intro f g eq
  have right : G.Group g.val (G.dst (c g).val) := (hp g).2.2.2.2
  rw [← eq] at right
  exact Subtype.ext (separate (extraMax S f.property) (extraMax S g.property)
    (show G.Group f.val (G.dst (c f).val) from (hp f).2.2.2.2) right)

#print axioms extraInjection

abbrev Bills (G : Network V E C) :=
  Sum {f // G.Entry f} {f // G.Extra f}

theorem insideInjection (S : G.Setup) :
    ∃ c : G.Bills → {d // G.InternalVar d}, ∀ a b, c a = c b → a = b := by
  obtain ⟨main,_,hm⟩ := G.charging S
  obtain ⟨extra,he,inj⟩ := extraInjection S
  let lift : {f // G.Entry f} → {d // G.InternalVar d} :=
    fun f => ⟨(main f).val, (main f).property.1, (main f).property.2.1,
      G.regions.inside _ (main f).property.2.2⟩
  have dis (f g) (eq : lift f = extra g) : False := by
    apply he g
    rw [← eq]
    exact (main f).property.2.2
  refine ⟨Sum.elim lift extra, ?_⟩
  rintro (f|f) (g|g) eq
  · have same : (lift f).val = (lift g).val := congrArg Subtype.val eq
    exact congrArg Sum.inl (hm _ _ (Subtype.ext same))
  · exact False.elim (dis f g eq)
  · exact False.elim (dis g f (Eq.symm eq))
  · exact congrArg Sum.inr (inj _ _ eq)

/-- Two slots for each deleted arc. A variable retained arc uses the
second slot of a deleted arc of the same color. -/
theorem variables (S : G.Setup) :
    ∃ c : {a // ¬ G.Fixed a} → Bool × {a // ¬ G.keep a},
      ∀ a b, c a = c b → a = b := by
  have partner (a : {i // ¬ G.Fixed i}) : ∃ b, ¬ G.keep b ∧ G.color b = G.color a.val := by
    by_cases h : G.keep a.val
    · apply Classical.byContradiction
      intro no
      apply a.property
      intro b eq
      have keep : G.keep b := Classical.byContradiction fun n => no ⟨b,n,eq⟩
      exact S.distinct b a.val keep h eq
    · exact ⟨a.val,h,rfl⟩
  classical
  let c : {a // ¬ G.Fixed a} → Bool × {a // ¬ G.keep a} :=
    fun a => if h : G.keep a.val then
      (true, ⟨Classical.choose (partner a), (Classical.choose_spec (partner a)).1⟩)
      else (false, ⟨a.val,h⟩)
  refine ⟨c, ?_⟩
  intro a b eq
  have fst := congrArg Prod.fst eq
  have snd := congrArg (fun t => t.2.val) eq
  by_cases ha : G.keep a.val <;> by_cases hb : G.keep b.val <;>
    simp [c,ha,hb] at fst snd
  · apply Subtype.ext
    apply S.distinct _ _ ha hb
    exact (Classical.choose_spec (partner a)).2.symm.trans
      ((congrArg G.color snd).trans (Classical.choose_spec (partner b)).2)
  · exact Subtype.ext snd

abbrev AllBills (G : Network V E C) :=
  Sum G.Bills {a // ¬ G.Fixed a ∧ ¬ G.InternalVar a}

/-- The 2h slot bound. We allow *every* variable arc not internal to W
on the left, including all variable entries of the second cover. -/
theorem twoSlots (S : G.Setup) :
    ∃ c : G.AllBills → Bool × {a // ¬ G.keep a}, ∀ a b, c a = c b → a = b := by
  obtain ⟨p,ip⟩ := insideInjection S
  obtain ⟨q,iq⟩ := variables S
  let c : G.AllBills → {a // ¬ G.Fixed a} :=
    Sum.elim (fun f => ⟨(p f).val, (p f).property.1⟩)
      (fun a => ⟨a.val,a.property.1⟩)
  refine ⟨fun a => q (c a), ?_⟩
  intro a b eq
  have same := congrArg Subtype.val (iq _ _ eq)
  cases a <;> cases b <;> simp only [c, Sum.elim_inl, Sum.elim_inr] at same
  · exact congrArg Sum.inl (ip _ _ (Subtype.ext same))
  · rename_i f g
    exact False.elim (g.property.2 (same ▸ (p f).property))
  · rename_i f g
    exact False.elim (f.property.2 (same.symm ▸ (p g).property))
  · exact congrArg Sum.inr (Subtype.ext same)

#print axioms twoSlots

end SharpRatio.Network
