/*
 * TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
 *
 * register.pml — INDEPENDENT Promela re-encoding of the §6.1 / §6.2 / §6.6 handler
 * registration + index↔tree coherence design. Cross-check #B for the TLA+ `Register` model
 * (tla/Register.tla).
 *
 * RE-TRANSCRIBED 2026-11-28 to spec-data/v0.8.3.39/ENTITY-CORE-PROTOCOL.md, together with
 * tla/Register.tla and tla/RegisterApalache.tla (one subject, one snapshot). What moved:
 *   §6.2  "**The protocol places no additional constraint on the `system/*` prefix.**" — and
 *         the standard dispatch capability check on `resource` "decides whether the caller may
 *         install a handler at that path". The v0.8.2 system-path guard (GUARD / -DNOSYSGUARD,
 *         assertion tree[hSys] == EMPTY) is RETIRED: it enforced a rule withdrawn at 0.8.2.13.
 *         It is replaced by an authorization flag: a registrar whose capability does not cover
 *         the path is refused, and the assertion is that nothing uncovered is installed.
 *   §6.2  "The `unregister` operation unbinds the manifest, the interface and the grant, and
 *         **removes no signature** (0.8.3.31)." Teardown now stops at a RESIDUE — the
 *         signature, with the types or not (the text is silent on them, so both are reachable).
 *
 * DISCIPLINE (docs/HANDOFF-CROSSCHECK.md, Track B): written FROM the §6.2 design — two
 * registrars installing/removing handlers concurrently via the register/unregister lifecycle,
 * while the §6.6 dispatch index must stay coherent with the tree (the source of truth) at every
 * observable state — NOT translated from the .tla.
 *
 * Fidelity (5th wall, ../docs/ASSURANCE-MAP.md): the five §6.2 writes are a five-bit facet mask
 * per handler (manifest / types / grant / sig / iface) — no longer a fullness count, because
 * the 0.8.3.39 residue is defined by WHICH facets remain, which a count cannot say. Their byte
 * content, the grant attenuation chain (Lean), and grant-signature crypto (Tamarin) are
 * abstracted. What is modeled is presence/atomicity w.r.t. dispatch. The §6.6 dispatch index is
 * a cache (`disp`); the tree-walk it must equal is captured by `tree[h] == FULL`.
 *
 * D11 — same boundary as tla/Register.tla's header, items (a)-(e): authorization is the
 * `covered[]` predicate, fixed for the run and shared by install and remove; every registrar is
 * a CALLER, so FULL (all five) is the dispatchability condition for caller-request
 * registrations only (the peer's own grantless self-installs are not modeled); the commit
 * facet (iface) is this model's discipline, not the text's; a kept signature is never
 * collected here, so the sig assertion is about unregister's own writes; one lifecycle per path.
 *
 * NB (handoff section 6): IndexMatchesTree / atomicity are *relational/structural* — the genuinely
 * awkward-in-Spin case (Alloy would model the index↔tree-walk relation natively). With the cache
 * abstraction the coherence reduces to the per-handler bi-implication `disp[h] <=> tree[h]==FULL`,
 * which Spin checks cleanly as a state assertion after every atomic mutation.
 *
 * PROPERTIES checked:
 *   SAFETY   NoPartialResidue      settled: live -> FULL, init/refused -> 0,
 *                                  gone -> no unbound facet                 (§6.2)
 *   SAFETY   RegisterAllOrNothing  disp[h] => tree[h]==FULL                 (§6.2 all-or-nothing)
 *   SAFETY   IndexMatchesTree      disp[h] <=> tree[h]==FULL                (§6.6 cache coherence)
 *   SAFETY   NoUnauthorizedInstall manifest present => covered[h]           (§6.2 authorization)
 *   SAFETY   UnregisterKeepsSig    gone => sig present                      (§6.2, 0.8.3.31)
 *   LIVENESS RegisterSettles       every registrar reaches gone | refused   (§6.2 progress)
 *
 * VARIANTS (mirror the TLA+ configs; select via -D<NAME>):
 *   (default)      both handlers covered, check on: all properties hold        (TLA+ Register).
 *   -DUNCOVERED    hSys not covered, check on: hSys is refused, all hold       (TLA+ RegisterAuthz).
 *   -DNOAUTHZ      hSys not covered, check OFF -> hSys installed:
 *                  NoUnauthorizedInstall VIOLATED                              (TLA+ RegisterAuthzBug).
 *   -DREVERSEALL   the v0.8.2 unregister, signature removed too ->
 *                  UnregisterKeepsSig VIOLATED                                 (TLA+ RegisterUnregSigBug).
 *   -DNOATOMIC     Atomic=FALSE — register publishes to the index with only manifest+iface
 *                  written (grant/sig/types land later) -> a half-built handler is dispatch-
 *                  visible: RegisterAllOrNothing / IndexMatchesTree VIOLATED   (TLA+ RegisterAtomicBug).
 *   -DWEDGE        WedgeReg=TRUE — a live handler never tears down/settles -> RegisterSettles
 *                  (liveness) FAILS; safety still holds                        (TLA+ RegisterWedgeBug).
 *
 * Build/run (from spin/): safety compiles the ltl claim OUT (-DNOCLAIM); liveness runs -a -f:
 *   safety:   make verify MODEL=register [DEFS=-DNOATOMIC|-DNOAUTHZ|-DREVERSEALL|-DUNCOVERED]
 *   liveness: make ltl    MODEL=register [DEFS=-DWEDGE|-DUNCOVERED]
 */

