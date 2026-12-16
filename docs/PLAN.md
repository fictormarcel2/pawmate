# PawMate — Build Plan

Source of truth: [design/HANDOFF.md](design/HANDOFF.md) and the [Figma board](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-2).
Scope: a demo app with in-memory state and three demo identities (Maya, Lea, Jonas). There is no backend and no real authentication.

## Workflow

- `main` is always runnable.
- One branch per issue: `feat/<issue#>-<slug>`, e.g. `feat/1-theme-shell`.
- Open a PR into `main` with `Closes #<issue#>` and merge after `flutter analyze` and `flutter test` pass.

## Milestones (build order)

| # | Milestone | Issues | Why this order |
|---|-----------|--------|----------------|
| M1 | Foundation | Theme & shell · Reusable primitives · Domain state & demo data | Every screen depends on these |
| M2 | Discover & Join | 01 Discover · 02 Shared Walk · 03 Dog Playdate | Main guest journey |
| M3 | Hosting | 04 Host without dog · 05 Create Walk | Creates the walks that M2 lists |
| M4 | My Walks | 06 Upcoming · 07 Requests · 08 History · 09 Request Review | Closes the request → accept loop |
| M5 | Memories | 10 Paw Memories · 11 Add Memory | Needs History (08) |
| M6 | Profile & Dogs | 12 My Profile · 13 Edit Profile · 14 Public Profile · 15 Add Dog · 16 Edit Dog · 17 Remove Dog · 18 Demo Switcher | Dog removal touches every earlier flow |
| M7 | QA & Submission | End-to-end acceptance checks | Final pass before submission |
| — | Backlog | Production integration | Out of scope for the demo |

## Labels

`foundation` · `screen` · `qa` · `backlog`. Area labels: `area:discover`, `area:host`, `area:my-walks`, `area:memories`, `area:profile`.
