# Final Decision — PawMate
**FH Aachen · Introduction to App-Development · Milestone 5 · Fostering Optimism**

**Chosen idea.** PawMate connects dog owners in Aachen with people who would like to join them for a short walk. A student who misses their dog back home can come alone. Two owners can arrange a playdate by bringing their dogs. Each invitation is for one guest, and the host stays with their dog throughout.

Imagine moving to Aachen for university. You miss your dog, your flat does not allow pets, and you have half an hour between lectures. You see “Milo and Lea · Westpark · 16:00 · 25 minutes · Come without a dog.” You know who will be there, how long it takes and what to talk about. Once Lea accepts, you have something specific to look forward to.

## Task 1 — How we chose the idea

We first combined CourseCapsule and Oops Museum into PassItOn. We reconsidered because it followed the knowledge-sharing example in the brief closely. We shortlisted PawMate and Bloom and agreed on PawMate. Our earlier academic brainstorm is preserved in the first table of Task1_App_Idea.md. Its earlier final decision is superseded by this document.

We compared our options using five questions.

| Criterion | Why PawMate fits |
|---|---|
| Optimism | Can someone picture a positive experience, take a small step towards it and recall it later? A confirmed walk and a private memory give us concrete examples to test. |
| Feasibility | Can four people demonstrate both sides? One device, three fictional profiles, public meeting points and local data let us simulate the exchange. |
| Testability | Students can try joining between lectures. Owners can judge whether an invitation gives enough information to accept a guest. No real meetup is required. |
| Focus | The guest wants an easy way to join. The owner wants company while retaining control over the invitation. |
| Originality | A person without a dog can participate. People choose an actual plan with a time and place, while the dog gives them a natural way to start talking. |

### Why we set the alternatives aside

- **PassItOn (Fictor).** Practical and easy to test. We wanted to explore a social experience beyond studying and the example in the assignment.
- **Bloom (Garrie).** Turns small achievements into plant growth. PawMate adds an invitation from another person. We keep the idea of collecting small moments.
- **Personalized Motivational Quotes (Garrie).** Difficult to match open-ended problems to useful quotes. We borrow personalization through a simple choice of walk.
- **Auto-Planner (Tim).** Calendar import and automatic scheduling would take time away from testing the main experience. We keep the emphasis on realistic time commitments and a guilt-free tone.
- **Sidequestmaxxing (Egif).** We narrow the open-ended challenges to one activity and borrow the reflection step. Meeting strangers remains a concern for PawMate too. We simulate meetings with fictional people, and real deployment would require further safety work.
- **Dream Life Dashboard, Builder’s Struggle Journal and Doomscroll Tracker (Egif).** These explore future goals, project setbacks and screen habits. We preferred a shared activity we could demonstrate from two perspectives.

Our original pet dating idea also changed. A match between two dogs would exclude students who left pets at home. We therefore offer two invitation types on the same screen.

## Task 2 — Who uses PawMate?

| Group | Context | Primary goal |
|---|---|---|
| Students and newcomers without dogs (primary) | Between classes, after a long study session or alone on a weekend. They may miss a pet or feel awkward starting conversations. | Find a short, clearly described outing they can join alone and know when the host has agreed. |
| Local dog owners (secondary) | Already planning a walk. They may want human company or another owner with a dog. | Set expectations, review the guest and decide who joins without giving up responsibility for their dog. |

An owner can also be a guest on a playdate. Dogs are potential beneficiaries, and their owners decide whether the meeting suits them. Pet sitting, dog lending, breeding, romantic dating and paid dog walking fall outside the concept.

### How the app fosters optimism

1. **Anticipation.** “Tomorrow at 16:00 with Milo” gives a student a specific future event to look forward to.
2. **Agency.** A student can take one manageable action today, even with only 30 minutes free.
3. **Belonging.** “Come without a dog” makes the invitation explicit. A quiet walk gives people a way to meet without pressure to keep talking.
4. **Reflection.** After a walk, each participant can privately save one thing they remember. A neutral day is fine, and skipping is always possible.
5. **Reciprocity.** A student gets time with a dog and an owner gets company on a walk they already planned.

These are design hypotheses. Usability tests can tell us whether the invitation feels approachable and gives people something to anticipate. They cannot establish a lasting change in optimism.

## Task 3 — First prototypes and evaluation

Use PawMate_Sketches.pdf as a paper prototype. Start with the first panel and reveal only the screen requested. The sketches and Flutter demo are initial drafts. No feedback from participants has been collected yet.

