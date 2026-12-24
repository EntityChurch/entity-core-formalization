---- MODULE MintDepth ----
\* TRACK PIN: v0.8.4.18 (spec-data/MODELING-PIN)
\*
\* Core -N's depth arithmetic: a mint at a caller's request judged as a delegation from the presented
\* capability. Modeled from the draft before it folded (arch ROUTING-2026-12-09-f, FM-09f-1; -N section 9
\* item 1, its fold condition) and re-read against the folded text at the pin, 0.8.4.18 (-N with Am. 4 and
\* Am. 5): the folded mint_caveats is MintCaveats below, term for term. No property, row or control moved.
\*
\* THE PIN, verbatim:
\*   §5.5   "if not check_delegation_caveats(parent, current, i): return DENY", with parent = chain[i + 1]
\*           and current = chain[i], i counted from the leaf (i = 0).
\*   §5.7   check_delegation_caveats(parent, child, depth): "if caveats.no_delegation == true:" -> false;
\*           "if depth >= caveats.max_delegation_depth: return false"; an unknown key, a non-map block or
\*           a caveat not of its declared type -> false. "The carrier itself is not denied for its own
\*           caveats."
\*   §5.7   mint_caveats: "if not check_delegation_caveats(chain[j], child, j):" -> denied, carrying
\*           "max_delegation_depth: 0"; then, admitted, "depth = MIN_DEFINED(depth, c.max_delegation_depth - (j + 1))".
\*   §6.2 Mints at a caller's request, rule 4:
\*          "It is judged as a delegation from the presented capability `[MUST]`: `check_delegation_caveats`
\*           runs for every link of the presented chain with what is minted in the child's place, at the
\*           depth it would have as a child of the presented leaf"; "Where it denies, the mint is refused,
\*           403 `capability_denied`, before rule 1."; "A token it mints carries `max_delegation_depth`: the
\*           least, over the chain, of each link's `max_delegation_depth` less the hops from that link to
\*           what is minted."; "A mint whose `grants` is empty passes nothing on, and this rule does not
\*           refuse it."
\*          "A policy entry is not held by anyone: it is policy for minting to its subject. So a token minted
\*           under it stands where the entry stands"; "So a mint the handler makes on its own behalf stands
\*           one hop below the grant: the chain this rule reads is the grant followed by the chain its
\*           `minted_under` names."
\*          "A mint at a caller's request stands as a child of the caller's presented leaf, whichever
\*           handler makes it"
\*   §4.4   "Where `mint_caveats` denies for that chain (reachable only for an entry whose `grants` is empty,
\*           which rule 4 does not refuse at `configure`), the handshake does not refuse: the token carries
\*           `max_delegation_depth: 0`"
\* -N's fold condition (proposal section 9 item 1, not spec text): "a descendant `k` hops below the minted root
\*   is admitted under its carried depth iff it would be admitted `d_j + k` hops below every link `j` of the
\*   presented chain." "The off-by-one candidates are `D_j − j` (carries one hop too many) and `D_j − (j + 2)`
\*   (one too few)." The section numbers below (6, 9, 10.x) are the proposal's; each is folded into the
\*   §6.2 and §4.4 text quoted above.
\*
\* THE CHECK. Two chains move together. `real` is what a peer holds and walks at the pin: a mint replaces
\* the chain by one minted root carrying what rule 4 gives it. `virt` is the reference rule 4 is judged
\* against: every authority created at a caller's request is an ordinary §5.5 child of the authority
\* presented to create it, with rule 4's holders as the hops (an entry is none, a handler's grant is one).
\* Every step is judged on both, and
\*   Sound    -- whatever the peer admits, the §5.5 reference admits (nothing passed on further);
\*   Complete -- whatever the reference admits, the peer admits (rule 4 refuses nothing a child could do).
\* Steps compose: a mint presenting a minted root, a delegation below it, a handler's mint after a
\* register, so section 9's claim is checked for k hops below any number of mints, not one.
\*
\* `RowsAgree` evaluates section 6's and section 10.6's expected depths (CAVEAT-MINT-1, -3, -5, -6, -7) with the same
\* operators the steps use.
\*
\* CONTROLS, each a reading the draft names or rules out:
\*   CarryOff = 0      "D_j − j", one hop too many (section 9 item 1) -- Sound fails.
\*   CarryOff = 2      "D_j − (j + 2)", one too few -- Complete fails.
\*   Rule = "landed"   SUPERSEDED TEXT, 0.8.4.17's §6.2 Mints at a caller's request, rules 1-3 only: no
\*                     caveat is read at a mint and the minted root carries none. FM-09a-3 itself, the
\*                     defect -N closed -- Sound fails.
\*   EntryIsHop        a handshake token one hop below its entry (section 10.2 rules it out) -- Complete fails
\*                     (CAVEAT-MINT-6 expects depth 1 under 2).
\*   GrantNotHop       a handler's own mint standing where its grant stands (section 10.2) -- Sound fails.
\*   ExtUnderHandler   an extension's mint at a caller's request standing under the handler's uncaveated
\*                     grant (go's reading, section 10.5 rules it out) -- Sound fails.
\*   NoEmptyExempt     N-d without N-e: an empty mint refused under a denying chain -- EmptyNeverRefused.
\*   HsDenyNothing     a handshake under a denying chain carrying nothing (DRAFT 1's open case, section 10.4) --
\*                     HsDenyNotDelegable.
\*
\* D11 -- NOT IN THE MODEL. max_delegation_ttl and every lifetime: rule 4's clamp, rule 2's refusal
\* (Am. 3, CAVEAT-MINT-4, -8, -10), validity, skew. The caveat block is typed: a link carries none,
\* `no_delegation: true`, one key this verifier does not understand, or `max_delegation_depth` in 0..MaxD,
\* one at a time (a combination only adds a denial). Scope: rules 1-3 pass, so every refusal here is a
\* caveat's; an empty mint ends the trace (it passes nothing on, rule 1). So the token an empty mint
\* creates under a denying chain is never inspected: the pin gives it `max_delegation_depth: 0` (rule 4,
\* Am. 5) and this model does not check that it does. It authorizes nothing. The denial record's `d`
\* below is likewise never read: every consumer refuses, or carries Dep(0) in its place (EntryToken).
\* Signatures, linkage, root trust, revocation, issuance records. The cascade rule (section 11, ROLE
\* `define`) and which code answers. A handler makes one mint from its grant. Chains of MaxLen links, MaxK
\* steps, depths 0..MaxD; lean/lemmas/MintDepth.lean states the arithmetic for every length and depth.
EXTENDS Integers, Sequences

CONSTANTS MaxLen, MaxD, MaxK,
          Rule,            \* "N" (the pin: rule 4, -N as folded) or "landed" (0.8.4.17: rules 1-3 only)
          CarryOff,        \* 1: -N's "D_j - (j + 1)". 0 and 2: section 9 item 1's off-by-one candidates
          EntryIsHop, GrantNotHop, ExtUnderHandler, NoEmptyExempt, HsDenyNothing

None    == [k |-> "none", d |-> 0]
NoDel   == [k |-> "nodel", d |-> 0]
Unknown == [k |-> "unknown", d |-> 0]
Dep(x)  == [k |-> "depth", d |-> x]
Cav     == {None, NoDel, Unknown} \cup {Dep(x) : x \in 0..MaxD}

Min(S) == CHOOSE x \in S : \A y \in S : x <= y

\* §5.7 check_delegation_caveats, the depth half: the PARENT's caveats against a child at `depth`.
CheckDC(parent, depth) ==
  CASE parent.k = "none"    -> TRUE
    [] parent.k = "unknown" -> FALSE
    [] parent.k = "nodel"   -> FALSE
    [] parent.k = "depth"   -> ~(depth >= parent.d)

\* §5.5: chain[i+1] checked against chain[i] at depth i. Sequences are 1-based: chain[j] is ch[j+1].
ChainOK(ch) == \A i \in 0..Len(ch) - 2 : CheckDC(ch[i + 2], i)

\* §5.7 mint_caveats, with CarryOff in the depth term. Under "landed" (0.8.4.17), no caveat is read.
MintCaveats(ch) ==
  LET n   == Len(ch)
      Js  == {j \in 0..n - 1 : ch[j + 1].k = "depth"}
      dep == IF Js = {} THEN 0 ELSE Min({ch[j + 1].d - (j + CarryOff) : j \in Js})
  IN IF Rule = "landed"
     THEN [deny |-> FALSE, has |-> FALSE, d |-> 0]
     ELSE [deny |-> \E j \in 0..n - 1 : ~CheckDC(ch[j + 1], j),
           has  |-> Js # {},
           d    |-> IF dep < 0 THEN 0 ELSE dep]   \* a uint cannot go below 0

Carry(m) == IF m.has THEN Dep(m.d) ELSE None

\* mint_caveats' depth term, which the pin computes only once the chain is admitted: "Admitted: at every link,
\* j + 1 <= max_delegation_depth where it is ... present, so no term below is negative." (-N's DRAFT computed it
\* first, "read before the test"; Am. 4 moved the test ahead of it.) TermNegDenies checks the pin's comment
\* per link, so the clamp above is never what decides an admitted mint.
Term(ch, j) == ch[j + 1].d - (j + CarryOff)
TermNegDenies(ch) == \A j \in 0..Len(ch) - 1 : ch[j + 1].k = "depth" => (Term(ch, j) < 0 <=> ~CheckDC(ch[j + 1], j))

\* The handshake (core section 4.4) as -N adds to it: a token minted under an entry whose minted_under chain is `ch`. It is
\* not a mint at a caller's request and cannot refuse (section 10.4).
EntryToken(ch) ==
  LET m == MintCaveats(IF EntryIsHop THEN <<None>> \o ch ELSE ch)
  IN IF m.deny THEN (IF HsDenyNothing THEN None ELSE Dep(0)) ELSE Carry(m)

\* §6.2 register's pseudocode: "if carried.denied and grant_scope is not empty:" (an empty grant passes nothing on).
Rule4Refuses(ch, empty) == MintCaveats(ch).deny /\ (NoEmptyExempt \/ ~empty)

\* The chain a handler's own mint reads: its grant (which carries no caveats) followed by minted_under's.
GrantChain(ch) == IF GrantNotHop THEN ch ELSE <<None>> \o ch

\* The chain an extension's mint at a caller's request reads (section 10.5), or, under the control, the
\* handler's own grant, a root with no caveats.
ExtChain(ch) == IF ExtUnderHandler THEN <<None>> ELSE ch

ValidChains == {ch \in UNION {[1..n -> Cav] : n \in 1..MaxLen} : ChainOK(ch)}

Tags == {"del", "mint", "ext", "entry", "grantmint", "mintEmpty", "hsDeny"}
MintTags == {"mint", "ext", "entry", "grantmint"}

VARIABLES real, virt, realOK, virtOK, hist, ended
vars == <<real, virt, realOK, virtOK, hist, ended>>

Init == /\ real \in ValidChains
        /\ virt = real
        /\ realOK = TRUE /\ virtOK = TRUE
        /\ hist = <<>>
        /\ ended = FALSE

\* A delegation: the holder of `real`'s leaf delegates a §5.5 child carrying caveats c.
Del(c) == /\ real' = <<c>> \o real
          /\ virt' = <<c>> \o virt
          /\ realOK' = ChainOK(<<c>> \o real)
          /\ virtOK' = ChainOK(<<c>> \o virt)
          /\ hist' = Append(hist, "del") /\ ended' = FALSE

\* A mint at the caller's request (`request`, or an extension's handler): a root replaces the chain.
MintFrom(t, readCh) ==
  LET m == MintCaveats(readCh) IN
  /\ real' = <<Carry(m)>>
  /\ realOK' = ~Rule4Refuses(readCh, FALSE)
  /\ virt' = <<None>> \o virt
  /\ virtOK' = ChainOK(<<None>> \o virt)
  /\ hist' = Append(hist, t) /\ ended' = FALSE

