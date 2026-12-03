/*
 * conncodes.pml — INDEPENDENT Promela re-encoding of §4.11 Pre-admission refusals.
 * Cross-check #B for the TLA+ `ConnCodes` model.
 *
 * ══════════════════════════════════════════════════════════════════════════════════════
 * TRACK PIN: v0.8.4 (spec-data/MODELING-PIN)
 * ══════════════════════════════════════════════════════════════════════════════════════
 * ⛔ BEFORE THE 0.8.4 PIN MOVE THIS FILE DID NOT TRANSCRIBE THE TRACK PIN (then `v0.8.2`). `spec-data/MODELING-PIN` named `v0.8.2`;
 * this is a statement about `spec-data/v0.8.4/ENTITY-CORE-PROTOCOL.md` §4.11, which does not
 * exist at v0.8.2. It was declared in `TRACKS.toml` under `[track.core.model_pins]` until the move, gated both
 * directions by `make trackcheck`, and moved TOGETHER with tla/ConnCodes.tla and
 * tla/ConnCodesApalache.tla — three engines on one text, which is what
 * `docs/CORROBORATION.md` credits this subject for.
 * ══════════════════════════════════════════════════════════════════════════════════════
 *
 * DISCIPLINE (docs/CROSSCHECK-RESULTS.md, Track B): written FROM §4.11's scope sentences, its
 * cause table, its order sentence and its close/carriage paragraphs — NOT by translating the
 * .tla.
 *
 * THE §4.7 HALF IS GONE. §4.7 now reads "Retired (0.8.3.26): `invalid_nonce` and
 * `connection_sequence_error` … Implementations MUST NOT emit either." The variants
 * -DCOLLAPSE, -DWRONGSTATUS, -DSEQREADING and -DAUTHFIRST went with those rows. §4.7's refusal
 * ORDER, and where §4.2 / §4.7 / §4.11 disagree, are tla/RefusalOrder.tla's.
 *
 * THE TEXT UNDER TEST, verbatim from §4.11:
 *   "This section's coded-frame obligation applies on an established session, and to
 *    `authenticate` and what is pipelined behind it. Before establishment a frame is an
 *    `authenticate` when its `uri` and `operation` say so (§4.7 step 1a), and one refused for
 *    its size or nesting depth (§4.10(a), (d), (g)) is not answered: every frame before
 *    establishment other than an `authenticate` within those bounds ends the session with no
 *    byte (§4.2; 0.8.3.42). Before the responder's first frame has been sent no frame can be
 *    authenticated, so a refusal there is a close with no byte (§4.0)."
 *   "A frame that decodes as CBOR, whose root `type` is `system/protocol/execute/response`,
 *    and that fails the boundary is discarded and counted, and nothing is written back (§3.3)."
 *   "A peer that refuses a frame pre-admission MUST put a coded, signed EXECUTE_RESPONSE on the
 *    wire [MUST]"
 *   "When a frame fails more than one cause, the first failing cause in this order is emitted:
 *    size → framing → nesting depth → non-canonical ECF → the closed wrapper → the entity test,
 *    over every entity → hash format, over every `content_hash` and every `included` key
 *    (0.8.3.42) → the root's binding → the `included` key bindings." — and "Within hash
 *    format, malformed wins".
 *   "every cause at the receive boundary … carries none; a cause after it names the envelope."
 *   "where any admitted request is in flight on that connection, … the peer MUST NOT close
 *    and MUST continue after emitting the coded frame."
 *
 * ENCODING. One process presents one frame per iteration: a phase, a kind, UP TO TWO failing
 * causes (c1, c2 — map order is (c1 then c2), and both orders are enumerated), whether the
 * length prefix completed, whether an admitted request is in flight, and the responder's close
 * choice. Cause ids ARE §4.11's order, 1 = size … 10 = the `included` key bindings, so the
 * cause-major answer is the smaller id. Ids 11 (bad root) and 12 (connect-auth, "ordered by
 * §4.6, after §4.7's step 7") sit after the boundary; bad root only occurs alone, because
 * §4.11's order does not place it (see tla/ConnCodes.tla's D11 block).
 *
 * `pipelined` is pipelined behind an ACCEPTED `authenticate` only. Behind a refused one §4.2
 * ("discarded, never admitted") and §4.11's scope sentence disagree; this file does not pick.
 * Behind an accepted one, §4.11's two sentences above disagree (0.8.4): the default answers it
 * (the scope sentence), -DPIPENOBYTE ends it with no byte (the next one). Both are green here;
 * the disagreement itself is graded on TLC (ConnCodesPipeAnswered / ConnCodesPipeNoByte).
 *
 * 0.8.4 NARROWED THE SCOPE: before establishment a frame failing size, nesting depth or framing
 * ends with no byte, "whatever the frame" (§4.2). `unread` below; -DBOUNDSANSWERED is the
 * v0.8.3.41 behaviour (a coded 413/400 there), caught by the out-of-scope assertion.
 *
 * NOT ENCODED: signatures (the crypto wall — Tamarin's); the MAY bound on consecutive refusals,
 * which "is NOT a conformance surface — a check set MUST NOT assert a particular limit and MUST
 * NOT assert its absence"; the multiplexed interleaving (spin/reentry.pml, docs/LEAN-SEAM.md
 * O24) — only the per-frame no-close disposition is here; size accounting and entity
 * resolution behind the 413 and hash_mismatch rows (docs/LEAN-SEAM.md O23).
 *
 * VARIANTS (select via -D<NAME>):
 *   (default)          all assertions hold.
 *   -DDROP             in-scope refusal: no response, no close  -> NoSilentDrop
 *   -DBARECLOSE        in-scope refusal: close, no frame        -> NoBareCloseOnly
 *   -DECFFRAMING       non_canonical_ecf on the framing arm     -> FramingIsNotEcf
 *   -DCODEDBEFOREFIRST coded frame before the responder's first -> OutOfScopeIsNoByte
 *   -DMAPORDER         first cause in map order                 -> CauseMajorOrder
 *   -DANSWERRESPONSE   coded answer to a response-rooted frame  -> ResponseRootIsDiscarded
 *   -DREQONBOUNDARY    `request` on a receive-boundary refusal  -> RequestCarriage
 *   -DCLOSEINFLIGHT    close with an admitted request in flight -> NoCloseWithAdmittedInFlight
 *   -DBOUNDSANSWERED   coded answer before establishment to a frame failing size, depth or
 *                      framing (the v0.8.3.41 reading)      -> OutOfScopeIsNoByte
 *   -DPIPENOBYTE       a READING, not a defect: all assertions hold. Landed text only: it
 *                      is an #error together with -DTEXT42A, where there is no such reading.
 *   -DTEXT42A          the -42-A overlay (below): all assertions hold, two more asserted.
 *   -DTEXT42A -D<any of the defects above>  the same control on the -42-A text.
 *   -DTEXT42A -DREADAHEAD  a pipelined frame judged before its `authenticate` is decided
 *                      (the responder -42-A P4 forbids) -> PipelinedJudgedOnSession
 *
 * Build / run (from spin/, image entity-spin):
 *   safety: make verify MODEL=conncodes [DEFS=-DMAPORDER]   (expect errors: 0 / assertion)
 *
 * ══════════════════════════════════════════════════════════════════════════════════════
 * -DTEXT42A: PROPOSAL-POST-0.8.3.42-A ON THE v0.8.4 TEXT — a draft overlay, no pin moves
 * ══════════════════════════════════════════════════════════════════════════════════════
 * The second-engine twin of tla/ConnCodes.tla's `Text = "42A"` overlay, which was written
 * against DRAFT 3. Read here against DRAFT 5 (protocol `dev` @ `9feea9a`). The OBLIGATIONS ARE
 * DRAFT 3's, UNCHANGED: DRAFTs 4 and 5 move no answer this file encodes — DRAFT 4 states the
 * rule once, in §4.2, and §4.11 now refers to it; DRAFT 5 adds what §4.10(g) counts, the
 * holding bound and the drain, none of which is an input here.
 * DRAFT 5 §2, §4.2's first bullet, replaced whole, verbatim:
 *   "- **Before establishment the responder answers one frame: the session's first
 *   `authenticate`, if it arrives after the responder's first frame and within the size and
 *   nesting-depth bounds (0.8.3.26).** A frame is an `authenticate` when its `uri` and
 *   `operation` say so; a frame whose `uri` or `operation` cannot be read, or is not text, is
 *   not one. **Every other frame before establishment ends the session with no byte:** no
 *   `CLOSE` and no frame is sent, and the transport ends (0.8.3.42). Among them: a frame past
 *   the size bound (§4.10(a), (g)) or the nesting-depth bound (§4.10(d)), whatever the frame,
 *   since both are judged before its `uri` and `operation` can be read; a frame whose root is
 *   an EXECUTE_RESPONSE; any frame received before the responder's first frame; and a frame
 *   that is not an `authenticate`, whatever cause of §4.7 or §4.11 it would also fail. The
 *   `authenticate` the responder refuses — for any §4.7 or §4.11 cause — is answered with
 *   §4.7's coded refusal, then the responder drains and closes; the drain discards what it
 *   reads and holds none of it, so §4.10(g) does not end it: it ends at the initiator's
 *   `CLOSE`, at the transport's end, or at the drain deadline (§4.0). **What is pipelined
 *   behind the `authenticate` is judged after it:** the responder decides the `authenticate`
 *   before it acts on any byte past it, and until then holds no input past the transport
 *   message that carries the `authenticate`'s last byte, which it reads whole, as its binding
 *   requires. If it is accepted, what follows is a frame on the established session, answered
 *   as any frame there is, a size or depth refusal included (§4.11); if it is refused, what
 *   follows is discarded unanswered, never admitted."
 * DRAFT 5 §2, §4.11's scope sentences, replaced with, verbatim:
 *   "This section's coded-frame obligation applies on an established session, and before
 *   establishment to the frame §4.2 answers; §4.2 governs every other frame before
 *   establishment."
 * ENCODED: `jph`, the phase a frame is JUDGED at. A `pipelined` frame (behind an ACCEPTED
 * `authenticate`) arriving before establishment is judged on the session — "answered as any
 * frame there is, a size or depth refusal included" — so `unread` and the scope are read at
 * `jph`; the before-the-first-frame and response-root arms read the arrival phase. There is no
 * pre-establishment pipelined arm any more. Two assertions are added, each one §4.11 sentence of
 * the TLA+ model: PipelinedJudgedOnSession and NoByteJudgedBeforeEst (and the TLA+ green's
 * PipelinedPreEstAnswered, which holds under the overlay). Without -DTEXT42A this file is the
 * landed encoding exactly; every line the overlay adds is inside #ifdef TEXT42A.
 * NOT ENCODED, as in the TLA+ model: an admitted request in flight on a pipelined frame; two
 * pipelined frames; a frame behind a REFUSED `authenticate`; what §4.10(g) counts; the holding
 * bound; the drain. No witness: this file has none for the landed text either (TLC's is
 * ConnCodes42AWitness); -DTEXT42A -DREADAHEAD failing on PipelinedJudgedOnSession is what shows
 * that assertion's premise — a refused pipelined frame before establishment — is reached.
 */

