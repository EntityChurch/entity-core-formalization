---- MODULE TokenReplace ----
\* TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
\*
\* A handshake token a fresh mint replaces is revoked (§4.2, 0.8.3.38, from proposal -P; rule
\* re-keyed at 0.8.3.41, B1), at one granter, for one remote identity, over several CONCURRENT
\* sessions. Transcribed from spec-data/v0.8.3.41/ENTITY-CORE-PROTOCOL.md §4.2:
\*
\*   "The token it mints, at `authenticate` or `renew`, is recorded before the response is
\*    sent (§5.1, 0.8.3.34). A token a fresh mint replaces is revoked [MUST] (0.8.3.38).
\*    When the granter records a freshly minted handshake token for a remote identity (at
\*    `authenticate` or `renew`), it revokes (§5.1), IN THE SAME STEP, every handshake token
\*    it has RECORDED for that identity that is unexpired and unrevoked (0.8.3.41). Whether
\*    an earlier token's response was delivered does not matter. So a granter holds at most
\*    one live handshake token per remote identity."
\*   "Two peers MAY hold more than one session; each is independent" (§4.2).
\*
\* At 0.8.3.41 the text as written is Reading = "recorded" with Atomic = TRUE.
\*
\* THE SUPERSEDED TEXT, kept because the "delivered" reading is still modelled. At
\* spec-data/v0.8.3.39 the rule read: "When the authenticate exchange or `renew` delivers a
\* freshly minted token to a remote identity to which this granter PREVIOUSLY DELIVERED one
\* that is unexpired and unrevoked, the granter revokes the previous token (§5.1) when it
\* records the new one." The paragraph below is this model's finding against that sentence,
\* and 0.8.3.41 folded the fix.
\*
\* The last sentence of the first quote is a CONSEQUENCE the text draws ("So"), not a rule
\* it states, and this model checks whether the rule delivers it. The rule names the
\* tokens to revoke by DELIVERY ("previously delivered"), and fixes the moment of revocation
\* at RECORDING (v0.8.3.39: "when it records the new one"), which the first sentence puts BEFORE the
\* response that delivers it. Between the two, a concurrent session's token is recorded and
\* not yet delivered, so it is not "previously delivered" and is not revoked.
\*
\* `Reading` selects which set the revocation takes:
\*   "delivered"  the superseded 0.8.3.39 text: live tokens previously DELIVERED to that identity.
\*   "recorded"   the text as written at 0.8.3.41 (and the reading the "So" sentence needed at
\*                0.8.3.39): every live token RECORDED for it.
\*   "none"       negative control: the pre-0.8.3.38 text, no revocation on replacement.
\*
\* D11 -- NOT IN THE MODEL. Expiry (every token is unexpired throughout: the window that
\* matters is shorter than any lifetime), the MAY-reuse of a still-valid token (a peer that
\* always mints fresh, which the text allows), signatures, scope, and the issuance record's
\* own loss (that is §5.1's restart rule, modeled elsewhere). Delivery is a response the
\* remote receives; a dropped response is not modeled. One remote identity, so "per remote
\* identity" is the whole state. T0 is a token delivered before the model starts.

EXTENDS Naturals, FiniteSets

CONSTANTS Sess, MaxMint, Reading,
          Atomic    \* TRUE: record and revoke are one step, as -39-B B1 says ("in the same
                    \* step"). FALSE: a kernel that records, then revokes in a later step

VARIABLES recorded, delivered, revoked, pc, mine, next

vars == <<recorded, delivered, revoked, pc, mine, next>>

Live(X) == X \ revoked

Init ==
  /\ recorded = {0} /\ delivered = {0} /\ revoked = {}
  /\ pc = [s \in Sess |-> "idle"]
  /\ mine = [s \in Sess |-> 0]
  /\ next = 1

\* The tokens a mint of token t revokes, read at the moment it revokes. t itself is never
\* among them. (Under Atomic, t is not yet recorded. Split, t is excluded by name -- by value,
\* not by mine[s]: under Atomic, mine[s] is still the session's PREVIOUS token, which the rule
\* must revoke. Writing mine[s] here once spared it; TokenReplaceRecorded caught it.)
Victims(t) ==
  (CASE Reading = "delivered" -> Live(delivered)
     [] Reading = "recorded"  -> Live(recorded)
     [] Reading = "none"      -> {}) \ {t}

\* authenticate or renew on session s: mint and record -- and, under Atomic, revoke in the
\* same step.
Mint(s) ==
  /\ pc[s] = "idle" /\ next <= MaxMint
  /\ recorded' = recorded \cup {next}
  /\ mine' = [mine EXCEPT ![s] = next]
  /\ next' = next + 1
  /\ IF Atomic
       THEN /\ revoked' = revoked \cup Victims(next)
            /\ pc' = [pc EXCEPT ![s] = "minted"]
       ELSE /\ revoked' = revoked
            /\ pc' = [pc EXCEPT ![s] = "recorded"]
  /\ UNCHANGED delivered

\* The split kernel's second step: revoke what the rule names, as it stands now.
RevokeAfter(s) ==
  /\ ~Atomic /\ pc[s] = "recorded"
  /\ revoked' = revoked \cup Victims(mine[s])
  /\ pc' = [pc EXCEPT ![s] = "minted"]
  /\ UNCHANGED <<recorded, delivered, mine, next>>

\* The response carrying it is sent and received: the token is delivered.
Deliver(s) ==
  /\ pc[s] = "minted"
  /\ delivered' = delivered \cup {mine[s]}
  /\ pc' = [pc EXCEPT ![s] = "idle"]
  /\ UNCHANGED <<recorded, revoked, mine, next>>

Next == \E s \in Sess : Mint(s) \/ RevokeAfter(s) \/ Deliver(s)

Spec == Init /\ [][Next]_vars

TypeOK ==
  /\ recorded \subseteq 0..MaxMint /\ delivered \subseteq recorded
  /\ revoked \subseteq recorded /\ next \in 1..(MaxMint + 1)

\* §4.2's consequence: at most one live handshake token per remote identity, counting what
\* the remote actually holds (delivered), which is what CAP-4 withdrawal has to name.
AtMostOneLive == Cardinality(Live(delivered)) <= 1

\* Availability, not safety: once every response is delivered, the remote holds a live token.
\* A rule that revokes the token it just delivered strands the remote until it renews.
NoStranding == (\A s \in Sess : pc[s] = "idle") => Cardinality(Live(delivered)) >= 1

\* Non-vacuity: a replacement can happen at all (two mints and a delivery).
WitnessNoReplacement == Cardinality(delivered) < 2
====
