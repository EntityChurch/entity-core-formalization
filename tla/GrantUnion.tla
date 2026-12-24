---- MODULE GrantUnion ----
\* TRACK PIN: v0.8.4.18 (spec-data/MODELING-PIN)
\*
\* What is a grant FOR? Written for core PROPOSAL-POST-0.8.4-P DRAFT 3 (protocol `dev` @ 64fb9e7,
\* `docs/proposals/active/PROPOSAL-POST-0.8.4-P-AN-ENTRY-THAT-GRANTS-NOTHING-FOR-AN-ACCESS-NEVER-HIDES-ONE-THAT-DOES.md`)
\* and its companion, arch `PROPOSAL-EVERY-HANDLER-SAYS-WHAT-A-REQUEST-ASKS-OF-A-GRANT-ENTRY-AND-A-QUERY-NAMES-ITS-SCOPE`
\* DRAFT 2 (arch `dev` @ 9ef99a35), before -P folds (arch ROUTING-2026-12-14-h, FM-14h-1, FM-14h-2).
\* Checks -P §8's M1-M5 over entries that carry a resource, an allowance and a constraint, and over
\* delegation chains, with the landed rule (§5.2, first entry that passes) as the control.
\* Re-run 2026-12-14 against -P DRAFT 4 Am. 1 (protocol `dev` @ 3a29805; §1 unchanged from DRAFT 3,
\* §1a new) and the companion DRAFT 3 Am. 2 (arch `dev` @ 76e602bf), for arch ROUTING-2026-12-14-k
\* FM-14k-1: Handler "compute-3.42". QUERY 1.13's readings need a type dimension this domain does
\* not carry and are in tla/GrantQuery.tla.
\*
\* AT THE FOLD (re-read 2026-12-20 against the pin, 0.8.4.17; -P folded at 0.8.4.16, the companion as
\* EXTENSION-COMPUTE 3.42 at arch `dev` @ 201161b6, its install block corrected at 5c82f747). The
\* pin's §5.2 is Rule "P3" word for word ("the first entry, in order, that admits it", "An access an
\* entry admits is answered as asked: a term that narrows bounds it at what the request asked for,
\* never at a larger value the entry allows.", "So every request some entry admits is answered as
\* asked, whatever other entries the grant holds and in whatever order."), and adds FM-14b-4 for
\* every handler: "A request's ask for a narrowing term is read at most at what that term's absence
\* reads as (§3.6)." -- `Read` below, which this module applied to "compute-3.42" alone. So at the pin
\* Handler "ceiling" without that clamp (GrantUnionCeilingAskOpen) is no longer a reading the core
\* allows, and "compute-3.42" is the core rule over COMPUTE's terms. The pin's §3.6 premise ("admits
\* only accesses the same entry without that key admits, and answers none more broadly"; "a handler
\* reads a present value above what the absent key reads as, as that value") is CoverIsMonotone per
\* key, with FM-14b-1..3 taken. Folded COMPUTE 3.42 `compute_entry` and `asked_ops` / `ops_limit` are
\* the operators below; its `install` asks for "the default limits every re-evaluation runs at", an
\* ask this module's Asks already range over. "first-passes" is the superseded 0.8.4.13 text, and the
\* five rows that were findings against it and against COMPUTE 3.41 / QUERY 1.12 are controls now.
\*
\* `Rule` selects which entry authorizes an access and what it answers:
\*   "first-passes"  THE TEXT at 0.8.4.13, §5.2: "Each access has one authorizing entry: the first
\*                   entry of the presented capability's `grants`, in order, that passes every test of
\*                   the check that authorizes it." The check tests handler, operation, peer and
\*                   resource, never `allowances` or `constraints` (-P section 0).
\*   "P3"            -P DRAFT 3 §1: "the first entry, in order, that admits it. When none admits it,
\*                   and the handler narrows for some term rather than refusing ..., the authorizing
\*                   entry is the first that admits everything else, and its terms narrow the access
\*                   ... Otherwise the access is refused". "An access an entry admits is answered as
\*                   asked: a term that narrows bounds it at what the request asked for, never at a
\*                   larger value the entry allows."
\*   "entry-bound"   CONTROL: P3's selection with an admitted access bounded at the authorizing entry's
\*                   own value -- DRAFT 2's hole P-7 (COMPUTE's depth), which DRAFT 3's "bounded at the
\*                   ask" sentence closes.
\*   "merge"         CONTROL: the alternative -P section 0 rejects, "Have the handler merge the passing
\*                   entries' terms": refusing terms admitted by any passing entry, the narrowing term
\*                   taken from the most generous passing entry (-P section 0 item 4's 500 secrets).
\*
\* `Handler` selects what an entry's terms admit (§3.6: "handler-interpreted"):
\*   "contract"      §3.6's own reading of the two fields: constraints "Each key is a named
\*                   restriction. Absent = unconstrained. Adding a key narrows access."; allowances
\*                   "Each key is a named privilege. Absent = most restricted. Adding a key expands
\*                   access." The absent cap admits every ask; a present key K restricts nothing more
\*                   than its absence (K is `type_scope: {include: ["*"]}`).
\*   "compute-3.41"  arch `specs/extensions/EXTENSION-COMPUTE.md` v3.41 (arch @ f9a4b890) section 5.2
\*                   `init_budget`: "compute_ops_limit = compute_constraints.max_compute_operations or
\*                   peer_default_max_ops", COMPUTE section 5.5: "Absent keys fall back to peer-wide defaults" -- the
\*                   absent cap admits up to Default, and a present cap may exceed it. The same shape
\*                   is QUERY v1.12 step 8 (arch @ 11b42a9b): "min(expression.limit or
\*                   DEFAULT_QUERY_LIMIT, constraints.max_results or MAX_QUERY_LIMIT)", with nothing
\*                   bounding a present `max_results` by MAX_QUERY_LIMIT.
\*   "ceiling"       THE FIX proposed for the two above (FM-14h-2): an absent limit reads as the peer's
\*                   CEILING, and a present one is clamped to it, so a present key never admits more
\*                   than its absence; the peer default moves into the ASK, where the companion §2
\*                   already puts it for COMPUTE ("asked_depth = params.max_depth or
\*                   peer_default_max_depth"). `Default` is read as the ceiling.
\*   "query-1.12"    QUERY v1.12 section 5.2 step 2: "if scope == "content_store" and constraints.type_scope
\*                   is null: return error(403, "content_store_requires_type_scope")" -- the allowance
\*                   Y (read: `scope: "content_store"`) admits only when the constraint key K
\*                   (`type_scope`) is present.
\*   "compute-3.42"  the companion DRAFT 3 Am. 2 §2 (arch @ 76e602bf) `init_budget`: "ops_limit =
\*                   min(compute_constraints.max_compute_operations or peer_default_max_ops,
\*                   peer_default_max_ops)" -- "ceiling"'s limit -- AND "asked_ops = min(params.budget or
\*                   infinity, bounds.budget or peer_default_max_ops, peer_default_max_ops)": "An ask is
\*                   read at most at the peer's default" (Am. 2), so `Read` clamps the ask too. The
\*                   allowance Y is `content_store_access`, which the request NAMES ("`eval` and `install`
\*                   params gain `content_store_access: bool`"), so selection sees the whole ask.
\*   "compute-dyn"   the companion §2's COMPUTE ask: "An evaluation whose expression holds a
\*                   `compute/lookup/hash` with no path hint asks for `content_store_access`". Under
\*                   COMPUTE v3.41 section 4.8 helpers are "referenced by hash" and reached at run time, so a
\*                   lookup may be in no part of the expression visible before evaluation; section 1.2 (line
\*                   "Without it, eval returns `not_found`") answers it mid-run. An ask whose `vis` is
\*                   FALSE is selected on as if it asked for no allowance, then applied as it is.
\*
\* `Covers` is §5.6 `grant_subset`, transcribed per term: resources a subset (the matcher is Lean's,
\* lean/lemmas/Chain.lean); allowances "Key containment + byte equality" ("if key not in
\* keys(parent_allowances): return false" / "if not bytes_equal(...)"), so a child carries the
\* parent's `programs` value whole or drops the key -- NOT a subset of its value; constraints "key
\* retention + byte equality" ("for key in keys(parent_constraints): if key not in
\* keys(child_constraints): return false"), so a child may ADD a key its parent does not carry.
\* §5.6 `grant_covered_by`: "A child grant is covered if SOME parent grant authorizes at least
\* everything the child grant authorizes."
\*
\* WHAT IS CLAIMED, per -P §8 (each a state predicate over the chain held in `chain`):
\*   M1 AddNeverRemoves     adding an entry to a grant never removes an access it admitted
\*   M2 RootAdmitsLeaf      every access a valid leaf of a chain admits, the chain's root admits
\*   M3 HolderAdmitsDelegate a holder admits every access its valid delegate admits
\*   M4 OrderFree           whether an access is admitted does not depend on entry order
\*   M5 OneEntryWhole       an access is answered under one entry's terms, whole
\* and three more the draft states but does not number:
\*   AnsweredAsAsked        -P's Requirement: "Every request that some entry admits as asked is
\*                          answered as asked, whatever other entries the grant holds and in
\*                          whatever order."
\*   NarrowedIsAskable      -P principle 1: order picks which entry narrows, and "a caller that names
\*                          every term gets an answer order cannot change" -- a narrowed answer is
\*                          one some request is admitted as asking for, so order hides nothing a
\*                          caller cannot name.
\*   DelegateAnswerAskable  M3 for answers, not only admissions: whatever a delegate is answered,
\*                          its holder is answered for some request on the same resource.
\* and the premise §8's argument for M2 rests on ("covering is monotone in admission: the parent's
\* scope contains the child's, its `allowances` are a superset with equal values, and its
\* `constraints` a subset with equal values, so the parent admits whatever the child does"):
\*   CoverIsMonotone        Covers(p, c) /\ Admits(c, q) => Admits(p, q), per entry pair. FM-14h-2.
\*
\* D11 -- NOT IN THE MODEL. Handlers, operations and peers (folded into the resource: each is matched
\* per entry by the same check, and §5.6 compares each as a subset); the matcher (`matches_scope`,
\* path patterns, excludes, frames: Lean's lean/lemmas/Chain.lean, tla/FrameCanon.tla); unreadable
\* entries and the `constraints_declared` skip (§3.6, §5.6: such an entry does not pass, under every
\* rule alike); the serve bound (-P §1: "decides whether it passes and carries no terms"); expiry,
\* caveats, revocation (tla/RevokeChain.tla, tla/CaveatDeny.tla); WHICH refusal code a refused access
\* gets (-P: "the answer the first passing entry gives" -- here one value, "refused", so the order
\* dependence of the code is not seen; tla/RefusalOrder.tla does not see it either); the per-result
\* path check QUERY keeps over the whole capability (a separate access, the companion section 0); a second
\* narrowing term (QUERY's unnamed `type_filter`), so P-8 is exercised with one narrowing term, the
\* cap, which already makes the fallback's answer order-dependent. A request asks for at most one
\* allowance value. Grants of at most `MaxEntries` entries; chains of at most `ChainLen` links.

EXTENDS Naturals, Sequences, FiniteSets

CONSTANTS Rule,        \* "first-passes" | "P3" | "entry-bound" | "merge"
          Handler,     \* "contract" | "compute-3.41" | "ceiling" | "compute-3.42" | "query-1.12" | "compute-dyn"
          Caps,        \* the present cap values, a subset of 1..MaxAsk
          Keys,        \* {FALSE} or BOOLEAN: whether an entry may carry the constraint key K
          MaxAsk,      \* the largest count a request asks for
          Default,     \* "compute-3.41": what an absent cap reads as (peer_default_*); "ceiling", "compute-3.42": the ceiling
          MaxEntries,  \* entries per grant
          ChainLen     \* links per chain, root first

Res     == {"r1", "r2"}
ResSets == {{"r1"}, {"r1", "r2"}}
Alws    == {"none", "X", "XY"}     \* `programs` absent, ["X"], ["X","Y"]
CapVals == {0} \cup Caps          \* 0: the key absent (every present cap is >= 1)
Entries == [res : ResSets, alw : Alws, cap : CapVals, key : Keys]
Vis     == IF Handler = "compute-dyn" THEN BOOLEAN ELSE {TRUE}
Asks    == [res : Res, a : {"none", "X", "Y"}, n : 1..MaxAsk, vis : Vis]
Refused == [a |-> "refused", n |-> 0]   \* a record, so TLC can compare it with an answer

SeqsUpTo(S, k) == UNION {[1..m -> S] : m \in 1..k}
Grants == SeqsUpTo(Entries, MaxEntries)

VARIABLE chain   \* a sequence of grants: chain[1] the root, chain[k+1] delegated from chain[k]
vars == <<chain>>

Min(a, b) == IF a <= b THEN a ELSE b
MinOf(S) == CHOOSE i \in S : \A j \in S : i <= j
MaxOf(S) == CHOOSE i \in S : \A j \in S : i >= j

\* ---- what one entry's terms admit -------------------------------------------------------------
AlwHas(e, a) == CASE a = "none" -> TRUE
                  [] a = "X"    -> e.alw \in {"X", "XY"}
                  [] a = "Y"    -> e.alw = "XY"
RefusingOK(e, a) == AlwHas(e, a) /\ (Handler = "query-1.12" /\ a = "Y" => e.key)
Limit(e) == CASE Handler = "compute-3.41" -> IF e.cap = 0 THEN Default ELSE e.cap
               [] Handler \in {"ceiling", "compute-3.42"} -> IF e.cap = 0 THEN Default ELSE Min(e.cap, Default)
               [] OTHER                    -> IF e.cap = 0 THEN MaxAsk ELSE e.cap
\* What the handler reads the ask as. Only "compute-3.42" reads an ask above the ceiling as the
\* ceiling (companion Am. 2); every other reading takes the ask as named. Idempotent, so each
\* operator below may apply it to an ask already read.
Read(q) == IF Handler = "compute-3.42" THEN [q EXCEPT !.n = Min(q.n, Default)] ELSE q
Passes(e, q) == q.res \in e.res
\* What selection sees of an ask: under "compute-dyn" an allowance needed only at run time is unseen.
Seen(q) == IF q.vis THEN q ELSE [q EXCEPT !.a = "none"]
Admits(e, q0) == LET q == Read(q0) IN Passes(e, q) /\ RefusingOK(e, q.a) /\ q.n <= Limit(e)
NarrowOK(e, q) == Passes(e, q) /\ RefusingOK(e, q.a)
AsAsked(q0) == LET q == Read(q0) IN [a |-> q.a, n |-> q.n]
\* The answer an entry gives when it authorizes the access (applied to the ask as it really is).
EntryAnswer(e, q0) ==
  LET q == Read(q0) IN
  IF ~NarrowOK(e, q) THEN Refused
  ELSE IF Rule = "entry-bound" THEN [a |-> q.a, n |-> Limit(e)]
  ELSE [a |-> q.a, n |-> Min(q.n, Limit(e))]

\* ---- which entry authorizes, per rule ---------------------------------------------------------
Idx(g) == DOMAIN g
Answer(g, q0) ==
  LET q    == Read(q0)
      sq   == Seen(q)
      pass == {i \in Idx(g) : Passes(g[i], q)}
      adm  == {i \in Idx(g) : IF Rule = "entry-bound" THEN NarrowOK(g[i], sq) /\ Limit(g[i]) >= sq.n
                                                     ELSE Admits(g[i], sq)}
      nar  == {i \in Idx(g) : NarrowOK(g[i], sq)}
  IN CASE Rule = "first-passes" ->
            IF pass = {} THEN Refused ELSE EntryAnswer(g[MinOf(pass)], q)
       [] Rule \in {"P3", "entry-bound"} ->
            IF adm # {} THEN EntryAnswer(g[MinOf(adm)], q)
            ELSE IF nar # {} THEN EntryAnswer(g[MinOf(nar)], q)
            ELSE Refused
       [] Rule = "merge" ->
            IF pass = {} \/ ~(\E i \in pass : RefusingOK(g[i], q.a)) THEN Refused
            ELSE [a |-> q.a, n |-> Min(q.n, MaxOf({Limit(g[i]) : i \in pass}))]

Admitted(g, q) == Answer(g, q) = AsAsked(q)
SomeEntryAdmits(g, q) == \E i \in Idx(g) : Admits(g[i], q)

\* ---- §5.6 grant_subset / grant_covered_by ----------------------------------------------------
Covers(p, c) ==
  /\ c.res \subseteq p.res
  /\ (c.alw = "none" \/ c.alw = p.alw)          \* key containment + bytes_equal
  /\ (p.cap # 0 => c.cap = p.cap)          \* key retention + bytes_equal; a child may add it
  /\ (p.key => c.key)
ValidChild(c, p) == \A j \in Idx(c) : \E i \in Idx(p) : Covers(p[i], c[j])

\* ---- the state: a chain, grown one valid delegation at a time ---------------------------------
Init == chain \in {<<g>> : g \in Grants}
Next == /\ Len(chain) < ChainLen
        /\ \E c \in Grants : ValidChild(c, chain[Len(chain)]) /\ chain' = Append(chain, c)
Spec == Init /\ [][Next]_vars

TypeOK == /\ chain \in Seq(Grants)
          /\ Len(chain) \in 1..ChainLen
          /\ \A k \in 1..Len(chain) - 1 : ValidChild(chain[k + 1], chain[k])

Root == chain[1]
Leaf == chain[Len(chain)]
AtRoot == Len(chain) = 1       \* single-grant properties are checked once per grant, at Init

Insert(g, i, e) == SubSeq(g, 1, i - 1) \o <<e>> \o SubSeq(g, i, Len(g))
Perms(n) == {f \in [1..n -> 1..n] : \A x, y \in 1..n : x # y => f[x] # f[y]}
Permute(g, f) == [i \in 1..Len(g) |-> g[f[i]]]

\* ---- the properties --------------------------------------------------------------------------
M1_AddNeverRemoves ==
  AtRoot => \A q \in Asks, e \in Entries, i \in 1..Len(Root) + 1 :
              Admitted(Root, q) => Admitted(Insert(Root, i, e), q)
M4_OrderFree ==
  AtRoot => \A q \in Asks, f \in Perms(Len(Root)) :
              Admitted(Root, q) <=> Admitted(Permute(Root, f), q)
M5_OneEntryWhole ==
  AtRoot => \A q \in Asks :
              Answer(Root, q) = Refused \/ \E i \in Idx(Root) : Answer(Root, q) = EntryAnswer(Root[i], q)
AnsweredAsAsked ==
  AtRoot => \A q \in Asks : SomeEntryAdmits(Root, q) => Admitted(Root, q)
NarrowedIsAskable ==
  AtRoot => \A q \in Asks :
              Answer(Root, q) # Refused => Admitted(Root, [q EXCEPT !.n = Answer(Root, q).n])
M3_HolderAdmitsDelegate ==
  Len(chain) >= 2 => \A q \in Asks : Admitted(Leaf, q) => Admitted(chain[Len(chain) - 1], q)
M2_RootAdmitsLeaf ==
  \A q \in Asks : Admitted(Leaf, q) => Admitted(Root, q)
DelegateAnswerAskable ==
  Len(chain) >= 2 =>
    \A q \in Asks : Answer(Leaf, q) # Refused =>
      \E q2 \in Asks : q2.res = q.res /\ Answer(chain[Len(chain) - 1], q2) = Answer(Leaf, q)
\* Companion Am. 2: "the second entry grants everything this peer can give, and order hid it". An
\* entry that would admit the ask read at the ceiling authorizes it at the ceiling, whatever comes
\* before it. Asserted only where a limit has a ceiling (`Default`).
AskAboveCeilingNotHidden ==
  AtRoot => \A q \in Asks, i \in Idx(Root) :
              LET c == [q EXCEPT !.n = Min(q.n, Default)]
              IN Admits(Root[i], c) => Answer(Root, q) = AsAsked(c)
\* The two promises lean/lemmas/GrantUnion.lean's `Handler` asks of a reading, checked over every
\* entry and ask of the domain: given these, its theorems carry M1, M4 and (with CoverIsMonotone)
\* M2, M3 to every grant size and chain length, past this model's bound.
HandlerBoundedAtAsk ==
  AtRoot => \A e \in Entries, q \in Asks : Admits(e, q) => EntryAnswer(e, q) = AsAsked(q)
HandlerNarrowStrict ==
  AtRoot => \A e \in Entries, q \in Asks : ~Admits(e, q) => EntryAnswer(e, q) # AsAsked(q)
CoverIsMonotone ==
  Len(chain) >= 2 =>
    \A i \in Idx(chain[Len(chain) - 1]), j \in Idx(Leaf), q \in Asks :
      Covers(chain[Len(chain) - 1][i], Leaf[j]) /\ Admits(Leaf[j], q) =>
        Admits(chain[Len(chain) - 1][i], q)

\* ---- witnesses: asserted to be VIOLATED, so the greens are not of an inert model ---------------
\* -P P-1/P-9: a grant whose first entry passes and grants nothing for the access, and the access
\* admitted all the same.
WitnessHiddenEntryReached ==
  ~(AtRoot /\ \E q \in Asks :
      Passes(Root[1], q) /\ ~Admits(Root[1], q) /\ Admitted(Root, q))
\* -P P-8: a request no entry admits as asked, narrowed, with the narrowing depending on order.
WitnessNarrowOrderDepends ==
  ~(AtRoot /\ \E q \in Asks, f \in Perms(Len(Root)) :
      ~SomeEntryAdmits(Root, q) /\ Answer(Root, q) # Refused /\ Answer(Root, q) # Answer(Permute(Root, f), q))
\* A three-link chain whose leaf admits something.
WitnessDeepChainAdmits ==
  ~(Len(chain) = 3 /\ \E q \in Asks : q.a # "none" /\ Admitted(Leaf, q))
====
