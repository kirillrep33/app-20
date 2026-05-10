import Foundation

enum ProfileDisplayStore {
    static let displayNameKey = "fishMoodReef.profile.displayName.v1"
    static let bioKey = "fishMoodReef.profile.bio.v1"
    static let emailKey = "fishMoodReef.profile.email.v1"

  
    static let defaultEmail = "ocean.explorer@reef.app"

    static func save(displayName: String, bio: String, email: String) {
        UserDefaults.standard.set(displayName, forKey: displayNameKey)
        UserDefaults.standard.set(bio, forKey: bioKey)
        UserDefaults.standard.set(email, forKey: emailKey)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: displayNameKey)
        UserDefaults.standard.removeObject(forKey: bioKey)
        UserDefaults.standard.removeObject(forKey: emailKey)
    }
}
