import SwiftUI
import UIKit

/// Wheel picker for **time only** (no date / year). Styled for dark reef UI with light digits.
struct TimeOnlyWheelPicker: UIViewRepresentable {
    @Binding var timeOnReferenceDay: Date

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UIDatePicker {
        let picker = UIDatePicker()
        picker.datePickerMode = .time
        picker.preferredDatePickerStyle = .wheels
        picker.minuteInterval = 1
        picker.calendar = Calendar.current
        picker.locale = Locale(identifier: "en_GB")
        picker.overrideUserInterfaceStyle = .dark
        picker.tintColor = .white
        picker.date = timeOnReferenceDay
        picker.addTarget(context.coordinator, action: #selector(Coordinator.valueChanged(_:)), for: .valueChanged)

        // Wheel labels: force light text on dark background (private but stable for wheel style).
        picker.setValue(UIColor.white, forKey: "textColor")

        return picker
    }

    func updateUIView(_ uiView: UIDatePicker, context: Context) {
        if abs(uiView.date.timeIntervalSince(timeOnReferenceDay)) > 0.5 {
            uiView.date = timeOnReferenceDay
        }
        uiView.setValue(UIColor.white, forKey: "textColor")
    }

    final class Coordinator: NSObject {
        var parent: TimeOnlyWheelPicker

        init(_ parent: TimeOnlyWheelPicker) {
            self.parent = parent
        }

        @objc func valueChanged(_ sender: UIDatePicker) {
            parent.timeOnReferenceDay = sender.date
        }
    }
}
