import SwiftUI
import AVKit

@main
struct NCERTNEETStudioApp: App {
    @StateObject private var store = StudioStore()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var store: StudioStore
    @State private var showNova = false
    @State private var showNewSession = false

    var body: some View {
        ZStack {
            store.surfaceMode.background.ignoresSafeArea()
            TabView {
                LearnStudioView(showNewSession: $showNewSession)
                    .tabItem { Label("Learn", systemImage: "play.circle.fill") }
                FidgetArcadeView()
                    .tabItem { Label("Fidgets", systemImage: "gamecontroller.fill") }
                RewardsWalletView()
                    .tabItem { Label("Rewards", systemImage: "trophy.fill") }
                IntegrationsSettingsView()
                    .tabItem { Label("Settings", systemImage: "key.fill") }
            }
            .tint(store.accent.color)

            if !store.onboardingDone {
                OnboardingLiquidGlassView()
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .sheet(isPresented: $showNewSession) {
            NewSessionSheet()
        }
        .overlay(alignment: .bottomTrailing) {
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) { showNova.toggle() }
            } label: {
                Image(systemName: "sparkles")
                    .font(.title2.bold())
                    .foregroundStyle(.black)
                    .padding(16)
                    .background(store.accent.color, in: Circle())
                    .shadow(radius: 10)
            }
            .padding()
        }
        .sheet(isPresented: $showNova) {
            NovaAIChatSheet()
                .presentationBackground(.ultraThinMaterial)
        }
    }
}

struct LearnStudioView: View {
    @EnvironmentObject var store: StudioStore
    @Binding var showNewSession: Bool
    @State private var player: AVPlayer?
    @State private var statusText = "Ready"
    private let extractor = StreamExtractorService()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let session = store.activeSession,
                       store.activeSubtopicIndex < session.subtopics.count {
                        let sub = session.subtopics[store.activeSubtopicIndex]
                        VStack(alignment: .leading, spacing: 10) {
                            Text("\(session.subject.rawValue) · \(sub.code)")
                                .font(.caption.bold())
                                .foregroundStyle(store.accent.color)
                            Text(sub.title)
                                .font(.title3.bold())
                            if let p = player {
                                VideoPlayer(player: p)
                                    .frame(height: 220)
                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                            } else {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(.ultraThinMaterial)
                                    .frame(height: 220)
                                    .overlay(Text(statusText).font(.caption))
                            }
                            Button("Continue to Next Subtopic") {
                                store.xp += 25
                                store.coins += 15
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(store.accent.color)
                        }
                        .padding()
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
                        .task(id: sub.videos.first?.id) {
                            if let vid = sub.videos.first?.id {
                                statusText = "Extracting stream..."
                                if let res = await extractor.resolveStream(videoID: vid, method: store.playbackMethod) {
                                    player = AVPlayer(url: res.url)
                                    statusText = res.sourceLabel
                                } else {
                                    statusText = "Open via YouTube App / Safari"
                                }
                            }
                        }
                    } else {
                        ContentUnavailableView("No Active Session", systemImage: "books.vertical", description: Text("Tap + to create a personalized NCERT/NEET session."))
                    }
                }
                .padding()
            }
            .navigationTitle("NCERT × NEET")
            .toolbar {
                Button { showNewSession = true } label: { Image(systemName: "plus.circle.fill") }
            }
        }
    }
}

struct FidgetArcadeView: View {
    @EnvironmentObject var store: StudioStore
    @State private var popped = Array(repeating: false, count: 12)
    @State private var wheelAngle: Double = 0
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("12-Bubble Pop-It & Spin Wheel")
                    .font(.headline)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 14) {
                    ForEach(0..<12, id: \.self) { i in
                        Button {
                            popped[i].toggle()
                        } label: {
                            Circle()
                                .fill(popped[i] ? store.accent.color.opacity(0.3) : store.accent.color)
                                .frame(height: 54)
                                .overlay(Image(systemName: popped[i] ? "checkmark" : "circle.fill").foregroundStyle(.black))
                        }
                        .sensoryFeedback(.impact(weight: .medium), trigger: popped[i])
                    }
                }
                Button {
                    withAnimation(.spring(response: 0.8, dampingFraction: 0.5)) { wheelAngle += 540 }
                } label: {
                    Circle()
                        .fill(AngularGradient(colors: [.purple, .pink, store.accent.color, .cyan, .purple], center: .center))
                        .frame(width: 110, height: 110)
                        .rotationEffect(.degrees(wheelAngle))
                }
                .sensoryFeedback(.selection, trigger: wheelAngle)
                Spacer()
            }
            .padding()
            .navigationTitle("Fidget Arcade")
        }
    }
}

