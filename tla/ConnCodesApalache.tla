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
  PipeAnswered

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
\* PipeAnswered names (ConnCodes.tla).
InScope411(ph, kd) ==
  /\ kd /= "responseRoot"
  /\ \/ ph = "est"
     \/ (ph = "preEst" /\ kd = "auth")
     \/ (ph = "preEst" /\ kd = "pipelined" /\ PipeAnswered)

\* 0.8.4 §4.2: a frame refused before establishment for its size or nesting depth "ends the
\* session with no byte, whatever the frame", and framing with it (ConnCodes.tla, Unreadable).
UnreadablePreEst(ph, fs) ==
  ph = "preEst" /\ ("oversize" \in fs \/ "depth" \in fs \/ "framing" \in fs)

InScopeF(ph, kd, fs) == InScope411(ph, kd) /\ ~UnreadablePreEst(ph, fs)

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
  ELSE IF UnreadablePreEst(ph, fs)
       THEN (IF BoundsAnswered /\ InScope411(ph, kd) THEN "coded" ELSE "close_only")
  ELSE IF ~InScope411(ph, kd) THEN "close_only"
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
  (Refused /\ phase = "preEst" /\ kind = "pipelined" /\ ~UnreadablePreEst(phase, fails))
    => (CurWire = "coded")
PreEstNonAuthNoByte ==
  (Refused /\ phase = "preEst" /\ kind /= "auth") => (CurWire /= "coded")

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
====