| Design decision | Reason | What to observe |
|---|---|---|
| Show a timed invitation alongside the dog | A cute profile alone leaves availability unclear. | Can a guest find a walk that fits a 30-minute break? |
| Separate “Come without a dog” and “Bring your dog” | A student may assume ownership is required. | Can both guests choose correctly without instruction? |
| Show Pending before Confirmed | A request needs the owner's approval. | Does a student know whether to leave for the park? |
| Offer a private, optional memory | Forced positive ratings could pressure users. | Do participants understand who can see the note and how to skip it? |

**Planned sample.** Three students without dogs and two dog owners. Obtain permission for anonymous notes. Use fictional information and avoid arranging any real meeting.

**Prompts for students**
1. You have 30 minutes tomorrow and no dog. Find a suitable outing and ask to join.
2. Would you head to the park yet? Show where you would check the answer.
3. Imagine the host has accepted. Find the meeting point. Now imagine you can no longer go.
4. Imagine yesterday’s walk has ended. Save a detail you remember. Who can read it?

**Prompts for owners**
1. You and Milo would like another owner with a dog to join tomorrow. Publish an invitation.
2. Review a request. What would you want to know before deciding? Accept it or decline it.
3. What would make you hesitate to use this outside a classroom?

**Debrief.** What, if anything, would you look forward to? Which part felt uncomfortable? What information was missing?

Record success without help, success with help or incomplete, plus the first hesitation. Prioritize misunderstandings about attendance, meeting location and who brings a dog. Retest any changed screen. Keep the original sketch, the revision and the reason in the dossier.

| Participant / role | Task | Outcome and observation | Change and reason | Retest result |
|---|---|---|---|---|
| S1 | | | | |
| S2 | | | | |
| S3 | | | | |
| O1 | | | | |
| O2 | | | | |

## Task 4 — Screen and navigation specification

**Discover / Host / My walks / Memories** are the four main destinations. Details open from a card. Request review and reflection live inside My walks. The demo profile selector represents different people on one device.

| Screen | Content and primary action |
|---|---|
| Discover | Browse upcoming open invitations by dog, owner, area, time, duration and type. Filter by whether you bring a dog and by duration. Clear filters if nothing fits. |
| Walk details | Read the dog's personality, pace, host note and meeting point. Check who is coming and request one place. |
| Host | Select invitation type, public meeting point, date, time, duration and optional note. Preview the dog attached to the active profile and publish. |
| My walks | Review invitations and incoming requests. Guests can withdraw. Owners can accept, decline or cancel. Both participants see confirmed plans and past walks. |
| Reflection | Open a completed walk. Optionally add one memory or leave without writing. |
| Memories | Revisit personal notes with the dog and meeting place. Empty state explains how to add the first memory. |

**Flow 1 — Student joins.** Maya chooses Come without a dog → filters to 30 minutes or less → opens Milo's walk → requests a place → sees Pending. Switch to Lea → My walks → accept Maya. Switch back to Maya → My walks → Confirmed.

**Flow 2 — Owners meet.** Lea opens Host → Bring your dog → chooses a public spot and future time → publishes. Jonas opens the listing with Nala → requests a place. Lea reviews Nala's details and decides. Both owners attend with their own dogs.

**Flow 3 — Remember the walk.** Maya opens My walks → past walk with Milo → adds “Milo carried a stick twice his size” → checks Memories. Lea cannot read Maya's note.

**Recovery paths.** Declining a request or withdrawing it reopens the place before departure. A host cancellation closes the outing for everyone. Past or occupied invitations cannot receive requests. An owner cannot join their own walk. A playdate requires a dog profile. A full or cancelled outing remains visible to the relevant participants in My walks.

**Optional later.** Favorite dogs, repeat a walk, language filters and local reminders. Defer real accounts, chat, maps, live tracking, payments, ratings, shelter integration and automatic matching. A public release would also need a plan for moderation, reporting, identity, privacy and animal welfare. The demo provides no real-world verification.

## Task 5 — Flutter implementation plan

Use one local repository with fictional people, dogs and walks. Screens read through the repository and refresh when actions change the data. A later remote implementation can replace local operations. A real backend would also need authorization and atomic handling of competing requests.

- **Person** — ID, display name and optional dog.
- **Dog** — name, traits and owner-provided information.
- **Walk** — ID, owner, meeting point, start, duration, invitation type, note and cancellation flag.
- **Request** — linked walk, guest and status. Only one active guest per walk for the prototype.
- **Memory** — person, walk and optional private text. One editable note per participant and walk.

