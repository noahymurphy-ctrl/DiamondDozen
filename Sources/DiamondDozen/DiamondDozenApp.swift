import SwiftUI

@main
struct DiamondDozenApp: App {
    @State private var state = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(state)
                .preferredColorScheme(.dark)
                .frame(minWidth: 1150, minHeight: 760)
        }
        .windowStyle(.hiddenTitleBar)
    }
}

struct ContentView: View {
    @Environment(AppState.self) private var state

    var body: some View {
        ZStack {
            Theme.background
            switch state.phase {
            case .builder: TeamBuilderView()
            case .season: SeasonView()
            case .playoffs: PlayoffsView()
            }
        }
        .animation(.easeInOut(duration: 0.35), value: state.phase == .builder)
    }
}

extension AppPhase: Equatable {}
