import SwiftUI

// MARK: - Family Circle View
// Screen 2b: List of members, roles (parent/child), invite by phone number.

public struct FamilyCircleView: View {
    @ObservedObject var service: FirebaseService
    @State private var showingInviteSheet: Bool = false

    public init(service: FirebaseService = .shared) {
        self.service = service
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header Card
                    VStack(alignment: .leading, spacing: 6) {
                        Text(service.currentFamily.name)
                            .font(.familyHeadingLarge())
                            .foregroundColor(Color.ccInk)
                        Text("Private family coordination circle")
                            .font(.familyCaption())
                            .foregroundColor(Color.ccInk.opacity(0.6))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.top, 16)

                    // Members List
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("Circle Members (\(service.members.count))")
                                .font(.familyHeadingMedium())
                                .foregroundColor(Color.ccInk)
                            Spacer()
                        }
                        .padding(.horizontal, 24)

                        VStack(spacing: 12) {
                            ForEach(service.members) { member in
                                HStack(spacing: 16) {
                                    Circle()
                                        .fill(member.role == .parent ? Color.ccHearth.opacity(0.15) : Color.ccLinen)
                                        .frame(width: 48, height: 48)
                                        .overlay(
                                            Text(String(member.displayName.prefix(1)))
                                                .font(.familyHeadingMedium())
                                                .foregroundColor(member.role == .parent ? Color.ccHearth : Color.ccInk)
                                        )

                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(member.displayName)
                                            .font(.familyBodyBold())
                                            .foregroundColor(Color.ccInk)

                                        Text(member.phoneNumber)
                                            .font(.familyNumeral(size: 13))
                                            .foregroundColor(Color.ccInk.opacity(0.55))
                                    }

                                    Spacer()

                                    Text(member.role == .parent ? "Parent" : "Child")
                                        .font(.familyCaption())
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(member.role == .parent ? Color.ccHearth.opacity(0.12) : Color.ccInk.opacity(0.06))
                                        .foregroundColor(member.role == .parent ? Color.ccHearth : Color.ccInk)
                                        .clipShape(Capsule())
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Color.ccLinen)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.ccHairline, lineWidth: 1)
                                )
                            }
                        }
                        .padding(.horizontal, 24)
                    }

                    // Invite Affordance
                    Button(action: {
                        showingInviteSheet = true
                    }) {
                        HStack {
                            Image(systemName: "person.badge.plus")
                                .font(.system(size: 18))
                            Text("Invite Member by Phone")
                                .font(.familyBodyBold())
                        }
                        .foregroundColor(Color.ccPaper)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.ccInk)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 12)

                    Spacer(minLength: 40)
                }
            }
            .paperBackground()
            .sheet(isPresented: $showingInviteSheet) {
                InviteMemberSheet(service: service)
            }
        }
    }
}

// MARK: - Invite Member Sheet
struct InviteMemberSheet: View {
    @ObservedObject var service: FirebaseService
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var phone: String = ""
    @State private var selectedRole: MemberRole = .parent

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Member Details").font(.familyCaption())) {
                    TextField("Full Name (e.g. Grandma Rose)", text: $name)
                        .font(.familyBody())

                    TextField("Phone Number (e.g. +1 555 123 4567)", text: $phone)
                        .font(.familyBody())
                        .keyboardType(.phonePad)

                    Picker("Role", selection: $selectedRole) {
                        Text("Parent").tag(MemberRole.parent)
                        Text("Child / Caregiver").tag(MemberRole.child)
                    }
                    .font(.familyBody())
                }
            }
            .navigationTitle("Invite to Circle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.familyBody())
                    .foregroundColor(Color.ccInk)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Send Invite") {
                        guard !name.isEmpty, !phone.isEmpty else { return }
                        service.inviteMember(displayName: name, phoneNumber: phone, role: selectedRole)
                        dismiss()
                    }
                    .font(.familyBodyBold())
                    .foregroundColor(Color.ccHearth)
                    .disabled(name.isEmpty || phone.isEmpty)
                }
            }
        }
    }
}
