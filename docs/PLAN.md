# PawMate — Build Plan

Source of truth: [design/HANDOFF.md](design/HANDOFF.md), [EXPANSION_PLAN.md](EXPANSION_PLAN.md), and the [Figma board](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-2).
Scope: a demo app with in-memory state (`PawMateRepository` / `InMemoryPawMateStore`) and three switchable demo identities (Maya, Lea, Jonas), plus community NPC host Clara for richer discovery/events. There is no backend and no real authentication.

## Workflow

- `main` is always runnable (`flutter analyze`, `flutter test`, `flutter build web`).
- Feature work runs on dedicated branches / isolated Orca child worktrees per milestone wave.
- Open PRs or fast-forward/merge cleanly into `main` with issue references after tests pass.

## Milestones (build order)

| # | Milestone | Issues | Why this order |
|---|-----------|--------|----------------|
| M1 | Foundation | #1 Theme & shell · #2 Reusable primitives · #3 Domain state & demo data | Every screen depends on these |
| M2 | Discover & Join | #4 01 Discover · #5 02 Shared Walk · #6 03 Dog Playdate | Main guest journey |
| M3 | Hosting | #7 04 Host without dog · #8 05 Create Walk | Creates the walks that M2 lists |
| M4 | My Walks | #9 06 Upcoming · #10 07 Requests · #11 08 History · #12 09 Request Review | Closes the request -> accept loop |
| M5 | Memories | #13 10 Paw Memories · #14 11 Add Memory | Needs History (08) |
| M6 | Profile & Dogs | #15–#21 Screens 12–18 (Profile, Edit, Public, Add/Edit/Remove Dog, Switcher) | Dog removal touches every earlier flow |
| M7 | Core QA | #22 Core end-to-end acceptance checks | Verifies all 18 Figma screens |
| M8 | Interactive PawMap | #24 Aachen PawMap tab, Dog-Friendly Spots layer & Map Pin Picker | Visual spatial discovery across Aachen |
| M9 | Events & Babysitting | #25 Community Dog Gatherings · #26 PawSit Babysitting, Handover Checklist & Live Check-Ins | Addresses post-concept community & care feedback |
| M10 | Nice-to-Haves & Full QA | #27 Study Break Match · #28 PawTrust Badges & Meetup Chat · #29 PawDex & Sunshine Shuffle · #30 Expanded E2E QA | Completes optimism enhancements & full verification |
| — | Backlog | #23 Production integration (backend persistence, auth, real GPS) | Out of scope for Lab 5 demo |

## Labels

`foundation` · `screen` · `qa` · `backlog` · `enhancement`. Area labels: `area:discover`, `area:map`, `area:host`, `area:events`, `area:babysitting`, `area:my-walks`, `area:memories`, `area:profile`.