\* `configure` writes an entry under `real` (rule 4, the entry as the child); a handshake mints from it.
\* The token stands where the entry stands (section 10.2).
Entry == /\ real' = <<EntryToken(real)>>
         /\ realOK' = ~Rule4Refuses(real, FALSE)
         /\ virt' = <<None>> \o virt
         /\ virtOK' = ChainOK(<<None>> \o virt)
         /\ hist' = Append(hist, "entry") /\ ended' = FALSE

\* `register` stores a grant under `real` (rule 4); the handler then mints on its own behalf, one hop
\* below the grant (section 10.2). In the reference the grant is a child and the handler's mint its child.
GrantMint == LET g == GrantChain(real) IN
             /\ real' = <<Carry(MintCaveats(g))>>
             /\ realOK' = (~Rule4Refuses(real, FALSE) /\ ~Rule4Refuses(g, FALSE))
             /\ virt' = <<None, None>> \o virt
             /\ virtOK' = ChainOK(<<None, None>> \o virt)
             /\ hist' = Append(hist, "grantmint") /\ ended' = FALSE

\* A mint whose grants are empty: never refused for a caveat (N-e). It passes nothing on; the trace ends.
MintEmpty == /\ realOK' = ~Rule4Refuses(real, TRUE)
             /\ UNCHANGED <<real, virt, virtOK>>
             /\ hist' = Append(hist, "mintEmpty") /\ ended' = TRUE

