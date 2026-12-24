# Program verification — the landscape, the choices, and where this work sits

*Written 2026-12-21. Statements about third-party tools are dated: they describe each tool as its
own documentation described it on that day, and tools in this field move fast. Statements about
this repository's results do not restate any figure; each figure is owned by the gate that derives
it (see `docs/FINAL-ASSURANCE-SUMMARY.md`).*

This document answers a question that anyone building a protocol with formal methods eventually
asks, and that we asked ourselves:

> **Why isn't the specification itself written in a formal language? Why isn't it defined so
> precisely that it compiles to a working peer? And what would the newer verification languages
> — Dafny, Rattle, and the rest — actually give us?**

The short answer: there is no single formal artifact that covers a distributed, adversarial
protocol end to end. Every project that has gone furthest toward "fully formal" ended up with
**several formal artifacts, each answering a different question, with seams between them** — and
the seams are where the real work and the real risk are. What follows is the map we used to reach
that answer: what "verified" can mean, which tools answer which question, how other projects
composed them, what goes wrong, and which directions we think are worth taking next.

It is reference material and a record of reasoning, not a commitment. The directions in §8 are
candidates; none is scheduled.

---

## 1. "Verified" means five different things

A claim that something is "formally verified" is a claim about one layer. These are the layers
that matter for a networked protocol:

| layer | the question | the typical tool | what it cannot see |
|---|---|---|---|
| **L1 — design under concurrency** | can any interleaving of honest participants reach a bad state, or fail to make progress? | model checkers: TLA+ (TLC, Apalache), Spin, P, Ivy, Quint | attackers; the code |
| **L2 — design under attack** | can an active network attacker forge, replay, escalate or confuse? | symbolic protocol provers: Tamarin, ProVerif | interleavings of honest state; the code; real cryptography |
| **L3 — a function is correct** | does this function compute what its contract says, for every input? | program verifiers: Dafny, Verus, Lean, F*, Gobra, Rattle | the other participants; the network |
| **L4 — the program that runs is the one that was proved** | does the binary implement the verified source? | verified compilers and backends: CompCert, CakeML, Rattle's backend | everything above the source |
| **L5 — the seams** | does the model say what the prose says? does the code do what the model says? | **mostly nothing** — review, differential testing, trace validation | — |

The first four layers have mature tools. **The fifth does not**, and it is the one that decides
whether the other four mean anything. A green proof on L1 says nothing about the protocol if the
model misread the specification; a proved function on L3 says nothing about the protocol if the
function's contract misread it.

## 2. The tools, by the question each answers

### Design-level (L1, L2)

- **TLA+** with **TLC** (explicit-state, bounded) and **Apalache** (SMT, including inductive
  invariants that hold at every size). The industry default for distributed-system designs.
  **Quint** is a modern syntax over the same logic, with tooling that generates test traces from
  a model. **P** models systems as communicating state machines and, in industrial use, has been
  paired with a checker that matches production logs against the model.
- **Tamarin** and **ProVerif** model an attacker who controls the network (the Dolev-Yao model)
  and prove secrecy, authentication and authorization properties symbolically. Cryptography is
  treated as perfect.

These are what this repository uses. They verify a **model of the design**, never the code.

### Program-level (L3, L4)

- **Dafny.** A programming language with contracts (`requires`, `ensures`, loop invariants)
  checked automatically by an SMT solver (Z3, via the Boogie intermediate language). It
  **compiles to C#, Java, JavaScript, Go, Python and Rust**, which makes it the nearest thing to
  "write it once, proved, and get a peer in several languages." Mature, widely used in industry,
  and the most-studied target for LLM-written verified code: recent work reports high
  automatic-proof success on standard Dafny benchmarks. Costs: the SMT solver, the translation
  and each compiler backend are trusted; generated code is not idiomatic and carries a runtime
  library; SMT-based proofs can be **brittle**, verifying or timing out after an unrelated edit.
