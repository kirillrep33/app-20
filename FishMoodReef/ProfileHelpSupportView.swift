import SwiftUI
import UIKit


private enum HelpSupportDesign {
    static let refWidth: CGFloat = 392.98
    static let refHeight: CGFloat = 852.72
    static let horizontalInset: CGFloat = 23.9905
    static let topPad: CGFloat = 23.9905
    static let sectionGap: CGFloat = 23.99
    static let blockGap: CGFloat = 15.99
    static let contactTopPad: CGFloat = 24.6203
    static let cardCorner: CGFloat = 16
    static let hairline: CGFloat = 0.629776
    static let faqRowInnerPadV: CGFloat = 20
    static let faqRowInnerPadH: CGFloat = 19.9954
    static let faqRowMinInnerH: CGFloat = 63.99
    static let emailFieldH: CGFloat = 57.24
    static let messageFieldH: CGFloat = 153.24
    static let sendButtonH: CGFloat = 55.98
    static let glassFill = Color.white.opacity(0.1)
    static let fieldFill = Color.white.opacity(0.05)
    static let reefImage = "Container-11"
    static let navy = Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255)
    static let tealTint = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
    static let violetTint = Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255)
    static let cyan = Color(red: 0, green: 212 / 255, blue: 1)
    static let sendGradient = LinearGradient(
        colors: [
            Color(red: 0, green: 212 / 255, blue: 1),
            Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

private enum HelpSupportFont {
    static let semi20 = "Inter_24pt-SemiBold"
    static let semi18 = "Inter_18pt-SemiBold"
    static let semi16 = "Inter_18pt-SemiBold"
    static let semi14 = "Inter_18pt-SemiBold"
    static let regular16 = "Inter_18pt-Regular"
    static let regular14 = "Inter_18pt-Regular"
}

private enum HelpSupportPersistence {
    static let lastMessageKey = "fishMoodReef.helpSupport.lastMessage.v1"

    struct Payload: Codable {
        var email: String
        var message: String
        var sentAt: TimeInterval
    }
}

struct ProfileHelpSupportView: View {
    var bottomContentInset: CGFloat = 140
    var onBack: () -> Void

    @State private var supportEmail = ""
    @State private var message = ""
    @State private var expandedFAQIndex: Int?
    @State private var showMessageSavedConfirm = false

    private let messageMaxLength = 2000

    private let faqs: [(String, String)] = [
        (
            "How do I add a mood?",
            "Go to the Reef tab and tap the + button at the bottom center. Pick the fish that matches your mood, add an optional note, adjust intensity, then confirm."
        ),
        (
            "What happens to my fish each week?",
            "At the end of each week, your fish swim away and you start fresh with a new reef. Your history is saved in the Calendar and Analytics screens."
        ),
        (
            "Can I edit or delete a mood entry?",
            "Currently, mood entries cannot be edited once added. You can view your history in the Calendar screen by tapping on any day."
        ),
        (
            "How does meditation mode work?",
            "Meditation mode guides you through breathing exercises with visual animations. Select your duration (3, 5, or 10 minutes) and follow the fish as it expands and contracts."
        ),
        (
            "Is my data private?",
            "Yes. Mood entries and profile fields you edit are stored locally on this device. The app does not send them to our servers."
        ),
        (
            "How do I export my data?",
            "Open Settings → Privacy & Data, then choose Export mood entries (JSON), Export app settings (JSON), or Export reef week archives (JSON) from the menu."
        )
    ]

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / HelpSupportDesign.refWidth
            let sy = geo.size.height / HelpSupportDesign.refHeight
            let s = min(sx, sy)

            ZStack(alignment: .top) {
                helpBackground(width: geo.size.width, height: geo.size.height)
                    .ignoresSafeArea(edges: [.top, .bottom])

                topSafeAreaBlend(safeTop: geo.safeAreaInsets.top, sy: sy)
                    .ignoresSafeArea(edges: .top)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: HelpSupportDesign.sectionGap * sy) {
                        headerRow(s: s, sy: sy)
                        faqSection(sx: sx, sy: sy, s: s)
                        contactSection(sx: sx, sy: sy, s: s)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, HelpSupportDesign.horizontalInset * sx)
                    .padding(.top, geo.safeAreaInsets.top + HelpSupportDesign.topPad * sy)
                    .padding(.bottom, bottomContentInset + geo.safeAreaInsets.bottom)
                }
                .scrollContentBackground(.hidden)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .toolbar(.hidden, for: .navigationBar)
        .tint(.white)
        .alert("Message saved", isPresented: $showMessageSavedConfirm) {
            Button("OK", role: .cancel) {
                ReefUISounds.shared.playButtonTap()
            }
        } message: {
            Text("We saved your message on this device. You can export mood history from Settings → Privacy & Data.")
        }
    }

    private func persistSupportMessageLocally() {
        let payload = HelpSupportPersistence.Payload(
            email: supportEmail.trimmingCharacters(in: .whitespacesAndNewlines),
            message: message.trimmingCharacters(in: .whitespacesAndNewlines),
            sentAt: Date().timeIntervalSince1970
        )
        guard let data = try? JSONEncoder().encode(payload) else { return }
        UserDefaults.standard.set(data, forKey: HelpSupportPersistence.lastMessageKey)
        showMessageSavedConfirm = true
    }

    private func topSafeAreaBlend(safeTop: CGFloat, sy: CGFloat) -> some View {
        let featherH = safeTop + 88 * sy
        return LinearGradient(
            stops: [
                .init(color: HelpSupportDesign.navy.opacity(0.92), location: 0),
                .init(color: HelpSupportDesign.navy.opacity(0.55), location: 0.28),
                .init(color: HelpSupportDesign.navy.opacity(0.22), location: 0.58),
                .init(color: HelpSupportDesign.tealTint.opacity(0.06), location: 0.82),
                .init(color: Color.clear, location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: featherH)
        .frame(maxWidth: .infinity, alignment: .top)
        .allowsHitTesting(false)
    }

    private func helpBackground(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            HelpSupportDesign.navy

            LinearGradient(
                stops: [
                    .init(color: HelpSupportDesign.navy, location: 0),
                    .init(color: HelpSupportDesign.tealTint.opacity(0.1), location: 0.5),
                    .init(color: HelpSupportDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Image(HelpSupportDesign.reefImage)
                .resizable()
                .scaledToFill()
                .brightness(-0.06)
                .frame(width: width, height: height)
                .clipped()
                .blendMode(.multiply)
                .opacity(0.92)

            LinearGradient(
                stops: [
                    .init(color: HelpSupportDesign.navy.opacity(0.35), location: 0),
                    .init(color: Color.clear, location: 0.45),
                    .init(color: HelpSupportDesign.tealTint.opacity(0.08), location: 0.72),
                    .init(color: HelpSupportDesign.violetTint.opacity(0.06), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            LinearGradient(
                stops: [
                    .init(color: HelpSupportDesign.navy, location: 0),
                    .init(color: Color.clear, location: 0.42),
                    .init(color: HelpSupportDesign.tealTint.opacity(0.1), location: 0.62),
                    .init(color: HelpSupportDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
        .allowsHitTesting(false)
    }

    private func headerRow(s: CGFloat, sy: CGFloat) -> some View {
        HStack(spacing: HelpSupportDesign.blockGap * s) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17 * s, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 39.97 * s, height: 39.97 * s)
                    .contentShape(Circle())
            }
            .buttonStyle(ReefSoundPlainButtonStyle())

            Text("Help & Support")
                .font(.custom(HelpSupportFont.semi20, size: 20 * s))
                .kerning(-0.449219)
                .foregroundColor(.white)

            Spacer(minLength: 0)
        }
        .frame(height: 39.97 * s)
    }

    private func faqSection(sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: HelpSupportDesign.blockGap * sy) {
            Text("Frequently Asked Questions")
                .font(.custom(HelpSupportFont.semi18, size: 18 * s))
                .kerning(-0.439453)
                .foregroundColor(.white)

            ForEach(Array(faqs.enumerated()), id: \.offset) { idx, item in
                faqRow(index: idx, title: item.0, answer: item.1, sx: sx, sy: sy, s: s)
            }
        }
    }

    private func faqRow(index: Int, title: String, answer: String, sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        let corner = HelpSupportDesign.cardCorner * s
        let isExpanded = expandedFAQIndex == index

        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    expandedFAQIndex = isExpanded ? nil : index
                }
            } label: {
                HStack(alignment: .center, spacing: HelpSupportDesign.blockGap * s) {
                    Text(title)
                        .font(.custom(HelpSupportFont.semi16, size: 16 * s))
                        .kerning(-0.3125)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 13 * s, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.5))
                        .frame(width: 20 * s, height: 20 * s)
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                }
                .padding(.vertical, HelpSupportDesign.faqRowInnerPadV * s)
                .padding(.horizontal, HelpSupportDesign.faqRowInnerPadH * sx)
                .frame(minHeight: HelpSupportDesign.faqRowMinInnerH * sx)
                .contentShape(Rectangle())
            }
            .buttonStyle(ReefSoundPlainButtonStyle())

            if isExpanded {
                Text(answer)
                    .font(.custom(HelpSupportFont.regular14, size: 14 * s))
                    .kerning(-0.150391)
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.horizontal, HelpSupportDesign.faqRowInnerPadH * sx)
                    .padding(.bottom, HelpSupportDesign.faqRowInnerPadV * s)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(HelpSupportDesign.glassFill)
                .overlay(
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .stroke(Color.white.opacity(0.2), lineWidth: HelpSupportDesign.hairline)
                )
        )
    }

    private func fieldChrome(corner: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: corner, style: .continuous)
            .fill(HelpSupportDesign.fieldFill)
            .overlay(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .stroke(Color.white.opacity(0.2), lineWidth: HelpSupportDesign.hairline)
            )
    }

    private func contactSection(sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        let corner = HelpSupportDesign.cardCorner * s

        return VStack(alignment: .leading, spacing: HelpSupportDesign.blockGap * sy) {
            Text("Contact Support")
                .font(.custom(HelpSupportFont.semi18, size: 18 * s))
                .kerning(-0.439453)
                .foregroundColor(.white)

            VStack(alignment: .leading, spacing: HelpSupportDesign.blockGap * sy) {
                VStack(alignment: .leading, spacing: 5.04 * sy) {
                    Text("Email")
                        .font(.custom(HelpSupportFont.semi14, size: 14 * s))
                        .kerning(-0.150391)
                        .foregroundColor(.white.opacity(0.7))

                    TextField("", text: $supportEmail, prompt: Text(verbatim: "ocean.explorer@reef.app").foregroundColor(Color.white.opacity(0.4)))
                        .font(.custom(HelpSupportFont.regular16, size: 16 * s))
                        .kerning(-0.3125)
                        .foregroundColor(.white)
                        .tint(.white)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                        .onSubmit { KeyboardDismiss.dismiss() }
                        .padding(16 * s)
                        .frame(height: HelpSupportDesign.emailFieldH * sx)
                        .background(fieldChrome(corner: corner))
                }

                VStack(alignment: .leading, spacing: 5.04 * sy) {
                    Text("Message")
                        .font(.custom(HelpSupportFont.semi14, size: 14 * s))
                        .kerning(-0.150391)
                        .foregroundColor(.white.opacity(0.7))

                    ZStack(alignment: .topLeading) {
                        if message.isEmpty {
                            Text("How can we help you?")
                                .font(.custom(HelpSupportFont.regular16, size: 16 * s))
                                .kerning(-0.3125)
                                .foregroundColor(Color.white.opacity(0.4))
                                .padding(16 * s)
                                .allowsHitTesting(false)
                        }

                        ReturnKeyDismissesTextEditor(
                            text: $message,
                            font: UIFont(name: "Inter_18pt-Regular", size: 16 * s) ?? .systemFont(ofSize: 16 * s),
                            textColor: .white,
                            maxLength: messageMaxLength
                        )
                        .padding(.horizontal, 12 * s)
                        .padding(.vertical, 12 * s)
                        .frame(height: HelpSupportDesign.messageFieldH * sx)
                    }
                    .background(fieldChrome(corner: corner))
                    .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
                }

                Button(action: persistSupportMessageLocally) {
                    HStack(spacing: 7.99 * s) {
                        Image(systemName: "paperplane")
                            .font(.system(size: 14 * s, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 20 * s, height: 20 * s)

                        Text("Send Message")
                            .font(.custom(HelpSupportFont.semi16, size: 16 * s))
                            .kerning(-0.3125)
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: HelpSupportDesign.sendButtonH * sx)
                    .background(
                        Capsule(style: .continuous)
                            .fill(HelpSupportDesign.sendGradient)
                            .shadow(color: HelpSupportDesign.cyan.opacity(0.5), radius: 15, x: 0, y: 0)
                    )
                }
                .buttonStyle(ReefSoundPlainButtonStyle())
            }
        }
        .padding(.top, HelpSupportDesign.contactTopPad * sy)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.white.opacity(0.1))
                .frame(height: HelpSupportDesign.hairline)
                .frame(maxWidth: .infinity)
        }
    }
}
