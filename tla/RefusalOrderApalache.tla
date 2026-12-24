---- MODULE RefusalOrderApalache ----
\* Apalache (SMT) second engine on tla/RefusalOrder.tla -- §4.7's refusal order on the connect
\* path, read against §4.2, §4.10 (h) and §4.11.
\*
\* ══════════════════════════════════════════════════════════════════════════════════════
\* TRACK PIN: v0.8.4.17 (spec-data/MODELING-PIN)
\* ══════════════════════════════════════════════════════════════════════════════════════
\* Same pin as the TLC module, and the SUBJECT carries it: `docs/CORROBORATION.md` holds
\* `refusal-order` with BOTH of its files at one snapshot. Two engines on two texts would be
\* one reading per snapshot presented as agreement, which is the failure AGENTS.md's retarget
\* rule names. Transcribes spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md (Text = "42A": 0.8.4 as
\* released, into which PROPOSAL-POST-0.8.3.42-A folded as DRAFT 9) and 0.8.3.42
\* (Text = "0.8.3.42": the text -42-A amended), not any summary of either.
\* ══════════════════════════════════════════════════════════════════════════════════════
\*
\* THE TEXT. RefusalOrder.tla's header quotes every sentence this module reads, verbatim, at both
\* snapshots, and is the one copy `make quotecheck` gates; this port takes them from there and
\* does not restate them. Its "WHAT MOVED AT v0.8.3.41 -> v0.8.3.42" (the `bound` input and
\* its finding) and its "P7" (a `CLOSE` before the `authenticate`) are ported here.
\*
\* "39C" is the v0.8.3.39 text with -39-C DRAFT 1's C4-C6 in place, exactly as RefusalOrder.tla
\* states them (protocol `48f15b9`, PROPOSAL-POST-0.8.3.39-C, its sections 4 to 6). Those three
\* sentences are a PROPOSAL, not spec-data; this port takes them from the TLC module's header and
\* does not re-derive them. V-1 (the rate step) has no text, so it is not in "39C".
\*
\* "42A" is the pin. The 42A SEMANTICS BELOW ARE -42-A DRAFT 3's OBLIGATIONS UNCHANGED (as
\* RefusalOrder.tla transcribes them), with one addition the TLC module made at DRAFT 5: H compares
\* §4.2 before the responder's first frame too. No later draft moved an answer this model
\* observes. Read through the pin's references, "the frame §4.2 answers" is: after the responder's
\* first frame, before establishment, an `authenticate` (by `uri`/`operation`), within the size /
\* depth bounds (`~bound`), not pipelined behind a refused one (`~behind`). That is the set DRAFT
\* 3's sentences named, which is why the operators below did not move. Under "42A" Classify is
\* moot (the scope decides before step 1a is reached); both values are run. -39-C V-1 stays in
\* -39-C (-42-A §3), so RenewRate is still expected violated. NOT IN THE MODEL from -42-A: P4's
\* counting / holding (PreAuthBytes), a refused `authenticate`'s `CLOSE`, drain and deadline
\* (RefusedClose), P5 (the admission row's arm (4d)), P6 (the conformance rows), and the
\* EXECUTE_RESPONSE root (not an input here).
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
\* Step 1a's `params` format arm (0.8.4.14) is read into step 1a's boolean, as RefusalOrder.tla says.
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
  Text          \* "0.8.3.42" (the pin), "39C" (0.8.3.39 with -39-C C4-C6), or
                \* "42A" (the pin with -42-A in place; DRAFT 5, DRAFT 3's obligations)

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
  IF Text = "42A" /\ i.phase # "est" /\ (i.op # "authenticate" \/ i.bound) THEN SILENT  \* P2, P3
  ELSE IF i.preAdm THEN "preadmission"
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
  /\ Text = "42A" => /\ i.phase # "preHello"                       \* "after the responder's first frame"
                     /\ \/ i.phase = "est"                           \* "on an established session"
                        \/ i.op = "authenticate" /\ ~i.bound /\ ~i.behind  \* "the frame §4.2 answers"

\* ---------------- §4.2: answered or not, before establishment ----------------
\* Defined only before establishment, where §4.2 speaks. Before the responder's first frame it is
\* read only by H, under "42A" (as in RefusalOrder.tla): §4.2 names that case itself.
\* @type: ({ phase: Str, behind: Bool, preAdm: Bool, op: Str, member: Bool, struct: Bool, proto: Bool, hash: Bool, key: Bool, rate: Bool, bound: Bool }) => Bool;
Answered42(i) ==
  IF i.phase = "preHello" THEN FALSE           \* §4.2: "any frame received before the responder's first frame"
  ELSE IF i.bound /\ Text \in {"0.8.3.42", "42A"} THEN FALSE     \* no byte, "whatever the frame" (0.8.3.42)
  ELSE IF i.behind THEN FALSE                  \* "discarded unanswered, never admitted"
  ELSE IF i.op # "authenticate" THEN FALSE     \* "a frame that is not an `authenticate`" ends it
  ELSE Order(i) # SERVED                       \* "A refused `authenticate` ... is answered"

\* ---------------- §4.11: answered or not, for a pre-admission refusal ----------------
\* "yes" / "no" where §4.11 says; "none" where its obligation does not reach the frame.
\* @type: ({ phase: Str, behind: Bool, preAdm: Bool, op: Str, member: Bool, struct: Bool, proto: Bool, hash: Bool, key: Bool, rate: Bool, bound: Bool }) => Str;
Answered411(i) ==
  IF i.phase = "preHello" THEN "no"                                  \* 0.8.3.42: no byte; pin: §4.2
  ELSE IF i.phase = "est" THEN "yes"
  ELSE IF i.bound /\ Text \in {"0.8.3.42", "42A"} THEN "no"           \* "is not answered" (0.8.3.42)
  ELSE IF i.behind THEN (IF Text \in {"39C", "42A"} THEN "no" ELSE "yes") \* C4; -42-A "discarded unanswered"
  ELSE IF i.op = "authenticate" THEN "yes"
  ELSE IF Text = "42A" THEN "no"                                     \* "§4.2 governs every other frame"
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
  /\ Text \in {"0.8.3.42", "39C", "42A"}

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

\* C'Bounds. C' without the size / depth / unreadable class: green; C' is the FINDING at 0.8.3.42.
PreAdmAgreesWithOrderAfterHelloInBounds ==
  (inp.phase # "preHello" /\ inp.preAdm /\ ~inp.bound /\ Answered411(inp) # "none")
    => ((Answered411(inp) = "yes") = Answered47(inp))

\* C''. C with the frames §4.2 discards left out (pipelined behind a refused `authenticate`).
\* Under "39C" this holds and C does not: C4 narrows §4.11 to agree with §4.2, and §4.7's emission
\* sentence, as C5 words it, still reaches the discarded frame's pre-admission row.
PreAdmAgreesWithOrderUnlessDiscarded ==
  (inp.preAdm /\ ~inp.behind /\ Answered411(inp) # "none") => ((Answered411(inp) = "yes") = Answered47(inp))

\* F. v0.8.3.42 §4.11's "a refusal there is a close with no byte" (the pin: §4.2's "any frame
\* received before the responder's first frame"), before the responder's first frame, read
\* against §4.7's emission sentence for every refusal, not only a pre-admission one.
NoByteBeforeHello == inp.phase = "preHello" => ~Answered47(inp)

\* H. -42-A's claim, stated whole: before establishment §4.7's emission sentence, §4.2 and §4.11
\* give every REFUSED input ONE answer -- answered, or no byte -- whatever it fails, pre-admission
\* or not. (An input the order serves is not a refusal; §4.11's "yes" there is scope, not answer.)
\* Under "42A" §4.11 speaks on every such input, so no "none" escapes the comparison.
OneAnswerBeforeEstablishment ==
  (inp.phase # "est" /\ Order(inp) # SERVED) =>
    /\ Answered411(inp) # "none"
    /\ Answered47(inp) = (Answered411(inp) = "yes")
    /\ Answered47(inp) = Answered42(inp)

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

\* ---------------- P7: a `CLOSE` received before the `authenticate` ----------------
\* RefusalOrder.tla's operators, by name and body (its header, "P7", quotes both homes at both
\* snapshots). The phase is read off `inp`, as in the twin.
ClosePhases == {"preHello", "preEst"}
CloseReply42(ph) == FALSE
CloseReply40(ph) == IF Text = "42A" THEN CloseReply42(ph) ELSE TRUE
CloseBeforeAuthOneAnswer ==
  inp.phase \in ClosePhases => CloseReply40(inp.phase) = CloseReply42(inp.phase)
CloseBeforeAuthNoByte ==
  inp.phase \in ClosePhases => (~CloseReply40(inp.phase) /\ ~CloseReply42(inp.phase))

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
\* GREEN under the classification reading, v0.8.3.42 text. RefusalOrder.cfg's constants, and those
\* of the 0.8.3.42 witnesses and of the BeforeHello / Pipelined / RenewRate findings: those
\* findings change NOTHING, so they run on this cinit (the enumeration tables' shape 1).
ConstInitOK ==
  /\ Classify = TRUE
  /\ StructFirst = FALSE
  /\ Text = "0.8.3.42"

\* FINDING (reading): the order read literally, v0.8.3.42 text. RefusalOrderLiteral.cfg.
ConstInitLiteral ==
  /\ Classify = FALSE
  /\ StructFirst = FALSE
  /\ Text = "0.8.3.42"

\* NEG CONTROL: step 4 judged before steps 2 and 3, v0.8.3.42 text. RefusalOrderStructFirstBug.cfg.
ConstInitBugStructFirst ==
  /\ Classify = TRUE
  /\ StructFirst = TRUE
  /\ Text = "0.8.3.42"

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
\* GREEN at the pin, read literally. RefusalOrder42A.cfg, and the
\* constants of RefusalOrder42APipeWitness / 42ABoundWitness / 42ARenewRate.
ConstInit42A ==
  /\ Classify = FALSE
  /\ StructFirst = FALSE
  /\ Text = "42A"

\* GREEN at the pin, classification reading. RefusalOrder42AClassify.cfg.
ConstInit42AClassify ==
  /\ Classify = TRUE
  /\ StructFirst = FALSE
  /\ Text = "42A"

\* NEG CONTROL: the pin's text with step 4 before steps 2 and 3. RefusalOrder42AStructFirstBug.cfg.
ConstInit42ABugStructFirst ==
  /\ Classify = FALSE
  /\ StructFirst = TRUE
  /\ Text = "42A"
\* FINDING (v0.8.3.42; -42-A P7): a `CLOSE` before the `authenticate`, two homes, two answers.
\* RefusalOrderCloseBeforeAuth.cfg.
ConstInitCloseBeforeAuth ==
  /\ Classify = TRUE
  /\ StructFirst = FALSE
  /\ Text = "0.8.3.42"
====
