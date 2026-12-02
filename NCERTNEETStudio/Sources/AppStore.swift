import Foundation
import SwiftUI

enum AIProviderKind: String, CaseIterable, Codable, Identifiable {
    case local = "Built-in Local Tutor"
    case gemini = "Google Gemini"
    case openai = "OpenAI"
    case anthropic = "Anthropic Claude"
    case groq = "Groq"
    case openrouter = "OpenRouter"
    case mistral = "Mistral AI"
    case deepseek = "DeepSeek"
    case together = "Together AI"
    case custom = "Custom OpenAI-Compatible"
    var id: String { rawValue }
    var defaultBaseURL: String {
        switch self {
        case .local: return ""
        case .gemini: return "https://generativelanguage.googleapis.com/v1beta"
        case .openai: return "https://api.openai.com/v1"
        case .anthropic: return "https://api.anthropic.com/v1"
        case .groq: return "https://api.groq.com/openai/v1"
        case .openrouter: return "https://openrouter.ai/api/v1"
        case .mistral: return "https://api.mistral.ai/v1"
        case .deepseek: return "https://api.deepseek.com/v1"
        case .together: return "https://api.together.xyz/v1"
        case .custom: return "https://api.example.com/v1"
        }
    }
}

@MainActor
final class StudioStore: ObservableObject {
    @AppStorage("onboardingDone") var onboardingDone = false
    @AppStorage("userName") var userName = ""
    @AppStorage("xp") var xp = 0
    @AppStorage("coins") var coins = 0
    @AppStorage("streakDays") var streakDays = 1

    @Published var surfaceMode: SurfaceMode = .dark
    @Published var accent: AccentPreset = .lime
    @Published var playbackMethod: PlaybackMethod = .auto
    @Published var sessions: [StudySession] = []
    @Published var deletedSessions: [StudySession] = []
    @Published var activeSessionID: String?
    @Published var activeSubtopicIndex: Int = 0

    @Published var aiProvider: AIProviderKind = .local
    @Published var aiKey: String = ""
    @Published var aiBaseURL: String = ""
    @Published var aiModel: String = "gemini-flash-latest"
    @Published var availableModels: [String] = ["gemini-flash-latest", "gemini-3.5-flash-lite"]

    var activeSession: StudySession? {
        sessions.first(where: { $0.id == activeSessionID }) ?? sessions.first
    }

    func createSession(chapter: String, subject: SubjectKind) {
        let st = SubtopicItem(
            code: "1.1",
            title: "Core Mechanism of \(chapter)",
            videos: [VideoPick(id: "bHIhgxav9LY", title: "\(chapter) Visual Intuition", channel: "Curated Science", qualityScore: 98, why: "Curiosity-first visual breakdown.")]
        )
        let session = StudySession(subject: subject, title: chapter, subtopics: [st])
        sessions.insert(session, at: 0)
        activeSessionID = session.id
        activeSubtopicIndex = 0
    }

    func deleteSessionToBin(_ session: StudySession) {
        sessions.removeAll { $0.id == session.id }
        deletedSessions.insert(session, at: 0)
    }

    func recoverFromBin(_ session: StudySession) {
        deletedSessions.removeAll { $0.id == session.id }
        sessions.insert(session, at: 0)
    }

    func permanentlyDeleteFromBin(_ session: StudySession) {
        deletedSessions.removeAll { $0.id == session.id }
    }
}