- **Lean 4.** An interactive proof assistant that is also a general-purpose programming language
  compiled to C. Proofs are checked by a small kernel, so the trusted base is small; automation
  helps, but larger proofs are written, not found. One language for the definition, the program
  and the theorem — which is what makes "the theorem is about the code that runs" natural.
  **Rocq** (formerly Coq) and **Isabelle/HOL** are the older peers in this family; seL4 and
  CompCert are their flagship results.
- **F\*** and the **Project Everest** tool chain: a proof-oriented language whose low-level subset
  extracts to C. Produced verified cryptography (HACL\*) shipped in mainstream software, and
  **EverParse**, which generates verified parsers and serializers from a format description —
  including work on CBOR and CDDL. Directly relevant to any protocol with a canonical binary
  encoding; we have not evaluated it.
- **Language-specific verifiers for existing code**: **Verus**, **Creusot**, **Kani** (bounded) and
  **Aeneas** (Rust to Lean) for Rust; **Gobra** for Go. These verify an implementation in place,
  rather than asking anyone to rewrite it in a verification language.
- **Rattle** (released 2026-12-17 as a research preview). A Rust-like, dependently typed language
  whose contracts are written in **AnTT**, a new dependent type theory and proof assistant; the
  project reports that AnTT checks nearly all of Lean's Mathlib in translation. Its distinctive
  claim is **L4**: proofs are carried through a verified backend to the executable's bytes, against
  a formal model of x86-64 and Linux user space. As of release, by its own README: **not
  maintained, not accepting contributions, not security audited, and not for deployment**; x86-64
  Linux without glibc only; it verifies **a single user-space process**, and lists *"How can it
  scale up to theorems for large distributed systems?"* and liveness as open questions. Its
  threat model names a trusted base that includes the new AnTT kernel and elaborator, the front
  end from source to its intermediate representation, and the machine model itself.

### Specification languages (the "spec that compiles" question)

- **SpecTec** — a domain-specific language in which the WebAssembly specification is authored.
  From one source it generates the human-readable specification, theorem-prover definitions and
  a reference interpreter. The prose survives; it is generated rather than hand-kept.
- **Executable specifications in prose documents** — the Ethereum consensus specification is
  Markdown with Python blocks; the blocks are extracted, run as a reference, and used to generate
  the test vectors client teams implement against.
- **Sail** and Arm's **ASL** — instruction-set architectures written as formal definitions, from
  which emulators and prover definitions are generated.

## 3. How others composed them

No project below used one tool for everything. Each is listed for the shape of its composition.

| project | what was proved | the composition |
|---|---|---|
| **seL4** | a microkernel's C implementation correct against an abstract specification, carried down to the binary | Isabelle/HOL refinement layers; a large, multi-year effort for a single non-distributed system |
| **CompCert** | a C compiler preserves meaning | Rocq; L4 for compilation only |
| **IronFleet** | a Paxos-based replicated state machine and a sharded key-value store, safety *and* liveness, down to the implementation | Dafny, with a TLA-style state-machine specification refined into a protocol layer, refined into code — the closest published precedent for "a distributed protocol proved down to a running peer" |
| **Verdi** | Raft, extracted to a runnable system | Rocq; network semantics as a verified transformer |
| **Project Everest** | TLS components: protocol security, verified cryptography, verified parsing | F\* throughout, extracted to C; protocol proofs and code proofs as separate efforts joined by interfaces |
| **VerifiedSCION** | a next-generation internet router's Go implementation, against a verified protocol model | protocol model proved separately; Gobra verifies the Go code against it |
| **Cedar** (an authorization language) | the authorization semantics and its analyses | a Lean model with proofs; the production Rust implementation is **differentially tested** against the Lean model rather than proved |
| **WebAssembly** | the language's semantics, formally | SpecTec as the single source; prose, prover definitions and interpreter generated from it |
| **Ethereum consensus** | — (executable, not proved) | prose with executable Python; test vectors generated from the executable spec |
| **MongoDB** (published experience report) | conformance of a production replication protocol to its TLA+ model | **trace checking was attempted and judged too costly to retrofit**; model-based test generation succeeded on a smaller component. The lesson: checking code against a model is far cheaper when the code was built to be checked |

