import SwiftUI

enum FarmTab: Hashable {
    case farm
    case analytics
    case archive
}

struct RootTabView: View {
    @State private var selectedTab: FarmTab = .farm

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                FarmView()
            }
            .tabItem {
                Label("Farm", systemImage: "fish")
            }
            .tag(FarmTab.farm)

            NavigationStack {
                AnalyticsView()
            }
            .tabItem {
                Label("Analytics", systemImage: "chart.bar")
            }
            .tag(FarmTab.analytics)

            NavigationStack {
                ArchiveView()
            }
            .tabItem {
                Label("Archive", systemImage: "archivebox")
            }
            .tag(FarmTab.archive)
        }
        .tint(Color(red: 0.23, green: 0.61, blue: 1.00))
    }
}
