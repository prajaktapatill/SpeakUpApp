import SwiftUI

enum AppTab: String, Hashable {
    case today, weeks, ritual, rules, settings
}

@Observable
final class AppRouter {
    var selectedTab: AppTab = .today
}

@main
struct SpeakApp: App {
    @State private var store = ProgressStore()
    @State private var router = AppRouter()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(router)
                .preferredColorScheme(.dark)
                .tint(Theme.w1)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { store.saveNow() }
        }
    }
}

struct RootView: View {
    @Environment(ProgressStore.self) private var store

    var body: some View {
        if store.hasOnboarded {
            MainTabView()
        } else {
            OnboardingView()
        }
    }
}

struct MainTabView: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var router = router
        TabView(selection: $router.selectedTab) {
            TodayView()
                .tabItem { Label("Today", systemImage: "sun.max") }
                .tag(AppTab.today)

            WeeksView()
                .tabItem { Label("28 Days", systemImage: "calendar") }
                .tag(AppTab.weeks)

            WarmupView()
                .tabItem { Label("Ritual", systemImage: "wind") }
                .tag(AppTab.ritual)

            RulesView()
                .tabItem { Label("Rules", systemImage: "list.bullet.rectangle") }
                .tag(AppTab.rules)

            SettingsView()
                .tabItem { Label("More", systemImage: "person.crop.circle") }
                .tag(AppTab.settings)
        }
        .tint(Theme.w1)
    }
}
