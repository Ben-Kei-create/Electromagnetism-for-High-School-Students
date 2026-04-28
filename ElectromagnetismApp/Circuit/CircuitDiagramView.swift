import SwiftUI

// 等電位カラーパレット（電位が高い順）
private let equipotentialColors: [Color] = [
    Color(red: 0.9, green: 0.2, blue: 0.2),   // 0: 赤（最高電位）
    Color(red: 0.95, green: 0.55, blue: 0.1),  // 1: オレンジ
    Color(red: 0.1, green: 0.7, blue: 0.2),    // 2: 緑
    Color(red: 0.1, green: 0.4, blue: 0.9),    // 3: 青（最低電位 / 0V）
    Color(red: 0.6, green: 0.1, blue: 0.8),    // 4: 紫
    Color(red: 0.2, green: 0.7, blue: 0.8),    // 5: シアン
]

func equipotentialColor(_ group: Int) -> Color {
    guard group >= 0 && group < equipotentialColors.count else { return .gray }
    return equipotentialColors[group]
}

// ─────────────────────────────────────────────
// メインビュー
// ─────────────────────────────────────────────

struct CircuitDiagramView: View {
    let circuitType: CircuitDiagramType
    @State private var animationPhase: Double = 0
    @State private var showEquipotential: Bool = true

    var body: some View {
        VStack(spacing: 8) {
            // 回路図キャンバス
            Canvas { ctx, size in
                CircuitRenderer.draw(
                    type: circuitType,
                    context: ctx,
                    size: size,
                    animationPhase: animationPhase,
                    showEquipotential: showEquipotential
                )
            }
            .frame(maxWidth: .infinity)
            .frame(height: 220)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(.separator), lineWidth: 1)
            )

            // コントロール
            HStack(spacing: 16) {
                Toggle(isOn: $showEquipotential) {
                    Label("等電位カラー", systemImage: "paintpalette")
                        .font(.caption)
                }
                .toggleStyle(.button)
                .buttonStyle(.bordered)
                .tint(.blue)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                animationPhase = 1.0
            }
        }
    }
}

// ─────────────────────────────────────────────
// レンダラー（Canvas描画ロジック）
// ─────────────────────────────────────────────

struct CircuitRenderer {
    static func draw(
        type: CircuitDiagramType,
        context: GraphicsContext,
        size: CGSize,
        animationPhase: Double,
        showEquipotential: Bool
    ) {
        let scale = min(size.width / 300, size.height / 220)
        var ctx = context
        ctx.translateBy(x: (size.width - 300 * scale) / 2,
                        y: (size.height - 220 * scale) / 2)
        ctx.scaleBy(x: scale, y: scale)

        switch type {
        case .singleResistor:
            drawSingleResistor(ctx, animationPhase, showEquipotential)
        case .seriesTwoResistors:
            drawSeriesTwoResistors(ctx, animationPhase, showEquipotential)
        case .parallelTwoResistors:
            drawParallelTwoResistors(ctx, animationPhase, showEquipotential)
        case .seriesThreeResistors:
            drawSeriesThreeResistors(ctx, animationPhase, showEquipotential)
        case .mixedResistors:
            drawMixedResistors(ctx, animationPhase, showEquipotential)
        case .withInternalResistance:
            drawWithInternalResistance(ctx, animationPhase, showEquipotential)
        case .kirchhoffTwoLoop:
            drawKirchhoffTwoLoop(ctx, animationPhase, showEquipotential)
        case .bridgeCircuit:
            drawBridgeCircuit(ctx, animationPhase, showEquipotential)
        case .twoBatteriesSeries:
            drawTwoBatteriesSeries(ctx, animationPhase, showEquipotential)
        default:
            drawPlaceholder(ctx)
        }
    }

    // ── 描画ヘルパー ──────────────────────────────

    static func wire(_ ctx: GraphicsContext, from: CGPoint, to: CGPoint, color: Color, width: CGFloat = 2.5) {
        var p = Path()
        p.move(to: from)
        p.addLine(to: to)
        ctx.stroke(p, with: .color(color), lineWidth: width)
    }

