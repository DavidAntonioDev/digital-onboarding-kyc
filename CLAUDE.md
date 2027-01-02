# Mini KYC

Proof of concept built by one developer in 5 days.

## Sources of truth
- Decisions: docs/decisions.md. They are final. If a task conflicts with one, stop and tell me.
- Requirements: docs/challenge.pdf (only on my computer, not in git).
- Design: the other files in docs/, once I approve them.

## How we work
- I decide, I review and I commit. Propose first and wait for my approval.
- One task per session. Change only the files that the task names.
- Do not add features, packages, layers or patterns that I did not ask for. Ask first.
- Everything in this repository is in English.
- When you finish, show the command you ran and its real output. If you did not test something, say so.
- Follow .claude/settings.json as established.

## Commands
- Build: dotnet build backend
- Unit tests: dotnet test backend
- Build the website: npm run build --prefix frontend
- I run everything that needs my keys: the API with Azure and MySQL. Give me the command and I paste the output.