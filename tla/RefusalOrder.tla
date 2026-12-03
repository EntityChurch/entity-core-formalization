---- MODULE RefusalOrder ----
\* MODELING-PIN-OVERRIDE: v0.8.3.41
\*
\* §4.7's refusal order on the connect path, read against the three other sections that say
\* whether a refused frame is ANSWERED: §4.2 (before establishment), §4.11 (pre-admission) and
\* §4.7's own emission sentence. Each section's rule is transcribed on its own, as an operator
\* from one input to one observable outcome, and the invariants ask whether they agree on every
\* input. A model of ONE section would only restate it; the disagreements are between sections.
\* Transcribed from spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md, not from any summary of it:
\*
\*   §4.2   "Before establishment the responder accepts only `authenticate` and what is
\*           pipelined behind it (0.8.3.26). Anything else ends the session with no frame. A
\*           refused `authenticate` is answered, then the responder drains and closes; EXECUTEs
\*           pipelined behind it are discarded, never admitted."
\*   §4.7   "Refusal order across rows [MUST] (0.8.3.5). An input that fails more than one row is
\*           refused by the first failure in this order": 1 pre-admission (every §4.11 cause);
\*           1a member types, 400 invalid_request -- "Before establishment, a frame is an
\*           `authenticate` when its `uri` and `operation` say so; every other member is judged
\*           by member types, and an `authenticate` refused there is refused as this section
\*           refuses an `authenticate`. A frame whose `uri` or `operation` is not text is anything
\*           else, and ends the session (§4.2)."; 2 operation, 501 unsupported_operation on an
\*           established session, and "Before establishment no operation but `authenticate` is
\*           answered: any other ends the session with no frame (§4.2)"; 3 session state, 409
\*           connection_already_established; 4 structure, 400 invalid_request; 5 protocols, 400
\*           incompatible_protocol; 6 hash_formats, 400 incompatible_hash_format; 7 key types,
\*           400 unsupported_key_type.
\*          "Because this step follows steps 2 and 3, an unimplemented operation is still `501`
\*           and a second `authenticate` still `409`, whatever these members hold."
\*          "A conformance check asserting a negotiation row -- rather than this order -- MUST
\*           present a declaration that fails that dimension only."
\*          "The responder MUST emit the coded error EXECUTE_RESPONSE before closing on any of
\*           the above (§4.6 status boundary)." -- the rows above include non_canonical_ecf and
\*           unsupported_content_hash_format, both pre-admission.
\*   §4.10  "(h) handshakes begun per second, SHOULD also per source. `connect:renew` counts
\*           against (h) and is refused 429 `rate_limited` past it." Its error-code table:
\*           "`rate_limited` | 429 | `connect:renew` past the handshake-rate bound (§4.10(h))".
\*           §4.7's order and its table carry no 429 and no rate step.
\*   §4.11  "This section's coded-frame obligation applies on an established session, and to
\*           `authenticate` and what is pipelined behind it. Before the responder's first frame
\*           has been sent no frame can be authenticated, so a refusal there is a close with no
\*           byte (§4.0)." and "A peer that refuses a frame pre-admission MUST put a coded,
\*           signed EXECUTE_RESPONSE on the wire [MUST]".
\*
\* THE ONE READING THE MODEL HAS TO CHOOSE, and it carries both as a constant:
\*   Classify = TRUE   before establishment, the frame is classified by `uri`/`operation` first,
\*                     and only an `authenticate` reaches step 1a (1a's own sentence, read as a
\*                     scope).
\*   Classify = FALSE  the order read literally: the first failing step, 1a before 2, whatever
\*                     the frame is.
\*
\* THE TEXT (Text). "landed" is 0.8.3.39 as above. "39C" is the landed text with -39-C DRAFT 1's
\* three sentences (protocol `48f15b9`, PROPOSAL-POST-0.8.3.39-C, its sections 4 to 6) in place:
\*   C4 §4.11 "This section's coded-frame obligation applies on an established session, to
\*      `authenticate`, and to what is pipelined behind an `authenticate` the responder accepts.
\*      What is pipelined behind a refused `authenticate` is discarded unanswered (§4.2)."
\*   C5 §4.7 "Once its first frame has been sent, the responder MUST emit the coded error
\*      EXECUTE_RESPONSE before closing on any of the above (§4.6 status boundary). Before it, a
\*      refusal is a close with no byte (§4.11)."
\*   C6 §4.7 1a, appended: "A frame that is not an `authenticate` is judged by step 2 first, and
\*      ends the session whatever its other members hold."
\* V-1 (§4.7 gains the rate step) has a direction and no text yet, so it is not in "39C".
\*
\* D11 -- NOT IN THE MODEL. Which §4.11 cause, and its code: one boolean, PreAdm, for a frame that
\* decoded and was consumed whole (a desynchronized stream forces the close, §4.11, and is not
\* modeled). §4.6 steps 1-3 (the session proof) after step 7: their 401 rows are not in the
\* order and the frame here passes them. EXECUTEs off the connect path on an established
\* session (§5.2's order) are out of the input set. The consecutive-refusal bound (§4.11 MAY)
\* and the choice to close afterwards are not observable here: only answered-or-not is.
EXTENDS Naturals

CONSTANTS Classify,
          StructFirst,  \* NEG CONTROL when TRUE: step 4 judged before steps 2 and 3
          Text          \* "landed" (0.8.3.39) or "39C" (with -39-C C4-C6)

Phases == {"preHello", "preEst", "est"}
\* What the frame's `uri` and `operation` say. "notText": either is not a text string.
Ops == {"authenticate", "implemented", "unimplemented", "notText"}

Inputs == [phase : Phases,
           behind : BOOLEAN,     \* pipelined behind an `authenticate` this responder refused
           preAdm : BOOLEAN,     \* fails a §4.11 cause; decoded and consumed whole
           op : Ops,
           member : BOOLEAN,     \* a member not of its declared type (step 1a)
           struct : BOOLEAN,     \* step 4
           proto : BOOLEAN,      \* step 5
           hash : BOOLEAN,       \* step 6
           key : BOOLEAN,        \* step 7
           rate : BOOLEAN]       \* a `connect:renew` past §4.10 (h)'s handshake-rate bound

\* Pipelining is a pre-establishment fact, and a refused `authenticate` is one at preEst.
\* (h)'s 429 is defined for `renew`, an implemented connect operation on an established session.
WellFormed(i) ==
  /\ i.behind => i.phase = "preEst"
  /\ i.rate => (i.phase = "est" /\ i.op = "implemented")

VARIABLE inp
Init == inp \in {i \in Inputs : WellFormed(i)}
Next == UNCHANGED inp
Spec == Init /\ [][Next]_inp

SILENT == "silent"
SERVED == "served"

\* ---------------- §4.7: the order, to a code ----------------
\* The first failing step's code, or SILENT where the step itself ends the session with no frame.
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
Answered47(i) ==
  /\ Order(i) \notin {SILENT, SERVED}
  /\ ~(Text = "39C" /\ i.phase = "preHello")                      \* C5: "Before it, ... no byte"

\* ---------------- §4.2: answered or not, before establishment ----------------
\* Defined only before establishment, where §4.2 speaks.
Answered42(i) ==
  IF i.behind THEN FALSE                       \* "discarded, never admitted"
  ELSE IF i.op # "authenticate" THEN FALSE     \* "Anything else ends the session with no frame"
  ELSE Order(i) # SERVED                       \* "A refused `authenticate` is answered"

\* ---------------- §4.11: answered or not, for a pre-admission refusal ----------------
\* TRUE / FALSE where §4.11 says; "none" where its obligation does not reach the frame.
Answered411(i) ==
  IF i.phase = "preHello" THEN "no"                                  \* "a close with no byte"
  ELSE IF i.phase = "est" THEN "yes"
  ELSE IF i.behind THEN (IF Text = "39C" THEN "no" ELSE "yes")     \* C4: "discarded unanswered"
  ELSE IF i.op = "authenticate" THEN "yes"
  ELSE "none"

\* ---------------- §4.10 (h): the renew past the rate bound ----------------
Answer410h(i) == "429 rate_limited"

\* ---------------- the properties ----------------
TypeOK == inp \in Inputs /\ WellFormed(inp) /\ Text \in {"landed", "39C"}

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

\* C''. C with the frames §4.2 discards left out (pipelined behind a refused `authenticate`). Under
\* "39C" this holds and C does not: C4 narrows §4.11 to agree with §4.2, and §4.7's emission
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
\* §4.7 has no step that yields 429, so this is violated on every such input: a responder that
\* follows §4.7's table serves it, or refuses it at step 4-7, where §4.10 says 429.
RenewRateAgreesWithOrder ==
  (inp.rate /\ ~inp.preAdm /\ ~inp.member) => Order(inp) = Answer410h(inp)

\* ---------------- non-vacuity ----------------
\* Each MUST be violated: the input set reaches the row.
WitnessNo501 == Order(inp) # "501 unsupported_operation"
WitnessNoKeyRow == Order(inp) # "400 unsupported_key_type"
WitnessNoPipelinedPreAdm == ~(inp.behind /\ inp.preAdm)
WitnessNoRenewPastRate == ~inp.rate
====
