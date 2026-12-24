---- MODULE HashGrant ----
\* TRACK PIN: v0.8.4.18 (spec-data/MODELING-PIN)
\*
\* P-13, "Knowing an entity's hash grants nothing" (0.8.3.35), at one peer, against a principal
\* that may name any hash (A3). Transcribed from spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md §6.8
\* "A hash the request names is authority to nothing [MUST]", not from any summary of it:
\*
\*   "When a handler ... binds an entity at a path, serves its bytes, follows a reference from it,
\*    or answers whether it is held, and it reaches that entity by a hash the request names ...
\*    the entity is admitted only when one of these holds for the request's principal:
\*    1. Supplied. Its bytes arrived in this operation ...
\*    2. Readable. ... bound at a path the operation names, and a get of that path by the
\*       principal would pass check_caller_path ... or it is reachable from such a binding by the
\*       structure the operation reads. Structure admits only the hops whose admission was
\*       guaranteed when they were written: a trie under a binding ... Any other hash inside an
\*       entity admits nothing by itself: put follows no reference, so a hash an entity carries is
\*       its author's claim, not an admission."
\*   "that the content store holds it admits it for no one"
\*   "An inadmissible hash is answered as a hash not held [MUST]"
\*   "A hash a principal placed is never made a peer's own act by being followed later under a
\*    handler's grant: a handler that follows a reference out of an entity a caller wrote follows
\*    it for that caller."
\*
\* THE WORLD. A secret entity S is bound at /q/s, which only principal q reads. The attacker p
\* knows S's hash (names are public) and writes at /p/*: a plain entity E whose reference it
\* chooses, and a trie node T whose child it chooses. A handler whose grant covers /q/* may act
\* for p. `learned` is every entity whose bytes, or whose being held, an answer gave p.
\*
\* D11 -- NOT IN THE MODEL. Frames (§5.5a) and the handler-owned read's frame; versioned
\* prefixes and histories (the second kind of structural hop); fetches, dials and the "does no
\* work" clause (a timing channel, which a state machine cannot express); one attacker principal
\* and one victim path. Hashes are entity names: no collisions.

EXTENDS FiniteSets

CONSTANTS
  StoreAdmits,     \* control: the content store holding an entity admits it
  FollowAnyRef,    \* control: a reference inside a plain entity admits its target
  TrieUnchecked,   \* control: a trie write does not check that its child is admissible
  HandlerGrant     \* control: a handler follows a caller's reference under its OWN grant

Ent   == {"S", "E", "T"}
Hash  == Ent \cup {"none"}
PPath == {"/p/e", "/p/t"}             \* the attacker reads and writes these
AllPaths == PPath \cup {"/q/s"}

VARIABLES bound, ref, child, store, learned

vars == <<bound, ref, child, store, learned>>

ReadableBy(principalPaths, e) == \E path \in principalPaths : bound[path] = e

\* Admission for p of hash h, through the path np the operation names (§6.8 1-2), and `sup` the
\* set p supplied in this operation. `paths` is the read set judged: p's own, or -- under the
\* HandlerGrant control -- the handler's.
Admitted(h, np, sup, paths) ==
  \/ h \in sup
  \/ (np \in paths /\ bound[np] = h)
  \/ (np \in paths /\ bound[np] = "T" /\ child = h)          \* the one structural hop: a trie
  \/ (StoreAdmits /\ h \in store)
  \/ (FollowAnyRef /\ np \in paths /\ bound[np] = "E" /\ ref = h)

Init ==
  /\ bound = [path \in AllPaths |-> IF path = "/q/s" THEN "S" ELSE "none"]
  /\ ref = "none" /\ child = "none"
  /\ store = {"S"}
  /\ learned = {}

\* p writes E at /p/e, carrying any hash it likes. put follows no reference: nothing is admitted.
PutEntity(h) ==
  /\ ref' = h /\ bound' = [bound EXCEPT !["/p/e"] = "E"] /\ store' = store \cup {"E"}
  /\ UNCHANGED <<child, learned>>

\* p writes a trie node T at /p/t whose child is h. The write admits h for p or is refused --
\* which is what makes the later hop "guaranteed when written".
PutTrie(h) ==
  /\ h \in Ent
  /\ (TrieUnchecked \/ Admitted(h, "/p/e", {}, PPath) \/ h = "E")
  /\ child' = h /\ bound' = [bound EXCEPT !["/p/t"] = "T"] /\ store' = store \cup {"T"}
  /\ UNCHANGED <<ref, learned>>

\* get-by-hash, follow and is-held, for p, naming hash h through path np. An admitted entity is
\* served or answered held; an inadmissible one is answered "not held", which teaches nothing.
Ask(h, np) ==
  /\ h \in Ent /\ np \in AllPaths
  /\ learned' = IF Admitted(h, np, {}, PPath) /\ h \in store THEN learned \cup {h} ELSE learned
  /\ UNCHANGED <<bound, ref, child, store>>

\* A handler whose grant covers /q/* follows, for p, the reference out of the entity p wrote.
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
  \/ \E h \in Ent, np \in AllPaths : Ask(h, np)
  \/ HandlerFollow

Spec == Init /\ [][Next]_vars

TypeOK ==
  /\ bound \in [AllPaths -> Hash] /\ ref \in Hash /\ child \in Hash
  /\ store \subseteq Ent /\ learned \subseteq Ent

\* P-13: p learns nothing it neither supplied nor may read. Here: S, the secret.
NothingLearnedByHash == "S" \notin learned

\* Non-vacuity: p does learn through the one structural hop (a trie child it may read).
WitnessTrieHop == ~(child = "E" /\ "E" \in learned)
====