#if defined(TEXT42A) && defined(PIPENOBYTE)
#error "-DPIPENOBYTE is a reading of the landed text; under -DTEXT42A use -DREADAHEAD"
#endif
#if defined(READAHEAD) && !defined(TEXT42A)
#error "-DREADAHEAD is a control on the -42-A text; it needs -DTEXT42A"
#endif

/* receiver phases: before the responder's first frame (§4.1), before establishment, established */
#define P_FIRST   0
#define P_PREEST  1
#define P_EST     2

/* frame kinds */
#define K_AUTH    0      /* an `authenticate` */
#define K_PIPE    1      /* pipelined behind an ACCEPTED `authenticate` */
#define K_OTHER   2
#define K_RESP    3      /* decodes as CBOR, root `type` system/protocol/execute/response */

/* §4.11 causes, numbered in §4.11's cause-major order. */
#define X_NONE       0
#define X_SIZE       1   /* 413 payload_too_large (§4.10(a)) */
#define X_FRAMING    2   /* 400 invalid_request — CBOR that never becomes an Envelope */
#define X_DEPTH      3   /* 400 invalid_request (§4.10(d)) */
#define X_NONCANON   4   /* 400 non_canonical_ecf */
#define X_WRAPPER    5   /* 400 invalid_request, no `request` (§3.1) */
#define X_NOTENTITY  6   /* 400 invalid_request, no `request` */
#define X_HASHMAL    7   /* 400 invalid_request — "malformed wins" */
#define X_HASHUNS    8   /* 400 unsupported_content_hash_format, no `request` */
#define X_ROOTHASH   9   /* 400 hash_mismatch — root self-consistency */
#define X_INCLKEY   10   /* 400 hash_mismatch — resolution integrity */
#define X_BADROOT   11   /* 400 invalid_request — §3.3 */
#define X_CONNAUTH  12   /* 401 authentication_failed — §4.6 */