#define hLocal 0      /* handler at a domain path */
#define hSys   1      /* handler at a system/* path — no different to the protocol (§6.2) */

/* the five §6.2 writes, one bit each */
#define MAN   1       /* 1. manifest at the pattern path */
#define TYP   2       /* 2. types at system/type/{type_name} */
#define GRT   4       /* 3. grant at system/capability/grants/{pattern} */
#define SIG   8       /* 4. grant-signature at system/signature/{grant_hash} */
#define IFC   16      /* 5. interface at system/handler/{pattern} — the commit facet (D11) */
#define FULL      31  /* all five -> §6.6 dispatchable */
#define PRECOMMIT 15  /* all but the commit facet */
#define UNBOUND   21  /* MAN|GRT|IFC: what §6.2's unregister unbinds (0.8.3.31) */

/* What a teardown must remove before it settles. Default: the three unbound facets (types may
 * go or stay; sig stays). -DREVERSEALL: everything, as at v0.8.2. */
#ifdef REVERSEALL
  #define MUSTGO FULL
#else
  #define MUSTGO UNBOUND
#endif

/* §6.2 authorization check switch (compile-time). */
#ifdef NOAUTHZ
  #define CHECKAUTHZ false
  #define UNCOVERED
#else
  #define CHECKAUTHZ true
#endif

/* SEQUENCED WRITES (0.8.3-dev) — retiring a near-tautological positive.
 *
 * Until 0.8.3 both this model and the TLA+ one wrote all five §6.2 facets in ONE step, which
 * made `tree[h] in {EMPTY, FULL}` unfalsifiable: it restated the assignment. All the teeth
 * were on the control side (../docs/PROPERTIES.md §C.4).
 *
 * With sequencing the four non-committing facets land ONE PER TRANSITION, in any order, so the
 * tree really does pass through partial states, and what keeps the §6.2/§6.6 invariants true is
 * a DISCIPLINE: the fifth write and the index publish are one atomic commit. `NoPartialResidue`
 * is therefore scoped to SETTLED handlers — a partial tree in flight is the model working, a
 * partial tree at rest is the defect (and at 0.8.3.39 "at rest after unregister" has its own
 * shape: no unbound facet, the signature kept). */

/* lifecycle phases (§6.2). */
#define INIT          0
#define REGISTERING   1
#define LIVE          2
#define UNREGISTERING 3
#define GONE          4
#define REFUSED       5
#define WEDGED        6
#define WRITING       7
#define UNWRITING     8

