import SwiftUI

struct TopicMapView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.horizontalSizeClass) var sizeClass

    private var columns: [GridItem] {
        let count = sizeClass == .regular ? 3 : 2
        return Array(repeating: GridItem(.flexible(), spacing: 16), count: count)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // 進捗バナー
                    ProgressBannerView()
                        .padding(.horizontal)

                    // 単元グリッド
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(allTopics) { topic in
                            NavigationLink(destination: ProblemListView(topicId: topic.id)) {
                                TopicCardView(topic: topic)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("電磁気学 完全ガイド")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// ── 進捗バナー ──────────────────────────────────
struct ProgressBannerView: View {
    @EnvironmentObject var appState: AppState

    private var total: Int { allProblems.count }
    private var solved: Int { appState.solvedProblemIds.count }
    private var progress: Double { total > 0 ? Double(solved) / Double(total) : 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("学習進捗")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(solved) / \(total) 問 完了")
                        .font(.headline)
                }
                Spacer()
                Text("\(Int(progress * 100))%")
                    .font(.title2.bold())
                    .foregroundStyle(.blue)
            }

            ProgressView(value: progress)
                .tint(.blue)
        }
        .padding(16)
        .background(.blue.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }
}

// ── 単元カード ───────────────────────────────────
struct TopicCardView: View {
    let topic: Topic
    @EnvironmentObject var appState: AppState

    private var solvedCount: Int {
        allProblems
            .filter { $0.topicId == topic.id }
            .filter { appState.solvedProblemIds.contains($0.id) }
            .count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // アイコン
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(topic.color.opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: topic.iconName)
                    .font(.title2)
                    .foregroundStyle(topic.color)
            }

            // タイトル
            Text(topic.title)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.primary)
                .lineLimit(2)

            Text(topic.subtitle)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            Spacer(minLength: 0)

            // 問題数バッジ
            HStack {
                if topic.problemCount > 0 {
                    Text("\(solvedCount)/\(topic.problemCount)問")
                        .font(.caption2.bold())
                        .foregroundStyle(topic.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(topic.color.opacity(0.15), in: Capsule())
                } else {
                    Text("準備中")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color(.systemFill), in: Capsule())
                }
                Spacer()
                if topic.problemCount > 0 {
                    Image(systemName: "chevron.right")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(topic.color.opacity(topic.problemCount > 0 ? 0.3 : 0.1), lineWidth: 1.5)
        )
        .opacity(topic.problemCount > 0 ? 1 : 0.6)
    }
}
