# PawMate — Flutter Handoff Checklist

[Open the numbered reference board](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-2) · 18 screens in board order.

Exported screens: [board.png](board.png) (all 18) and [screens/](screens/) (one PNG per screen, 786×1704 = 393×852 @2x).

Route and widget names below are **Flutter implementation suggestions**, not existing routes. The prototype uses sample text/photo choices and simulated request, cancellation and notification state. This checklist separates demonstrated behaviour from production work.

## Shared implementation checklist

- [ ] **Theme and shell:** Map PawMate’s sky-blue surfaces, navy headings, ocean-blue actions and status tones to theme tokens. Reuse Nunito Sans, rounded cards/chips and clear selected/disabled states. Keep the four bottom tabs, top bars, safe areas and sticky actions consistent; scroll content independently.
- [ ] **Reusable primitives:** Build `PawMateScaffold`, `ProfileAvatar`, `DogSummary`, `StatusPill`, `PrimaryButton`, `StickyActionBar`, `CharacterCountField`, `EmptyState` and a shared confirmation-dialog base first. Add semantic labels for icon-only actions, selected chips, moods and statuses.
- [ ] **State ownership:** Use stable user, dog, walk, request and memory IDs. Keep saved models apart from form drafts; derive visible cards, badges and CTA availability from shared domain state. Save a historical snapshot for completed walks and memories.
- [ ] **Production integration:** Replace sample inputs with native text entry and a photo picker. Define persistence, authorization, pending/error handling and server-side validation separately. Remove-and-cancel should be one consistent operation; success and failure must not leave different tabs showing conflicting state.

## Numbered screen checklist

### 01 Discover

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-6) · **Route:** `/discover` · bottom-tab root

- [ ] **Widgets:** `PawMateScaffold`, `FilterChipGroup`, `WalkCard`, `ProfileLink`, `ResultCount`
- [ ] **State and validation:** Keep the filter selection, visible cards and result count in sync; render the existing no-results state when nothing matches. Card taps open walk details; host taps open public profiles without triggering the card action. Removed/cancelled activities no longer appear.

### 02 Walk Details - Shared Walk

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-354) · **Route:** `/walks/:walkId` · shared-walk variant

- [ ] **Widgets:** `WalkHero`, `DogSummary`, `TraitChip`, `MeetingDetails`, `HostCard`, `StickyActionBar`
- [ ] **State and validation:** Show the meeting location, date/time, duration and “Come without a dog” eligibility. The request action leads into My Walks; a request is not the same as host confirmation. Render the CTA from the current activity/request status and replace it with the cancellation state if the walk is no longer available.

### 03 Walk Details - Dog Playdate

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-493) · **Route:** `/walks/:walkId` · dog-playdate variant

- [ ] **Widgets:** Reuse screen 02; add `EligibilityCallout` and the current dog/participation state.
- [ ] **State and validation:** If the selected user has no active dog, show the two-owner explanation and “Find walks without a dog” instead of letting them request. With an eligible dog, use the existing request flow. Check eligibility again after a dog is removed.

### 04 Host - Without Dog

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-641) · **Route:** `/host` · no-active-dog branch

- [ ] **Widgets:** `PawMateScaffold`, `IllustratedEmptyState`, `PrimaryButton`
- [ ] **State and validation:** Route hosts without an active dog to this state. “Discover walks” returns to Discover; joining an eligible walk is still allowed. If a hosting form becomes unavailable after removal, offer the existing path back to Profile to add a dog.

### 05 Host - Create Walk

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-756) · **Route:** `/host/create` · requires an active dog

- [ ] **Widgets:** `DogSummary`, `EligibilityRadioCards`, `LocationPicker`, `DateTimeField`, `DurationSelector`, `CharacterCountField`, `StickyActionBar`
- [ ] **State and validation:** Require a public meeting location and a future date/time; the prototype has missing-location and past-date messages. Match the 15/25/45-minute options and the optional owner note (120 characters). Recompute the summary on selection changes; Publish opens the success state and updates the host’s walks and public listing.

### 06 My Walks - Upcoming

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-895) · **Route:** `/my-walks?tab=upcoming`

- [ ] **Widgets:** `WalkTabBar`, `UpcomingWalkCard`, `StatusPill`, `ProfileLink`, `ConfirmationDialog`, `CancellationNotice`
- [ ] **State and validation:** Show active upcoming walks for the selected user. View details opens the walk; Leave or Cancel uses a confirmation appropriate to the participant/host role. After cancellation, remove the card from Upcoming and show the affected user the notice without changing completed records.

### 07 My Walks - Requests

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-1013) · **Route:** `/my-walks?tab=requests`

- [ ] **Widgets:** `WalkTabBar`, `RequestList`, `RequestCard`, `StatusPill`, `EmptyState`
- [ ] **State and validation:** Separate incoming and outgoing requests; bind the badge count to pending requests. Incoming cards open Request Review; outgoing cards show waiting/withdraw actions where available. Resolve requests and update both lists consistently; use the section-specific empty states.

### 08 My Walks - History

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-1139) · **Route:** `/my-walks?tab=history`

- [ ] **Widgets:** `WalkTabBar`, `HistoryWalkCard`, `StatusPill`, `MemoryAction`
- [ ] **State and validation:** Render completed and historical outcome states. Use the recorded dog name/photo for past walks even after a dog is edited or removed. For completed walks, show Add Memory before a reflection exists and View Memory once saved.

### 09 Request Review

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-1278) · **Route:** `/my-walks/requests/:requestId`

