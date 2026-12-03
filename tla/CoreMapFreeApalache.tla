---- MODULE CoreMapFreeApalache ----
\* ══════════════════════════════════════════════════════════════════════════════════════
\* TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
\* ══════════════════════════════════════════════════════════════════════════════════════
\* ⛔ BEFORE THE 0.8.4 PIN MOVE THIS MODULE DID NOT TRANSCRIBE THE TRACK PIN (then `v0.8.2`). It classifies tla/ConnCodes.tla's and
\* tla/Store.tla's invariants — statements about spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md —
\* under tla/RefMap.tla, with which it moves (subject `core-refinement`). It was declared in
\* `TRACKS.toml` under `[track.core.model_pins]` until the move, gated by `make trackcheck`.
\* ══════════════════════════════════════════════════════════════════════════════════════
\* Apalache (SMT) second engine for tla/CoreMapFree.tla — T4's CLASSIFIER, not a protocol
\* model. Read CoreMapFree.tla's header first: the method (CARRIED vs MANUFACTURED), the
\* deliberate inversion (a VIOLATION is the good news there), and why every classification is
\* a run rather than an argument. None of it is restated here.
\*
\* WHAT A SECOND ENGINE BUYS, AND WHAT IT DOES NOT. TLC enumerates the type space of Core's
\* three mapped variables and checks each mapped invariant at every point; Apalache answers
\* one SMT query per invariant over the same space. Independent METHOD, same mapping text —
\* tla/RefMap.tla is EXTENDed unchanged, exactly as CoreMapFree.tla EXTENDs it, so the two
\* engines cannot disagree about the mapping because there is only one copy of it. What this
\* corroborates is the CLASSIFICATION (that each verdict is what the engine reports), not the
\* protocol: a misreading of §4.11 or §4.8-4.10 shared by the component modules survives both,
\* and a mapping that is itself unfaithful to Core survives both. That is the 5th wall
\* (../docs/ASSURANCE-MAP.md) and no engine moves it.
\*
\* SHAPE. A length-0 enumeration port (APALACHE_ENUM_GREEN / APALACHE_ENUM_NEG): `Next` is
\* `UNCHANGED vars`, `Init` admits every type-correct valuation, and every claim is settled at
\* `--length=0`. ConstInitOK fixes N = 2, RefPeer = 1, the values every CoreMapFree*.cfg sets.
\*
\* NON-VACUITY. An enumeration module's `Init` that admits NO state makes every green in the
\* file hold vacuously, and Apalache prints the same OK for that. `FreeCCPhaseVaries` is the
\* row that rules it out here: it MUST be violated, which exhibits a state, so `Init` is
\* satisfiable — the same job AttestRevokeApalache's witnesses carry. It is also, exactly as in
\* the TLC twin, the teeth that the mapped frame really varies with Core's `conn`.
\*
\* ══════════════════════════════════════════════════════════════════════════════════════
\* WHERE EACH MAPPED INVARIANT'S TEXT COMES FROM — the whole point of T4, so stated per source
\* ══════════════════════════════════════════════════════════════════════════════════════
\* T4's claim is that the invariant asserted under the mapping is the COMPONENT'S OWN text, not
\* a paraphrase of it. The TLC twin gets that by INSTANCEing ConnCodes.tla and Store.tla. Those
\* two modules cannot be INSTANCEd here as they stand: they carry no @type annotations, and
\* their unused operators become ill-typed under RefMap's substitutions (Store's `pc[self]`
\* indexes a Str-domained MapStorePc with an Int, and `tmp <- 0` meets `[tmp EXCEPT ...]`),
\* which Apalache's type checker rejects even though TLC never evaluates them. So:
\*
\*   ConnCodes — INSTANCE of tla/ConnCodesApalache.tla, the `conncodes` subject's own
\*     Apalache port. All ten classified invariants and TypeOK exist there UNDER THE SAME NAMES,
\*     and that module's text is the reading `docs/CORROBORATION.md` already credits to the
\*     conncodes subject's second engine. What differs from ConnCodes.tla is that port's own
\*     encoding (frame split into five variables, CASE as IF-ladders, no |fails| bound, no
\*     `seen`), each commented in that file; nothing is re-transcribed here.
\*
\*   Store — SPLIT, because Store's Apalache port only half-matches:
\*     NoUseAfterFree, ResourceBounded — INSTANCE of tla/StoreApalache.tla. Same names, and
\*       the same formula as Store.tla's define block (ResourceBounded is written there as a
\*       bulleted conjunction, here inline; nothing else differs).
\*     StoreRaceFree — INLINED from tla/Store.tla. StoreApalache's StoreRaceFree is
\*       `Cardinality(Writing) <= 1` over `rstate`, a DIFFERENT text over a variable RefMap
\*       does not map; Store.tla's is `writers <= 1`, which RefMap does map (MapWriters).
\*       Instancing the port would classify a different predicate under the same name.
\*     CleanReject — INLINED from tla/Store.tla. StoreApalache has no CleanReject at all (it
\*       has no `payload` / `depth` / `wrote`).
\*   Each inlined body is Store.tla's define-block text BYTE FOR BYTE; only the head changes,
\*   from a nullary operator over Store's variables to an operator taking exactly those
\*   variables as parameters, named as Store names them. The INSTANCE substitution is then the
\*   application, with RefMap's operators as arguments — the same substitution the TLC twin's
\*   `STORE == INSTANCE Store WITH ...` makes. Neither inlined invariant reads Store's `store`,
\*   which is why the split falls where it does: a parameter named `store` would collide with
\*   Core's `store` variable in this module, and the two that read it are the instanced ones.
\*
\* ══════════════════════════════════════════════════════════════════════════════════════
\* D11 — WHAT IS IN THIS MODULE AND WHAT IS ABSTRACTED AWAY
\* ══════════════════════════════════════════════════════════════════════════════════════
\*   IN:   Core's three mapped variables `conn`, `cstate`, `store`, over EVERY type-correct
\*         valuation from Core.tla's declarations; RefMap's mapping, unchanged; the sixteen
\*         classification rows of CoreMapFree.tla, under the same Free* names.
\*   OUT:  Core's REACHABLE states, by construction — this is a question about the mapping;
\*         every Core variable the mapping does not read (CoreMapFree.tla's own note: an
\*         invariant's classification cannot depend on a variable the mapping never reads);
\*         any behaviour (Next stutters); peers other than RefPeer (the models are symmetric
\*         in it, as in the TLC twin); `cstate` is free but RefMap reads none of it, so it
\*         rides along only to keep the variable set identical to the TLC twin's.
\*   OUT, FROM THE COMPONENTS: ConnCodes' MaxFails bound and witness counter `seen` (absent
\*         from ConnCodesApalache; under this mapping fails = {} and |{}| = 0, so the bound
\*         would be vacuous anyway); Store's pc / rc / tmp and its transition system (only
\*         its invariants are classified, and none of the four reads pc, rc or tmp).
\*   NOT CHECKED HERE: that ConnCodesApalache and StoreApalache are faithful to their TLC
\*         twins. That is the conncodes and store subjects' cross-engine claim, not this one's.
\*
\* ENCODING REWRITES, each also commented at its site:
\*   (1) `SUBSET {"k"}` in Init / TypeOK is written as its explicit value `{{}, {"k"}}`.
\*   (2) ConnCodes' single record variable `frm` is five instance substitutions, one per field
\*       of RefMap's MapCCFrame — because ConnCodesApalache splits the frame into five state
\*       variables. MapCCFrame itself is read unchanged.
\*   (3) StoreApalache's `tmp` is Int -> Int; RefMap maps no `tmp` (the TLC twin substitutes
\*       the scalar 0), so it is given the constant function [r \in {1} |-> 0]. No classified
\*       invariant reads it.
\* No RECURSIVE, no CHOOSE, no SUBSET over a symbolic set.
EXTENDS Integers, FiniteSets, RefMap

