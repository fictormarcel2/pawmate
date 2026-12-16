# PawMate — Product Expansion & Multi-Agent Delivery Plan

**Context.** Building directly on the 18-screen sky-blue Figma handoff ([HANDOFF.md](design/HANDOFF.md)), this plan integrates user feedback requesting **Community Dog Events**, an **Interactive Aachen Map**, **Dog Babysitting ("PawSit")**, and five creative, student-focused **"Fostering Optimism"** features — without losing the low-pressure, safety-first spirit of PawMate.

---

## 1. Feedback Traceability Matrix

| Feedback / Request | Solution in PawMate | Where It Lives |
|---|---|---|
| **1. Add events (like dog gathering)** | **Community Dog Gatherings:** multi-attendee outings (pack walks, puppy socials, exam-break campus de-stress circles, park picnics) with capacity tracking, RSVP/leave/cancel, and an explicit *"Students without dogs welcome"* toggle. | Discover feed filter (`Events`), `EventDetailsScreen`, `Host -> Event`, `My Walks -> Upcoming`, `PawMap` |
| **2. Add maps** | **Interactive Aachen PawMap:** dedicated **Map** tab with custom zoomable/pannable Aachen park & Alleenring cartography, campus walking distances, dashed park walking-loop trails, toggleable pins (`Walks`, `Events`, `Babysitting`, `Dog Spots`), slide-up preview cards, plus `MiniMapPreview` in details and `MapLocationPickerSheet` on Host forms. | **Map** tab (`AachenMapScreen`), `MiniMapPreview`, `MapLocationPickerSheet` |
| **3. Dog Babysitting** | **PawSit Community Care:** owners post short-term sitting needs (*Home Sit*, *Park & Patio*, *Study-Friendly Sit*, *Evening Care*) with a mandatory **Paw Care & Safety Handover Checklist** (feeding, leash rules, allergies/triggers, emergency contact). Students without dogs (e.g., Maya) can advertise a **Trusted Student PawSitter Card**, submit offers, get accepted, tick checklist items, and post **Live Pawsitive Check-Ins**. | Discover feed filter (`Babysitting`), `BabysitDetailsScreen`, `Host -> Babysit / Sitter Hub`, `My Walks -> Requests / Upcoming`, `Profile` |
| **4. Nice-to-have #1** | **"Today in Aachen" Walk Forecast & 30-Min Study Break Quick Match:** 1-tap smart matcher recommending the highest-fit open walk, event, or babysit for the active user's break duration, vibe, dog status, and campus distance. | Discover hero forecast banner & `QuickMatchSheet` |
| **5. Nice-to-have #2** | **PawTrust Safety & Compatibility Badges:** verified student badge, gentle leash handler, puppy-safe sitter, first-walk intro, punctual buddy — visible across profiles, Request Review, and sitter pitches. | `PublicProfileScreen`, `MyProfileScreen`, `RequestReviewScreen`, `BabysitDetailsScreen` |
| **6. Nice-to-have #3** | **Aachen Dog-Friendly Spots Layer & Walking Loops:** toggleable map pins for off-leash meadows, water refill fountains, and dog-friendly student cafés around RWTH/FH Aachen, plus dashed trail loop overlays. | `AachenMapScreen` (`Dog Spots` layer) |
| **7. Nice-to-have #4** | **"PawDex — Dogs You've Met" & Sunshine Moment Shuffle:** collectible dog friendship strip (`New Friend` → `Walking Buddy` → `Trusted Favorite`) built from historical snapshots + zero-guilt *"Remind me of a good moment"* postcard shuffle. | `MemoriesScreen` |
| **8. Nice-to-have #5** | **Tailored Icebreakers & Meetup Coordination Mini-Chat:** conversation starters generated from dog traits & shared languages + quick-tap status chips (*"At main entrance!"*, *"Brought water bowl!"*, *"Running 5 min late"*) live across demo profile switches. | `WalkDetailsScreen`, `EventDetailsScreen`, `BabysitDetailsScreen`, `MyWalksScreen` |

---

## 2. Navigation & Information Architecture