    // 抵抗記号（ジグザグ）
    static func resistor(_ ctx: GraphicsContext, from: CGPoint, to: CGPoint,
                         label: String, value: String,
                         color1: Color, color2: Color) {
        let dx = to.x - from.x
        let dy = to.y - from.y
        let len = sqrt(dx * dx + dy * dy)
        guard len > 0 else { return }
        let ux = dx / len, uy = dy / len
        let px = -uy, py = ux  // 垂直方向

        let bodyLen: CGFloat = 50
        let leadLen = (len - bodyLen) / 2
        let p1 = CGPoint(x: from.x + ux * leadLen, y: from.y + uy * leadLen)
        let p2 = CGPoint(x: to.x - ux * leadLen, y: to.y - uy * leadLen)

        // リード線
        wire(ctx, from: from, to: p1, color: color1)
        wire(ctx, from: p2, to: to, color: color2)

        // ジグザグ本体（6山）
        let peaks = 6
        let segLen = bodyLen / CGFloat(peaks * 2)
        let amplitude: CGFloat = 8
        var zigzag = Path()
        zigzag.move(to: p1)
        for i in 0..<(peaks * 2) {
            let t = CGFloat(i + 1) * segLen
            let side: CGFloat = (i % 2 == 0) ? amplitude : -amplitude
            let pt = CGPoint(
                x: p1.x + ux * t + px * side,
                y: p1.y + uy * t + py * side
            )
            zigzag.addLine(to: pt)
        }
        zigzag.addLine(to: p2)
        ctx.stroke(zigzag, with: .color(.primary), lineWidth: 2.5)

        // ラベル
        let mid = CGPoint(x: (from.x + to.x) / 2, y: (from.y + to.y) / 2)
        let labelOffset: CGFloat = 14
        drawLabel(ctx, at: CGPoint(x: mid.x + px * labelOffset, y: mid.y + py * labelOffset),
                  text: "\(label)\n\(value)", size: 11)
    }

    // 電池記号
    static func battery(_ ctx: GraphicsContext, from: CGPoint, to: CGPoint,
                        label: String,
                        colorNeg: Color, colorPos: Color) {
        let dx = to.x - from.x
        let dy = to.y - from.y
        let len = sqrt(dx * dx + dy * dy)
        guard len > 0 else { return }
        let ux = dx / len, uy = dy / len
        let px = -uy, py = ux

        let gapHalf: CGFloat = 6
        let center = CGPoint(x: (from.x + to.x) / 2, y: (from.y + to.y) / 2)
        let neg = CGPoint(x: center.x - ux * gapHalf, y: center.y - uy * gapHalf)
        let pos = CGPoint(x: center.x + ux * gapHalf, y: center.y + uy * gapHalf)

        wire(ctx, from: from, to: neg, color: colorNeg)
        wire(ctx, from: pos, to: to, color: colorPos)

        // 短い線（マイナス極）
        var shortLine = Path()
        shortLine.move(to: CGPoint(x: neg.x + px * 8, y: neg.y + py * 8))
        shortLine.addLine(to: CGPoint(x: neg.x - px * 8, y: neg.y - py * 8))
        ctx.stroke(shortLine, with: .color(.primary), lineWidth: 2.5)

        // 長い線（プラス極）
        var longLine = Path()
        longLine.move(to: CGPoint(x: pos.x + px * 14, y: pos.y + py * 14))
        longLine.addLine(to: CGPoint(x: pos.x - px * 14, y: pos.y - py * 14))
        ctx.stroke(longLine, with: .color(.primary), lineWidth: 2.5)

        // ＋／－ 記号
        let mid = CGPoint(x: (from.x + to.x) / 2, y: (from.y + to.y) / 2)
        let labelPt = CGPoint(x: mid.x + px * 22, y: mid.y + py * 22)
        drawLabel(ctx, at: labelPt, text: label, size: 11)
    }

