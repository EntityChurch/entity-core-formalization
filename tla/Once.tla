---- MODULE Once ----
\* MODELING-PIN-OVERRIDE: v0.8.3.39
\*
\* At-most-once at the author's request (`once`, §4.2b, 0.8.3.27), at ONE verifier whose
\* clock is the A6 adversary's (§1.12: "clocks that are skewed, stepped, or reset"), across
\* a restart. Transcribed from spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md, not from any
\* summary of it:
\*
\*   §4.2b item 3  "records (author, request_id) until expires_at + S. Check-and-insert is
\*                  one atomic step across every session" -- `Present` is one action.
\*   §4.2b item 4  "Past the longest lifetime it refuses 400 invalid_request"; "full means
\*                  refuse, never evict" -- `Present` refuses expires_at - now > L.
\*   §4.2b item 5  "Either the record survives the restart -- every record it admitted -- or
\*                  the peer refuses every once request 503 once_record_full until the
\*                  longest lifetime it accepted before the restart, plus S, has passed
\*                  since it started. ... it needs no persistence, only a clock."
\*                  -- `Restart`, branch Persist / branch quiet period.
\*   §3.2          "the request is expired at or past expires_at + S" (§5.5's predicate).
\*   §1.12 P-11    "executes at most once at its audience before its expires_at, or is
\*                  refused" -- adversaries A2, A4.
\*   §1.12 P-12    "Losing state never widens what a peer honors ... honors at most what it
\*                  honored before" -- adversaries "the peer's own loss of state, and A6",
\*                  mechanism "§4.2b item 5".
\*   §1.12 Not provided  "correct lifetimes under a wrong clock -- started and expired are
\*                  judged on the verifier's clock, and an adversary who moves it moves
\*                  those judgements".
\*
\* THE QUESTION. P-11 does not claim A6, and "Not provided" disclaims a wrong clock's
\* lifetimes. P-12 DOES claim A6, for exactly item 5. So a backward clock step inside one
\* run that re-admits a request is outside every claim (config OnceStepWithinRun), while a
\* clock RESET AT RESTART that re-admits one, on item 5's quiet-period branch, is inside
\* P-12's (config OnceRestartReset). The model checks both, and the reading of each verdict
\* against those rows is in the cfg headers, not in the invariant.
\*
\* TWO CLOCKS, because item 5 has two: `wall` is the clock expires_at is judged on (§3.2);
\* `up` is "since it started", a duration. The text does not say which clock item 5's quiet
\* period is measured on; `up` is the reading under which "only a clock" is true of a peer
\* that kept nothing, since such a peer cannot compare `wall` with a time it did not keep.
\* (The other reading, quiet period on `wall`, needs the pre-restart wall time persisted, so
\* it is not the no-persistence branch item 5 describes.)
\*
\* D11 -- NOT IN THE MODEL. One author and one request_id: the atomicity across sessions
\* (item 3) is given, not checked -- `Present` is atomic by construction. Verification and
\* authorization (§5.2) are assumed to pass; the record bound (item 4's 503) is not
\* reached; the author is honest and presents one envelope with one expires_at, which the
\* A2 adversary may replay at any time. Time is discrete. The per-author bound, the 409's
\* refusal order, and the handler body are absent. Skew between parties is not modeled:
\* there is one verifier, and A6 acts on its clock alone.

EXTENDS Naturals

CONSTANTS
  L,           \* the declared once_max_ms (§4.2b item 7): longest lifetime accepted
  S,           \* the skew allowance of §5.5's validity predicate
  MaxT,        \* bound on the wall clock (state-space bound, not protocol)
  Dmax,        \* largest backward step / reset the A6 adversary may apply
  ClockStep,   \* A6 may step the wall clock BACK during a run
  ClockReset,  \* A6 may set the wall clock BACK at a restart
  Persist,     \* item 5 branch 1: every record survives a restart
  Quiet        \* item 5 branch 2 is honored (FALSE = negative control: neither branch)

VARIABLES wall, up, records, quietUntil, execs, restarts,
          ghost,      \* the record as it would stand had nothing been lost (Restart never clears it)
          widened     \* an admission that ONLY the lost record allowed

vars == <<wall, up, records, quietUntil, execs, restarts, ghost, widened>>

\* The one envelope. Its expires_at is the author's, fixed when it was signed.
CONSTANT E

Expired == wall >= E + S                        \* §3.2 / §5.5

Init ==
  /\ wall = 0
  /\ up = 0
  /\ records = {}            \* {expires_at} of the one (author, request_id), if held
  /\ quietUntil = 0          \* on `up`; 0 = no quiet period running
  /\ execs = 0
  /\ restarts = 0
  /\ ghost = {}
  /\ widened = FALSE

\* An arrival of the envelope -- the author's first send or the A2 adversary's replay.
\* Check-and-insert is one step (item 3). Refusals leave state unchanged.
Present ==
  /\ ~Expired
  /\ E - wall <= L                              \* item 4: longest lifetime accepted
  /\ up >= quietUntil                           \* item 5: no 503 during the quiet period
  /\ records = {}                               \* item 3: no 409
  /\ records' = {E}
  /\ execs' = execs + 1
  /\ ghost' = {E}
  \* Before the loss this arrival met a standing record and was 409. Now it executes.
  /\ widened' = (widened \/ ghost # {})
  /\ UNCHANGED <<wall, up, quietUntil, restarts>>

\* The record is kept "until expires_at + S" on the wall clock, and MAY be dropped from then.
Drop ==
  /\ records # {}
  /\ wall >= E + S
  /\ records' = {}
  /\ ghost' = {}
  /\ UNCHANGED <<wall, up, quietUntil, execs, restarts, widened>>

Tick ==
  /\ wall < MaxT
  /\ wall' = wall + 1
  /\ up' = up + 1
  /\ UNCHANGED <<records, quietUntil, execs, restarts, ghost, widened>>

\* A6 within a run: the wall clock is stepped back. `up` is a duration and does not move.
StepBack ==
  /\ ClockStep
  /\ \E d \in 1..Dmax : d <= wall /\ wall' = wall - d
  /\ UNCHANGED <<up, records, quietUntil, execs, restarts, ghost, widened>>

\* Crash and start. Item 5: the record survives, or the quiet period runs.
\* A6 at restart: the wall clock may come back lower than it was ("reset").
Restart ==
  /\ restarts < 1
  /\ restarts' = restarts + 1
  /\ up' = 0
  /\ IF ClockReset
       THEN \E d \in 0..Dmax : d <= wall /\ wall' = wall - d
       ELSE wall' = wall
  /\ IF Persist
       THEN /\ records' = records /\ quietUntil' = 0
       ELSE /\ records' = {}
            /\ quietUntil' = IF Quiet THEN L + S ELSE 0
  /\ UNCHANGED <<execs, ghost, widened>>

Next == Present \/ Drop \/ Tick \/ StepBack \/ Restart

Spec == Init /\ [][Next]_vars

TypeOK ==
  /\ wall \in 0..MaxT /\ up \in 0..MaxT
  /\ records \subseteq {E} /\ execs \in 0..3 /\ restarts \in 0..1

\* P-11: the one request executes at most once. Violable two ways, and they answer to
\* different rows: a clock moved back past a record dropped ON TIME (no state lost --
\* "Not provided", wrong-clock lifetimes), or a record LOST at a restart.
AtMostOnce == execs <= 1

\* P-12, separated from the above: no admission happens that the record the peer LOST
\* would have refused. `ghost` is that record; it is cleared only by an on-time Drop, so
\* `widened` is set exactly when losing state, not moving the clock alone, let it in.
NoWideningOnLoss == ~widened

\* Non-vacuity: the request CAN execute (the guards are not jointly unsatisfiable).
WitnessNeverExecuted == execs = 0
====