CONSTANTS
  \* @type: Int;
  N,
  \* RefPeer is which peer's projection is under test (CoreMapFree.tla, same constant).
  \* @type: Int;
  RefPeer

Peers == 1..N

\* Only the Core variables the mapping actually READS are free here (CoreMapFree.tla's note).
VARIABLES
  \* @type: Int -> Str;
  conn,
  \* @type: Int -> Str;
  cstate,
  \* @type: Int -> Set(Str);
  store

vars == << conn, cstate, store >>

\* Every type-correct valuation, from Core.tla's own declarations (as CoreMapFree.tla).
\* REWRITE (1): `SUBSET {"k"}` -> `{{}, {"k"}}`, its value, so the function-set codomain is a
\* finite literal set of sets and no powerset is constructed. Same set; nothing else differs.
Init ==
  /\ conn   \in [Peers -> {"new", "established"}]
  /\ cstate \in [Peers -> {"init", "sent", "done"}]
  /\ store  \in [Peers -> {{}, {"k"}}]

Next == UNCHANGED vars

Spec == Init /\ [][Next]_vars

\* REWRITE (1) again, for the same reason.
TypeOK ==
  /\ conn   \in [Peers -> {"new", "established"}]
  /\ cstate \in [Peers -> {"init", "sent", "done"}]
  /\ store  \in [Peers -> {{}, {"k"}}]

\* ============================================================================
\* The component modules, under the mapping, per peer
\* ============================================================================
CONNCODES == INSTANCE ConnCodesApalache WITH
  \* The conformant responder: every control constant at its CORRECT value, as in
  \* ConnCodesApalache's ConstInitOK and the TLC twin's substitution. MaxFails has no
  \* counterpart in the port (see its header), so it is not substituted.
  RefusalMode        <- "coded",
  EcfOnFraming       <- FALSE,
  CodedBeforeFirst   <- FALSE,
  AnswerResponseRoot <- FALSE,
  MapOrder           <- FALSE,
  RequestOnBoundary  <- FALSE,
  CloseInFlight      <- FALSE,
  BoundsAnswered     <- FALSE,   \* 0.8.4: the conformant pre-establishment carve-out
  PipeAnswered       <- TRUE,    \* §4.11's scope-sentence reading, as in tla/ConnCodes.cfg
  Text               <- "landed",  \* the pinned v0.8.4 text, as in tla/CoreMapFree.tla (no -42-A overlay)
  \* REWRITE (2): the TLC twin substitutes `frm <- MapCCFrame(conn[RefPeer])`. The port has
  \* no `frm`; it has the frame's five fields as variables, so each is the same field of the
  \* same RefMap record. `seen <- MapCCSeen` has no counterpart (the port has no `seen`).
  phase              <- MapCCFrame(conn[RefPeer]).phase,
  kind               <- MapCCFrame(conn[RefPeer]).kind,
  fails              <- MapCCFrame(conn[RefPeer]).fails,
  whole              <- MapCCFrame(conn[RefPeer]).whole,
  inFlight           <- MapCCFrame(conn[RefPeer]).inFlight,
  pick               <- MapCCPick,
  closes             <- MapCCCloses

\* StoreApalache carries NoUseAfterFree and ResourceBounded with Store.tla's text (see the
\* header). The substitutions are the TLC twin's, restricted to the variables the port has.
STORE == INSTANCE StoreApalache WITH
  MaxPending      <- 2,
  MaxStore        <- 2,
  Serialize       <- TRUE,
  Admit           <- TRUE,
  SyncRefs        <- TRUE,
  rstate          <- MapRstate,
  pending         <- MapPending,
  store           <- MapStoreSet(store[RefPeer]),
  rc              <- MapRc,
  holders         <- MapHolders,
  \* REWRITE (3): the port's `tmp` is a per-request function (Int -> Int); the TLC twin's
  \* scalar `tmp <- 0` would not type. Constant, and no classified invariant reads it.
  tmp             <- [r \in {1} |-> 0]

