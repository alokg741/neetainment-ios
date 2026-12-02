import Foundation
import SwiftUI

enum SubjectKind: String, CaseIterable, Codable, Identifiable {
    case physics = "Physics"
    case chemistry = "Chemistry"
    case biology = "Biology"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .physics: return "atom"
        case .chemistry: return "flask.fill"
        case .biology: return "leaf.fill"
        }
    }
}

enum PlaybackMethod: String, CaseIterable, Codable, Identifiable {
    case auto = "Auto Cascade"
    case opentubex = "OpenTubeX / Yattee (Invidious)"
    case libretube = "LibreTube / PipePipe (Piped)"
    case webFallback = "Safari / YouTube App"
    var id: String { rawValue }
    var pros: String {
        switch self {
        case .auto: return "Highest reliability: Invidious -> Piped -> Safari fallback."
        case .opentubex: return "Native AVPlayer MP4, SponsorBlock skip, zero tracking."
        case .libretube: return "Adaptive HLS, dual-track audio/video, VTT captions."
        case .webFallback: return "Instant official playback with zero proxy timeouts."
        }
    }
    var cons: String {
        switch self {
        case .auto: return "2-4s initial probe if public proxies are busy."
        case .opentubex: return "Public Invidious nodes can rate-limit."
        case .libretube: return "Depends on public Piped instance uptime."
        case .webFallback: return "Leaves in-app AVPlayer when opened externally."
        }
    }
}

enum SurfaceMode: String, CaseIterable, Codable, Identifiable {
    case dark = "Dark (Violet)"
    case light = "Light"
    case warm = "Warm"
    case blueDark = "Blue Dark"
    case oledDark = "OLED Dark"
    case greyDark = "Grey Dark"
    case blackDark = "Black Dark"
    var id: String { rawValue }
    var background: Color {
        switch self {
        case .dark: return Color(red: 0.05, green: 0.02, blue: 0.12)
        case .light: return Color(red: 0.97, green: 0.98, blue: 0.99)
        case .warm: return Color(red: 0.96, green: 0.94, blue: 0.88)
        case .blueDark: return Color(red: 0.02, green: 0.07, blue: 0.14)
        case .oledDark: return .black
        case .greyDark: return Color(white: 0.11)
        case .blackDark: return Color(red: 0.02, green: 0.02, blue: 0.03)
        }
    }
}

enum AccentPreset: String, CaseIterable, Codable, Identifiable {
    case lime = "Electric Lime"
    case cyan = "Cyber Cyan"
    case magenta = "Magenta Pulse"
    case amber = "Solar Amber"
    case mint = "Emerald Mint"
    case coral = "Coral Flame"
    var id: String { rawValue }
    var color: Color {
        switch self {
        case .lime: return Color(red: 0.85, green: 1.0, blue: 0.25)
        case .cyan: return Color(red: 0.13, green: 0.83, blue: 0.93)
        case .magenta: return Color(red: 0.96, green: 0.45, blue: 0.71)
        case .amber: return Color(red: 0.98, green: 0.75, blue: 0.14)
        case .mint: return Color(red: 0.20, green: 0.83, blue: 0.60)
        case .coral: return Color(red: 0.98, green: 0.44, blue: 0.52)
        }
    }
}

struct VideoPick: Identifiable, Codable, Hashable {
    var id: String
    var title: String
    var channel: String
    var qualityScore: Int
    var why: String
}

struct SubtopicItem: Identifiable, Codable, Hashable {
    var id: String { code + title }
    var code: String
    var title: String
    var videos: [VideoPick]
    var isCompleted: Bool = false
}

struct StudySession: Identifiable, Codable {
    var id: String = UUID().uuidString
    var subject: SubjectKind
    var title: String
    var subtopics: [SubtopicItem]
}
