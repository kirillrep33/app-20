import SwiftUI

private enum MoodPickFont {
    static let headingSemi = "Inter_24pt-SemiBold"
    static let labelSemi = "Inter_18pt-SemiBold"
}


struct AddFishMoodPickerView: View {
    let onDismiss: () -> Void
    let onSelectMood: (ReefMoodKind) -> Void

    private let cardMaxWidth: CGFloat = 361
    private let cardMaxHeight: CGFloat = 752.73
    private let cardCorner: CGFloat = 24
    private let pad: CGFloat = 24.6203
    private let headerGap: CGFloat = 23.99
    private let gridGap: CGFloat = 16

 
    private func moodGridLayout(innerWidth: CGFloat, gridBudget: CGFloat) -> (tileSide: CGFloat, gap: CGFloat) {
        var gap = gridGap
        var tileSideW = (innerWidth - gap) / 2
        var tileSideH = (gridBudget - 3 * gap) / 4
        var tileSide = min(tileSideW, tileSideH)
        if tileSide < 96 && gap > 12 {
            gap = 12
            tileSideW = (innerWidth - gap) / 2
            tileSideH = (gridBudget - 3 * gap) / 4
            tileSide = min(tileSideW, tileSideH)
        }
        if tileSide < 88 && gap > 10 {
            gap = 10
            tileSideW = (innerWidth - gap) / 2
            tileSideH = (gridBudget - 3 * gap) / 4
            tileSide = min(tileSideW, tileSideH)
        }
        return (tileSide, gap)
    }

    var body: some View {
        GeometryReader { geo in
            let safeTop = geo.safeAreaInsets.top
            let safeBottom = geo.safeAreaInsets.bottom
            let isCompact = geo.size.height < 700 || geo.size.width < 360
            let horizontalMargin: CGFloat = isCompact ? 12 : 16
            let padUse = isCompact ? min(pad, 18) : pad
            let headerGapUse = isCompact ? max(12, headerGap * 0.55) : headerGap
            let verticalMargin: CGFloat = isCompact ? 12 : 20
            let maxCardByScreen = geo.size.height - safeTop - safeBottom - verticalMargin * 2
            let cardW = min(cardMaxWidth, geo.size.width - horizontalMargin * 2)
            let innerW = cardW - padUse * 2
            let cardH = min(cardMaxHeight, max(320, maxCardByScreen))

            let headerBlock = cardW < 300 ? CGFloat(52) : CGFloat(42)
            let verticalChrome = padUse * 2 + 0.63 + headerBlock + headerGapUse
            let gridBudget = max(0, cardH - verticalChrome)
            let gridLayout = moodGridLayout(innerWidth: innerW, gridBudget: gridBudget)
            let tileSide = gridLayout.tileSide
            let gap = gridLayout.gap
            let gridHeight = 4 * tileSide + 3 * gap

            ZStack {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        ReefUISounds.shared.playButtonTap()
                        onDismiss()
                    }

                VStack(spacing: headerGapUse) {
                    HStack(alignment: .center) {
                        Text("How are you feeling?")
                            .font(.custom(MoodPickFont.headingSemi, size: isCompact ? 18 : 20))
                            .kerning(-0.449219)
                            .foregroundStyle(.white)
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)

                        Spacer(minLength: isCompact ? 8 : 16)

                        Button(action: onDismiss) {
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(.white)
                                .frame(width: 23.99, height: 23.99)
                                .frame(width: 39.97, height: 39.97)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(ReefSoundPlainButtonStyle())
                        .accessibilityLabel(Text("Close"))
                    }

                    ScrollView(.vertical, showsIndicators: false) {
                        LazyVGrid(
                            columns: [
                                GridItem(.fixed(tileSide), spacing: gap),
                                GridItem(.fixed(tileSide), spacing: gap)
                            ],
                            spacing: gap
                        ) {
                            ForEach(ReefMoodKind.allCases) { kind in
                                moodTile(kind, side: tileSide)
                            }
                        }
                        .padding(.bottom, 4)
                        .frame(minHeight: gridHeight)
                    }
                    .frame(maxHeight: .infinity)
                    .scrollDisabled(gridHeight <= gridBudget + 0.5)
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

    private func moodTile(_ kind: ReefMoodKind, side: CGFloat) -> some View {
        let emojiSize = max(26, min(52, side * 0.39))
        let labelSize = max(11, min(14, side * 0.105))
        let stackSpacing = max(4, min(10, side * 0.075))
        let innerVerticalPad = max(6, min(14, side * 0.11))

        return Button {
            onSelectMood(kind)
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: cardCorner, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [kind.fillTop, kind.fillBottom],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: cardCorner, style: .continuous)
                            .stroke(kind.border, lineWidth: 0.63)
                    )

                VStack(spacing: stackSpacing) {
                    Text(kind.emoji)
                        .font(.system(size: emojiSize))
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                        .shadow(color: kind.glow.opacity(0.65), radius: max(6, emojiSize * 0.22))

                    Text(kind.title)
                        .font(.custom(MoodPickFont.labelSemi, size: labelSize))
                        .kerning(-0.150391)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, innerVerticalPad)
            }
            .frame(width: side, height: side)
        }
        .buttonStyle(ReefSoundPlainButtonStyle())
        .accessibilityLabel(kind.title)
    }
}

#Preview {
    AddFishMoodPickerView(onDismiss: {}, onSelectMood: { _ in })
}
