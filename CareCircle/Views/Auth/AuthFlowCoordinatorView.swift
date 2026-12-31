import SwiftUI

public enum AuthStep {
    case welcome
    case phone
    case otp
    case profile
    case familySetup
    case notification
}

public struct AuthFlowCoordinatorView: View {
    @ObservedObject var service: FirebaseService
    public var onAuthComplete: (MemberRole) -> Void

    @State private var currentStep: AuthStep = .welcome
    @State private var phoneNumber: String = ""
    @State private var countryCode: String = "+1"
    @State private var otpCode: String = ""
    @State private var displayName: String = ""
    @State private var selectedRole: MemberRole = .child
    @State private var familyName: String = "The Johnsons"
    @State private var inviteCode: String = ""

    public init(service: FirebaseService, onAuthComplete: @escaping (MemberRole) -> Void) {
        self.service = service
        self.onAuthComplete = onAuthComplete
    }

    public var body: some View {
        ZStack {
            switch currentStep {
            case .welcome:
                WelcomeView(
                    onGetStarted: {
                        withAnimation { currentStep = .phone }
                    },
                    onHaveInviteCode: {
                        withAnimation { currentStep = .phone }
                    }
                )
                .transition(.asymmetric(insertion: .opacity, removal: .move(edge: .leading)))

            case .phone:
                PhoneLoginView(
                    phoneNumber: $phoneNumber,
                    countryCode: $countryCode,
                    onSendCode: {
                        withAnimation { currentStep = .otp }
                    },
                    onBack: {
                        withAnimation { currentStep = .welcome }
                    }
                )
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))

            case .otp:
                OTPVerificationView(
                    phoneNumber: "\(countryCode) \(phoneNumber)",
                    otpCode: $otpCode,
                    onVerify: {
                        withAnimation { currentStep = .profile }
                    },
                    onResend: {},
                    onBack: {
                        withAnimation { currentStep = .phone }
                    }
                )
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))

            case .profile:
                ProfileSetupView(
                    displayName: $displayName,
                    selectedRole: $selectedRole,
                    onContinue: {
                        withAnimation { currentStep = .familySetup }
                    },
                    onBack: {
                        withAnimation { currentStep = .otp }
                    }
                )
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))

            case .familySetup:
                FamilySetupView(
                    familyName: $familyName,
                    inviteCode: $inviteCode,
                    onCreateFamily: {
                        completeAuth()
                    },
                    onJoinFamily: {
                        completeAuth()
                    },
                    onBack: {
                        withAnimation { currentStep = .profile }
                    }
                )
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))

            case .notification:
                NotificationPermissionView(
                    role: selectedRole,
                    onContinue: {
                        finishFlow()
                    },
                    onSkip: {
                        finishFlow()
                    }
                )
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .opacity))
            }
        }
    }

    private func completeAuth() {
        withAnimation {
            currentStep = .notification
        }
    }

    private func finishFlow() {
        service.isAuthenticated = true
        service.currentUserId = "user_\(selectedRole == .parent ? "parent" : "child")_\(UUID().uuidString.prefix(6))"
        if !displayName.isEmpty {
            let newMember = FamilyMember(
                id: "member_\(service.currentUserId)",
                userId: service.currentUserId,
                role: selectedRole,
                phoneNumber: "\(countryCode)\(phoneNumber)",
                displayName: displayName
            )
            service.members.append(newMember)
        }
        onAuthComplete(selectedRole)
    }
}