\* section 10.4: an entry with empty grants written under a chain that denies, then a handshake. The floor rides
\* in the token, so there is no reference child to compare; the token must not be delegable. Trace ends.
HsDeny == /\ Rule = "N" /\ MintCaveats(real).deny
          /\ real' = <<EntryToken(real)>>
          /\ realOK' = ~Rule4Refuses(real, TRUE)
          /\ UNCHANGED <<virt, virtOK>>
          /\ hist' = Append(hist, "hsDeny") /\ ended' = TRUE

Next == /\ realOK /\ virtOK /\ ~ended /\ Len(hist) < MaxK
        /\ \/ \E c \in Cav : Del(c)
           \/ MintFrom("mint", real)
           \/ MintFrom("ext", ExtChain(real))
           \/ Entry
           \/ GrantMint
           \/ MintEmpty
           \/ HsDeny

Spec == Init /\ [][Next]_vars

TypeOK == /\ \A i \in DOMAIN real : real[i] \in Cav
          /\ \A i \in DOMAIN virt : virt[i] \in Cav
          /\ realOK \in BOOLEAN /\ virtOK \in BOOLEAN /\ ended \in BOOLEAN
          /\ \A i \in DOMAIN hist : hist[i] \in Tags

\* ---------------- properties ----------------
Sound    == ~ended => (realOK => virtOK)
Complete == ~ended => (virtOK => realOK)
\* N-e: "A mint whose `grants` is empty passes nothing on, and this rule does not refuse it."
EmptyNeverRefused == (ended /\ hist[Len(hist)] = "mintEmpty") => realOK
\* section 10.4: a token from an entry whose chain denies carries no hop: its first child is refused.
HsDenyNotDelegable == (ended /\ hist[Len(hist)] = "hsDeny") => ~CheckDC(real[1], 0)
\* Every chain a step presents: a negative term is exactly a link that denies.
NoNegativeAdmitted == TermNegDenies(real) /\ TermNegDenies(virt)

