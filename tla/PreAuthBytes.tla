---- MODULE PreAuthBytes ----
\* TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
\*
\* §4.10 (g), the bytes a responder receives before establishment, read against §4.6's
\* pipelining. One honest initiator, one responder, every schedule of the responder's reads
\* against its decision on `authenticate`. Transcribed from
\* spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md, not from any summary of it, and re-validated
\* against spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md (the quotes below are verbatim at both):
\*
\*   §4.10  "(e)-(h) Pre-authentication bounds (MUST, each finite and declared; past each,
\*           close with no byte) (0.8.3.26)." "(g) bytes received before establishment,
\*           counting every byte of the session's input from its first, the channel binding's
\*           own exchange included (0.8.3.27; RECOMMENDED 64 KiB, which covers every registered
\*           binding's exchange), so that the bound means the same to a responder under every
\*           binding"
\*   §4.6   "the initiator sends `authenticate` ... and MAY pipeline EXECUTEs behind it."
\*   §4.2   "Before establishment the responder accepts only `authenticate` and what is
\*           pipelined behind it (0.8.3.26)."
\*   §4.7   the order exists so that "two conformant responders never answer one input with
\*           two codes" (-39-C's Requirement line quotes it; §4.7's own sentence is the source).
\*
\* WHAT IS ASKED. For one input -- the binding's exchange (X bytes), the `authenticate` frame
\* (A), what the initiator pipelines behind it (P), the declared bound (G) -- does every
\* conformant responder give it the same outcome? The text fixes neither when a responder reads
\* nor when it decides, so both are free here: `Read` takes one byte off the channel whenever
\* any is left, and `Decide` may run at any point after the whole `authenticate` is read.
\*
\* The initiator cannot keep under G on purpose: §3.8's `hello` carries no member for any of
\* (e)-(h) (it declares `skew_ms`; `once_max_ms` left with `once`
\* at 0.8.3.40), so "declared" is the deployment's
\* declaration, and the close it meets carries no byte that would say why.
\*
\* Count (the reading of "received before establishment"):
\*   "text"    every byte read before the decision, pipelined bytes included -- the text.
\*   "toAuth"  bytes up to the end of `authenticate` only: a candidate remedy, measured.
\*
\* D11 -- NOT IN THE MODEL. The `authenticate` is accepted. §4.2: "A refused `authenticate` — one
\* that fails a §4.11 cause included — is answered with §4.7's coded refusal", then drained and
\* closed; that path is RefusalOrder's. A (g) overrun is the one refusal here, and it is
\* §4.2's: "A frame refused before establishment for its size (§4.10(a), (g)) or its nesting
\* depth (§4.10(d)) ends the session with no byte, whatever the frame" -- `Read`'s close
\* carries no byte, whatever the frame. (i), "A dialer's establishment is bounded (MUST)
\* (0.8.3.42)", bounds the initiator and is not modeled; the initiator here always sends. (e) concurrency, (f) the accept-to-verify timer and (h) the rate
\* are other sessions' and other clocks' bounds; the timer is assumed not to fire. Bytes are
\* units, the binding's framing overhead is folded into X, and the responder's own first frame
\* is not counted (it is output, not "input"). Back-pressure is a schedule: a responder that
\* stops reading until it decides is the schedule in which Decide runs first.
EXTENDS Naturals

CONSTANTS X, A, P, G, Count

Total == X + A + P

VARIABLES got, est, closed
vars == <<got, est, closed>>

Counted ==
  IF Count = "toAuth" THEN (IF got < X + A THEN got ELSE X + A) ELSE got

Init == got = 0 /\ est = FALSE /\ closed = FALSE

\* The responder reads one byte. Before establishment, past the bound, it closes with no byte.
Read ==
  /\ ~closed /\ got < Total
  /\ got' = got + 1
  /\ IF ~est /\ (IF Count = "toAuth" THEN (IF got' < X + A THEN got' ELSE X + A) ELSE got') > G
       THEN closed' = TRUE ELSE closed' = closed
  /\ UNCHANGED est

\* It accepts the `authenticate` once the whole frame is read.
Decide ==
  /\ ~closed /\ ~est /\ got >= X + A
  /\ est' = TRUE
  /\ UNCHANGED <<got, closed>>

Next == Read \/ Decide \/ (UNCHANGED vars /\ (closed \/ (est /\ got = Total)))

Spec == Init /\ [][Next]_vars

TypeOK == got \in 0..Total /\ est \in BOOLEAN /\ closed \in BOOLEAN /\ Count \in {"text", "toAuth"}

\* An honest initiator whose binding exchange and `authenticate` fit the bound is never closed
\* with no byte. Under "text" this is the question; the input with X + A <= G < Total answers it.
HonestFitNeverClosed == (X + A <= G) => ~closed

\* ---------------- non-vacuity ----------------
\* Each MUST be violated: the session can be established; it can be closed.
WitnessNeverEstablished == ~est
WitnessNeverClosed == ~closed
====
