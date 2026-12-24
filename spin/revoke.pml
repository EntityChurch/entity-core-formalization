/*
 * TRACK PIN: v0.8.4.17 (spec-data/MODELING-PIN)
 *
 * revoke.pml — INDEPENDENT Promela re-encoding of the §5.1 / §5.10 revocation + cross-peer
 * verdict-determinism design, with §5.5's validity predicate as the temporal input.
 * Cross-check #B for the TLA+ `Revoke` model (tla/Revoke.tla). It corroborates the §5.1/§5.10
 * safety invariants AND the §5.10 RevocationConverges liveness property that Apalache
 * (safety-only) cannot reach. Re-transcribed 2026-11-28 to spec-data/v0.8.3.39/; re-validated
 * against spec-data/v0.8.4/.
 *
 * DISCIPLINE (docs/HANDOFF-CROSSCHECK.md, Track B): written FROM the spec text — two
 * conformant peers evaluating the same capability chain, a revoker writing the marker, each
 * peer sampling its per-verdict timestamp `t`, its declared skew `S` and a (Layer-2) local
 * banlist bit and asynchronously observing the marker — NOT translated from the .tla.
 *
 * THE TEXT, v0.8.3.39, unchanged at v0.8.4 except the one §5.5 addition quoted at nb below; at
 * 0.8.4.13 §5.5 words the empty interval first (quoted below), with no change to the predicate:
 *   §5.5 "A time-bounded statement with interval `[start, end)` is valid at a verifier iff
 *        **`start < end` and `start − S ≤ now < end + S`** ... An empty interval is expired
 *        (**403 `capability_expired`**) whatever its start. Otherwise, below `start − S` is not
 *        yet valid ..., and at or past `end + S` is expired."
 *   §6.2 "The tolerance is the verifier's declared skew `S` (§5.5 Validity), applied
 *        symmetrically at both ends of the interval; it is a Layer-1 input alongside `t`, and
 *        two peers with different declared `S` may permissibly differ at the boundary".
 *        (This file cited that clause as "§5.10" until the re-pin; it is §6.2, pin and live.)
 *   §5.1 "A capability is revoked when a marker exists at `system/capability/revocations/
 *        {hex(h)}` ... **as to revocation** a missing or rebound path is evidence of nothing."
 *        "Every peer checks every link" — there is no longer a revocation tier.
 *
 * SCOPE. §5.1's mechanism (every link, issuance records, marker-before-index, restart) is
 * tla/RevokeChain.tla's. This file keeps §5.10: Layer-1/Layer-2 determinism, the convergent
 * marker, and liveness. The chain's STRUCTURE (§5.5 linkage, §5.6 attenuation, signatures) is
 * Lean's — abstracted to an always-true chain. One cap, interval [NB, EA) = [1, 2); `t` in
 * {0..3}, S in {0, 1}. `created_at` ≤ `start` is ASSUMED (nb is `created_at`, `not_before`
 * absent), so 0.8.4's `created_at` DENY line is the lower-bound test and adds no verdict; a cap
 * whose `not_before` is earlier than its `created_at` is outside this file (see nb below). The propagation-bound clock is TLC's only (tla/Revoke.tla).
 *
 * PROPERTIES checked:
 *   SAFETY   RevokedNeverPasses       revObserved[p] => !verdict(p)               (§5.1)
 *   SAFETY   VerdictFnOfLayer1        same t, S & observed-rev => same verdict    (§5.10, §6.2)
 *   SAFETY   EmptyIntervalNeverPasses nb >= ea => no verdict passes               (§5.5, §5.6)
 *   LIVENESS RevocationConverges      markerWritten ~> all peers observe          (§5.10)
 *
 * VARIANTS (mirror the TLA+ controls; select via -D<NAME>):
 *   (default)        all properties hold.
 *   -DNOHONOR        an observed marker is ignored -> RevokedNeverPasses VIOLATED
 *                    (TLA+ RevokeIgnoreBug).
 *   -DLEAKL1         a local banlist (Layer 2) modulates the Layer-1 verdict ->
 *                    VerdictFnOfLayer1 VIOLATED (TLA+ RevokeLeakBug).
 *   -DNOCONVERGE     a peer may finish blind -> RevocationConverges FAILS (TLA+ RevokeNoConvergeBug).
 *   -DDELTABLIND     the determinism assertion with an antecedent blind to the declared skew:
 *                    a verifier that APPLIES `S` without DECLARING it (§5.5 "declared in its
 *                    documentation and its `hello` (`skew_ms`)") -> VIOLATED (TLA+ RevokeDeltaBlindBug).
 *   -DDELTAZERO      every S == 0; full set MUST be green. A self-check on the transcription:
 *                    at S == 0 the window is t == 1 exactly (TLA+ RevokeDeltaZero). v0.8.2's
 *                    "δ = 0 reproduces today's exact behavior" is gone; the name is historical.
 *   -DEMPTYINTERVAL  ea == nb == 1, an empty interval; full set MUST be green (TLA+
 *                    RevokeEmptyInterval).
 *   -DNOINTERVALGUARD  §5.5's `start < end` conjunct dropped. With -DEMPTYINTERVAL ->
 *                    EmptyIntervalNeverPasses VIOLATED at S == 1 (TLA+ RevokeEmptyIntervalBug).
 *
 * Build/run (from spin/, image entity-spin): safety compiles the claim OUT (-DNOCLAIM),
 * liveness runs it under weak fairness (-a -f):
 *   safety:   make verify MODEL=revoke [DEFS=-DNOHONOR|-DLEAKL1|...]   (errors: 0 / assertion)
 *   liveness: make ltl    MODEL=revoke [DEFS=-DNOCONVERGE]             (errors: 0 / accept cycle)
 */

