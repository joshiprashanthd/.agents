---
name: pj-imprvcmt
description: Write better code comments for the current unstaged and untracked changes only, optionally limited to a file or directory path. Comments explain why, never what. Existing comments stay as they are.
disable-model-invocation: true
argument-hint: "[file or directory path]"
---

Write comments for the new code in the working tree. Change nothing else.

## 1. Find the scope

The argument is an optional file or directory path. Call it `<path>`. If there is no argument, use `.`.

1. If `<path>` does not exist, tell the user. Stop.
2. Run `git diff -- <path>` to get the unstaged changes.
3. Run `git ls-files --others --exclude-standard -- <path>` to get the untracked files.
4. If both are empty, tell the user "No unstaged or untracked changes in `<path>`." Stop.

The scope is the lines that `git diff` adds and all lines of the untracked files. Files outside `<path>`, staged changes, and committed code are out of scope.

## 2. Decide for each new symbol and block

Read the code in scope. Read callers or called code only when you need them to find the reason.

Add a comment only when the code cannot show the reason. Otherwise, skip the comment. Do not change code to remove the need for a comment.

## 3. Rules

1. Write "why", not "what". Do not repeat the code in words.
2. A doc comment on a public (exported) symbol tells the caller what it promises: side effects, errors, edge cases. It does not tell how it works inside.
3. Do not make up a reason. Use the code or the docs. If you are not sure, do not write the comment. Ask the user instead (step 4).
4. Do not copy a constant's value into a comment. Use the constant's name.
5. Keep a comment to 1 or 2 lines.
6. Comments in scope (added lines and untracked files) must follow these rules. Fix or delete each one that breaks them. Do not change, move, or delete any comment outside scope, even if it breaks these rules.
7. Do not put links, MB numbers, or ticket numbers in a comment.
8. Do not write a speed or size number from memory. Write a number only if the code or a test shows it.
9. Tone: plain words. No emojis. No em dashes.
10. Go: a doc comment starts with the name of the symbol, for example `// Fetch returns ...`. Follow the Google Go Style Guide.

## 4. Report

After the edits, tell the user:

1. The number of comments that you added, fixed, and deleted, with `path:line` for each.
2. Questions: one line for each place that needs a comment, but you do not know the reason. Use `path:line  question` format.

Do not stage or commit.
