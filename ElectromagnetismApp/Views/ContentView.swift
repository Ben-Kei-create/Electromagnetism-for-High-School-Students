import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.horizontalSizeClass) var sizeClass

    var body: some View {
        TabView {
            TopicMapView()
                .tabItem {
                    Label("学習マップ", systemImage: "map.fill")
                }

            ProblemListView()
                .tabItem {
                    Label("問題集", systemImage: "list.bullet.clipboard.fill")
                }

            BookmarkView()
                .tabItem {
                    Label("ブックマーク", systemImage: "bookmark.fill")
                }
        }
        .accentColor(.blue)
    }
}

// ブックマークした問題一覧
struct BookmarkView: View {
    @EnvironmentObject var appState: AppState

    private var bookmarked: [Problem] {
        allProblems.filter { appState.bookmarkedProblemIds.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if bookmarked.isEmpty {
                    ContentUnavailableView(
                        "ブックマークなし",
                        systemImage: "bookmark",
                        description: Text("問題を解いてブックマークしよう")
                    )
                } else {
                    List(bookmarked) { problem in
                        NavigationLink(destination: ProblemDetailView(problem: problem)) {
                            ProblemRowView(problem: problem)
                        }
                    }
                }
            }
            .navigationTitle("ブックマーク")
        }
    }
}

// 全問題リスト（全単元分）
let allProblems: [Problem] = dcCircuitProblems