    // 電流アニメーション（点が動く）
    static func currentParticles(_ ctx: GraphicsContext, path: [CGPoint], phase: Double, color: Color = .yellow) {
        guard path.count >= 2 else { return }
        // パスの総長を計算
        var totalLen: CGFloat = 0
        var segments: [(CGPoint, CGPoint, CGFloat)] = []
        for i in 0..<path.count - 1 {
            let dx = path[i+1].x - path[i].x
            let dy = path[i+1].y - path[i].y
            let l = sqrt(dx*dx + dy*dy)
            segments.append((path[i], path[i+1], l))
            totalLen += l
        }

        let particleCount = 5
        for k in 0..<particleCount {
            let t = (phase + Double(k) / Double(particleCount)).truncatingRemainder(dividingBy: 1.0)
            var dist = CGFloat(t) * totalLen
            var pt = path[0]
            for (s, e, l) in segments {
                if dist <= l {
                    let ratio = dist / l
                    pt = CGPoint(x: s.x + (e.x - s.x) * ratio, y: s.y + (e.y - s.y) * ratio)
                    break
                }
                dist -= l
            }
            ctx.fill(Path(ellipseIn: CGRect(x: pt.x - 4, y: pt.y - 4, width: 8, height: 8)),
                     with: .color(color))
        }
    }

    static func drawLabel(_ ctx: GraphicsContext, at pt: CGPoint, text: String, size: CGFloat = 12) {
        ctx.draw(
            Text(text).font(.system(size: size, weight: .medium)).foregroundColor(.primary),
            at: pt
        )
    }

    static func drawPlaceholder(_ ctx: GraphicsContext) {
        ctx.draw(
            Text("回路図準備中").font(.title3).foregroundColor(.secondary),
            at: CGPoint(x: 150, y: 110)
        )
    }

    // ─────────────────────────────────────────────
    // 各回路の描画
    // ─────────────────────────────────────────────

    // 1. 1電池 + 1抵抗（最もシンプル）
    static func drawSingleResistor(_ ctx: GraphicsContext, _ phase: Double, _ showEq: Bool) {
        // レイアウト: 長方形ループ
        // 上辺中央に抵抗、下辺中央に電池
        let topY: CGFloat = 50
        let botY: CGFloat = 170
        let leftX: CGFloat = 40
        let rightX: CGFloat = 260

        let highColor = showEq ? equipotentialColor(0) : Color.primary
        let lowColor  = showEq ? equipotentialColor(3) : Color.primary

        // 上辺（高電位）
        wire(ctx, from: CGPoint(x: leftX, y: topY), to: CGPoint(x: 100, y: topY), color: highColor)
        wire(ctx, from: CGPoint(x: 200, y: topY), to: CGPoint(x: rightX, y: topY), color: highColor)
        // 右辺
        wire(ctx, from: CGPoint(x: rightX, y: topY), to: CGPoint(x: rightX, y: botY), color: highColor)
        // 下辺（低電位）
        wire(ctx, from: CGPoint(x: leftX, y: botY), to: CGPoint(x: 100, y: botY), color: lowColor)
        wire(ctx, from: CGPoint(x: 200, y: botY), to: CGPoint(x: rightX, y: botY), color: lowColor)
        // 左辺
        wire(ctx, from: CGPoint(x: leftX, y: topY), to: CGPoint(x: leftX, y: botY), color: lowColor)

        // 抵抗（上辺）
        resistor(ctx,
                 from: CGPoint(x: 100, y: topY), to: CGPoint(x: 200, y: topY),
                 label: "R", value: "",
                 color1: highColor, color2: highColor)

        // 電池（下辺）左→右 = -→+（電流は左から右へ下辺を流れる）
        battery(ctx,
                from: CGPoint(x: 200, y: botY), to: CGPoint(x: 100, y: botY),
                label: "E",
                colorNeg: lowColor, colorPos: lowColor)

        // 電流アニメーション（時計回り）
        let loop: [CGPoint] = [
            CGPoint(x: 150, y: topY),
            CGPoint(x: rightX, y: topY),
            CGPoint(x: rightX, y: botY),
            CGPoint(x: 150, y: botY),
            CGPoint(x: leftX, y: botY),
            CGPoint(x: leftX, y: topY),
            CGPoint(x: 150, y: topY)
        ]
        currentParticles(ctx, path: loop, phase: phase)

        // 電流ラベル
        drawLabel(ctx, at: CGPoint(x: 280, y: 110), text: "I →", size: 13)
    }

