import SwiftUI
import UIKit


private enum EditProfileDesign {
    static let refWidth: CGFloat = 392.98
    static let refHeight: CGFloat = 852.72
    static let contentWidth: CGFloat = 345
    static let horizontalInset: CGFloat = 23.9905
    static let topPad: CGFloat = 23.9905
 
    static let sectionGap: CGFloat = 23.99

    static let fieldGap: CGFloat = 15.99

    static let buttonsTopExtra: CGFloat = 44
 
    static let buttonsTopExtraCompact: CGFloat = 14

    static let compactHeightBreakpoint: CGFloat = 700
    static let cardCorner: CGFloat = 16
    static let hairline: CGFloat = 0.629776
    static let glassFill = Color.white.opacity(0.1)
    static let glassStroke = Color.white.opacity(0.2)
    static let reefImage = "Container-11"
    static let navy = Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255)
    static let tealTint = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
    static let violetTint = Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255)

    static let cyan = Color(red: 0, green: 212 / 255, blue: 1)

    
    static let largeAvatarGradient = LinearGradient(
        stops: [
            .init(color: Color(red: 0, green: 212 / 255, blue: 1), location: 0),
            .init(color: Color(red: 1 / 255, green: 210 / 255, blue: 242 / 255), location: 0.0714),
            .init(color: Color(red: 2 / 255, green: 206 / 255, blue: 236 / 255), location: 0.2143),
            .init(color: Color(red: 6 / 255, green: 200 / 255, blue: 217 / 255), location: 0.4286),
            .init(color: Color(red: 11 / 255, green: 188 / 255, blue: 179 / 255), location: 0.7143),
            .init(color: Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255), location: 1)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let saveGradient = LinearGradient(
        colors: [cyan, tealTint],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

private enum EditProfileFont {
    static let semi20 = "Inter_24pt-SemiBold"
    static let semi16 = "Inter_18pt-SemiBold"
    static let semi14 = "Inter_18pt-SemiBold"
    static let regular16 = "Inter_18pt-Regular"
    static let regular14 = "Inter_18pt-Regular"
    static let regular12 = "Inter_18pt-Regular"
}

struct ProfileEditProfileView: View {
    var bottomContentInset: CGFloat = 140
    var onBack: () -> Void

    @State private var displayName = "Ocean Explorer"
    @State private var email = ProfileDisplayStore.defaultEmail
    @State private var bio = ""

    private let bioLimit = 80

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / EditProfileDesign.refWidth
            let sy = geo.size.height / EditProfileDesign.refHeight
            let s = min(sx, sy)
            let buttonsTopPad =
                geo.size.height < EditProfileDesign.compactHeightBreakpoint
                ? EditProfileDesign.buttonsTopExtraCompact * sy
                : EditProfileDesign.buttonsTopExtra * sy

            ZStack(alignment: .top) {
                editBackground(width: geo.size.width, height: geo.size.height)
                    .ignoresSafeArea(edges: [.top, .bottom])

                topSafeAreaBlend(safeTop: geo.safeAreaInsets.top, sy: sy)
                    .ignoresSafeArea(edges: .top)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: EditProfileDesign.sectionGap * sy) {
                        headerRow(s: s, sy: sy)

                        avatarBlock(s: s)

                        VStack(alignment: .leading, spacing: EditProfileDesign.fieldGap * s) {
                            nameField(s: s)
                            emailBlock(s: s)
                            bioBlock(s: s)
                        }

                        buttonRow(s: s)
                            .padding(.top, buttonsTopPad)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, EditProfileDesign.horizontalInset * sx)
                    .padding(.top, EditProfileDesign.topPad * sy)
                    .padding(.bottom, bottomContentInset + geo.safeAreaInsets.bottom)
                }
                .scrollContentBackground(.hidden)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .toolbar(.hidden, for: .navigationBar)
        .tint(.white)
        .ignoresSafeArea(.keyboard)
        .onAppear {
            let savedName = UserDefaults.standard.string(forKey: ProfileDisplayStore.displayNameKey) ?? ""
            let trimmedName = savedName.trimmingCharacters(in: .whitespacesAndNewlines)
            displayName = trimmedName.isEmpty ? "Ocean Explorer" : trimmedName
            bio = UserDefaults.standard.string(forKey: ProfileDisplayStore.bioKey) ?? ""
            if UserDefaults.standard.object(forKey: ProfileDisplayStore.emailKey) != nil {
                email = (UserDefaults.standard.string(forKey: ProfileDisplayStore.emailKey) ?? "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            } else {
                email = ProfileDisplayStore.defaultEmail
            }
        }
    }

 
    private func topSafeAreaBlend(safeTop: CGFloat, sy: CGFloat) -> some View {
        let featherH = safeTop + 88 * sy
        return LinearGradient(
            stops: [
                .init(color: EditProfileDesign.navy.opacity(0.92), location: 0),
                .init(color: EditProfileDesign.navy.opacity(0.55), location: 0.28),
                .init(color: EditProfileDesign.navy.opacity(0.22), location: 0.58),
                .init(color: EditProfileDesign.tealTint.opacity(0.06), location: 0.82),
                .init(color: Color.clear, location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: featherH)
        .frame(maxWidth: .infinity, alignment: .top)
        .allowsHitTesting(false)
    }


    private func editBackground(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            EditProfileDesign.navy

            LinearGradient(
                stops: [
                    .init(color: EditProfileDesign.navy, location: 0),
                    .init(color: EditProfileDesign.tealTint.opacity(0.1), location: 0.5),
                    .init(color: EditProfileDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Image(EditProfileDesign.reefImage)
                .resizable()
                .scaledToFill()
                .brightness(-0.06)
                .frame(width: width, height: height)
                .clipped()
                .blendMode(.multiply)
                .opacity(0.92)

            LinearGradient(
                stops: [
                    .init(color: EditProfileDesign.navy.opacity(0.35), location: 0),
                    .init(color: Color.clear, location: 0.45),
                    .init(color: EditProfileDesign.tealTint.opacity(0.08), location: 0.72),
                    .init(color: EditProfileDesign.violetTint.opacity(0.06), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            LinearGradient(
                stops: [
                    .init(color: EditProfileDesign.navy, location: 0),
                    .init(color: Color.clear, location: 0.42),
                    .init(color: EditProfileDesign.tealTint.opacity(0.1), location: 0.62),
                    .init(color: EditProfileDesign.violetTint.opacity(0.1), location: 1)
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
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17 * s, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 39.97 * s, height: 39.97 * s)
                    .contentShape(Circle())
            }
            .buttonStyle(ReefSoundPlainButtonStyle())

            Text("Edit Profile")
                .font(.custom(EditProfileFont.semi20, size: 20 * s))
                .kerning(-0.449219)
                .foregroundColor(.white)

            Spacer(minLength: 0)
        }
        .frame(height: 39.97 * s)
    }

 

    private func avatarBlock(s: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(EditProfileDesign.largeAvatarGradient)
                .frame(width: 127.99 * s, height: 127.99 * s)
            Image("Icon-124")
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: 63.99 * s, height: 63.99 * s)
        }
        .frame(maxWidth: .infinity)
    }



    private func nameField(s: CGFloat) -> some View {
        labeledBlock(title: "Name", s: s) {
            TextField("", text: $displayName, prompt: Text(verbatim: "Ocean Explorer").foregroundColor(.white.opacity(0.4)))
                .font(.custom(EditProfileFont.regular16, size: 16 * s))
                .kerning(-0.3125)
                .foregroundColor(.white)
                .submitLabel(.done)
                .onSubmit { KeyboardDismiss.dismiss() }
                .frame(height: 57.24 * s)
                .padding(.horizontal, 16 * s)
                .background(fieldChrome(s: s))
        }
    }

    private func emailBlock(s: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8 * s) {
            labeledBlock(title: "Email", s: s) {
                TextField("", text: $email, prompt: Text(verbatim: ProfileDisplayStore.defaultEmail).foregroundColor(.white.opacity(0.4)))
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .onSubmit { KeyboardDismiss.dismiss() }
                    .font(.custom(EditProfileFont.regular16, size: 16 * s))
                    .kerning(-0.3125)
                    .foregroundColor(.white)
                    .frame(height: 57.24 * s)
                    .padding(.horizontal, 16 * s)
                    .background(fieldChrome(s: s))
            }
            Text("Stored on this device only.")
                .font(.custom(EditProfileFont.regular12, size: 12 * s))
                .foregroundColor(.white.opacity(0.4))
        }
    }

    private func bioBlock(s: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8 * s) {
            Text("Bio (optional)")
                .font(.custom(EditProfileFont.semi14, size: 14 * s))
                .kerning(-0.150391)
                .foregroundColor(.white.opacity(0.7))

            ZStack(alignment: .topLeading) {
                if bio.isEmpty {
                    Text("Tell us about yourself...")
                        .font(.custom(EditProfileFont.regular16, size: 16 * s))
                        .kerning(-0.3125)
                        .foregroundColor(.white.opacity(0.4))
                        .padding(.horizontal, 16 * s + 2)
                        .padding(.vertical, 16 * s + 2)
                }
                bioReturnDismissesEditor(s: s)
            }
            .background(fieldChrome(s: s))

            Text("\(bio.count)/\(bioLimit)")
                .font(.custom(EditProfileFont.regular12, size: 12 * s))
                .foregroundColor(.white.opacity(0.4))
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private func bioReturnDismissesEditor(s: CGFloat) -> some View {
        let bioFont = UIFont(name: "Inter_18pt-Regular", size: 16 * s) ?? .systemFont(ofSize: 16 * s)
        return ReturnKeyDismissesTextEditor(
            text: $bio,
            font: bioFont,
            textColor: .white,
            maxLength: bioLimit
        )
        .frame(height: 105.24 * s)
        .padding(.horizontal, 12 * s)
        .padding(.vertical, 10 * s)
    }

    private func labeledBlock(title: String, s: CGFloat, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8 * s) {
            Text(title)
                .font(.custom(EditProfileFont.semi14, size: 14 * s))
                .kerning(-0.150391)
                .foregroundColor(.white.opacity(0.7))
            content()
        }
    }

    private func fieldChrome(s: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: EditProfileDesign.cardCorner * s, style: .continuous)
            .fill(Color.white.opacity(0.05))
            .overlay(
                RoundedRectangle(cornerRadius: EditProfileDesign.cardCorner * s, style: .continuous)
                    .stroke(EditProfileDesign.glassStroke, lineWidth: EditProfileDesign.hairline)
            )
    }


    private func buttonRow(s: CGFloat) -> some View {

        HStack(spacing: 15.99 * s) {
            Button(action: onBack) {
                Text("Cancel")
                    .font(.custom(EditProfileFont.semi16, size: 16 * s))
                    .kerning(-0.3125)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 57.24 * s)
                    .background(
                        Capsule(style: .continuous)
                            .fill(EditProfileDesign.glassFill)
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(EditProfileDesign.glassStroke, lineWidth: EditProfileDesign.hairline)
                            )
                    )
            }
            .buttonStyle(ReefSoundPlainButtonStyle())

            Button {
                ProfileDisplayStore.save(
                    displayName: displayName,
                    bio: bio,
                    email: email.trimmingCharacters(in: .whitespacesAndNewlines)
                )
                onBack()
            } label: {
                Text("Save Changes")
                    .font(.custom(EditProfileFont.semi16, size: 16 * s))
                    .kerning(-0.3125)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 57.24 * s)
                    .background(
                        Capsule(style: .continuous)
                            .fill(EditProfileDesign.saveGradient)
                            .shadow(color: EditProfileDesign.cyan.opacity(0.5), radius: 15, y: 2)
                    )
            }
            .buttonStyle(ReefSoundPlainButtonStyle())
        }
    }
}

#Preview {
    NavigationStack {
        ProfileEditProfileView(bottomContentInset: 200, onBack: {})
    }
}