\* ----------------------------------------------------------------------------
\* Store.tla's define block, INLINED for the two invariants StoreApalache does not carry as
\* Store.tla states them (see the header). The BODIES are tla/Store.tla's translation-block
\* text verbatim; the heads take Store's own variables as parameters. The constants the
\* bodies read are Store.tla's, at the TLC twin's substitution (NReq <- 1).
\* ----------------------------------------------------------------------------
NReq == 1
\* Store.tla: `Reqs == 1..NReq`, verbatim.
Reqs == 1..NReq

\* Store.tla's StoreRaceFree, body verbatim. (NOT StoreApalache's, which is a different text
\* over `rstate`; see the header.)
\* @type: Int => Bool;
StoreRaceFree(writers) == writers <= 1

\* Store.tla's CleanReject, body verbatim.
\* @type: (Int -> Str, Int -> Str, Int -> Str, Int -> Bool) => Bool;
CleanReject(rstate, payload, depth, wrote) ==
  /\ \A r \in Reqs : wrote[r] => rstate[r] \in {"writing", "responded"}
  /\ \A r \in Reqs : (payload[r] = "over") => rstate[r] \in {"new", "rej413"}
  /\ \A r \in Reqs : (payload[r] = "ok" /\ depth[r] = "over")
                        => rstate[r] \in {"new", "rej400"}

