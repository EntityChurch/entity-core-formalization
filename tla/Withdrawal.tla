---- MODULE Withdrawal ----
\* TRACK PIN: v0.8.4.18 (spec-data/MODELING-PIN)
\*
\* A complete withdrawal of one remote identity R at one granter: what it ends, and what survives
\* it. Written for core PROPOSAL-POST-0.8.4-F (DRAFT 1 and Amendments 1-5) before it folded, and
\* re-read against the folded text: -F (with Amendments 1-6) is core 0.8.4.10, and this module is
\* pinned at spec-data/v0.8.4.13/ENTITY-CORE-PROTOCOL.md. `Text` selects which text the machine runs:
\*
\*   Text = "0.8.4"  spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md, the pin until 0.8.4.13 (SUPERSEDED;
\*                   kept as controls of the text -F replaced):
\*     §4.2   v0.8.4: "A token a fresh mint replaces is revoked [MUST]. When the granter records a
\*             freshly minted handshake token for a remote identity (at `authenticate` or `renew`),
\*             it revokes (§5.1), in the same step, every handshake token it has recorded for that
\*             identity that is unexpired and unrevoked."
\*     §6.2   v0.8.2 through v0.8.4, CAP-4: "an implementation MUST be able to name the capability delivered to a
\*             given remote identity" ... "By §4.2 there is at most one live" ... "A complete
\*             withdrawal is the policy write plus `revoke` of outstanding tokens" ... "A token
\*             `request` mints is recorded (§5.1) and returned inline. `revoke` ends it, as does
\*             dropping its record". The MUST names the handshake token; nothing obliges naming
\*             the roots `request` minted. NamePin names exactly what the MUST names.
\*     §6.8 item 5, v0.8.4: "What the check re-reads ... every link's revocation (§5.1
\*             is_revoked), every link's validity interval (§5.5 Validity), and the root's
\*             issuance record (§5.5 Root trust)." -- StoredReadsRecord = TRUE.
\*
\*   Text = "F"    THE TEXT: 0.8.4.13, as -F folded into it (verbatim from the pinned snapshot):
\*     §4.2   "**A mint revokes nothing `[MUST]`.** A token minted for an identity, at
\*             `authenticate` or `renew`, leaves every earlier token of that identity as it was:
\*             the granter neither revokes one nor drops its record because it minted another."
\*     §6.2   "an implementation MUST be able to name every unrevoked root whose grantee is a given
\*             remote identity and which it holds, through its issuance record or as a link of a
\*             chain a stored entry carrying `minted_under` persisted, whatever the state of that
\*             chain's other links" -- RootFilter = "any" is the text (F10). "The stored entries
\*             it reads are the authority this peer stores: an entry a reader at this peer honors
\*             by its `minted_under` without its root's issuance record (§5.1) — a handler's grant
\*             (§6.8 item 5), a policy entry, and an entry an extension stores and honors the same
\*             way — whichever operation or extension stored it." -- `entries` below is every such
\*             entry, whatever its home. "**A complete withdrawal is the policy write, then
\*             `revoke` of every root so named, for immediacy.**" "What was delegated from a
\*             revoked root, and what was minted under it (*Mints at a caller's request*, rule 3),
\*             ends with it (§5.1)."
\*     §6.8 item 5: "every link's revocation (§5.1 `is_revoked`), and every link's validity
\*             interval (§5.5 *Validity*). The root's issuance record is not among them (§5.1)."
\*             -- StoredReadsRecord = FALSE.
\*     §6.2 rule 3: a reader of `minted_under` "checks every link of its chain for validity (§5.5
\*             *Validity*) and revocation (§5.1 `is_revoked`)" -- EntryOK reads every link.
\*     The property is -F sec. 8's: "after the policy write and the `revoke` of every root F3
\*             names for an identity, no token of that identity is honored at the granter", with
\*             one exception, -F sec. 5's: "A mint that reads a policy entry before a withdrawal's
\*             write and records its token after the withdrawal has named the identity's roots
\*             survives the withdrawal." -- the ghost `excepted`, the only exemption WithdrawalEnds
\*             allows. ⚠ The folded spec does not state that exception: -F sec. 5 put the race
\*             "out of scope", and under §6.2's definition of complete such a root stays live.
\*             The exemption rests on the proposal's text, not the pin's, and is said so here.
\*
\* Unchanged homes this reads, at the pin: §5.1 "A capability is revoked when a marker exists ...
\* for its content hash h, or for the content hash of any link in its chain"; "A peer MAY drop a
\* record at any time"; §5.5 Validity: "valid at a verifier iff start < end and start - S <= now <
\* end + S" (a link is valid, not yet valid, or expired); §5.2 step 4b, root trust: a presented
\* root needs its record.
\*
\* `Naming` selects how far the naming reaches (Text = "F" only):
\*   "records"       DRAFT 1's F3: roots whose issuance record it holds.
\*   "stored"        as folded: records, or the root of any chain a stored entry persisted,
\*                   whatever the state of that chain's other links (-F sec. 10.2 + sec. 11.3). THE TEXT.
\*   "stored-live"   -F sec. 10.2 without -F sec. 11.3: a stored chain counts only while its readers honor it.
\* `RootFilter`: "unexpired" names only roots not expired at the naming (F3 through Amendment 2:
\* "every unexpired, unrevoked root"); "any" names expired ones too (F10, the text). `ClockBack`: the granter's clock may step
\* back, so an expired link can read valid again and a valid one not yet valid. -F sec. 11.2 (F8)
\* treats that as in scope: the two readings "part only after the verifier's clock steps back".
\* `MarkerDrop`: when the granter may remove a revocation marker. §5.1 at 0.8.4.13 (W-2, folded):
\* "**A peer does not drop a marker while anything it ends is held `[MUST]`**: the issuance record
\* of a root whose chain carries the link the marker names, or a stored entry whose persisted
\* chain contains that link. ... Expiry is a reading of a clock, and no marker is dropped on it."
\* "unheld" is that text: one is dropped only when nothing it ends is held. "never" is the stronger
\* premise F10 first rested on. "expired" drops a marker once its link reads expired -- a
\* revocation list's usual pruning, which the text now forbids: a CONTROL (WithdrawalMarkerExpired).
\* `Judge`: whether a stored entry can be one the naming cannot judge (F14), as folded into §6.2:
\* "An entry of that authority the naming cannot judge — one that does not decode (its `data` not
\* a map included), whose chain does not resolve, or whose bound entity this peer does not hold —
\* does not stop it: **the naming names every root it can judge and reports that it is
\* incomplete.** A withdrawal is complete when a naming that reports itself complete has been
\* followed by the `revoke` of every root it names; an entry repaired or removed is judged by
\* running the naming again." F15 (-F sec. 14.2): "The bytes can also return, by sync or a fetch
\* by hash, and the entry is then read as written". While they are away the entry is dead, so no
\* reader honors it (EntryOK).
\*   "none"     no entry is ever unjudged: every reading before Amendment 5, unchanged.
\*   "latched"  the naming runs once; the withdrawal is complete once its revoke is done and no
\*              unjudged entry is stored -- Amendment 5's "not complete while such an entry is
\*              stored" read as SUFFICIENT. That clause was struck at the fold: a CONTROL
\*              (WithdrawalJudgeLatched; it was FM-07d-1's finding).
\*   "renamed"  complete once a naming that reported itself complete has had every root it named
\*              revoked; while the last naming reported incomplete, the naming may run again.
\*              THE TEXT (our FM-07d-1 sentence, folded word for word).
\* §6.2's "An entity elsewhere that carries a field of that name is not authority, and the naming
\* does not read it" needs no machine: `entries` is stored AUTHORITY (a reader honors it,
\* EntryOK), and an entity no reader honors is in no property here.
\*
\* D11 -- NOT IN THE MODEL. Signatures, scope and attenuation (a link here is valid or not and
\* revoked or not; every grant is "full" or "floor"); delegation caveats (no link carries any, so
\* §6.2 rule 4 and section 4.4's handshake bound, 0.8.4.18, refuse and clamp nothing here: tla/MintDepth.tla's); the floor itself (a token minted from an
\* empty entry carries the floor, which a withdrawal does not end and the property exempts); the
\* `peers`, `handlers`, `operations` dimensions; S's delegation to R (-F sec. 11.1 F7 states a
\* withdrawal of R does not reach it: every chain here is rooted in a root issued to R); a
\* restart (§5.1 "Across a restart" is tla/RevokeChain.tla's); the `revoke` operation's own two
\* steps (marker before index, RevokeChain's) -- here a withdrawal's revoke is one step per root
\* set; reuse of a still-valid token (a granter that always mints fresh, which the text allows);
\* a chain deeper than root -> one delegated link; operator revokes outside a withdrawal; an
\* unjudged entry's REMOVAL (F14's "or removed": no entry is ever removed here, so the one way out
\* of unjudged is its bytes returning); F9's fail-closed naming, which stalls a withdrawal rather
\* than weakening it -- an availability question, and every property here is safety. One
\* granter, one identity R, one delegate Q. Kinds: "hs" (authenticate or renew) and "req"
\* (`request`): both are roots (§6.2 Evaluation contract), and only the v0.8.4 text treats them apart.

EXTENDS Naturals, FiniteSets

CONSTANTS
  MaxRoots,          \* roots minted for R over the run
  Sess,              \* concurrent mints in flight
  Text,              \* "0.8.4" | "F"
  Naming,            \* "records" | "stored" | "stored-live"   (Text = "F")
  RootFilter,        \* "unexpired" | "any"
  StoredReadsRecord, \* TRUE: §6.8 item 5 as pinned. FALSE: -F F6
  ClockBack,         \* TRUE: the clock may step back
  MarkerDrop,        \* "never" | "expired" | "unheld"
  Judge              \* "none" | "latched" | "renamed"   (-F F14)

Roots == 1..MaxRoots
\* Link ids: root t, and t's one delegated child (R -> Q), MaxRoots + t.
Links == 1..(2 * MaxRoots)
IsChild(l) == l > MaxRoots
RootOf(l) == IF IsChild(l) THEN l - MaxRoots ELSE l
Chain(l) == IF IsChild(l) THEN {l, l - MaxRoots} ELSE {l}

VARIABLES
  n,          \* roots minted so far
  kind,       \* root -> "hs" | "req"
  grade,      \* root -> "full" | "floor": what the policy read at its mint granted
  exists,     \* links that exist
  val,        \* link -> "notyet" | "valid" | "expired" (the granter's clock against its interval)
  records,    \* roots whose issuance record is held
  markers,    \* revocation markers (links)
  byMint,     \* markers a mint wrote (Text = "0.8.4" only): the C2 ghost
  entries,    \* links some stored entry carries as `minted_under` (its chain is Chain(u))
  policy,     \* R's entry: "full" | "floor"
  wpc,        \* withdrawal: "none" | "written" | "named" | "done"
  named,      \* what the naming returned
  pc, g, rbw, \* per session: "idle" | "read"; the grade it read; read before the write?
  excepted,   \* ghost: roots -F sec. 5's exception covers
  unjudged,   \* stored entries the naming cannot judge now (their bound entity not held, F15)
  incomplete, \* the last naming reported itself incomplete (F14)
  revokedW,   \* every root a withdrawal's revoke has ended, over every naming run
  rerunNew    \* ghost: a naming run after an incomplete one named a root not yet revoked

vars == <<n, kind, grade, exists, val, records, markers, byMint, entries, policy, wpc, named,
          pc, g, rbw, excepted, unjudged, incomplete, revokedW, rerunNew>>
JudgeVars == <<unjudged, incomplete, revokedW, rerunNew>>

Valid(l) == val[l] = "valid"
\* §5.1 is_revoked: a marker on any link of the chain.
Revoked(l) == \E x \in Chain(l) : x \in markers
\* A chain presented to the granter: every link unrevoked and valid, and the root's record held.
Honored(l) == l \in exists /\ ~Revoked(l) /\ (\A x \in Chain(l) : Valid(x)) /\ RootOf(l) \in records
\* A stored entry minted under u, read at dispatch or at a mint (§6.8 item 5, rule 3).
EntryOK(u) == u \in entries /\ u \notin unjudged /\ ~Revoked(u) /\ (\A x \in Chain(u) : Valid(x))
                /\ (StoredReadsRecord => RootOf(u) \in records)

Full == {t \in Roots : t <= n /\ grade[t] = "full"}

Init ==
  /\ n = 0
  /\ kind = [t \in Roots |-> "hs"] /\ grade = [t \in Roots |-> "floor"]
  /\ exists = {} /\ val = [l \in Links |-> "notyet"]
  /\ records = {} /\ markers = {} /\ byMint = {} /\ entries = {}
  /\ policy = "full" /\ wpc = "none" /\ named = {}
  /\ pc = [s \in Sess |-> "idle"] /\ g = [s \in Sess |-> "floor"] /\ rbw = [s \in Sess |-> FALSE]
  /\ excepted = {}
  /\ unjudged = {} /\ incomplete = FALSE /\ revokedW = {} /\ rerunNew = FALSE

\* A mint's policy read (authenticate, renew or request).
ReadPolicy(s) ==
  /\ pc[s] = "idle" /\ n < MaxRoots
  /\ pc' = [pc EXCEPT ![s] = "read"]
  /\ g' = [g EXCEPT ![s] = policy]
  /\ rbw' = [rbw EXCEPT ![s] = (wpc = "none")]
  /\ UNCHANGED <<n, kind, grade, exists, val, records, markers, byMint, entries, policy, wpc,
                 named, excepted>> /\ UNCHANGED JudgeVars

\* The mint records its root (§5.1: before the response is sent). Under the v0.8.4 text, a handshake
\* mint revokes, in the same step, every recorded unexpired unrevoked handshake token of R.
PinVictims(k) ==
  IF Text = "0.8.4" /\ k = "hs"
    THEN {t \in records : kind[t] = "hs" /\ val[t] # "expired" /\ t \notin markers}
    ELSE {}
Record(s, k) ==
  /\ pc[s] = "read" /\ n < MaxRoots
  /\ LET t == n + 1 IN
     /\ n' = t
     /\ kind' = [kind EXCEPT ![t] = k]
     /\ grade' = [grade EXCEPT ![t] = g[s]]
     /\ exists' = exists \cup {t}
     /\ val' = [val EXCEPT ![t] = "valid"]
     /\ records' = records \cup {t}
     /\ markers' = markers \cup PinVictims(k)
     /\ byMint' = byMint \cup PinVictims(k)
     /\ excepted' = IF rbw[s] /\ wpc \in {"named", "done"} /\ g[s] = "full"
                      THEN excepted \cup {t} ELSE excepted
  /\ pc' = [pc EXCEPT ![s] = "idle"]
  /\ UNCHANGED <<entries, policy, wpc, named, g, rbw>> /\ UNCHANGED JudgeVars

\* R delegates a child of root t to Q; its interval may start in the future.
Delegate(t) ==
  /\ t \in exists /\ grade[t] = "full" /\ (MaxRoots + t) \notin exists
  /\ \E v \in {"valid", "notyet"} :
       /\ exists' = exists \cup {MaxRoots + t}
       /\ val' = [val EXCEPT ![MaxRoots + t] = v]
  /\ UNCHANGED <<n, kind, grade, records, markers, byMint, entries, policy, wpc, named, pc, g,
                 rbw, excepted>> /\ UNCHANGED JudgeVars

\* `register` or `configure` under a presented chain the granter honors: a stored entry
\* carrying it as `minted_under` (§6.2 rule 3; the chain persisted, §6.5).
Store(u) ==
  /\ Honored(u) /\ grade[RootOf(u)] = "full" /\ u \notin entries
  /\ entries' = entries \cup {u}
  /\ UNCHANGED <<n, kind, grade, exists, val, records, markers, byMint, policy, wpc, named, pc,
                 g, rbw, excepted>> /\ UNCHANGED JudgeVars

\* §5.1: "A peer MAY drop a record at any time".
Drop(t) ==
  /\ t \in records
  /\ records' = records \ {t}
  /\ UNCHANGED <<n, kind, grade, exists, val, markers, byMint, entries, policy, wpc, named, pc,
                 g, rbw, excepted>> /\ UNCHANGED JudgeVars

\* The clock against one link's interval. Forward: notyet -> valid -> expired. Back: the reverse.
Tick(l) ==
  /\ l \in exists
  /\ \/ val[l] = "notyet" /\ val' = [val EXCEPT ![l] = "valid"]
     \/ val[l] = "valid" /\ val' = [val EXCEPT ![l] = "expired"]
     \/ ClockBack /\ val[l] = "expired" /\ val' = [val EXCEPT ![l] = "valid"]
     \/ ClockBack /\ val[l] = "valid" /\ val' = [val EXCEPT ![l] = "notyet"]
  /\ UNCHANGED <<n, kind, grade, exists, records, markers, byMint, entries, policy, wpc, named,
                 pc, g, rbw, excepted>> /\ UNCHANGED JudgeVars

\* A marker removed (MarkerDrop # "never"). Nothing re-adds a record or stores an entry on a root
\* whose record is gone (Store needs Honored), so "unheld" is stable once true.
Unheld(l) == RootOf(l) \notin records /\ \A u \in entries : l \notin Chain(u)
DropMarker(l) ==
  /\ l \in markers
  /\ CASE MarkerDrop = "expired" -> val[l] = "expired"
       [] MarkerDrop = "unheld"  -> Unheld(l)
       [] OTHER                  -> FALSE
  /\ markers' = markers \ {l}
  /\ UNCHANGED <<n, kind, grade, exists, val, records, byMint, entries, policy, wpc, named, pc,
                 g, rbw, excepted>> /\ UNCHANGED JudgeVars

\* --- the withdrawal: the policy write, then the naming, then `revoke` of what was named. ---
Write ==
  /\ wpc = "none" /\ policy' = "floor" /\ wpc' = "written"
  /\ UNCHANGED <<n, kind, grade, exists, val, records, markers, byMint, entries, named, pc, g,
                 rbw, excepted>> /\ UNCHANGED JudgeVars

Unexpired(t) == RootFilter = "any" \/ val[t] # "expired"
\* F14: the naming reads what it can judge; an unjudged entry's root cannot be known.
StoredRoots(live) == {RootOf(u) : u \in {x \in entries \ unjudged : ~live \/ EntryOK(x)}}
HeldByF ==
  CASE Naming = "records"     -> records
    [] Naming = "stored"      -> records \cup StoredRoots(FALSE)
    [] Naming = "stored-live" -> records \cup StoredRoots(TRUE)
\* The v0.8.4 MUST: the handshake token delivered, i.e. every live recorded handshake token.
NamePin == {t \in records : kind[t] = "hs" /\ t \notin markers /\ Unexpired(t)}
NameF == {t \in HeldByF : t \in exists /\ ~IsChild(t) /\ t \notin markers /\ Unexpired(t)}

Name ==
  /\ wpc = "written"
  /\ named' = IF Text = "0.8.4" THEN NamePin ELSE NameF
  /\ wpc' = "named"
  /\ incomplete' = (unjudged # {})
  /\ UNCHANGED <<n, kind, grade, exists, val, records, markers, byMint, entries, policy, pc, g,
                 rbw, excepted>> /\ UNCHANGED <<unjudged, revokedW, rerunNew>>

\* Judge = "renamed": the last naming reported itself incomplete, so the naming runs again.
Rename ==
  /\ Judge = "renamed" /\ wpc = "done" /\ incomplete
  /\ named' = NameF
  /\ wpc' = "named"
  /\ incomplete' = (unjudged # {})
  /\ rerunNew' = (rerunNew \/ NameF \ revokedW # {})
  /\ UNCHANGED <<n, kind, grade, exists, val, records, markers, byMint, entries, policy, pc, g,
                 rbw, excepted>> /\ UNCHANGED <<unjudged, revokedW>>

RevokeNamed ==
  /\ wpc = "named"
  /\ markers' = markers \cup named
  /\ revokedW' = revokedW \cup named
  /\ wpc' = "done"
  /\ UNCHANGED <<n, kind, grade, exists, val, records, byMint, entries, policy, named, pc, g,
                 rbw, excepted>> /\ UNCHANGED <<unjudged, incomplete, rerunNew>>

\* F15: a stored entry's bound entity stops being held, and comes back by sync or fetch by hash.
Lose(u) ==
  /\ Judge # "none" /\ u \in entries \ unjudged
  /\ unjudged' = unjudged \cup {u}
  /\ UNCHANGED <<n, kind, grade, exists, val, records, markers, byMint, entries, policy, wpc,
                 named, pc, g, rbw, excepted>> /\ UNCHANGED <<incomplete, revokedW, rerunNew>>
Return(u) ==
  /\ u \in unjudged
  /\ unjudged' = unjudged \ {u}
  /\ UNCHANGED <<n, kind, grade, exists, val, records, markers, byMint, entries, policy, wpc,
                 named, pc, g, rbw, excepted>> /\ UNCHANGED <<incomplete, revokedW, rerunNew>>

Next ==
  \/ \E s \in Sess : ReadPolicy(s) \/ \E k \in {"hs", "req"} : Record(s, k)
  \/ \E t \in Roots : Delegate(t) \/ Drop(t)
  \/ \E l \in Links : Store(l) \/ Tick(l) \/ DropMarker(l) \/ Lose(l) \/ Return(l)
  \/ Write \/ Name \/ Rename \/ RevokeNamed

Spec == Init /\ [][Next]_vars

TypeOK ==
  /\ n \in 0..MaxRoots /\ exists \subseteq Links /\ records \subseteq Roots
  /\ markers \subseteq Links /\ entries \subseteq exists /\ excepted \subseteq Full
  /\ wpc \in {"none", "written", "named", "done"} /\ named \subseteq Roots
  /\ unjudged \subseteq entries /\ incomplete \in BOOLEAN /\ revokedW \subseteq Roots
  /\ rerunNew \in BOOLEAN

\* -F sec. 8, with -F sec. 10.5's clause: once the withdrawal is done, nothing rooted in a root of R that
\* carries more than the floor is honored -- presented, or as a stored entry -- except a root -F
\* sec. 5's exception covers. "done" is the withdrawal COMPLETE, which F14 makes a question of
\* its own (`Judge`); with no unjudged entry, complete is the revoke done.
Complete ==
  CASE Judge = "latched" -> wpc = "done" /\ unjudged = {}
    [] Judge = "renamed" -> wpc = "done" /\ ~incomplete
    [] OTHER             -> wpc = "done"
WithdrawalEnds ==
  Complete =>
    \A l \in exists : RootOf(l) \in Full \ excepted => ~Honored(l) /\ ~EntryOK(l)

\* -F sec. 1 C2 and -F sec. 10.1 (rows F-6, F-7): only a revoke ends what was stored. A stored entry whose
\* chain carries no marker the withdrawal's revoke wrote, and every link of which is valid, is honored --
\* a re-mint (the v0.8.4 marker) and a dropped record (item 5's reading) each end nothing.
\* An unjudged entry is dead while its bytes are away (F15), so it is outside the antecedent.
ByRevoke == revokedW
OnlyRevokeEnds ==
  \A u \in entries \ unjudged :
    (\A x \in Chain(u) : x \notin ByRevoke /\ Valid(x)) => EntryOK(u)

\* Non-vacuity. Two roots of R live at once (F1: -F row F-1); the exception reached; a
\* withdrawal that ended something that had been stored.
WitnessOneLive == Cardinality({t \in Full : Honored(t)}) <= 1
WitnessNoException == ~(wpc = "done" /\ \E t \in excepted : Honored(t))
WitnessNothingEnded == ~(wpc = "done" /\ \E u \in entries : RootOf(u) \in named /\ ~EntryOK(u))
\* F14 reached: a naming reported itself incomplete, and (Judge = "renamed") a later run named a
\* root the incomplete one could not, and the withdrawal then completed.
WitnessIncomplete == ~(wpc = "done" /\ incomplete)
WitnessRerunNamed == ~(Complete /\ rerunNew)
====