    // 2. 直列2抵抗
    static func drawSeriesTwoResistors(_ ctx: GraphicsContext, _ phase: Double, _ showEq: Bool) {
        let topY: CGFloat = 50
        let botY: CGFloat = 170
        let leftX: CGFloat = 30
        let rightX: CGFloat = 270

        // 3つの等電位ノード: 0=高, 1=中, 2=低
        let c0 = showEq ? equipotentialColor(0) : Color.primary
        let c1 = showEq ? equipotentialColor(2) : Color.primary
        let c2 = showEq ? equipotentialColor(3) : Color.primary

        // 上辺（R1とR2の間に中間電位ノード）
        wire(ctx, from: CGPoint(x: leftX, y: topY), to: CGPoint(x: 80, y: topY), color: c0)
        // R1: 80→160
        wire(ctx, from: CGPoint(x: 160, y: topY), to: CGPoint(x: 210, y: topY), color: c1)
        // R2: 210→270... wait, let me recalc
        // R1: from(80,50) to(160,50), R2: from(160,50) to(240,50)
        // between R1-R2 は c1

        wire(ctx, from: CGPoint(x: leftX, y: topY), to: CGPoint(x: 75, y: topY), color: c0)
        wire(ctx, from: CGPoint(x: 165, y: topY), to: CGPoint(x: 225, y: topY), color: c1)
        wire(ctx, from: CGPoint(x: rightX - 45, y: topY), to: CGPoint(x: rightX, y: topY), color: c2)

        // 右辺
        wire(ctx, from: CGPoint(x: rightX, y: topY), to: CGPoint(x: rightX, y: botY), color: c2)
        // 下辺・左辺
        wire(ctx, from: CGPoint(x: leftX, y: botY), to: CGPoint(x: rightX, y: botY), color: c2)
        wire(ctx, from: CGPoint(x: leftX, y: topY), to: CGPoint(x: leftX, y: botY), color: c0)

        // R1, R2
        resistor(ctx, from: CGPoint(x: 75, y: topY), to: CGPoint(x: 165, y: topY),
                 label: "R₁", value: "", color1: c0, color2: c1)
        resistor(ctx, from: CGPoint(x: 165, y: topY), to: CGPoint(x: 255, y: topY),
                 label: "R₂", value: "", color1: c1, color2: c2)

        // 電池（下辺）
        battery(ctx, from: CGPoint(x: 200, y: botY), to: CGPoint(x: 100, y: botY),
                label: "E", colorNeg: c2, colorPos: c2)

        // 中間電位ノードの点
        if showEq {
            ctx.fill(Path(ellipseIn: CGRect(x: 161, y: 46, width: 8, height: 8)), with: .color(c1))
        }

        // 電流
        let loop: [CGPoint] = [
            CGPoint(x: 150, y: topY), CGPoint(x: rightX, y: topY),
            CGPoint(x: rightX, y: botY), CGPoint(x: 150, y: botY),
            CGPoint(x: leftX, y: botY), CGPoint(x: leftX, y: topY), CGPoint(x: 150, y: topY)
        ]
        currentParticles(ctx, path: loop, phase: phase)
    }

