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
\* D11 -- NOT IN THE MODEL (the twin's list, re-read against spec-data/v0.8.4). In the pin-era
\* rows the `authenticate` is accepted (the DRAFT 5 rows leave Accept free; see below). §4.2: "A refused `authenticate` — one that fails a §4.11 cause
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
\* -42-A DRAFT 5 (protocol `dev` @ `9feea9a`), PORTED 2026-12-02 from the twin, which quotes its
\* §4.10(g) clause and §4.2 sentences verbatim and says what each constant means. In brief: (g)
\* counts "through the transport message that carries the last byte of the session's first
\* `authenticate`, less the bytes of later frames that message carries" (Count = "toMsg"); the
\* responder "holds no input past the transport message that carries the `authenticate`'s last
\* byte" until it decides (Hold); a refused `authenticate`'s drain is not ended by (g) (Drain =
\* "deadline"). L and T are the carrying message's later-frame bytes and trailing framing. Every
\* pin-era ConstInit below sets L = T = 0, Hold = FALSE, Drain = "deadline", Accept = TRUE, under
\* which the twin's transitions are the ones this module had before the port, so their rows are
\* the same claims. ADDED with the port: L >= 0, T >= 0, L <= P.
\*
\* WHAT THE DRAFT 5 ROWS PROVE, for ALL sizes and BOTH decisions (Accept symbolic): under "toMsg"
\* with Hold and the deadline drain, HonestFitNeverClosed, MsgOverNeverAnswered (row P4-c),
\* UncountedBounded and RefusalNeverLost are each INDUCTIVE (base, step, closure of IndInit5).
\* The twin's four DRAFT 5 controls are exhibited by a bounded run at an instance the solver picks.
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
  Count,
  \* @type: Bool;
  Accept,
  \* @type: Int;
  L,
  \* @type: Int;
  T,
  \* @type: Bool;
  Hold,
  \* @type: Str;
  Drain

AuthEnd == X + A
MsgEnd  == X + A + L + T
Total   == X + A + P + T

VARIABLES
  \* @type: Int;
  got,
  \* @type: Bool;
  est,
  \* @type: Bool;
  closed,
  \* @type: Bool;
  refused,
  \* @type: Bool;
  lost

vars == << got, est, closed, refused, lost >>

Decided == est \/ refused

\* REWRITE: the twin's CASE over Count, as nested IFs (one arm per Count, the bodies the twin's;
\* `Min` inlined). One operator of the byte count, applied to `got` and to `got + 1`.
CountedOf(n) ==
  IF Count = "text" THEN n
  ELSE IF Count = "toAuth" THEN (IF n < AuthEnd THEN n ELSE AuthEnd)
  ELSE IF Count = "toMsg" THEN
         (IF n <= AuthEnd THEN n
          ELSE IF n <= AuthEnd + L THEN AuthEnd
          ELSE IF n <= MsgEnd THEN n - L
          ELSE AuthEnd + T)
  ELSE (IF n < MsgEnd THEN n ELSE MsgEnd)

Counted == CountedOf(got)

Init == got = 0 /\ est = FALSE /\ closed = FALSE /\ refused = FALSE /\ lost = FALSE

\* The twin's Read. REWRITE: guards over `got + 1`, not got', as before the port.
Read ==
  /\ ~closed /\ got < Total
  /\ (Hold /\ ~Decided) => got < MsgEnd
  /\ got' = got + 1
  /\ closed' = IF (~Decided /\ CountedOf(got + 1) > G)
                  \/ (refused /\ Drain = "g" /\ got + 1 > G)
               THEN TRUE ELSE closed
  /\ lost' = IF refused /\ Drain = "g" /\ got + 1 > G /\ got + 1 < Total THEN TRUE ELSE lost
  /\ UNCHANGED << est, refused >>

\* The twin's Decide.
Decide ==
  /\ ~closed /\ ~Decided /\ got >= MsgEnd
  /\ est' = Accept
  /\ refused' = ~Accept
  /\ UNCHANGED << got, closed, lost >>

\* The twin's Next, unchanged, terminal stutter included.
Next == Read \/ Decide \/ (UNCHANGED vars /\ (closed \/ (Decided /\ got = Total)))

\* REWRITE: `got \in 0..Total` as the two inequalities it means (symbolic bounds).
TypeOK ==
  /\ got \in Int /\ 0 <= got /\ got <= Total
  /\ est \in BOOLEAN /\ closed \in BOOLEAN /\ refused \in BOOLEAN /\ lost \in BOOLEAN
  /\ Count \in {"text", "toAuth", "toMsg", "msgRaw"}
  /\ Drain \in {"deadline", "g"}

