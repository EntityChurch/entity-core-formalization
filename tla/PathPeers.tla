---- MODULE PathPeers ----
\* TRACK PIN: v0.8.4.18 (spec-data/MODELING-PIN)
\*
\* Does `check_path_permission` authorize, at peer P, a path no single grant scoped to P covers?
\* Written for core PROPOSAL-POST-0.8.4-G DRAFT 1 (protocol `dev` @ ce24d5c) and Amendment 1
\* (@ 89e86cc), which target ENTITY-CORE-PROTOCOL 0.8.4.9; -G folded at 0.8.4.10 with G1 as "G"
\* below and G4 replaced by the per-access rule, and this module is pinned at spec-data/v0.8.4.13
\* (G1 is at §6.3's `check_path_permission`, verbatim as quoted). Every token of at most two grants, in
\* every order, is enumerated at Init; the checks are pure functions of it, so the state space is
\* the token space.
\*
\* `Text` selects the grant loop:
\*   "0.8.4"  spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md §6.3 `check_path_permission` (unchanged at
\*          0.8.4.9; SUPERSEDED at 0.8.4.10, kept as controls): per grant, `grant_readable`, `constraints_declared`, then
\*            "if not matches_scope(handler_pattern, grant.handlers, ...): continue"
\*            "if not matches_scope(operation, grant.operations, ...): continue"
\*            "if not matches_scope(canonical_path, grant.resources, ...): continue"
\*            "return ALLOW"
\*          and no match of `peers`.
\*   "G"    -G G1, THE TEXT at 0.8.4.13, after the `operations` match:
\*            "peers_scope = grant.peers or {include: [local_peer_id]}"
\*            "if not matches_scope(local_peer_id, peers_scope, "system/capability/id-scope",
\*             local_peer_id, local_peer_id): continue"
\*
\* `Select` chooses the grant entry whose `constraints` and `allowances` a handler applies to an
\* access (Amendment 1, sec. 10.2):
\*   "fields"     the site G4 closes: "chose a grant entry of the caller's capability by
\*                `operations` and `handlers` alone" -- the first entry, since every entry here
\*                matches the handler and the operation.
\*   "G4"         G4 as -G Am. 1 wrote it (NOT folded; replaced by "per-access"): "the entry it matched is the first entry of the presented
\*                capability's `grants`, in order, that passes every test of its loop. A handler
\*                that applies a grant's `allowances` or `constraints` to the request applies that
\*                entry's. Any further decision ... -- a path the request did not name ... -- is
\*                made by `check_permission`, `check_grant_covers` or `check_path_permission`,
\*                never by matching grant fields itself." `check_path_permission` answers ALLOW or
\*                DENY, so an access to a path the request did not name takes dispatch's entry.
\*   "per-access" THE TEXT at 0.8.4.13 (PP-1, folded), §5.2: "**A handler applies the terms of the
\*                grant entry that authorized the access `[MUST]`.** Each access has one
\*                authorizing entry: the first entry of the presented capability's `grants`, in
\*                order, that passes every test of the check that authorizes it. For the request
\*                dispatch admitted, that is `check_permission`'s loop. For a path the handler is
\*                about to touch, it is `check_path_permission`'s loop for that path, in that
\*                check's frame (§6.3 *The handler frame*), at the principal's capability
\*                (`check_caller_path`'s first check). A handler that applies a grant's
\*                `allowances` or `constraints` to an access applies that entry's, and to that
\*                access only." Where the request names that path, it is dispatch's entry.
\* §3.6: "`constraints` answers *what domain-specific restrictions apply* (narrowing --
\* absence means unconstrained). `allowances` answers *what domain-specific expansions are
\* granted* (expanding -- absence means most restricted)"; §5.6: constraints "Each key is a named
\* restriction interpreted by the handler."
\*
\* The dispatch check it is compared with, §5.2 `check_permission`, matches all four dimensions
\* on one grant; with `resource` omitted there is no resource to match (-G sec. 1's table: "A passes
\* (no resource dimension to fail)"). §5.4 item 2: the path check "is the sole
\* enforcement for requests that omit `resource`", and §6.3 of the tree handler: "omitting
\* `resource` is never answered more widely, or less visibly, than naming the prefix would be."
\*
\* WHAT IS CLAIMED. SingleGrant (-G sec. 2 items 1-2: "A grant is one conjunction"; G-4): the path
\* check allows a path only if one grant covers it AND scopes it to P. OmitNoWider (§6.3's
\* sentence; G-2, G-3): a `get` or `put` with `resource` omitted is served only where the same
\* access naming the path is. ListNoWider (G-1): a listing shows an entry only where a `get`
\* naming it is served. Under Amendment 1: AppliedScopedP (G4's purpose, G-5): an access applies
\* the terms of an entry scoped to P. AppliedCovers (-G sec. 2 item 2, "A grant is one conjunction",
\* carried to the terms): the entry whose terms an access applies covers the path it touches.
\* OmitTermsNoWider (§6.3's sentence, to the terms): omitting `resource` is never answered under
\* wider terms than naming the path.
\*
\* D11 -- NOT IN THE MODEL. `handlers` and `operations` (every grant here matches the handler and
\* the operation: the defect needs neither, and both are matched per grant at both checks);
\* `constraints_declared`, `grant_readable` (§3.6's unreadable `peers` voids the grant at every
\* check already: -G sec. 5); the serve bound and `check_caller_path`'s second call (row 1 intersects
\* two calls of this function, so a defect in one call is a defect in row 1;
\* tla/AuthoritySelect.tla abstracts coverage per AUTHORITY and cannot see grants split within
\* one); the matcher itself (`matches_scope`, path scope, excludes: Lean's -- resources here are
\* explicit sets of paths); frames (§5.5a: one local frame) -- and with them the handler frame
\* (§6.3: a `system/query` read is path-checked as `system/tree`, so its dispatch entry and its
\* path entry are in two frames and are never one entry; here every grant is in one frame);
\* what a constraint or allowance does (one opaque key each: a constraint present is narrower
\* than none, an allowance present wider than none); §6.8's outbound relaxation of
\* Dimension 4 (-G sec. 2 item 4: never a path check). One peer P; `peers` is absent, P, Q, or `*`.

EXTENDS Naturals, FiniteSets

CONSTANTS Text,   \* "0.8.4" | "G"
          Select  \* "fields" | "G4" | "per-access"

Paths == {"app", "app/pub", "app/secret"}   \* "app" is the listing's prefix
Entries == {"app/pub", "app/secret"}
PeerScopes == {"absent", "P", "Q", "star"}
Grants == [res : SUBSET Paths, peers : PeerScopes, con : {"none", "k"}, alw : {"none", "wide"}]

VARIABLE tok   \* a sequence: `grants` is an array inside the signed token
vars == <<tok>>
G(i) == tok[i]
Idx == DOMAIN tok

\* §3.6: absent is {include: [local_peer_id]}, a default, not a skip.
ScopesP(gr) == gr.peers \in {"absent", "P", "star"}

\* §5.2 check_permission at P, all dimensions on one grant. r = "omitted": no resource dimension.
DispatchOK(i, r) == ScopesP(G(i)) /\ (r = "omitted" \/ r \in G(i).res)
CheckPermission(r) == \E i \in Idx : DispatchOK(i, r)

\* §6.3 check_path_permission at P.
PathOK(i, p) == p \in G(i).res /\ (Text = "G" => ScopesP(G(i)))
CheckPath(p) == \E i \in Idx : PathOK(i, p)

\* An access to path p: the dispatch check on what the request names, then the path check on
\* what the handler is about to touch (§5.4: the tree handler calls it after check_permission).
Served(p, named) == CheckPermission(IF named THEN p ELSE "omitted") /\ CheckPath(p)
\* A listing of the prefix, `resource` the prefix: entry e is shown iff the path check allows it.
Listed(e) == CheckPermission("app") /\ CheckPath(e)

\* What the granter wrote: one grant that covers p and scopes it to P.
AuthorizedAtP(p) == \E i \in Idx : p \in G(i).res /\ ScopesP(G(i))

First(S) == CHOOSE i \in S : \A j \in S : i <= j
\* The entry whose terms the access to p applies; r is what the request names.
Applied(p, named) ==
  CASE Select = "fields" -> 1
    [] Select = "G4"     -> First({i \in Idx : DispatchOK(i, IF named THEN p ELSE "omitted")})
    [] OTHER             -> First({i \in Idx : PathOK(i, p)})
\* Terms a no wider than terms b.
NoWider(a, b) == (a.con = "k" \/ b.con = "none") /\ (a.alw = "none" \/ b.alw = "wide")

Init == tok \in UNION {[1..k -> Grants] : k \in 1..2}
Next == UNCHANGED vars
Spec == Init /\ [][Next]_vars

TypeOK == \E k \in 1..2 : tok \in [1..k -> Grants]

SingleGrant == \A p \in Paths : CheckPath(p) => AuthorizedAtP(p)
OmitNoWider == \A p \in Entries : Served(p, FALSE) => Served(p, TRUE)
ListNoWider == \A e \in Entries : Listed(e) => Served(e, TRUE)

AppliedScopedP == \A p \in Entries, nm \in BOOLEAN : Served(p, nm) => ScopesP(G(Applied(p, nm)))
AppliedCovers == \A p \in Entries, nm \in BOOLEAN :
                   Served(p, nm) => p \in G(Applied(p, nm)).res /\ ScopesP(G(Applied(p, nm)))
OmitTermsNoWider == \A p \in Entries :
                      Served(p, FALSE) => NoWider(G(Applied(p, FALSE)), G(Applied(p, TRUE)))

\* Non-vacuity: -G sec. 1's token is in the space and reaches the path check (dispatch passes on A),
\* and a grant scoped to Q alone is in it.
SplitToken == \E i, j \in Idx : LET a == G(i) b == G(j) IN
                a.peers = "absent" /\ "app" \in a.res /\ "app/secret" \notin a.res
                /\ b.peers = "Q" /\ b.res = {"app/secret"}
WitnessNoSplitToken == ~(SplitToken /\ CheckPermission("omitted"))
\* An omitted-resource access whose authorizing entry is not dispatch's first match (the case
\* per-access and G4 part on) is in the space.
WitnessNoSecondEntry ==
  ~(\E p \in Entries : Served(p, FALSE)
       /\ First({i \in Idx : PathOK(i, p)}) # First({i \in Idx : DispatchOK(i, "omitted")}))
====