    // 3. 並列2抵抗
    static func drawParallelTwoResistors(_ ctx: GraphicsContext, _ phase: Double, _ showEq: Bool) {
        let topY: CGFloat = 50
        let botY: CGFloat = 170
        let leftX: CGFloat = 30
        let rightX: CGFloat = 270
        let r1Y: CGFloat = 80
        let r2Y: CGFloat = 140

        let c0 = showEq ? equipotentialColor(0) : Color.primary
        let c3 = showEq ? equipotentialColor(3) : Color.primary

        // 左・右の縦幹線（同電位）
        wire(ctx, from: CGPoint(x: leftX, y: topY), to: CGPoint(x: leftX, y: r1Y), color: c0)
        wire(ctx, from: CGPoint(x: leftX, y: r1Y), to: CGPoint(x: leftX, y: r2Y), color: c0)
        wire(ctx, from: CGPoint(x: leftX, y: r2Y), to: CGPoint(x: leftX, y: botY), color: c3)

        wire(ctx, from: CGPoint(x: rightX, y: topY), to: CGPoint(x: rightX, y: r1Y), color: c0)
        wire(ctx, from: CGPoint(x: rightX, y: r1Y), to: CGPoint(x: rightX, y: r2Y), color: c3)
        wire(ctx, from: CGPoint(x: rightX, y: r2Y), to: CGPoint(x: rightX, y: botY), color: c3)

        // 上辺・下辺
        wire(ctx, from: CGPoint(x: leftX, y: topY), to: CGPoint(x: rightX, y: topY), color: c0)
        wire(ctx, from: CGPoint(x: leftX, y: botY), to: CGPoint(x: rightX, y: botY), color: c3)

        // R1（上）
        resistor(ctx, from: CGPoint(x: leftX, y: r1Y), to: CGPoint(x: rightX, y: r1Y),
                 label: "R₁", value: "", color1: c0, color2: c3)
        // R2（下）
        resistor(ctx, from: CGPoint(x: leftX, y: r2Y), to: CGPoint(x: rightX, y: r2Y),
                 label: "R₂", value: "", color1: c0, color2: c3)

        // 電池（下辺中央）
        battery(ctx, from: CGPoint(x: 200, y: botY), to: CGPoint(x: 100, y: botY),
                label: "E", colorNeg: c3, colorPos: c3)

        // 電流アニメーション（2経路）
        let loop1: [CGPoint] = [
            CGPoint(x: leftX, y: r1Y), CGPoint(x: rightX, y: r1Y),
            CGPoint(x: rightX, y: botY), CGPoint(x: leftX, y: botY), CGPoint(x: leftX, y: r1Y)
        ]
        let loop2: [CGPoint] = [
            CGPoint(x: leftX, y: r2Y), CGPoint(x: rightX, y: r2Y),
            CGPoint(x: rightX, y: botY), CGPoint(x: leftX, y: botY), CGPoint(x: leftX, y: r2Y)
        ]
        currentParticles(ctx, path: loop1, phase: phase, color: .yellow)
        currentParticles(ctx, path: loop2, phase: phase + 0.5, color: .orange)
    }

    // 4. 直並列混合（R1直列 + R2||R3）
    static func drawMixedResistors(_ ctx: GraphicsContext, _ phase: Double, _ showEq: Bool) {
        let topY: CGFloat = 50
        let botY: CGFloat = 170
        let leftX: CGFloat = 30
        let rightX: CGFloat = 270
        let midX: CGFloat = 160
        let r2Y: CGFloat = 80
        let r3Y: CGFloat = 140

        let c0 = showEq ? equipotentialColor(0) : Color.primary
        let c1 = showEq ? equipotentialColor(2) : Color.primary
        let c3 = showEq ? equipotentialColor(3) : Color.primary

        // 上辺（左→R1→中間）
        wire(ctx, from: CGPoint(x: leftX, y: topY), to: CGPoint(x: 75, y: topY), color: c0)
        resistor(ctx, from: CGPoint(x: 75, y: topY), to: CGPoint(x: 165, y: topY),
                 label: "R₁", value: "", color1: c0, color2: c1)

        // 中間→右（幹線）
        wire(ctx, from: CGPoint(x: midX, y: topY), to: CGPoint(x: midX, y: r2Y), color: c1)
        wire(ctx, from: CGPoint(x: midX, y: r3Y), to: CGPoint(x: midX, y: botY), color: c3)

        // R2（上の並列枝）
        wire(ctx, from: CGPoint(x: midX, y: r2Y), to: CGPoint(x: midX + 10, y: r2Y), color: c1)
        resistor(ctx, from: CGPoint(x: midX + 10, y: r2Y), to: CGPoint(x: rightX - 10, y: r2Y),
                 label: "R₂", value: "", color1: c1, color2: c3)
        wire(ctx, from: CGPoint(x: rightX - 10, y: r2Y), to: CGPoint(x: rightX, y: r2Y), color: c3)

        // R3（下の並列枝）
        wire(ctx, from: CGPoint(x: midX, y: r3Y), to: CGPoint(x: midX + 10, y: r3Y), color: c1)
        resistor(ctx, from: CGPoint(x: midX + 10, y: r3Y), to: CGPoint(x: rightX - 10, y: r3Y),
                 label: "R₃", value: "", color1: c1, color2: c3)
        wire(ctx, from: CGPoint(x: rightX - 10, y: r3Y), to: CGPoint(x: rightX, y: r3Y), color: c3)

        // 右辺（R2・R3の接続）
        wire(ctx, from: CGPoint(x: rightX, y: r2Y), to: CGPoint(x: rightX, y: r3Y), color: c3)
        wire(ctx, from: CGPoint(x: rightX, y: r3Y), to: CGPoint(x: rightX, y: botY), color: c3)

        // 下辺・左辺
        wire(ctx, from: CGPoint(x: leftX, y: botY), to: CGPoint(x: rightX, y: botY), color: c3)
        wire(ctx, from: CGPoint(x: leftX, y: topY), to: CGPoint(x: leftX, y: botY), color: c0)

        battery(ctx, from: CGPoint(x: 200, y: botY), to: CGPoint(x: 100, y: botY),
                label: "E", colorNeg: c3, colorPos: c0)
    }

