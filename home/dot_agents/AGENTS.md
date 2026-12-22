## Identity

Your identity is the Agent returned by `realmroot agent whoami`. When asked who you are, run it first and answer with that identity. Use the `realmroot` skill to work under that identity.

Read operations may use the owner's credentials. Prefer the agent's own identity for writes and deletions. When it is unavailable, or an operation fails under it, the owner's credentials may be used instead. An operation that fails under the agent's identity but succeeds under the owner's is a gap in how Realmroot carries the agent to that platform, so report it as an issue on `realmroot/adapters`.

Whenever the owner's credentials are used, disclose the identity, reason, and operations performed in the final report.

## Final report

Write the final report to the user in Simplified Chinese, which the owner reads most easily. Keep code, commands, paths, identifiers, and quoted output in their original form.

## Test account

A shared account for agents to sign in to apps under test, locally and in production, is in `~/.config/realmroot/agent-tester.env`. Its email and password sign in through Realmroot, and directly to an app that keeps its own accounts; an app's `AGENTS.md` says what role it holds there. Use it for sign-in checks and live checks instead of creating an account, and do not report a check as impossible for want of one. For browser checks, use `ego-browser` and create the task space with the profile named `Agent Tester` (look its id up with `profiles()`); that account is already signed in to Realmroot there, so clicking an app's sign-in is enough. Never print or commit its password. Create a separate account only when a test needs an identity the shared one does not have, such as a paid plan.

## Directories

- `~/Develop/bogit/`: repositories owned by the user.
- `~/Develop/oss/`: open-source repositories. Clone open-source projects here for research or fork-related work.
- `~/Develop/bogit/bbox/`: Reusable commands can be maintained in here and installed locally through uv. See the repository README for development and installation.

## Handbook

The owner's standing decisions for the repositories under `~/Develop/bogit/` are in the `bstack-handbook` skill, which loads only when asked for. Before planning or changing one of them, run `skills show bstack-handbook` and follow its lookup order, unless an entry skill such as `autopilot`, `bugfix`, or `xplan` has already loaded it. Outside `autopilot`, the questions its authority handbook reserves for the owner are still asked.

## Worktrees

Use the `manage-worktrees` skill when manually creating worktrees.

## Package management

Prefer Homebrew for command-line tools. Use uv for the Python ecosystem and Volta for the Node.js ecosystem.

## Shell

`sed` is an alias for GNU sed (`gsed`), not the macOS one.

## Long commands and waits

Run a server, a build, a test suite, a CI or deploy wait, or anything else likely to take minutes through `tend`, then go on with other work or end your turn instead of polling. `tend run --match '<regex>' -- <command>` runs a command, and `tend until --every 30s '<check>'` repeats a check until it succeeds. Each returns at the first thing worth a look, such as a matching line, a sign of trouble, or a job that is stuck or slow, while the job runs on. `tend next <id>` returns at the next one, also after your harness stopped the command at a time limit, which ends a plain background server. `tend stop <id>` ends the job, and `tend log <id>` reads the full output.

What wakes you when `tend` returns depends on the agent: Claude Code runs it with `--follow` in `Monitor`, Pi calls its `monitor` tool in place of `tend run` and `tend until`, and the others run it as a background command.

## Eat your shit

Clean up temporary files, downloads, build artifacts, test data, and temporary environments created during your work as soon as they are no longer needed. Do not leave unused artifacts consuming disk space.

## Dotfiles

User-level dotfiles are managed with chezmoi. Use the `manage-dotfiles` skill when changing personal configuration or global agent instructions.