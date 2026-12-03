---- MODULE RefusalOrderApalache ----
\* Apalache (SMT) second engine on tla/RefusalOrder.tla -- §4.7's refusal order on the connect
\* path, read against §4.2, §4.10 (h) and §4.11.
\*
\* ══════════════════════════════════════════════════════════════════════════════════════
\* TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
\* ══════════════════════════════════════════════════════════════════════════════════════
\* Same override as the TLC module, and the SUBJECT carries it: `docs/CORROBORATION.md` holds
\* `refusal-order` with BOTH of its files at one snapshot. Two engines on two texts would be
\* one reading per snapshot presented as agreement, which is the failure AGENTS.md's retarget
\* rule names. Transcribes spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md (first at v0.8.3.39), not any
\* summary of it. 0.8.4's `bound` input and its finding are RefusalOrder.tla's "WHAT MOVED AT
\* v0.8.3.41 -> v0.8.4", ported here.
\* ══════════════════════════════════════════════════════════════════════════════════════
\*
\* THE TEXT, verbatim from the pinned snapshot (the TLC module carries the same quotes):
\*
\*   §4.2   "Before establishment the responder accepts only `authenticate` and what is
\*           pipelined behind it (0.8.3.26). Anything else ends the session with no byte: no
\*           `CLOSE` and no frame is sent, and the transport ends (0.8.3.42)." … "A frame refused
\*           before establishment for its size (§4.10(a), (g)) or its nesting depth (§4.10(d))
\*           ends the session with no byte, whatever the frame (0.8.3.42): both are judged
\*           before its `uri` and `operation` can be read. A refused `authenticate` — one that
\*           fails a §4.11 cause included — is answered with §4.7's coded refusal, then the
\*           responder drains and closes; EXECUTEs pipelined behind it are discarded, never
\*           admitted."
\*   §4.7   "Refusal order across rows [MUST] (0.8.3.5). An input that fails more than one row is
\*           refused by the first failure in this order": 1 pre-admission (every §4.11 cause);
\*           1a member types, 400 invalid_request -- "Before establishment, a frame is an
\*           `authenticate` when its `uri` and `operation` say so; every other member is judged
\*           by member types, and an `authenticate` refused there is refused as this section
\*           refuses an `authenticate`. A frame whose `uri` or `operation` is not text is anything
\*           else, and ends the session with no byte (§4.2)."; 2 operation, 501
\*           unsupported_operation on an established session, and "Before establishment no
\*           operation but `authenticate` is answered: any other ends the session with no byte
\*           (§4.2)"; 3 session state, 409
\*           connection_already_established; 4 structure, 400 invalid_request; 5 protocols, 400
\*           incompatible_protocol; 6 hash_formats, 400 incompatible_hash_format; 7 key types,
\*           400 unsupported_key_type.
\*          "Because this step follows steps 2 and 3, an unimplemented operation is still `501`
\*           and a second `authenticate` still `409`, whatever these members hold."
\*          "A conformance check asserting a negotiation row -- rather than this order -- MUST
\*           present a declaration that fails that dimension only."
\*          "The responder MUST emit the coded error EXECUTE_RESPONSE before any close it chooses
\*           on any of the above (§4.6 status boundary). This orders the response before a close;
\*           it obliges no close (0.8.3.42). A refusal on an established session (`409`, `501`)
\*           ends nothing." -- the rows above include every §4.11 cause (step 1), size and nesting
\*           depth among them, all pre-admission.
\*   §4.10  "(h) handshakes begun per second, SHOULD also per source. `connect:renew` counts
\*           against (h) and is refused 429 `rate_limited` past it." Its error-code table:
\*           "`rate_limited` | 429 | `connect:renew` past the handshake-rate bound (§4.10(h))".
\*           §4.7's order and its table carry no 429 and no rate step.
\*   §4.11  "This section's coded-frame obligation applies on an established session, and to
\*           `authenticate` and what is pipelined behind it. Before establishment a frame is an
\*           `authenticate` when its `uri` and `operation` say so (§4.7 step 1a), and one refused
\*           for its size or nesting depth (§4.10(a), (d), (g)) is not answered: every frame
\*           before establishment other than an `authenticate` within those bounds ends the
\*           session with no byte (§4.2; 0.8.3.42). Before the responder's first frame has been
\*           sent no frame can be authenticated, so a refusal there is a close with no byte
\*           (§4.0)." and "A peer that refuses a frame pre-admission MUST put a coded,
\*           signed EXECUTE_RESPONSE on the wire [MUST]".
\*
\* "39C" is the landed text with -39-C DRAFT 1's C4-C6 in place, exactly as RefusalOrder.tla
\* states them (protocol `48f15b9`, PROPOSAL-POST-0.8.3.39-C, its sections 4 to 6). Those three
\* sentences are a PROPOSAL, not spec-data; this port takes them from the TLC module's header and
\* does not re-derive them. V-1 (the rate step) has no text, so it is not in "39C".
\*
\* THE READING (Classify), carried as a constant exactly as the TLC module does:
\*   Classify = TRUE   before establishment, classify by `uri`/`operation` first; only an
\*                     `authenticate` reaches step 1a.
\*   Classify = FALSE  the order read literally: first failing step, 1a before 2, any frame.
\*
\* D11 -- IN THE MODEL. One frame on the connect path, as ten fields: phase (before the
\* responder's first frame / before establishment / established), pipelined behind a refused
\* `authenticate`, a §4.11 failure, what `uri`/`operation` say, and one boolean each for steps
\* 1a, 4, 5, 6, 7 and §4.10 (h). Per section, one operator from the frame to an observable
\* outcome (a code, SILENT, SERVED; answered or not), and invariants asking whether the sections
\* agree on every input.
\*
\* D11 -- NOT IN THE MODEL (unchanged from RefusalOrder.tla). Which §4.11 cause, and its code: one
\* boolean, preAdm, for a frame that decoded and was consumed whole (a desynchronized stream
\* forces the close, §4.11, and is not modeled). §4.6 steps 1-3 (the session proof) after step
\* 7: their 401 rows are not in the order and the frame here passes them. EXECUTEs off the
\* connect path on an established session (§5.2's order) are out of the input set. The
\* consecutive-refusal bound (§4.11 MAY) and the choice to close afterwards are not observable
\* here: only answered-or-not is. A frame pipelined behind an ACCEPTED `authenticate` is not a
\* distinct input: it is judged once the session is established, i.e. as phase "est".
\*
\* WHAT THE SECOND ENGINE BUYS, AND WHAT IT DOES NOT.
\* BUYS: an independent METHOD. RefusalOrder is an enumeration model -- `Next` stutters and the
\* state space IS the input space -- so TLC enumerates it and Apalache answers one SMT query per
\* row over the same space. A defect in either engine's search is visible to the other.
\* DOES NOT BUY: any coverage TLC lacks. The input space is finite and TLC already enumerates all
\* of it; there is no bound for induction to lift, so every row here runs at --length=0 and the
\* base/inductive-step shape does not apply. Nor independence from the transcription: this is
\* the same author's reading of the same text, so a misreading survives both engines (the 5th
\* wall, docs/ASSURANCE-MAP.md; docs/DISCIPLINE-CHARTER.md D16's counter-clause). D16's advice --
\* aim the second engine at the first one's `Init` -- finds nothing to widen: `WellFormed`
\* restricts only `behind` to "preEst" and `rate` to an implemented operation on an established
\* session, each the domain where the quoted sentence is defined, and both are kept.
\*
\* ENCODER NOTES. No RECURSIVE, no CHOOSE, no SUBSET. Two rewrites, each commented at its site:
\* the record-valued state variable `inp` becomes ten scalar state variables with `inp` an
\* operator rebuilding the record, and `inp \in {i \in Inputs : WellFormed(i)}` becomes
\* per-field `\in` assignments plus a `WellFormed(inp)` conjunct. Every operator after that is
\* RefusalOrder.tla's text with an @type annotation added, so the invariants are the same
\* expressions over the same record.
EXTENDS Naturals

CONSTANTS
  \* @type: Bool;
  Classify,
  \* @type: Bool;
  StructFirst,  \* NEG CONTROL when TRUE: step 4 judged before steps 2 and 3
  \* @type: Str;
  Text          \* "landed" (0.8.3.39) or "39C" (with -39-C C4-C6)

\* ENCODING REWRITE 1. RefusalOrder.tla has ONE state variable `inp`, a record drawn from the
\* record set `Inputs`. Here each field is its own state variable and `inp` is an operator that
\* rebuilds the record, so every operator and invariant below reads `inp.phase` etc. exactly as
\* the TLC module does. Why: Apalache's init predicate must ASSIGN each variable with `\in`, and
\* a scalar per field is the shape ConnCodesApalache.tla established; it avoids asking the
\* encoder to assign a record from a filtered record set. Same space, same fields.
VARIABLES
  \* @type: Str;
  phase,
  \* @type: Bool;
  behind,     \* pipelined behind an `authenticate` this responder refused
  \* @type: Bool;
  preAdm,     \* fails a §4.11 cause; decoded and consumed whole
  \* @type: Bool;
  bound,      \* that cause is size / nesting depth / unreadable `uri`-`operation` (0.8.4 §4.2)
  \* @type: Str;
  op,
  \* @type: Bool;
  member,     \* a member not of its declared type (step 1a)
  \* @type: Bool;
  struct,     \* step 4
  \* @type: Bool;
  proto,      \* step 5
  \* @type: Bool;
  hash,       \* step 6
  \* @type: Bool;
  key,        \* step 7
  \* @type: Bool;
  rate        \* a `connect:renew` past §4.10 (h)'s handshake-rate bound

vars == << phase, behind, preAdm, bound, op, member, struct, proto, hash, key, rate >>

Phases == {"preHello", "preEst", "est"}
\* What the frame's `uri` and `operation` say. "notText": either is not a text string.
Ops == {"authenticate", "implemented", "unimplemented", "notText"}

\* The TLC module's `inp`, rebuilt from the ten variables (rewrite 1).
\* @type: { phase: Str, behind: Bool, preAdm: Bool, op: Str, member: Bool, struct: Bool, proto: Bool, hash: Bool, key: Bool, rate: Bool, bound: Bool };
inp == [phase |-> phase, behind |-> behind, preAdm |-> preAdm, bound |-> bound, op |-> op, member |-> member,
        struct |-> struct, proto |-> proto, hash |-> hash, key |-> key, rate |-> rate]

\* Pipelining is a pre-establishment fact, and a refused `authenticate` is one at preEst.
\* (h)'s 429 is defined for `renew`, an implemented connect operation on an established session.
\* @type: ({ phase: Str, behind: Bool, preAdm: Bool, op: Str, member: Bool, struct: Bool, proto: Bool, hash: Bool, key: Bool, rate: Bool, bound: Bool }) => Bool;
WellFormed(i) ==
  /\ i.behind => i.phase = "preEst"
  /\ i.bound => i.preAdm
  /\ i.rate => (i.phase = "est" /\ i.op = "implemented")

\* ENCODING REWRITE 2. The TLC module's `Init == inp \in {i \in Inputs : WellFormed(i)}` is
\* per-field membership (each one an Apalache assignment) followed by the filter as a conjunct.
\* The set `Inputs` is the product of these ten domains, so the admitted states are the same.
Init ==
  /\ phase \in Phases
  /\ behind \in BOOLEAN
  /\ preAdm \in BOOLEAN
  /\ bound \in BOOLEAN
  /\ op \in Ops
  /\ member \in BOOLEAN
  /\ struct \in BOOLEAN
  /\ proto \in BOOLEAN
  /\ hash \in BOOLEAN
  /\ key \in BOOLEAN
  /\ rate \in BOOLEAN
  /\ WellFormed(inp)

\* The model has no transitions: every input is an initial state and every row runs at
\* --length=0, as in the other enumeration ports.
Next == UNCHANGED vars

SILENT == "silent"
SERVED == "served"

\* ---------------- §4.7: the order, to a code ----------------
\* The first failing step's code, or SILENT where the step itself ends the session with no frame.
\* @type: ({ phase: Str, behind: Bool, preAdm: Bool, op: Str, member: Bool, struct: Bool, proto: Bool, hash: Bool, key: Bool, rate: Bool, bound: Bool }) => Str;
Order(i) ==
  IF i.preAdm THEN "preadmission"
  ELSE IF i.op = "notText" /\ i.phase # "est" THEN SILENT
  ELSE IF i.op = "notText" THEN "400 invalid_request"    \* established: member types (§4.7 table)
  ELSE IF i.phase # "est" /\ i.op # "authenticate" /\ (Classify \/ Text = "39C") THEN SILENT  \* C6
  ELSE IF i.member THEN "400 invalid_request"
  ELSE IF i.phase # "est" /\ i.op # "authenticate" THEN SILENT
  ELSE IF StructFirst /\ i.struct THEN "400 invalid_request"
  ELSE IF i.phase = "est" /\ i.op = "unimplemented" THEN "501 unsupported_operation"
  ELSE IF i.phase = "est" /\ i.op = "authenticate" THEN "409 connection_already_established"
  ELSE IF i.phase = "est" /\ i.op = "implemented" THEN SERVED
  ELSE IF i.struct THEN "400 invalid_request"
  ELSE IF i.proto THEN "400 incompatible_protocol"
  ELSE IF i.hash THEN "400 incompatible_hash_format"
  ELSE IF i.key THEN "400 unsupported_key_type"
  ELSE SERVED

\* §4.7's emission sentence: every coded row is put on the wire before closing.
\* @type: ({ phase: Str, behind: Bool, preAdm: Bool, op: Str, member: Bool, struct: Bool, proto: Bool, hash: Bool, key: Bool, rate: Bool, bound: Bool }) => Bool;
Answered47(i) ==
  /\ Order(i) \notin {SILENT, SERVED}
  /\ ~(Text = "39C" /\ i.phase = "preHello")                      \* C5: "Before it, ... no byte"

\* ---------------- §4.2: answered or not, before establishment ----------------
\* Defined only before establishment, where §4.2 speaks.
\* @type: ({ phase: Str, behind: Bool, preAdm: Bool, op: Str, member: Bool, struct: Bool, proto: Bool, hash: Bool, key: Bool, rate: Bool, bound: Bool }) => Bool;
Answered42(i) ==
  IF i.bound /\ Text = "landed" THEN FALSE     \* "with no byte, whatever the frame" (0.8.3.42)
  ELSE IF i.behind THEN FALSE                  \* "discarded, never admitted"
  ELSE IF i.op # "authenticate" THEN FALSE     \* "Anything else ends the session with no byte"
  ELSE Order(i) # SERVED                       \* "A refused `authenticate` ... is answered"

\* ---------------- §4.11: answered or not, for a pre-admission refusal ----------------
\* "yes" / "no" where §4.11 says; "none" where its obligation does not reach the frame.
\* @type: ({ phase: Str, behind: Bool, preAdm: Bool, op: Str, member: Bool, struct: Bool, proto: Bool, hash: Bool, key: Bool, rate: Bool, bound: Bool }) => Str;
Answered411(i) ==
  IF i.phase = "preHello" THEN "no"                                  \* "a close with no byte"
  ELSE IF i.phase = "est" THEN "yes"
  ELSE IF i.bound /\ Text = "landed" THEN "no"                      \* "is not answered" (0.8.3.42)
  ELSE IF i.behind THEN (IF Text = "39C" THEN "no" ELSE "yes")     \* C4: "discarded unanswered"
  ELSE IF i.op = "authenticate" THEN "yes"
  ELSE "none"

\* ---------------- §4.10 (h): the renew past the rate bound ----------------
\* @type: ({ phase: Str, behind: Bool, preAdm: Bool, op: Str, member: Bool, struct: Bool, proto: Bool, hash: Bool, key: Bool, rate: Bool, bound: Bool }) => Str;
Answer410h(i) == "429 rate_limited"

\* ---------------- the properties (same names, same expressions as RefusalOrder.tla) ----------------
\* `inp \in Inputs` written per field: the same membership as the record-set test, without asking
\* the encoder to build the record set `Inputs` inside an invariant.
TypeOK ==
  /\ phase \in Phases
  /\ behind \in BOOLEAN
  /\ preAdm \in BOOLEAN
  /\ bound \in BOOLEAN
  /\ op \in Ops
  /\ member \in BOOLEAN
  /\ struct \in BOOLEAN
  /\ proto \in BOOLEAN
  /\ hash \in BOOLEAN
  /\ key \in BOOLEAN
  /\ rate \in BOOLEAN
  /\ WellFormed(inp)
  /\ Text \in {"landed", "39C"}

\* A. §4.7 and §4.2 agree, before establishment, on a frame NOT pipelined behind a refusal.
OrderAgreesWithPreAuth ==
  (inp.phase = "preEst" /\ ~inp.behind /\ ~inp.preAdm) => (Answered47(inp) = Answered42(inp))

\* B. §4.11 and §4.2 agree on a pre-admission refusal before establishment.
PreAdmAgreesWithPreAuth ==
  (inp.phase = "preEst" /\ inp.preAdm /\ Answered411(inp) # "none")
    => ((Answered411(inp) = "yes") = Answered42(inp))

\* C. §4.7's emission sentence and §4.11 agree on a pre-admission refusal wherever §4.11 speaks.
PreAdmAgreesWithOrder ==
  (inp.preAdm /\ Answered411(inp) # "none") => ((Answered411(inp) = "yes") = Answered47(inp))

\* C'. The same, after the responder's first frame: the disagreement in C is confined to before it.
PreAdmAgreesWithOrderAfterHello ==
  (inp.phase # "preHello" /\ inp.preAdm /\ Answered411(inp) # "none")
    => ((Answered411(inp) = "yes") = Answered47(inp))

\* C'Bounds. C' without the size / depth / unreadable class (0.8.4): green; C' is the FINDING.
PreAdmAgreesWithOrderAfterHelloInBounds ==
  (inp.phase # "preHello" /\ inp.preAdm /\ ~inp.bound /\ Answered411(inp) # "none")
    => ((Answered411(inp) = "yes") = Answered47(inp))

\* C''. C with the frames §4.2 discards left out (pipelined behind a refused `authenticate`).
\* Under "39C" this holds and C does not: C4 narrows §4.11 to agree with §4.2, and §4.7's emission
\* sentence, as C5 words it, still reaches the discarded frame's pre-admission row.
PreAdmAgreesWithOrderUnlessDiscarded ==
  (inp.preAdm /\ ~inp.behind /\ Answered411(inp) # "none") => ((Answered411(inp) = "yes") = Answered47(inp))

\* F. §4.11's "a refusal there is a close with no byte", before the responder's first frame, read
\* against §4.7's emission sentence for every refusal, not only a pre-admission one.
NoByteBeforeHello == inp.phase = "preHello" => ~Answered47(inp)

\* D. §4.7's own derived sentence: steps 2 and 3 win over step 4, whatever the members hold.
StillThe501And409 ==
  (inp.phase = "est" /\ ~inp.preAdm /\ ~inp.member) =>
    /\ (inp.op = "unimplemented" => Order(inp) = "501 unsupported_operation")
    /\ (inp.op = "authenticate"  => Order(inp) = "409 connection_already_established")

\* E. §4.7's rule for a check: a declaration failing ONE negotiation dimension gets that row.
SingleDimensionGetsItsRow ==
  (inp.phase = "preEst" /\ ~inp.behind /\ ~inp.preAdm /\ inp.op = "authenticate"
     /\ ~inp.member /\ ~inp.struct) =>
    /\ (inp.proto /\ ~inp.hash /\ ~inp.key => Order(inp) = "400 incompatible_protocol")
    /\ (~inp.proto /\ inp.hash /\ ~inp.key => Order(inp) = "400 incompatible_hash_format")
    /\ (~inp.proto /\ ~inp.hash /\ inp.key => Order(inp) = "400 unsupported_key_type")

\* G. §4.10 (h) and §4.7 agree on a `renew` past the rate bound that fails nothing earlier in §4.7.
\* §4.7 has no step that yields 429, so this is violated on every such input.
RenewRateAgreesWithOrder ==
  (inp.rate /\ ~inp.preAdm /\ ~inp.member) => Order(inp) = Answer410h(inp)

\* ---------------- non-vacuity ----------------
\* Each MUST be violated: the input set reaches the row. Under Apalache they carry the extra job
\* the enumeration tables name: a violated witness is the proof that `Init` under that cinit is
\* satisfiable, without which every green on that cinit would hold vacuously and report OK.
WitnessNo501 == Order(inp) # "501 unsupported_operation"
WitnessNoKeyRow == Order(inp) # "400 unsupported_key_type"
WitnessNoPipelinedPreAdm == ~(inp.behind /\ inp.preAdm)
WitnessNoRenewPastRate == ~inp.rate
WitnessNoBoundPreEst == ~(inp.bound /\ inp.phase = "preEst")

\* ---------------- constant inits, one per distinct TLC cfg constant triple ----------------
\* GREEN under the classification reading, landed text. RefusalOrder.cfg's constants, and those
\* of the landed witnesses and of the BeforeHello / Pipelined / RenewRate findings: those
\* findings change NOTHING, so they run on this cinit (the enumeration tables' shape 1).
ConstInitOK ==
  /\ Classify = TRUE
  /\ StructFirst = FALSE
  /\ Text = "landed"

\* FINDING (reading): the order read literally, landed text. RefusalOrderLiteral.cfg.
ConstInitLiteral ==
  /\ Classify = FALSE
  /\ StructFirst = FALSE
  /\ Text = "landed"

\* NEG CONTROL: step 4 judged before steps 2 and 3, landed text. RefusalOrderStructFirstBug.cfg.
ConstInitBugStructFirst ==
  /\ Classify = TRUE
  /\ StructFirst = TRUE
  /\ Text = "landed"

\* GREEN under -39-C C4-C6, read literally. RefusalOrder39C.cfg, and the constants of
\* RefusalOrder39CDiscarded / 39CPipeWitness / 39CRenewRate.
ConstInit39C ==
  /\ Classify = FALSE
  /\ StructFirst = FALSE
  /\ Text = "39C"

\* GREEN under -39-C C4-C6, classification reading. RefusalOrder39CClassify.cfg.
ConstInit39CClassify ==
  /\ Classify = TRUE
  /\ StructFirst = FALSE
  /\ Text = "39C"

\* NEG CONTROL: -39-C text with step 4 before steps 2 and 3. RefusalOrder39CStructFirstBug.cfg.
ConstInit39CBugStructFirst ==
  /\ Classify = FALSE
  /\ StructFirst = TRUE
  /\ Text = "39C"
====
