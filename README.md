# CareCircle (iOS)

**CareCircle** is a private, family-only SwiftUI app and Firebase backend for coordinating daily well-being check-ins, medications, care schedules, and shared health records between aging parents and their adult children.

It separates the experience into **two purpose-built shells**:
- **Parent Mode** — one radically simple, high-contrast daily check-in screen with large tap targets and today's medications.
- **Family Mode** — a calm coordination dashboard centered on signature **Radial Status Circles ("Seats at the Table")**, shared care schedules, health logs, and an alert audit trail.

> [!NOTE]
> Screenshots below use clean placeholders because this repository was pushed from Windows (without Xcode / iOS Simulator). Once you capture native simulator screenshots on macOS using the [Mac Xcode Screenshot Checklist](#-mac-xcode-screenshot-checklist), replace the placeholder cells with the embedded images in [`docs/screenshots/`](docs/screenshots/README.md).

---

## Navigation & Screen Flow

```mermaid
flowchart TD
    Root["RootView (Shell Switcher)"] --> Auth{"Authenticated?"}
    Auth -- "No / Test Auth Flow" --> Welcome["1. WelcomeView"]
    Welcome -->|"Get Started / I have an invite code"| Phone["2. PhoneLoginView"]
    Phone -->|"Continue with SMS"| OTP["3. OTPVerificationView"]
    OTP -->|"6 digits entered / Verify"| Profile["4. ProfileSetupView (Role & Name)"]
    Profile -->|"Continue"| FamilySetup["5. FamilySetupView (Create / Join)"]
    FamilySetup -->|"Create / Join Circle"| Notif["6. NotificationPermissionView"]

    Notif -->|"Role == .parent"| ParentHome["ParentHomeView"]
    Notif -->|"Role == .child"| FamilyDash["FamilyDashboardView (Tab 1)"]
    Root -.->|"Skip to Demo"| FamilyDash

    ParentHome -->|"Help pill (corner)"| ParentHelp["ParentHelpModalView"]

    subgraph FamilyShell ["FamilyShellTabView (5 Tabs)"]
        FamilyDash -->|"Tap Resolve Alert"| ResolveSheet["ResolveAlertSheet"]
        FamilyDash --- TabCircle["FamilyCircleView (Tab 2)"]
        FamilyDash --- TabSchedule["CareScheduleView (Tab 3)"]
        FamilyDash --- TabHealth["HealthLogView (Tab 4)"]
        FamilyDash --- TabAlerts["AlertsHistoryView (Tab 5)"]
    end

    TabCircle -->|"Invite Member by Phone"| InviteSheet["InviteMemberSheet"]
    TabSchedule -->|"Assign Day or Add Note"| ScheduleSheet["AddScheduleEntrySheet"]
    TabHealth -->|"Photograph Prescription / Report"| HealthSheet["AddHealthRecordSheet"]
```

---

## Design System

CareCircle follows a flat, warm, high-contrast visual language with **no shadows, no gradients, and no glassmorphism** — just calm paper surfaces and a single hairline border (`#1F2A24` at 10% opacity).

| Token | Hex | SwiftUI Static | Role |
| :--- | :--- | :--- | :--- |
| **Paper** | `#F7F5EF` | `Color.ccPaper` | Primary app background |
| **Linen** | `#E7E2D4` | `Color.ccLinen` | Card and elevated flat surfaces |
| **Ink** | `#1F2A24` | `Color.ccInk` | Primary text (warm near-black, never pure black) |
| **Hearth** | `#B75B3E` | `Color.ccHearth` | Confirmed check-in and primary action (warm clay) |
| **Waiting** | `#D8A93E` | `Color.ccWaiting` | 90-minute grace period state (dusty gold) |
| **Alert** | `#A63D3D` | `Color.ccAlert` | Confirmed missed check-in (brick red, sparingly) |
| **Hairline** | `#1F2A241A` | `Color.ccHairline` | Single border style (`1pt`, Ink at 10% opacity) |

Typography ([`Typography.swift`](CareCircle/DesignSystem/Typography.swift)):
- **Parent Mode**: System **SF Pro Rounded** only, with full Dynamic Type support.
- **Family Mode Headings**: **Fraunces Light** (falls back to system serif light).
- **Family Mode Body**: **IBM Plex Sans** (falls back to system sans).
- **Family Mode Numerals / Timestamps**: **IBM Plex Mono** (falls back to system monospaced).

---

## Screens & User Flows

### 1. Onboarding & Authentication

Coordinated by [`AuthFlowCoordinatorView.swift`](CareCircle/Views/Auth/AuthFlowCoordinatorView.swift), which owns the shared onboarding state (`phoneNumber`, `countryCode`, `otpCode`, `displayName`, `selectedRole`, `familyName`, `inviteCode`) and routes the user straight into the shell matching their chosen role.

| Screen | Screenshot Slot | What It Does | How It Connects | How It Helps |
| :--- | :--- | :--- | :--- | :--- |
| **Welcome**<br>[`WelcomeView.swift`](CareCircle/Views/Auth/WelcomeView.swift) | Pending capture:<br>`docs/screenshots/01-welcome.png` | Displays the CareCircle brand emblem, tagline, and three core value pillars (one-tap check-in, 90-minute quiet grace period, private family-only circle), plus primary and invite-code CTAs. | Entry point for unauthenticated users from `RootView`. Both **Get Started** and **I have an invite code** advance to `PhoneLoginView`. `RootView` also overlays **Skip to Demo** to jump directly into `FamilyDashboardView`. | Sets calm expectations immediately and removes uncertainty before asking for a phone number. |
| **Phone Number Login**<br>[`PhoneLoginView.swift`](CareCircle/Views/Auth/PhoneLoginView.swift) | Pending capture:<br>`docs/screenshots/02-phone-login.png` | Passwordless SMS sign-in with a country code picker (`+1`, `+44`, `+61`, `+91`, `+49`), numeric phone input, and validation enabling **Continue with SMS** once at least 10 digits are entered. | Receives `Back` to `WelcomeView`; on **Continue with SMS** transitions to `OTPVerificationView` passing the formatted phone number. | Eliminates passwords that older adults and busy family members often forget or mistype. |
| **OTP Verification**<br>[`OTPVerificationView.swift`](CareCircle/Views/Auth/OTPVerificationView.swift) | Pending capture:<br>`docs/screenshots/03-otp-verification.png` | 6-digit PIN box grid backed by a hidden `.oneTimeCode` field for SMS autofill, active-cell hearth border, haptic feedback, and a 45-second resend countdown timer. | Returns to `PhoneLoginView` on `Back`; automatically calls `onVerify()` when the 6th digit is entered (or via **Verify & Continue**) to advance to `ProfileSetupView`. | Prevents typos and streamlines verification with iOS SMS autofill and automatic progression. |
| **Profile & Role Setup**<br>[`ProfileSetupView.swift`](CareCircle/Views/Auth/ProfileSetupView.swift) | Pending capture:<br>`docs/screenshots/04-profile-setup.png` | Lets the user pick between **Parent Mode** and **Family Caregiver** via selectable cards, then enter their display name (dynamically adjusting placeholder examples). | Returns to `OTPVerificationView` on `Back`; stores `selectedRole` and `displayName` in `AuthFlowCoordinatorView` and proceeds to `FamilySetupView`. | Tailors the entire app shell, typography, and notification copy to the right person from day one. |
| **Family Circle Setup**<br>[`FamilySetupView.swift`](CareCircle/Views/Auth/FamilySetupView.swift) | Pending capture:<br>`docs/screenshots/05-family-setup.png` | Segmented capsule toggle between **Create Circle** (family circle name input, e.g. *"The Johnsons"*) and **Join Circle** (6-character monospaced invite code, e.g. `CARE92`). | Returns to `ProfileSetupView` on `Back`; both primary actions route to `NotificationPermissionView` after circle setup completes. | Keeps every family cleanly isolated in its own private space from the first session. |
| **Notification Permission**<br>[`NotificationPermissionView.swift`](CareCircle/Views/Auth/NotificationPermissionView.swift) | Pending capture:<br>`docs/screenshots/06-notification-permission.png` | Role-aware pre-permission screen with a sample CareCircle notification banner, requesting iOS `UNUserNotificationCenter` authorization (`.alert`, `.badge`, `.sound`). | Both **Turn on Notifications** and **Maybe later** call `finishFlow()`, setting `service.isAuthenticated = true`, appending the member to `FirebaseService`, and launching `ParentHomeView` or `FamilyDashboardView`. | Explains *why* notifications matter before showing the system prompt, improving opt-in for critical missed-check-in alerts. |

---

### 2. Parent Mode

Designed for aging parents: one uncluttered screen, high contrast, generous spacing, large rounded typography, and strong VoiceOver labels.

| Screen / Modal | Screenshot Slot | What It Does | How It Connects | How It Helps |
| :--- | :--- | :--- | :--- | :--- |
| **Parent Home (Before Check-In)**<br>[`ParentHomeView.swift`](CareCircle/Views/ParentMode/ParentHomeView.swift) | Pending capture:<br>`docs/screenshots/07-parent-home-unchecked.png` | Features a single `240×240pt` hearth-colored circular button labeled **"I'm okay today."**, a hairline divider, and **Today's Medications** with large `44×44pt` tactile checkboxes. A quiet **Help** pill sits in the top-right corner. | Launched directly for `role == .parent` or via the floating **Parent Mode** switcher in `RootView`. Tapping the circle calls `service.recordParentCheckin(memberId:)` (updating `status` to `.ok` and timestamp); tapping a med calls `service.toggleMedicationTaken(medId:)`. Both reactively update Family Mode. | Removes cognitive load and navigation anxiety — one unmistakable tap tells the whole family everything is okay. |
| **Parent Home (Checked In)**<br>[`ParentHomeView.swift`](CareCircle/Views/ParentMode/ParentHomeView.swift) | Pending capture:<br>`docs/screenshots/08-parent-home-checked-in.png` | Once tapped, the primary circle transitions calmly to a flat linen surface with a bold checkmark, **"You're checked in"**, and the exact check-in time. Checked medications show a hearth box and subtle strikethrough. | Shares the same `ParentHomeView` state (`isCheckedInToday == true`) backed by `FirebaseService.parentCheckins[parentMemberId]`. Immediately flips the parent's seat on `FamilyDashboardView` to filled Hearth. | Gives instant, reassuring confirmation without flashing banners or celebratory clutter. |
| **Parent Help Modal**<br>[`ParentHomeView.swift`](CareCircle/Views/ParentMode/ParentHomeView.swift) (`ParentHelpModalView`) | Pending capture:<br>`docs/screenshots/09-parent-help-modal.png` | Calm emergency sheet with a brick-red **Call 911 (Emergency)** action (`tel://911`) and a linen **Contact Family** button, plus a top-right **Close** button. | Presented as a modal sheet when tapping the low-contrast **Help** pill on `ParentHomeView`. Dismissing returns cleanly to `ParentHomeView`. | Keeps urgent help one tap away without cluttering or alarming the everyday morning check-in screen. |

---

### 3. Family Mode

Hosted inside `FamilyShellTabView` in [`RootView.swift`](CareCircle/Views/RootView.swift) with 5 bottom tabs tinted in Hearth (`#B75B3E`): **Dashboard**, **Circle**, **Schedule**, **Health Log**, and **Alerts**.

| Screen / Sheet | Screenshot Slot | What It Does | How It Connects | How It Helps |
| :--- | :--- | :--- | :--- | :--- |
| **Family Dashboard (Normal)**<br>[`FamilyDashboardView.swift`](CareCircle/Views/FamilyMode/FamilyDashboardView.swift) + [`RadialStatusCirclesView.swift`](CareCircle/Views/FamilyMode/RadialStatusCirclesView.swift) | Pending capture:<br>`docs/screenshots/10-family-dashboard.png` | Shows the family title, today's date badge, the signature **Family Table** radial status circles (one seat per parent: empty outline = Waiting, Hearth = Checked In, Gold = Grace Window, Brick Red = Missed), read-only **Medications Checklist**, **This Week's Care Schedule** summary, and the **Live Backend Loop Simulator** controls. | Tab 1 (`Dashboard`). Reads live state from `FirebaseService` (`members`, `parentCheckins`, `medications`, `careSchedule`, `alerts`). Simulator buttons trigger `simulateGracePeriodTrigger`, `simulateMissedAlertTrigger`, and `recordParentCheckin` to exercise the full status loop locally. | Lets adult children check the entire family's daily well-being in a single glance without intrusive constant messaging. |
| **Family Dashboard (Active Alert)**<br>[`FamilyDashboardView.swift`](CareCircle/Views/FamilyMode/FamilyDashboardView.swift) | Pending capture:<br>`docs/screenshots/11-family-dashboard-alert.png` | When any parent enters `.missed` with an unresolved `CareAlert`, a high-contrast brick-red **Missed Check-In Alert** banner appears at the top showing the parent's name, date, and a **Resolve Alert** button while their radial seat turns brick red. | Triggered when `unresolvedAlerts.first` exists (in production by the `alertOnMissedCheckin` Cloud Function, or locally via **Simulate Missed**). Tapping **Resolve Alert** opens `ResolveAlertSheet`. | Surfaces real exceptions unmistakably so the right sibling can step in quickly, while staying completely quiet on normal days. |
| **Resolve Alert Sheet**<br>[`ResolveAlertSheet.swift`](CareCircle/Views/FamilyMode/ResolveAlertSheet.swift) | Pending capture:<br>`docs/screenshots/12-resolve-alert-sheet.png` | One-tap resolution modal offering two structured choices: **Confirmed OK** (spoke with parent; safe and well) or **False Alarm** (busy, traveling, or delayed). | Opened from the active alert banner on `FamilyDashboardView`. Calls `service.resolveAlert(alertId:resolution:)`, recording `resolvedAt`, `resolvedBy`, and `resolution`, clearing the banner, updating the parent's seat circle, and logging the incident in `AlertsHistoryView`. | Closes the coordination loop so siblings never duplicate panicked phone calls after someone has already confirmed Mom or Dad is safe. |
| **Family Circle**<br>[`FamilyCircleView.swift`](CareCircle/Views/FamilyMode/FamilyCircleView.swift) | Pending capture:<br>`docs/screenshots/13-family-circle.png` | Displays the member count and a flat linen card list of all parents and children with initials avatar, display name, monospaced phone number, and role capsule pill (`Parent` or `Child`), plus **Invite Member by Phone**. | Tab 2 (`Circle`). Reads `service.members`. Tapping **Invite Member by Phone** presents `InviteMemberSheet`. | Gives clear visibility into who is in the private circle and what role/permissions each person holds. |
| **Invite Member Sheet**<br>[`FamilyCircleView.swift`](CareCircle/Views/FamilyMode/FamilyCircleView.swift) (`InviteMemberSheet`) | Pending capture:<br>`docs/screenshots/14-invite-member-sheet.png` | Native SwiftUI form to add a member's full name, phone number, and role (`Parent` or `Child / Caregiver`). | Presented from `FamilyCircleView`. Calls `service.inviteMember(displayName:phoneNumber:role:)`; if `.parent` is selected, it also initializes a daily check-in entry so a new seat immediately appears on the **Family Table** in `FamilyDashboardView`. | Makes onboarding additional parents or siblings effortless without leaving the app. |
| **Care Schedule**<br>[`CareScheduleView.swift`](CareCircle/Views/FamilyMode/CareScheduleView.swift) | Pending capture:<br>`docs/screenshots/15-care-schedule.png` | Full Sunday–Saturday weekly grid displaying assigned family members and visit/call notes for each day (or clearly marked *Unassigned*), plus **Assign Day or Add Note**. | Tab 3 (`Schedule`). Reads `service.careSchedule` (the same data summarized on `FamilyDashboardView`). Tapping the button opens `AddScheduleEntrySheet`. | Coordinates sibling visits, grocery runs, and phone calls so care is shared fairly and no day slips through the cracks. |
| **Add Schedule Entry Sheet**<br>[`CareScheduleView.swift`](CareCircle/Views/FamilyMode/CareScheduleView.swift) (`AddScheduleEntrySheet`) | Pending capture:<br>`docs/screenshots/16-add-schedule-entry-sheet.png` | Native form with pickers for **Day of Week**, **Family Member**, and a free-text **Notes** field (e.g., *"Bring groceries, call at 2pm"*). | Presented from `CareScheduleView`. Calls `service.addCareScheduleEntry(familyMemberId:dayOfWeek:notes:)`, updating both the weekly grid and the `FamilyDashboardView` summary card. | Turns loose family text threads into a structured weekly plan everyone can reference. |
| **Health & Prescription Log**<br>[`HealthLogView.swift`](CareCircle/Views/FamilyMode/HealthLogView.swift) | Pending capture:<br>`docs/screenshots/17-health-log.png` | Searchable chronological list of doctor visit records and prescriptions, each displaying doctor name, visit date, optional highlighted **Follow-up** badge, document thumbnail card, and wrapping tag pills (`FlowLayout`). | Tab 4 (`Health Log`). Filters `service.healthRecords` by doctor name or tag in real time. Tapping **Photograph Prescription / Report** opens `AddHealthRecordSheet`. | Keeps prescriptions, doctor names, and follow-up dates organized in one shared place when anyone accompanies a parent to an appointment. |
| **Add Health Record Sheet**<br>[`HealthLogView.swift`](CareCircle/Views/FamilyMode/HealthLogView.swift) (`AddHealthRecordSheet`) | Pending capture:<br>`docs/screenshots/18-add-health-record-sheet.png` | Form to log clinic/doctor name, family member, visit date, optional follow-up date toggle, photo picker (`PhotosPicker`), and custom tags. | Presented from `HealthLogView`. Calls `service.addHealthRecord(...)`, prepending the new record to `service.healthRecords` immediately. | Replaces buried camera-roll photos with structured, searchable family medical context. |
| **Alerts History**<br>[`AlertsHistoryView.swift`](CareCircle/Views/FamilyMode/AlertsHistoryView.swift) | Pending capture:<br>`docs/screenshots/19-alerts-history.png` | Audit trail of missed check-in alerts showing parent name, date, resolution badge (`Confirmed OK`, `False Alarm`, or `Unresolved`), trigger timestamp, resolution timestamp, and resolver's name. Shows a calm empty state when no incidents exist. | Tab 5 (`Alerts`). Reflects `service.alerts` created via `simulateMissedAlertTrigger` (or Cloud Functions) and updated by `ResolveAlertSheet`. | Gives families transparency and a reliable record to spot recurring patterns (like frequent late mornings or missed check-ins). |

---

## Mac Xcode Screenshot Checklist

Run the app on macOS (Xcode 15/16, iOS 17+ simulator — see [`XCODE_MAC_RUN_GUIDE.md`](XCODE_MAC_RUN_GUIDE.md)), then capture each screen cleanly into `docs/screenshots/`:

```bash
xcrun simctl io booted screenshot docs/screenshots/<filename>.png
```

1. **Onboarding Flow** (appears automatically on launch; or tap **Test Auth Flow** anytime):
   - `01-welcome.png` — First launch screen
   - `02-phone-login.png` — Tap **Get Started**
   - `03-otp-verification.png` — Enter any 10-digit number → **Continue with SMS**
   - `04-profile-setup.png` — Enter 6 digits (e.g. `123456`)
   - `05-family-setup.png` — Enter name & select role → **Continue**
   - `06-notification-permission.png` — Tap **Create Family Circle**
2. **Parent Mode** (tap the floating **Parent Mode** capsule at the bottom):
   - `07-parent-home-unchecked.png` — Before tapping **"I'm okay today."**
   - `08-parent-home-checked-in.png` — After tapping **"I'm okay today."** and checking off a medication
   - `09-parent-help-modal.png` — Tap the top-right **Help** pill
3. **Family Mode** (tap **Family Dashboard** capsule, or **Skip to Demo** from Welcome):
   - `10-family-dashboard.png` — Default **Dashboard** tab (Arthur waiting, Eleanor checked in)
   - `11-family-dashboard-alert.png` — Tap **Simulate Missed** inside **Live Backend Loop Simulator**
   - `12-resolve-alert-sheet.png` — Tap **Resolve Alert** on the red banner
   - `13-family-circle.png` — **Circle** tab
   - `14-invite-member-sheet.png` — Tap **Invite Member by Phone**
   - `15-care-schedule.png` — **Schedule** tab
   - `16-add-schedule-entry-sheet.png` — Tap **Assign Day or Add Note**
   - `17-health-log.png` — **Health Log** tab
   - `18-add-health-record-sheet.png` — Tap **Photograph Prescription / Report**
   - `19-alerts-history.png` — Resolve the simulated alert, then open the **Alerts** tab

Once saved, embed any screenshot in the table above using standard Markdown:

```markdown
![Welcome Screen](docs/screenshots/01-welcome.png)
```

---

## Project Structure

```text
CareCircle-iOS/
├── CareCircle.xcodeproj/            # Pre-configured Xcode project (iOS 17+)
├── Package.swift                    # Swift Package manifest
├── CareCircle/
│   ├── CareCircleApp.swift          # App entry point & Paper/Ink UIKit appearances
│   ├── Info.plist
│   ├── Assets.xcassets/             # AccentColor & AppIcon
│   ├── DesignSystem/                # Colors, Typography, flat card modifiers
│   ├── Models/Models.swift          # Family, Member, Checkin, Medication, HealthRecord, Schedule, Alert
│   ├── Services/FirebaseService.swift
│   └── Views/
│       ├── RootView.swift           # Dual-shell switcher & FamilyShellTabView
│       ├── Auth/                    # 6-screen onboarding flow
│       ├── ParentMode/              # ParentHomeView + ParentHelpModalView
│       └── FamilyMode/              # Dashboard, Radial Circles, Circle, Schedule, Health Log, Alerts
├── functions/src/                   # Firebase Cloud Functions (TypeScript)
│   ├── gracePeriodCheck.ts          # Scheduled daily cutoff & 90-min grace sweep
│   ├── alertCreation.ts             # Missed check-in alert creation & FCM fan-out
│   ├── alertResolution.ts           # Syncs alert resolution back to check-in doc
│   ├── index.ts
│   └── types.ts
├── tests/                           # Firebase Emulator security rules & functions tests
├── docs/screenshots/                # Target folder for native iOS Simulator screenshots
├── firestore.rules                  # Strict family-scoped Firestore security rules
├── firestore.indexes.json
├── storage.rules                    # Cloud Storage security rules
├── firebase.json                    # Emulator & deploy configuration
├── XCODE_MAC_RUN_GUIDE.md           # 3-step guide to run in Xcode on macOS
└── FIREBASE_CLOUD_SYNC_SETUP_GUIDE.md
```

---

## Getting Started

### Running the iOS App (macOS)
See [`XCODE_MAC_RUN_GUIDE.md`](XCODE_MAC_RUN_GUIDE.md):
1. Open `CareCircle.xcodeproj` in Xcode 15 or 16.
2. Select scheme **`CareCircle`** and any iOS 17.0+ iPhone simulator (e.g., iPhone 15 / 16 / SE).
3. Press **⌘R** to build and launch. Use **Skip to Demo** on the Welcome screen to jump straight to pre-filled Family Mode data.

### Connecting Real Firebase Cloud Sync
See [`FIREBASE_CLOUD_SYNC_SETUP_GUIDE.md`](FIREBASE_CLOUD_SYNC_SETUP_GUIDE.md) for configuring `GoogleService-Info.plist` (gitignored), Firebase Authentication, Firestore, Cloud Storage, and FCM push notifications.

---

## Firebase Backend Architecture

### 1. Firestore Data Model & Schema

Every collection and subcollection is strictly scoped by family membership:

```text
families/{familyId}
  ├── name: string
  ├── createdBy: string (userId of family creator)
  └── createdAt: timestamp

families/{familyId}/members/{memberId}
  ├── userId: string
  ├── role: 'parent' | 'child'
  ├── phoneNumber: string
  ├── displayName: string
  ├── fcmToken?: string (optional single token)
  └── fcmTokens?: string[] (optional push token array)

families/{familyId}/members/{memberId}/checkins/{date}  (YYYY-MM-DD)
  ├── checkedInAt: timestamp | null
  ├── status: 'ok' | 'waiting' | 'missed'
  ├── graceWindowExpiresAt?: timestamp | null
  ├── resolvedAt?: timestamp | null
  ├── resolvedBy?: string | null
  ├── resolution?: 'confirmed_ok' | 'false_alarm' | null
  └── activeAlert?: boolean

families/{familyId}/members/{memberId}/medications/{medId}
  ├── name: string
  ├── scheduledTime: string (e.g., "08:00")
  └── createdBy: string (userId)

families/{familyId}/members/{memberId}/medications/{medId}/logs/{date}
  └── takenAt: timestamp | null

families/{familyId}/healthRecords/{recordId}
  ├── familyMemberId: string
  ├── photoUrl: string (Firebase Cloud Storage URL)
  ├── doctorName: string
  ├── visitDate: timestamp
  ├── followUpDate?: timestamp | null
  ├── tags: string[]
  └── addedBy: string (userId)

families/{familyId}/careSchedule/{entryId}
  ├── familyMemberId: string
  ├── dayOfWeek: number | string (0 = Sunday ... 6 = Saturday)
  └── notes: string

families/{familyId}/alerts/{alertId}
  ├── familyMemberId: string
  ├── date: string (YYYY-MM-DD)
  ├── triggeredAt: timestamp
  ├── resolvedAt: timestamp | null
  ├── resolvedBy: string | null
  └── resolution: 'confirmed_ok' | 'false_alarm' | null
```

### 2. Alert & Grace Period Lifecycle

```mermaid
flowchart LR
    Morning["Daily Cutoff (10:00 AM ET)"] --> Check{"Parent checked in?"}
    Check -- "Yes" --> Ok["status: 'ok' (Hearth)"]
    Check -- "No" --> Waiting["status: 'waiting' (Gold)\n+90 min grace window"]
    Waiting --> Grace{"Grace expired?"}
    Grace -- "Parent checks in" --> Ok
    Grace -- "Expired" --> Missed["status: 'missed' (Brick Red)"]
    Missed --> AlertFn["alertOnMissedCheckin\nCreate alert + FCM push to children"]
    AlertFn --> Resolve["Child resolves in ResolveAlertSheet\n('confirmed_ok' / 'false_alarm')"]
    Resolve --> SyncFn["onAlertResolved\nUpdate check-in & clear activeAlert"]
```

### 3. Firestore Security Rules ([`firestore.rules`](firestore.rules))
- **Family Isolation**: All reads and writes enforce `isMember(familyId)` (`request.auth.uid` must exist in `/families/{familyId}/members/{uid}`).
- **Zero Cross-Family Leaks**: Users cannot query or mutate data belonging to families they do not belong to.
- **Parent Mode Protections**: A parent can check in on their own record (`status in ['ok', 'waiting']`, `checkedInAt != null`) and cannot overwrite other members' check-ins.
- **Child Member Permissions**: Can manage medication regimens, weekly care schedules, and health record logs, and can resolve alerts with valid constraints (`resolution in ['confirmed_ok', 'false_alarm']`, `resolvedBy == request.auth.uid`).

### 4. Cloud Functions ([`functions/src/`](functions/src/))
1. **Scheduled Grace-Period Check (`scheduledGracePeriodCheck` / `triggerGracePeriodCheckHttp`)**: Queries all families and active parent members daily at cutoff (`10:00 AM America/New_York`). Creates `waiting` check-ins with a 90-minute grace window and transitions expired `waiting` records to `missed`.
2. **Missed Check-in Alert Trigger (`alertOnMissedCheckin`)**: Listens on check-in writes; when `status` transitions to `missed`, creates/updates `alerts/alert_{memberId}_{date}` and sends high-priority FCM push notifications to all `role == 'child'` members.
3. **Alert Resolution Handler (`onAlertResolved`)**: Triggers when `resolution` and `resolvedAt` are set, syncing the resolution back to the parent's check-in document so live dashboard listeners clear immediately.

### 5. Local Emulator Test Suite ([`tests/`](tests/))

Run tests locally with:
```bash
npm test
```

Verified test coverage (9/9):
- **Cloud Functions & Lifecycle Logic**:
  - Grace Period Check marks parent with no check-in today as `'waiting'`
  - Grace Period Check transitions `'waiting'` to `'missed'` once grace window expires
  - Alert Creation & Resolution Lifecycle updates status on alert resolution
- **Firestore Security Rules**:
  - Denies unauthenticated read/write to families
  - Allows family member to read their own family doc, denies non-members
  - Allows a parent to write their own check-in (`'ok'`)
  - Denies an outsider from creating or reading a check-in in another family
  - Allows child to manage care schedule and medications for family members
  - Allows a child member to resolve an alert with valid resolution fields