    // 5. 内部抵抗付き電池
    static func drawWithInternalResistance(_ ctx: GraphicsContext, _ phase: Double, _ showEq: Bool) {
        let topY: CGFloat = 50
        let botY: CGFloat = 170
        let leftX: CGFloat = 30
        let rightX: CGFloat = 270

        let c0 = showEq ? equipotentialColor(0) : Color.primary
        let c1 = showEq ? equipotentialColor(1) : Color.primary
        let c3 = showEq ? equipotentialColor(3) : Color.primary

        // 上辺（外部抵抗R）
        wire(ctx, from: CGPoint(x: leftX, y: topY), to: CGPoint(x: 80, y: topY), color: c0)
        resistor(ctx, from: CGPoint(x: 80, y: topY), to: CGPoint(x: 220, y: topY),
                 label: "R", value: "（外部）", color1: c0, color2: c0)
        wire(ctx, from: CGPoint(x: 220, y: topY), to: CGPoint(x: rightX, y: topY), color: c0)

        // 右辺・下辺・左辺
        wire(ctx, from: CGPoint(x: rightX, y: topY), to: CGPoint(x: rightX, y: botY), color: c0)

        // 下辺: 電池(起電力) + 内部抵抗r
        // 右側に内部抵抗r, 中央に電池
        wire(ctx, from: CGPoint(x: rightX, y: botY), to: CGPoint(x: 230, y: botY), color: c0)
        resistor(ctx, from: CGPoint(x: 230, y: botY), to: CGPoint(x: 170, y: botY),
                 label: "r", value: "（内部）", color1: c0, color2: c1)
        battery(ctx, from: CGPoint(x: 170, y: botY), to: CGPoint(x: 100, y: botY),
                label: "E", colorNeg: c3, colorPos: c1)
        wire(ctx, from: CGPoint(x: 100, y: botY), to: CGPoint(x: leftX, y: botY), color: c3)

        wire(ctx, from: CGPoint(x: leftX, y: topY), to: CGPoint(x: leftX, y: botY), color: c3)

        // 端子電圧の表示
        drawLabel(ctx, at: CGPoint(x: 150, y: 195), text: "端子電圧 V = E − rI", size: 11)

        let loop: [CGPoint] = [
            CGPoint(x: 150, y: topY), CGPoint(x: rightX, y: topY),
            CGPoint(x: rightX, y: botY), CGPoint(x: 150, y: botY),
            CGPoint(x: leftX, y: botY), CGPoint(x: leftX, y: topY), CGPoint(x: 150, y: topY)
        ]
        currentParticles(ctx, path: loop, phase: phase)
    }

