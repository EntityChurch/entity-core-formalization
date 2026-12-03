---- MODULE PreAuthBytes ----
\* TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
\*
\* §4.10 (g), the bytes a responder receives before establishment, read against §4.6's
\* pipelining. One honest initiator, one responder, every schedule of the responder's reads
\* against its decision on `authenticate`. Transcribed from spec-data/v0.8.3.39, re-validated at
\* spec-data/v0.8.4-prefold, and read at the pin, spec-data/v0.8.4 (0.8.4 as released, into which
\* PROPOSAL-POST-0.8.3.42-A folded as DRAFT 9), not from any summary of them:
\*
\*   §4.10  "(e)–(h) Pre-authentication bounds (MUST, each finite and declared; past each,
\*           close with no byte) (0.8.3.26)." "(g) bytes received before establishment,
\*           counting every byte of the session's input from its first, the channel binding's
\*           own exchange included (0.8.3.27; RECOMMENDED 64 KiB, which covers every registered
\*           binding's exchange), so that the bound means the same to a responder under every
\*           binding, and counting through the last byte of the session's first `authenticate`
\*           and the protection that follows it in the unit its binding reads whole (§4.0), and
\*           none of the bytes that unit carries after it (§4.2);"
\*   §4.6   "the initiator sends `authenticate` ... and MAY pipeline EXECUTEs behind it."
\*   §4.2   "the responder decides the `authenticate` before it acts on any byte past it, and
\*           until then holds no input past the unit its binding reads whole (§4.0) that carries
\*           the `authenticate`'s last byte." And: "The drain holds nothing, so §4.10(g) does not
\*           end it, and §4.10(f) does not end it;"
\*   §4.0   "A binding declares: ... how it protects and delimits a transport message, and the
\*           unit it reads whole: the input it must have in full before it delivers any byte of
\*           it, and which bytes of that unit are its protection (§4.10(g));"
\*   §4.7   the order exists so that "two conformant responders never answer one input with
\*           two codes" (-39-C's Requirement line quotes it; §4.7's own sentence is the source).
\* At v0.8.4-prefold, (g) ended at "so that the bound means the same to a responder under every
\* binding", and §4.2 read "Before establishment the responder accepts only `authenticate` and what
\* is pipelined behind it (0.8.3.26)."
\*
\* WHAT IS ASKED. For one input -- the binding's exchange (X bytes), the `authenticate` frame
\* (A), what the initiator pipelines behind it (P), the declared bound (G) -- does every
\* conformant responder give it the same outcome? The prefold text fixes neither when a responder
\* reads nor when it decides, so both are free here: `Read` takes one byte off the channel
\* whenever any is left, and `Decide` may run at any point after the unit carrying the whole
\* `authenticate` is read. The pin fixes both (Count = "toMsg", Hold), and the rows say so.
\*
\* The initiator cannot keep under G on purpose: §3.8's `hello` carries no member for any of
\* (e)-(h) (it declares `skew_ms`; `once_max_ms` left with `once`
\* at 0.8.3.40), so "declared" is the deployment's
\* declaration, and the close it meets carries no byte that would say why.
\*
\* THE UNIT READ WHOLE. The input is laid out as the bytes arrive: X (the binding's exchange and
\* every byte before the `authenticate`'s end that is not the `authenticate`), A (the
\* `authenticate`), then the rest of the unit carrying its last byte -- L bytes the unit carries
\* after it, then T bytes of the unit's own protection after them -- then the remaining P - L
\* pipelined bytes. The binding declares the unit (§4.0); each registered one fits this layout:
\* `ecs` reads each transport message whole ("Its `len16` and its tag are its protection": the
\* `len16` is in X, the tag is T); `tls13` reads each TLS record whole ("Its header, inner content
\* type, padding and tag are its protection": the header is in X, the rest is T, and a later
\* transport message's `len16` and type inside the record are L); `plain` reads each transport
\* message whole and "has no protection" (T = 0). The responder can decide only once it has that
\* unit whole, so `Decide` needs got >= MsgEnd under every Count. That is binding physics, not a
\* reading: with L = T = 0, as in every pin-era cfg, MsgEnd = X + A and nothing about those rows
\* moves. (The names MsgEnd, MsgOverNeverAnswered and "msgRaw" date from -42-A DRAFT 5, which
\* said "transport message"; DRAFT 6 made it the binding's unit, and under `ecs` and `plain` the
\* two are the same.)
\*
\* Count (the reading of "received before establishment"):
\*   "text"    every byte read before the decision, pipelined bytes included -- v0.8.4-prefold.
\*   "toAuth"  bytes up to the end of `authenticate` only -- -42-A DRAFTs 3-4; 0.8.3.39's remedy.
\*   "toMsg"   through the unit, less its L later bytes -- THE PIN.
\*   "msgRaw"  through the unit, L included: a responder that does not leave out the bytes the
\*             unit carries after the `authenticate`. NEGATIVE CONTROL only.
\* Hold: TRUE is the pin's "holds no input past the unit ... until then" (no Read past MsgEnd
\* before the decision); FALSE reads freely (every pin-era cfg, and a control).
\* Drain: "deadline" is the pin's drain, which (g) does not end -- the deadline is a declared
\* clock and, like (f)'s timer, is assumed not to fire before the initiator's input has ended
\* (RefusedClose models both clocks); "g" ends the drain at (g), closing the transport with input
\* unread, which "may destroy the refusal already sent" (-42-A §1): `lost`. NEGATIVE CONTROL only.
\* Pin-era cfgs run "deadline", which is what this module always did ("nothing closes on (g)" after
\* a refusal).
\* Accept: whether the `authenticate` is accepted (TRUE) or refused (FALSE, row P4-b). Decide emits
\* the refusal; the (g) close is a pre-decision event. Rows with "42A" in their names run the pin.
\* Row P4-c, verbatim from -42-A at the fold: "before establishment, an `authenticate` within the
\* bounds, nothing pipelined behind it, whose last byte lies within the responder's declared
\* §4.10(g) bound and whose unit read whole ends past it" -> "the transport ends with no byte;
\* never the `authenticate`'s response."
\*
\* D11 -- NOT IN THE MODEL. Why the `authenticate` is refused (any §4.7 / §4.11 cause within the
\* bounds, a failed proof); which code: RefusalOrder's. A (g) overrun is the one refusal here, and
\* it ends the session with no byte (§4.2, pin and prefold) -- `Read`'s close carries no byte,
\* whatever the frame. A refused `authenticate`'s `CLOSE`, the order of `CLOSE` and drain, the
\* drain's other ends and its required deadline are RefusedClose's. (i), "A dialer's establishment
\* is bounded (MUST) (0.8.3.42)", bounds the initiator and is not modeled; the initiator here always
\* sends. (e) concurrency, (f) the time to the first `authenticate` and (h) the rate are other
\* sessions' and other clocks' bounds; (f)'s timer and the drain deadline are assumed not to fire.
\* Bytes are units; one unit carrying the `authenticate`'s end, with what precedes the
\* `authenticate` in it folded into X; units after it are not delimited (Hold only needs where the
\* carrying one ends). That a transport closed with input unread destroys the refusal is taken from
\* -42-A §1 as a possibility, and `lost` marks every such close: the binding's actual behaviour (RST
\* or not) is not modeled. The responder's own first frame is not counted (it is output, not
\* "input"). Back-pressure is a schedule: a responder that stops reading until it decides is the
\* schedule in which Decide runs first. What a responder holds is not observable to an initiator
\* (-42-A §4): UncountedBounded is a claim about the responder's state, checked here and nowhere
\* on the wire.
EXTENDS Naturals