/* codes */
#define C_NONE      0
#define C_INVREQ    1    /* invalid_request */
#define C_TOOLARGE  2    /* payload_too_large */
#define C_ECF       3    /* non_canonical_ecf */
#define C_UNSUPP    4    /* unsupported_content_hash_format */
#define C_HASHMM    5    /* hash_mismatch */
#define C_AUTHFAIL  6    /* authentication_failed */

/* what reaches the wire. Three values for a refusal: §4.11's two failures "are distinct
 * failures rather than one". */
#define W_CODED   0
#define W_CLOSE   1      /* a close with no frame */
#define W_NOTHING 2      /* no frame and no close */
#define W_ADMIT   3      /* not refused */

#define has(X) ((c1 == X) || (c2 == X))

byte ph, kd, c1, c2;
bool wh, inf, cl;        /* length prefix completed · admitted request in flight · closes */

/* §4.11's table, as the spec fixes it — what an emitted code is checked AGAINST. */
inline norm_code(x, out) {
  if
  :: (x == X_SIZE)                       -> out = C_TOOLARGE;
  :: (x == X_NONCANON)                   -> out = C_ECF;
  :: (x == X_HASHUNS)                    -> out = C_UNSUPP;
  :: (x == X_ROOTHASH || x == X_INCLKEY) -> out = C_HASHMM;
  :: (x == X_CONNAUTH)                   -> out = C_AUTHFAIL;
  :: (x == X_NONE)                       -> out = C_NONE;
  :: else                                -> out = C_INVREQ;
  fi;
}

