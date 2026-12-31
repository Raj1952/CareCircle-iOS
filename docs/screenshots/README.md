# CareCircle iOS Screenshots

This folder holds native iOS Simulator screenshots referenced by the root [README.md](../../README.md).

Because this repo was pushed from Windows (without Xcode / iOS Simulator), screenshots have not been captured yet. On a Mac with Xcode 15/16 and the app running in an iPhone simulator, capture each screen with:

```bash
xcrun simctl io booted screenshot docs/screenshots/<filename>.png
```

## Expected Filenames

### Onboarding & Authentication
- `01-welcome.png` — `WelcomeView`
- `02-phone-login.png` — `PhoneLoginView`
- `03-otp-verification.png` — `OTPVerificationView`
- `04-profile-setup.png` — `ProfileSetupView`
- `05-family-setup.png` — `FamilySetupView` (Create & Join tabs)
- `06-notification-permission.png` — `NotificationPermissionView`

### Parent Mode
- `07-parent-home-unchecked.png` — `ParentHomeView` (waiting to check in)
- `08-parent-home-checked-in.png` — `ParentHomeView` (after tapping "I'm okay today.")
- `09-parent-help-modal.png` — `ParentHelpModalView`

### Family Mode
- `10-family-dashboard.png` — `FamilyDashboardView` (normal state with Radial Status Circles)
- `11-family-dashboard-alert.png` — `FamilyDashboardView` (missed check-in alert banner active)
- `12-resolve-alert-sheet.png` — `ResolveAlertSheet`
- `13-family-circle.png` — `FamilyCircleView`
- `14-invite-member-sheet.png` — `InviteMemberSheet`
- `15-care-schedule.png` — `CareScheduleView`
- `16-add-schedule-entry-sheet.png` — `AddScheduleEntrySheet`
- `17-health-log.png` — `HealthLogView`
- `18-add-health-record-sheet.png` — `AddHealthRecordSheet`
- `19-alerts-history.png` — `AlertsHistoryView`