CONSTANTS X, A, P, G, Count, Accept, L, T, Hold, Drain

AuthEnd == X + A
MsgEnd  == X + A + L + T
Total   == X + A + P + T

Min(a, b) == IF a < b THEN a ELSE b

CountedOf(n) ==
  CASE Count = "text"   -> n
    [] Count = "toAuth" -> Min(n, AuthEnd)
    [] Count = "toMsg"  -> IF n <= AuthEnd THEN n
                           ELSE IF n <= AuthEnd + L THEN AuthEnd
                           ELSE IF n <= MsgEnd THEN n - L
                           ELSE AuthEnd + T
    [] Count = "msgRaw" -> Min(n, MsgEnd)

VARIABLES got, est, closed, refused, lost
vars == <<got, est, closed, refused, lost>>

Decided == est \/ refused

Counted == CountedOf(got)

Init == got = 0 /\ est = FALSE /\ closed = FALSE /\ refused = FALSE /\ lost = FALSE

\* The responder reads one byte. Before the decision, past the bound, it closes with no byte.
\* After a refusal it drains: the bytes are read and discarded, and under Drain = "deadline"
\* nothing closes on (g). Under Hold it reads nothing past the carrying unit until it decides.
Read ==
  /\ ~closed /\ got < Total
  /\ (Hold /\ ~Decided) => got < MsgEnd
  /\ got' = got + 1
  /\ closed' = IF (~Decided /\ CountedOf(got + 1) > G)
                  \/ (refused /\ Drain = "g" /\ got + 1 > G)
               THEN TRUE ELSE closed
  /\ lost' = IF refused /\ Drain = "g" /\ got + 1 > G /\ got + 1 < Total THEN TRUE ELSE lost
  /\ UNCHANGED <<est, refused>>

