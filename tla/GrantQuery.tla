---- MODULE GrantQuery ----
\* TRACK PIN: v0.8.4.17 (spec-data/MODELING-PIN)
\*
\* QUERY's reading of a grant entry, under core -P's entry selection, before both fold. Written for
\* arch ROUTING-2026-12-14-k FM-14k-1: "Re-check the companion's handler readings, DRAFT 3, against
\* -P DRAFT 4 §1a and M1-M5 ... QUERY's `content_store_types` allowance beside `type_scope`, both
\* clamps". Read against:
\*   core  PROPOSAL-POST-0.8.4-P DRAFT 4 Am. 1 (protocol `dev` @ 3a29805) §1 (the rule, as in
\*         tla/GrantUnion.tla) and §1a ("An entry with a `constraints` key present admits no access the
\*         same entry without that key would refuse, and answers none more broadly. An entry with an
\*         `allowances` key absent admits no access the same entry with that key would refuse ...";
\*         "An `allowances` value the handler cannot read is read as absent, for that key only";
\*         "A `constraints` value it cannot read makes the entry unreadable for that handler").
\*   arch  PROPOSAL-EVERY-HANDLER-SAYS-WHAT-A-REQUEST-ASKS-OF-A-GRANT-ENTRY-AND-A-QUERY-NAMES-ITS-SCOPE
\*         DRAFT 3 Am. 2 (arch `dev` @ 76e602bf) §1, EXTENSION-QUERY 1.13 -- the table of its section 1.2 and
\*         step 1 / step 8 pseudocode of its section 1.3, quoted at each operator below.
\* This is tla/GrantUnion.tla's rule over QUERY's terms instead of a generic allowance and cap. The
\* resource, handler, operation and peer dimensions are folded out (GrantUnion carries them).
\*
\* AT THE FOLD (re-read 2026-12-20 against the pin, 0.8.4.17; -P folded at 0.8.4.16 with arch's
\* FM-14b-1..4 taken, and the companion as EXTENSION-QUERY 1.13 at arch `dev` @ 201161b6). The pin's
\* §3.6 is the premise as the operators below read it: "An entry with a `constraints` key present
\* admits only accesses the same entry without that key admits, and answers none more broadly." and
\* "**An `allowances` value the handler cannot read is read as absent**, for that key only". §5.2
\* states Am. 2's clamp for every handler: "A request's ask for a narrowing term is read at most at
\* what that term's absence reads as (§3.6)." Folded QUERY 1.13 step 1 is the selection modeled here,
\* with the content-store arm of `admits_types` now an argument: "entry = first e in ctx.passing where
\* admits_scope(e, scope) and admits_types(e, asked_types, scope) and admits_count(e, asked_count)",
\* falling back to "admits_scope(e, scope) and (expression.type_filter is null or admits_types(e,
\* asked_types, scope))". Step 8's cap, step 6a and section 5.5.4's relaxation are as quoted below. No
\* operator moves; "query-1.13" is the folded text, and the three controls are superseded readings.
\*
\* `Handler`:
\*   "query-1.13"              the companion as amended twice: THE READING UNDER TEST.
\*   "query-1.13-filter-only"  CONTROL: DRAFT 3 before Am. 1 -- `content_store_types` filters pathless
\*                             results but does not admit (Am. 1: "DRAFT 3 let `content_store_types`
\*                             only filter"), so an entry admits a named type it then drops (Q-P-10).
\*   "query-1.13-ask-open"     CONTROL: DRAFT 3 before Am. 2 -- `max_results` clamped, the ask not
\*                             ("§1a caps every entry's limit at the default, and the ask was not
\*                             capped"), so order hides an entry that grants the ceiling (Q-P-11).
\*   "query-1.12"              CONTROL, landed EXTENSION-QUERY v1.12 (arch @ 11b42a9b) step 2 "if scope
\*                             == "content_store" and constraints.type_scope is null: return error(403,
\*                             "content_store_requires_type_scope")" and step 8 (no ceiling on a present
\*                             `max_results`), read in 1.13's request frame. Only CoverIsMonotone is
\*                             asserted of it: tla/GrantUnion.tla GrantUnionQueryCover is the finding.
\* `Relax`: FALSE is §5.6 `grant_subset` (byte equality); TRUE adds the handler-mediated relaxation core
\* §5.6 permits ("MAY relax the byte equality check for keys where the owning handler has verified that
\* the child value is a valid attenuation") as QUERY section 5.5.4 states it, `max_results` as the companion's
\* section 1.4 amends it ("delegated value MUST be at most the parent's, an absent one counting as
\* MAX_QUERY_LIMIT"), `type_scope` "delegated include set MUST be a subset of parent's include set".
\*
\* WHAT IS CLAIMED: tla/GrantUnion.tla's M1-M5, AnsweredAsAsked, CoverIsMonotone,
\* AskAboveCeilingNotHidden and the two promises lean/lemmas/GrantUnion.lean asks of a handler
\* (HandlerBoundedAtAsk, HandlerNarrowStrict). Checked over EVERY entry and ask of the domain, those
\* two and CoverIsMonotone are what the Lean theorems need to carry M1-M4 past this bound.
\*
\* D11 -- NOT IN THE MODEL. The resource, handler, operation and peer dimensions (GrantUnion); the
\* matcher and id-scope `exclude`s (types are a two-element set, an id-scope one of absent, ["app/user"],
\* ["*"], unreadable); `count` ("asks no count", companion section 1.2); the per-result path check (step 6b, a separate
\* access); WHICH refusal code (`scope_not_authorized`, `content_store_requires_types`,
\* `type_not_authorized` -- one value here, so their order is not checked); `400 invalid_scope` and
\* `501 unsupported_scope` (both answered outside entry selection); DEFAULT_QUERY_LIMIT (asks range
\* over every count, so a query naming no `limit` is one of them); a `scope` allowance whose value is
\* not "content_store" or is unreadable; whether a `type_filter` glob matches (named filters are sets).
\* Grants of at most `MaxEntries` entries; chains of at most `ChainLen` links.

EXTENDS Naturals, Sequences, FiniteSets

CONSTANTS Handler,     \* "query-1.13" | "query-1.13-filter-only" | "query-1.13-ask-open" | "query-1.12"
          Relax,       \* BOOLEAN: QUERY section 5.5.4's handler-mediated relaxation of §5.6's byte equality
          Caps,        \* the present `max_results` values, a subset of 1..MaxAsk
          MaxAsk,      \* the largest `limit` a query names
          MaxQ,        \* MAX_QUERY_LIMIT
          MaxEntries,  \* entries per grant
          ChainLen     \* links per chain, root first

Types   == {"u", "s"}                       \* app/user, app/secret
IdScope == {"none", "U", "US", "bad"}      \* absent, ["app/user"], ["*"], unreadable
Cov(v)  == CASE v = "U" -> {"u"} [] v = "US" -> Types [] OTHER -> {}
\* cs: `allowances.scope: "content_store"`; cst: `allowances.content_store_types`;
\* ts: `constraints.type_scope`; mr: `constraints.max_results` (0: absent).
Entries == [cs : BOOLEAN, cst : IdScope, ts : IdScope, mr : {0} \cup Caps]
\* `expression.type_filter`: not named, "app/user", "app/secret", "app/*" (a glob matching both).
Filters == {"none", "U", "S", "US"}
Asks    == [scope : {"tree", "content_store"}, tf : Filters, n : 1..MaxAsk]
Refused == [types |-> {}, pl |-> {}, n |-> 0]   \* every answer has n >= 1

SeqsUpTo(S, k) == UNION {[1..m -> S] : m \in 1..k}
Grants == SeqsUpTo(Entries, MaxEntries)

VARIABLE chain   \* a sequence of grants: chain[1] the root, chain[k+1] delegated from chain[k]
vars == <<chain>>

Min(a, b) == IF a <= b THEN a ELSE b
MinOf(S) == CHOOSE i \in S : \A j \in S : i <= j

\* ---- what one entry's terms admit, QUERY 1.13, companion section 1.2 -----------------------------
\* "types | `expression.type_filter`, or every type ("*")"
Asked(q) == CASE q.tf = "U" -> {"u"} [] q.tf = "S" -> {"s"} [] OTHER -> Types
\* -P §1a Am. 1: "A `constraints` value it cannot read makes the entry unreadable for that handler" --
\* such an entry authorizes nothing (core §3.6, §5.6), under every reading alike.
Readable(e) == e.ts # "bad"
\* -P §1a Am. 1 / companion section 1.2: "An unreadable `content_store_types` ... is read as absent".
Cst(e) == IF e.cst = "bad" THEN "none" ELSE e.cst
TsCov(e) == IF e.ts = "none" THEN Types ELSE Cov(e.ts)          \* "absent admits every type"
\* Step 8: "cap = min(constraints.max_results or MAX_QUERY_LIMIT, MAX_QUERY_LIMIT)". Landed: no min.
Limit(e) == IF e.mr = 0 THEN MaxQ
            ELSE IF Handler = "query-1.12" THEN e.mr ELSE Min(e.mr, MaxQ)
\* Step 1: "asked_count = min(expression.limit or DEFAULT_QUERY_LIMIT, MAX_QUERY_LIMIT) ; Amendment 2".
Read(q) == IF Handler \in {"query-1.13-ask-open", "query-1.12"} THEN q
           ELSE [q EXCEPT !.n = Min(q.n, MaxQ)]
\* "scope | `"tree"` is admitted by every passing entry. `"content_store"` is admitted only by an entry
\* whose `allowances.scope` is `"content_store"` **and** which carries `allowances.content_store_types`"
ScopeOK(e, q) ==
  CASE q.scope = "tree"       -> TRUE
    [] Handler = "query-1.12" -> e.cs /\ e.ts # "none"
    [] OTHER                  -> e.cs /\ Cst(e) # "none"
\* "`constraints.type_scope` admits it when it covers every type the filter matches ... **For a
\* content-store query, `allowances.content_store_types` must also cover every type the filter
\* matches.**" (the bold sentence is Am. 1; "query-1.13-filter-only" is without it)
TypesOK(e, q) ==
  /\ Asked(q) \subseteq TsCov(e)
  /\ (q.scope = "content_store" /\ Handler \in {"query-1.13", "query-1.13-ask-open"}
        => Asked(q) \subseteq Cov(Cst(e)))
\* "count | ... `constraints.max_results` ... admits it when it is at least that | narrows"
Admits(e, q0) ==
  LET q == Read(q0) IN Readable(e) /\ ScopeOK(e, q) /\ TypesOK(e, q) /\ q.n <= Limit(e)
\* companion section 1.3: "first e in ctx.passing where admits_scope(e, scope) and (expression.type_filter is null or
\* admits_types(e, asked_types))" -- types refuse when named and narrow when not; count narrows.
NarrowOK(e, q0) ==
  LET q == Read(q0) IN Readable(e) /\ ScopeOK(e, q) /\ (q.tf # "none" => TypesOK(e, q))
\* What the authorizing entry answers: the types returned, the types whose PATHLESS results are
\* returned, and the count. Step 6a "reads `constraints.type_scope` of `entry` ... and drops a result
\* with no path whose type `entry`'s `allowances.content_store_types` does not cover"; step 8 the count.
PathlessCov(e) == IF Handler = "query-1.12" THEN Types ELSE Cov(Cst(e))
EntryAnswer(e, q0) ==
  LET q == Read(q0) IN
  IF ~NarrowOK(e, q) THEN Refused
  ELSE [types |-> Asked(q) \cap TsCov(e),
        pl    |-> IF q.scope = "content_store" THEN Asked(q) \cap TsCov(e) \cap PathlessCov(e) ELSE {},
        n     |-> Min(q.n, Limit(e))]
AsAsked(q0) ==
  LET q == Read(q0) IN
  [types |-> Asked(q), pl |-> IF q.scope = "content_store" THEN Asked(q) ELSE {}, n |-> q.n]

\* ---- -P DRAFT 4 §1, the entry that authorizes (as tla/GrantUnion.tla Rule "P3") ----------------
Idx(g) == DOMAIN g
Answer(g, q) ==
  LET adm == {i \in Idx(g) : Admits(g[i], q)}
      nar == {i \in Idx(g) : NarrowOK(g[i], q)}
  IN IF adm # {} THEN EntryAnswer(g[MinOf(adm)], q)
     ELSE IF nar # {} THEN EntryAnswer(g[MinOf(nar)], q)
     ELSE Refused
Admitted(g, q) == Answer(g, q) = AsAsked(q)
SomeEntryAdmits(g, q) == \E i \in Idx(g) : Admits(g[i], q)

\* ---- §5.6 grant_subset, per entry ------------------------------------------------------------
\* Allowances: "Key containment + byte equality". Constraints: "key retention + byte equality" -- a
\* child may ADD `type_scope` or `max_results` (any value, an unreadable one included).
CoversBytes(p, c) ==
  /\ (c.cs => p.cs)
  /\ (c.cst = "none" \/ c.cst = p.cst)
  /\ (p.ts # "none" => c.ts = p.ts)
  /\ (p.mr # 0 => c.mr = p.mr)
\* QUERY section 5.5.4's relaxation, where the handler verifies the value: `type_scope` include a subset
\* (an unreadable one cannot be verified, so it stays byte-equal); `max_results` at most the parent's.
CoversRelaxed(p, c) ==
  /\ (c.cs => p.cs)
  /\ (c.cst = "none" \/ c.cst = p.cst)
  /\ (p.ts # "none" => \/ c.ts = p.ts
                      \/ (p.ts # "bad" /\ c.ts \in {"U", "US"} /\ Cov(c.ts) \subseteq Cov(p.ts)))
  /\ (p.mr # 0 => c.mr # 0 /\ c.mr <= p.mr)
Covers(p, c) == IF Relax THEN CoversRelaxed(p, c) ELSE CoversBytes(p, c)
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
AtRoot == Len(chain) = 1

Insert(g, i, e) == SubSeq(g, 1, i - 1) \o <<e>> \o SubSeq(g, i, Len(g))
Perms(n) == {f \in [1..n -> 1..n] : \A x, y \in 1..n : x # y => f[x] # f[y]}
Permute(g, f) == [i \in 1..Len(g) |-> g[f[i]]]

\* ---- the properties (tla/GrantUnion.tla's, over QUERY's terms) -------------------------------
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
M3_HolderAdmitsDelegate ==
  Len(chain) >= 2 => \A q \in Asks : Admitted(Leaf, q) => Admitted(chain[Len(chain) - 1], q)
M2_RootAdmitsLeaf ==
  \A q \in Asks : Admitted(Leaf, q) => Admitted(Root, q)
CoverIsMonotone ==
  Len(chain) >= 2 =>
    \A i \in Idx(chain[Len(chain) - 1]), j \in Idx(Leaf), q \in Asks :
      Covers(chain[Len(chain) - 1][i], Leaf[j]) /\ Admits(Leaf[j], q) =>
        Admits(chain[Len(chain) - 1][i], q)
\* Companion Am. 2 (Q-P-11): an entry that admits the query with its count read at MAX_QUERY_LIMIT
\* authorizes it there, whatever comes before it.
AskAboveCeilingNotHidden ==
  AtRoot => \A q \in Asks, i \in Idx(Root) :
              LET c == [q EXCEPT !.n = Min(q.n, MaxQ)]
              IN Admits(Root[i], c) => Answer(Root, q) = AsAsked(c)
HandlerBoundedAtAsk ==
  AtRoot => \A e \in Entries, q \in Asks : Admits(e, q) => EntryAnswer(e, q) = AsAsked(q)
HandlerNarrowStrict ==
  AtRoot => \A e \in Entries, q \in Asks : ~Admits(e, q) => EntryAnswer(e, q) # AsAsked(q)

\* ---- witnesses: asserted to be VIOLATED, so the greens are not of an inert model ---------------
\* -P P-11: an entry whose `content_store_types` is unreadable still admits a tree query, and refuses
\* the content-store one.
WitnessUnreadableAllowanceStands ==
  ~(AtRoot /\ \E q \in Asks :
      Root[1].cst = "bad" /\ Root[1].cs /\ q.scope = "tree" /\ Admitted(Root, q)
      /\ ~Admitted(Root, [q EXCEPT !.scope = "content_store"]))
\* A content-store query answered as asked with a pathless result in it.
WitnessPathlessReturned ==
  ~(AtRoot /\ \E q \in Asks : q.scope = "content_store" /\ Admitted(Root, q) /\ AsAsked(q).pl # {})
\* Q-P-7's delegation: a holder with no `type_scope` delegates its content-store entry with one added.
WitnessDelegateAddsTypeScope ==
  ~(Len(chain) = 2 /\ \E i \in Idx(Root), j \in Idx(Leaf) :
      Root[i].cs /\ Leaf[j].cs /\ Root[i].ts = "none" /\ Leaf[j].ts = "US" /\ Covers(Root[i], Leaf[j]))
====
