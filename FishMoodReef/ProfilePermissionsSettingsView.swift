import SwiftUI
import UIKit
import UserNotifications

private enum PermissionsScreenDesign {
    static let refWidth: CGFloat = 392.98
    static let refHeight: CGFloat = 852.72
    static let horizontalInset: CGFloat = 23.9905
    static let topPad: CGFloat = 23.9905
    static let sectionGap: CGFloat = 23.99
    static let cardCorner: CGFloat = 16
    static let hairline: CGFloat = 0.629776
    static let glassFill = Color.white.opacity(0.1)
    static let glassStroke = Color.white.opacity(0.2)
    static let reefImage = "Container-11"
    static let navy = Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255)
    static let tealTint = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
    static let violetTint = Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255)
    static let cyan = Color(red: 0, green: 212 / 255, blue: 1)
    static let teal = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
}

private enum PermissionsScreenFont {
    static let semi20 = "Inter_24pt-SemiBold"
    static let semi16 = "Inter_18pt-SemiBold"
    static let regular14 = "Inter_18pt-Regular"
}


struct ProfilePermissionsSettingsView: View {
    var bottomContentInset: CGFloat = 140

    @Environment(\.dismiss) private var dismiss

    @State private var authStatus: UNAuthorizationStatus = .notDetermined

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / PermissionsScreenDesign.refWidth
            let sy = geo.size.height / PermissionsScreenDesign.refHeight
            let s = min(sx, sy)

