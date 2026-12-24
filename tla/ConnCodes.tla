---- MODULE ConnCodes ----
\* §4.11 Pre-admission refusals — the coded-frame obligation, its scope, the cause table and
\* the cause-major order. Originally added at 0.8.2's second gate audit (then also carrying
\* §4.7's connect-handshake table) because the coverage grid claimed a section nothing
\* modeled. See COVERAGE-MATRIX.md section 3a-b.
\*
\* ══════════════════════════════════════════════════════════════════════════════════════
\* TRACK PIN: v0.8.4.18 (spec-data/MODELING-PIN)
\* ══════════════════════════════════════════════════════════════════════════════════════
\* ⛔ BEFORE THE 0.8.4 PIN MOVE THIS MODULE DID NOT TRANSCRIBE THE TRACK PIN (then `v0.8.2`). `spec-data/MODELING-PIN` named `v0.8.2`
\* and most core models then transcribed it. This one is a statement about
\* `spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md` and nothing else: §4.11 does not exist at
\* v0.8.2. (Transcribed at v0.8.3.39; re-validated at v0.8.3.41 and v0.8.4.) It was declared in `TRACKS.toml` under `[track.core.model_pins]` until the move, gated by `make
\* trackcheck` in BOTH directions, and moved TOGETHER with tla/ConnCodesApalache.tla and
\* spin/conncodes.pml — one subject, one text, three engines.
\* ══════════════════════════════════════════════════════════════════════════════════════
\*
\* ══════════════════════════════════════════════════════════════════════════════════════
\* WHAT LEFT THIS MODULE AT THE v0.8.2.25 -> v0.8.3.39 RE-TRANSCRIPTION, AND WHY
\* ══════════════════════════════════════════════════════════════════════════════════════
\* The §4.7 half is GONE. Its rows were the `invalid_nonce` / `connection_sequence_error`
\* handshake table, and §4.7 now reads: "Retired: `invalid_nonce` and
\* `connection_sequence_error` … Implementations MUST NOT emit either." A model that kept
\* emitting them would prove a theorem about a table the text has withdrawn. Removed with it:
\* the constants CollapseCodes, WrongStatus, SeqReadingBug, AuthBeforeAddress; the properties
\* ReasonCodesDistinct, StatusMatchesCode, PreHelloAuthIsInvalidNonce, StateConflictsAre409,
\* AddressVerdictPhaseIndependent; and their controls.
\*
\* §4.7's refusal ORDER and the agreement of §4.2 / §4.7 / §4.11 on whether a refused frame
\* is answered are tla/RefusalOrder.tla's subject, NOT this module's. In particular the two
\* places those sections disagree — a frame pipelined behind a REFUSED `authenticate`, and a
\* refusal before the responder's first frame — are carried there as finding rows. This module
\* does not pick a side on either and does not restate them.
\*
\* ══════════════════════════════════════════════════════════════════════════════════════
\* THE TWO TEXTS: Text = "42A" IS THE PIN; Text = "0.8.3.42" IS THE TEXT -42-A AMENDED
\* ══════════════════════════════════════════════════════════════════════════════════════
\* `spec-data/v0.8.4/` is 0.8.4 as released. `PROPOSAL-POST-0.8.3.42-A` folded into it as DRAFT
\* 9, without the version line moving; the text it amended is 0.8.3.42, which is not vendored
\* here (the protocol repository's history carries it). This module carried -42-A as a draft overlay
\* (`Text = "42A"`, written at DRAFT 3, re-read at DRAFT 5) before the fold, and keeps the value's
\* name: under "42A" it now transcribes the pin. "0.8.3.42" keeps the rows that read the earlier
\* text, and their FINDING rows are the evidence that both readings the fold removes existed.
\*
\* "0.8.3.42": WHAT MOVED AT v0.8.3.41 -> v0.8.3.42.
\* (1) THE SCOPE NARROWED. Before establishment, a frame failing size, nesting depth or
\*     framing is no longer answered, whatever its kind. v0.8.3.42 §4.2: "A frame refused
\*     before establishment for its size (§4.10(a), (g)) or its nesting depth (§4.10(d)) ends the
\*     session with no byte, whatever the frame". At v0.8.3.41 this module asserted a coded
\*     413/400 there. `InScope` excludes `UnreadablePreEst`, OutOfScopeIsNoByte covers it,
\*     and ConnCodesBoundsAnsweredBug is the v0.8.3.41 behaviour, caught.
\* (2) A FRAME PIPELINED BEHIND AN ACCEPTED `authenticate` WAS TWO-WAYS. v0.8.3.42 §4.11's
\*     scope sentence covers "what is pipelined behind it", and the sentence after it ends
\*     "every frame before establishment other than an `authenticate` within those bounds"
\*     with no byte. A pipelined EXECUTE is not an `authenticate`. The reading is the constant
\*     PipeAnswered (TRUE in the "0.8.3.42" green cfg, the transcription since 0.8.3.26), and each
\*     sentence is its own invariant, so each reading is shown to violate the other:
\*     ConnCodesPipeAnswered.cfg and ConnCodesPipeNoByte.cfg are FINDING rows; -42-A's P1.
\* (3) G4 scoped the hash-format cause to "every `content_hash` and every `included` key". The
\*     cause is one boolean over the frame's union here, so nothing asserted moves.
\*
\* "42A": THE PIN. Its §4.11, verbatim: "This section's coded-frame obligation applies on an
\* established session, and before establishment to the frame §4.2 answers; §4.2 governs every
\* other frame before establishment." Its §4.2, verbatim: "Before establishment the responder
\* answers one frame: the session's first `authenticate`, if it arrives after the responder's
\* first frame and within the size and nesting-depth bounds." "Every other frame
\* before establishment, and a `CLOSE` received before the `authenticate`, ends the session with
\* no byte (§4.0), and the transport ends." "What is pipelined behind the
\* `authenticate` is judged after it:" "the responder decides the `authenticate` before it acts
\* on any byte past it" "If it is accepted, what follows is a frame on the established session,
\* answered as any frame there is, a size or depth refusal included (§4.11); if it is refused,
\* what follows is discarded unanswered, never admitted."
\* So a `pipelined` frame (behind an ACCEPTED `authenticate`) is JUDGED at "est": JPhase. It is
\* then in scope, and a size or depth failure on it is the established session's 413 / 400,
\* not the pre-establishment no-byte close. Under "42A" PipeAnswered is not a reading (the text
\* has one sentence); it names the RESPONDER: TRUE judges after the decision, as the pin
\* requires; FALSE judges a pipelined frame before it (the read-ahead responder the pin forbids),
\* which is ConnCodes42AReadAheadBug, a NEGATIVE CONTROL. Of what -42-A's DRAFTs 6 to 9 added,
\* none moves an answer this module reads: the unit a binding reads whole is PreAuthBytes'; a
\* `CLOSE` before the `authenticate` (P7) is a transport message, not a frame, and is
\* RefusalOrder's; a refused `authenticate`'s `CLOSE`, drain and required deadline are
\* RefusedClose's.
\* D11 for "42A": §4.2 answers "the session's first `authenticate`"; `kind` cannot tell a first
\* from a second, so a second `authenticate` before establishment is not an input (none can
\* arrive here except pipelined, which is `pipelined`). "A frame whose `uri` or `operation`
\* cannot be read, or is not text, is not one": `kind` is taken as given apart from size, depth
\* and framing, so a non-text `uri` or `operation` is not an input here (it is RefusalOrder's
\* `notText`). P4-c's no-byte answer is this module's `oversize` on an `auth`.
\* A pipelined frame never has an admitted request in flight (inFlight stays tied to phase "est"
\* as given). Two pipelined frames, and §4.11's table rows (-42-A section 6.2), are not modelled. P5 (a
\* hash in `params`) and P6 (where §9's arms are driven) are §9 rows and not in this module.
\*
\* ══════════════════════════════════════════════════════════════════════════════════════
\* WHAT §4.11 SAYS, verbatim (spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md §4.11)
\* ══════════════════════════════════════════════════════════════════════════════════════
\*   SCOPE, at the pin: "This section's coded-frame obligation applies on an established
\*   session, and before establishment to the frame §4.2 answers; §4.2 governs every other frame
\*   before establishment." The frame §4.2 answers is "the session's first `authenticate`, if it
\*   arrives after the responder's first frame and within the size and nesting-depth bounds".
\*   SCOPE, v0.8.3.42: "This section's coded-frame obligation applies on an established
\*   session, and to `authenticate` and what is pipelined behind it. Before establishment a frame
\*   is an `authenticate` when its `uri` and `operation` say so (§4.7 step 1a), and one refused
\*   for its size or nesting depth (§4.10(a), (d), (g)) is not answered: every frame before
\*   establishment other than an `authenticate` within those bounds ends the session with no
\*   byte (§4.2; 0.8.3.42). Before the responder's first frame has been sent no frame can be
\*   authenticated, so a refusal there is a close with no byte (§4.0)."
\*   NOT A RESPONSE (§3.3 at v0.8.4.13; §4.11 restated it at v0.8.4 and now points there): "A
\*   response is never answered `[MUST]`. §4.11's refusals answer a request. A frame that
\*   decodes as CBOR, whose root `type` is `system/protocol/execute/response`, and that fails
\*   the receive boundary or these tests, is discarded and counted, and nothing is written back.
\*   Anything that does not decode that far keeps §4.11."
\*   THE OBLIGATION: "A peer that refuses a frame pre-admission MUST put a coded, signed
\*   EXECUTE_RESPONSE on the wire [MUST] — naming the envelope by `request` where §3.3's test
\*   establishes the name, and otherwise carrying no `request` … Whether the peer
\*   closes the connection afterwards is its own choice."
\*   TWO DISTINCT FAILURES: "Dropping the frame — no response and no close." and "Closing with
\*   no coded frame."
\*   THE CLOSE: "The close is a CHOICE where the frame was consumed whole, and is FORCED where
\*   it was not [MUST]." and "where any admitted request is in flight on that
\*   connection, … the peer MUST NOT close and MUST continue after emitting the coded frame."
\*   CARRIAGE: "every cause at the receive boundary — size, framing, nesting depth,
\*   non-canonical ECF, the wrapper, the entity test, a format the responder does not run, and
\*   either hash binding — carries none; a cause after it names the envelope."
\*   ORDER: "One frame, one code: the boundary's causes are judged cause-major [MUST].
\*   When a frame fails more than one cause, the first failing cause in this order
\*   is emitted: size → framing → nesting depth → non-canonical ECF → the closed wrapper → the
\*   entity test, over every entity → hash format, over the root's and every `included` value's `content_hash` and every
\*   `included` key → the root's binding → the `included` key bindings." and "Within
\*   hash format, malformed wins: … Across the `content_hash`es and `included` keys of one frame
\*   the cause answers `400 invalid_request` if any hash is malformed, and `400
\*   unsupported_content_hash_format` otherwise."
\*
\* ⛔ AND THE PREVIOUS VERSION OF THIS MODULE FORBADE A CONFORMANT CLOSE. Its
\* PreAdmissionRefusalIsCoded / NoSilentDrop / NoBareCloseOnly had premise `refused # {}` and
\* nothing else, so they required a coded frame BEFORE THE RESPONDER'S FIRST FRAME — exactly
\* where v0.8.3.42 §4.11 said "a refusal there is a close with no byte", and the pin's §4.2
\* ends "any frame received before the responder's first frame" with no byte — and in answer to a
\* response-rooted frame, which §4.11 says is "discarded and counted, and nothing is written
\* back". Every emission property below is guarded by InScope411(phase, kind), and the
\* out-of-scope arm has its own property, OutOfScopeIsNoByte, with its own control
\* (ConnCodesCodedBeforeFirstBug), so the guard cannot be widened silently.
\*
\* MODEL SHAPE (D11 — what is and is not here). Each step the (possibly adversarial) peer
\* presents ONE inbound frame, described by: the receiver's phase; the frame's kind; the set
\* of §4.11 causes it fails; whether its length prefix completed; whether an admitted request
\* is in flight. The responder answers per §4.11. No FIFO, no interleaving, no time.
\*   - `kind` is the frame's ROLE, taken as given, EXCEPT where the pin decides it: §4.2 "A frame
\*     is an `authenticate` when its `uri` and `operation` say so", and a frame failing size or
\*     depth before establishment ends with no byte, "whatever the frame" (§4.2's list), framing
\*     with them (an undecodable frame has no `uri` to read). So `kind`
\*     is never consulted for those (UnreadablePreEst). A root that fails the entity test
\*     (`notEntity`) is NOT in Unreadable: `fails` is the union over the frame's entities, and
\*     it cannot separate a root whose `uri` cannot be read from an `included` entity that fails
\*     the test. Not modelled.
\*   - `pipelined` means pipelined behind an ACCEPTED `authenticate`, ONLY. Behind a REFUSED
\*     one the pin's §4.2 says "what follows is discarded unanswered, never admitted", and that is
\*     RefusalOrder.tla's input `behind` (at v0.8.3.42, §4.2 said "EXECUTEs pipelined behind
\*     it are discarded, never admitted" while §4.11's scope sentence covered "what is pipelined
\*     behind it"). Behind an accepted one, v0.8.3.42 §4.11 disagreed with itself: PipeAnswered.
\*   - `fails` is the UNION over every entity and hash in the frame. "Each cause is judged over
\*     every entity or hash it reaches before the next cause is judged" is exactly the claim
\*     that the answer depends only on that union; map order is modelled only as the defect
\*     (MapOrder), never as a structure.
\*   - Bounded: |fails| <= MaxFails (2 in every cfg). The order is a total order, so every pair
\*     is what distinguishes cause-major from any other selection; triples add no new answer.
\*   - `badRoot` occurs ALONE. §4.11's order lists the boundary causes only; where the root-type
\*     row sits relative to them is not stated, so frames failing it and another cause are not
\*     in the input set (UNDECIDED, not modelled). Its `request` carriage is likewise not
\*     asserted: it is in neither of the carriage sentence's two lists.
\*   - The bad-root row's exception — "except the responder's first frame, whose root is its
\*     `hello` (§4.1)" — is the INITIATOR's receipt of the hello, a frame outside every in-scope
\*     (phase, kind) here; it is transcribed in this comment and is not an input.
\*   - A frame CUT BY A `CLOSE` is not an input: "a frame cut by a `CLOSE` is §4.0's malformed
\*     message and ends the session with no byte". `~whole` is the transport ending
\*     mid-frame only.
\*   - A response-rooted frame never fails size or framing: "decodes as CBOR" is the premise of
\*     that sentence, and whether an oversize frame was decoded is not observable.
\*   - Out-of-scope dispositions other than "no byte" (does the session end, at preEst, for a
\*     response-rooted frame?) are §4.2's and RefusalOrder's; only no-coded-frame is asserted.
\*   - A `params` whose `content_hash` is under a format the responder does not run is NOT a §4.11
\*     cause. Since 0.8.4.14 (-L L1) the boundary's hash-format cause reads the root's and every
\*     `included` value's `content_hash` and every `included` key, which `fails`' union already
\*     covered, and a `params` hash is judged at §5.2's member types on an admitted request, outside
\*     this input set. Re-read at the pin, 0.8.4.17: no answer moves.
\*   - Signatures (§3.3 "Every refusal here is signed") are the crypto wall: Tamarin's.
\*   - The MAY bound on consecutive refusals: "The bound is local policy and is NOT a
\*     conformance surface — a check set MUST NOT assert a particular limit and MUST NOT
\*     assert its absence." So nothing here asserts either.
\*   - The MULTIPLEXED arm's interleaving (the in-flight request still GETS its response) is
\*     tla/Reentry.tla's subject, docs/LEAN-SEAM.md O24. What IS here is the per-frame
\*     disposition half: on a whole frame with an admitted request in flight, no close.
\*   - `payload_too_large` and the two `hash_mismatch` rows are TABLE ROWS here; nothing models
\*     size accounting or entity resolution. Transcribing a row is not modelling its
\*     enforcement (docs/LEAN-SEAM.md O23).
\*
\* HONESTY (PROPERTIES.md §C). The code assignment is a function of the constants, so the
\* table property's content is (a) that every row is REACHED as a coded, in-scope refusal —
\* ConnCodesWitness.cfg — and (b) that it can be broken — the controls. CauseMajorOrder and the
\* scope properties have real content: they are about WHICH cause is answered and WHETHER.
EXTENDS Naturals, FiniteSets

CONSTANTS
  RefusalMode,        \* "coded" = §4.11's MUST-emit, on an in-scope refusal. CORRECT.
                      \* "drop"       = neg control, §4.11's first named non-conformance.
                      \* "bare_close" = neg control, §4.11's second. DISTINCT from "drop".
  EcfOnFraming,       \* TRUE = neg control: `non_canonical_ecf` on the framing arm, which
                      \*        §4.7 rules "NOT conformant on §4.11's framing arm" (§4.11 said
                      \*        it with `[MUST]` at v0.8.4 and now points to §4.7's rows).
  CodedBeforeFirst,   \* TRUE = neg control: a coded frame before the responder's first
                      \*        frame, which the pin's §4.2 ends with no byte ("any frame
                      \*        received before the responder's first frame").
  AnswerResponseRoot, \* TRUE = neg control: a coded answer to a response-rooted frame, which
                      \*        §4.11 says "is discarded and counted, and nothing is written back".
  MapOrder,           \* TRUE = neg control: the first failing cause met in map order, not the
                      \*        first in §4.11's cause-major order.
  RequestOnBoundary,  \* TRUE = neg control: a receive-boundary refusal names the envelope by
                      \*        `request`, which §4.11 says it "carries none".
  CloseInFlight,      \* TRUE = neg control: close after the coded frame although an admitted
                      \*        request is in flight — §4.11 "MUST NOT close and MUST continue".
  BoundsAnswered,     \* TRUE = neg control: a coded answer to a frame refused before
                      \*        establishment for its size, nesting depth or framing — the
                      \*        v0.8.3.41 reading, which v0.8.3.42 §4.2 ends "with no byte,
                      \*        whatever the frame", as the pin's §4.2 does.
  Text,               \* "42A" (the pin: 0.8.4 as released) or "0.8.3.42" (v0.8.3.42); header
  PipeAnswered,       \* Under "0.8.3.42", a READING, not a control. TRUE = v0.8.3.42
                      \*        §4.11's scope sentence ("and to `authenticate` and what is pipelined
                      \*        behind it"); FALSE = its next sentence ("every frame before
                      \*        establishment other than an `authenticate` within those bounds
                      \*        ends the session with no byte"). That text says both; see the two
                      \*        FINDING cfgs. Under "42A", the responder: FALSE reads ahead.
  MaxFails            \* bound on |fails|; 2 in every cfg (see D11 above)

\* Receiver phases. "preFirst": the responder's first frame (§4.1: "As soon as the channel is
\* established the responder sends its first frame") has not been sent. "preEst": sent, the
\* session not yet established. "est": established.
Phases == {"preFirst", "preEst", "est"}

\* "auth": an `authenticate`. "pipelined": an EXECUTE pipelined behind an ACCEPTED
\* `authenticate` (see D11). "other": anything else whose root is not a response.
\* "responseRoot": decodes as CBOR with root `type` `system/protocol/execute/response`.
Kinds == {"auth", "pipelined", "other", "responseRoot"}

\* §4.11's causes. The eleven table rows, with the hash-format row split into its two answers
\* ("Within hash format, malformed wins"), and the order's own names.
Causes == {"oversize",        \* 413 payload_too_large — §4.10(a)
           "framing",         \* 400 invalid_request — CBOR that never becomes an Envelope
           "depth",           \* 400 invalid_request — §4.10(d), nesting depth
           "nonCanonical",    \* 400 non_canonical_ecf
           "wrapper",         \* 400 invalid_request, no `request` — §3.1 closed wrapper
           "notEntity",       \* 400 invalid_request, no `request` — `core/entity`'s test
           "hashMalformed",   \* 400 invalid_request — a run format at the wrong width
           "hashUnsupported", \* 400 unsupported_content_hash_format, no `request`
           "rootHash",        \* 400 hash_mismatch — root self-consistency
           "includedKey",     \* 400 hash_mismatch — resolution integrity
           "badRoot",         \* 400 invalid_request — §3.3, root neither EXECUTE nor response
           "connectAuth"}     \* 401 authentication_failed — §4.6, after §4.7's step 7

\* "The receive boundary — size, framing, nesting depth, the whole-frame canonical check, the
\* closed wrapper (§3.1), the entity test, the width rule and every hash binding — refuses with
\* no `request`" (§4.11 at v0.8.4.13 names the first three; v0.8.4 left them implicit).
Boundary == Causes \ {"badRoot", "connectAuth"}

VARIABLES
  frm,     \* the inbound frame this step
  pick,    \* the cause the responder answers it under ("none" if admitted)
  closes,  \* whether the responder closes after answering
  seen     \* witness progress counter (ConnCodesWitness.cfg); no property reads it

vars == << frm, pick, closes, seen >>

Refused(f) == f.fails # {}

\* §4.11 SCOPE. The pin: "applies on an established session, and before establishment to the
\* frame §4.2 answers" (a pipelined frame is judged at "est" by JPhase, so it never meets the
\* "preEst" arms). v0.8.3.42: "applies on an established session, and to `authenticate` and
\* what is pipelined behind it", where the pipelined arm is the READING PipeAnswered names (the
\* next sentence ended that frame with no byte). Never to a response (§3.3), under either.
InScope411(ph, kd) ==
  /\ kd # "responseRoot"
  /\ \/ ph = "est"
     \/ ph = "preEst" /\ kd = "auth"
     \/ ph = "preEst" /\ kd = "pipelined" /\ PipeAnswered /\ Text = "0.8.3.42"

\* The phase a frame is JUDGED at. The pin: what is pipelined behind an accepted `authenticate`
\* "is a frame on the established session". Under "0.8.3.42", the phase it arrives in.
\* Only from "preEst": before the responder's first frame §4.2 answers nothing (it answers an
\* `authenticate` "if it arrives after the responder's first frame"), so none there is accepted
\* and nothing is behind an accepted one.
JPhase(f) ==
  IF Text = "42A" /\ f.kind = "pipelined" /\ f.phase = "preEst" /\ PipeAnswered THEN "est"
  ELSE f.phase

