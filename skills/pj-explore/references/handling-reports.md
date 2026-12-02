# Handling a Report That Isn't DONE

Part of pj-explore.

**DONE_WITH_CONCERNS:** The explorer answered but flagged doubts. Read the concerns before proceeding. If the concerns are about correctness or scope, address them before review. If they're observations (e.g., "this package is tangled"), note them and proceed to review.

**NEEDS_CONTEXT:** The explorer needs information that wasn't provided. Provide the missing context and re-dispatch.

**BLOCKED:** The explorer cannot answer. Assess the blocker:
1. If it's a context problem, provide more context and re-dispatch with the same model
2. If the question requires more reasoning, re-dispatch with a more capable model
3. If the question is too large, break it into smaller tasks (append them to the plan as new `### Task N` headings and ledger it)
4. If the plan itself is wrong, rule on the correction, ledger it, and re-dispatch with the ruling carried in the dispatch
5. If the answer is not in the code at all (design intent, runtime state), record it as an open question for the final findings — not a failure

**Never** ignore an escalation or force the same model to retry without changes. If the explorer said it's stuck, something needs to change.
