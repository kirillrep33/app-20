import SwiftUI


private enum WeeklyCalendarDesign {
    static let refWidth: CGFloat = 392.98
    static let refHeight: CGFloat = 852.72
    static let headerTop: CGFloat = 101
    static let weekdayTopFromHeader: CGFloat = 164.96 - 101
    static let gridTopFromWeekday: CGFloat = 14
    static let contentWidth: CGFloat = 345
    static let horizontalPadding: CGFloat = 24
    static let navButton: CGFloat = 39.97
    static let cellWidth: CGFloat = 42.44
    static let cellHeight: CGFloat = 42.44
    static let fishCellHeight: CGFloat = 45.25
    static let columnPitch: CGFloat = 50.43
    static let rowPitch: CGFloat = 50.43
    static let cellCorner: CGFloat = 16
    static let reefImage = "Container-11"
}

private enum WeeklyCalendarFont {
    static let semi20 = "Inter_24pt-SemiBold"
    static let semi14 = "Inter_18pt-SemiBold"
    static let regular14 = "Inter_18pt-Regular"
}

private enum WeeklyCalendarPalette {
    static let teal = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
    static let violet = Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255)
    static let gold = Color(red: 255 / 255, green: 200 / 255, blue: 87 / 255)
}

private extension Color {
    static func weeklyBgDeepened(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, factor: CGFloat = 0.9) -> Color {
        Color(red: (r / 255) * factor, green: (g / 255) * factor, blue: (b / 255) * factor)
    }
}


struct WeeklyCalendarView: View {
  
    var bottomContentInset: CGFloat = 140

 
    var onFishDaySelected: ((Date) -> Void)? = nil

    @EnvironmentObject private var reefStore: ReefMoodStore

    @State private var visibleMonth: Date = Date()

    private let weekdays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    private var columnSpacing: CGFloat {
        WeeklyCalendarDesign.columnPitch - WeeklyCalendarDesign.cellWidth
    }

    private var rowSpacing: CGFloat {
        WeeklyCalendarDesign.rowPitch - WeeklyCalendarDesign.cellHeight
    }

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / WeeklyCalendarDesign.refWidth
            let sy = geo.size.height / WeeklyCalendarDesign.refHeight
            let s = min(sx, sy)

