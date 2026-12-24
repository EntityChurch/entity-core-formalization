---- MODULE RefusalOrder ----
\* TRACK PIN: v0.8.4.18 (spec-data/MODELING-PIN)
\*
\* §4.7's refusal order on the connect path, read against the three other sections that say
\* whether a refused frame is ANSWERED: §4.2 (before establishment), §4.11 (pre-admission) and
\* §4.7's own emission sentence. Each section's rule is transcribed on its own, as an operator
\* from one input to one observable outcome, and the invariants ask whether they agree on every
\* input. A model of ONE section would only restate it; the disagreements are between sections.
\* Transcribed from spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md (Text = "42A", the pin: 0.8.4 as
\* released) and 0.8.3.42 (Text = "0.8.3.42": the text
\* PROPOSAL-POST-0.8.3.42-A amended before it folded into 0.8.4 as DRAFT 9), first at
\* v0.8.3.39, not from any summary of it. The sections as they stood at v0.8.3.42, which the
\* "0.8.3.42" rows read:
\*
\*   §4.2 at v0.8.3.42: "Before establishment the responder accepts only `authenticate` and
\*           what is pipelined behind it (0.8.3.26). Anything else ends the session with no byte:
\*           no `CLOSE` and no frame is sent, and the transport ends (0.8.3.42)." And, v0.8.3.42:
\*           "A frame refused before establishment for its size (§4.10(a), (g)) or its nesting
\*           depth (§4.10(d)) ends the session with no byte, whatever the frame (0.8.3.42): both
\*           are judged before its `uri` and `operation` can be read. A refused `authenticate` —
\*           one that fails a §4.11 cause included — is answered with §4.7's coded refusal, then
\*           the responder drains and closes; EXECUTEs pipelined behind it are discarded, never
\*           admitted."
\*   §4.7   "Refusal order across rows [MUST]. An input that fails more than one row is
\*           refused by the first failure in this order": 1 pre-admission (every §4.11 cause);
\*           1a member types, 400 invalid_request -- at v0.8.3.42: "Before establishment, a
\*           frame is an `authenticate` when its `uri` and `operation` say so; every other member
\*           is judged by member types, and an `authenticate` refused there is refused as this
\*           section refuses an `authenticate`. A frame whose `uri` or `operation` is not text is
\*           anything else, and ends the session with no byte (§4.2)."; 2 operation, 501
\*           unsupported_operation on an established session, and at v0.8.3.42 "Before
\*           establishment no operation but `authenticate` is answered: any other ends the
\*           session with no byte (§4.2)"; 3 session state, 409
\*           connection_already_established; 4 structure, 400 invalid_request; 5 protocols, 400
\*           incompatible_protocol; 6 hash_formats, 400 incompatible_hash_format; 7 key types,
\*           400 unsupported_key_type.
\*          "Because this step follows steps 2 and 3, an unimplemented operation is still `501`
\*           and a second `authenticate` still `409`, whatever these members hold."
\*          At v0.8.3.42: "The responder MUST emit the coded error EXECUTE_RESPONSE before
\*           any close it chooses on any of the above (§4.6 status boundary). This orders the
\*           response before a close; it obliges no close (0.8.3.42). A refusal on an established
\*           session (`409`, `501`) ends nothing." -- the rows above include every §4.11 cause
\*           (step 1), size and nesting depth among them, all pre-admission.
\*   §4.10  "(h) handshakes begun per second, SHOULD also per source. `connect:renew` counts
\*           against (h) and is refused **429 `rate_limited`** past it." §4.7's order and its
\*           table carry no 429 and no rate step.
\*   §4.11 at v0.8.3.42: "This section's coded-frame obligation applies on an established
\*           session, and to `authenticate` and what is pipelined behind it. Before establishment
\*           a frame is an `authenticate` when its `uri` and `operation` say so (§4.7 step 1a), and
\*           one refused for its size or nesting depth (§4.10(a), (d), (g)) is not answered: every
\*           frame before establishment other than an `authenticate` within those bounds ends the
\*           session with no byte (§4.2; 0.8.3.42). Before the responder's first frame has been
\*           sent no frame can be authenticated, so a refusal there is a close with no byte
\*           (§4.0)." and "A peer that refuses a frame pre-admission MUST put a coded,
\*           signed EXECUTE_RESPONSE on the wire [MUST]".
\*
\* WHAT MOVED AT v0.8.3.41 -> v0.8.3.42. §4.2 and §4.11 end a frame
\* refused before establishment for its size or nesting depth with no byte, "whatever the frame",
\* and a frame whose `uri` and `operation` cannot be read with it. §4.7's step 1 is still "every
\* §4.11 cause" and its emission sentence still covers "any of the above". The input `bound` is
\* that class of §4.11 cause. So C' (PreAdmAgreesWithOrderAfterHello), green at v0.8.3.41, is a
\* FINDING at v0.8.3.42 (RefusalOrderBoundAnswered.cfg): the same shape as
\* RefusalOrderBeforeHello, §4.7's emission sentence reaching a frame another section ends with no
\* byte. C'Bounds is C' without `bound`, and is the green row. The pipelined arm reads §4.11's
\* scope sentence ("and to `authenticate` and what is pipelined behind it"); §4.11's next
\* sentence disagrees with it, and tla/ConnCodes.tla carries that (ConnCodesPipeAnswered /
\* ConnCodesPipeNoByte). The "39C" text is the v0.8.3.39 base with -39-C's drafts, so `bound`
\* has no carve-out under it.
\*
\* THE ONE READING THE MODEL HAS TO CHOOSE, and it carries both as a constant:
\*   Classify = TRUE   before establishment, the frame is classified by `uri`/`operation` first,
\*                     and only an `authenticate` reaches step 1a (1a's own sentence, read as a
\*                     scope).
\*   Classify = FALSE  the order read literally: the first failing step, 1a before 2, whatever
\*                     the frame is.
\*
\* THE TEXT (Text). "0.8.3.42" is v0.8.3.42, as above. "39C" is the v0.8.3.39 text with -39-C
\* DRAFT 1's three sentences (protocol `48f15b9`, PROPOSAL-POST-0.8.3.39-C, its sections 4 to 6)
\* in place:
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
\* "42A" IS THE PIN: spec-data/v0.8.4, into which PROPOSAL-POST-0.8.3.42-A folded (it took over
\* -39-C C4-C6). Written as a draft overlay at DRAFT 3, re-read at DRAFT 5 and at the fold, and
\* the value keeps its name. No answer this module reads moved after DRAFT 3, so the functions
\* below are DRAFT 3's. H compares §4.2 before the responder's first frame too. NOT IN THE MODEL
\* under "42A": Order's 42A guard is DRAFT 3's scope (not an `authenticate`, or past the bounds),
\* narrower than the pin's "the frame §4.2 answers"; a frame before the first frame or behind a
\* refused `authenticate` still gets a code from Order and is silenced by Answered47's guards, so
\* every answer is the pin's while Order's value on those inputs is not "not judged". A second
\* `authenticate` before establishment has no input. The pin's sentences, verbatim:
\*   §4.2  "Before establishment the responder answers one frame: the session's first
\*         `authenticate`, if it arrives after the responder's first frame and within the size and
\*         nesting-depth bounds." "Every other frame before establishment, and a
\*         `CLOSE` received before the `authenticate`, ends the session with no byte (§4.0), and
\*         the transport ends." "Among them: a frame past the size bound (§4.10(a),
\*         (g)) or the nesting-depth bound (§4.10(d)), whatever the frame, since both are judged
\*         before its `uri` and `operation` can be read; a frame whose root is an EXECUTE_RESPONSE;
\*         any frame received before the responder's first frame; and a frame that is not an
\*         `authenticate`, whatever cause of §4.7 or §4.11 it would also fail." "is answered with
\*         §4.7's coded refusal, and the responder then closes as §4.0 closes a session" "if it is
\*         refused, what follows is discarded unanswered, never admitted."
\*   §4.7  order: "the order in which the responder can know each fact. Before establishment it
\*         applies only to the frame §4.2 answers:"
\*   §4.7  1a: "**Before establishment, the `authenticate` §4.2 answers has every member but its
\*         `uri` and `operation` judged here, and one refused here is refused as this section
\*         refuses an `authenticate`.**"
\*   §4.7  emission: "The responder MUST emit the coded error EXECUTE_RESPONSE before any close it
\*         chooses on any of the above (§4.6 status boundary): on an established session, and
\*         before establishment to the frame §4.2 answers. §4.2 governs every other frame before
\*         establishment."
\*   §4.11 "This section's coded-frame obligation applies on an established session, and before
\*         establishment to the frame §4.2 answers; §4.2 governs every other frame before
\*         establishment." So under "42A" §4.11 answers every frame before establishment by
\*         reference, and Answered411 is "no" (never "none") for a frame that is not an
\*         `authenticate`.
\* Under "42A" Classify is moot: the scope sentence decides before step 1a is reached. Both
\* values are run. -39-C V-1 stays in -39-C (-42-A §3), so RenewRate is still expected violated.
\*
\* P7, A `CLOSE` BEFORE THE `authenticate` (added at the fold). A `CLOSE` is a transport message,
\* not a frame (§4.0), so it is not an input of `inp`: no step of §4.7 and no cause of §4.11
\* reads it. Two homes say what it gets before establishment, each transcribed as its own operator
\* from the phase to whether the responder sends a byte (CloseReply40, CloseReply42 below). At
\* v0.8.3.42 they disagree: §4.0 Close (3) ends "On either, the receiver answers what it
\* admitted and sends its own `CLOSE`." with no exception, and §4.2's "Anything else" sends "no
\* `CLOSE`". That is RefusalOrderCloseBeforeAuth.cfg, a FINDING the fold resolves: at the pin
\* §4.0 Close (3) ends "sends its own `CLOSE`; before establishment §4.2 governs." The "39C" text
\* is not read for P7; no 39C cfg asserts it.
\*
\* D11 -- NOT IN THE MODEL. Which §4.11 cause, and its code: one boolean, PreAdm, for a frame that
\* decoded and was consumed whole (a desynchronized stream forces the close, §4.11, and is not
\* modeled). §4.6 steps 1-3 (the session proof) after step 7: their 401 rows are not in the
\* order and the frame here passes them. EXECUTEs off the connect path on an established
\* session (§5.2's order) are out of the input set. The consecutive-refusal bound (§4.11 MAY)
\* and the choice to close afterwards are not observable here: only answered-or-not is.
\* Step 1a's second arm (0.8.4.14, -L L1: "a `params` whose `content_hash` is under a format the peer
\* does not run, once every member is well-typed, `400 unsupported_content_hash_format`") is read
\* into `member`: a frame failing it fails step 1a, after any member-type failure and before step 2,
\* so every answered-or-not verdict is unchanged, and no property reads step 1a's code. Re-read at
\* the pin, 0.8.4.17: step 7 and the emission and scope sentences did not move.
EXTENDS Naturals

CONSTANTS Classify,
          StructFirst,  \* NEG CONTROL when TRUE: step 4 judged before steps 2 and 3
          Text          \* "0.8.3.42" (the pin), "39C" (0.8.3.39 with -39-C C4-C6), or
                        \* "42A" (the pin with -42-A DRAFT 5 §2)

Phases == {"preHello", "preEst", "est"}
\* What the frame's `uri` and `operation` say. "notText": either is not a text string.
Ops == {"authenticate", "implemented", "unimplemented", "notText"}

Inputs == [phase : Phases,
           behind : BOOLEAN,     \* pipelined behind an `authenticate` this responder refused
           preAdm : BOOLEAN,     \* fails a §4.11 cause; decoded and consumed whole
           bound : BOOLEAN,      \* that cause is size or nesting depth, or `uri`/`operation`
                                 \* cannot be read (§4.2's "whatever the frame" class, pin and 0.8.3.42)
           op : Ops,
           member : BOOLEAN,     \* fails step 1a: a member not of its declared type, or a `params`
                                 \* under a format the peer does not run (0.8.4.14)
           struct : BOOLEAN,     \* step 4
           proto : BOOLEAN,      \* step 5
           hash : BOOLEAN,       \* step 6
           key : BOOLEAN,        \* step 7
           rate : BOOLEAN]       \* a `connect:renew` past §4.10 (h)'s handshake-rate bound

\* Pipelining is a pre-establishment fact, and a refused `authenticate` is one at preEst.
\* (h)'s 429 is defined for `renew`, an implemented connect operation on an established session.
WellFormed(i) ==
  /\ i.behind => i.phase = "preEst"
  /\ i.bound => i.preAdm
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
Answered47(i) ==
  /\ Order(i) \notin {SILENT, SERVED}
  /\ ~(Text = "39C" /\ i.phase = "preHello")                      \* C5: "Before it, ... no byte"
  /\ Text = "42A" => /\ i.phase # "preHello"                       \* "Before its first frame"
                     /\ \/ i.phase = "est"                           \* "on an established session"
                        \/ i.op = "authenticate" /\ ~i.bound /\ ~i.behind

\* ---------------- §4.2: answered or not, before establishment ----------------
\* Defined only before establishment, where §4.2 speaks. Before the responder's first frame it is
\* read only by H, under "42A": the pin's §4.2 names that case ("any frame received before the
\* responder's first frame"), and H compared only "preEst" until DRAFT 5's re-read. The comments
\* quote the pin; v0.8.3.42's words for each arm are in the header.
Answered42(i) ==
  IF i.phase = "preHello" THEN FALSE           \* "any frame received before the responder's first frame"
  ELSE IF i.bound /\ Text \in {"0.8.3.42", "42A"} THEN FALSE     \* no byte, "whatever the frame" (0.8.3.42)
  ELSE IF i.behind THEN FALSE                  \* "discarded unanswered, never admitted"
  ELSE IF i.op # "authenticate" THEN FALSE     \* "a frame that is not an `authenticate`" ends it
  ELSE Order(i) # SERVED                       \* the `authenticate` refused "is answered"

\* ---------------- §4.11: answered or not, for a pre-admission refusal ----------------
\* TRUE / FALSE where §4.11 says; "none" where its obligation does not reach the frame.
Answered411(i) ==
  IF i.phase = "preHello" THEN "no"                                  \* 0.8.3.42: no byte; pin: §4.2
  ELSE IF i.phase = "est" THEN "yes"
  ELSE IF i.bound /\ Text \in {"0.8.3.42", "42A"} THEN "no"           \* not answered (0.8.3.42)
  ELSE IF i.behind THEN (IF Text \in {"39C", "42A"} THEN "no" ELSE "yes") \* C4; -42-A "not at all"
  ELSE IF i.op = "authenticate" THEN "yes"
  ELSE IF Text = "42A" THEN "no"                                     \* "every frame ... other than"
  ELSE "none"

\* ---------------- §4.10 (h): the renew past the rate bound ----------------
Answer410h(i) == "429 rate_limited"

\* ---------------- the properties ----------------
TypeOK == inp \in Inputs /\ WellFormed(inp) /\ Text \in {"0.8.3.42", "39C", "42A"}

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

\* C'Bounds. C' without the size / depth / unreadable class (0.8.4): green. With C' a FINDING
\* (RefusalOrderBoundAnswered.cfg), the pair confines the disagreement to that class.
PreAdmAgreesWithOrderAfterHelloInBounds ==
  (inp.phase # "preHello" /\ inp.preAdm /\ ~inp.bound /\ Answered411(inp) # "none")
    => ((Answered411(inp) = "yes") = Answered47(inp))

\* C''. C with the frames §4.2 discards left out (pipelined behind a refused `authenticate`). Under
\* "39C" this holds and C does not: C4 narrows §4.11 to agree with §4.2, and §4.7's emission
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
\* §4.7 has no step that yields 429, so this is violated on every such input: a responder that
\* follows §4.7's table serves it, or refuses it at step 4-7, where §4.10 says 429.
RenewRateAgreesWithOrder ==
  (inp.rate /\ ~inp.preAdm /\ ~inp.member) => Order(inp) = Answer410h(inp)

\* ---------------- P7: a `CLOSE` received before the `authenticate` ----------------
\* Not an input of `inp` (header, "P7"): a `CLOSE` is a transport message, so each home is an
\* operator from the phase it arrives in to whether the responder answers it with a byte. The
\* properties read the phase off `inp` (each input's phase is one a `CLOSE` could arrive in), so
\* every phase before establishment is checked. "39C" is read as "0.8.3.42" and asserted by no cfg.
ClosePhases == {"preHello", "preEst"}

\* §4.2. v0.8.3.42: "Anything else ends the session with no byte: no `CLOSE` and no frame is
\* sent". The pin: "Every other frame before establishment, and a `CLOSE` received before the
\* `authenticate`, ends the session with no byte (§4.0)", where §4.0 defines it: "No byte,
\* wherever this document ends a session with it, means no transport message is sent, neither a
\* `CLOSE` nor a frame".
CloseReply42(ph) == FALSE

\* §4.0 Close (3). v0.8.3.42: "On either, the receiver answers what it admitted and sends its
\* own `CLOSE`." -- before establishment it has admitted nothing, and the `CLOSE` is a byte. The
\* pin: "the receiver answers what it admitted and sends its own `CLOSE`; before establishment §4.2
\* governs." -- so it is §4.2's answer.
CloseReply40(ph) == IF Text = "42A" THEN CloseReply42(ph) ELSE TRUE

\* P7. The two homes give a `CLOSE` before the `authenticate` one answer. FINDING at "0.8.3.42"
\* (RefusalOrderCloseBeforeAuth.cfg); green at the pin.
CloseBeforeAuthOneAnswer ==
  inp.phase \in ClosePhases => CloseReply40(inp.phase) = CloseReply42(inp.phase)

\* P7-a, as -42-A's row states it: "the transport ends with no byte; never a `CLOSE` in reply".
CloseBeforeAuthNoByte ==
  inp.phase \in ClosePhases => (~CloseReply40(inp.phase) /\ ~CloseReply42(inp.phase))

\* ---------------- non-vacuity ----------------
\* Each MUST be violated: the input set reaches the row.
WitnessNo501 == Order(inp) # "501 unsupported_operation"
WitnessNoKeyRow == Order(inp) # "400 unsupported_key_type"
WitnessNoPipelinedPreAdm == ~(inp.behind /\ inp.preAdm)
WitnessNoRenewPastRate == ~inp.rate
WitnessNoBoundPreEst == ~(inp.bound /\ inp.phase = "preEst")
====
