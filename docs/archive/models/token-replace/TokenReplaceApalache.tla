---- MODULE TokenReplaceApalache ----
\* Apalache (SMT) second engine on tla/TokenReplace.tla -- §4.2's replaced-token revocation, and
\* proposal post-0.8.3.39 -B's B1 (entity-core-protocol, docs/proposals/active/PROPOSAL-POST-0.8.3.39-
\* B-ONE-LIVE-HANDSHAKE-TOKEN-IS-KEYED-ON-THE-RECORD-AND-ONCE-SURVIVES-A-CLOCK-THAT-STEPS-BACK.md,
\* DRAFT 1 of 2026-11-27). B1 is folded at 0.8.3.41, so ConstInitOK is the text as written.
\*
\* TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
\*
\* WHAT IT PROVES (ConstInitOK, ConstInitSplit). Under B1's rule -- revoke every live RECORDED
\* token for the identity -- at most one delivered token is live, as an INDUCTIVE invariant: from
\* every state the strengthening describes, not only from those TLC reached within five mints.
\* It holds whether the revoke is in the same step as the record (B1's text) or a later one.
\*
\* THE STRENGTHENING. `Pending` is the set of tokens whose session has recorded and not yet
\* revoked. PairCovered: of any two distinct live recorded tokens, one is Pending. A revoke step
\* leaves exactly one live recorded token, its own; a record adds a Pending one; a delivery moves
\* no token in or out of Pending. A Pending token is never delivered, so two live DELIVERED
\* tokens cannot exist. Under Atomic nothing is ever Pending, and PairCovered says "one live
\* recorded token", which is the rule's own "So" sentence.
\*
\* D11 -- as tla/TokenReplace.tla, plus: tokens are drawn from 0..MaxTok and sessions from a
\* fixed three-element set. Neither bound is in the argument above (nothing in it counts tokens
\* or sessions), but the solver is checking the strengthening over those sets, not over Int.
EXTENDS Integers

CONSTANTS
  \* @type: Set(Str);
  Sess,
  \* @type: Str;
  Reading,
  \* @type: Bool;
  Atomic,
  \* @type: Int;
  MaxTok

VARIABLES
  \* @type: Set(Int);
  recorded,
  \* @type: Set(Int);
  delivered,
  \* @type: Set(Int);
  revoked,
  \* @type: Str -> Str;
  pc,
  \* @type: Str -> Int;
  mine,
  \* @type: Int;
  next

vars == << recorded, delivered, revoked, pc, mine, next >>

Tok == 0..MaxTok
Live(X) == X \ revoked

Victims(t) ==
  (IF Reading = "delivered" THEN Live(delivered)
   ELSE IF Reading = "recorded" THEN Live(recorded)
   ELSE {}) \ {t}

Init ==
  /\ recorded = {0} /\ delivered = {0} /\ revoked = {}
  /\ pc = [s \in Sess |-> "idle"]
  /\ mine = [s \in Sess |-> 0]
  /\ next = 1

Mint(s) ==
  /\ pc[s] = "idle" /\ next <= MaxTok
  /\ recorded' = recorded \union {next}
  /\ mine' = [mine EXCEPT ![s] = next]
  /\ next' = next + 1
  /\ \/ /\ Atomic
        /\ revoked' = revoked \union Victims(next)
        /\ pc' = [pc EXCEPT ![s] = "minted"]
     \/ /\ ~Atomic
        /\ revoked' = revoked
        /\ pc' = [pc EXCEPT ![s] = "recorded"]
  /\ UNCHANGED delivered

RevokeAfter(s) ==
  /\ ~Atomic /\ pc[s] = "recorded"
  /\ revoked' = revoked \union Victims(mine[s])
  /\ pc' = [pc EXCEPT ![s] = "minted"]
  /\ UNCHANGED << recorded, delivered, mine, next >>

Deliver(s) ==
  /\ pc[s] = "minted"
  /\ delivered' = delivered \union {mine[s]}
  /\ pc' = [pc EXCEPT ![s] = "idle"]
  /\ UNCHANGED << recorded, revoked, mine, next >>

Next == \E s \in Sess : Mint(s) \/ RevokeAfter(s) \/ Deliver(s)

\* ----- the properties -----
AtMostOneLive == \A a \in Live(delivered) : \A b \in Live(delivered) : a = b
NoStranding ==
  (\A s \in Sess : pc[s] = "idle") => (\E t \in delivered : t \notin revoked)

\* ----- the strengthening -----
Pending == { mine[s] : s \in { x \in Sess : pc[x] = "recorded" } }

TypeOK ==
  /\ recorded \in SUBSET Tok /\ delivered \in SUBSET Tok /\ revoked \in SUBSET Tok
  /\ pc \in [Sess -> {"idle", "recorded", "minted"}]
  /\ mine \in [Sess -> Tok]
  /\ next \in 0..(MaxTok + 1)

Fresh        == \A t \in recorded : t < next
Within       == delivered \subseteq recorded /\ revoked \subseteq recorded
MineRecorded == \A s \in Sess : pc[s] # "idle" => mine[s] \in recorded
Distinct     == \A s \in Sess : \A u \in Sess :
                  (s # u /\ pc[s] # "idle" /\ pc[u] # "idle") => mine[s] # mine[u]
PendingUndelivered == \A s \in Sess : pc[s] = "recorded" => mine[s] \notin delivered
PairCovered  == \A a \in Live(recorded) : \A b \in Live(recorded) :
                  a # b => (a \in Pending \/ b \in Pending)

IndInit ==
  /\ TypeOK /\ Fresh /\ Within /\ MineRecorded /\ Distinct /\ PendingUndelivered
  /\ PairCovered /\ AtMostOneLive

\* ----- constant inits -----
ConstInitOK ==
  /\ Sess = {"s1", "s2", "s3"} /\ Reading = "recorded" /\ Atomic = TRUE /\ MaxTok = 6

\* B1's rule at a kernel that records, then revokes in a later step.
ConstInitSplit ==
  /\ Sess = {"s1", "s2", "s3"} /\ Reading = "recorded" /\ Atomic = FALSE /\ MaxTok = 6

\* CONTROL (was the FINDING against 0.8.3.39; B1 folded its fix at 0.8.3.41): the superseded
\* "previously delivered" text, two concurrent sessions.
ConstInitFindingDelivered ==
  /\ Sess = {"s1", "s2"} /\ Reading = "delivered" /\ Atomic = TRUE /\ MaxTok = 4

\* NEG CONTROL: pre-0.8.3.38, no revocation on replacement.
ConstInitBugNone ==
  /\ Sess = {"s1"} /\ Reading = "none" /\ Atomic = TRUE /\ MaxTok = 4

\* NEG CONTROL: the split kernel strands the remote (availability, not safety).
ConstInitBugSplitStrands ==
  /\ Sess = {"s1", "s2"} /\ Reading = "recorded" /\ Atomic = FALSE /\ MaxTok = 4
====