\* ---------------- the properties (the twin's, by name and body) ----------------
HonestFitNeverClosed == (X + A + T <= G) => ~closed
MsgOverNeverAnswered == (X + A + T > G) => ~Decided
UncountedBounded == ~Decided => got - CountedOf(got) <= L
RefusalNeverLost == ~lost

\* ---------------- non-vacuity (the twin's, by name and body) ----------------
WitnessNeverEstablished == ~est
WitnessNeverClosed == ~closed
WitnessNeverRefused == ~refused

\* ---------------- the inductive strengthenings (NEW; the twin needs none) ----------------
\* A close is justified by the byte that caused it: the count past G before the decision, or a
\* drain that (g) ends. `closed` is only set by such a Read and no Read follows a close, so `got`
\* still stands where it was. Under "toAuth" the count never exceeds X + A, and under "toMsg"
\* never X + A + T, so when that fits G and the drain is the deadline's nothing justifies a close.
\* Under "text" with Total <= G, `got <= Total` (in TypeOK) does the same job.
ClosedJustified == closed => (CountedOf(got) > G \/ (refused /\ Drain = "g" /\ got > G))

IndInit == TypeOK /\ ClosedJustified /\ HonestFitNeverClosed

\* DRAFT 5. Undecided and open, the count is within G (a Read that would pass it closes). A
\* decision happened with the whole carrying message read and open, and the count is monotone,
\* so the message's count fit G. Under Hold, nothing past the carrying message is read undecided.
UndecidedUnderG == (~Decided /\ ~closed) => CountedOf(got) <= G
DecidedFits == Decided => CountedOf(MsgEnd) <= G
HeldWithinMsg == (Hold /\ ~Decided) => got <= MsgEnd

IndInit5 ==
  /\ TypeOK /\ ClosedJustified /\ UndecidedUnderG /\ DecidedFits /\ HeldWithinMsg
  /\ HonestFitNeverClosed /\ MsgOverNeverAnswered /\ UncountedBounded /\ RefusalNeverLost

\* ---------------- constant inits ----------------
\* REWRITE: each ConstInit assigns the sizes from `Int` and bounds them BELOW only, where the
\* twin's cfgs fix one value each. Sizes is the common part.
Sizes ==
  /\ X \in Int /\ A \in Int /\ P \in Int /\ G \in Int /\ L \in Int /\ T \in Int
  /\ X >= 0 /\ A >= 1 /\ P >= 0 /\ G >= 0 /\ L >= 0 /\ T >= 0 /\ L <= P

\* The pin-era rows' fixed choices: no carrying-message tail, free reads, the deadline drain, an
\* accepted `authenticate` -- the module as it was before the DRAFT 5 port.
PinEra == L = 0 /\ T = 0 /\ Hold = FALSE /\ Drain = "deadline" /\ Accept = TRUE
PinEraSizes ==
  /\ X \in Int /\ A \in Int /\ P \in Int /\ G \in Int
  /\ X >= 0 /\ A >= 1 /\ P >= 0 /\ G >= 0 /\ PinEra

\* GREEN (PreAuthBytesToAuth.cfg, generalised). W-3's / DRAFT 3's reading, no size relation.
ConstInitToAuth == PinEraSizes /\ Count = "toAuth"

\* GREEN (PreAuthBytes.cfg, generalised). The pinned text, on every input that fits whole.
ConstInitTextFits == PinEraSizes /\ Count = "text" /\ Total <= G

\* FINDING (PreAuthBytesPipelined.cfg, generalised). MUST be violated.
ConstInitFindingPipelined == PinEraSizes /\ Count = "text" /\ X + A <= G /\ G < Total

\* FINDING, at the twin's own instance (PreAuthBytesPipelined.cfg / ...PipelinedWitness.cfg).
ConstInitFindingPipelinedTLC ==
  /\ X = 2 /\ A = 2 /\ P = 3 /\ G = 5 /\ Count = "text" /\ PinEra

\* WITNESS (PreAuthBytesOverWitness.cfg, generalised).
ConstInitOverWitness == PinEraSizes /\ Count = "text" /\ X + A > G

\* WITNESS (PreAuthBytesToAuthOverWitness.cfg, generalised).
ConstInitToAuthOverWitness == PinEraSizes /\ Count = "toAuth" /\ X + A > G

\* ---- -42-A DRAFT 5 ----
\* GREEN (PreAuthBytes42A, 42AOneMsg, 42ARefused, 42AP4c, generalised at once): every size, both
\* decisions, the carrying message's tail and later-frame bytes free.
ConstInitToMsg ==
  Sizes /\ Count = "toMsg" /\ Hold = TRUE /\ Drain = "deadline" /\ Accept \in BOOLEAN

\* WITNESS (PreAuthBytes42AP4cWitness, generalised). The P4-c class is closed.
ConstInitToMsgP4c == ConstInitToMsg /\ X + A <= G /\ X + A + T > G

\* CONTROL (PreAuthBytes42AToAuthBug, generalised). The P4-c class under DRAFT 3's count.
ConstInitBugToAuthP4c ==
  /\ Sizes /\ Count = "toAuth" /\ Hold = TRUE /\ Drain = "deadline" /\ Accept = TRUE
  /\ X + A <= G /\ X + A + T > G

\* CONTROL (PreAuthBytes42ACountsLaterBug, generalised). The carrying message fits G only once
\* its later-frame bytes are subtracted; this responder does not subtract them.
ConstInitBugCountsLater ==
  /\ Sizes /\ Count = "msgRaw" /\ Hold = TRUE /\ Drain = "deadline" /\ Accept = TRUE
  /\ X + A + T <= G /\ MsgEnd > G

\* CONTROL (PreAuthBytes42AHoldBug, generalised). Input beyond the carrying message, read early.
ConstInitBugNoHold ==
  /\ Sizes /\ Count = "toMsg" /\ Hold = FALSE /\ Drain = "deadline" /\ Accept = TRUE /\ P > L

\* CONTROL (PreAuthBytes42ADrainAtGBug, generalised). A refused `authenticate` that fits G, with
\* input past (g) by more than one byte, at a responder whose drain (g) ends.
ConstInitBugDrainAtG ==
  /\ Sizes /\ Count = "toMsg" /\ Hold = TRUE /\ Drain = "g" /\ Accept = FALSE
  /\ X + A + T <= G /\ G + 1 < Total
====
