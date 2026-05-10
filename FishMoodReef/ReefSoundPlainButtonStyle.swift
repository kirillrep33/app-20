import SwiftUI


/// Стиль как `.plain`, плюс звук `button` при нажатии (если файл есть в бандле).
struct ReefSoundPlainButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.88 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { newValue in
                if newValue {
                    ReefUISounds.shared.playButtonTap()
                }
            }
    }
}
