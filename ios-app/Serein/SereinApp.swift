import SwiftUI
import AVFoundation

@main
struct SereinApp: App {
    @StateObject private var engine = NoiseEngine()
    @StateObject private var store = PremiumStore()

    init() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default)
        try? session.setActive(true)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(engine)
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}
