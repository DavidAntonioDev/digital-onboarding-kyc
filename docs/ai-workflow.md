# How I used AI

I decide first, Claude Code drafts, and I review every change before I commit it.

| Topic | What I decided first | What Claude drafted | What I changed or rejected, and why | Commits |
| --- | --- | --- | --- | --- |
| Decisions | My own decisions, written before Claude read them | An independent proposal, and a comparison one by one | I kept Angular, .NET and two projects, although Claude first proposed other options. I changed a shared password to rate limiting only (D14) and added the two-table model (D15) | 2649891, 85366b2, 78d3b66 |
| Design | The participants, the main path, the failures, the tables and the four screens | Three diagrams and the mockup | --- | --- |
| Project skeleton | The projects, who depends on whom, and the checks | The empty projects, the env loader and the Dockerfile | I removed unnecessary routing and postponed Swagger to keep the initial setup simple. I used a PowerShell script to load environment variables without adding another dependency. | --- |