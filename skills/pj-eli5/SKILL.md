---
name: pj-eli5
description: Explain a question, an MB Jira ticket, or the current uncommitted diff in simple words, like to a 5-year-old, in ASD-STE100 Simplified Technical English. Finds the related code with 1 or 2 haiku cvm-explore subagents first.
disable-model-invocation: true
argument-hint: "A question, an MB ticket number (e.g. MB-12345), or \"diff\""
---

Explain the input so a 5-year-old understands it. Facts come from the ticket, the diff and the code, never from memory.

## 1. Understand the input

Find the input type. Then do only the steps for that type.

- **MB ticket**: `MB-<digits>`, or only digits.
- **Diff**: `diff`, `current diff`, or `changes`.
- **Question**: all other input.

### Question

1. Write down the question in one line.
2. Make 2 to 4 questions for the code. Example: "Where does `<X>` start?"

### MB ticket

Do these steps in sequence.

1. Get the ticket with the Atlassian MCP `getJiraIssue` (key `MB-<digits>`). If you cannot get it, ask the user to paste it. Stop until they do.
2. Get the comments with `listJiraIssueComments`.
3. Write down these items, each in one line:
   - **Symptom**: what the user sees.
   - **Expected**: what must happen.
   - **Actual**: what happens.
   - **Trigger**: steps, workload, or conditions that cause it.
   - **Evidence**: error text, log lines, stack frames, function names.
   - **Where**: component, affected version, fixed version.
   - **State**: status, resolution, linked tickets, linked fix (Gerrit/GitHub) if any.
4. Read the latest comments last. They often change the cause.
5. Make 2 to 4 questions for the code from steps 3 and 4. Example: "Where is the error text `<X>` raised?"

### Diff

1. Run `git status --short` and `git diff HEAD`. This shows staged and unstaged changes.
2. Read each untracked file from `git status`. It is new code.
3. If there are no changes, tell the user. Stop.
4. Write down each changed function or type, and what changed, in one line.
5. Make 2 to 4 questions for the code. Usual questions:
   - Who calls the changed functions?
   - What did the old code do on this path?
   - What tests cover the changed code?

## 2. Explore the code

Use the current working directory as the codebase. If it does not hold the component, ask the user for the path.

Dispatch **1 or 2** explorers in **one** message. Never more than 2. Each is the Agent tool with `subagent_type: Explore` and `model: haiku`. Split your questions from step 1 between them. Start each prompt with the full text of `~/.claude/skills/cvm-explore/SKILL.md` below its frontmatter, then add the codebase path and the questions. Each explorer replies with `path:START-END  reason` lines only.

## 3. Compile and check

1. Read only the cited line ranges. Follow a call one step further only when the answer needs it.
2. Run `git log -n 20 --oneline -- <cited paths>` to find recent changes.
3. Drop each claim that the code does not support. Mark a claim as "not sure" when the code cannot show it.

If the citations cover more than about 10 files, keep only the files on the main path. List the rest under **Not sure**.

## 4. Answer

Write in ASD-STE100 Simplified Technical English:

- Use approved, simple words. Use one word for one meaning.
- Use active voice and present tense.
- Write one idea in each sentence. Keep sentences to 20 words or fewer.
- Write procedures as numbered steps, one action each.
- Use a short analogy from a child's world for the main idea.

Use only the sections for the input type.

### Question

1. **The answer**: 2 to 4 sentences, like to a 5-year-old.
2. **How it works**: the flow, in simple steps.
3. **Where in the code**: `path:line` and one plain line for each.
4. **Not sure**: what the code cannot show. Write "Nothing" if empty.

### MB ticket

1. **The problem**: 2 to 4 sentences, like to a 5-year-old.
2. **Why it happens**: the cause, in simple steps.
3. **Where in the code**: `path:line` and one plain line for each.
4. **Not sure**: what the ticket and the code cannot show. Write "Nothing" if empty.
5. **Minimal Fix**: what could solve the problem with the minimum number of code changes.
6. **Tests**: possible tests for the minimal fix.

### Diff

1. **What changed**: 2 to 4 sentences, like to a 5-year-old.
2. **Before and after**: what the code did before, and what it does now, in simple steps.
3. **Where in the code**: `path:line` and one plain line for each change.
4. **Risks**: callers or paths that the change can break. Write "Nothing" if empty.
5. **Not sure**: what the diff and the code cannot show. Write "Nothing" if empty.
6. **Tests**: tests that cover the change, and tests that are missing.
