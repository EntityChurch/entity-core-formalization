---- MODULE ConnCodesApalache ----
\* Apalache (SMT) cross-check of tla/ConnCodes.tla — §4.11 Pre-admission refusals.
\*
\* ══════════════════════════════════════════════════════════════════════════════════════
\* TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
\* ══════════════════════════════════════════════════════════════════════════════════════
\* ⛔ RETARGETED WITH ITS TLC PEER AND spin/conncodes.pml, as one subject.
\* `docs/CORROBORATION.md` credits `conncodes` to three engines; three engines checking three
\* different texts is one reading per snapshot presented as agreement. Transcribes
\* `spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md` §4.11 and nothing else (transcribed at v0.8.3.39;
\* 0.8.4's narrowed pre-establishment scope and the PipeAnswered reading are ConnCodes.tla's
\* "WHAT MOVED AT v0.8.3.41 -> v0.8.4", ported here). The §4.7 half retired
\* with §4.7's rows ("Retired (0.8.3.26): `invalid_nonce` and `connection_sequence_error` …
\* Implementations MUST NOT emit either."); §4.7's refusal order is tla/RefusalOrder.tla's.
\* See ConnCodes.tla's header for the scope, the D11 boundary and every verbatim quote.
\* ══════════════════════════════════════════════════════════════════════════════════════
\*
\* WHAT THIS PORT BUYS. The invariants proved INDUCTIVE rather than bounded: `IndInit /\ Next
\* => Inv'` over every typed state satisfying `Inv`.
\*
\* AND ONE THING TLC DOES NOT: NO CARDINALITY BOUND. ConnCodes.tla bounds |fails| <= MaxFails
\* (= 2) to keep explicit enumeration small; here `fails \in SUBSET Causes` is symbolic and
\* unbounded, so the cause-major order is checked over EVERY failure set, not only pairs.
\* MaxFails therefore has no counterpart here, and neither does the witness counter `seen`:
\* the per-frame shape (every step presents a fresh frame) makes Inv trivially inductive, and
\* the witness is TLC's ConnCodesWitness.cfg.
\*
\* ENCODING. The frame is five state variables rather than a record with a SUBSET-typed field,
\* so Apalache never has to expand a powerset inside a record set. Each operator takes the
\* fields as arguments so Init, Next and the invariants share one transcription. `CASE` is an
\* IF-ladder, as in the previous version of this port.
\*
\* NO STRENGTHENING IS NEEDED: every property is a pointwise statement about the current frame
\* and the responder's answer to it, and Next re-chooses all of them. `make apalache-closure`
\* has nothing to check beyond `Inv` itself — the degenerate-but-honest case of that gate.
\*
\* ══════════════════════════════════════════════════════════════════════════════════════
\* Text = "42A": PROPOSAL-POST-0.8.3.42-A ON THE v0.8.4 TEXT — a draft overlay, no pin moves
\* ══════════════════════════════════════════════════════════════════════════════════════
\* Ported from ConnCodes.tla's `Text = "42A"` overlay, which was written against DRAFT 3. Read
\* here against DRAFT 5 (protocol `dev` @ `9feea9a`). The OBLIGATIONS ARE DRAFT 3's,
\* UNCHANGED: DRAFTs 4 and 5 move no answer this module models — DRAFT 4 states the rule once,
\* in §4.2, and §4.11 now refers to it rather than restating it; DRAFT 5 adds what §4.10(g)
\* counts, the holding bound and the drain, none of which is an input here.
\* DRAFT 5 §2, §4.2's first bullet, replaced whole, verbatim:
\*   "- **Before establishment the responder answers one frame: the session's first
\*   `authenticate`, if it arrives after the responder's first frame and within the size and
\*   nesting-depth bounds (0.8.3.26).** A frame is an `authenticate` when its `uri` and
\*   `operation` say so; a frame whose `uri` or `operation` cannot be read, or is not text, is
\*   not one. **Every other frame before establishment ends the session with no byte:** no
\*   `CLOSE` and no frame is sent, and the transport ends (0.8.3.42). Among them: a frame past
\*   the size bound (§4.10(a), (g)) or the nesting-depth bound (§4.10(d)), whatever the frame,
\*   since both are judged before its `uri` and `operation` can be read; a frame whose root is
\*   an EXECUTE_RESPONSE; any frame received before the responder's first frame; and a frame
\*   that is not an `authenticate`, whatever cause of §4.7 or §4.11 it would also fail. The
\*   `authenticate` the responder refuses — for any §4.7 or §4.11 cause — is answered with
\*   §4.7's coded refusal, then the responder drains and closes; the drain discards what it
\*   reads and holds none of it, so §4.10(g) does not end it: it ends at the initiator's
\*   `CLOSE`, at the transport's end, or at the drain deadline (§4.0). **What is pipelined
\*   behind the `authenticate` is judged after it:** the responder decides the `authenticate`
\*   before it acts on any byte past it, and until then holds no input past the transport
\*   message that carries the `authenticate`'s last byte, which it reads whole, as its binding
\*   requires. If it is accepted, what follows is a frame on the established session, answered
\*   as any frame there is, a size or depth refusal included (§4.11); if it is refused, what
\*   follows is discarded unanswered, never admitted."
\* DRAFT 5 §2, §4.11's scope sentences, replaced with, verbatim:
\*   "This section's coded-frame obligation applies on an established session, and before
\*   establishment to the frame §4.2 answers; §4.2 governs every other frame before
\*   establishment."
\* WHAT IS PORTED (exactly ConnCodes.tla's 42A semantics, nothing re-read into it):
\*   - `Text`. Under "42A" the pipelined arm leaves InScope411: there is no pre-establishment
\*     reading of a pipelined frame any more.
\*   - JPhase: a `pipelined` frame (behind an ACCEPTED `authenticate`) arriving at "preEst" is
\*     JUDGED at "est" ("what follows is a frame on the established session, answered as any
\*     frame there is, a size or depth refusal included"), so a size or depth failure on it is
\*     the session's 413 / 400, not the no-byte close. UnreadablePreEst and the scope are read
\*     at JPhase; the preFirst and response-root arms read the arrival phase, as in TLC.
\*   - PipeAnswered under "42A" is not a reading: it names the RESPONDER. TRUE judges after the
\*     decision; FALSE judges the pipelined frame before it — the read-ahead responder P4
\*     forbids ("decides the `authenticate` before it acts on any byte past it") — and is the
\*     NEGATIVE CONTROL ConstInit42ABugReadAhead (TLC: ConnCodes42AReadAheadBug).
\*   - PipelinedJudgedOnSession and NoByteJudgedBeforeEst, as in ConnCodes.tla, and Inv42A =
\*     Inv plus those two, TextOK and PipelinedPreEstAnswered — the set ConnCodes42A.cfg asserts.
\* With Text = "landed", JPhase is the identity and InScope411 is the pre-overlay formula, so
\* every landed row checks the same formulas it checked before this port.
\* D11 for "42A", as ConnCodes.tla: a pipelined frame never has an admitted request in flight;
\* two pipelined frames, a pipelined frame behind a REFUSED `authenticate`, §4.11's table rows,
\* what §4.10(g) counts, the holding bound and the drain are not modelled. The witness counter
\* is not here (see above); the two Witness42A* operators are reachability witnesses for the
\* overlay's one moved answer (P1-c, P1-d), graded as must-violate rows.
EXTENDS Integers

CONSTANTS
  \* @type: Str;
  RefusalMode,
  \* @type: Bool;
  EcfOnFraming,
  \* @type: Bool;
  CodedBeforeFirst,
  \* @type: Bool;
  AnswerResponseRoot,
  \* @type: Bool;
  MapOrder,
  \* @type: Bool;
  RequestOnBoundary,
  \* @type: Bool;
  CloseInFlight,
  \* @type: Bool;
  BoundsAnswered,
  \* @type: Bool;
  PipeAnswered,
  \* @type: Str;
  Text

VARIABLES
  \* @type: Str;
  phase,
  \* @type: Str;
  kind,
  \* @type: Set(Str);
  fails,
  \* @type: Bool;
  whole,
  \* @type: Bool;
  inFlight,
  \* @type: Str;
  pick,
  \* @type: Bool;
  closes

vars == << phase, kind, fails, whole, inFlight, pick, closes >>

Phases == {"preFirst", "preEst", "est"}
Kinds == {"auth", "pipelined", "other", "responseRoot"}
Causes == {"oversize", "framing", "depth", "nonCanonical", "wrapper", "notEntity",
           "hashMalformed", "hashUnsupported", "rootHash", "includedKey",
           "badRoot", "connectAuth"}
Boundary == Causes \ {"badRoot", "connectAuth"}

\* §4.11 scope: "applies on an established session, and to `authenticate` and what is
\* pipelined behind it" — never to a response (§3.3). The pipelined arm is the READING
\* PipeAnswered names (ConnCodes.tla), and exists only at the pin: under "42A" a pipelined
\* frame is judged at "est" (JPhase) and has no pre-establishment arm.
InScope411(ph, kd) ==
  /\ kd /= "responseRoot"
  /\ \/ ph = "est"
     \/ (ph = "preEst" /\ kd = "auth")
     \/ (ph = "preEst" /\ kd = "pipelined" /\ PipeAnswered /\ Text = "landed")

\* The phase a frame is JUDGED at (ConnCodes.tla's JPhase). -42-A: what is pipelined behind an
\* accepted `authenticate` "is a frame on the established session". At the pin, the arrival
\* phase. Only from "preEst": before the responder's first frame nothing is accepted.
JPhase(ph, kd) ==
  IF Text = "42A" /\ kd = "pipelined" /\ ph = "preEst" /\ PipeAnswered THEN "est" ELSE ph

\* 0.8.4 §4.2: a frame refused before establishment for its size or nesting depth "ends the
\* session with no byte, whatever the frame", and framing with it (ConnCodes.tla, Unreadable).
\* Callers pass the JUDGED phase.
UnreadablePreEst(ph, fs) ==
  ph = "preEst" /\ ("oversize" \in fs \/ "depth" \in fs \/ "framing" \in fs)

InScopeF(ph, kd, fs) ==
  InScope411(JPhase(ph, kd), kd) /\ ~UnreadablePreEst(JPhase(ph, kd), fs)

\* As ConnCodes.tla's WellFormed, without the cardinality bound.
WellFormed(ph, kd, fs, wh, inf) ==
  /\ ("badRoot" \in fs) => (fs = {"badRoot"} /\ kd = "other")
  /\ ("connectAuth" \in fs) => (kd = "auth" /\ ph /= "est")
  /\ ("framing" \in fs) => (fs \subseteq {"oversize", "framing"})
  /\ (~wh) => ("framing" \in fs)
  /\ inf => ph = "est"
  /\ (kd = "pipelined") => ph /= "est"
  /\ (kd = "responseRoot") => (~("oversize" \in fs) /\ ~("framing" \in fs))

TableCode(c) ==
  IF c = "oversize" THEN "payload_too_large"
  ELSE IF c = "nonCanonical" THEN "non_canonical_ecf"
  ELSE IF c = "hashUnsupported" THEN "unsupported_content_hash_format"
  ELSE IF c = "rootHash" THEN "hash_mismatch"
  ELSE IF c = "includedKey" THEN "hash_mismatch"
  ELSE IF c = "connectAuth" THEN "authentication_failed"
  ELSE "invalid_request"

TableStatus(c) ==
  IF c = "oversize" THEN 413
  ELSE IF c = "connectAuth" THEN 401
  ELSE 400

\* §4.11: "size → framing → nesting depth → non-canonical ECF → the closed wrapper → the entity
\* test, over every entity → hash format, over every `content_hash` and every `included` key
\* (0.8.3.42) → the root's binding → the `included` key bindings"; malformed wins within hash format; connectAuth after §4.7's step 7.
FirstCause(fs) ==
  IF "oversize" \in fs THEN "oversize"
  ELSE IF "framing" \in fs THEN "framing"
  ELSE IF "depth" \in fs THEN "depth"
  ELSE IF "nonCanonical" \in fs THEN "nonCanonical"
  ELSE IF "wrapper" \in fs THEN "wrapper"
  ELSE IF "notEntity" \in fs THEN "notEntity"
  ELSE IF "hashMalformed" \in fs THEN "hashMalformed"
  ELSE IF "hashUnsupported" \in fs THEN "hashUnsupported"
  ELSE IF "rootHash" \in fs THEN "rootHash"
  ELSE IF "includedKey" \in fs THEN "includedKey"
  ELSE IF "badRoot" \in fs THEN "badRoot"
  ELSE IF "connectAuth" \in fs THEN "connectAuth"
  ELSE "none"

PickChoices(fs) ==
  IF fs = {} THEN {"none"}
  ELSE IF MapOrder THEN fs
  ELSE {FirstCause(fs)}

RespCode(c) ==
  IF c = "framing" /\ EcfOnFraming THEN "non_canonical_ecf" ELSE TableCode(c)

RespStatus(c) == TableStatus(c)

CarriesRequest(c) == IF RequestOnBoundary THEN TRUE ELSE c = "connectAuth"

Wire(ph, kd, fs) ==
  IF fs = {} THEN "admitted"
  ELSE IF kd = "responseRoot"
       THEN (IF AnswerResponseRoot THEN "coded"
             ELSE IF ph = "est" THEN "nothing" ELSE "close_only")
  ELSE IF ph = "preFirst"
       THEN (IF CodedBeforeFirst THEN "coded" ELSE "close_only")
  ELSE IF UnreadablePreEst(JPhase(ph, kd), fs)
       THEN (IF BoundsAnswered /\ InScope411(ph, kd) THEN "coded" ELSE "close_only")
  ELSE IF ~InScope411(JPhase(ph, kd), kd) THEN "close_only"
  ELSE IF RefusalMode = "coded" THEN "coded"
  ELSE IF RefusalMode = "bare_close" THEN "close_only"
  ELSE "nothing"

Counted(kd, fs) == fs /= {} /\ kd = "responseRoot" /\ ~AnswerResponseRoot

CloseChoices(wh, inf) ==
  IF ~wh THEN {TRUE}
  ELSE IF inf /\ ~CloseInFlight THEN {FALSE}
  ELSE BOOLEAN

\* ----- the current frame -----
Refused == fails /= {}
InScope == InScopeF(phase, kind, fails)
CurWire == Wire(phase, kind, fails)
Coded == Refused /\ InScope /\ CurWire = "coded"

\* ----- the invariants (transcribed from ConnCodes.tla) -----
PreAdmissionRefusalIsCoded == (Refused /\ InScope) => (CurWire = "coded")
NoSilentDrop               == (Refused /\ InScope) => (CurWire /= "nothing")
NoBareCloseOnly            == (Refused /\ InScope) => (CurWire /= "close_only")

OutOfScopeIsNoByte ==
  (Refused /\ ~InScope) => (CurWire \in {"close_only", "nothing"})

ResponseRootIsDiscarded ==
  (Refused /\ kind = "responseRoot") => (CurWire /= "coded" /\ Counted(kind, fails))

RefusalCodeMatchesCause ==
  Coded =>
    /\ (pick = "oversize")        => (RespCode(pick) = "payload_too_large"     /\ RespStatus(pick) = 413)
    /\ (pick = "depth")           => (RespCode(pick) = "invalid_request"       /\ RespStatus(pick) = 400)
    /\ (pick = "nonCanonical")    => (RespCode(pick) = "non_canonical_ecf"     /\ RespStatus(pick) = 400)
    /\ (pick = "wrapper")         => (RespCode(pick) = "invalid_request"       /\ RespStatus(pick) = 400)
    /\ (pick = "notEntity")       => (RespCode(pick) = "invalid_request"       /\ RespStatus(pick) = 400)
    /\ (pick = "hashMalformed")   => (RespCode(pick) = "invalid_request"       /\ RespStatus(pick) = 400)
    /\ (pick = "hashUnsupported") => (RespCode(pick) = "unsupported_content_hash_format"
                                      /\ RespStatus(pick) = 400)
    /\ (pick = "rootHash")        => (RespCode(pick) = "hash_mismatch"         /\ RespStatus(pick) = 400)
    /\ (pick = "includedKey")     => (RespCode(pick) = "hash_mismatch"         /\ RespStatus(pick) = 400)
    /\ (pick = "badRoot")         => (RespCode(pick) = "invalid_request"       /\ RespStatus(pick) = 400)
    /\ (pick = "connectAuth")     => (RespCode(pick) = "authentication_failed" /\ RespStatus(pick) = 401)

CauseMajorOrder == Coded => (TableCode(pick) = TableCode(FirstCause(fails)))

FramingIsNotEcf ==
  (Coded /\ pick = "framing") => (RespCode("framing") /= "non_canonical_ecf")

RequestCarriage ==
  Coded =>
    /\ (pick \in Boundary)    => ~CarriesRequest(pick)
    /\ (pick = "connectAuth") => CarriesRequest(pick)

NoCloseWithAdmittedInFlight == (Coded /\ whole /\ inFlight) => ~closes

\* The two §4.11 sentences on a frame pipelined behind an accepted `authenticate`, each asserted
\* on its own (ConnCodes.tla). Graded on TLC as FINDING rows; transcribed here for the port.
PipelinedPreEstAnswered ==
  (Refused /\ phase = "preEst" /\ kind = "pipelined"
     /\ ~UnreadablePreEst(JPhase(phase, kind), fails))
    => (CurWire = "coded")
PreEstNonAuthNoByte ==
  (Refused /\ phase = "preEst" /\ kind /= "auth") => (CurWire /= "coded")

\* ----- -42-A's two rules (ConnCodes.tla; DRAFT 3's §4.11 sentences, DRAFT 5's §4.2), asserted
\* only under Text = "42A" -----
TextOK == Text \in {"landed", "42A"}

\* DRAFT 5 §4.2: "If it is accepted, what follows is a frame on the established session, answered
\* as any frame there is, a size or depth refusal included": a refusal of it is coded, WHATEVER it
\* fails.
PipelinedJudgedOnSession ==
  (Refused /\ kind = "pipelined" /\ phase = "preEst") => (CurWire = "coded")

\* Over the frames JUDGED before establishment, DRAFT 5 §4.2: "Every other frame before
\* establishment ends the session with no byte" (DRAFT 3 kept this as §4.11's unchanged next
\* sentence). The bound test is on `fails` itself, as in ConnCodes.tla, not on UnreadablePreEst.
NoByteJudgedBeforeEst ==
  (Refused /\ JPhase(phase, kind) = "preEst"
     /\ ~(kind = "auth" /\ ~("oversize" \in fails \/ "depth" \in fails \/ "framing" \in fails)))
    => (CurWire /= "coded")

\* Reachability witnesses for the overlay's one moved answer (-42-A P1-c / P1-d): a frame pipelined
\* behind an accepted `authenticate`, past the size or the depth bound, answered coded on the
\* session. Each MUST be violated under ConstInit42A (APALACHE_NEG); a green would mean the
\* PipelinedJudgedOnSession row above is about a frame nothing produces.
Witness42ANoPipelined413 ==
  ~(Coded /\ kind = "pipelined" /\ phase = "preEst" /\ pick = "oversize"
     /\ RespCode(pick) = "payload_too_large" /\ RespStatus(pick) = 413)
Witness42ANoPipelinedDepth400 ==
  ~(Coded /\ kind = "pipelined" /\ phase = "preEst" /\ pick = "depth"
     /\ RespCode(pick) = "invalid_request" /\ RespStatus(pick) = 400)

\* `\in SUBSET` rather than `\subseteq`: Apalache reads `x \in S` in an init predicate as an
\* ASSIGNMENT, and IndInit must assign every variable.
TypeOK ==
  /\ phase \in Phases
  /\ kind \in Kinds
  /\ fails \in SUBSET Causes
  /\ whole \in BOOLEAN
  /\ inFlight \in BOOLEAN
  /\ pick \in Causes \union {"none"}
  /\ closes \in BOOLEAN
  /\ WellFormed(phase, kind, fails, whole, inFlight)
  /\ pick \in PickChoices(fails)
  /\ closes \in CloseChoices(whole, inFlight)

Inv ==
  /\ TypeOK
  /\ PreAdmissionRefusalIsCoded
  /\ NoSilentDrop
  /\ NoBareCloseOnly
  /\ OutOfScopeIsNoByte
  /\ ResponseRootIsDiscarded
  /\ RefusalCodeMatchesCause
  /\ CauseMajorOrder
  /\ FramingIsNotEcf
  /\ RequestCarriage
  /\ NoCloseWithAdmittedInFlight

\* What ConnCodes42A.cfg asserts: Inv, TextOK, and the three pipelined-frame sentences.
Inv42A ==
  /\ Inv
  /\ TextOK
  /\ PipelinedJudgedOnSession
  /\ NoByteJudgedBeforeEst
  /\ PipelinedPreEstAnswered

\* ----- transitions (mirror of ConnCodes.tla, without `seen`) -----
Init ==
  /\ phase \in Phases
  /\ kind \in Kinds
  /\ fails \in SUBSET Causes
  /\ whole \in BOOLEAN
  /\ inFlight \in BOOLEAN
  /\ WellFormed(phase, kind, fails, whole, inFlight)
  /\ pick \in PickChoices(fails)
  /\ closes \in CloseChoices(whole, inFlight)

Next ==
  /\ phase' \in Phases
  /\ kind' \in Kinds
  /\ fails' \in SUBSET Causes
  /\ whole' \in BOOLEAN
  /\ inFlight' \in BOOLEAN
  /\ WellFormed(phase', kind', fails', whole', inFlight')
  /\ pick' \in PickChoices(fails')
  /\ closes' \in CloseChoices(whole', inFlight')

\* ----- inductive-step init: arbitrary typed state satisfying the invariant -----
IndInit == Inv
IndInit42A == Inv42A

\* ----- constant inits -----
\* CORRECT: §4.11's guarded emission obligation, cause table and cause-major order.
ConstInitOK ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "landed"

\* NEG CONTROL: §4.11's first named non-conformance — an in-scope frame dropped.
ConstInitBugDrop ==
  /\ RefusalMode = "drop"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "landed"

\* NEG CONTROL: §4.11's second, DISTINCT from the first — an in-scope bare close.
ConstInitBugBareClose ==
  /\ RefusalMode = "bare_close"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "landed"

\* NEG CONTROL: `non_canonical_ecf` on the framing arm.
ConstInitBugEcf ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = TRUE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "landed"

\* NEG CONTROL: a coded frame before the responder's first frame — "a refusal there is a close
\* with no byte (§4.0)".
ConstInitBugCodedBeforeFirst ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = TRUE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "landed"

\* NEG CONTROL: first failing cause in map order, not cause-major.
ConstInitBugMapOrder ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = TRUE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "landed"

\* NEG CONTROL: a response-rooted frame answered — "nothing is written back".
ConstInitBugResponseRoot ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = TRUE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "landed"

\* NEG CONTROL: a receive-boundary refusal carrying `request` — it "carries none".
ConstInitBugRequest ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = TRUE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "landed"

\* NEG CONTROL: a close with an admitted request in flight — "MUST NOT close and MUST continue".
ConstInitBugCloseInFlight ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = TRUE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "landed"
\* NEG CONTROL (0.8.4): the v0.8.3.41 behaviour — a coded answer to a frame refused before
\* establishment for its size, nesting depth or framing, which §4.2 ends "with no byte, whatever
\* the frame".
ConstInitBugBoundsAnswered ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = TRUE
  /\ PipeAnswered = TRUE
  /\ Text = "landed"

\* CORRECT under the other reading of §4.11's pipelined arm (PipeAnswered = FALSE).
ConstInitNoByteReading ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = FALSE
  /\ Text = "landed"

\* ----- constant inits for Text = "42A" (one per TLC ConnCodes42A* cfg) -----

\* CORRECT under -42-A (TLC: ConnCodes42A.cfg). The landed ConstInitOK with Text = "42A".
ConstInit42A ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "42A"

\* NEG CONTROL (TLC: ConnCodes42ADropBug): an in-scope frame dropped.
ConstInit42ABugDrop ==
  /\ RefusalMode = "drop"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "42A"

\* NEG CONTROL (TLC: ConnCodes42ABareCloseBug): an in-scope bare close.
ConstInit42ABugBareClose ==
  /\ RefusalMode = "bare_close"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "42A"

\* NEG CONTROL (TLC: ConnCodes42AEcfBug): `non_canonical_ecf` on the framing arm.
ConstInit42ABugEcf ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = TRUE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "42A"

\* NEG CONTROL (TLC: ConnCodes42ACodedBeforeFirstBug): a coded frame before the responder's
\* first frame.
ConstInit42ABugCodedBeforeFirst ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = TRUE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "42A"

\* NEG CONTROL (TLC: ConnCodes42AMapOrderBug): first failing cause in map order.
ConstInit42ABugMapOrder ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = TRUE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "42A"

\* NEG CONTROL (TLC: ConnCodes42AResponseRootAnsweredBug): a response-rooted frame answered.
ConstInit42ABugResponseRoot ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = TRUE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "42A"

\* NEG CONTROL (TLC: ConnCodes42ARequestOnBoundaryBug): `request` on a receive-boundary refusal.
ConstInit42ABugRequest ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = TRUE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "42A"

\* NEG CONTROL (TLC: ConnCodes42ACloseInFlightBug): a close with an admitted request in flight.
ConstInit42ABugCloseInFlight ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = TRUE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = TRUE
  /\ Text = "42A"

\* NEG CONTROL (TLC: ConnCodes42ABoundsAnsweredBug): a coded answer before establishment to a
\* frame failing size, depth or framing.
ConstInit42ABugBoundsAnswered ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = TRUE
  /\ PipeAnswered = TRUE
  /\ Text = "42A"

\* NEG CONTROL (TLC: ConnCodes42AReadAheadBug): the read-ahead responder -42-A P4 forbids — a
\* frame pipelined behind an accepted `authenticate` judged BEFORE the decision, so a size or
\* depth failure on it ends the session with no byte.
ConstInit42ABugReadAhead ==
  /\ RefusalMode = "coded"
  /\ EcfOnFraming = FALSE
  /\ CodedBeforeFirst = FALSE
  /\ AnswerResponseRoot = FALSE
  /\ MapOrder = FALSE
  /\ RequestOnBoundary = FALSE
  /\ CloseInFlight = FALSE
  /\ BoundsAnswered = FALSE
  /\ PipeAnswered = FALSE
  /\ Text = "42A"
====