struct RewardsWalletView: View {
    @EnvironmentObject var store: StudioStore
    var body: some View {
        NavigationStack {
            List {
                Section("Rank & Streak") {
                    LabeledContent("XP", value: "\(store.xp) XP")
                    LabeledContent("Coins", value: "\(store.coins)")
                    LabeledContent("Streak", value: "\(store.streakDays) Days")
                }
                Section("Session Bin (\(store.deletedSessions.count))") {
                    ForEach(store.deletedSessions) { s in
                        HStack {
                            Text(s.title)
                            Spacer()
                            Button("Recover") { store.recoverFromBin(s) }
                            Button("Erase", role: .destructive) { store.permanentlyDeleteFromBin(s) }
                        }
                    }
                }
            }
            .navigationTitle("Wallet & Bin")
        }
    }
}

struct IntegrationsSettingsView: View {
    @EnvironmentObject var store: StudioStore
    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Surface Mode", selection: $store.surfaceMode) {
                        ForEach(SurfaceMode.allCases) { Text($0.rawValue).tag($0) }
                    }
                    Picker("Accent Color", selection: $store.accent) {
                        ForEach(AccentPreset.allCases) { Text($0.rawValue).tag($0) }
                    }
                }
                Section("Default Playback Method") {
                    Picker("Method", selection: $store.playbackMethod) {
                        ForEach(PlaybackMethod.allCases) { Text($0.rawValue).tag($0) }
                    }
                    Text("Pros: \(store.playbackMethod.pros)").font(.caption).foregroundStyle(.green)
                    Text("Cons: \(store.playbackMethod.cons)").font(.caption).foregroundStyle(.orange)
                }
                Section("BYOK AI Provider") {
                    Picker("Provider", selection: $store.aiProvider) {
                        ForEach(AIProviderKind.allCases) { Text($0.rawValue).tag($0) }
                    }
                    SecureField("API Key", text: $store.aiKey)
                    Picker("Model", selection: $store.aiModel) {
                        ForEach(store.availableModels, id: \.self) { Text($0).tag($0) }
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

struct OnboardingLiquidGlassView: View {
    @EnvironmentObject var store: StudioStore
    @State private var name = ""
    @State private var chapter = ""
    @State private var subject: SubjectKind = .physics
    var body: some View {
        VStack(spacing: 16) {
            Text("Personalized Studio Setup").font(.title2.bold())
            TextField("Your Name", text: $name).textFieldStyle(.roundedBorder)
            Picker("Subject", selection: $subject) {
                ForEach(SubjectKind.allCases) { Text($0.rawValue).tag($0) }
            }.pickerStyle(.segmented)
            Picker("Default Playback", selection: $store.playbackMethod) {
                ForEach(PlaybackMethod.allCases) { Text($0.rawValue).tag($0) }
            }
            TextField("First Chapter (e.g. Electrostatics)", text: $chapter).textFieldStyle(.roundedBorder)
            Button("Finish & Launch") {
                store.userName = name.isEmpty ? "Explorer" : name
                if !chapter.isEmpty { store.createSession(chapter: chapter, subject: subject) }
                store.onboardingDone = true
            }
            .buttonStyle(.borderedProminent)
            .tint(store.accent.color)
        }
        .padding(24)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28))
        .padding()
    }
}

struct NewSessionSheet: View {
    @EnvironmentObject var store: StudioStore
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var subject: SubjectKind = .physics
    var body: some View {
        NavigationStack {
            Form {
                TextField("Chapter or Topic Name", text: $title)
                Picker("Subject", selection: $subject) {
                    ForEach(SubjectKind.allCases) { Text($0.rawValue).tag($0) }
                }
                Button("Create Session") {
                    if !title.isEmpty { store.createSession(chapter: title, subject: subject); dismiss() }
                }
            }
            .navigationTitle("New Session")
        }
    }
}

struct NovaAIChatSheet: View {
    @EnvironmentObject var store: StudioStore
    @State private var prompt = ""
    @State private var messages: [String] = ["Ask Nova anything about your active NCERT/NEET subtopic."]
    var body: some View {
        NavigationStack {
            VStack {
                List(messages, id: \.self) { msg in
                    Text((try? AttributedString(markdown: msg)) ?? AttributedString(msg))
                }
                HStack {
                    TextField("Ask Nova...", text: $prompt).textFieldStyle(.roundedBorder)
                    Button("Send") {
                        if !prompt.isEmpty { messages.append(prompt); prompt = "" }
                    }
                }.padding()
            }
            .navigationTitle("Nova AI")
        }
    }
}
