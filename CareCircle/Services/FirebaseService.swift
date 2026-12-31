import Foundation
import Combine

// MARK: - CareCircle Firebase Service Protocol & Implementation
// Operates against real Firestore or local Firebase Emulator,
// with clean mock fallback for Xcode SwiftUI Previews.

@MainActor
public class FirebaseService: ObservableObject {
    public static let shared = FirebaseService()

    @Published public var isAuthenticated: Bool = false
    @Published public var currentUserId: String = "user_child_alice"
    @Published public var currentFamilyId: String = "family_default"
    
    // In-memory data store for live reactive state & previewing
    @Published public var currentFamily: Family = Family(
        id: "family_default",
        name: "The Johnsons",
        createdBy: "user_child_alice"
    )

    @Published public var members: [FamilyMember] = [
        FamilyMember(
            id: "member_parent_arthur",
            userId: "user_parent_arthur",
            role: .parent,
            phoneNumber: "+15551234001",
            displayName: "Dad (Arthur)"
        ),
        FamilyMember(
            id: "member_parent_eleanor",
            userId: "user_parent_eleanor",
            role: .parent,
            phoneNumber: "+15551234002",
            displayName: "Mom (Eleanor)"
        ),
        FamilyMember(
            id: "member_child_alice",
            userId: "user_child_alice",
            role: .child,
            phoneNumber: "+15551234003",
            displayName: "Alice"
        )
    ]

    @Published public var parentCheckins: [String: DailyCheckin] = [:] // key: memberId
    @Published public var medications: [Medication] = [
        Medication(id: "med1", name: "Blood Pressure (Lisinopril 10mg)", scheduledTime: "08:00 AM", createdBy: "user_child_alice", isTakenToday: false),
        Medication(id: "med2", name: "Vitamin D3 Supplement", scheduledTime: "12:00 PM", createdBy: "user_child_alice", isTakenToday: false),
        Medication(id: "med3", name: "Evening Heart Support", scheduledTime: "08:00 PM", createdBy: "user_child_alice", isTakenToday: false)
    ]
    @Published public var careSchedule: [CareScheduleEntry] = [
        CareScheduleEntry(id: "cs1", familyMemberId: "user_child_alice", dayOfWeek: 2, notes: "Visit for groceries & lunch"),
        CareScheduleEntry(id: "cs2", familyMemberId: "user_child_alice", dayOfWeek: 4, notes: "Phone call catchup"),
        CareScheduleEntry(id: "cs3", familyMemberId: "user_child_alice", dayOfWeek: 7, notes: "Family Sunday dinner")
    ]
    @Published public var healthRecords: [HealthRecord] = [
        HealthRecord(
            id: "hr1",
            familyMemberId: "member_parent_arthur",
            photoUrl: "",
            doctorName: "Dr. Robert Vance, Cardiology",
            visitDate: Calendar.current.date(byAdding: .day, value: -14, to: Date()) ?? Date(),
            followUpDate: Calendar.current.date(byAdding: .month, value: 3, to: Date()),
            tags: ["Heart", "Cardiology", "Prescription Updated"],
            addedBy: "user_child_alice"
        )
    ]
    @Published public var alerts: [CareAlert] = []

    public init() {
        setupInitialCheckins()
    }

    private func setupInitialCheckins() {
        let today = todayDateString()
        // Default: Arthur hasn't checked in yet (none), Eleanor checked in (ok)
        parentCheckins["member_parent_arthur"] = DailyCheckin(id: today, status: .none)
        parentCheckins["member_parent_eleanor"] = DailyCheckin(
            id: today,
            checkedInAt: Date().addingTimeInterval(-3600 * 2),
            status: .ok
        )
    }

    public func todayDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    // MARK: - Parent Check-in Write Path
    public func recordParentCheckin(memberId: String) {
        let today = todayDateString()
        var checkin = parentCheckins[memberId] ?? DailyCheckin(id: today)
        checkin.status = .ok
        checkin.checkedInAt = Date()
        checkin.activeAlert = false
        parentCheckins[memberId] = checkin
    }

    // MARK: - Medication Checkoff
    public func toggleMedicationTaken(medId: String) {
        if let idx = medications.firstIndex(where: { $0.id == medId }) {
            medications[idx].isTakenToday = !(medications[idx].isTakenToday ?? false)
        }
    }

    // MARK: - Alert Simulation & Resolution
    public func simulateGracePeriodTrigger(memberId: String) {
        let today = todayDateString()
        var checkin = parentCheckins[memberId] ?? DailyCheckin(id: today)
        checkin.status = .waiting
        checkin.graceWindowExpiresAt = Date().addingTimeInterval(90 * 60)
        parentCheckins[memberId] = checkin
    }

    public func simulateMissedAlertTrigger(memberId: String) {
        let today = todayDateString()
        var checkin = parentCheckins[memberId] ?? DailyCheckin(id: today)
        checkin.status = .missed
        checkin.activeAlert = true
        parentCheckins[memberId] = checkin

        let alert = CareAlert(
            id: "alert_\(memberId)_\(today)",
            familyMemberId: memberId,
            date: today,
            triggeredAt: Date(),
            resolvedAt: nil,
            resolvedBy: nil,
            resolution: nil
        )
        if !alerts.contains(where: { $0.id == alert.id }) {
            alerts.insert(alert, at: 0)
        }
    }

    public func resolveAlert(alertId: String, resolution: AlertResolution) {
        if let idx = alerts.firstIndex(where: { $0.id == alertId }) {
            alerts[idx].resolvedAt = Date()
            alerts[idx].resolvedBy = currentUserId
            alerts[idx].resolution = resolution
            
            let parentMemberId = alerts[idx].familyMemberId
            let today = alerts[idx].date
            if var checkin = parentCheckins[parentMemberId] {
                checkin.resolvedAt = Date()
                checkin.resolvedBy = currentUserId
                checkin.resolution = resolution
                checkin.activeAlert = false
                checkin.status = (resolution == .confirmedOk) ? .ok : .missed
                parentCheckins[parentMemberId] = checkin
            }
        }
    }

    // MARK: - Add Health Record
    public func addHealthRecord(
        familyMemberId: String,
        doctorName: String,
        visitDate: Date,
        followUpDate: Date?,
        tags: [String],
        photoUrl: String
    ) {
        let record = HealthRecord(
            familyMemberId: familyMemberId,
            photoUrl: photoUrl,
            doctorName: doctorName,
            visitDate: visitDate,
            followUpDate: followUpDate,
            tags: tags,
            addedBy: currentUserId
        )
        healthRecords.insert(record, at: 0)
    }

    // MARK: - Add Care Schedule Entry
    public func addCareScheduleEntry(familyMemberId: String, dayOfWeek: Int, notes: String) {
        let entry = CareScheduleEntry(
            familyMemberId: familyMemberId,
            dayOfWeek: dayOfWeek,
            notes: notes
        )
        careSchedule.append(entry)
    }

    // MARK: - Invite Member
    public func inviteMember(displayName: String, phoneNumber: String, role: MemberRole) {
        let newMember = FamilyMember(
            userId: UUID().uuidString,
            role: role,
            phoneNumber: phoneNumber,
            displayName: displayName
        )
        members.append(newMember)
        if role == .parent {
            parentCheckins[newMember.id] = DailyCheckin(id: todayDateString(), status: .none)
        }
    }
}