\* ============================================================================
\* The classification obligations — same names and same expected verdicts as CoreMapFree.tla
\* ============================================================================
\* ConnCodes (§4.11, v0.8.3.39). Expected: 0 carried, 10 manufactured — structurally, for the
\* reason CoreMapFree.tla states before its runs.

\* EXPECT HELD — the precondition, not a classification. The port's TypeOK includes
\* WellFormed, PickChoices and CloseChoices, so it is STRONGER than ConnCodes.tla's TypeOK
\* (which states membership in Frames, which is WellFormed plus the |fails| bound) — a mapped
\* frame that held here and failed there would need |{}| > MaxFails, which cannot happen.
FreeCCTypeOK       == CONNCODES!TypeOK

\* EXPECT VIOLATED — TEETH, and this module's non-vacuity witness (header). SANY does
\* not export an INSTANCE's substituted VARIABLE, so the row reads the substitution it is bound
\* to — the same formula as the TLC twin's FreeCCPhaseVaries.
FreeCCPhaseVaries  == MapCCFrame(conn[RefPeer]).phase = "est"

\* EXPECT HELD -> MANUFACTURED, all ten.
FreeCCCoded        == CONNCODES!PreAdmissionRefusalIsCoded
FreeCCNoDrop       == CONNCODES!NoSilentDrop
FreeCCNoBareClose  == CONNCODES!NoBareCloseOnly
FreeCCOutOfScope   == CONNCODES!OutOfScopeIsNoByte
FreeCCRespRoot     == CONNCODES!ResponseRootIsDiscarded
FreeCCCodeMatches  == CONNCODES!RefusalCodeMatchesCause
FreeCCCauseMajor   == CONNCODES!CauseMajorOrder
FreeCCFramingNotEcf == CONNCODES!FramingIsNotEcf
FreeCCCarriage     == CONNCODES!RequestCarriage
FreeCCNoCloseInFlight == CONNCODES!NoCloseWithAdmittedInFlight

\* Store (§4.8-4.10). Expected: 0 carried, 4 manufactured.

\* EXPECT HELD -> MANUFACTURED. MapWriters is the constant 0. Store.tla's text, inlined.
FreeStoreRaceFree   == StoreRaceFree(MapWriters)

\* EXPECT HELD -> MANUFACTURED. MapHolders is constantly empty. StoreApalache's instance.
FreeStoreUAF        == STORE!NoUseAfterFree

\* EXPECT HELD -> MANUFACTURED. MapPending is 0, |MapStoreSet(_)| <= 1 against 2.
\* StoreApalache's instance.
FreeStoreBounded    == STORE!ResourceBounded

\* EXPECT HELD -> MANUFACTURED. MapWrote FALSE, MapPayload / MapDepth "ok". Store.tla's
\* text, inlined.
FreeStoreReject     == CleanReject(MapRstate, MapPayload, MapDepth, MapWrote)

\* ----- constant init: the values every CoreMapFree*.cfg sets -----
ConstInitOK == N = 2 /\ RefPeer = 1
====
