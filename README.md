# NCERT × NEET Studio — Native SwiftUI iOS / iPadOS App

A native SwiftUI port using real Apple iOS frameworks (no HTML/WebView wrapper):
- **SwiftUI + Liquid Glass Materials**: `.ultraThinMaterial`, `MeshGradient`, spring animations, and 7 surface color modes (`Dark`, `Light`, `Warm`, `Blue Dark`, `OLED Dark`, `Grey Dark`, `Black Dark`).
- **AVKit & AVFoundation (`AVPlayer`)**: Native hardware-accelerated HLS & MP4 playback via **OpenTubeX (Invidious)**, **LibreTube (Piped)**, and **SponsorBlock** auto-skip.
- **CoreHaptics / `sensoryFeedback`**: Tactile iOS haptics and sound effects for the **12-Toy Fidget Arcade** and 2.5D/3D cards.
- **Native `URLSession` `async/await` BYOK Client**: Supports 9 AI providers (Gemini, OpenAI, Anthropic, Groq, OpenRouter, Mistral, DeepSeek, Together, Custom Base URL) with live **Auto-Fetch Models**, **Exhaustive Syllabus Mapping**, and **Nova AI** (`AttributedString(markdown:)`).

## Building the `.ipa` Without a Mac (GitHub Actions)
1. Unzip and upload this folder to a GitHub repository.
2. Open the **Actions** tab on GitHub and run **Build Unsigned iOS IPA** (uses `macos-latest` + `xcodebuild`).
3. Download the generated `NCERTNEETStudio.ipa` artifact and install on iPhone/iPad via AltStore, SideStore, or Sideloadly.
