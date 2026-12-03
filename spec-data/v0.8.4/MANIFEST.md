# spec-data v0.8.4 — Snapshot Manifest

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
| `ENTITY-CORE-PROTOCOL.md` | 0.8.4 | 771 467 | `79f84bb1b76d3e05dfbba9690b745bda845f9965eab1fa6cb2d9e35157548668` |
| `ENTITY-CBOR-ENCODING.md` | 1.18 | 73 512 | `f9f9d1b15bc61752d7f1f39f8e5ea6379439dc1a42a9dba07b05edc9996da55e` |
| `ENTITY-NATIVE-TYPE-SYSTEM.md` | 4.14 | 127 650 | `8b006781b5662f29dc6b1df45f1a271cbbbdcde618d7a6c6f93b4cfb587dc2b1` |
| `channels/ENTITY-CHANNEL-ECS.md` | 1.2 | 8 964 | `f29db13305b8e3495d5fb85f123cf52bac7367d37ab850f332e6f7b4a1635516` |
| `channels/ENTITY-CHANNEL-PLAIN.md` | 1.5 | 8 662 | `d0413876ff7ff440abdf2559834864aca3b0fbec0a37b0d84b50a827d9230bc4` |
| `channels/ENTITY-CHANNEL-TLS13.md` | 1.3 | 8 148 | `3b2cf07b5215aa664338ce8249a1b71d6f2197e263244a863e4c6075286c1e7f` |

Verify: `make specfreeze` (or `sha256sum spec-data/v0.8.4/*.md`).

## Provenance

| Field | Value |
|---|---|
| Source repo | `entity-core-protocol` (sibling) |
| Source path | `specs/` |
| Vendored | 2026-12-02, by this repo, via `tools/vendor-spec.py vendor --track core` |
| Method | byte-for-byte copy; each copy's SHA-256 recomputed and compared against the source file's own digest before acceptance. 6 of 6 matched. |
| Dependency floor | — |
| Supersedes | 0.8.3.42, the text the release's last fold amended. It was vendored beside this directory under the label `v0.8.4-prefold/` and has since been removed: only released text is kept here, and the protocol's own history carries the earlier text |

**Cited by content, not by commit.** Published history is re-authored at the release boundary,
so a source commit SHA recorded here would resolve to nothing for a reader. The SHA-256 digests
above are the durable identifier and are verifiable by anyone holding either tree.

## What moved from 0.8.3.42

**The version line did not move; the text did.** `0.8.4` was cut, then one more proposal folded into
it before the release was tagged: `PROPOSAL-POST-0.8.3.42-A` (*before establishment, only an
`authenticate` the responder can read is answered*), as its DRAFT 9. The text that bore the number
first is 0.8.3.42 with only its header changed; it is not a version of 0.8.4, and it is no longer
vendored here. This directory is the release text.

| File | What moved | Modeled here? |
|---|---|---|
| `ENTITY-CORE-PROTOCOL.md` 0.8.4 | §4.2 states the pre-establishment rule once: the responder answers one frame, the session's first `authenticate` within the bounds; every other frame, and a `CLOSE` received before it, ends the session with no byte; what is pipelined behind it is judged after it is decided; a refused one is answered, then closed `CLOSE` first, then drained, the drain's ends a closed list, and the session MUST end within a finite declared time from no later than the decision. §4.0 defines *no byte* and adds the unit a binding reads whole to what a binding declares. §4.10(f) is the time to the first `authenticate`; (g) counts through that unit's protection and none of what it carries after the `authenticate`. §3.3, §4.7, §4.10(a)/(d), §4.11, §5.2a, §6.5 and §9 refer to §4.2 instead of restating it | **yes:** `ConnCodes*`, `spin/conncodes.pml`, `RefusalOrder*`, `PreAuthBytes*` (behaviour); `Core`, `Store*`, `spin/store.pml` (quotes only) |
| `channels/ENTITY-CHANNEL-ECS.md` 1.2 | declares the unit it reads whole: each transport message | through `PreAuthBytes`' abstract unit |
| `channels/ENTITY-CHANNEL-PLAIN.md` 1.5 | the same: each transport message, with no protection | through `PreAuthBytes`' abstract unit |
| `channels/ENTITY-CHANNEL-TLS13.md` 1.3 | the same: each TLS record | through `PreAuthBytes`' abstract unit |
| `ENTITY-CBOR-ENCODING.md` 1.18, `ENTITY-NATIVE-TYPE-SYSTEM.md` 4.14 | unchanged | — |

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