    // 6. 直列3抵抗（等電位3段階）
    static func drawSeriesThreeResistors(_ ctx: GraphicsContext, _ phase: Double, _ showEq: Bool) {
        let topY: CGFloat = 50
        let botY: CGFloat = 170
        let leftX: CGFloat = 20
        let rightX: CGFloat = 280

        let c0 = showEq ? equipotentialColor(0) : Color.primary
        let c1 = showEq ? equipotentialColor(1) : Color.primary
        let c2 = showEq ? equipotentialColor(2) : Color.primary
        let c3 = showEq ? equipotentialColor(3) : Color.primary

        wire(ctx, from: CGPoint(x: leftX, y: topY), to: CGPoint(x: 55, y: topY), color: c0)
        resistor(ctx, from: CGPoint(x: 55, y: topY), to: CGPoint(x: 120, y: topY),
                 label: "R₁", value: "", color1: c0, color2: c1)
        resistor(ctx, from: CGPoint(x: 120, y: topY), to: CGPoint(x: 190, y: topY),
                 label: "R₂", value: "", color1: c1, color2: c2)
        resistor(ctx, from: CGPoint(x: 190, y: topY), to: CGPoint(x: 255, y: topY),
                 label: "R₃", value: "", color1: c2, color2: c3)
        wire(ctx, from: CGPoint(x: 255, y: topY), to: CGPoint(x: rightX, y: topY), color: c3)

        wire(ctx, from: CGPoint(x: rightX, y: topY), to: CGPoint(x: rightX, y: botY), color: c3)
        wire(ctx, from: CGPoint(x: leftX, y: botY), to: CGPoint(x: rightX, y: botY), color: c3)
        wire(ctx, from: CGPoint(x: leftX, y: topY), to: CGPoint(x: leftX, y: botY), color: c0)

        battery(ctx, from: CGPoint(x: 200, y: botY), to: CGPoint(x: 100, y: botY),
                label: "E", colorNeg: c3, colorPos: c0)

        if showEq {
            ctx.fill(Path(ellipseIn: CGRect(x: 116, y: 46, width: 8, height: 8)), with: .color(c1))
            ctx.fill(Path(ellipseIn: CGRect(x: 186, y: 46, width: 8, height: 8)), with: .color(c2))
        }

        let loop: [CGPoint] = [
            CGPoint(x: 150, y: topY), CGPoint(x: rightX, y: topY),
            CGPoint(x: rightX, y: botY), CGPoint(x: 150, y: botY),
            CGPoint(x: leftX, y: botY), CGPoint(x: leftX, y: topY), CGPoint(x: 150, y: topY)
        ]
        currentParticles(ctx, path: loop, phase: phase)
    }

    // 7. キルヒホッフ（2ループ）
    static func drawKirchhoffTwoLoop(_ ctx: GraphicsContext, _ phase: Double, _ showEq: Bool) {
        let topY: CGFloat = 40
        let botY: CGFloat = 180
        let x0: CGFloat = 20
        let x1: CGFloat = 140
        let x2: CGFloat = 280

        let primary = Color.primary

        wire(ctx, from: CGPoint(x: x0, y: topY), to: CGPoint(x: x2, y: topY), color: primary)
        wire(ctx, from: CGPoint(x: x0, y: botY), to: CGPoint(x: x2, y: botY), color: primary)
        wire(ctx, from: CGPoint(x: x0, y: topY), to: CGPoint(x: x0, y: botY), color: primary)
        wire(ctx, from: CGPoint(x: x2, y: topY), to: CGPoint(x: x2, y: botY), color: primary)
        wire(ctx, from: CGPoint(x: x1, y: topY), to: CGPoint(x: x1, y: botY), color: primary)

        // R1（左上）
        resistor(ctx, from: CGPoint(x: x0, y: topY), to: CGPoint(x: x1, y: topY),
                 label: "R₁", value: "", color1: primary, color2: primary)
        // R2（中央縦）
        resistor(ctx, from: CGPoint(x: x1, y: topY + 30), to: CGPoint(x: x1, y: botY - 30),
                 label: "R₂", value: "", color1: primary, color2: primary)
        // R3（右上）
        resistor(ctx, from: CGPoint(x: x1, y: topY), to: CGPoint(x: x2, y: topY),
                 label: "R₃", value: "", color1: primary, color2: primary)

        // E1（左下）
        battery(ctx, from: CGPoint(x: x0, y: botY - 10), to: CGPoint(x: x0, y: botY + 10),
                label: "E₁", colorNeg: primary, colorPos: primary)
        battery(ctx, from: CGPoint(x: x2 - 10, y: botY), to: CGPoint(x: x2 + 10, y: botY),
                label: "E₂", colorNeg: primary, colorPos: primary)

        drawLabel(ctx, at: CGPoint(x: 70, y: 120), text: "I₁", size: 12)
        drawLabel(ctx, at: CGPoint(x: 150, y: 120), text: "I₂", size: 12)
        drawLabel(ctx, at: CGPoint(x: 215, y: 120), text: "I₃", size: 12)
    }

