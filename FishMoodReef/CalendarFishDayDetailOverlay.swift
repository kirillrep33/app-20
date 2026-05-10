import SwiftUI


private enum CalendarFishDetailDesign {
    static let refWidth: CGFloat = 392.98
    static let refHeight: CGFloat = 852.72
    static let cardWidth: CGFloat = 215.42
    static let cardHeight: CGFloat = 304.18
    static let cardPadTopSides: CGFloat = 32.6204
    static let cardPadBottom: CGFloat = 0.629776
    static let cardCorner: CGFloat = 24
}

private enum CalendarFishDetailFont {
    static let semi18 = "Inter_18pt-SemiBold"
    static let regular16 = "Inter_18pt-Regular"
    static let regular14 = "Inter_18pt-Regular"
}

private enum CalendarFishDetailPalette {
    static let intensityFill = Color(red: 1, green: 200 / 255, blue: 87 / 255)
    static let scrimFill = Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255) 
}

struct CalendarFishDayDetailOverlay: View {
    let snapshot: ReefMoodSnapshot
    let date: Date
    let onDismiss: () -> Void

    private var captionText: String {
        let t = snapshot.note.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? "Nothing" : t
    }

    private var formattedDate: String {
        let cal = Calendar.current
        let y = cal.component(.year, from: date)
        let d = cal.component(.day, from: date)
        let mo = cal.component(.month, from: date)
        guard let anchor = cal.date(from: DateComponents(year: y, month: mo, day: d)) else {
            return "\(y)"
        }
        let weekdayF = DateFormatter()
        weekdayF.locale = Locale(identifier: "en_US_POSIX")
        weekdayF.dateFormat = "EEEE"
        let monthF = DateFormatter()
        monthF.locale = Locale(identifier: "en_US_POSIX")
        monthF.dateFormat = "MMMM"
        return "\(weekdayF.string(from: anchor)), \(monthF.string(from: anchor)) \(d), \(y)"
    }

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / CalendarFishDetailDesign.refWidth
            let sy = geo.size.height / CalendarFishDetailDesign.refHeight
            let s = min(sx, sy)

            ZStack {
                CalendarFishDetailPalette.scrimFill
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        ReefUISounds.shared.playButtonTap()
                        onDismiss()
                    }

                cardContent(sx: sx, sy: sy, s: s)
                    .frame(
                        width: CalendarFishDetailDesign.cardWidth * sx,
                        height: CalendarFishDetailDesign.cardHeight * sy
                    )
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
    }

    private func cardContent(sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        let pad = CalendarFishDetailDesign.cardPadTopSides * sx
        let bottomPad = CalendarFishDetailDesign.cardPadBottom * sy
        let corner = CalendarFishDetailDesign.cardCorner * sx

        return VStack(spacing: 0) {
            Text(snapshot.mood.emoji)
                .font(.system(size: 64 * s))
                .foregroundStyle(Color.black)
                .shadow(color: Color(red: 1, green: 247 / 255, blue: 0).opacity(0.6), radius: 24 * s)

            Text(snapshot.mood.title)
                .font(.custom(CalendarFishDetailFont.semi18, size: 18 * s))
                .kerning(-0.439453)
                .foregroundStyle(.white)
                .padding(.top, 12 * sy)

            Text(captionText)
                .font(.custom(CalendarFishDetailFont.regular16, size: 16 * s))
                .kerning(-0.3125)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.white.opacity(0.7))
                .padding(.top, 14 * sy)

            intensityRow(sx: sx, sy: sy, s: s)
                .padding(.top, 16 * sy)

            Text(formattedDate)
                .font(.custom(CalendarFishDetailFont.regular14, size: 14 * s))
                .kerning(-0.150391)
                .foregroundStyle(Color.white.opacity(0.4))
                .monospacedDigit()
                .padding(.top, 16 * sy)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, pad)
        .padding(.top, pad)
        .padding(.bottom, bottomPad)
        .background(Color.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .stroke(Color.white.opacity(0.2), lineWidth: 0.63)
        )
    }

    private func intensityRow(sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        let level = min(5, max(1, snapshot.intensity))
        let dot = 7.99 * s
        return HStack(alignment: .center, spacing: 7.99 * sx) {
            Text("Intensity:")
                .font(.custom(CalendarFishDetailFont.regular16, size: 16 * s))
                .kerning(-0.3125)
                .foregroundStyle(Color.white.opacity(0.5))

            HStack(alignment: .center, spacing: 4 * sx) {
                ForEach(1 ... 5, id: \.self) { i in
                    Circle()
                        .fill(i <= level ? CalendarFishDetailPalette.intensityFill : Color.white.opacity(0.2))
                        .frame(width: dot, height: dot)
                }
            }
        }
        .frame(height: 24 * sy)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    ZStack {
        Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255)
        CalendarFishDayDetailOverlay(
            snapshot: ReefMoodSnapshot(mood: .calm, note: "", intensity: 2),
            date: Calendar.current.date(from: DateComponents(year: 2026, month: 4, day: 27)) ?? Date(),
            onDismiss: {}
        )
    }
}
