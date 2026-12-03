# spec-data v0.8.4-prefold — Snapshot Manifest

> **This is `0.8.4` before the release's last fold, under its own name.** It was vendored as
> `spec-data/v0.8.4/` on 2026-12-02; `PROPOSAL-POST-0.8.3.42-A` then folded into `0.8.4` without
> the version line moving, so the release text took `spec-data/v0.8.4/` and these bytes moved
> here, unchanged. Every digest below is the one recorded at vendoring, and `make specfreeze`
> still checks it. Results quoted against `v0.8.4` before the move are about these bytes.

**Spec:** `ENTITY-CORE-PROTOCOL.md` **0.8.4**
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
| `ENTITY-CORE-PROTOCOL.md` | 0.8.4 | 770 961 | `583c6994a98b9db05768c0196014c427e8349e00c178589f80a77884bc54b916` |
| `ENTITY-CBOR-ENCODING.md` | 1.18 | 73 512 | `f9f9d1b15bc61752d7f1f39f8e5ea6379439dc1a42a9dba07b05edc9996da55e` |
| `ENTITY-NATIVE-TYPE-SYSTEM.md` | 4.14 | 127 650 | `8b006781b5662f29dc6b1df45f1a271cbbbdcde618d7a6c6f93b4cfb587dc2b1` |
| `channels/ENTITY-CHANNEL-ECS.md` | 1.1 | 8 779 | `314fea309ac1b928749898078d3cd66e02d0a1b678ee9989daf50a9a1920049b` |
| `channels/ENTITY-CHANNEL-PLAIN.md` | 1.4 | 8 529 | `feff1113aeaa6d3f269e10920a5ab0f65f1b69959d3ccec21afa20191cf5597d` |
| `channels/ENTITY-CHANNEL-TLS13.md` | 1.2 | 7 875 | `cb48ee909a9a171ae413245a44cc44ee41d9bea39d5c3f2f3861b29d70245e9c` |

Verify: `make specfreeze` (or `sha256sum spec-data/v0.8.4/*.md`).

## Provenance

| Field | Value |
|---|---|
| Source repo | `entity-core-protocol` (sibling) |
| Source path | `specs/` |
| Vendored | 2026-12-02, by this repo, via `tools/vendor-spec.py vendor --track core` |
| Method | byte-for-byte copy; each copy's SHA-256 recomputed and compared against the source file's own digest before acceptance. 6 of 6 matched. |
| Dependency floor | — |
| Supersedes | nothing — prior snapshots stay in place as point-in-time pins |

**Cited by content, not by commit.** Published history is re-authored at the release boundary,
so a source commit SHA recorded here would resolve to nothing for a reader. The SHA-256 digests
above are the durable identifier and are verifiable by anyone holding either tree.

## What moved from `v0.8.3.41`

**`0.8.4` is the `0.8.3.42` text under the release number.** The `.42` fold took three drafts (`-41-A`,
`-41-B`, `-41-C`: the zero hash and `expected_hash`, a request's chain read from what it carries, the
pre-establishment boundary, the grantee and temporal tests, caveat typing, `revoke`/`configure`
authorized on the path they write, the dial bound). The release cut changed the version line only.
Read section by section against every model citing a changed section (35 of the 52 cited); the
per-model verdicts are in the sign-off record.

| File | What moved | Modeled here? |
|---|---|---|
| `ENTITY-CORE-PROTOCOL.md` 0.8.4 | ~715 changed lines over §1.2–§1.11, §3.1–§3.13, §4.0a–§4.11, §5.1–§5.10, §6.1–§6.13, §7.1–§7.3, §9.0–§9.5a; much of it provenance removed | **yes.** Behaviour moved in two subjects: §4.2/§4.11's size / depth / unreadable carve-out before establishment (`ConnCodes*`, `spin/conncodes.pml`, `RefusalOrder*`). Scope claims corrected in `Expiry*`, `Revoke*`, `Store*`, `AuthoritySelect*`, `Authority`, `RevokeChain*`, `PreAuthBytes*`, `Bounds`, `ConnCodes`. Quotes re-transcribed elsewhere; `make quotecheck` checks every verbatim one |
| `ENTITY-CBOR-ENCODING.md` 1.18 | §5.3: `included` is absent when it would be null or empty, mirroring core §3.1; the rest is provenance removed | only through core §3.1: a null `included` joins `ConnCodes`' abstract `wrapper` cause, whose code and order do not move |
| `ENTITY-NATIVE-TYPE-SYSTEM.md` 4.14 | §2.4: null on an optional field MUST read as absent except where the field says otherwise, and a zero value is present; §10.9.3: `limit: 0` returns no entries | no model cites it |
| `channels/ENTITY-CHANNEL-ECS.md` 1.1 | unchanged | — |
| `channels/ENTITY-CHANNEL-PLAIN.md` 1.4 | §4 rule 4 records `parameters.channel` only where `system/connection` records are kept; §7 adds how the dial and in-transit drives are reached. §1–§3 byte-unchanged | no: `PlainSession*` and `CrossBinding*` quote §1–§3 only |
| `channels/ENTITY-CHANNEL-TLS13.md` 1.2 | the key-exchange group is `X25519MLKEM768` and no other | no model has `tls13` |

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