Two patterns recur:

1. **Proved model, tested implementation** (Cedar, Ethereum, most TLA+ users). The model is
   proved; implementations are tested against it by generated vectors, differential testing, or
   trace validation. Cheap enough to sustain, and keeps implementations free.
2. **Proved implementation by refinement** (seL4, IronFleet, Verdi, Everest, VerifiedSCION). The
   code is proved to implement the model. Strongest result; costs one to two orders of magnitude
   more, and the code is written in, or shaped for, the verifier.

## 4. Why there is no silver bullet

These are the problems every approach above runs into. None is solved by choosing a better
language.

1. **A formal specification can be formally wrong.** Formalizing does not remove the question
   "does this say what was meant?" — it moves it from prose to formula, where fewer people can
   read it. Current research on LLM-written verified code names the failure directly: a
   specification weak enough to verify while not describing the intended behaviour. The same
   failure exists in hand-written models; it is why this repository requires a falsifying control
   and a non-vacuity witness beside every property.
2. **The trusted base is never empty.** Every tool trusts something: a solver, a kernel, a
   compiler, a machine model, an equational theory of cryptography. A result is only as good as
   its stated trust boundary, and the boundary has to be written down to be checked.
3. **Distribution and liveness defeat most program verifiers.** Program verifiers reason about one
   program. A protocol is several programs, a network and an attacker. Refinement proofs across
   that gap exist (IronFleet, Verdi) but are research-scale efforts.
4. **Proofs are maintained, not written once.** A proof about code breaks when the code changes.
   SMT-based proofs can also break when nothing relevant changed.
5. **One formal source compiled to many peers removes independent evidence.** When several
   independently written implementations agree, that agreement is evidence the specification is
   unambiguous. Peers generated from one source agree because they share it, including its
   mistakes. A generated peer is a reference, not a witness.
6. **Retrofitting is harder than designing for proof.** A program written first and proved later
   resists proof; a program shaped around its theorems — pure functions, explicit state, small
   effectful shell — does not.
7. **Tools are young.** The newest tools carry the newest kernels. A proof checked by a kernel no
   one has read is evidence, not certainty.
8. **AI changes the cost of proofs, not the problem of meaning.** Models now write a large share
   of Dafny and Lean proofs automatically, which makes L3 cheaper every year. It does not help
   L5: an automatically proved theorem about the wrong contract is still about the wrong contract.

## 5. Choosing — the question decides the tool

| if the question is… | reach for… | and accept… |
|---|---|---|
| can honest concurrent participants reach a bad state or stall? | TLA+ (TLC, Apalache), Spin, P | a model, not code; bounds on most checks |
| can an attacker on the network break authorization? | Tamarin, ProVerif | perfect cryptography; a model, not code |
| is this pure function correct for all inputs? | Lean (small trusted base, interactive) or Dafny (automatic, multi-language output) | a contract that has to be right |
| does this existing Rust or Go code meet its contract? | Verus, Kani, Creusot; Gobra | annotation effort inside the codebase |
| is the binary the program that was proved? | a verified compiler or backend (CompCert; Rattle, in preview) | a machine model in the trusted base |
| do running implementations behave as the model says? | trace validation, model-based test generation, differential testing against an executable model | testing-strength evidence, not proof |
| does the model say what the prose says? | independent re-encoding, a second engine, review against verbatim quotes of a frozen text | human judgement remains the final check |

## 6. Where this work sits

The Entity Core Protocol is specified in natural language. Around that text, the ecosystem holds
these formal and semi-formal artifacts:

| layer | artifact | where |
|---|---|---|
| prose (normative) | the protocol, encoding and type-system specifications | `entity-core-protocol` (vendored here, byte-for-byte, in `spec-data/`) |
| L1 | TLA+ models, cross-checked by an independent Spin re-encoding and by Apalache | this repository, `tla/`, `spin/` |
| L2 | Tamarin and ProVerif theories, run in lockstep | this repository, `tamarin/` |
| L3 | a Lean peer with a proof track, whose theorems import the peer's own codec and peer modules, so they are about the code that runs | `entity-core-keystone` |
| L3 | lemmas this repository relies on, in Lean | this repository, `lean/lemmas/` |
| L5 (model↔model) | the assumption ledger: per abstraction in our models, the proposition relied on and what discharges it | `docs/LEAN-SEAM.md` |
| L5 (spec↔model) | verbatim-quote checking against the frozen snapshot, two engines per subject where possible, controls and witnesses | `make quotecheck`, `docs/CORROBORATION.md` |
| testing | conformance vectors and several independently written implementations | the conformance suite; the implementation repositories |

**What is missing**, read against §1:

- **The model↔implementation seam (L5).** Nothing checks that a running peer behaves as the TLA+
  models say. The conformance suite tests implementations against vectors, and the models are
  checked against the text, but the two are not joined.
- **A proof-first peer.** The keystone Lean peer was built as a peer first, with proofs added
  where they could be — and they cover a handful of areas (as read on the date above: float
  encoding, sorting, capabilities, boundaries). That is §4 item 6 exactly: it is the right
  peer to have, and not the peer one would design to carry proofs.
- **An executable reference for the pure parts of the specification.** Encoding rules, capability
  chain checking, caveat arithmetic, scope matching and refusal order are functions. Today each
  exists only as prose and as several independent implementations of it.

### Why the specification stays in prose

We do not propose replacing the prose specification with a formal one, and the reason is
evidence, not preference:

- The prose is tested hard. Independent implementations read it separately, and where they
  diverge the divergence is measured and the text is corrected. Formal modeling reads it again
  and finds what the implementations agreed on but the text does not say: the one genuine
  contradiction this repository found in the specification (`docs/PROPERTIES.md` §D.1) surfaced
  that way.
- A formal specification would replace "do independent authors read this the same way?" with
  "does this formula say what was meant?" (§4 item 1). Both questions need asking; neither tool
  answers the other's.
- The protocol's hardest parts — sessions, concurrency, an active attacker, progress — are the
  parts no single specification language covers (§4 item 3).

What we think *is* worth adopting is the WebAssembly and Ethereum pattern applied to the **pure
parts only**: a formal, executable definition that the prose quotes and the vectors are generated
from, with the prose remaining normative everywhere else.

## 7. What each candidate language would give this project

| language | what it would give | what it would not | fit |
|---|---|---|---|
| **Lean 4** | executable definitions of the pure parts, with theorems about exactly the code that runs; continuity with the existing keystone proof track and our own lemmas | distribution, attackers, liveness | **highest** — already in the trusted base and the build |
| **Dafny** | a proved reference kernel for the pure parts, compiled into Go, Rust and Python, usable directly by implementations or as a differential-testing oracle; strong automation and active AI-assisted tooling | an independent implementation (§4 item 5); distribution; a small trusted base | **worth a spike** — the multi-language output is the thing Lean does not offer |
| **Rattle** | in principle, a peer component proved down to its bytes | anything distributed (its own stated open question); a maintained toolchain | **watch** — revisit if it leaves research preview |
| **F\* / EverParse** | a verified parser and serializer for the canonical encoding | protocol semantics | **worth reading** before building our own encoding proofs |
| **Verus / Kani / Gobra** | proofs about the existing Rust and Go implementations, in place | the design | belongs to the implementation repositories, not here |
| **Quint / P** | model-based test generation and log checking against a model | a stronger design result than TLA+ already gives | as tooling for the model↔implementation seam, not as a replacement |

## 8. Directions — candidates, in order of value for effort

None of these is scheduled, and none is planned before the next release. Each names what it
would close (against §1), roughly what it costs, which repository would own it, and what should
trigger starting it.