    // 8. ブリッジ回路（ホイートストン）
    static func drawBridgeCircuit(_ ctx: GraphicsContext, _ phase: Double, _ showEq: Bool) {
        let cx: CGFloat = 150, cy: CGFloat = 110
        let top    = CGPoint(x: cx, y: 30)
        let left   = CGPoint(x: 50, y: cy)
        let right  = CGPoint(x: 250, y: cy)
        let bottom = CGPoint(x: cx, y: 190)

        let primary = Color.primary
        let balanced = showEq ? Color.green : primary

        // 4辺の抵抗
        resistor(ctx, from: top, to: left, label: "R₁", value: "", color1: primary, color2: primary)
        resistor(ctx, from: top, to: right, label: "R₂", value: "", color1: primary, color2: primary)
        resistor(ctx, from: left, to: bottom, label: "R₃", value: "", color1: primary, color2: primary)
        resistor(ctx, from: right, to: bottom, label: "R₄", value: "", color1: primary, color2: primary)

        // 検流計（中央）
        let midPath = Path { p in
            p.move(to: left)
            p.addLine(to: right)
        }
        ctx.stroke(midPath, with: .color(balanced), style: StrokeStyle(lineWidth: 2, dash: [5, 3]))
        drawLabel(ctx, at: CGPoint(x: cx, y: cy - 12), text: "G", size: 12)

        // 電池（下）
        battery(ctx, from: CGPoint(x: bottom.x + 20, y: bottom.y),
                to: CGPoint(x: bottom.x - 20, y: bottom.y),
                label: "E", colorNeg: primary, colorPos: primary)

        if showEq {
            drawLabel(ctx, at: CGPoint(x: cx, y: 210), text: "平衡: R₁/R₂ = R₃/R₄", size: 10)
        }
    }

    // 9. 2電池直列
    static func drawTwoBatteriesSeries(_ ctx: GraphicsContext, _ phase: Double, _ showEq: Bool) {
        let topY: CGFloat = 50, botY: CGFloat = 170
        let leftX: CGFloat = 30, rightX: CGFloat = 270
        let primary = Color.primary

        wire(ctx, from: CGPoint(x: leftX, y: topY), to: CGPoint(x: 100, y: topY), color: primary)
        resistor(ctx, from: CGPoint(x: 100, y: topY), to: CGPoint(x: 200, y: topY),
                 label: "R", value: "", color1: primary, color2: primary)
        wire(ctx, from: CGPoint(x: 200, y: topY), to: CGPoint(x: rightX, y: topY), color: primary)
        wire(ctx, from: CGPoint(x: rightX, y: topY), to: CGPoint(x: rightX, y: botY), color: primary)

        // E1（下辺右）
        wire(ctx, from: CGPoint(x: rightX, y: botY), to: CGPoint(x: 220, y: botY), color: primary)
        battery(ctx, from: CGPoint(x: 220, y: botY), to: CGPoint(x: 160, y: botY),
                label: "E₁", colorNeg: primary, colorPos: primary)
        battery(ctx, from: CGPoint(x: 160, y: botY), to: CGPoint(x: 100, y: botY),
                label: "E₂", colorNeg: primary, colorPos: primary)
        wire(ctx, from: CGPoint(x: 100, y: botY), to: CGPoint(x: leftX, y: botY), color: primary)
        wire(ctx, from: CGPoint(x: leftX, y: botY), to: CGPoint(x: leftX, y: topY), color: primary)

        let loop: [CGPoint] = [
            CGPoint(x: 150, y: topY), CGPoint(x: rightX, y: topY),
            CGPoint(x: rightX, y: botY), CGPoint(x: 150, y: botY),
            CGPoint(x: leftX, y: botY), CGPoint(x: leftX, y: topY), CGPoint(x: 150, y: topY)
        ]
        currentParticles(ctx, path: loop, phase: phase)
    }
}
