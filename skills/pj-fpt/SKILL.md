---
name: pj-fpt
description: Explore a codebase with small read-only subagents, then teach it from first principles.
disable-model-invocation: true
argument-hint: "What do you want to understand? (module, flow, or whole repo)"
---

Teach the user a codebase by reducing it to what is **true**, then rebuilding it from there. Facts come from the code you read, never from memory or the README.

Three kinds of element exist in any codebase. Keep these words exact:

- **law**: language or runtime semantics, protocol, data contract, hardware.
- **constraint**: a requirement owned outside the repo (a vendor, a regulation, a deployed consumer).
- **convention**: framework default, naming, layout, habit. A convention can change; a law cannot.

Every claim is **verified** (ran it, a test asserts it, grep found every call site) or **assumed** (you only read it).

## 1. Scope

Take the user's question as given. If it is vague, ask one question: what do they want to be able to do after this? Then fix the **system**: function, module, service, or whole repo, and how deep to go.

**Done when:** one sentence states the goal, and the system boundary is named.

## 2. Map

Dispatch 3 to 6 explorers in one message. Each is the Agent tool with `subagent_type: Explore` and `model: haiku`, holding **one** question and following the `cvm-explore` contract: reply with `path:START-END  reason` lines only. Cover these, one explorer each:

- entry points, and how it builds and runs
- persistent state: schema, files, caches
- outside boundaries: network, queues, third parties, config, env vars, flags, cron
- what it produces: requests answered, rows written, jobs finished
- what tests assert, and what types or validations enforce
- history: hot spots in `git log`, ADRs, comments saying `because`, `workaround`, `HACK`

Citations are claims. Read each cited range yourself before it enters the lesson.

**Done when:** every item you plan to teach traces to lines you read.

## 3. Reduce

Write the **function** in one line: what the system must accomplish, ignoring how it is built. Write its **units of output**. Then list the parts, each with its function stated without file layout or framework idiom.

**Done when:** every part has a function line, and no function line names a framework.

## 4. Sort

Label every part and every design choice in scope: law, constraint, or convention, and verified or assumed. Look outside the repo for **hidden rules**: flags, cron jobs, vendor integrations, deploy config. Test each assumed claim (run it, grep the callers, read `git log`) or keep it labelled assumed.

**Done when:** no element carries fewer than two labels, and every assumed claim is tested or flagged.

## 5. Find the core

List the **invariants**: what must stay true for the system to work. Pick the 3 to 5 flows or modules that drive most behaviour. For each invariant, name the line that enforces it (test, assert, type) and answer: what breaks if it were false?

Scrutinise hardest where being wrong is costly: auth, payments, migrations, concurrency. Name conventions elsewhere as conventions and move on.

**Done when:** each invariant has an enforcing line and a break answer.

## 6. Ask why

Pick 2 or 3 load-bearing choices. Ask why until the chain ends at a law, a constraint, or a recorded decision (ADR, commit, issue). Aim each why at the code, never at the author. A chain that ends at "nobody knows" is a convention of unknown origin: say so.

Honour **Chesterton's fence**: before calling anything needless, find why it exists with `git log -S`, `git blame`, linked issues, and tests.

**Done when:** every chain ends at one of those three endpoints.

## 7. Rebuild

Sketch the smallest system that keeps the invariants. Compare it with the real one. Label each difference **earned** (a constraint or history explains it), **inherited** (a convention), or **incidental** (nothing explains it).

**Done when:** every difference carries a label and the evidence for it.

## 8. Teach

Teach in layers, shortest first: function, laws and constraints, invariants, the rebuild, the differences. Keep the lesson short enough to finish in one sitting, ending in one thing the user can now do.

Before each layer, ask the user to predict (what happens if this value is null? why is this call here?), then reveal the answer from the code. Run a test or command when a prediction can be checked that way. A good explanation predicts the next observation.

Map an unfamiliar module to a structure the user already knows, and state where the mapping breaks. Match on structure (data flow, ownership, failure handling), never on names.

**Done when:** the user has predicted at least three answers and seen each checked against the code.