#define A 0
#define B 1

/* §5.1 HonorRevocation switch (compile-time). */
#ifdef NOHONOR
  #define HONORREV false
#else
  #define HONORREV true
#endif

/* §5.10 LeakLayer1 switch (compile-time): does the local banlist modulate the Layer-1 verdict? */
#ifdef LEAKL1
  #define LEAK true
#else
  #define LEAK false
#endif

bool markerWritten = false;   /* §5.1: a marker exists at system/capability/revocations/{hex(h)} */
bool revObserved[2] = false;  /* §5.10: has peer p OBSERVED the marker? (async-convergent) */
byte t[2] = 1;                /* §5.10: each peer's per-verdict evaluation timestamp (init 1) */
bool banned[2] = false;       /* §5.10 Layer-2: a purely-local banlist bit (policy state) */
byte skew[2] = 0;             /* §5.5/§6.2: each verifier's DECLARED skew S — "a Layer-1 input
                               * alongside `t`". Not Layer-2 policy: unlike `banned`, it
                               * legitimately changes the verdict, which is why it belongs in
                               * the antecedent below. */

/* §5.5: "`start = not_before` if present else `created_at`; `end = expires_at`". Globals that
 * never change, so the assertions print by name (nb, ea) — spin/Makefile's neg signatures.
 * §5.5's pseudocode at v0.8.4 has four DENY lines:
 *     if current.data.created_at > t + S: return DENY       ; 403 capability_not_yet_valid (0.8.3.42)
 *     if end is not null and start >= end: return DENY      ; 403 capability_expired
 *     if t < start - S: return DENY                         ; 403 capability_not_yet_valid
 *     if end is not null and t >= end + S: return DENY      ; 403 capability_expired
 * nb is `start` and is also `created_at` (no `not_before`), so the first line is the third's
 * test and ttlok below has three conjuncts for four lines. That holds whenever `created_at` ≤
 * `start`; with a `not_before` earlier than `created_at` the first line refuses what the
 * interval admits, and the predicate and the pseudocode stop being one rule — not modelled. */
byte nb = 1;
#ifdef EMPTYINTERVAL
byte ea = 1;                  /* start == end: an empty interval */
#else
byte ea = 2;                  /* the interval [1, 2) */
#endif