**Acceptance checks.** No-dog guests can request a walk without creating a pet. Owners can host and approve. A pending request never appears as confirmed. Cancellation removes an invitation from Discover. A 45-minute walk disappears under the 30-minute filter. Notes stay with the selected profile. Restarting the demo restores sample data.

### Suggested four-person split

| Member | Implementation | Evidence for the dossier |
|---|---|---|
| Fictor | Discover, details and filters | Student test and layout revisions |
| Garrie | Reflection, Memories and empty states | Privacy and reflection test |
| Egif | Host form, dog information and validation | Owner test and invitation revisions |
| Tim | Repository, request states and My walks | State transition tests and demo setup |

Each member tests their own feature, reviews one teammate's changes and explains their work. These are suggested assignments, not a record of contributions.

### Four-week schedule

1. **Concept and testing.** Print the sketches, run five sessions, identify the biggest misunderstandings and agree on the updated paths.
2. **Implementation.** Refine screens against feedback. Connect host, request and approval on one device. Save screenshots of before and after.
3. **Integration.** Check both invitation types, declines, cancellations, past walks and privacy. Retest the revised screens with students and owners.
4. **Delivery.** Freeze features, test on the presentation device, prepare a backup recording, complete the dossier and rehearse the pitch.

## Task 6 — Ten-minute presentation

| Time | Speaker | What to show |
|---|---|---|
| 0:00–1:00 | Fictor | Ask “Who here left a pet behind when they moved for university?” Introduce Maya and her 30-minute break. |
| 1:00–2:30 | Fictor | Explain the decision to move from PassItOn to PawMate and why someone without a dog belongs in the design. |
| 2:30–4:00 | Egif | Compare one sketch with its revision and report actual test observations once collected. |
| 4:00–5:00 | Egif | Publish an invitation and show how the owner chooses who can join. |
| 5:00–7:30 | Tim | Demonstrate a request, switch profiles, approve and show the confirmed plan. Explain the local repository and its limits. |
| 7:30–9:00 | Garrie | Open a past walk and save a private memory. Explain anticipation and reflection. |
| 9:00–10:00 | Garrie | Discuss limitations, next tests and close with “A walk someone was already taking became something two people could look forward to.” |

**Submission checklist.** Confirm current dates with the course. The supplied PDF lists mandatory attendance on 16 December 2025, 12 January 2026 and 20 January 2026, all past as of 15 December 2026. Bring sketches and description to concept review. Put source and documentation in the assigned FH Aachen Git repository, upload the dossier to ILIAS, demonstrate on a device or simulator and deliver the presentation. Include actual test evidence, final design changes and individual contributions before submission.

## Post-Concept Feedback Iteration: Events, PawMap, Community Babysitting & Optimism Enhancements

Following concept review, we received feedback asking to move beyond basic 1-on-1 walk invitations by adding **Community Dog Events**, **Interactive Maps**, **Dog Babysitting**, and higher-value student features. We integrated all three pillars into the exchangeable `PawMateRepository` design documented in [EXPANSION_PLAN.md](EXPANSION_PLAN.md):

1. **Community Dog Events (`DogEvent`):** Owners and community members can host multi-attendee gatherings (pack walks, puppy socials, exam-break campus de-stress circles, park picnics) with explicit capacity limits and an option welcoming students without dogs.
2. **Interactive Aachen PawMap (`AachenMapScreen` & `MiniMapPreview`):** An interactive zoomable map of Aachen's parks (Westpark, Lousberg, Kurpark, Frankenberger Park, Elisengarten, Hangeweiher, RWTH/FH Campus) showing campus walking times, dashed park loop trails, and toggleable pins for Walks, Events, Babysitting, and Dog-Friendly Spots (off-leash meadows, water stations, dog cafés). Hosts can also pick meeting points visually on the map.
3. **Community Dog Babysitting (`BabysitListing` / "PawSit"):** Owners can post short-term sitting needs with a structured **Paw Care & Safety Handover Checklist** (feeding instructions, leash rules, allergies/triggers, emergency contact). Students without dogs (such as Maya) can offer to sit via a **Trusted Student PawSitter Card**, receive confirmation in `My Walks`, tick care items, and share **Live Pawsitive Check-Ins** with the owner—keeping everything strictly non-commercial and safety-framed within the local demo store.
4. **Student & Optimism Enhancements:**
   - **Today in Aachen Forecast & 30-Min Study Break Quick Match** in `Discover`.
   - **PawTrust Safety Badges**, **Conversation Icebreakers**, and **Meetup Coordination Mini-Chat** with quick-tap status chips.
   - **PawDex — Dogs You've Met** collector strip and **Sunshine Moment Shuffle** in `Paw Memories`.

