# spec-data v0.8.5 — Snapshot Manifest

**Spec:** `ENTITY-CORE-PROTOCOL.md` **0.8.5**
**Snapshot type:** verbatim copy of the authoritative normative spec file(s) — **byte-for-byte, no paraphrase.**
**Purpose:** the modeling ground truth for the `core` proof track (`TRACKS.toml`). Models are
written against a *pinned* snapshot so a model and its result are reproducible per spec-version.
When the spec moves, vendor a new snapshot beside this one and re-check.

> **Vendored is not pinned.** This snapshot exists; whether the `core` models transcribe it is
> a separate fact, named by that track's `pin_file` in `TRACKS.toml`. Vendoring alone changes no
> result — the pin moves only as the LAST step of validating models against this text.
>
> **This snapshot is FROZEN.** Never edit a file in it. `make specfreeze`
> (`tools/vendor-spec.py verify`) re-hashes every snapshot against the digests below on every
> `make check` and `make matrix`; a pin whose bytes can change is not a pin.

## Files

| File | Spec version | Bytes | SHA-256 |
|---|---|---|---|
| `ENTITY-CORE-PROTOCOL.md` | 0.8.5 | 692 732 | `f911496a78353d2ee9efa97b37ddbf361c045704706eedafbdb6181a73cf0cfc` |
| `ENTITY-CBOR-ENCODING.md` | 1.18 | 68 784 | `16107fd79dd7c21f47f81e729f38cd18a9add171d2ebe83a9001983f99c05f0b` |
| `ENTITY-NATIVE-TYPE-SYSTEM.md` | 4.17 | 99 908 | `1cdb6b36adf2285cae7febf5f20aba9b5abbed2f51dbbe1e8e442d8f3f65317b` |
| `channels/ENTITY-CHANNEL-ECS.md` | 1.3 | 9 256 | `19fb5db2fa7f2343c8dc5c017eacdc2d69f077325c1e9d2f3f59a65d1e07a647` |
| `channels/ENTITY-CHANNEL-PLAIN.md` | 1.7 | 8 612 | `c60f2588e514ffe2c47286019067d5abd2fa99ad0d4879f7bae41585346d7224` |
| `channels/ENTITY-CHANNEL-TLS13.md` | 1.3 | 8 148 | `3b2cf07b5215aa664338ce8249a1b71d6f2197e263244a863e4c6075286c1e7f` |

Verify: `make specfreeze` (or `sha256sum spec-data/v0.8.5/*.md`).

## Provenance

| Field | Value |
|---|---|
| Source repo | `entity-core-protocol` (sibling) |
| Source path | `specs/` |
| Vendored | 2026-12-22, by this repo, via `tools/vendor-spec.py vendor --track core` |
| Method | byte-for-byte copy; each copy's SHA-256 recomputed and compared against the source file's own digest before acceptance. 6 of 6 matched. |
| Dependency floor | — |
| Supersedes | `v0.8.4.18/`, removed in the change that moves the core pin to this snapshot |

**Cited by content, not by commit.** Published history is re-authored at the release boundary,
so a source commit SHA recorded here would resolve to nothing for a reader. The SHA-256 digests
above are the durable identifier and are verifiable by anyone holding either tree.

## Re-vendor discipline

1. Copy the file(s) byte-for-byte into a NEW `spec-data/<snapshot>/`, verifying each copy's
   SHA-256 against the source before accepting it. `tools/vendor-spec.py vendor` does this and
   refuses to write into an existing snapshot.
2. Record SHA-256, byte size and provenance here. Cite by content digest, not by commit SHA.
3. Record what changed and whether any *modeled* section moved, naming the models to re-check.
4. Keep prior snapshots in place as point-in-time pins. **Never edit a snapshot after it is
   written.**
5. The track's `pin_file` moves **last** — only once the models have been re-validated against
   the new text. Vendoring alone changes no result.

## What moved from 0.8.4.18

Two folds and a release cut. **0.8.5 is the 0.8.4.20 text under the release number**: the two differ
in the `**Version**` line and nothing else. This snapshot **supersedes `v0.8.4.18/`**, which is removed in
the change that moves the pin to this one. The three channel specs and CBOR 1.18 are byte-identical to
0.8.4.18's; the native type system moves 4.15 → 4.17. Of the quotes in the models pinned at 0.8.4.18,
4 are not verbatim here (`tools/quotecheck.py --from v0.8.4.18 --to v0.8.5`: 4 of 1142), in the three
models the table names.

| Fold | What moved | Modeled here? |
|---|---|---|
| 0.8.4.19 — core `-M` (NTS 4.16) | §3.3: a caller accepts a response under the key whose derived `peer_id` is the request's `audience`, and a carried `system/peer` satisfies the three clauses as one candidate; *The responder's identity* restated, a `deliver_to` delivery is a request. §4.4: an `authenticate` carrying `grant` carries what verifies it; either end serves `renew`, an empty grant is `200 grants: []`. §3.10 `validate` descends, to 64 levels (NTS §7.3, §15.3), and `field` is the top-level member. §6.3 `put`'s result. §4.5a item 1a | **yes:** `CarriedResponse` (modeled from the draft before the fold; the folded §3.3 is its rule, punctuation aside) and its `SessionKeyBug` control, which becomes 0.8.4.18's superseded text. Read, nothing moves: `CarriedRequest` (target is `audience`), `Withdrawal` and `RefusalOrder` (renew per end). Not modeled: `validate`, `put`'s result |
| 0.8.4.20 — core `-C` rows 57–70 (NTS 4.17) | §6.8 row 3 and §6.2: the peer's own act ends at the dispatch the peer makes; a sub-dispatch beneath it is §5.2 state (b); *Peer-level writes* is the peer's own code only. §6.3/§6.1: the serve bound is matched by `grants_allow`, never type-tested. §6.2: the capability handler's path check reads the sub-dispatch's authority. §5.10: a propagation bound is a commitment a peer MAY make. §1.5/§5.2/§5.5: an identity naming no `key_type` verifies nothing. §5.2/§5.6: a non-`uint` temporal field is refused at the structural pass. §3.6 `revoke` of `ZERO_HASH`. §3.2 `deliver_token` typed. §1.4 PD-2, §9.5 | **yes:** `AuthoritySelect` (row 3: sub-dispatches can no longer be peer-root, plus a new property, control and witness; the ceiling was never type-tested here), `Revoke` (`RevokeUnboundedBug` is now a conformant peer, verdicts unchanged), `TwoClocks` (already measured `child_ttl` as the text now says). Read, nothing moves: `Malformed`, `Expiry*` (step moves, code and verdict do not), `RequestReach`, `RefusalOrder`, `Multisig*` (refusals only added). Not modeled: `ZERO_HASH`, `deliver_token`, §9.5 |
| 0.8.5 — release cut | `**Version**` line only | no |
