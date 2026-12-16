import SwiftUI
import AVFoundation

@main
struct TaifeedApp: App {
    @StateObject private var appState = AppState()

    init() {
        TaifeedApp.configureAudioSession()
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(appState)
                .preferredColorScheme(.dark)
        }
    }

    private static func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .moviePlayback)
        try? session.setActive(true)
    }
}