byte tree[2]    = 0;      /* §6.1 source of truth: facet mask per handler path */
bool disp[2]    = false;  /* §6.6 in-memory dispatch index (cache of dispatchable handlers) */
byte rphase[2]  = INIT;
bool covered[2] = false;  /* §6.2: the registrar's capability covers this install path (set in init) */

/* §6.2/§6.6 invariants, checked at every observable (post-mutation) state — global over both
 * handlers, so asserting after any single atomic mutation validates the new state. */
inline checkInv() {
  /* NoPartialResidue (§6.2): a SETTLED handler is in a state the text gives it — live: all
   * five; never installed or refused: nothing; unregistered: none of the three facets
   * `unregister` unbinds. */
  assert(((rphase[hLocal] != LIVE) && (rphase[hLocal] != WEDGED)) || (tree[hLocal] == FULL));
  assert(((rphase[hSys]   != LIVE) && (rphase[hSys]   != WEDGED)) || (tree[hSys]   == FULL));
  assert(((rphase[hLocal] != INIT) && (rphase[hLocal] != REFUSED)) || (tree[hLocal] == 0));
  assert(((rphase[hSys]   != INIT) && (rphase[hSys]   != REFUSED)) || (tree[hSys]   == 0));
  assert((rphase[hLocal] != GONE) || ((tree[hLocal] & UNBOUND) == 0));
  assert((rphase[hSys]   != GONE) || ((tree[hSys]   & UNBOUND) == 0));
  /* RegisterAllOrNothing (§6.2): nothing dispatch-visible is missing its grant. */
  assert(!disp[hLocal] || tree[hLocal] == FULL);
  assert(!disp[hSys]   || tree[hSys]   == FULL);
  /* IndexMatchesTree (§6.6): the index equals the tree-walk — no stale +/- entries. */
  assert(disp[hLocal] == (tree[hLocal] == FULL));
  assert(disp[hSys]   == (tree[hSys]   == FULL));
  /* NoUnauthorizedInstall (§6.2, 0.8.2.13): no manifest at a path the capability does not cover. */
  assert(((tree[hLocal] & MAN) == 0) || covered[hLocal]);
  assert(((tree[hSys]   & MAN) == 0) || covered[hSys]);
  /* UnregisterKeepsSig (§6.2, 0.8.3.31): `unregister` removes no signature. One assertion over
   * both handlers, so the failure line names the property whichever handler trips it. */
  assert(((rphase[hLocal] != GONE) || ((tree[hLocal] & SIG) != 0)) &&
         ((rphase[hSys]   != GONE) || ((tree[hSys]   & SIG) != 0)));
}

