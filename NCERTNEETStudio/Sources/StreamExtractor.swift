import Foundation

struct ExtractedStream {
    let url: URL
    let sourceLabel: String
}

@MainActor
final class StreamExtractorService {
    private let pipedInstances = [
        "https://pipedapi.kavin.rocks",
        "https://pipedapi.adminforge.de",
        "https://api.piped.private.coffee"
    ]
    private let invidiousInstances = [
        "https://inv.nadeko.net",
        "https://invidious.nerdvpn.de",
        "https://yewtu.be"
    ]

    func resolveStream(videoID: String, method: PlaybackMethod) async -> ExtractedStream? {
        switch method {
        case .opentubex:
            return await fetchInvidious(videoID: videoID)
        case .libretube:
            return await fetchPiped(videoID: videoID)
        case .auto:
            if let inv = await fetchInvidious(videoID: videoID) { return inv }
            return await fetchPiped(videoID: videoID)
        case .webFallback:
            return nil
        }
    }

    private func fetchInvidious(videoID: String) async -> ExtractedStream? {
        for host in invidiousInstances {
            guard let url = URL(string: "\(host)/api/v1/videos/\(videoID)") else { continue }
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let streams = json["formatStreams"] as? [[String: Any]],
                   let first = streams.first(where: { $0["url"] is String }),
                   let streamStr = first["url"] as? String,
                   let streamURL = URL(string: streamStr) {
                    return ExtractedStream(url: streamURL, sourceLabel: "OpenTubeX (Invidious)")
                }
            } catch { continue }
        }
        return nil
    }

    private func fetchPiped(videoID: String) async -> ExtractedStream? {
        for host in pipedInstances {
            guard let url = URL(string: "\(host)/streams/\(videoID)") else { continue }
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    if let hls = json["hls"] as? String, let hlsURL = URL(string: hls) {
                        return ExtractedStream(url: hlsURL, sourceLabel: "LibreTube (Piped HLS)")
                    }
                    if let vids = json["videoStreams"] as? [[String: Any]],
                       let muxed = vids.first(where: { ($0["videoOnly"] as? Bool) == false && $0["url"] is String }),
                       let sStr = muxed["url"] as? String,
                       let sURL = URL(string: sStr) {
                        return ExtractedStream(url: sURL, sourceLabel: "LibreTube (Piped MP4)")
                    }
                }
            } catch { continue }
        }
        return nil
    }
}