- [ ] **Widgets:** `GuestProfileCard`, `ActivitySummary`, `StatusPill`, `DecisionButtonRow`
- [ ] **State and validation:** Name and photo link to the guest’s public profile; show the request’s walk and whether the guest brings a dog. Only a pending request can be accepted or declined. Accept moves the walk into Upcoming; Decline updates the request outcome. An unavailable walk must not remain actionable.

### 10 Paw Memories

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-1356) · **Route:** `/memories` · private bottom-tab root

- [ ] **Widgets:** `ScrapbookHeader`, `StatTile`, `FeaturedPostcard`, `MemoryPostcard`, `ConfirmationDialog`
- [ ] **State and validation:** Support scrapbook empty and populated states. Use the completed-walk record for postcard details. Edit reopens the reflection; Delete uses its own confirmation. Memories stay private and survive dog removal.

### 11 Add Memory

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-1533) · **Route:** Modal from History: `memoryEditor(walkId)`

- [ ] **Widgets:** `ModalBottomSheet`, `MoodPicker`, `CharacterCountField`, `PrimaryButton`
- [ ] **State and validation:** Match the five moods (Sad, Okay, Relaxed, Happy, Amazing). A feeling is required to save; the note is optional and limited to 160 characters. Show the counter and validation, then update the postcard and history action on save. Cancel/close without saving must not create a memory.

### 12 My Profile

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-1742) · **Route:** `/me` · signed-in user or active demo identity

- [ ] **Widgets:** `ProfileHeader`, `ProfileSummaryCard`, `DogSummary`, `DogsEmptyState`, `SettingsRow`, `SuccessBanner`
- [ ] **State and validation:** Keep personal editing separate from dog editing. Show Edit Dog for a registered dog or Add Dog in the empty state; surface save/removal feedback here. Demo Settings is the only profile-switch entry point.

### 13 Edit Profile

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-1825) · **Route:** `/me/edit`

- [ ] **Widgets:** `AvatarPicker`, `AppTextField`, `CharacterCountField`, `FilterChipGroup`, `StickyActionBar`, `DiscardChangesDialog`
- [ ] **State and validation:** Start from the saved profile and keep a separate draft. Display name is required and age must be 18+; keep the bio to 200 characters. Languages, walking preferences and availability allow multiple selections; dog experience and preferred size are single-choice. Both Save actions run the same validation. Confirm before abandoning a dirty draft.

### 14 Public Profile

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-2049) · **Route:** `/profiles/:userId` · read-only

- [ ] **Widgets:** `PublicProfileHeader`, `ProfileSummaryCard`, `TraitChip`, `DogSummary`, `HostedWalkCard`
- [ ] **State and validation:** Load the latest saved details. Show only public information; hide My Dogs when empty and exclude private memories, contact details and demo settings. Dog cards open the read-only dog profile (`/dogs/:dogId`); View walk opens the selected public activity.

### 15 Add Dog

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-2199) · **Route:** `/me/dogs/new`

- [ ] **Widgets:** `DogProfileForm`, `AvatarPicker`, `AppTextField`, `ChoiceChipGroup`, `FilterChipGroup`, `CharacterCountField`
- [ ] **State and validation:** Initialize a new draft. The board shows a filled example; new entries start empty. Dog name is required; use a valid nonnegative age in years if supplied and cap the description at 200 characters. Keep Remove dog hidden. Save adds the dog to Profile and restores hosting eligibility, but does not restore cancelled walks.

### 16 Edit Dog

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-2427) · **Route:** `/me/dogs/:dogId/edit`

- [ ] **Widgets:** Reuse `DogProfileForm`; add `DangerZone`, `DiscardChangesDialog` and `SuccessBanner`.
- [ ] **State and validation:** Load the selected dog’s saved values. Gender, size and energy are single-choice; personality, social preferences and favourite activities are multi-select. Validate the required name, age if supplied and the 200-character description. Saving updates live dog cards, dog details and future activities, not historical snapshots.

### 17 Remove Dog Confirmation

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-2655) · **Route:** Dialog from Edit Dog: `removeDog(dogId)`

- [ ] **Widgets:** `DestructiveConfirmationDialog`, `CancellationNotice`, `DogsEmptyState`
- [ ] **State and validation:** Use the saved dog name in the title, warning and Keep button. Keep closes without mutation. Confirm removes the dog from active listings, cancels only associated upcoming walks and informs affected users through My Walks. Preserve completed walks/memories; show Add Dog if none remain. Prevent duplicate confirmation while removal is pending.

### 18 Demo Profile Switcher

[Design reference](https://www.figma.com/design/1EwIjSPxr5i5lFnUOpNP7k/PawMate?node-id=8014-2892) · **Route:** Overlay from My Profile: `demoProfileSwitcher()`

- [ ] **Widgets:** `AnchoredMenu`, `DemoProfileRow`, `ProfileAvatar`
- [ ] **State and validation:** Offer Maya, Lea and Jonas only from Demo Settings. Selecting one switches the demo context and opens that identity’s Discover. Refresh eligibility, My Walks and Profile together; dismissing leaves the current identity unchanged. Keep this separate from real authentication.

## End-to-end acceptance checks

- [ ] Discover → shared walk → request → host review → Upcoming. Repeat with Decline and with an ineligible dog-playdate guest.
- [ ] Host with an active dog → invalid location/date → valid publish → activity visible in Discover, My Walks and Public Profile.
- [ ] History → Add Memory → choose mood → save → view/edit in the private scrapbook. Verify that removing a dog does not alter the postcard.
- [ ] Edit Profile and Edit Dog → invalid field → successful save. Reopen to confirm prefilled values, then make a change and test both options in the discard dialog.
- [ ] Remove a dog with an upcoming walk → cancellation notice for affected users → Add Dog empty state. Confirm that old activities stay cancelled after adding a dog and past records keep their original details.
