import SwiftUI
import UIKit

enum KeyboardDismiss {
    static func dismiss() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

/// UITextView that treats the Return key like “Done”: no newline, keyboard dismisses.
struct ReturnKeyDismissesTextEditor: UIViewRepresentable {
    @Binding var text: String
    var font: UIFont
    var textColor: UIColor
    var maxLength: Int?

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UITextView {
        let tv = UITextView()
        tv.backgroundColor = .clear
        tv.font = font
        tv.textColor = textColor
        tv.tintColor = .white
        tv.textContainerInset = .zero
        tv.textContainer.lineFragmentPadding = 0
        tv.delegate = context.coordinator
        tv.returnKeyType = .done
        tv.keyboardDismissMode = .interactive
        tv.text = text
        return tv
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }
        uiView.font = font
        uiView.textColor = textColor
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: ReturnKeyDismissesTextEditor

        init(_ parent: ReturnKeyDismissesTextEditor) {
            self.parent = parent
        }

        func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
            if text == "\n" {
                textView.resignFirstResponder()
                return false
            }
            if let max = parent.maxLength, !text.isEmpty {
                let current = textView.text ?? ""
                let next = (current as NSString).replacingCharacters(in: range, with: text)
                if next.count > max {
                    return false
                }
            }
            return true
        }

        func textViewDidChange(_ textView: UITextView) {
            parent.text = textView.text
        }
    }
}
