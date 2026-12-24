---- MODULE Register ----
\* TRACK PIN: v0.8.4.18 (spec-data/MODELING-PIN)
\*
\* Phase 1 — increment 3: Handler registration + index↔tree coherence (§6.1, §6.2, §6.6),
\* per PHASE1-SCOPE.md subsystem E. Registrars install/remove handlers via the §6.2 five-write
\* `register`/`unregister` lifecycle, concurrently, while the dispatch index (§6.6 cache) must
\* stay coherent with the tree (the source of truth) at every observable state.
\*
\* RE-TRANSCRIBED 2026-11-28 from spec-data/v0.8.2 to spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md.
\* Two sentences moved under this model, and each one changes what the model asserts:
\*
\*   §6.2   "**Installation at a `system/*` path is authorized by the same mechanism as any
\*           other registration (0.8.2.13).** `register` derives its pattern from
\*           `effective_targets(EXECUTE.resource, local_peer_id)[0]`, and the standard dispatch
\*           capability check on `resource` [ref elided] decides whether the caller may install
\*           a handler at that path. **The protocol places no additional constraint on the
\*           `system/*` prefix.**"
\*   §6.2   "The handler path is the caller's authorization target — the standard dispatch
\*           capability check on `resource` validates that the caller may install/remove a
\*           handler at that path."
\*   §6.2   "The `unregister` operation unbinds the manifest, the interface and the grant, and
\*           **removes no signature**."
\*
\* WHAT WAS RETIRED. v0.8.2's model carried `NoUserAtSystem` — "no user-installed handler is
\* ever present at a system/* path" — and a `GuardSystem` constant enforcing it ahead of
\* everything else. §6.2 has withdrawn that rule since 0.8.2.13 ("**Both are withdrawn.**"), so
\* a green on it was a theorem about a sentence the spec no longer contains, and the control
\* that broke the guard (RegisterSysGuardBug) was a control for a defect that is now conformant
\* behaviour. Both are gone. In their place is the check the text says was "always underneath
\* it": a registration is refused unless the caller's capability covers the install path
\* (`Covered`, `CheckAuthz`), and the property asks only that nothing uncovered is installed.
\* The system path is NOT special in the new model, and `RegisterSysWitness` proves a covered
\* registration at it goes live — the positive form of "no additional constraint".
\*
\* WHAT `unregister` NOW LEAVES BEHIND. v0.8.2's unregister reversed all five writes; at
\* 0.8.3.39 it unbinds three (manifest, interface, grant) and removes no signature. Types: the
\* text says nothing about whether `unregister` removes the types `register` installed, so the
\* model leaves it NONDETERMINISTIC — both outcomes are reachable and every property must hold
\* over both. `ReverseAllFive` = TRUE is the v0.8.2 behaviour, kept as a control
\* (RegisterUnregSigBug) for `UnregisterKeepsSig`.
\*
\* Fidelity (5th wall, ../docs/ASSURANCE-MAP.md): the five §6.2 writes are modeled as five
\* opaque tree facets (manifest / types / grant / sig / iface) — their byte content, the
\* grant attenuation chain (Lean), and the grant-signature crypto (Tamarin) are abstracted;
\* what is modeled is their *presence/atomicity* w.r.t. dispatch. The §6.6 dispatch index is a
\* cache (`disp`); the tree-walk it must equal is captured by Live(tree[h]). Bootstrap handlers
\* bypass registration entirely and are modeled separately, in tla/Bootstrap.tla. Every
\* element cites its §ref — and ONLY where it makes a claim about that section. The two
\* sentences about bootstrap here deliberately carry no sigil: a scope DISCLAIMER that cites
\* a section was being counted as coverage of it (../docs/COVERAGE-MATRIX.md section 3b). For
\* the same reason the cross-reference inside the first quotation is elided: it points at the
\* extensibility-hook-presence section of this snapshot, which defines no capability check, and
\* this model makes no claim about that section.
\*
\* D11 — NOT IN THE MODEL, OR NOT AS THE TEXT HAS IT:
\*   (a) AUTHORIZATION IS A PREDICATE. `Covered` is the set of handler paths the registrar's
\*       capability covers; the dispatch check itself (grant matching, attenuation, revocation)
\*       is abstracted to membership. One `Covered` serves both directions — the text's
\*       "install/remove" — and coverage does not change during a run, so a capability revoked
\*       between `register` and `unregister` is not modeled. §6.2 rule 4's refusal (0.8.4.18: a
\*       chain whose caveats deny the grant's mint) is refused "before its first write", so it is
\*       one more way of not being in `Covered`; the depth the grant passes on is tla/MintDepth.tla's.
\*   (b) EVERY MODELED REGISTRAR IS A CALLER. §6.2: "A compiled handler the peer installs
\*       itself with an empty grant scope receives no grant, so writes 3 and 4 do not occur for
\*       it `[MUST]`" and "**A `register` at a caller's request always performs all
\*       five writes**". The peer's own grantless self-installs are not in this model (their
\*       shape is tla/Bootstrap.tla's F_NOGRANT), so `Live` = all five facets is the
\*       dispatchability condition for CALLER-REQUEST registrations only.
\*   (c) THE COMMIT FACET HAS NO TEXTUAL BASIS. `COMMIT_FACET == "iface"` makes the interface
\*       write (write 5) the one that publishes. Nothing in §6.2 or §6.6 says so: §6.6
\*       dispatch keys on the `system/handler` entity at the pattern path, i.e. on the
\*       MANIFEST, and the write list puts the handler before its grant. The choice is the
\*       model's discipline for "the final write and the index publish are atomic", not a
\*       transcription; the invariants are about the index and the full facet set, and do not
\*       depend on WHICH facet commits. A model in which the manifest's own write is the
\*       dispatch-visible event would need the manifest last, which the text's order does not
\*       give.
\*   (d) THE SIGNATURE IS NEVER COLLECTED. §6.2 also says a kept signature "becomes collectable
\*       when the peer does not" hold its target, and "when it is then collected is the
\*       implementation's choice". Collection is not an action here, so `UnregisterKeepsSig`
\*       states what `unregister`'s OWN writes do — it removes no signature — and NOT that
\*       the signature outlives the handler forever. With collection modeled the property
\*       would be scoped to the step that settles a handler to "gone".
\*   (e) ONE LIFECYCLE PER PATH. A handler registers once and unregisters once; re-registration
\*       over a residue, `unregister` at a path holding no handler (404 `not_registered`), and
\*       the request-validation refusals (400 rows) are not modeled.
EXTENDS Naturals, FiniteSets

CONSTANTS Atomic,       \* TRUE  = §6.2 five writes + index update are atomic w.r.t. dispatch;
                        \* FALSE = negative control: writes land incrementally, index published
                        \*         early -> a half-built handler is dispatch-visible.
          SequencedWrites, \* TRUE  = §6.2's five writes land ONE AT A TIME, in any order, each
                        \*         its own dispatch-visible transition, with the FINAL write and
                        \*         the §6.6 index publish as the single atomic commit point.
                        \* FALSE = the pre-0.8.3 shape: all five writes collapse into one
                        \*         assignment. See the RETIRING VACUITY note below.
          WedgeReg,     \* FALSE = §6.2: registration lifecycle always settles;
                        \* TRUE = LIVENESS negative control: a live handler wedges (never torn
                        \*        down / settled) -> RegisterSettles fails.
          Covered,      \* §6.2: the handler paths the registrar's capability covers (D11 (a)).
          CheckAuthz,   \* TRUE  = §6.2: the dispatch capability check on `resource` decides;
                        \* FALSE = negative control: no check -> an uncovered path is installed.
          ReverseAllFive \* FALSE = §6.2 (0.8.3.31): unregister unbinds three and keeps the sig;
                        \* TRUE  = negative control: the v0.8.2 unregister, sig removed too.

\* The five normative §6.2 `register` writes (content abstracted; presence/atomicity modeled).
FACETS  == {"manifest", "types", "grant", "sig", "iface"}
\* §6.6: a handler registered at a caller's request is dispatchable iff all five facets are
\* present (D11 (b): the peer's own grantless self-installs are not modeled).
Live(s) == s = FACETS

\* RETIRING A VACUITY (docs/PROPERTIES.md §C.4, STATUS §Next item 13).
\*
\* Until 0.8.3-dev this module wrote all five facets in ONE assignment, and the correct-model
\* invariants were near-tautological because of it: `tree[h] \in {{}, FACETS}` cannot fail in a
\* model where `tree[h]` is only ever assigned `{}` or `FACETS`. The positive restated the
\* assignment. All the teeth were on the control side.
\*
\* Under SequencedWrites the four non-committing facets land INDIVIDUALLY and in ANY ORDER,
\* each in its own transition that a concurrent registrar can interleave with, so the tree
\* genuinely passes through partial states. What makes the §6.2/§6.6 invariants TRUE is then a
\* discipline rather than an assignment: the fifth write and the index publish are the atomic
\* commit point. `RegisterAllOrNothing` and `IndexMatchesTree` become statements that could
\* fail and do not — and `RegisterSeqWitness` proves the partial states are actually reached,
\* because a "sequenced" model whose sequence is never observed is the same vacuity again.
COMMIT_FACET == "iface"              \* the write that publishes — the model's choice, D11 (c)
PRECOMMIT    == FACETS \ {COMMIT_FACET}

\* §6.2 (0.8.3.31): what `unregister` unbinds — "the manifest, the interface and the grant".
UNBOUND  == {"manifest", "iface", "grant"}
\* The facets a teardown MUST remove, and the ones it MAY remove. "types" is in MayGo and not
\* MustGo because the text is silent on it; "sig" is in neither, because it "removes no
\* signature". Under the ReverseAllFive control every facet must go, as at v0.8.2.
MustGo   == IF ReverseAllFive THEN FACETS ELSE UNBOUND
MayGo    == IF ReverseAllFive THEN FACETS ELSE UNBOUND \cup {"types"}
\* What a settled, unregistered handler leaves in the tree, for the steps that tear down in
\* one assignment (the collapsed mode, and the end of the non-atomic control).
Residues == IF ReverseAllFive THEN {{}} ELSE {{"sig"}, {"sig", "types"}}
\* The non-atomic control drops the grant first while staying dispatch-visible (stale-positive).
EarlyDrop == IF ReverseAllFive THEN {"grant", "sig"} ELSE {"grant"}

\* Two caller-requested handlers: one at a domain path, one at a system path. §6.2 makes the
\* two indistinguishable to the protocol — "no additional constraint on the `system/*`
\* prefix" — so the model distinguishes them only by whether `Covered` contains them. System
\* bootstrap handlers bypass registration entirely; their own safety properties live in
\* tla/Bootstrap.tla.
Handlers  == {"hLocal", "hSys"}

ASSUME /\ Covered \subseteq Handlers
       /\ CheckAuthz \in BOOLEAN
       /\ ReverseAllFive \in BOOLEAN

(*--algorithm register
variables
  tree  = [h \in Handlers |-> {}],      \* §6.1 source of truth: facets present per handler path
  disp  = {},                           \* §6.6 in-memory dispatch index (cache of dispatchable handlers)
  rphase = [h \in Handlers |-> "init"]; \* lifecycle: init -> writing -> live -> unwriting -> gone | refused

define
  \* §6.2 no partial RESIDUE. The property is about what a handler SETTLES in, not about what
  \* is momentarily in flight: under SequencedWrites the tree passes through partial states by
  \* construction (that is the point), and what §6.2 forbids is a handler coming to rest in a
  \* state the text does not give it. At 0.8.3.39 a settled handler has three such states, not
  \* two: never installed (or refused) — nothing; live — all five; unregistered — none of the
  \* three facets `unregister` unbinds, with the signature (and possibly the types) remaining.
  Settled(h)       == rphase[h] \in {"init", "live", "gone", "refused", "wedged"}
  NoPartialResidue == \A h \in Handlers :
                        /\ rphase[h] \in {"live", "wedged"} => tree[h] = FACETS
                        /\ rphase[h] \in {"init", "refused"} => tree[h] = {}
                        /\ rphase[h] = "gone" => tree[h] \cap UNBOUND = {}

  \* §6.2 all-or-nothing at the dispatch boundary: nothing dispatch-visible is missing its
  \* grant+signature (the "manifest without grant" hazard — would run with no capability ceiling).
  RegisterAllOrNothing == \A h \in disp : Live(tree[h])

  \* §6.1 "Implementations that maintain a dispatch index (§6.6) MUST keep it consistent with
  \* the tree — the tree is the source of truth." §6.6 "The index MUST produce equivalent
  \* results to the tree walk." The dispatch index equals the tree-walk result at all times —
  \* no stale-positive (dispatch a gone handler) and no stale-negative (miss a live one).
  IndexMatchesTree == disp = {h \in Handlers : Live(tree[h])}

  \* NON-VACUITY WITNESS for the sequencing itself. Asserted to be VIOLATED: the violation
  \* exhibits a handler in its WRITE phase whose tree is genuinely PARTIAL — some facets
  \* written, not yet committed — which is the state the collapsed-write model could not reach
  \* at all. Scoped to the write phase since 0.8.3.39: a gone handler's residue is partial by
  \* the text's own design, and a witness it satisfied would no longer witness the sequencing.
  WitnessTreePartial == \A h \in Handlers :
                          rphase[h] = "writing" => tree[h] \in {{}, PRECOMMIT}

  \* §6.2 (0.8.2.13): installation is decided by the dispatch capability check on `resource`.
  \* Nothing whose path the registrar's capability does not cover is ever installed — keyed on
  \* the MANIFEST, because that is the entity §6.6's dispatch resolves.
  NoUnauthorizedInstall == \A h \in Handlers : "manifest" \in tree[h] => h \in Covered

  \* §6.2 (0.8.3.31): `unregister` "**removes no signature**". See D11 (d): this is about
  \* unregister's own writes; collection of the signature is not modeled.
  UnregisterKeepsSig == \A h \in Handlers : rphase[h] = "gone" => "sig" \in tree[h]
end define;

\* Each handler's registrar runs its register -> unregister lifecycle concurrently with the others.
fair process reg \in Handlers
begin
  RReg:
    \* §6.2 register. The dispatch capability check on the install path first, then the writes.
    if CheckAuthz /\ self \notin Covered then
      rphase[self] := "refused";                  \* refused by authorization — no tree writes
    elsif Atomic /\ SequencedWrites then
      \* §6.2 sequenced: enter the write loop. Nothing is dispatch-visible yet — the index
      \* publish is the commit below, not this step.
      rphase[self] := "writing";
    elsif Atomic then
      \* Collapsed-write mode: five facets + index publish in one visible transition.
      tree[self] := FACETS || disp := disp \cup {self} || rphase[self] := "live";
    else
      \* NEG CONTROL: publish to the dispatch index with only manifest+iface written; the
      \* grant/sig/types land in RFinish, so the handler is dispatch-visible without its grant.
      tree[self] := {"manifest", "iface"} || disp := disp \cup {self} ||
      rphase[self] := "registering";
    end if;
  RWriteSeq:
    \* The four non-committing facets, ONE PER TRANSITION and in ANY ORDER — the nondeterministic
    \* `with` is what makes this a real interleaving rather than a fixed sequence. The handler is
    \* NOT in `disp` throughout, which is the discipline the invariants rest on.
    while rphase[self] = "writing" /\ tree[self] # PRECOMMIT do
      with f \in PRECOMMIT \ tree[self] do
        tree[self] := tree[self] \cup {f};
      end with;
    end while;
  RCommit:
    \* §6.2/§6.6 THE COMMIT POINT: the final write and the index publish are atomic w.r.t.
    \* dispatch. This single step is what makes RegisterAllOrNothing and IndexMatchesTree true;
    \* split it and both fail, which is the RegisterAtomicBug control one branch up.
    if rphase[self] = "writing" then
      tree[self] := FACETS || disp := disp \cup {self} || rphase[self] := "live";
    end if;
  RFinish:
    if rphase[self] = "registering" then
      tree[self] := FACETS || rphase[self] := "live";   \* the late grant/sig/types writes land
    end if;
  RUnreg:
    \* §6.2 unregister unbinds manifest, interface and grant and removes no signature; atomic
    \* w.r.t. dispatch (mirror of register).
    if rphase[self] = "live" then
      if WedgeReg then
        rphase[self] := "wedged";   \* LIVENESS NEG CONTROL: stuck live, never settles (still coherent)
      elsif Atomic /\ SequencedWrites then
        \* §6.2 DECOMMIT — the exact mirror of RCommit. Leaving the dispatch index and dropping
        \* the commit facet are one atomic step; only after that do the remaining facets go, one
        \* per transition. Teardown is where the stale-POSITIVE hazard lives (dispatch a handler
        \* whose grant is already gone), so the order is the opposite of registration's.
        tree[self] := PRECOMMIT || disp := disp \ {self} || rphase[self] := "unwriting";
      elsif Atomic then
        with r \in Residues do
          tree[self] := r || disp := disp \ {self} || rphase[self] := "gone";
        end with;
      else
        \* NEG CONTROL: drop the grant first but leave the handler dispatch-visible -> stale-positive.
        tree[self] := tree[self] \ EarlyDrop || rphase[self] := "unregistering";
      end if;
    end if;
  RUnwriteSeq:
    \* Remove the facets unregister unbinds, one per transition, any order — already out of the
    \* index. "types" may go or stay (the text is silent); "sig" stays (§6.2, 0.8.3.31) unless
    \* the ReverseAllFive control is on. The loop ends when nothing in MustGo remains.
    while rphase[self] = "unwriting" /\ tree[self] \cap MustGo # {} do
      with f \in tree[self] \cap MayGo do
        tree[self] := tree[self] \ {f};
      end with;
    end while;
  RSettle:
    if rphase[self] = "unwriting" then
      rphase[self] := "gone";
    end if;
  RUFinish:
    if rphase[self] = "unregistering" then
      with r \in Residues do
        tree[self] := r || disp := disp \ {self} || rphase[self] := "gone";
      end with;
    end if;
end process;

end algorithm; *)
\* BEGIN TRANSLATION
\* (Hand-maintained to match the algorithm above at the 0.8.3.39 re-transcription; the pcal
\* checksum is omitted rather than left stale. `make translate SPEC=Register` regenerates it.)
VARIABLES pc, tree, disp, rphase

(* define statement *)
Settled(h)       == rphase[h] \in {"init", "live", "gone", "refused", "wedged"}
NoPartialResidue == \A h \in Handlers :
                      /\ rphase[h] \in {"live", "wedged"} => tree[h] = FACETS
                      /\ rphase[h] \in {"init", "refused"} => tree[h] = {}
                      /\ rphase[h] = "gone" => tree[h] \cap UNBOUND = {}



RegisterAllOrNothing == \A h \in disp : Live(tree[h])




IndexMatchesTree == disp = {h \in Handlers : Live(tree[h])}






WitnessTreePartial == \A h \in Handlers :
                        rphase[h] = "writing" => tree[h] \in {{}, PRECOMMIT}




NoUnauthorizedInstall == \A h \in Handlers : "manifest" \in tree[h] => h \in Covered



UnregisterKeepsSig == \A h \in Handlers : rphase[h] = "gone" => "sig" \in tree[h]


vars == << pc, tree, disp, rphase >>

ProcSet == (Handlers)

Init == (* Global variables *)
        /\ tree = [h \in Handlers |-> {}]
        /\ disp = {}
        /\ rphase = [h \in Handlers |-> "init"]
        /\ pc = [self \in ProcSet |-> "RReg"]

RReg(self) == /\ pc[self] = "RReg"
              /\ IF CheckAuthz /\ self \notin Covered
                    THEN /\ rphase' = [rphase EXCEPT ![self] = "refused"]
                         /\ UNCHANGED << tree, disp >>
                    ELSE /\ IF Atomic /\ SequencedWrites
                               THEN /\ rphase' = [rphase EXCEPT ![self] = "writing"]
                                    /\ UNCHANGED << tree, disp >>
                               ELSE /\ IF Atomic
                                          THEN /\ /\ disp' = (disp \cup {self})
                                                  /\ rphase' = [rphase EXCEPT ![self] = "live"]
                                                  /\ tree' = [tree EXCEPT ![self] = FACETS]
                                          ELSE /\ /\ disp' = (disp \cup {self})
                                                  /\ rphase' = [rphase EXCEPT ![self] = "registering"]
                                                  /\ tree' = [tree EXCEPT ![self] = {"manifest", "iface"}]
              /\ pc' = [pc EXCEPT ![self] = "RWriteSeq"]

RWriteSeq(self) == /\ pc[self] = "RWriteSeq"
                   /\ IF rphase[self] = "writing" /\ tree[self] # PRECOMMIT
                         THEN /\ \E f \in PRECOMMIT \ tree[self]:
                                   tree' = [tree EXCEPT ![self] = tree[self] \cup {f}]
                              /\ pc' = [pc EXCEPT ![self] = "RWriteSeq"]
                         ELSE /\ pc' = [pc EXCEPT ![self] = "RCommit"]
                              /\ tree' = tree
                   /\ UNCHANGED << disp, rphase >>

RCommit(self) == /\ pc[self] = "RCommit"
                 /\ IF rphase[self] = "writing"
                       THEN /\ /\ disp' = (disp \cup {self})
                               /\ rphase' = [rphase EXCEPT ![self] = "live"]
                               /\ tree' = [tree EXCEPT ![self] = FACETS]
                       ELSE /\ TRUE
                            /\ UNCHANGED << tree, disp, rphase >>
                 /\ pc' = [pc EXCEPT ![self] = "RFinish"]

RFinish(self) == /\ pc[self] = "RFinish"
                 /\ IF rphase[self] = "registering"
                       THEN /\ /\ rphase' = [rphase EXCEPT ![self] = "live"]
                               /\ tree' = [tree EXCEPT ![self] = FACETS]
                       ELSE /\ TRUE
                            /\ UNCHANGED << tree, rphase >>
                 /\ pc' = [pc EXCEPT ![self] = "RUnreg"]
                 /\ disp' = disp

RUnreg(self) == /\ pc[self] = "RUnreg"
                /\ IF rphase[self] = "live"
                      THEN /\ IF WedgeReg
                                 THEN /\ rphase' = [rphase EXCEPT ![self] = "wedged"]
                                      /\ UNCHANGED << tree, disp >>
                                 ELSE /\ IF Atomic /\ SequencedWrites
                                            THEN /\ /\ disp' = disp \ {self}
                                                    /\ rphase' = [rphase EXCEPT ![self] = "unwriting"]
                                                    /\ tree' = [tree EXCEPT ![self] = PRECOMMIT]
                                            ELSE /\ IF Atomic
                                                       THEN /\ \E r \in Residues:
                                                                 /\ disp' = disp \ {self}
                                                                 /\ rphase' = [rphase EXCEPT ![self] = "gone"]
                                                                 /\ tree' = [tree EXCEPT ![self] = r]
                                                       ELSE /\ /\ rphase' = [rphase EXCEPT ![self] = "unregistering"]
                                                               /\ tree' = [tree EXCEPT ![self] = tree[self] \ EarlyDrop]
                                                            /\ disp' = disp
                      ELSE /\ TRUE
                           /\ UNCHANGED << tree, disp, rphase >>
                /\ pc' = [pc EXCEPT ![self] = "RUnwriteSeq"]

RUnwriteSeq(self) == /\ pc[self] = "RUnwriteSeq"
                     /\ IF rphase[self] = "unwriting" /\ tree[self] \cap MustGo # {}
                           THEN /\ \E f \in tree[self] \cap MayGo:
                                     tree' = [tree EXCEPT ![self] = tree[self] \ {f}]
                                /\ pc' = [pc EXCEPT ![self] = "RUnwriteSeq"]
                           ELSE /\ pc' = [pc EXCEPT ![self] = "RSettle"]
                                /\ tree' = tree
                     /\ UNCHANGED << disp, rphase >>

RSettle(self) == /\ pc[self] = "RSettle"
                 /\ IF rphase[self] = "unwriting"
                       THEN /\ rphase' = [rphase EXCEPT ![self] = "gone"]
                       ELSE /\ TRUE
                            /\ UNCHANGED rphase
                 /\ pc' = [pc EXCEPT ![self] = "RUFinish"]
                 /\ UNCHANGED << tree, disp >>

RUFinish(self) == /\ pc[self] = "RUFinish"
                  /\ IF rphase[self] = "unregistering"
                        THEN /\ \E r \in Residues:
                                  /\ disp' = disp \ {self}
                                  /\ rphase' = [rphase EXCEPT ![self] = "gone"]
                                  /\ tree' = [tree EXCEPT ![self] = r]
                        ELSE /\ TRUE
                             /\ UNCHANGED << tree, disp, rphase >>
                  /\ pc' = [pc EXCEPT ![self] = "Done"]

reg(self) == RReg(self) \/ RWriteSeq(self) \/ RCommit(self)
                \/ RFinish(self) \/ RUnreg(self) \/ RUnwriteSeq(self)
                \/ RSettle(self) \/ RUFinish(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Handlers: reg(self))
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in Handlers : WF_vars(reg(self))

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

\* ===== Liveness (checked as PROPERTY; needs the WF supplied by `fair process`) =====

\* §6.2: every registration settles — concurrent register/unregister-vs-dispatch makes
\* progress; no registrar wedges. Each handler reaches a terminal outcome (torn down, or
\* refused by the authorization check) rather than hanging mid-lifecycle.
RegisterSettles == \A h \in Handlers : <>(rphase[h] \in {"gone", "refused"})

\* NON-VACUITY WITNESS (PROPERTIES.md §C.4 / RegisterWitness.cfg). TLC has no ProVerif-style
\* reachability query, so a witness is expressed as an invariant that MUST BE VIOLATED. A
\* violation is the PASS condition: it exhibits a reachable state in which
\* a handler was actually REGISTERED and is live in the tree — so the §6.1 atomicity and
\* index-coherence results are not vacuously true of a peer with no handlers.
\* Checking it GREEN would mean the interesting state is unreachable — i.e. the results above
\* hold of an inert model. Expected verdict: VIOLATION.
WitnessHandlerLive == ~(\E h \in Handlers : Live(tree[h]))

\* NON-VACUITY WITNESS for §6.2's "no additional constraint on the `system/*` prefix"
\* (RegisterSysWitness.cfg). MUST BE VIOLATED: the violation is a covered registration at the
\* system path that went LIVE. A green would mean the system path is still unreachable — i.e.
\* the withdrawn rule is still in the model under another name.
WitnessSysNotLive == ~Live(tree["hSys"])

\* NON-VACUITY WITNESS for the refusal path (RegisterRefusedWitness.cfg). MUST BE VIOLATED
\* under a `Covered` that omits a handler: the violation is a registration the authorization
\* check actually refused, so `NoUnauthorizedInstall` green under the same Covered
\* (RegisterAuthz.cfg) is not true merely because no uncovered registration was attempted.
WitnessNothingRefused == \A h \in Handlers : rphase[h] # "refused"
====
