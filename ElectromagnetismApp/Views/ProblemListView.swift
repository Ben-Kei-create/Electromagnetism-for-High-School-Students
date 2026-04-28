import SwiftUI

struct ProblemListView: View {
    var topicId: String? = nil
    @EnvironmentObject var appState: AppState
    @State private var selectedDifficulty: Difficulty? = nil
    @State private var searchText = ""

    private var topic: Topic? {
        allTopics.first { $0.id == topicId }
    }

    private var problems: [Problem] {
        var list = allProblems
        if let tid = topicId {
            list = list.filter { $0.topicId == tid }
        }
        if let diff = selectedDifficulty {
            list = list.filter { $0.difficulty == diff }
        }
        if !searchText.isEmpty {
            list = list.filter {
                $0.title.contains(searchText) || $0.question.contains(searchText)
            }
        }
        return list
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 難易度フィルター
                DifficultyFilterBar(selected: $selectedDifficulty)
                    .padding(.vertical, 10)
                    .padding(.horizontal)
                    .background(Color(.systemBackground))

                Divider()

                if problems.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                } else {
                    List(problems) { problem in
                        NavigationLink(destination: ProblemDetailView(problem: problem)) {
                            ProblemRowView(problem: problem)
                        }
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle(topic?.title ?? "問題集")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "問題を検索")
        }
    }
}

// ── 難易度フィルターバー ─────────────────────────
struct DifficultyFilterBar: View {
    @Binding var selected: Difficulty?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(label: "すべて", color: .gray, isSelected: selected == nil) {
                    selected = nil
                }
                ForEach(Difficulty.allCases, id: \.rawValue) { diff in
                    FilterChip(label: diff.label, color: diff.color, isSelected: selected == diff) {
                        selected = selected == diff ? nil : diff
                    }
                }
            }
        }
    }
}

struct FilterChip: View {
    let label: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.caption.bold())
                .foregroundStyle(isSelected ? .white : color)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(
                    isSelected ? color : color.opacity(0.12),
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

// ── 問題リスト行 ─────────────────────────────────
struct ProblemRowView: View {
    let problem: Problem
    @EnvironmentObject var appState: AppState

    var body: some View {
        HStack(spacing: 12) {
            // 難易度カラーバー
            RoundedRectangle(cornerRadius: 3)
                .fill(problem.difficulty.color)
                .frame(width: 4, height: 52)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(problem.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Spacer()
                    DifficultyBadge(difficulty: problem.difficulty)
                }

                Text(problem.question)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            // ステータスアイコン
            VStack(spacing: 6) {
                if appState.bookmarkedProblemIds.contains(problem.id) {
                    Image(systemName: "bookmark.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
                if appState.solvedProblemIds.contains(problem.id) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// ── 難易度バッジ ─────────────────────────────────
struct DifficultyBadge: View {
    let difficulty: Difficulty

    var body: some View {
        Text(difficulty.label)
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(difficulty.color)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(difficulty.color.opacity(0.12), in: Capsule())
    }
}
