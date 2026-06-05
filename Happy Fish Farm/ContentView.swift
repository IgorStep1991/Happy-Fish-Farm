import SwiftUI

struct ContentView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @StateObject private var store = FarmStore()

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                RootTabView()
                    .environmentObject(store)
            } else {
                OnboardingView {
                    hasCompletedOnboarding = true
                }
            }
        }
        .task {
            await store.load()
        }
    }
}