\* The pin's §4.2 ends with no byte "a frame past the size bound (§4.10(a), (g)) or the
\* nesting-depth bound (§4.10(d)), whatever the frame, since both are judged before its `uri` and
\* `operation` can be read"; and a frame is an `authenticate` only when they say so, "a frame whose
\* `uri` or `operation` cannot be read, or is not text, is not one", which is the framing arm:
\* CBOR that never becomes an Envelope has no `uri` to read. v0.8.3.42 said the same in
\* other words: "A frame refused before establishment for its size (§4.10(a), (g)) or its nesting
\* depth (§4.10(d)) ends the session with no byte, whatever the frame (0.8.3.42)", and "a frame
\* whose `uri` and `operation` cannot be read (bytes that do not decode, a root that is not an
\* EXECUTE)" with it.
Unreadable == {"oversize", "depth", "framing"}
UnreadablePreEst(f) == JPhase(f) = "preEst" /\ f.fails \cap Unreadable # {}

InScope(f) == InScope411(JPhase(f), f.kind) /\ ~UnreadablePreEst(f)

WellFormed(f) ==
  /\ Cardinality(f.fails) <= MaxFails
  /\ ("badRoot" \in f.fails) => (f.fails = {"badRoot"} /\ f.kind = "other")
  \* §4.6 runs on `authenticate`, before establishment; on an established session a second
  \* `authenticate` is §4.7's 409 and is not pre-admission.
  /\ ("connectAuth" \in f.fails) => (f.kind = "auth" /\ f.phase # "est")
  \* Bytes that do not decode fail nothing that needs them decoded.
  /\ ("framing" \in f.fails) => (f.fails \subseteq {"oversize", "framing"})
  \* "a truncated frame, or a length prefix that never completes" is a framing member.
  /\ (~f.whole) => ("framing" \in f.fails)
  /\ f.inFlight => f.phase = "est"
  /\ (f.kind = "pipelined") => f.phase # "est"
  /\ (f.kind = "responseRoot") => (f.fails \cap {"oversize", "framing"} = {})

Frames ==
  {f \in [phase : Phases, kind : Kinds, fails : {S \in SUBSET Causes : Cardinality(S) <= MaxFails},
          whole : BOOLEAN, inFlight : BOOLEAN] : WellFormed(f)}

\* ───────────────────────── §4.11: the cause table, as the spec fixes it ─────────────────────────
\* Constant-free: what an emitted code is checked AGAINST.
TableCode(c) ==
  CASE c = "oversize"        -> "payload_too_large"
    [] c = "nonCanonical"    -> "non_canonical_ecf"
    [] c = "hashUnsupported" -> "unsupported_content_hash_format"
    [] c = "rootHash"        -> "hash_mismatch"
    [] c = "includedKey"     -> "hash_mismatch"
    [] c = "connectAuth"     -> "authentication_failed"
    [] OTHER                 -> "invalid_request"  \* framing, depth, wrapper, notEntity,
                                                   \* hashMalformed, badRoot

TableStatus(c) ==
  CASE c = "oversize"    -> 413
    [] c = "connectAuth" -> 401
    [] OTHER             -> 400

\* ───────────────────────── §4.11: the cause-major order ─────────────────────────
\* "size → framing → nesting depth → non-canonical ECF → the closed wrapper → the entity test,
\* over every entity → hash format, over the root's and every `included` value's `content_hash` and every `included` key
\* → the root's binding → the `included` key bindings". hashMalformed before hashUnsupported is "Within hash format, malformed wins".
\* connectAuth last: "ordered by §4.6, after §4.7's step 7". badRoot occurs alone (D11).
FirstCause(F) ==
  IF "oversize" \in F THEN "oversize"
  ELSE IF "framing" \in F THEN "framing"
  ELSE IF "depth" \in F THEN "depth"
  ELSE IF "nonCanonical" \in F THEN "nonCanonical"
  ELSE IF "wrapper" \in F THEN "wrapper"
  ELSE IF "notEntity" \in F THEN "notEntity"
  ELSE IF "hashMalformed" \in F THEN "hashMalformed"
  ELSE IF "hashUnsupported" \in F THEN "hashUnsupported"
  ELSE IF "rootHash" \in F THEN "rootHash"
  ELSE IF "includedKey" \in F THEN "includedKey"
  ELSE IF "badRoot" \in F THEN "badRoot"
  ELSE IF "connectAuth" \in F THEN "connectAuth"
  ELSE "none"

\* ───────────────────────── what the responder does ─────────────────────────
PickChoices(f) ==
  IF ~Refused(f) THEN {"none"}
  ELSE IF MapOrder THEN f.fails
  ELSE {FirstCause(f.fails)}

RespCode(c) ==
  IF c = "framing" /\ EcfOnFraming THEN "non_canonical_ecf" ELSE TableCode(c)

RespStatus(c) == TableStatus(c)

\* "a cause after it names the envelope" — of the two non-boundary causes only connectAuth is
\* in that sentence; badRoot's value is arbitrary and unasserted (D11).
CarriesRequest(c) == IF RequestOnBoundary THEN TRUE ELSE c = "connectAuth"

\* What reaches the wire. "coded": a coded EXECUTE_RESPONSE. "close_only": a close with no
\* byte / no frame. "nothing": no frame and no close. "admitted": not refused.
Wire(f) ==
  IF ~Refused(f) THEN "admitted"
  ELSE IF f.kind = "responseRoot"
       THEN (IF AnswerResponseRoot THEN "coded"
             ELSE IF f.phase = "est" THEN "nothing" ELSE "close_only")
  ELSE IF f.phase = "preFirst"
       THEN (IF CodedBeforeFirst THEN "coded" ELSE "close_only")
  ELSE IF UnreadablePreEst(f)                \* §4.2: no byte, "whatever the frame"
       THEN (IF BoundsAnswered /\ InScope411(f.phase, f.kind) THEN "coded" ELSE "close_only")
  ELSE IF ~InScope(f) THEN "close_only"      \* §4.2: "ends the session with no byte"
  ELSE CASE RefusalMode = "coded"      -> "coded"
         [] RefusalMode = "bare_close" -> "close_only"
         [] OTHER                      -> "nothing"   \* "drop"

\* "discarded and counted"
Counted(f) == Refused(f) /\ f.kind = "responseRoot" /\ ~AnswerResponseRoot

\* "FORCED where it was not" consumed whole; "MUST NOT close" with an admitted request in
\* flight; otherwise "its own choice".
CloseChoices(f) ==
  IF ~f.whole THEN {TRUE}
  ELSE IF f.inFlight /\ ~CloseInFlight THEN {FALSE}
  ELSE BOOLEAN

Coded(f) == Refused(f) /\ InScope(f) /\ Wire(f) = "coded"

\* ───────────────────────── witness progress ─────────────────────────
\* Every table cause answered as a coded in-scope refusal, then each no-byte and close arm.
WitnessCauses == << "oversize", "framing", "depth", "nonCanonical", "wrapper", "notEntity",
                    "hashMalformed", "hashUnsupported", "rootHash", "includedKey",
                    "badRoot", "connectAuth" >>
NGoals == 17

Goal(k, f, p, cl) ==
  CASE k <= 12 -> Coded(f) /\ p = WitnessCauses[k]
    [] k = 13  -> Refused(f) /\ f.phase = "preFirst" /\ f.kind # "responseRoot"
                  /\ Wire(f) = "close_only"
    [] k = 14  -> Counted(f) /\ Wire(f) # "coded"
    [] k = 15  -> Coded(f) /\ f.whole /\ f.inFlight /\ ~cl
    [] k = 16  -> Coded(f) /\ ~f.whole /\ cl
    \* 0.8.4: an `authenticate` refused for its size before establishment, ended with no byte.
    [] OTHER   -> Refused(f) /\ f.phase = "preEst" /\ f.kind = "auth" /\ "oversize" \in f.fails
                  /\ Wire(f) = "close_only"

\* ===== transitions =====
Init ==
  /\ frm \in Frames
  /\ pick \in PickChoices(frm)
  /\ closes \in CloseChoices(frm)
  /\ seen = 0

Step ==
  /\ frm' \in Frames
  /\ pick' \in PickChoices(frm')
  /\ closes' \in CloseChoices(frm')
  /\ seen' = IF seen < NGoals /\ Goal(seen + 1, frm', pick', closes') THEN seen + 1 ELSE seen

