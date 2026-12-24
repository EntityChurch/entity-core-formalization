---- MODULE HashGrantApalache ----
\* Apalache (SMT) second engine on tla/HashGrant.tla -- §6.8 "A hash the request names is
\* authority to nothing [MUST]", P-13 (0.8.3.35).
\*
\* TRACK PIN: v0.8.4.13 (spec-data/MODELING-PIN)
\*
\* Transcription and D11: tla/HashGrant.tla's, unchanged; read that header for the quoted text.
\* The world is the same finite one, so this port adds an engine, not generality: what it adds
\* is the safety argument written down as an inductive strengthening, checked base, step and
\* closure, so the property holds over runs of any length by proof rather than by enumeration.
\*
\* THE STRENGTHENING:
\*   ChildNotSecret   a trie node's child is never S: the write checks its child is admissible for
\*                    the writer, and S is admissible for p by no route (TrieUnchecked breaks it).
\*   SecretOnlyAtQ    S is bound at /q/s and at no path p reads.
\*   Then no Ask and no HandlerFollow can admit S for p, so it is never learned.
EXTENDS FiniteSets

CONSTANTS
  \* @type: Bool;
  StoreAdmits,
  \* @type: Bool;
  FollowAnyRef,
  \* @type: Bool;
  TrieUnchecked,
  \* @type: Bool;
  HandlerGrant

Ent   == {"S", "E", "T"}
Hash  == Ent \cup {"none"}
PPath == {"/p/e", "/p/t"}
AllPaths == PPath \cup {"/q/s"}

VARIABLES
  \* @type: Str -> Str;
  bound,
  \* @type: Str;
  ref,
  \* @type: Str;
  child,
  \* @type: Set(Str);
  store,
  \* @type: Set(Str);
  learned

vars == <<bound, ref, child, store, learned>>

Admitted(h, np, sup, paths) ==
  \/ h \in sup
  \/ (np \in paths /\ bound[np] = h)
  \/ (np \in paths /\ bound[np] = "T" /\ child = h)
  \/ (StoreAdmits /\ h \in store)
  \/ (FollowAnyRef /\ np \in paths /\ bound[np] = "E" /\ ref = h)

Init ==
  /\ bound = [path \in AllPaths |-> IF path = "/q/s" THEN "S" ELSE "none"]
  /\ ref = "none" /\ child = "none"
  /\ store = {"S"}
  /\ learned = {}

PutEntity(h) ==
  /\ ref' = h /\ bound' = [bound EXCEPT !["/p/e"] = "E"] /\ store' = store \cup {"E"}
  /\ UNCHANGED <<child, learned>>

PutTrie(h) ==
  /\ h \in Ent
  /\ (TrieUnchecked \/ Admitted(h, "/p/e", {}, PPath) \/ h = "E")
  /\ child' = h /\ bound' = [bound EXCEPT !["/p/t"] = "T"] /\ store' = store \cup {"T"}
  /\ UNCHANGED <<ref, learned>>

Ask(h, np) ==
  /\ h \in Ent /\ np \in AllPaths
  /\ learned' = IF Admitted(h, np, {}, PPath) /\ h \in store THEN learned \cup {h} ELSE learned
  /\ UNCHANGED <<bound, ref, child, store>>

HandlerFollow ==
  /\ bound["/p/e"] = "E" /\ ref \in Ent
  /\ LET paths == IF HandlerGrant THEN AllPaths ELSE PPath
     IN learned' = IF Admitted(ref, IF HandlerGrant THEN "/q/s" ELSE "/p/e", {}, paths)
                        /\ ref \in store
                     THEN learned \cup {ref} ELSE learned
  /\ UNCHANGED <<bound, ref, child, store>>

Next ==
  \/ \E h \in Hash : PutEntity(h)
  \/ \E h \in Hash : PutTrie(h)
  \/ \E h \in Ent : \E np \in AllPaths : Ask(h, np)
  \/ HandlerFollow

\* ----- the property -----
NothingLearnedByHash == "S" \notin learned

\* ----- the strengthening -----
\* Membership form, so IndInit can stand as an initial predicate (Apalache assigns from `\in`).
TypeOK ==
  /\ bound \in [AllPaths -> Hash]
  /\ ref \in Hash /\ child \in Hash
  /\ store \in SUBSET Ent /\ learned \in SUBSET Ent
ChildNotSecret == child # "S"
SecretOnlyAtQ == bound["/q/s"] = "S" /\ \A path \in PPath : bound[path] # "S"
IndInit == TypeOK /\ ChildNotSecret /\ SecretOnlyAtQ /\ NothingLearnedByHash

\* ----- constant inits -----
ConstInitOK ==
  /\ StoreAdmits = FALSE /\ FollowAnyRef = FALSE /\ TrieUnchecked = FALSE /\ HandlerGrant = FALSE
\* NEG CONTROLS, one per clause of §6.8; each MUST be violated from Init.
ConstInitBugStore ==
  /\ StoreAdmits = TRUE /\ FollowAnyRef = FALSE /\ TrieUnchecked = FALSE /\ HandlerGrant = FALSE
ConstInitBugFollowRef ==
  /\ StoreAdmits = FALSE /\ FollowAnyRef = TRUE /\ TrieUnchecked = FALSE /\ HandlerGrant = FALSE
ConstInitBugTrie ==
  /\ StoreAdmits = FALSE /\ FollowAnyRef = FALSE /\ TrieUnchecked = TRUE /\ HandlerGrant = FALSE
ConstInitBugHandler ==
  /\ StoreAdmits = FALSE /\ FollowAnyRef = FALSE /\ TrieUnchecked = FALSE /\ HandlerGrant = TRUE
====
