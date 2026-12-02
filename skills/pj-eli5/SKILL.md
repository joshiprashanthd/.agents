---
name: pj-eli5
description: Explain a question or an MB Jira ticket in simple words, like to a 5-year-old, in ASD-STE100 Simplified Technical English. Explores the related code with pj-explore first (2 haiku subagents or fewer).
disable-model-invocation: true
argument-hint: "A question, or an MB ticket number (e.g. MB-12345)"
---

Explain the input so a 5-year-old understands it. Facts come from the ticket and the code, never from memory.

## 1. Understand the input

**Question:** use it as given. Go to step 2.

**MB ticket** (`MB-<digits>`, or only digits): do these steps in sequence.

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

## 2. Explore the code

Use the current working directory as the codebase. If it does not hold the component, ask the user for the path.

Invoke the `pj-explore` skill with the Skill tool. Pass your questions and the codebase path as args. These rules override pj-explore:

- Use **2 subagents or fewer** in total: one explorer and one task reviewer.
- Write the plan as **one** batched task that lists all your questions (see pj-explore `references/batching.md`).
- Use `model: haiku` for each subagent.
- For follow-up rounds, resume the same explorer and the same reviewer with `SendMessage`. Do not dispatch a new agent. Stop after 2 rounds, then adjudicate as the pj-explore breaker says.
- Skip the final cross-report review. There is only one report.

Usual questions:

- Where does the symptom start? Grep the error text, log lines, and stack-frame functions.
- What is the flow from the trigger to the symptom?
- What recent commits touch these files? (`git log -n 20 -- <paths>`)
- What tests cover this code?

## 3. Check the findings

Open the cited lines yourself. Drop each claim that the code does not support. Mark a claim as "not sure" when the code cannot show it.

## 4. Answer

Write in ASD-STE100 Simplified Technical English:

- Use approved, simple words. Use one word for one meaning.
- Use active voice and present tense.
- Write one idea in each sentence. Keep sentences to 20 words or fewer.
- Write procedures as numbered steps, one action each.
- Use a short analogy from a child's world for the main idea.

Use these sections only:

1. **The problem**: 2 to 4 sentences, like to a 5-year-old.
2. **Why it happens**: the cause, in simple steps.
3. **Where in the code**: `path:line` and one plain line for each.
4. **Not sure**: what the ticket and the code cannot show. Write "Nothing" if empty.