/* Each handler's registrar runs its register -> unregister lifecycle concurrently with the other. */
proctype reg(byte h) {
  /* RReg (§6.2): the dispatch capability check on the install path first, then the writes. */
  if
  :: (CHECKAUTHZ && !covered[h]) ->
       atomic { rphase[h] = REFUSED; checkInv() }             /* refused — no tree writes */
  :: else ->
#ifdef NOATOMIC
       /* NEG CONTROL: publish to the index with only manifest+iface; grant/sig/types land in
        * RFinish -> the handler is dispatch-visible without its grant. */
       atomic { tree[h] = MAN | IFC; disp[h] = true; rphase[h] = REGISTERING; checkInv() }
#else
       /* §6.2 SEQUENCED: the four non-committing facets land one per transition, in any order,
        * each its own observable state, with the handler deliberately NOT in the index. */
       atomic { rphase[h] = WRITING; checkInv() };
       do
       :: ((tree[h] & MAN) == 0) -> atomic { tree[h] = tree[h] | MAN; checkInv() }
       :: ((tree[h] & TYP) == 0) -> atomic { tree[h] = tree[h] | TYP; checkInv() }
       :: ((tree[h] & GRT) == 0) -> atomic { tree[h] = tree[h] | GRT; checkInv() }
       :: ((tree[h] & SIG) == 0) -> atomic { tree[h] = tree[h] | SIG; checkInv() }
       :: (tree[h] == PRECOMMIT) -> break
       od;
       /* THE COMMIT POINT (§6.2/§6.6): final write + index publish, atomic w.r.t. dispatch.
        * This single step is what makes RegisterAllOrNothing and IndexMatchesTree hold; split
        * it and both fail, which is exactly the -DNOATOMIC control above. */
       atomic { tree[h] = FULL; disp[h] = true; rphase[h] = LIVE; checkInv() }
#endif
  fi;
  /* RFinish: the late grant/sig/types writes land (only in the non-atomic path). */
  if
  :: rphase[h] == REGISTERING ->
       atomic { tree[h] = FULL; rphase[h] = LIVE; checkInv() }
  :: else -> skip
  fi;
  /* RUnreg (§6.2): unregister unbinds manifest, interface and grant and removes no signature;
   * atomic w.r.t. dispatch (mirror of register). */
  if
  :: rphase[h] == LIVE ->
#ifdef WEDGE
       atomic { rphase[h] = WEDGED; checkInv() }              /* LIVENESS NEG CONTROL: never settles */
#elif defined(NOATOMIC)
       /* NEG CONTROL: drop the grant first but leave dispatch-visible -> stale-positive. */
       atomic { tree[h] = tree[h] - GRT; rphase[h] = UNREGISTERING; checkInv() }
#else
       /* DECOMMIT (§6.2), the exact mirror of the commit: leaving the index and dropping the
        * commit facet are one atomic step. Teardown is where the stale-POSITIVE hazard lives —
        * dispatching a handler whose grant is already gone — so the order is reversed. Then the
        * remaining facets in MUSTGO go one per transition; types may go before the loop ends or
        * stay (the text is silent); sig goes only under -DREVERSEALL. */
       atomic { tree[h] = PRECOMMIT; disp[h] = false; rphase[h] = UNWRITING; checkInv() };
       do
       :: (((tree[h] & MUSTGO) != 0) && ((tree[h] & MAN) != 0)) ->
            atomic { tree[h] = tree[h] - MAN; checkInv() }
       :: (((tree[h] & MUSTGO) != 0) && ((tree[h] & GRT) != 0)) ->
            atomic { tree[h] = tree[h] - GRT; checkInv() }
       :: (((tree[h] & MUSTGO) != 0) && ((tree[h] & TYP) != 0)) ->
            atomic { tree[h] = tree[h] - TYP; checkInv() }
#ifdef REVERSEALL
       :: (((tree[h] & MUSTGO) != 0) && ((tree[h] & SIG) != 0)) ->
            atomic { tree[h] = tree[h] - SIG; checkInv() }
#endif
       :: ((tree[h] & MUSTGO) == 0) -> break
       od;
       atomic { rphase[h] = GONE; checkInv() }
#endif
  :: else -> skip
  fi;
  /* RUFinish: complete the teardown (only in the non-atomic path) — to a residue. */
  if
  :: rphase[h] == UNREGISTERING ->
#ifdef REVERSEALL
       atomic { tree[h] = 0; disp[h] = false; rphase[h] = GONE; checkInv() }
#else
       if
       :: atomic { tree[h] = SIG;       disp[h] = false; rphase[h] = GONE; checkInv() }
       :: atomic { tree[h] = SIG | TYP; disp[h] = false; rphase[h] = GONE; checkInv() }
       fi
#endif
  :: else -> skip
  fi
}

init {
  atomic {
    covered[hLocal] = true;
#ifdef UNCOVERED
    covered[hSys] = false;
#else
    covered[hSys] = true;
#endif
    run reg(hLocal); run reg(hSys)
  }
}

/* LIVENESS §6.2: every registration settles — each handler reaches a terminal outcome (torn
 * down, or refused by the authorization check) rather than hanging mid-lifecycle. Needs weak
 * fairness (pan -a -f). Holds in the fix; under -DWEDGE the live handler parks in "wedged" and
 * never settles -> claim violated. Mirrors TLA+ RegisterSettles. */
#define settledLocal (rphase[hLocal] == GONE || rphase[hLocal] == REFUSED)
#define settledSys   (rphase[hSys]   == GONE || rphase[hSys]   == REFUSED)
ltl RegisterSettles { <> settledLocal && <> settledSys }
