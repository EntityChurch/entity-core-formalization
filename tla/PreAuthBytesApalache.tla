---- MODULE PreAuthBytesApalache ----
\* TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
\*
\* Apalache (SMT) second engine on tla/PreAuthBytes.tla -- §4.10 (g), the bytes a responder
\* receives before establishment, read against §4.6's pipelining. Transcribed from
\* spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md (re-validated against spec-data/v0.8.4), not
\* from any summary of it, and from the TLC twin, whose transitions are carried over unchanged (every rewrite is commented at its site):
\*
\*   §4.10  "(e)–(h) Pre-authentication bounds (MUST, each finite and declared; past each,
\*           close with no byte) (0.8.3.26)." "(g) bytes received before establishment,
\*           counting every byte of the session's input from its first, the channel binding's
\*           own exchange included (0.8.3.27; RECOMMENDED 64 KiB, which covers every registered
\*           binding's exchange), so that the bound means the same to a responder under every
\*           binding"
\*   §4.6   "the initiator sends `authenticate` ... and MAY pipeline EXECUTEs behind it."
\*   §4.1   "then sends `authenticate` (§4.6) and MAY pipeline EXECUTEs behind it. The session
\*           is established when the responder accepts `authenticate`."
\*   §4.2   "Before establishment the responder accepts only `authenticate` and what is
\*           pipelined behind it (0.8.3.26)."
\*   §4.7   "so that two conformant responders never answer one input with two codes."
\*
\* WHAT IT ADDS. TLC checks the twin at one size per configuration (X, A, P, G in 0..6). The
\* question -- does every conformant responder give one input the same outcome? -- is about
\* EVERY input, and (g)'s value is declared by the deployment (RECOMMENDED 64 KiB), so a result
\* at one quadruple of small numbers is the wrong shape of evidence for the green half. Here X,
\* A, P and G are SYMBOLIC integers constrained only by the ConstInit* operators below, and:
\*   - under "toAuth", HonestFitNeverClosed is proved INDUCTIVE (base, step, closure of the
\*     strengthening) for ALL sizes, with no relation between X, A, P and G assumed at all;
\*   - under "text", it is proved inductive on the inputs that fit WHOLE (X + A + P <= G), the
\*     twin's PreAuthBytes.cfg, again for all such sizes;
\*   - under "text", the finding (X + A <= G < X + A + P) is exhibited by a bounded run from
\*     Init at an instance the SOLVER chooses inside that constraint, and also at the twin's own
\*     instance (2, 2, 3, 5), where the witness that the same input is ALSO established lives.
\*
\* THE RULING. Architecture's packet
\* `ROUTING-2026-11-28-j-entity-core-formalization-W-1-TO-W-3-ARE-RULED-INTO-39-C-DRAFT-2-G-COUNTS-TO-THE-END-OF-AUTHENTICATE-AND-P-6-CLOSES`,
\* W-3: "(g)
\* counts the input up to the end of the first `authenticate` frame, and the responder decides
\* that `authenticate` before it acts on, or counts, any byte past it." Its "Your
\* `PreAuthBytesToAuth` is this ruling" names the "toAuth" reading. It is a ruling into a DRAFT
\* (-39-C DRAFT 2), not text at this module's pin: "text" remains the reading of the pinned
\* words, and its finding row stays a finding row until a snapshot carrying the ruled words is
\* vendored and this subject is re-pinned to it.
\*
\* Count (the reading of "received before establishment"), as in the twin:
\*   "text"    every byte read before the decision, pipelined bytes included -- the text.
\*   "toAuth"  bytes up to the end of `authenticate` only -- W-3's first clause.
\* W-3's second clause (decide before acting on any byte past `authenticate`) is NOT imposed as
\* a schedule constraint: `Decide` stays free, exactly as in the twin. The "toAuth" green is
\* therefore proved for a SUPERSET of the responders the ruling admits (it also covers one that
\* reads, but does not count, pipelined bytes before deciding), which is the stronger statement.
\*
\* D11 -- NOT IN THE MODEL (the twin's list, re-read against spec-data/v0.8.4). The
\* `authenticate` is accepted. §4.2: "A refused `authenticate` — one that fails a §4.11 cause
\* included — is answered with §4.7's coded refusal", then drained and closed; that path is
\* RefusalOrder's. A (g) overrun "ends the session with no byte, whatever the frame" (§4.2),
\* which is `Read`'s close. (i), "A dialer's establishment is bounded (MUST) (0.8.3.42)",
\* bounds the initiator and is not modeled. (e) concurrency, (f) the
\* accept-to-verify timer and (h) the rate are other sessions' and other clocks' bounds; the
\* timer is assumed not to fire. Bytes are units, the binding's framing overhead is folded into
\* X, and the responder's own first frame is not counted (it is output, not "input").
\* Back-pressure is a schedule: a responder that stops reading until it decides is the schedule
\* in which Decide runs first. ADDED by this port: sizes are integers with X >= 0, P >= 0,
\* G >= 0 and A >= 1 (an `authenticate` is a frame, so it has at least one byte; the twin's
\* A = 2 satisfies this). No upper bound on any of them.
EXTENDS Integers

CONSTANTS
  \* @type: Int;
  X,
  \* @type: Int;
  A,
  \* @type: Int;
  P,
  \* @type: Int;
  G,
  \* @type: Str;
  Count

Total == X + A + P

VARIABLES
  \* @type: Int;
  got,
  \* @type: Bool;
  est,
  \* @type: Bool;
  closed

vars == << got, est, closed >>

\* REWRITE: the twin writes the count twice -- once as `Counted` and once inlined in `Read` over
\* got'. Here it is one operator of the byte count, applied to `got` and to `got + 1`; the
\* bodies are character-for-character the twin's. One definition means the two sites cannot
\* drift apart, and the strengthening below needs it as a function of its argument.
CountedOf(n) ==
  IF Count = "toAuth" THEN (IF n < X + A THEN n ELSE X + A) ELSE n

Counted == CountedOf(got)

Init == got = 0 /\ est = FALSE /\ closed = FALSE

\* The responder reads one byte. Before establishment, past the bound, it closes with no byte.
\* REWRITE: the twin's guard reads got' after assigning it; here the guard is over `got + 1`,
\* the same value, so Apalache's assignment finder never sees a primed variable in a condition.
\* The IF is kept as the RHS of `closed'`, which is a single assignment on both branches.
Read ==
  /\ ~closed /\ got < Total
  /\ got' = got + 1
  /\ closed' = IF ~est /\ CountedOf(got + 1) > G THEN TRUE ELSE closed
  /\ UNCHANGED est

\* It accepts the `authenticate` once the whole frame is read.
Decide ==
  /\ ~closed /\ ~est /\ got >= X + A
  /\ est' = TRUE
  /\ UNCHANGED << got, closed >>

\* The twin's Next, unchanged, terminal stutter included.
Next == Read \/ Decide \/ (UNCHANGED vars /\ (closed \/ (est /\ got = Total)))

\* REWRITE: the twin's `got \in 0..Total` is a range over SYMBOLIC bounds, which Apalache would
\* have to materialise; it is written as the two inequalities it means. `got \in Int` is kept
\* so the inductive-step inits (which start from TypeOK) assign `got` from an unbounded set, the
\* shape TwoClocksApalache and BoundsApalache use.
TypeOK ==
  /\ got \in Int /\ 0 <= got /\ got <= Total
  /\ est \in BOOLEAN /\ closed \in BOOLEAN
  /\ Count \in {"text", "toAuth"}

\* ---------------- the property (the twin's, by name and body) ----------------
\* An honest initiator whose binding exchange and `authenticate` fit the bound is never closed
\* with no byte. Under "text" this is the question; the input with X + A <= G < Total answers it.
HonestFitNeverClosed == (X + A <= G) => ~closed

\* ---------------- non-vacuity (the twin's, by name and body) ----------------
\* Each MUST be violated: the session can be established; it can be closed.
WitnessNeverEstablished == ~est
WitnessNeverClosed == ~closed

\* ---------------- the inductive strengthening (NEW; the twin needs none) ----------------
\* A close is justified by the count at the byte that caused it: `closed` is only ever set by a
\* Read whose count exceeded G, and no Read follows a close, so `got` -- and with it the count,
\* which is monotone in `got` -- still stands where it was. Under "toAuth" the count never
\* exceeds X + A, so whenever X + A <= G nothing can justify a close: that is the proof for all
\* sizes. Under "text" with Total <= G, `got <= Total` (in TypeOK) does the same job.
ClosedJustified == closed => CountedOf(got) > G

IndInit == TypeOK /\ ClosedJustified /\ HonestFitNeverClosed

\* ---------------- constant inits ----------------
\* REWRITE: each ConstInit assigns the four sizes from `Int` and bounds them BELOW only, where
\* the twin's cfgs fix one value each. Sizes() is the common part.
Sizes ==
  /\ X \in Int /\ A \in Int /\ P \in Int /\ G \in Int
  /\ X >= 0 /\ A >= 1 /\ P >= 0 /\ G >= 0

\* GREEN (PreAuthBytesToAuth.cfg, generalised). W-3's reading. NO relation between the sizes is
\* assumed: HonestFitNeverClosed's own antecedent is the only one in play.
ConstInitToAuth == Sizes /\ Count = "toAuth"

\* GREEN (PreAuthBytes.cfg, generalised). The pinned text, on every input that fits whole.
ConstInitTextFits == Sizes /\ Count = "text" /\ Total <= G

\* FINDING (PreAuthBytesPipelined.cfg, generalised). The pinned text; the exchange and
\* `authenticate` fit G and what is pipelined behind them does not. Nothing is weakened: this is
\* the text and an honest initiator exercising its MAY. MUST be violated.
ConstInitFindingPipelined == Sizes /\ Count = "text" /\ X + A <= G /\ G < Total

\* FINDING, at the twin's own instance (PreAuthBytesPipelined.cfg / ...PipelinedWitness.cfg,
\* verbatim). Kept beside the symbolic row because the finding is "ONE input, TWO outcomes": the
\* close and the establishment must be shown on the SAME sizes, and two rows over a symbolic
\* constraint may each pick a different instance. MUST be violated on HonestFitNeverClosed AND
\* on WitnessNeverEstablished.
ConstInitFindingPipelinedTLC ==
  /\ X = 2 /\ A = 2 /\ P = 3 /\ G = 5 /\ Count = "text"

\* WITNESS (PreAuthBytesOverWitness.cfg, generalised; the twin has P = 0, here P >= 0). An
\* exchange and `authenticate` past G are closed under the text: the bound has teeth.
ConstInitOverWitness == Sizes /\ Count = "text" /\ X + A > G

\* WITNESS (PreAuthBytesToAuthOverWitness.cfg, generalised). Under W-3's reading too, an
\* `authenticate` past G is closed: the green above is not bought by never closing.
ConstInitToAuthOverWitness == Sizes /\ Count = "toAuth" /\ X + A > G
====