Next == Step

Spec == Init /\ [][Next]_vars

\* ===== Properties =====

TextOK == Text \in {"0.8.3.42", "42A"}

TypeOK ==
  /\ frm \in Frames
  /\ pick \in Causes \cup {"none"}
  /\ closes \in BOOLEAN
  /\ seen \in 0..NGoals

\* SAFETY — "A peer that refuses a frame pre-admission MUST put a coded, signed
\* EXECUTE_RESPONSE on the wire [MUST]", within the section's scope.
PreAdmissionRefusalIsCoded ==
  (Refused(frm) /\ InScope(frm)) => (Wire(frm) = "coded")

\* SAFETY — the same obligation split into the two failures §4.11 says "are distinct failures
\* rather than one", so each control names the one it breaks.
NoSilentDrop    == (Refused(frm) /\ InScope(frm)) => (Wire(frm) # "nothing")
NoBareCloseOnly == (Refused(frm) /\ InScope(frm)) => (Wire(frm) # "close_only")

\* SAFETY — before establishment, a frame refused for size or nesting depth ends with no byte,
\* "whatever the frame" (the pin's §4.2), and framing with it (see Unreadable); so does "any frame
\* received before the responder's first frame" (§4.2); and a response-rooted frame is answered
\* by "nothing is written back" (§4.11). Outside the scope, no coded frame.
OutOfScopeIsNoByte ==
  (Refused(frm) /\ ~InScope(frm)) => (Wire(frm) \in {"close_only", "nothing"})

\* SAFETY — §3.3: "A response is never answered `[MUST]`. §4.11's refusals answer a request. A
\* frame that decodes as CBOR, whose root `type` is `system/protocol/execute/response`, and that
\* fails the receive boundary or these tests, is discarded and counted, and nothing is written
\* back."
ResponseRootIsDiscarded ==
  (Refused(frm) /\ frm.kind = "responseRoot") => (Wire(frm) # "coded" /\ Counted(frm))

\* SAFETY — the cause table, every row. "The frame obligation belongs to the class; the CODE
\* belongs to the cause [MUST]." The framing row is deliberately absent: FramingIsNotEcf is its
\* own invariant so ConnCodesEcfBug fails for its stated reason (D13).
RefusalCodeMatchesCause ==
  Coded(frm) =>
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

\* SAFETY — "One frame, one code … the answer does not depend on map order, and two conformant
\* responders never answer one input with two codes." Stated on the CODE, the observable: two
\* causes with one code (depth and wrapper) may be confused without harm, and are not flagged.
\* Compared through TableCode on BOTH sides, so this judges the SELECTION only and the framing
\* code defect (EcfOnFraming) stays FramingIsNotEcf's alone (D13).
CauseMajorOrder ==
  Coded(frm) => (TableCode(pick) = TableCode(FirstCause(frm.fails)))

\* SAFETY — §4.7, the `non_canonical_ecf` row: "This code is **NOT** conformant on §4.11's
\* **framing arm** — bytes that do not decode into CBOR at all are `400 invalid_request`".
FramingIsNotEcf ==
  (Coded(frm) /\ pick = "framing") => (RespCode("framing") # "non_canonical_ecf")

\* SAFETY — "every cause at the receive boundary … carries none; a cause after it names the
\* envelope."
RequestCarriage ==
  Coded(frm) =>
    /\ (pick \in Boundary)     => ~CarriesRequest(pick)
    /\ (pick = "connectAuth")  => CarriesRequest(pick)

\* SAFETY — "where any admitted request is in flight on that connection, … the peer MUST NOT
\* close and MUST continue after emitting the coded frame." Only where the frame was consumed
\* whole: on a desynchronized stream the close "is not a choice it made".
NoCloseWithAdmittedInFlight ==
  (Coded(frm) /\ frm.whole /\ frm.inFlight) => ~closes

\* ───────────────────────── the two §4.11 sentences, each on its own ─────────────────────────
\* Neither reads PipeAnswered: each is one sentence of the text, asserted as written, so a
\* responder following the other sentence is caught. v0.8.3.42 §4.11, in one paragraph: "This
\* section's coded-frame obligation applies on an established session, and to `authenticate` and
\* what is pipelined behind it. Before establishment a frame is an `authenticate` when its `uri`
\* and `operation` say so (§4.7 step 1a), and one refused for its size or nesting depth (§4.10(a),
\* (d), (g)) is not answered: every frame before establishment other than an `authenticate`
\* within those bounds ends the session with no byte (§4.2; 0.8.3.42)."
\* FINDING (ConnCodesPipeNoByte.cfg, PipeAnswered = FALSE): the first sentence, for a pipelined
\* frame that fails a cause the second sentence does not carve out.
PipelinedPreEstAnswered ==
  (Refused(frm) /\ frm.phase = "preEst" /\ frm.kind = "pipelined" /\ ~UnreadablePreEst(frm))
    => (Wire(frm) = "coded")

\* FINDING (ConnCodesPipeAnswered.cfg, PipeAnswered = TRUE): the second sentence.
PreEstNonAuthNoByte ==
  (Refused(frm) /\ frm.phase = "preEst" /\ frm.kind # "auth") => (Wire(frm) # "coded")

\* ───────────── the pin's two rules (§4.2, as -42-A folded it) ─────────────
\* "If it is accepted, what follows is a frame on the established session, answered as any frame
\* there is, a size or depth refusal included": a refusal of it is coded, WHATEVER it fails.
PipelinedJudgedOnSession ==
  (Refused(frm) /\ frm.kind = "pipelined" /\ frm.phase = "preEst") => (Wire(frm) = "coded")

\* Over the frames judged before establishment, §4.2: "Every other frame before establishment,
\* and a `CLOSE` received before the `authenticate`, ends the session with no byte (§4.0)".
NoByteJudgedBeforeEst ==
  (Refused(frm) /\ JPhase(frm) = "preEst"
     /\ ~(frm.kind = "auth" /\ frm.fails \cap Unreadable = {})) => (Wire(frm) # "coded")

\* NON-VACUITY WITNESS (ConnCodesWitness.cfg). MUST FAIL: a violation is a behaviour in which
\* every cause in the table has been answered as a coded, in-scope refusal under its own cause,
\* then a close with no byte before the first frame, a discarded-and-counted response, a
\* continue with an admitted request in flight, a forced close on a truncated frame, and an
\* oversized `authenticate` before establishment ended with no byte (0.8.4) — so
\* every guard above has both sides reached. Expected verdict: VIOLATION.
WitnessAllCausesEmitted == seen < NGoals
====
