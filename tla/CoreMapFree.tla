---- MODULE CoreMapFree ----
\* ══════════════════════════════════════════════════════════════════════════════════════
\* TRACK PIN: v0.8.4.13 (spec-data/MODELING-PIN)
\* ══════════════════════════════════════════════════════════════════════════════════════
\* ⛔ BEFORE THE 0.8.4 PIN MOVE THIS MODULE DID NOT TRANSCRIBE THE TRACK PIN (then `v0.8.2`). It classifies tla/ConnCodes.tla's and
\* tla/Store.tla's invariants — statements about spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md —
\* under tla/RefMap.tla, with which it moves (subject `core-refinement`). It was declared in
\* `TRACKS.toml` under `[track.core.model_pins]` until the move, gated by `make trackcheck`.
\* ══════════════════════════════════════════════════════════════════════════════════════
\* T4, HALF TWO — the classifier. This module answers the only question that makes the
\* refinement result worth anything: for each component invariant that holds under the
\* mapping, is it true BECAUSE OF CORE, or true because the mapping made it true?
\*
\* THE METHOD. Core's reachable states are a subset of its type-correct ones. So:
\*
\*   * if a mapped component invariant is violated by SOME type-correct valuation, then the
\*     mapping does not force it, and its holding over Core's REACHABLE states is a fact
\*     about Core's behaviour. Call it CARRIED.
\*   * if it holds over EVERY type-correct valuation, it is a tautology of the mapping. Core
\*     could do anything at all and it would still be green. Call it MANUFACTURED.
\*
\* This module has the same variables the mapping reads, an `Init` that admits every
\* type-correct valuation of them, and `Next == UNCHANGED vars`. TLC therefore checks each
\* invariant against the FULL type space and nothing else. There is no behaviour here on
\* purpose — this is a question about the mapping, not about a protocol.
\*
\* HOW EACH VERDICT IS GRADED (D13). A run here asserts nothing by its exit status, exactly
\* as everywhere else in this repo: a CARRIED row is a cfg whose invariant TLC must REPORT
\* AS VIOLATED, and a MANUFACTURED row is a cfg whose invariant TLC must report as holding.
\* The two are opposite verdicts on the same kind of object, so each cfg declares which it
\* expects and `tla/Makefile` grades it (TLC_NEG for the carried rows, since "must be
\* violated" is the negative-control grader; TLC_GREEN for the manufactured ones).
\*
\* THE INVERSION IS DELIBERATE AND IS THE POINT. Here a VIOLATION is the good news: it means
\* the composed model is really carrying the component's property. A clean green means the
\* mapping is doing the work and Core is not. Anyone reading these rows in the gate table
\* should read them that way round, and the cfg comments say so individually.
\*
\* WHY NOT JUST READ THE MAPPING AND REASON ABOUT IT. Because that is what was done for
\* `StoreBounded` for two releases, and for the first draft of the Spin failure-signature
\* check, and for the delta witness that fired on the wrong state. D15's corollary: teeth-test
\* a gate rather than reasoning about it. Every classification below is a run.
EXTENDS Naturals, FiniteSets, RefMap

CONSTANT N
Peers == 1..N

\* Only the Core variables the mapping actually READS are free here. Adding the rest would
\* multiply the state space by a large factor to no purpose: an invariant's classification
\* cannot depend on a variable the mapping never looks at.
VARIABLES conn, cstate, store

vars == << conn, cstate, store >>

\* Every type-correct valuation, from Core.tla's own declarations:
\*   conn   = [p \in Peers |-> "new"]   with "established" reachable via the link process
\*   cstate = [p \in Peers |-> "init"]  with "sent" / "done" reachable via the client process
\*   store  = [p \in Peers |-> {}]      with {"k"} reachable via the server's handler write
Init ==
  /\ conn   \in [Peers -> {"new", "established"}]
  /\ cstate \in [Peers -> {"init", "sent", "done"}]
  /\ store  \in [Peers -> SUBSET {"k"}]

Next == UNCHANGED vars

Spec == Init /\ [][Next]_vars

TypeOK ==
  /\ conn   \in [Peers -> {"new", "established"}]
  /\ cstate \in [Peers -> {"init", "sent", "done"}]
  /\ store  \in [Peers -> SUBSET {"k"}]

\* ============================================================================
\* The component modules, under the mapping, per peer
\* ============================================================================
\* RefPeer is which peer's projection is under test. The mapping is per-connection because
\* Conn models ONE responder's connection; Core runs N of them on a ring. Checking peer 1 is
\* sufficient and the models are symmetric in it. (At v0.8.2 the CoreRefines rows in Core.tla
\* checked the one carried invariant across ALL peers; at v0.8.3.39 nothing is carried.)
CONSTANT RefPeer

CONNCODES == INSTANCE ConnCodes WITH
  \* The conformant responder: every ConnCodes control constant at its CORRECT value, as in
  \* tla/ConnCodes.cfg. A control value here would classify a defect, not the mapping.
  RefusalMode        <- "coded",
  EcfOnFraming       <- FALSE,
  CodedBeforeFirst   <- FALSE,
  AnswerResponseRoot <- FALSE,
  MapOrder           <- FALSE,
  RequestOnBoundary  <- FALSE,
  CloseInFlight      <- FALSE,
  BoundsAnswered     <- FALSE,   \* 0.8.4: the conformant pre-establishment carve-out
  Text               <- "42A",     \* the pin's text: 0.8.4 as released, -42-A folded in
  PipeAnswered       <- TRUE,    \* §4.11's scope-sentence reading, as in tla/ConnCodes.cfg
  MaxFails           <- 2,
  frm                <- MapCCFrame(conn[RefPeer]),
  pick               <- MapCCPick,
  closes             <- MapCCCloses,
  seen               <- MapCCSeen

STORE == INSTANCE Store WITH
  NReq            <- 1,
  MaxPending      <- 2,
  MaxStore        <- 2,
  Serialize       <- TRUE,
  Admit           <- TRUE,
  SilentDrop      <- FALSE,
  SyncRefs        <- TRUE,
  pc              <- MapStorePc,
  store           <- MapStoreSet(store[RefPeer]),
  rc              <- MapRc,
  holders         <- MapHolders,
  writers         <- MapWriters,
  pending         <- MapPending,
  rstate          <- MapRstate,
  payload         <- MapPayload,
  depth           <- MapDepth,
  wrote           <- MapWrote,
  \* `tmp` is a PlusCal scratch variable the translation emits for Store's `with` binding.
  \* No invariant mentions it; substituted only because INSTANCE requires every variable.
  tmp             <- 0

\* ============================================================================
\* The classification obligations — one cfg each, each with a DECLARED verdict
\* ============================================================================
\* ConnCodes (§4.11, v0.8.3.39). Expected: 0 carried, 10 manufactured — and the reason is
\* STRUCTURAL, so it is stated before the runs and then checked by them. ConnCodes' state is one
\* inbound frame and its invariants hold for EVERY well-formed frame under the conformant
\* constants (its own HONESTY note: "The code assignment is a function of the constants").
\* No responder history enters any of them, so no mapping of ANY composed model can make one
\* carried — and under this mapping, where Core's frame fails nothing, each one's premise
\* (`Refused(frm)` or `Coded(frm)`) is false besides.
\*
\* At v0.8.2 this block classified Conn instead: DispatchedImpliesEstablished CARRIED,
\* TokenBounded and NoEstablishWithoutNonce MANUFACTURED. Archived with its cfgs in
\* docs/archive/models/t4-conn/ — retired with the mechanism (0.8.3.26), not retracted.

\* EXPECT HELD — but NOT a classification. The mapping lands inside ConnCodes' own type: every
\* mapped frame is in ConnCodes' `Frames` (WellFormed). If this failed, every verdict below
\* would be about frames ConnCodes never admits, so it is the precondition of reading them.
FreeCCTypeOK       == CONNCODES!TypeOK

\* EXPECT VIOLATED — TEETH, NOT A CLASSIFICATION. The one mapped field with content really
\* varies with Core's state: a type-correct valuation with conn[RefPeer] = "new" has the mapped
\* frame in "preEst". Without this row, a mapping that sent `frm` to one constant frame would
\* produce the identical ten MANUFACTURED greens for a worse reason.
\* (SANY does not export an INSTANCE's substituted VARIABLE as `CONNCODES!frm`, so the row reads
\* the expression `frm` is bound to.)
FreeCCPhaseVaries  == MapCCFrame(conn[RefPeer]).phase = "est"

\* EXPECT HELD -> MANUFACTURED, all ten. Premise false under the mapping (fails = {}), and
\* true of every frame in any case (the structural note above).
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

\* Store (§4.8-4.10). Expected: 0 carried, 3 manufactured — every one of Store's invariants
\* rests on state Core does not have. Core's own header already names these as structural
\* exclusions; these runs are what turn that disclosure into a measurement.

\* EXPECT HELD -> MANUFACTURED. MapWriters is the constant 0.
FreeStoreRaceFree   == STORE!StoreRaceFree

\* EXPECT HELD -> MANUFACTURED. MapHolders is constantly empty, so the use-after-free
\* predicate's consequent is unconditionally true. This is §4.8's RT-13a refcount clause,
\* and the composed model cannot express it.
FreeStoreUAF        == STORE!NoUseAfterFree

\* EXPECT HELD -> MANUFACTURED. MapPending is 0 <= 2, and MapStoreSet has range
\* {{}, {"k1"}} so its cardinality is 0 or 1 against a bound of 2. This is the SAME shape as
\* the vacuous `StoreBounded` Core.tla removed — which is the corroboration that matters:
\* the classifier independently rediscovers a vacuity this repo had already found by hand.
FreeStoreBounded    == STORE!ResourceBounded

\* EXPECT HELD -> MANUFACTURED. MapWrote is constantly FALSE and MapPayload / MapDepth are
\* constantly "ok", so all three conjuncts are vacuously satisfied.
FreeStoreReject     == STORE!CleanReject
====
