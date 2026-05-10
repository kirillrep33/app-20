import SwiftUI


enum ReefMoodKind: String, CaseIterable, Identifiable {
    case calm
    case irritation
    case joy
    case overload
    case focus
    case fatigue
    case anxiety
    case melancholy

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .calm: return "🐠"
        case .irritation: return "🐡"
        case .joy: return "🐬"
        case .overload: return "🐙"
        case .focus: return "🦈"
        case .fatigue: return "🐢"
        case .anxiety: return "🦀"
        case .melancholy: return "🪼"
        }
    }

    var title: String {
        switch self {
        case .calm: return "Calm"
        case .irritation: return "Irritation"
        case .joy: return "Joy"
        case .overload: return "Overload"
        case .focus: return "Focus"
        case .fatigue: return "Fatigue"
        case .anxiety: return "Anxiety"
        case .melancholy: return "Melancholy"
        }
    }

   
    var accent: Color {
        switch self {
        case .calm: return Color(red: 1, green: 200 / 255, blue: 87 / 255)
        case .irritation: return Color(red: 1, green: 107 / 255, blue: 129 / 255)
        case .joy: return Color(red: 0, green: 212 / 255, blue: 1)
        case .overload: return Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255)
        case .focus: return Color(red: 99 / 255, green: 102 / 255, blue: 241 / 255)
        case .fatigue: return Color(red: 16 / 255, green: 185 / 255, blue: 129 / 255)
        case .anxiety: return Color(red: 239 / 255, green: 68 / 255, blue: 68 / 255)
        case .melancholy: return Color(red: 167 / 255, green: 139 / 255, blue: 250 / 255)
        }
    }

    var glow: Color {
        switch self {
        case .calm: return Color(red: 1, green: 247 / 255, blue: 0)
        case .irritation: return Color(red: 1, green: 128 / 255, blue: 0)
        case .joy: return Color(red: 0, green: 212 / 255, blue: 1)
        case .overload: return Color(red: 1, green: 0, blue: 4 / 255)
        case .focus: return Color(red: 0, green: 119 / 255, blue: 1)
        case .fatigue: return Color(red: 111 / 255, green: 1, blue: 0)
        case .anxiety: return Color(red: 1, green: 85 / 255, blue: 0)
        case .melancholy: return Color(red: 47 / 255, green: 0, blue: 1)
        }
    }

    var fillTop: Color { accent.opacity(0.125) }
    var fillBottom: Color { accent.opacity(0.063) }
    var border: Color { accent.opacity(0.25) }

    var ctaGradientBottom: Color { accent.opacity(0.6) }

    
    var aquariumWaterMultiply: Color {
        switch self {
        case .calm: return Color(red: 0.65, green: 0.82, blue: 1)
        case .irritation: return Color(red: 0.52, green: 0.38, blue: 0.32)
        case .joy: return Color(red: 0.35, green: 0.85, blue: 0.95)
        case .overload: return Color(red: 0.42, green: 0.62, blue: 0.48)
        case .focus: return Color(red: 0.45, green: 0.55, blue: 0.78)
        case .fatigue: return Color(red: 0.55, green: 0.52, blue: 0.42)
        case .anxiety: return Color(red: 0.48, green: 0.36, blue: 0.36)
        case .melancholy: return Color(red: 0.38, green: 0.4, blue: 0.62)
        }
    }

    var aquariumWaterTintOpacity: Double {
        switch self {
        case .calm: return 0.32
        case .irritation: return 0.42
        case .joy: return 0.3
        case .overload: return 0.36
        case .focus: return 0.26
        case .fatigue: return 0.38
        case .anxiety: return 0.42
        case .melancholy: return 0.36
        }
    }

  
    var aquariumWashOpacity: Double {
        switch self {
        case .joy: return 0.18
        case .melancholy: return 0.22
        default: return 0.14
        }
    }

    /// Shifts reef backdrop (`Container-11`…`Container-14`) per emotion so the scene visibly tracks mood.
    var reefBackdropVariantIndex: Int {
        switch self {
        case .calm: return 0
        case .joy: return 1
        case .focus: return 1
        case .fatigue: return 1
        case .melancholy: return 2
        case .overload: return 2
        case .irritation: return 3
        case .anxiety: return 3
        }
    }

 
    var notePrompt: String {
        switch self {
        case .calm:
            return "What brings you calm right now?"
        case .irritation:
            return "What knocked you off balance?"
        case .joy:
            return "What made you smile today?"
        case .overload:
            return "How many tasks are swirling in your head?"
        case .focus:
            return "What is your main goal today?"
        case .fatigue:
            return "What drains your energy the most?"
        case .anxiety:
            return "What are you worried about right now?"
        case .melancholy:
            return "Where is your quiet place today?"
        }
    }

   
    var defaultDetailCaption: String {
        switch self {
        case .calm: return "chill"
        case .irritation: return "on edge"
        case .joy: return "bright"
        case .overload: return "full"
        case .focus: return "locked in"
        case .fatigue: return "drained"
        case .anxiety: return "wired"
        case .melancholy: return "heavy"
        }
    }
}

struct ReefMoodSnapshot: Equatable {
    let mood: ReefMoodKind
    let note: String
    let intensity: Int

    var detailSubtitle: String {
        let t = note.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? mood.defaultDetailCaption : t
    }
}
