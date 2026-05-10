import SwiftUI
import UIKit

private enum MoodRecordFont {
    static let headingSemi = "Inter_24pt-SemiBold"
    static let semi18 = "Inter_18pt-SemiBold"
    static let regular18 = "Inter_18pt-Regular"
}

private let moodRecordCyan = Color(red: 0, green: 212 / 255, blue: 1)


struct MoodRecordingSheetView: View {
    let mood: ReefMoodKind
    let onBack: () -> Void
    let onDismiss: () -> Void
    let onAddToReef: (_ note: String, _ intensity: Int) -> Void

    @State private var note: String = ""
    @State private var intensity: Double = 2

    private let cardMaxWidth: CGFloat = 361
    private let cardDesignHeight: CGFloat = 653.34
    private let cardCorner: CGFloat = 24
    private let pad: CGFloat = 24.6203
    private let headerGap: CGFloat = 23.99

    var body: some View {
        GeometryReader { geo in
            let safeTop = geo.safeAreaInsets.top
            let safeBottom = geo.safeAreaInsets.bottom
            let isCompact = geo.size.height < 700 || geo.size.width < 360
            let horizontalMargin: CGFloat = isCompact ? 12 : 16
            let padUse = isCompact ? min(pad, 18) : pad
            let headerGapUse = isCompact ? max(12, headerGap * 0.55) : headerGap
            let verticalMargin: CGFloat = isCompact ? 10 : 18
            let maxCardByScreen = geo.size.height - safeTop - safeBottom - verticalMargin * 2
            let cardW = min(cardMaxWidth, geo.size.width - horizontalMargin * 2)
            let cardH = min(cardDesignHeight, max(340, maxCardByScreen))
            let innerSpacing: CGFloat = isCompact ? 16 : 24

            ZStack {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        ReefUISounds.shared.playButtonTap()
                        onDismiss()
                    }

                VStack(spacing: headerGapUse) {
                    headerRow(cardWidth: cardW, compact: isCompact)

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: innerSpacing) {
                            backAndEmojiRow(compact: isCompact)
                            titleBlock(compact: isCompact)
                            noteField(compact: isCompact)
                            intensityBlock(width: cardW - padUse * 2, compact: isCompact)
                        }
                        .padding(.bottom, isCompact ? 8 : 12)
                    }
                    .frame(maxHeight: .infinity)

                    addToReefButton(width: cardW - padUse * 2, compact: isCompact)
                }
                .padding(.top, padUse)
                .padding(.horizontal, padUse)
                .padding(.bottom, padUse + 0.63)
                .frame(width: cardW, height: cardH)
                .background(Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255).opacity(0.95))
                .clipShape(RoundedRectangle(cornerRadius: cardCorner, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: cardCorner, style: .continuous)
                        .stroke(Color.white.opacity(0.2), lineWidth: 0.63)
                )
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .ignoresSafeArea()
    }

    private func headerRow(cardWidth _: CGFloat, compact: Bool) -> some View {
        HStack(alignment: .center) {
            Text("How are you feeling?")
                .font(.custom(MoodRecordFont.headingSemi, size: compact ? 18 : 20))
                .kerning(-0.449219)
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.75)

            Spacer(minLength: compact ? 8 : 16)

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 23.99, height: 23.99)
                    .frame(width: 39.97, height: 39.97)
                    .contentShape(Rectangle())
            }
            .buttonStyle(ReefSoundPlainButtonStyle())
            .accessibilityLabel("Close")
        }
    }

    private func backAndEmojiRow(compact: Bool) -> some View {
        let emojiPts: CGFloat = compact ? 52 : 64
        let rowMinH: CGFloat = compact ? 58 : 72
        return ZStack {
            Text(mood.emoji)
                .font(.system(size: emojiPts))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .shadow(color: mood.glow.opacity(0.6), radius: compact ? 8 : 12)
                .frame(maxWidth: .infinity)

            HStack {
                Button(action: onBack) {
                    Text("← Back")
                        .font(.custom(MoodRecordFont.semi18, size: compact ? 15 : 16))
                        .kerning(-0.3125)
                        .foregroundStyle(moodRecordCyan)
                }
                .buttonStyle(ReefSoundPlainButtonStyle())

                Spacer()
            }
        }
        .frame(minHeight: rowMinH)
    }

    private func titleBlock(compact: Bool) -> some View {
        VStack(spacing: compact ? 6 : 7.99) {
            Text(mood.title)
                .font(.custom(MoodRecordFont.semi18, size: compact ? 16 : 18))
                .kerning(-0.439453)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.85)
                .frame(maxWidth: .infinity)

            Text(mood.notePrompt)
                .font(.custom(MoodRecordFont.regular18, size: compact ? 13 : 14))
                .kerning(-0.150391)
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.9)
                .frame(maxWidth: .infinity)
        }
    }

    private func noteField(compact: Bool) -> some View {
        let fontSize: CGFloat = compact ? 15 : 16
        let font = UIFont(name: "Inter_18pt-Regular", size: fontSize) ?? .systemFont(ofSize: fontSize)
        let minEditorH: CGFloat = compact ? 56 : 72
        let outerMinH: CGFloat = compact ? 88 : 105.24
        let fieldPad: CGFloat = compact ? 12 : 16
        return ZStack(alignment: .topLeading) {
            if note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text("Optional note (max 120 characters)")
                    .font(.custom(MoodRecordFont.regular18, size: fontSize))
                    .kerning(-0.3125)
                    .foregroundStyle(.white.opacity(0.4))
                    .padding(.top, compact ? 8 : 10)
                    .padding(.leading, 6)
                    .allowsHitTesting(false)
            }

            ReturnKeyDismissesTextEditor(
                text: $note,
                font: font,
                textColor: UIColor.white.withAlphaComponent(0.95),
                maxLength: 120
            )
            .frame(minHeight: minEditorH)
            .padding(.horizontal, 2)
            .padding(.vertical, compact ? 4 : 6)
        }
        .padding(fieldPad)
        .frame(minHeight: outerMinH)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.2), lineWidth: 0.63)
        )
    }

    private func intensityBlock(width: CGFloat, compact: Bool) -> some View {
        let blockSpacing: CGFloat = compact ? 16 : 22
        let innerSpacing: CGFloat = compact ? 10 : 14
        let emojiBelow: CGFloat = compact ? 40 : 48
        let emojiFrameH: CGFloat = compact ? 44 : 52
        return VStack(alignment: .leading, spacing: blockSpacing) {
            HStack {
                Text("Intensity")
                    .font(.custom(MoodRecordFont.regular18, size: compact ? 15 : 16))
                    .kerning(-0.3125)
                    .foregroundStyle(.white.opacity(0.7))

                Spacer()

                Text("\(Int(intensity))/5")
                    .font(.custom(MoodRecordFont.regular18, size: compact ? 15 : 16))
                    .kerning(-0.3125)
                    .foregroundStyle(moodRecordCyan)
            }

            VStack(spacing: innerSpacing) {
                GeometryReader { geo in
                    let w = geo.size.width
                    let progress = intensity / 5

                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 7.99)

                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [mood.accent, mood.accent.opacity(0.92)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(8, CGFloat(progress) * w), height: 7.99)
                    }
                    .frame(height: 7.99)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { gesture in
                                intensity = snappedIntensity(x: gesture.location.x, stripWidth: w)
                            }
                    )
                }
                .frame(height: 7.99)

                Text(mood.emoji)
                    .font(.system(size: emojiBelow))
                    .lineLimit(1)
                    .shadow(color: mood.glow.opacity(0.6), radius: compact ? 8 : 12)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .frame(height: emojiFrameH)
            }
        }
        .frame(width: width)
    }

    
    private func snappedIntensity(x: CGFloat, stripWidth w: CGFloat) -> Double {
        guard w > 1 else { return intensity }
        let clampedX = max(0, min(w, x))
        let raw = (clampedX / w) * 5
        return max(1, min(5, round(raw)))
    }

    private func addToReefButton(width: CGFloat, compact: Bool) -> some View {
        let btnH: CGFloat = compact ? 50 : 55.98
        let fontSize: CGFloat = compact ? 15 : 16
        return Button {
            let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
            onAddToReef(trimmed, Int(intensity))
        } label: {
            Text("Settle into reef")
                .font(.custom(MoodRecordFont.semi18, size: fontSize))
                .kerning(-0.3125)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: btnH)
                .background(
                    LinearGradient(
                        colors: [mood.accent, mood.ctaGradientBottom],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Capsule())
                .shadow(color: mood.accent.opacity(0.55), radius: compact ? 10 : 15, y: 0)
        }
        .buttonStyle(ReefSoundPlainButtonStyle())
        .frame(width: width)
    }
}

#Preview {
    MoodRecordingSheetView(mood: .calm, onBack: {}, onDismiss: {}, onAddToReef: { _, _ in })
}
