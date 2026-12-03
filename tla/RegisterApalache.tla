---- MODULE RegisterApalache ----
\* TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
\*
\* Apalache (SMT) cross-check of the Register module (tla/Register.tla), cross-check #A per
\* docs/HANDOFF-CROSSCHECK.md Track A. A typed HAND-PORT of the §6.2 register/unregister lifecycle
\* data layer — the per-handler tree fullness (empty/partial/full/residue, the five §6.2 writes
\* abstracted) and the lifecycle phase — proving two §6.2 invariants INDUCTIVE.
\*
\* RE-TRANSCRIBED 2026-11-28 to spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md, with tla/Register.tla
\* and spin/register.pml (one subject, one snapshot). What moved, verbatim:
\*   §6.2   "**The protocol places no additional constraint on the `system/*` prefix.**" and
\*          "the standard dispatch capability check on `resource` [ref elided] decides whether
\*          the caller may install a handler at that path."
\*   §6.2   "The `unregister` operation unbinds the manifest, the interface and the grant, and
\*          **removes no signature** (0.8.3.31)."
\* RETIRED: `NoUserAtSystem`, its strengthening `SafeSys`, `Inv`/`IndInit` and the
\* `GuardSystem` constant with its control `ConstInitBug`. The rule they proved inductive was
\* withdrawn at 0.8.2.13, so the proof was of a sentence the spec no longer contains.
\* REPLACED BY: `NoUnauthorizedInstall` — nothing is installed at a path the registrar's
\* capability does not cover — proved inductive with its own strengthening (`InvAuthz` /
\* `IndInitAuthz`) and a control (`ConstInitBugAuthz`) that removes the check.
\*
\* Scope (honest, handoff section 6): Apalache proves NoUnauthorizedInstall and, since 0.8.3-dev,
\* RegisterAllOrNothing: nothing in the §6.6 dispatch index is missing a facet. The full
\* relational coherence invariant (IndexMatchesTree, an EQUALITY between the index and the
\* tree-walk) and `UnregisterKeepsSig` remain TLC/Spin's, corroborated by the independent Spin
\* encoding; a native relational treatment (Alloy) is still the optional Track-C follow-on.
\*
\* ABSTRACTION OF THE FACETS (D11). "partial" is any non-empty, non-full set written by the
\* lifecycle IN FLIGHT; "residue" is what a settled unregistered handler keeps — the signature,
\* and the types or not (the text is silent on them). Neither residue form contains a facet
\* `unregister` unbinds, so "residue" carries no manifest. This port therefore states
\* NoUnauthorizedInstall CONSERVATIVELY: an uncovered handler is never "partial" or "full", which
\* implies tla/Register.tla's "never holds a manifest" and is stronger than it. The
\* ReverseAllFive control (v0.8.2's five-way unregister) is TLC/Spin's only; this port
\* transcribes the 0.8.3.39 unregister and nothing else. Authorization is a predicate, as in
\* tla/Register.tla's D11 (a): `Covered` is the set of paths the registrar's capability covers.
\*
\* WHY RegisterAllOrNothing IS HERE, and was not before 0.8.3-dev. Under the pre-0.8.3
\* collapsed-write model the five §6.2 writes and the index publish were ONE assignment, so the
\* property was near-tautological (../docs/PROPERTIES.md §C.4) — there was no state in which a
\* handler could be indexed and incomplete, so proving it inductive would have proved nothing.
\* Sequenced writes make the incomplete state REACHABLE, which is what turns the invariant into a
\* claim about a DISCIPLINE — the final write and the index publish are one atomic commit — and
\* therefore into something worth proving unbounded.
\*
\* What this buys over TLC: TLC ENUMERATES at the bound; Apalache proves each invariant INDUCTIVE
\* via Z3 (base Init=>Inv, step Inv/\Next=>Inv'), holding for EVERY reachable state. The
\* authorization proof needs a strengthening — an uncovered handler never enters an active
\* lifecycle phase (so the tree-writing transitions stay disabled for it). ConstInitOK leaves
\* hSys UNCOVERED, so the refusal is exercised by the proof rather than assumed away; the neg
\* control (CheckAuthz=FALSE) is caught symbolically where TLC's RegisterAuthzBug is.
EXTENDS Naturals

CONSTANTS
  \* @type: Bool;
  SequencedWrites,
  \* @type: Bool;
  CheckAuthz,    \* TRUE = §6.2 the dispatch capability check on `resource` decides; FALSE = neg control
  \* @type: Set(Str);
  Covered,       \* §6.2: the handler paths the registrar's capability covers
  \* @type: Bool;
  Atomic,        \* TRUE = §6.2 writes + index update atomic; FALSE = incremental (Spin/TLC surface)
  \* @type: Bool;
  WedgeReg       \* FALSE = lifecycle settles; TRUE = liveness neg control (Spin/TLC surface)

\* §6.2 makes the two paths indistinguishable to the protocol ("no additional constraint on the
\* `system/*` prefix"); they differ here only in whether `Covered` contains them.
Handlers == {"hLocal", "hSys"}

\* The registration is refused by the authorization check.
Refused(h) == CheckAuthz /\ h \notin Covered

VARIABLES
  \* @type: Set(Str);
  disp,      \* §6.6 in-memory dispatch index — the set of dispatchable handler paths
  \* @type: Str -> Str;
  tree,      \* §6.1 source of truth: per-handler fullness "empty" | "partial" | "full" | "residue"
  \* @type: Str -> Str;
  rphase     \* lifecycle: init | writing | registering | live | unwriting | unregistering | gone
             \*            | refused | wedged

\* @type: <<Set(Str), Str -> Str, Str -> Str>>;
vars == << disp, tree, rphase >>

Fullness == {"empty", "partial", "full", "residue"}
Phases   == {"init", "registering", "writing", "live", "unregistering", "unwriting", "gone",
             "refused", "wedged"}

\* ----- the authorization invariant (transcribed from Register.tla's define block) -----
\* §6.2 (0.8.2.13): nothing is installed at a path the registrar's capability does not cover.
\* Conservative form — see ABSTRACTION OF THE FACETS above.
NoUnauthorizedInstall == \A h \in Handlers :
  tree[h] \in {"partial", "full"} => h \in Covered

\* ----- type/domain + inductive strengthening -----
\* NoUnauthorizedInstall alone is not inductive (an arbitrary state could have an uncovered
\* handler mid-lifecycle with tree=empty, and the next write step makes it "partial"). The
\* strengthening: under the check, an uncovered handler never leaves {init, refused}, so every
\* tree-writing transition stays disabled for it and its tree stays empty. It is stated
\* unconditionally on CheckAuthz, so under the control it is FALSE of reachable states — which is
\* the point of the control, and is why the control row is a bounded run from Init.
SafeUncovered == \A h \in Handlers :
  h \notin Covered => (rphase[h] \in {"init", "refused"} /\ tree[h] = "empty")

TypeOK ==
  /\ tree \in [Handlers -> Fullness]
  /\ rphase \in [Handlers -> Phases]
  /\ disp \in SUBSET Handlers   \* `\in SUBSET`, not `\subseteq`: Apalache's assignment finder
                                \* needs an assignment form here, since TypeOK is also the IndInit

\* §6.2 all-or-nothing at the dispatch boundary — the property sequenced writes make real.
RegisterAllOrNothing == \A h \in Handlers : h \in disp => tree[h] = "full"

\* The strengthening RegisterAllOrNothing needs to be inductive. Without it an arbitrary typed
\* state could put a handler in `disp` while its phase is mid-write, and the next write step
\* would drop it to "partial" while still indexed — a spurious counterexample about a state no
\* run reaches. Stated as: only a LIVE (or wedged-while-live) handler is ever indexed.
IndexedOnlyWhenLive == \A h \in Handlers :
  h \in disp => rphase[h] \in {"live", "wedged"}

InvAuthz == TypeOK /\ SafeUncovered /\ NoUnauthorizedInstall
InvAoN   == TypeOK /\ IndexedOnlyWhenLive /\ RegisterAllOrNothing

\* ----- transitions (data layer of Register.tla's RReg .. RUFinish) -----
\* DNF (one disjunct per outcome) so Apalache's assignment finder sees tree'/rphase' on each branch.
Init ==
  /\ disp = {}
  /\ tree = [h \in Handlers |-> "empty"]
  /\ rphase = [h \in Handlers |-> "init"]

\* §6.2 register: the dispatch capability check on the install path first, then the writes.
RReg(h) ==
  /\ rphase[h] = "init"
  /\ \/ /\ Refused(h)                                          \* refused — no tree writes
        /\ rphase' = [rphase EXCEPT ![h] = "refused"]
        /\ tree' = tree /\ disp' = disp
     \/ /\ ~Refused(h) /\ Atomic /\ SequencedWrites
        \* §6.2 sequenced: enter the write phase. NOT indexed yet — the publish is the commit.
        /\ rphase' = [rphase EXCEPT ![h] = "writing"]
        /\ tree' = tree /\ disp' = disp
     \/ /\ ~Refused(h) /\ Atomic /\ ~SequencedWrites
        /\ tree' = [tree EXCEPT ![h] = "full"]     \* collapsed publish (five facets + index)
        /\ rphase' = [rphase EXCEPT ![h] = "live"]
        /\ disp' = disp \cup {h}
     \/ /\ ~Refused(h) /\ ~Atomic                               \* NEG CTRL: indexed while partial
        /\ tree' = [tree EXCEPT ![h] = "partial"]
        /\ rphase' = [rphase EXCEPT ![h] = "registering"]
        /\ disp' = disp \cup {h}

\* §6.2 the sequenced write steps: the tree becomes PARTIAL, and stays out of the index.
RWriteSeq(h) ==
  /\ rphase[h] = "writing"
  /\ tree' = [tree EXCEPT ![h] = "partial"]
  /\ rphase' = rphase /\ disp' = disp

\* §6.2/§6.6 THE COMMIT POINT — final write + index publish, atomic. This one step is what
\* makes RegisterAllOrNothing true; splitting it is exactly the ~Atomic branch above.
RCommit(h) ==
  /\ rphase[h] = "writing"
  /\ tree' = [tree EXCEPT ![h] = "full"]
  /\ rphase' = [rphase EXCEPT ![h] = "live"]
  /\ disp' = disp \cup {h}

RFinish(h) ==
  /\ rphase[h] = "registering"
  /\ tree' = [tree EXCEPT ![h] = "full"]
  /\ rphase' = [rphase EXCEPT ![h] = "live"]
  /\ disp' = disp

\* §6.2 unregister: unbinds manifest, interface and grant, removes no signature; atomic w.r.t.
\* dispatch (mirror of register).
RUnreg(h) ==
  /\ rphase[h] = "live"
  /\ \/ /\ WedgeReg                                            \* liveness neg ctrl: never settles
        /\ rphase' = [rphase EXCEPT ![h] = "wedged"]
        /\ tree' = tree /\ disp' = disp
     \/ /\ ~WedgeReg /\ Atomic /\ SequencedWrites          \* DECOMMIT: leave index + drop facet
        /\ tree' = [tree EXCEPT ![h] = "partial"]
        /\ rphase' = [rphase EXCEPT ![h] = "unwriting"]
        /\ disp' = disp \ {h}
     \/ /\ ~WedgeReg /\ Atomic /\ ~SequencedWrites
        /\ tree' = [tree EXCEPT ![h] = "residue"]           \* the signature stays (0.8.3.31)
        /\ rphase' = [rphase EXCEPT ![h] = "gone"]
        /\ disp' = disp \ {h}
     \/ /\ ~WedgeReg /\ ~Atomic                           \* NEG CTRL: stale-positive in the index
        /\ tree' = [tree EXCEPT ![h] = "partial"]
        /\ rphase' = [rphase EXCEPT ![h] = "unregistering"]
        /\ disp' = disp

RUFinish(h) ==
  /\ rphase[h] = "unregistering"
  /\ tree' = [tree EXCEPT ![h] = "residue"]
  /\ rphase' = [rphase EXCEPT ![h] = "gone"]
  /\ disp' = disp \ {h}

\* the sequenced teardown: already out of the index, drop the unbound facets and settle.
RSettle(h) ==
  /\ rphase[h] = "unwriting"
  /\ tree' = [tree EXCEPT ![h] = "residue"]
  /\ rphase' = [rphase EXCEPT ![h] = "gone"]
  /\ disp' = disp

Next ==
  \/ \E h \in Handlers : (RReg(h) \/ RWriteSeq(h) \/ RCommit(h) \/ RFinish(h)
                          \/ RUnreg(h) \/ RSettle(h) \/ RUFinish(h))
  \/ UNCHANGED vars

\* ----- inductive-step init: arbitrary typed state satisfying the (strengthened) invariant -----
IndInitAuthz == TypeOK /\ SafeUncovered /\ NoUnauthorizedInstall
IndInitAoN   == TypeOK /\ IndexedOnlyWhenLive /\ RegisterAllOrNothing

\* ----- constant inits (correct model + the negative controls) -----
\* hSys is UNCOVERED in ConstInitOK: with both covered, NoUnauthorizedInstall would hold of every
\* state and its inductive proof would be vacuous. (§6.2 permits covering it — that positive is
\* TLC's RegisterSysWitness; here the question is whether the refusal is enforced.)
ConstInitOK  == /\ CheckAuthz = TRUE  /\ Covered = {"hLocal"}
                /\ Atomic = TRUE /\ WedgeReg = FALSE /\ SequencedWrites = TRUE
\* NEG CTRL for NoUnauthorizedInstall: the check removed, hSys still uncovered. MUST produce a
\* counterexample (RReg then one RWriteSeq for hSys: two steps).
ConstInitBugAuthz == /\ CheckAuthz = FALSE /\ Covered = {"hLocal"}
                     /\ Atomic = TRUE /\ WedgeReg = FALSE /\ SequencedWrites = TRUE
\* NEG CTRL for RegisterAllOrNothing: split the commit — publish to the index with the tree
\* still partial. MUST produce a counterexample; if it does not, the invariant is vacuous.
ConstInitBugAoN == /\ CheckAuthz = TRUE /\ Covered = {"hLocal"}
                   /\ Atomic = FALSE /\ WedgeReg = FALSE /\ SequencedWrites = TRUE
====
