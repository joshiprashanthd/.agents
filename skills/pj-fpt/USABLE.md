# USABLE: first-principles material for `pj-fpt`

Research bank behind `SKILL.md`. Read it to revise the skill. The skill does not load it at run time.

Tags: **USED** = already in `SKILL.md`. **MAYBE** = worth adding if the skill needs it. **SKIP** = read, judged not useful here.

## Sources read

| Source | Read | Note |
|---|---|---|
| [James Clear](https://jamesclear.com/first-principles) | full | function vs form, recombination |
| [Farnam Street, first principles](https://fs.blog/first-principles/) | full | Socratic steps, Five Whys, law vs shared belief |
| [Farnam Street, Musk framework](https://fs.blog/elon-musk-framework-thinking) | full | thin; analogy vs physics mode switch |
| [swyx](https://swyx.io/first-principles-approach) | full | axioms, units of output, napkin math, "From Scratch" |
| [Sahil Bloom](https://sahilbloom.substack.com/p/first-principles-thinking) | full | four Socratic questions; analogy is fine when speed matters |
| [Jason Yang](https://jasonyang.substack.com/p/first-principle-thinking) | full | real vs inherited constraints; non-negotiables vs variables |
| [Michael Burnett](https://michaelburnett3.substack.com/p/thinking-in-first-principles) | full | barbell rule; "that's just how it works" trigger |
| [Charley Johnson](https://untangled.substack.com/p/the-problem-with-elon-musks-first) | full | critique: "fundamental truths" are situated |
| [Lenny's Newsletter](https://www.lennysnewsletter.com/p/first-principles-thinking) | partial | paywalled after example 3; go to the source |
| [The Daily Wick](https://buttondown.com/rahulkarda/archive/what-first-principles-actually-mean/) | full | footer says drafted with AI; verify before citing |
| [LessWrong, kitten cavoodle](https://www.lesswrong.com/posts/KycyoSFrYnRNm9CNP/the-whole-kitten-cavoodle) | full | critique: common sense hides reasons; analogy as translation |
| [LessWrong, argument for analogies](https://www.lesswrong.com/posts/XcjKmpgtu2ijPToiz/an-argument-for-analogies-polymaths-1-3-1) | full | part 1 of a series; part 2 (pitfalls) unread |
| [Shortform, things to keep in mind](https://www.shortform.com/blog/reasoning-from-first-principles-2/) | partial | paywalled excerpt of *Super Thinking* |
| [Commoncog, how FPT fails](https://commoncog.com/blog/how-first-principles-thinking-fails/) | full | found via swyx's links; the best critique |
| [Neil Kakkar, framework](https://neilkakkar.com/A-framework-for-First-Principles-Thinking.html) | full | found via swyx's links; system boundary, quake questions |

## Usable techniques

### Decompose to function

- **USED** Optimize the function, ignore the form. Ask "what is this trying to accomplish?" before "how is it built?" (Clear).
- **USED** Parts list: each part gets its function, stated without file layout or framework idiom (Clear, Boyd's motorboat).
- **USED** Units of output: what does each module actually produce (requests, rows, jobs, emails)? (swyx, "driver miles and room nights").
- **USED** Define the system boundary first: function, module, service or deployed system. Resolution question: how deep must you look for this question? (Kakkar).
- **MAYBE** Recombination: borrow a part from an unrelated domain (Gutenberg's wine press). Useful only for design tasks, not for understanding.

### Sort what is true from what is believed

- **USED** Law vs constraint vs convention. Laws: language and runtime semantics, protocols, hardware. Constraints: requirements owned outside the repo. Conventions: naming, layout, framework defaults, habit. "Everything that is not a law of nature is just a shared belief" (Parrish); "which constraints are real and which are inherited?" (Yang); "is it a physical or logical constraint, not just a convention or a story?" (Daily Wick).
- **USED** Non-negotiables vs variables (Yang's croissant): invariants the system must keep, and tunables that may change.
- **USED** Label every claim verified or assumed. Verified means a test, a run, or a call-site grep. Assumed claims get tested or flagged (swyx, Shortform, Commoncog).
- **USED** Hidden rules of the game: feature flags, cron jobs, vendor integrations, config outside the repo. Commoncog's Vietnam example: sound reasoning, every theory wrong, because a government grant list sat outside the reasoning. Kakkar: find the rules the code assumes but never states.

### Question banks

- **USED** Why chain: Five Whys that stops at a law, a constraint, or a recorded decision (Parrish). Parrish warns it drags and turns people defensive, so aim the questions at the code, not at people.
- **USED** Quake questions (Kakkar): "What breaks if this value is always null?" "Why is this called at all?" Each answer shows whether a base assumption holds.
- **USED** "What would have to be true for this to be false?" (Daily Wick), and "What if the opposite were true?" (Parrish, Burnett).
- **MAYBE** Full Socratic six: clarify, challenge assumptions, look for evidence, consider alternatives, examine consequences, question the original question (Parrish). The skill uses a shorter set.
- **MAYBE** "Where is the pain, and does it need to be there?" (Brockman via Lenny). Good for design-review mode.
- **MAYBE** Meadows' leverage points as a checklist for where a change has most effect (swyx).

### Verify against reality

- **USED** Judge an explanation by whether it predicts the next observation: a test result, a log line, a benchmark (Commoncog: "it should produce effective action").
- **USED** Go to the source: read and run the code path instead of trusting the README or a person's account (Lenny, Omojola).
- **USED** Check abstraction level. Explaining a service by its class names, or a loop by its bytecode, can be the wrong level (Commoncog).
- **MAYBE** Napkin math to bound a hot path: I/O, network hops, allocations (swyx, Clear and Parrish's rocket and battery costing). See `sirupsen/napkin-math` below.
- **MAYBE** Re-list every conclusion that depended on a base assumption once that assumption falls (Kakkar).

### Know when to stop and when to use analogy

- **USED** Barbell: question deeply where being wrong is costly (auth, payments, migrations, concurrency); accept conventions elsewhere and name them as conventions (Burnett, Daily Wick, Sahil Bloom).
- **USED** Chesterton's fence: before calling a convention needless, find why it exists. Use git history, blame, issues, tests (LessWrong "common sense hides its reasons"; Daily Wick "conventions encode hard-won knowledge"; Brockman "become expert in how things were done").
- **USED** Analogy as teaching tool: map an unfamiliar module to a structure the learner already knows, then state where the mapping breaks. Match on structure (data flow, ownership, failure handling), not on names (LessWrong).
- **USED** Rebuild from scratch: the smallest system that keeps the invariants, then compare it with the real one (swyx "Build Your Own X"; Yang "starting from zero").
- **MAYBE** Warn against reverse-engineered first principles: working backward from a rewrite you already wanted (Daily Wick, "sophisticated self-deception").

### Teaching moves

- **USED** Learner predicts before the agent reveals; the code then confirms or corrects (negative-feedback step from the Musk piece; retrieval practice from `mp-teach`).
- **USED** Frame check: git blame shows who decided and when. A design records its authors' context (Johnson, Haraway: "all knowledge is knowledge from somewhere").
- **USED** Fundamentals first (data flow, build and run) before details (Clear).
- **MAYBE** Costing each subsystem by size, complexity or risk, like the battery-pack example (Parrish).

## Worth exploring later (not read)

- [fpt.guide](https://fpt.guide/): linked by swyx.
- [sirupsen/napkin-math](https://github.com/sirupsen/napkin-math): latency and throughput numbers for estimates.
- [boringtechnology.club](http://boringtechnology.club/#23): when to accept the conventional choice.
- [Wait But Why, "The Cook and the Chef"](https://waitbutwhy.com/2015/11/the-cook-and-the-chef-musks-secret-sauce.html): reasoning vs analogy, long form.
- [Farnam Street, Musk's "the algorithm"](https://fs.blog/elon-musk-the-algorithm/): question, delete, simplify.
- Commoncog: "Seek Ideas at the Right Level of Abstraction", "Reality Without Frameworks".
- LessWrong "polymaths" series, part 2 (pitfalls of analogy).
- *Super Thinking* (Weinberg, McCann), the source of the Shortform excerpt.

## Source quality notes

- The "rocket materials are 2% of price" and "$80/kWh vs $600/kWh" figures appear with no source in most pieces. The skill does not repeat them.
- The Daily Wick says it was drafted with AI. Its ideas match the other sources, so they stay; its numbers do not.
- Lenny and Shortform are partial. Their paywalled parts may hold more.
- The critiques (Commoncog, Johnson, both LessWrong posts) are why the skill pairs decomposition with verification, Chesterton's fence and analogy.

## SKIP

- Musk, SpaceX and Tesla stories as method: the method is what matters, the biography does not transfer.
- Personal-productivity examples (sleep, nutrition, school grades, time audits).
- Descartes, Cartesian doubt and flat-earth framing: no usable step for code.
- Johnson's call for sociologists and anthropologists as co-reviewers: right for social systems, off target for reading a codebase. Only the "whose standpoint" idea is kept.