            ZStack(alignment: .top) {
                permissionsBackground(width: geo.size.width, height: geo.size.height)
                    .ignoresSafeArea(edges: [.top, .bottom])

                topSafeAreaBlend(safeTop: geo.safeAreaInsets.top, sy: sy)
                    .ignoresSafeArea(edges: .top)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: PermissionsScreenDesign.sectionGap * sy) {
                        headerRow(s: s, sy: sy)

                        VStack(alignment: .leading, spacing: 12 * sy) {
                            Text("Notifications")
                                .font(.custom(PermissionsScreenFont.semi16, size: 16 * s))
                                .kerning(-0.3125)
                                .foregroundColor(.white)

                            Text(statusDescription)
                                .font(.custom(PermissionsScreenFont.regular14, size: 14 * s))
                                .kerning(-0.150391)
                                .foregroundColor(.white.opacity(0.55))
                                .fixedSize(horizontal: false, vertical: true)

                            Button(action: requestNotifications) {
                                Text("Allow reminders")
                                    .font(.custom(PermissionsScreenFont.semi16, size: 16 * s))
                                    .kerning(-0.3125)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16 * sy)
                                    .background(
                                        Capsule()
                                            .fill(
                                                LinearGradient(
                                                    colors: [PermissionsScreenDesign.cyan, PermissionsScreenDesign.teal],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                    )
                            }
                            .buttonStyle(ReefSoundPlainButtonStyle())

                            Button(action: openSystemSettings) {
                                Text("Open System Settings")
                                    .font(.custom(PermissionsScreenFont.semi16, size: 16 * s))
                                    .kerning(-0.3125)
                                    .foregroundColor(PermissionsScreenDesign.cyan)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14 * sy)
                                    .background(Color.white.opacity(0.06))
                                    .clipShape(Capsule())
                                    .overlay(
                                        Capsule()
                                            .stroke(Color.white.opacity(0.2), lineWidth: PermissionsScreenDesign.hairline)
                                    )
                            }
                            .buttonStyle(ReefSoundPlainButtonStyle())
                        }
                        .padding(PermissionsScreenDesign.cardCorner * s)
                        .background(glassCard(corner: PermissionsScreenDesign.cardCorner * s))

                        Text("Fish Mood Reef does not require location, camera, or contacts. Only notification permission is used for weekly reef reminders.")
                            .font(.custom(PermissionsScreenFont.regular14, size: 14 * s))
                            .kerning(-0.150391)
                            .foregroundColor(.white.opacity(0.45))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, PermissionsScreenDesign.horizontalInset * sx)
                    .padding(.top, geo.safeAreaInsets.top + PermissionsScreenDesign.topPad * sy)
                    .padding(.bottom, bottomContentInset + geo.safeAreaInsets.bottom)
                }
                .scrollContentBackground(.hidden)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .toolbar(.hidden, for: .navigationBar)
        .tint(.white)
        .onAppear(perform: refreshNotificationStatus)
    }

    private var statusDescription: String {
        switch authStatus {
        case .authorized, .provisional, .ephemeral:
            return "Reminders are enabled. We schedule a gentle Monday prompt when your reef week begins."
        case .denied:
            return "Notifications are off. Enable them in Settings to get weekly aquarium updates."
        case .notDetermined:
            return "Tap below so we can ask iOS for notification access."
        @unknown default:
            return "Notification status unknown."
        }
    }

    private func refreshNotificationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                authStatus = settings.authorizationStatus
            }
        }
    }

    private func requestNotifications() {
        ReefNotificationScheduler.shared.requestAuthorization { _ in
            refreshNotificationStatus()
            ReefNotificationScheduler.shared.rescheduleFromSavedPrefs()
        }
    }

    private func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    private func topSafeAreaBlend(safeTop: CGFloat, sy: CGFloat) -> some View {
        let featherH = safeTop + 88 * sy
        return LinearGradient(
            stops: [
                .init(color: PermissionsScreenDesign.navy.opacity(0.92), location: 0),
                .init(color: PermissionsScreenDesign.navy.opacity(0.55), location: 0.28),
                .init(color: PermissionsScreenDesign.navy.opacity(0.22), location: 0.58),
                .init(color: PermissionsScreenDesign.tealTint.opacity(0.06), location: 0.82),
                .init(color: Color.clear, location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: featherH)
        .frame(maxWidth: .infinity, alignment: .top)
        .allowsHitTesting(false)
    }

    private func permissionsBackground(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            PermissionsScreenDesign.navy

            LinearGradient(
                stops: [
                    .init(color: PermissionsScreenDesign.navy, location: 0),
                    .init(color: PermissionsScreenDesign.tealTint.opacity(0.1), location: 0.5),
                    .init(color: PermissionsScreenDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Image(PermissionsScreenDesign.reefImage)
                .resizable()
                .scaledToFill()
                .brightness(-0.06)
                .frame(width: width, height: height)
                .clipped()
                .blendMode(.multiply)
                .opacity(0.92)

            LinearGradient(
                stops: [
                    .init(color: PermissionsScreenDesign.navy.opacity(0.35), location: 0),
                    .init(color: Color.clear, location: 0.45),
                    .init(color: PermissionsScreenDesign.tealTint.opacity(0.08), location: 0.72),
                    .init(color: PermissionsScreenDesign.violetTint.opacity(0.06), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            LinearGradient(
                stops: [
                    .init(color: PermissionsScreenDesign.navy, location: 0),
                    .init(color: Color.clear, location: 0.42),
                    .init(color: PermissionsScreenDesign.tealTint.opacity(0.1), location: 0.62),
                    .init(color: PermissionsScreenDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
        .allowsHitTesting(false)
    }

    private func headerRow(s: CGFloat, sy: CGFloat) -> some View {
        HStack(spacing: 15.99 * s) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17 * s, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 39.97 * s, height: 39.97 * s)
                    .contentShape(Circle())
            }
            .buttonStyle(ReefSoundPlainButtonStyle())

            Text("Permissions")
                .font(.custom(PermissionsScreenFont.semi20, size: 20 * s))
                .kerning(-0.449219)
                .foregroundColor(.white)

            Spacer(minLength: 0)
        }
        .frame(height: 39.97 * s)
    }

    private func glassCard(corner: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: corner, style: .continuous)
            .fill(PermissionsScreenDesign.glassFill)
            .overlay(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .stroke(PermissionsScreenDesign.glassStroke, lineWidth: PermissionsScreenDesign.hairline)
            )
    }
}