\* It decides the `authenticate` once the unit carrying its last byte is read whole: accepts
\* it, or emits the coded refusal.
Decide ==
  /\ ~closed /\ ~Decided /\ got >= MsgEnd
  /\ est' = Accept
  /\ refused' = ~Accept
  /\ UNCHANGED <<got, closed, lost>>

Next == Read \/ Decide \/ (UNCHANGED vars /\ (closed \/ (Decided /\ got = Total)))

Spec == Init /\ [][Next]_vars

TypeOK == got \in 0..Total /\ est \in BOOLEAN /\ closed \in BOOLEAN /\ refused \in BOOLEAN
          /\ lost \in BOOLEAN
          /\ Count \in {"text", "toAuth", "toMsg", "msgRaw"} /\ Accept \in BOOLEAN
          /\ Hold \in BOOLEAN /\ Drain \in {"deadline", "g"} /\ L <= P

\* An honest initiator whose binding exchange, `authenticate` and the carrying unit's own
\* protection fit the bound is never closed with no byte. Under "text" this is the question; the
\* input with X + A <= G < Total answers it. (Every pin-era cfg has T = 0: the formula is theirs.)
HonestFitNeverClosed == (X + A + T <= G) => ~closed

\* Row P4-c, and the input under K-02b-6. Whenever the carrying unit's count passes G -- the
\* `authenticate` ending within G and its unit past it (P4-c), or the `authenticate`'s own end
\* past G (§4.10(e)-(h): "past each, close with no byte") -- the session is never answered,
\* whether the `authenticate` would be accepted or refused.
MsgOverNeverAnswered == (X + A + T > G) => ~Decided

\* The pin's §4.2 holding bound: before the decision the bytes read and not counted are at most
\* the bytes the unit carries after the `authenticate`.
UncountedBounded == ~Decided => got - CountedOf(got) <= L

\* The pin's §4.2 drain, "§4.10(g) does not end it": a refusal already sent is never put at risk by
\* a close on (g).
RefusalNeverLost == ~lost

\* ---------------- non-vacuity ----------------
\* Each MUST be violated: the session can be established; it can be closed; it can be refused.
WitnessNeverEstablished == ~est
WitnessNeverClosed == ~closed
WitnessNeverRefused == ~refused
====
