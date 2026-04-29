import SwiftUI

struct ProblemDetailView: View {
    let problem: Problem
    @EnvironmentObject var appState: AppState
    @Environment(\.horizontalSizeClass) var sizeClass

    @State private var step: Int = 0
    @State private var showAnswer = false
    @State private var showHint = false
    @State private var showCanvas = false
    @State private var showCalc = false

    var body: some View {
        ZStack {
            // ─── メインコンテンツ ───
            Group {
                if sizeClass == .regular { iPadLayout }
                else                     { iPhoneLayout }
            }

            // ─── 描画キャンバス（透明オーバーレイ）───
            if showCanvas {
                DrawingCanvasView(isVisible: $showCanvas)
                    .ignoresSafeArea()
                    .transition(.opacity)
            }

            // ─── フローティングボタン ───
            if !showCanvas {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        VStack(spacing: 12) {
                            // 電卓
                            FloatingActionButton(
                                icon: "function",
                                color: .indigo,
                                badge: showCalc
                            ) { showCalc.toggle() }

                            // 描画
                            FloatingActionButton(
                                icon: "pencil.tip",
                                color: .orange,
                                badge: false
                            ) { withAnimation { showCanvas = true } }
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 24)
                    }
                }
            }

            // ─── 電卓 ───
            if showCalc {
                Color.black.opacity(0.25)
                    .ignoresSafeArea()
                    .onTapGesture { showCalc = false }
                CalculatorView(isPresented: $showCalc)
                    .shadow(radius: 20)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .navigationTitle(problem.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarItems }
        .onAppear { appState.markSolved(problemId: problem.id) }
        .animation(.easeInOut(duration: 0.2), value: showCalc)
        .animation(.easeInOut(duration: 0.2), value: showCanvas)
    }

    // ── iPhone レイアウト（縦スクロール）───────────────

    private var iPhoneLayout: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                questionCard
                    .padding(.horizontal)
                if showHint { hintCard.padding(.horizontal) }
                circuitSection
                    .padding(.horizontal)
                stepSection
                    .padding(.horizontal)
                if showAnswer { answerCard.padding(.horizontal) }
                AdBannerView().padding(.horizontal)
            }
            .padding(.vertical, 16)
        }
    }

    // ── iPad レイアウト（左: 問題+図 / 右: 解説）────────

    private var iPadLayout: some View {
        HStack(alignment: .top, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    questionCard
                    if showHint { hintCard }
                    circuitSection
                    if showAnswer { answerCard }
                }
                .padding(24)
            }
            .frame(maxWidth: .infinity)
            .background(Color(.secondarySystemBackground))

            Divider()

            ScrollView {
                stepSection.padding(24)
            }
            .frame(maxWidth: .infinity)
        }
    }

    // ── 問題カード ────────────────────────────────

    private var questionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                DifficultyBadge(difficulty: problem.difficulty)
                Spacer()
                Button {
                    withAnimation(.spring(duration: 0.3)) { showHint.toggle() }
                } label: {
                    Label(showHint ? "ヒントを隠す" : "ヒントを見る",
                          systemImage: showHint ? "lightbulb.fill" : "lightbulb")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                .tint(.orange)
                .controlSize(.small)
            }
            Text(problem.question)
                .font(.body)
                .lineSpacing(6)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
    }

    // ── ヒントカード ──────────────────────────────

    private var hintCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("ヒント", systemImage: "lightbulb.fill")
                .font(.caption.bold())
                .foregroundStyle(.orange)
            ForEach(Array(problem.hints.enumerated()), id: \.offset) { i, h in
                Label("\(i+1). \(h)", systemImage: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }

    // ── 回路図 ────────────────────────────────────

    private var circuitSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("回路図")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            CircuitDiagramView(circuitType: problem.circuitType)
        }
    }

    // ── 解説ステップ（ステップ式のみ）───────────────

    private var stepSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("解説")
                .font(.headline)

            // ステップカード
            SolutionStepCard(step: problem.solutionSteps[step])
                .id(step)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal:   .move(edge: .leading).combined(with: .opacity)
                ))

            // ナビゲーション
            HStack(spacing: 16) {
                Button {
                    withAnimation(.spring(duration: 0.3)) { step = max(0, step - 1) }
                } label: {
                    Image(systemName: "chevron.left.circle.fill")
                        .font(.title2)
                        .foregroundStyle(step > 0 ? Color.blue : Color(.systemGray4))
                }
                .disabled(step == 0)

                Spacer()

                // ステップドット
                HStack(spacing: 6) {
                    ForEach(0..<problem.solutionSteps.count, id: \.self) { i in
                        Circle()
                            .fill(i == step ? Color.blue : Color(.systemGray4))
                            .frame(width: i == step ? 10 : 7, height: i == step ? 10 : 7)
                            .animation(.spring(duration: 0.2), value: step)
                    }
                }

                Spacer()

                let isLast = step == problem.solutionSteps.count - 1
                Button {
                    withAnimation(.spring(duration: 0.3)) {
                        if isLast { showAnswer = true }
                        else      { step += 1 }
                    }
                } label: {
                    if isLast {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.green)
                    } else {
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.blue)
                    }
                }
            }
        }
    }

    // ── 答えカード ────────────────────────────────

    private var answerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("答え", systemImage: "checkmark.seal.fill")
                .font(.caption.bold())
                .foregroundStyle(.green)
            Text(problem.answer)
                .font(.body.bold())
        }
        .padding(14)
        .background(.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .transition(.scale.combined(with: .opacity))
    }

    // ── ツールバー ────────────────────────────────

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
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

// ── ステップカード ─────────────────────────────────

struct SolutionStepCard: View {
    let step: SolutionStep

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // ステップ番号＋タイトル
            HStack(alignment: .top, spacing: 10) {
                ZStack {
                    Circle().fill(.blue).frame(width: 30, height: 30)
                    Text("\(step.stepNumber)")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                }
                Text(step.title)
                    .font(.system(size: 15, weight: .bold))
            }

            // 数式ボックス
            if let formula = step.formula {
                Text(formula)
                    .font(.system(size: 15, design: .monospaced))
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemFill), in: RoundedRectangle(cornerRadius: 10))
            }

            // 解説
            Text(step.explanation)
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
                .lineSpacing(5)

            // 「なぜ？」インサイト
            if let insight = step.insight {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "questionmark.circle.fill")
                        .foregroundStyle(.purple)
                    Text(insight)
                        .font(.system(size: 13))
                        .foregroundStyle(.purple.opacity(0.9))
                        .lineSpacing(4)
                }
                .padding(10)
                .background(.purple.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(16)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(.blue.opacity(0.2), lineWidth: 1))
    }
}

// ── フローティングアクションボタン ──────────────────

struct FloatingActionButton: View {
    let icon: String
    let color: Color
    let badge: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(color, in: Circle())
                    .shadow(color: color.opacity(0.4), radius: 6, y: 3)

                if badge {
                    Circle()
                        .fill(.green)
                        .frame(width: 12, height: 12)
                        .offset(x: 2, y: -2)
                }
            }
        }
        .buttonStyle(.plain)
    }
}
