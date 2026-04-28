import SwiftUI

struct ProblemDetailView: View {
    let problem: Problem
    @EnvironmentObject var appState: AppState
    @Environment(\.horizontalSizeClass) var sizeClass
    @State private var currentStep: Int = 0
    @State private var showAllSteps: Bool = false
    @State private var showAnswer: Bool = false
    @State private var showHint: Bool = false

    var body: some View {
        Group {
            if sizeClass == .regular {
                iPadLayout
            } else {
                iPhoneLayout
            }
        }
        .navigationTitle(problem.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarContent }
        .onAppear { appState.markSolved(problemId: problem.id) }
    }

    // ── iPhone: 縦スクロール ──────────────────────────
    private var iPhoneLayout: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                questionSection
                    .padding(.horizontal)

                circuitSection
                    .padding(.horizontal)

                if showHint {
                    hintSection
                        .padding(.horizontal)
                }

                solutionSection
                    .padding(.horizontal)

                if showAnswer {
                    answerSection
                        .padding(.horizontal)
                }

                AdBannerView()
                    .padding(.horizontal)
            }
            .padding(.vertical)
        }
    }

    // ── iPad: 左に図・右に解説 ────────────────────────
    private var iPadLayout: some View {
        HStack(alignment: .top, spacing: 0) {
            // 左ペイン：問題文＋回路図
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    questionSection
                    circuitSection
                    if showHint { hintSection }
                    if showAnswer { answerSection }
                }
                .padding(24)
            }
            .frame(maxWidth: .infinity)
            .background(Color(.secondarySystemBackground))

            Divider()

            // 右ペイン：解説ステップ
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    solutionSection
                }
                .padding(24)
            }
            .frame(maxWidth: .infinity)
        }
    }

    // ── セクション ──────────────────────────────────

    private var questionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                DifficultyBadge(difficulty: problem.difficulty)
                Spacer()
                Button {
                    withAnimation { showHint.toggle() }
                } label: {
                    Label(showHint ? "ヒントを隠す" : "ヒントを見る", systemImage: "lightbulb")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                .tint(.orange)
            }

            Text("問題")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            Text(problem.question)
                .font(.body)
                .lineSpacing(6)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
    }

    private var circuitSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("回路図")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            CircuitDiagramView(circuitType: problem.circuitType)
        }
    }

    private var hintSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("ヒント", systemImage: "lightbulb.fill")
                .font(.caption.bold())
                .foregroundStyle(.orange)
            ForEach(Array(problem.hints.enumerated()), id: \.offset) { i, hint in
                HStack(alignment: .top, spacing: 8) {
                    Text("\(i + 1).")
                        .font(.caption.bold())
                        .foregroundStyle(.orange)
                    Text(hint)
                        .font(.caption)
                }
            }
        }
        .padding(14)
        .background(.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }

    private var solutionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // ヘッダー
            HStack {
                Text("解説")
                    .font(.headline)
                Spacer()
                Button {
                    withAnimation { showAllSteps.toggle() }
                } label: {
                    Text(showAllSteps ? "ステップ別表示" : "全て表示")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
            }

            if showAllSteps {
                // 全ステップ一覧
                ForEach(problem.solutionSteps) { step in
                    SolutionStepCard(step: step, isActive: true)
                }
            } else {
                // 1ステップずつ
                SolutionStepCard(step: problem.solutionSteps[currentStep], isActive: true)

                // ナビゲーションボタン
                HStack(spacing: 12) {
                    Button {
                        withAnimation { currentStep = max(0, currentStep - 1) }
                    } label: {
                        Label("前へ", systemImage: "chevron.left")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(currentStep == 0)

                    Text("\(currentStep + 1) / \(problem.solutionSteps.count)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(minWidth: 50)

                    Button {
                        withAnimation {
                            if currentStep < problem.solutionSteps.count - 1 {
                                currentStep += 1
                            } else {
                                showAnswer = true
                            }
                        }
                    } label: {
                        Label(
                            currentStep < problem.solutionSteps.count - 1 ? "次へ" : "答えを見る",
                            systemImage: currentStep < problem.solutionSteps.count - 1
                                ? "chevron.right" : "checkmark.circle"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
    }

    private var answerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("答え", systemImage: "checkmark.seal.fill")
                .font(.caption.bold())
                .foregroundStyle(.green)
            Text(problem.answer)
                .font(.body.bold())
        }
        .padding(14)
        .background(.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }

    // ── ツールバー ──────────────────────────────────
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                appState.toggleBookmark(problemId: problem.id)
            } label: {
                Image(systemName: appState.bookmarkedProblemIds.contains(problem.id)
                      ? "bookmark.fill" : "bookmark")
                    .foregroundStyle(.orange)
            }
        }
    }
}

// ── 解説ステップカード ───────────────────────────
struct SolutionStepCard: View {
    let step: SolutionStep
    let isActive: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // ステップ番号とタイトル
            HStack(alignment: .top, spacing: 10) {
                ZStack {
                    Circle()
                        .fill(.blue)
                        .frame(width: 28, height: 28)
                    Text("\(step.stepNumber)")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                }
                Text(step.title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.primary)
            }

            // 数式ボックス
            if let formula = step.formula {
                Text(formula)
                    .font(.system(size: 15, design: .monospaced))
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemFill), in: RoundedRectangle(cornerRadius: 10))
            }

            // 解説文
            Text(step.explanation)
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
                .lineSpacing(5)

            // 「なぜ？」インサイト
            if let insight = step.insight {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "questionmark.circle.fill")
                        .foregroundStyle(.purple)
                        .font(.callout)
                    Text(insight)
                        .font(.system(size: 13))
                        .foregroundStyle(.purple.opacity(0.9))
                        .lineSpacing(4)
                }
                .padding(10)
                .background(.purple.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(.blue.opacity(0.2), lineWidth: 1)
        )
        .transition(.asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        ))
    }
}