\* section 6's and section 10.6's rows: the depth each one expects, from the operators the steps use. Each is made
\* state-level (`ended \in BOOLEAN /\ ...`) so a false row is graded as a violated invariant, the same
\* verdict line every other row here gives; a constant-level one is reported differently by TLC.
\* CAVEAT-MINT-1: no_delegation on the leaf refuses; the control mints.
Row1 == ended \in BOOLEAN /\ MintCaveats(<<NoDel, None>>).deny /\ ~MintCaveats(<<None, None>>).deny
\* CAVEAT-MINT-3: depth 2 on the leaf -> 1, a child of it admitted and a grandchild not; the control,
\* depth 1 -> 0, its first child refused.
Row3 == /\ ended \in BOOLEAN
        /\ Carry(MintCaveats(<<Dep(2), None>>)) = Dep(1)
        /\ ChainOK(<<None, Dep(1)>>) /\ ~ChainOK(<<None, None, Dep(1)>>)
        /\ Carry(MintCaveats(<<Dep(1), None>>)) = Dep(0) /\ ~ChainOK(<<None, Dep(0)>>)
\* CAVEAT-MINT-5: depth 2 one link above the leaf -> 0; with depth 1 there the chain is admitted and the
\* mint is not.
Row5 == /\ ended \in BOOLEAN
        /\ Carry(MintCaveats(<<None, Dep(2), None>>)) = Dep(0)
        /\ ChainOK(<<None, Dep(1), None>>) /\ MintCaveats(<<None, Dep(1), None>>).deny
\* CAVEAT-MINT-6: an entry under a leaf with depth 2 -> X's token carries 1.
Row6 == ended \in BOOLEAN /\ EntryToken(<<Dep(2), None>>) = Dep(1)
\* CAVEAT-MINT-7: an empty entry under no_delegation -> X's token carries 0.
Row7 == ended \in BOOLEAN /\ EntryToken(<<NoDel, None>>) = Dep(0)
RowsAgree == Row1 /\ Row3 /\ Row5 /\ Row6 /\ Row7
\* NOT A ROW OF -N. CAVEAT-MINT-5 expects 0, the floor: under "D_j - (j + 2)" its term is 2 - 3 = -1, and a
\* kernel whose unsigned subtraction saturates reads that as 0 too, so Row5 stays green (it does, with this
\* module's clamp). The same chain with depth 3 one link above the leaf expects 1, off the floor, and tells
\* all three formulas apart. Proposed to arch as a variant of -5.
Row5b == ended \in BOOLEAN /\ Carry(MintCaveats(<<None, Dep(3), None>>)) = Dep(1)

\* ---------------- non-vacuity (each MUST be violated) ----------------
\* A descendant two hops below a minted root carrying depth >= 2 is admitted.
WitnessDeepBelowMint == ~(realOK /\ Len(hist) = 3 /\ hist[1] = "mint" /\ hist[2] = "del" /\ hist[3] = "del"
                          /\ real[3].k = "depth" /\ real[3].d >= 2)
\* A mint presenting a minted root is admitted, and the second root still carries a depth.
WitnessMintOfMint == ~(realOK /\ Len(hist) >= 2 /\ hist[1] \in MintTags /\ hist[2] \in MintTags
                       /\ real[1].k = "depth")
\* A handler's own mint carries a depth.
WitnessHandlerMint == ~(realOK /\ hist = <<"grantmint">> /\ real[1].k = "depth")
\* A mint refused by depth alone, the presented chain admitted (CAVEAT-MINT-5's control).
WitnessRefusedAtDepth == ~(~realOK /\ hist = <<"mint">>
                           /\ \A i \in 2..Len(virt) : virt[i].k \in {"none", "depth"})
====
