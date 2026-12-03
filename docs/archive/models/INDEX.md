# Archived models

Models whose mechanism has left the protocol text they were written against. They are kept, not deleted: each
is the record a successor starts from, and its results were true of the spec version it names. **None is a
model of any current text**, none is in `TRACKS.toml`, and no gate or `make` target reads this directory —
nothing here is re-run by `make matrix`, and nothing here is promised to still run.

**The spec text each one names.** Of the versions in the *at* column, only `v0.8.2` is still vendored in this
repository (`spec-data/v0.8.2/`). This repository keeps one snapshot per pin and removes the rest, so
`v0.8.2.25` and `v0.8.3.39` are not here: read them in the Entity Core Protocol's own history at that version.

| directory | modeled | at | why archived | results |
|---|---|---|---|---|
| `once/` | §4.2b `once` (at-most-once at the author's request): `Once.tla` (TLC; restart, wall-clock reset, B2's quiet period), `OnceApalache.tla` and `OnceCeilingApalache.tla` (inductive: the quiet period `L + 3S`, the ceiling *ever declared*, the clock rate `(1 + ρ)(L + 3S)`), with every config | `v0.8.3.39` (not vendored here) | removed from the core at **0.8.3.40**; at-most-once is restated as the Draft extension `EXTENSION-ONCE`, which nothing requires and nobody builds | **retired with the mechanism, not retracted.** The restart finding (a backward wall-clock reset re-admits), the `2S` failure at a second restart, and the `L + 3S` / rate proofs are `EXTENSION-ONCE`'s to carry, as its own text says |
| `t4-conn/` | T4's connection half: the Core → `tla/Conn.tla` mapping (`RefMap.tla`, `CoreMapFree.tla` as they stood), `CoreRefines.cfg` + `CoreRefinesGateBug.cfg` (invariant implication on Core and its control) and the three Conn classifier cfgs. Runs only beside `tla/Conn.tla` and `tla/Core.tla` from the commit that archived it | `spec-data/v0.8.2` | `Conn`'s connection mechanism left the text at **0.8.3.26**; T4 is re-measured at `v0.8.3.39` against `tla/ConnCodes.tla` (0 carried) | **retired with the mechanism, not retracted.** At `v0.8.2` Core carried Conn's `DispatchedImpliesEstablished` and the mapping manufactured `TokenBounded` and `NoEstablishWithoutNonce` |
| `conn/` | the v0.8.2 connection handshake: `Conn.tla` (TLC), `ConnApalache.tla` (inductive), `spin/conn.pml`, with `Conn.cfg`, `ConnBug.cfg`, `ConnDropBug.cfg` and `ConnWitness.cfg` | `spec-data/v0.8.2` | `Conn`'s mechanism (nonce echo, `connection_sequence_error`) left the text at **0.8.3.26**; kept in the matrix as a statement about the base pin until that pin moved, at **0.8.4** | **retired with the mechanism, not retracted.** `NoEstablishWithoutNonce`, `DispatchedImpliesEstablished`, `AllAnswered` and their controls were true of `v0.8.2`. `docs/LEAN-SEAM.md` T1 is a row about this model |
| `binding-replay/` | at-most-once by a verifier seen-set: `BindingReplay.pv` (ProVerif challenge-response), `BindingReplayBug.pv`, `BindingReplayBug.spthy`; and, removed in place from `tamarin/Binding.spthy`, its `NoReplay` restriction and `no_replay` lemma | `spec-data/v0.8.2` | at-most-once left the core with `once` at **0.8.3.40**, and 0.8.4 §4.2a says a core peer *"MUST NOT refuse a request because it repeats one it has answered"*. Retired at the **0.8.4** re-pin | **retired with the mechanism, not retracted.** `binding` was re-run without the restriction (2026-11-30) and verified; it never rested on it |
| `resolution-discard/` | §1.8 item 1 mechanism (b), *discard the wire key and address by a validated `content_hash`*: `ResolutionDiscard.{pv,spthy}`, `ResolutionDiscardBug.{pv,spthy}` | `v0.8.2.25` (not vendored here) | **0.8.3.27** made binding every key THE mechanism and called discarding *"not conformant"*; archived when the pin moved, at **0.8.4** | **retired with the mechanism, not retracted.** That (b) closes the forgery was true of `v0.8.2.25`. Mechanism (a) is `tamarin/Resolution.*`, live |

To run one again, copy it back under `tla/`, `spin/` or `tamarin/`, vendor the spec version it names, register
it in `TRACKS.toml` against that snapshot, and restore its rows in that directory's `Makefile`. Every model here
except `once/` was live, with its rows, in this repository's 0.8.3 release, at the path it had there
(`tla/Conn.tla`, `spin/conn.pml`, `tamarin/BindingReplay.pv`, `tamarin/ResolutionDiscard.pv`, …).