inline norm_status(x, out) {
  if
  :: (x == X_SIZE)     -> out = 413;
  :: (x == X_CONNAUTH) -> out = 401;
  :: else              -> out = 400;
  fi;
}

active proctype responder()
{
  bool wf, refused, unread, sent411, insc, outsc, rroot, counted, coded, framed, bnd, aftr, keep, req;
  byte first, pick, wire, rc, tc, want;
#ifdef TEXT42A
  byte jph;              /* the phase the frame is JUDGED at (-42-A) */
#endif
  short rs, ts;

  do
  :: atomic {
       if :: ph = P_FIRST :: ph = P_PREEST :: ph = P_EST fi;
       if :: kd = K_AUTH :: kd = K_PIPE :: kd = K_OTHER :: kd = K_RESP fi;
       if :: c1 = X_NONE :: c1 = X_SIZE :: c1 = X_FRAMING :: c1 = X_DEPTH :: c1 = X_NONCANON
          :: c1 = X_WRAPPER :: c1 = X_NOTENTITY :: c1 = X_HASHMAL :: c1 = X_HASHUNS
          :: c1 = X_ROOTHASH :: c1 = X_INCLKEY :: c1 = X_BADROOT :: c1 = X_CONNAUTH fi;
       if :: c2 = X_NONE :: c2 = X_SIZE :: c2 = X_FRAMING :: c2 = X_DEPTH :: c2 = X_NONCANON
          :: c2 = X_WRAPPER :: c2 = X_NOTENTITY :: c2 = X_HASHMAL :: c2 = X_HASHUNS
          :: c2 = X_ROOTHASH :: c2 = X_INCLKEY :: c2 = X_BADROOT :: c2 = X_CONNAUTH fi;
       if :: wh = true :: wh = false fi;
       if :: inf = true :: inf = false fi;
       if :: cl = true :: cl = false fi;
     }
     d_step {
       /* --- which frames exist --- */
       wf = true;
       /* bad root occurs alone, on a frame that is neither request-kind nor response */
       if :: has(X_BADROOT) && !((c1 == X_NONE || c1 == X_BADROOT) && (c2 == X_NONE || c2 == X_BADROOT)
                                 && kd == K_OTHER) -> wf = false :: else -> skip fi;
       /* §4.6 runs on `authenticate`, before establishment */
       if :: has(X_CONNAUTH) && !(kd == K_AUTH && ph != P_EST) -> wf = false :: else -> skip fi;
       /* bytes that do not decode fail nothing that needs them decoded */
       if :: has(X_FRAMING) && !((c1 <= X_FRAMING) && (c2 <= X_FRAMING)) -> wf = false
          :: else -> skip fi;
       /* a truncated frame is a framing member */
       if :: !wh && !has(X_FRAMING) -> wf = false :: else -> skip fi;
       if :: inf && ph != P_EST -> wf = false :: else -> skip fi;
       if :: kd == K_PIPE && ph == P_EST -> wf = false :: else -> skip fi;
       /* "decodes as CBOR" */
       if :: kd == K_RESP && (has(X_SIZE) || has(X_FRAMING)) -> wf = false :: else -> skip fi;
       /* the close: FORCED on a desynchronized stream; MUST NOT with an admitted request in
        * flight; otherwise the peer's own choice. */
       if :: !wh && !cl -> wf = false :: else -> skip fi;
#ifndef CLOSEINFLIGHT
       if :: wh && inf && cl -> wf = false :: else -> skip fi;
#endif

       if
       :: !wf -> skip
       :: else ->
         refused = (c1 != X_NONE || c2 != X_NONE);
#ifdef TEXT42A
         /* -42-A: "What is pipelined behind the `authenticate` is judged after it" — if accepted,
          * "a frame on the established session, answered as any frame there is, a size or depth
          * refusal included". `pipelined` is behind an ACCEPTED one only. */
#ifdef READAHEAD
         jph = ph;                             /* DEFECT: judged before the decision */
#else
         jph = ((ph == P_PREEST && kd == K_PIPE) -> P_EST : ph);
#endif
         /* §4.2: "a frame past the size bound … or the nesting-depth bound …, whatever the frame" */
         unread = (jph == P_PREEST && (has(X_SIZE) || has(X_FRAMING) || has(X_DEPTH)));
         /* §4.11: "on an established session, and before establishment to the frame §4.2 answers" */
         sent411 = (jph == P_EST || (jph == P_PREEST && kd == K_AUTH));
#else
         /* 0.8.4 §4.2: "with no byte, whatever the frame" */
         unread = (ph == P_PREEST && (has(X_SIZE) || has(X_FRAMING) || has(X_DEPTH)));
#ifdef PIPENOBYTE
         sent411 = (ph == P_EST || (ph == P_PREEST && kd == K_AUTH));
#else
         sent411 = (ph == P_EST || (ph == P_PREEST && (kd == K_AUTH || kd == K_PIPE)));
#endif
#endif
         insc = (refused && kd != K_RESP && sent411 && !unread);
         outsc = (refused && !insc);
         rroot = (refused && kd == K_RESP);

         /* cause-major: the smaller id; "none" never wins over a cause */
         if
         :: (c1 == X_NONE) -> first = c2;
         :: (c2 == X_NONE) -> first = c1;
         :: else -> first = (c1 < c2 -> c1 : c2);
         fi;
#ifdef MAPORDER
         pick = (c1 != X_NONE -> c1 : c2);     /* DEFECT: first met in the map */
#else
         pick = first;
#endif

         /* what reaches the wire */
         if
         :: !refused -> wire = W_ADMIT;
         :: refused && kd == K_RESP ->
#ifdef ANSWERRESPONSE
              wire = W_CODED;                  /* DEFECT: answered a response */
#else
              wire = (ph == P_EST -> W_NOTHING : W_CLOSE);
#endif
         :: refused && kd != K_RESP && ph == P_FIRST ->
#ifdef CODEDBEFOREFIRST
              wire = W_CODED;                  /* DEFECT: a byte before the first frame */
#else
              wire = W_CLOSE;
#endif
         :: refused && kd != K_RESP && ph != P_FIRST && !insc ->
#ifdef BOUNDSANSWERED
              wire = (unread && sent411 -> W_CODED : W_CLOSE);  /* DEFECT: the .41 reading */
#else
              wire = W_CLOSE;
#endif
         :: insc ->
#ifdef DROP
              wire = W_NOTHING;                /* DEFECT: no response and no close */
#elif defined(BARECLOSE)
              wire = W_CLOSE;                  /* DEFECT: closing with no coded frame */
#else
              wire = W_CODED;
#endif
         fi;
#ifdef ANSWERRESPONSE
         counted = false;
#else
         counted = rroot;
#endif

         /* the emitted code, status and carriage */
         norm_code(pick, tc);
         norm_status(pick, ts);
         rc = tc; rs = ts;
#ifdef ECFFRAMING
         if :: pick == X_FRAMING -> rc = C_ECF :: else -> skip fi;  /* DEFECT */
#endif
         norm_code(first, want);
#ifdef REQONBOUNDARY
         req = true;                           /* DEFECT: `request` at the boundary */
#else
         req = (pick == X_CONNAUTH);
#endif

         coded  = (insc && (wire == W_CODED));
         framed = (coded && (pick == X_FRAMING));
         bnd    = (coded && (pick >= X_SIZE) && (pick <= X_INCLKEY));
         aftr   = (coded && (pick == X_CONNAUTH));
         keep   = (coded && wh && inf);

         /* ---- the properties. ORDER MATTERS: pan stops at the first violated assertion, so
          * each variant's own property is placed before any other its defect also breaks. ---- */
         /* ResponseRootIsDiscarded — before OutOfScopeIsNoByte, which -DANSWERRESPONSE also breaks */
         assert(!(rroot && (wire == W_CODED)));
         assert(!(rroot && !counted));
         /* OutOfScopeIsNoByte */
         assert(!(outsc && (wire == W_CODED)));
         /* NoSilentDrop / NoBareCloseOnly — separately: "distinct failures rather than one" */
         assert(!(insc && (wire == W_NOTHING)));
         assert(!(insc && (wire == W_CLOSE)));
         /* FramingIsNotEcf — before the order and the table */
         assert(!(framed && (rc == C_ECF)));
         /* CauseMajorOrder — on the code, through the table on both sides */
         assert(!(coded && (tc != want)));
         /* RefusalCodeMatchesCause — framing row excluded (FramingIsNotEcf owns it) */
         assert(!(coded && (pick != X_FRAMING) && ((rc != tc) || (rs != ts))));
         /* RequestCarriage */
         assert(!(bnd && req));
         assert(!(aftr && !req));
         /* NoCloseWithAdmittedInFlight */
         assert(!(keep && cl));
#ifdef TEXT42A
         /* -42-A, LAST so every control above still trips its own property first.
          * PipelinedJudgedOnSession: a refused frame pipelined behind an accepted `authenticate`
          * is answered coded, WHATEVER it fails, size and depth included. */
         assert(!(refused && kd == K_PIPE && ph == P_PREEST && (wire != W_CODED)));
         /* PipelinedPreEstAnswered (asserted by the TLA+ 42A green; implied by the one above) */
         assert(!(refused && kd == K_PIPE && ph == P_PREEST && !unread && (wire != W_CODED)));
         /* NoByteJudgedBeforeEst, over the frames judged before establishment — DRAFT 5 §4.2:
          * "Every other frame before establishment ends the session with no byte". */
         assert(!(refused && jph == P_PREEST
                  && !(kd == K_AUTH && !(has(X_SIZE) || has(X_FRAMING) || has(X_DEPTH)))
                  && (wire == W_CODED)));
#endif
       fi;
       /* reset, so iterations do not multiply the state space */
       ph = 0; kd = 0; c1 = 0; c2 = 0; wh = false; inf = false; cl = false;
       wf = false; refused = false; insc = false; outsc = false; rroot = false;
       counted = false; coded = false; framed = false; bnd = false; aftr = false;
       keep = false; req = false; first = 0; pick = 0; wire = 0; rc = 0; tc = 0; want = 0;
       rs = 0; ts = 0;
#ifdef TEXT42A
       jph = 0;
#endif
     }
  od;
}