1. **Trace validation of implementations against the TLA+ models.** Record a peer's actual message
   and state sequence during conformance runs and have TLC confirm the model admits it. Closes the
   model↔implementation seam (L5) using models that already exist; needs no new language.
   *Owner:* this repository for the checker, the implementations for the trace hooks. *Cost:*
   moderate, front-loaded in trace format and instrumentation (the MongoDB lesson, §3). *Start
   when:* an implementation is willing to emit traces for one subject — the smallest TLA+ module
   is the right first target.
2. **A formal core for the pure parts of the specification.** Executable Lean definitions of
   encoding, capability chain checking, caveat arithmetic, scope matching and refusal order, each
   with the theorems the TLA+ and prover models assume (the assumption ledger names them). The
   prose quotes the definitions; vectors are generated from them. *Owner:* shared — the
   specification's owner decides what is normative; the definitions could live beside the
   keystone proofs. *Cost:* moderate per function; the first one sets the pattern. *Start when:*
   a function's prose is next under revision — the caveat-depth arithmetic, which already has a
   Lean lemma in `lean/lemmas/`, is the natural first one.
3. **A proof-first Lean peer.** A peer designed around its theorems from the start: pure core, the
   §8.2 definitions as its kernel, a thin effectful shell — so that the theorems discharge the
   assumption ledger's open rows directly, instead of being retrofitted. *Owner:* the peer
   generator (`entity-core-keystone`), not this repository; this repository's part is the ledger
   rows it would discharge. *Cost:* large. *Start when:* §8.2 exists for enough functions to form
   a kernel.
4. **A Dafny spike.** Write one function — the same caveat-depth arithmetic — in Dafny, prove it,
   compile it to Go, Rust and Python, and compare: against the Lean lemma (do the two contracts
   agree?), against the implementations (differential testing), and against the effort the Lean
   version took. Answers whether Dafny's multi-language output is worth a second proof language.
   *Owner:* this repository for the spike. *Cost:* small. *Start when:* after the release, at
   will.
5. **Rattle — watch.** Re-read its status if it becomes maintained or its scope reaches
   multi-process systems. Until then, nothing here depends on it.

Directions 1 and 2 are independent and could run in parallel. Direction 3 depends on 2.
Direction 4 is a cheap experiment that informs 2.

## Sources

Third-party facts in this document were checked on 2026-12-21 against these:

- Rattle: [the `anthropics/rattle` repository README](https://github.com/anthropics/rattle);
  coverage in [The Next Web](https://thenextweb.com/news/anthropic-rattle-programming-language-formal-verification)
  and [an analysis of its trust boundary](https://dev.to/huang_stephen/anthropics-rattle-proved-to-the-x86-bytes-but-the-trust-boundary-is-wider-than-the-headline-21dg).
- Dafny and LLM-written proofs: [*Verified but Vacuous*](https://arxiv.org/pdf/2611.05590),
  [AxDafny](https://arxiv.org/html/2606.32007), [LLM-Assisted Verification in Dafny](https://arxiv.org/abs/2611.16886v1),
  [DafnyPro](https://popl26.sigplan.org/details/dafny-2026-papers/12/DafnyPro-LLM-Assisted-Automated-Verification-for-Dafny-Programs),
  [Dafny as a verification-aware intermediate language](https://arxiv.org/pdf/2501.06283).
- The precedents in §3 are well-documented in their own publications: seL4 (SOSP 2009 and later),
  CompCert, IronFleet (SOSP 2015), Verdi (PLDI 2015), Project Everest and EverParse,
  VerifiedSCION, *How We Built Cedar* (FSE 2024), *Bringing the WebAssembly Standard up to Speed
  with SpecTec* (PLDI 2024), the Ethereum consensus-specs repository, and *eXtreme Modelling in
  Practice* (VLDB 2020) for MongoDB. These were not re-read for this document; consult the
  originals before relying on a detail.
