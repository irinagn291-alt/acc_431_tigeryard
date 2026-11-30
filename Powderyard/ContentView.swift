import SwiftUI

struct ContentView: View {
    @StateObject private var session = YardSession()
    @Environment(\.scenePhase) private var scenePhase
    @State private var path: [CoverRoute] = []

    var body: some View {
        Group {
            if session.isReady {
                #if DEBUG && targetEnvironment(simulator)
                if let index = storeCaptureIndex {
                    storeScreen(index).defaultAppStorage(Self.captureDefaults)
                } else { menuStack }
                #else
                menuStack
                #endif
            } else {
                ZStack {
                    DesignTokens.bg.ignoresSafeArea()
                    Image("SnowHen").resizable().scaledToFit().frame(height: 104)
                }.accessibilityLabel("Loading the snow")
            }
        }
        .preferredColorScheme(.dark)
        .task {
            await session.bootstrap()
            if session.route != .today { path = [session.route] }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { session.refreshDay() }
            else { Task { await session.wentInactive() } }
        }
    }

    private var menuStack: some View {
        NavigationStack(path: $path) {
            MainMenu(canResume: canResume, open: open)
                .navigationDestination(for: CoverRoute.self, destination: screen)
        }.tint(DesignTokens.ink)
    }

    private var canResume: Bool {
        guard let run = session.ledger.live else { return false }
        return run.phase != .sink && !run.reachedShore
    }

    private func open(_ route: CoverRoute) {
        if route == .today {
            path = []
        } else {
            if route == .yard && !canResume {
                if session.ledger.onboardingComplete { session.startRun() }
                else { session.finishIntro() }
            }
            if path.count >= 2 && path[path.count - 2] == route { path.removeLast() }
            else { path.append(route) }
        }
    }

    @ViewBuilder private func screen(_ route: CoverRoute) -> some View {
        switch route {
        case .today:
            MainMenu(canResume: canResume, open: open)
        case .yard:
            YardView(session: session, open: open).toolbar(.hidden, for: .navigationBar)
        case .atlas, .trail:
            FeatherTrails(showsAtlas: route == .atlas, open: open)
        case .log:
            LogScreen(session: session).navigationTitle("Crossings").navigationBarTitleDisplayMode(.inline)
        case .goals:
            GoalsScreen(session: session).navigationTitle("Awards").navigationBarTitleDisplayMode(.inline)
        case .records:
            RecordsScreen(session: session) { open(.yard) }
        case .settings:
            SettingsScreen(session: session)
        case .flurry:
            FlurryEmptyView { open(.yard) }
        }
    }
}

#if DEBUG && targetEnvironment(simulator)
extension ContentView {
    fileprivate static let captureDefaults: UserDefaults = {
        let defaults = UserDefaults(suiteName: "TigerYard.StorePreview")!
        let records = Dictionary(uniqueKeysWithValues: (0..<10).map { (String($0), FeatherTrail.all[$0].par + ($0 % 3 == 0 ? 0 : 2)) })
        defaults.set(try? JSONEncoder().encode(records), forKey: "powderyard.trails.records")
        defaults.set(10, forKey: "powderyard.trails.level")
        defaults.set("9,10,6,5", forKey: "powderyard.trails.path")
        return defaults
    }()

    @ViewBuilder fileprivate func storeScreen(_ index: Int) -> some View {
        NavigationStack {
            switch index {
            case 0: MainMenu(canResume: true, open: { _ in })
            case 1, 4: YardView(session: session, open: { _ in }).toolbar(.hidden, for: .navigationBar)
            case 2: FeatherTrails(showsAtlas: false, open: { _ in })
            case 3: FeatherTrails(showsAtlas: true, open: { _ in })
            case 5: RecordsScreen(session: session) {}
            default: GoalsScreen(session: session).navigationTitle("Awards").navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}
#endif