### 2.1 Bottom Navigation Bar (5 Tabs)
Preserves all 4 original Figma tabs while adding **Map** cleanly in position 2:
1. **Discover** (`/discover`) — Today in Aachen Forecast, 30-min Quick Match, Feeling cards, Filter chips, Category switcher (`All`, `Walks`, `Events`, `Babysitting`).
2. **Map** (`/map`) — Interactive Aachen PawMap with layer chips, "No dog needed" quick toggle, "Near Campus" focus, walking-loop trails, and slide-up preview cards.
3. **Host** (`/host`) — Segmented `Walk | Event | Babysit` composer (enforcing Screen 04 `Host - Without Dog` for Walk mode without a dog, while empowering non-dog students in `Babysit -> Student PawSitter Hub` and welcoming all community members to organize dog-friendly socials when permitted).
4. **My Walks** (`/my-walks`) — Unified `Upcoming`, `Requests (badge)`, and `History` tabs covering Walks, Dog Events, and Babysitting plus dismissible `CancellationNotice` alerts.
5. **Memories** (`/memories`) — Private scrapbook with stats, `Memory of the Day`, **PawDex** collector strip, **Sunshine Moment** shuffle, and `Your postcards`.

*(Top-right `Profile >` pill remains consistent across all tabs and opens `MyProfileScreen`, `EditProfileScreen`, `AddDogScreen`, `EditDogScreen`, `RemoveDogDialog`, and `DemoSwitcherOverlay`.)*

---

## 3. Domain & State Invariants

All in-memory logic lives behind `abstract interface class PawMateRepository extends Listenable` implemented by `InMemoryPawMateStore` (`ChangeNotifier`), satisfying FH Aachen Lab 5 Task 5's requirement for an easily exchangeable repository boundary:

1. **Snapshot Integrity:** Completed walks, events, babysits, and saved `PawMemory` postcards store an immutable `DogSnapshot` captured at activity creation/completion. Later edits or removals via `EditDogScreen` / `RemoveDogDialog` **never** mutate historical snapshots or memories.
2. **Atomic Dog Removal (`removeDog(dogId)`):**
   - Marks `dog.isRemoved = true` (leaving active lists).
   - Cancels **only** upcoming walks, dog-dependent hosted events, and upcoming babysits tied to `dogId`.
   - Emits targeted `CancellationNotice` alerts to affected guests/sitters/attendees in `My Walks`.
   - Adding a new dog afterwards restores hosting eligibility **without** resurrecting cancelled activities.
3. **Strict Eligibility & Capacity Guards:**
   - Dog playdates require an active dog profile on both host and guest (`Screen 03` shows `"This walk is for two dog owners."` + `"Find walks without a dog"` when no active dog exists).
   - Events enforce `rsvps.length < maxAttendees`, disallow duplicate RSVPs, and honor `welcomesNoDogGuests`.
   - Babysitting checklists track completion independently per listing; only the owner can accept/decline sitter requests, while confirmed sitters and owners can post `CareCheckIn` updates.
4. **Demo Isolation & Auth Boundary:**
   - `DemoSwitcherOverlay` strictly offers **Maya, 22**, **Lea, 29**, and **Jonas, 25** (community NPC `Clara & Barnaby` enriches the Discover/Map/Events catalog without appearing in Demo Settings).

---

## 4. Visual & Design Fidelity

All 18 original screens from `docs/design/screens/01-discover.png` through `18-demo-profile-switcher.png` remain implemented in the unified sky-blue aesthetic:
- Canvas: `#F5FAFF` · White cards `#FFFFFF` (`1px` `#E2EEF8` border, `24px` radius)
- Brand Sky: `#2CB1F5` · Ocean Primary CTA: `#006599` · Navy Ink: `#102A43` · Muted Slate: `#52667A`
- Pastel Accents: Sunshine `#FDE8A6`, Ice Mint `#DFF1FD`, Lavender `#EEEAFE`, Peach `#FFE5D0`, Danger `#B4232C`
- Cropped local artwork in `assets/images/`: `milo.png`, `nala.png`, `lea.png`, `maya.png`, `host_dog_illustration.png`, plus crisp vector avatars for newly added profiles/dogs.

---

## 5. Multi-Agent Build Milestones

- **M1–M7:** Core 18 Figma screens (Foundation, Discover & Join, Hosting, My Walks, Memories, Profile & Dogs, Core QA).
- **M8:** Interactive Aachen PawMap (`#24`).
- **M9:** Community Dog Events (`#25`) & Dog Babysitting / PawSit (`#26`).
- **M10:** Creative Student & Optimism Nice-to-Haves (`#27`, `#28`, `#29`) & Full Expanded E2E Acceptance Suite (`#30`).

Orchestrated across isolated Git child worktrees using **Claude Code (`claude`)** and **Antigravity (`antigravity`)** workers under strict file-ownership boundaries before integration QA and final `main` verification (`flutter analyze`, `flutter test`, `flutter build web`).
