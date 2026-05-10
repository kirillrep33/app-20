import SwiftUI


struct NewWeekCelebrationOverlay: View {
    let emojis: [String]
    let onDismiss: () -> Void

    @State private var drift: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let travel = geo.size.width * 0.42

            ZStack {
                Color.black.opacity(0.72)
                    .ignoresSafeArea()

                VStack(spacing: 28) {
                    Text("New week. New reef.")
                        .font(.custom("Inter_24pt-SemiBold", size: 24))
                        .kerning(-0.38)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white)

                    Text("Your fish swam to the archive reef")
                        .font(.custom("Inter_18pt-Regular", size: 15))
                        .kerning(-0.2)
                        .foregroundColor(.white.opacity(0.72))
                        .multilineTextAlignment(.center)

                    HStack(spacing: 18) {
                        ForEach(Array(emojis.prefix(7).enumerated()), id: \.offset) { _, emoji in
                            Text(emoji)
                                .font(.system(size: 44))
                                .shadow(color: Color.white.opacity(0.35), radius: 8)
                                .offset(x: drift)
                        }
                    }
                    .padding(.top, 8)

                    Button(action: onDismiss) {
                        Text("Continue")
                            .font(.custom("Inter_18pt-SemiBold", size: 16))
                            .kerning(-0.3125)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color(red: 0, green: 212 / 255, blue: 1),
                                                Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )
                    }
                    .buttonStyle(ReefSoundPlainButtonStyle())
                    .padding(.horizontal, 36)
                    .padding(.top, 12)
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .onAppear {
                drift = -travel * 0.35
                withAnimation(.easeInOut(duration: 1.85).repeatCount(2, autoreverses: true)) {
                    drift = travel * 0.55
                }
            }
        }
        .ignoresSafeArea()
    }
}