/* §5.5 Validity: "valid at a verifier iff `start < end` and `start − S ≤ now < end + S`".
 * `start − S ≤ now` is written `start ≤ now + S` (unsigned bytes).
 * Re-derived from the clause here rather than translated from Revoke.tla — the value of this
 * file is that it is an INDEPENDENT encoding. */
#ifdef NOINTERVALGUARD
  #define nonempty  true      /* NEG CONTROL: the `start < end` conjunct dropped */
#else
  #define nonempty  (nb < ea)
#endif
#define ttlok(p)  ( nonempty && (nb <= t[p] + skew[p]) && (t[p] < ea + skew[p]) )

/* §5.10 Layer-1 verdict: ChainValid (abstract true) /\ ttlok /\ honor-revocation /\
 * (only under the LEAK defect) the local banlist. Promela conditional-expr form (c -> a : b). */
#define verdict(p) ( ttlok(p) \
                     && (HONORREV -> (!revObserved[p]) : true) \
                     && (LEAK     -> (!banned[p])      : true) )

/* §5.1: once observed, the cap fails every check. §5.10: same Layer-1 inputs => same verdict
 * (written as !antecedent || consequent). §5.5: an empty interval never passes. Checked at every
 * state mutation. The first two assertions keep their leading terms: spin/Makefile's signatures
 * for NOHONOR, LEAKL1 and DELTABLIND match on them. */
inline checkInv() {
  assert( (!revObserved[A] || !verdict(A)) && (!revObserved[B] || !verdict(B)) );
#ifdef DELTABLIND
  /* NEG CONTROL: the antecedent blind to `skew`. MUST be violated once two peers can declare
   * different S — at t == 0 (S == 1 admits, S == 0 not yet valid) and at t == 2. */
  assert( t[A] != t[B] || revObserved[A] != revObserved[B] || (verdict(A) == verdict(B)) );
#else
  assert( t[A] != t[B] || skew[A] != skew[B] || revObserved[A] != revObserved[B]
          || (verdict(A) == verdict(B)) );
#endif
  assert( (nb < ea) || (!verdict(A) && !verdict(B)) );
}

/* Each peer samples its per-verdict `t` + (Layer-1-irrelevant) local policy, then asynchronously
 * observes the revocation marker once it exists (§5.10 convergent input). */
proctype peer(byte id) {
  /* PSample (§5.10): pick this verdict's timestamp, the declared S and the local banlist bit.
   * t ranges over start − S, start, end, end + S for S in {0, 1}. */
  atomic {
    if :: t[id] = 0 :: t[id] = 1 :: t[id] = 2 :: t[id] = 3 fi;
    if :: banned[id] = true :: banned[id] = false fi;
#ifdef DELTAZERO
    skew[id] = 0;    /* self-check: at S == 0 the window is t == 1 exactly */
#else
    if :: skew[id] = 0 :: skew[id] = 1 fi;
#endif
    checkInv();
  }
  /* PSync (§5.10): observation is async — converges once the marker exists. */
#ifdef NOCONVERGE
  if
  :: atomic { markerWritten -> revObserved[id] = true; checkInv() }
  :: skip   /* NEG CONTROL: peer finishes blind, never observing the marker (non-convergent) */
  fi
#else
  atomic { markerWritten -> revObserved[id] = true; checkInv() }
#endif
}

/* The revoker writes the marker (§5.1 "Every operation that revokes ... writes a marker"); both
 * peers converge on it. */
proctype revoker() {
  atomic { markerWritten = true; checkInv() }
}

init {
  atomic {
    run peer(A); run peer(B); run revoker();
  }
}

/* LIVENESS §5.10: "revocation markers are designed to converge" — a written marker is eventually
 * observed by every peer. Needs weak fairness (pan -a -f). Holds in the fix; under
 * -DNOCONVERGE a peer can finish blind so it is never observed -> claim violated (accept cycle).
 * Mirrors TLA+ RevocationConverges. */
#define converged (revObserved[A] && revObserved[B])
ltl RevocationConverges { [] (markerWritten -> <> converged) }
