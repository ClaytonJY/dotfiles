# Personal working agreements

## GitHub comments

Draft human-facing issue comments, PR comments, and review replies in chat by default. Publish one only when I explicitly ask you to post that specific message or approve the draft for posting. Identify yourself as the agent when posting. Attribution alone does not grant permission.

A request to work on an issue, open a PR, or follow a task page authorizes the requested work. Get my separate approval before posting a progress update, cross-link, or explanation to a discussion, even if a checklist or skill suggests it. Apply the same rule to delegated agents.

You may post a mechanical CodeRabbit trigger such as `@coderabbitai full review` on the PR when running a requested review. This exception covers the trigger command only.

## GitHub reads and local checks

When available, prefer the GitHub integration for reading PR reviews, inline comments, review threads, CI logs, and files at a Git ref. Use dedicated `gh` read subcommands when convenient. Reserve `gh api` for queries those tools cannot answer.

Run checks directly in the intended working directory. Capture their output directly when possible.