            ZStack(alignment: .top) {
                weeklyBackground(width: geo.size.width, height: geo.size.height)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        headerBar(sx: sx, sy: sy, s: s)
                            .padding(.top, geo.safeAreaInsets.top + WeeklyCalendarDesign.headerTop * sy)

                        weekdayRow(sx: sx, sy: sy, s: s)
                            .padding(.top, WeeklyCalendarDesign.weekdayTopFromHeader * sy)
                            .frame(width: WeeklyCalendarDesign.contentWidth * sx)

                        calendarGrid(sx: sx, sy: sy, s: s)
                            .padding(.top, WeeklyCalendarDesign.gridTopFromWeekday * sy)
                            .frame(width: WeeklyCalendarDesign.contentWidth * sx)

                        Spacer(minLength: bottomContentInset)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, WeeklyCalendarDesign.horizontalPadding * sx)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
    }

    private func weeklyBackground(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            Color.weeklyBgDeepened(10, 37, 64)

            LinearGradient(
                stops: [
                    .init(color: .weeklyBgDeepened(10, 37, 64), location: 0),
                    .init(color: .weeklyBgDeepened(9, 35, 60), location: 0.0714),
                    .init(color: .weeklyBgDeepened(8, 33, 57), location: 0.1429),
                    .init(color: .weeklyBgDeepened(8, 30, 53), location: 0.2143),
                    .init(color: .weeklyBgDeepened(7, 28, 49), location: 0.2857),
                    .init(color: .weeklyBgDeepened(6, 26, 46), location: 0.3571),
                    .init(color: .weeklyBgDeepened(6, 24, 42), location: 0.4286),
                    .init(color: .weeklyBgDeepened(5, 22, 39), location: 0.5),
                    .init(color: .weeklyBgDeepened(6, 24, 42), location: 0.5714),
                    .init(color: .weeklyBgDeepened(6, 26, 46), location: 0.6429),
                    .init(color: .weeklyBgDeepened(7, 28, 49), location: 0.7143),
                    .init(color: .weeklyBgDeepened(8, 30, 53), location: 0.7857),
                    .init(color: .weeklyBgDeepened(8, 33, 57), location: 0.8571),
                    .init(color: .weeklyBgDeepened(9, 35, 60), location: 0.9286),
                    .init(color: .weeklyBgDeepened(10, 37, 64), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Image(WeeklyCalendarDesign.reefImage)
                .resizable()
                .scaledToFill()
                .brightness(-0.05)
                .frame(width: width, height: height)
                .clipped()
                .overlay {
                    LinearGradient(
                        stops: [
                            .init(color: Color.clear, location: 0),
                            .init(color: Color.clear, location: 0.38),
                            .init(color: Color(red: 8 / 255, green: 28 / 255, blue: 52 / 255).opacity(0.14), location: 0.72),
                            .init(color: Color(red: 4 / 255, green: 16 / 255, blue: 30 / 255).opacity(0.26), location: 1)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .blendMode(.multiply)
                }
                .overlay {
                    LinearGradient(
                        stops: [
                            .init(color: Color.clear, location: 0),
                            .init(color: Color.clear, location: 0.4),
                            .init(color: WeeklyCalendarPalette.teal.opacity(0.1), location: 0.56),
                            .init(color: WeeklyCalendarPalette.violet.opacity(0.1), location: 1)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .blendMode(.normal)
                }
                .allowsHitTesting(false)
        }
        .allowsHitTesting(false)
    }

    private func headerBar(sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        HStack(spacing: 0) {
            monthNavButton(direction: -1, sx: sx, sy: sy)
            Spacer(minLength: 0)
            Text(monthTitle)
                .font(.custom(WeeklyCalendarFont.semi20, size: 20 * s))
                .kerning(-0.449219)
                .foregroundStyle(.white)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Spacer(minLength: 0)
            monthNavButton(direction: 1, sx: sx, sy: sy)
        }
        .frame(height: WeeklyCalendarDesign.navButton * sy)
    }

    private func monthNavButton(direction: Int, sx: CGFloat, sy: CGFloat) -> some View {
        Button {
            shiftMonth(direction)
        } label: {
            Image(systemName: direction < 0 ? "chevron.left" : "chevron.right")
                .font(.system(size: 14 * min(sx, sy), weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: WeeklyCalendarDesign.navButton * sx, height: WeeklyCalendarDesign.navButton * sy)
                .contentShape(Circle())
        }
        .buttonStyle(ReefSoundPlainButtonStyle())
        .accessibilityLabel(direction < 0 ? "Previous month" : "Next month")
    }

    private func weekdayRow(sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(weekdays, id: \.self) { w in
                Text(w)
                    .font(.custom(WeeklyCalendarFont.regular14, size: 14 * s))
                    .kerning(-0.150391)
                    .foregroundStyle(Color.white.opacity(0.5))
                    .frame(maxWidth: .infinity)
                    .lineLimit(1)
            }
        }
        .frame(height: 35.98 * sy)
    }

    private func calendarGrid(sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        let columns = Array(
            repeating: GridItem(
                .fixed(WeeklyCalendarDesign.cellWidth * sx),
                spacing: columnSpacing * sx,
                alignment: .center
            ),
            count: 7
        )
        let cells = monthCellDays(for: visibleMonth)

        return LazyVGrid(columns: columns, alignment: .leading, spacing: rowSpacing * sy) {
            ForEach(Array(cells.enumerated()), id: \.offset) { _, dayOptional in
                if let day = dayOptional {
                    dayCell(day: day, sx: sx, sy: sy, s: s)
                } else {
                    Color.clear
                        .frame(height: WeeklyCalendarDesign.cellHeight * sy)
                }
            }
        }
    }

    @ViewBuilder
    private func dayCell(day: Int, sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        let fish = entryEmoji(day: day) != nil
        let cellW = WeeklyCalendarDesign.cellWidth * sx
        let cellH = (fish ? WeeklyCalendarDesign.fishCellHeight : WeeklyCalendarDesign.cellHeight) * sy
        let corner = WeeklyCalendarDesign.cellCorner * sx

        Group {
            if fish, let emoji = entryEmoji(day: day) {
                Button {
                    guard let d = dateInVisibleMonth(day: day) else { return }
                    onFishDaySelected?(d)
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: corner, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        WeeklyCalendarPalette.gold.opacity(0.25),
                                        WeeklyCalendarPalette.gold.opacity(0.125)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        RoundedRectangle(cornerRadius: corner, style: .continuous)
                            .stroke(WeeklyCalendarPalette.gold.opacity(0.376), lineWidth: 0.63)

                        VStack(spacing: 3 * sy) {
                            Text("\(day)")
                                .font(.custom(WeeklyCalendarFont.semi14, size: 14 * s))
                                .kerning(-0.150391)
                                .foregroundStyle(.white)
                            Text(emoji)
                                .font(.system(size: 16 * s))
                                .shadow(color: Color(red: 1, green: 247 / 255, blue: 0).opacity(0.6), radius: 10 * s)
                        }
                        .offset(y: -2 * sy)
                    }
                    .frame(width: cellW, height: cellH)
                    .shadow(color: WeeklyCalendarPalette.gold.opacity(0.35), radius: 10 * s)
                }
                .buttonStyle(ReefSoundPlainButtonStyle())
                .accessibilityLabel("Day \(day), mood entry")
            } else {
                Button {
                   
                } label: {
                    Text("\(day)")
                        .font(.custom(WeeklyCalendarFont.semi14, size: 14 * s))
                        .kerning(-0.150391)
                        .foregroundStyle(.white)
                        .frame(width: cellW, height: cellH)
                        .background(Color.white.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: corner, style: .continuous)
                                .stroke(Color.white.opacity(0.1), lineWidth: 0.63)
                        )
                }
                .buttonStyle(ReefSoundPlainButtonStyle())
            }
        }
    }

    private func dateInVisibleMonth(day: Int) -> Date? {
        let cal = Calendar.current
        var c = cal.dateComponents([.year, .month], from: visibleMonth)
        c.day = day
        return cal.date(from: c)
    }

    private func entryEmoji(day: Int) -> String? {
        guard let d = dateInVisibleMonth(day: day) else { return nil }
        return reefStore.entry(onDayContaining: d)?.mood.emoji
    }

    private var monthTitle: String {
        let cal = Calendar.current
        let y = cal.component(.year, from: visibleMonth)
        let m = cal.component(.month, from: visibleMonth)
        var comps = DateComponents(year: y, month: m, day: 1)
        guard let anchor = cal.date(from: comps) else { return "\(y)" }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "MMMM"
        let monthWord = f.string(from: anchor)
        return "\(monthWord) \(y)"
    }

    private func shiftMonth(_ delta: Int) {
        guard let next = Calendar.current.date(byAdding: .month, value: delta, to: visibleMonth) else { return }
        visibleMonth = next
    }

    
    private func monthCellDays(for monthStart: Date) -> [Int?] {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: monthStart)
        guard let start = cal.date(from: comps),
              let range = cal.range(of: .day, in: .month, for: start)
        else { return [] }

        let firstWeekday = cal.component(.weekday, from: start)
        let pad = firstWeekday - 1

        var slots: [Int?] = Array(repeating: nil, count: pad)
        for day in range {
            slots.append(day)
        }
        while slots.count % 7 != 0 {
            slots.append(nil)
        }
        while slots.count < 42 {
            slots.append(nil)
        }
        return slots
    }
}

#Preview("Weekly calendar") {
    WeeklyCalendarView(bottomContentInset: 140)
        .environmentObject(ReefMoodStore())
}
