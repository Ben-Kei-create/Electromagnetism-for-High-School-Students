import SwiftUI

// 等電位グループカラー（電位が高い順）
// group 0 = 最高電位（赤）, group 3 = 0V（青）
private let eqColors: [Color] = [
    Color(red: 0.9, green: 0.15, blue: 0.15),  // 0: 赤
    Color(red: 0.95, green: 0.50, blue: 0.05), // 1: オレンジ
    Color(red: 0.10, green: 0.65, blue: 0.20), // 2: 緑
    Color(red: 0.10, green: 0.35, blue: 0.90), // 3: 青
]

func eqColor(_ g: Int) -> Color { eqColors[max(0, min(g, eqColors.count - 1))] }

// ─────────────────────────────────────────────
// ビュー
// ─────────────────────────────────────────────

struct CircuitDiagramView: View {
    let circuitType: CircuitDiagramType
    @State private var phase: Double = 0
    @State private var showEq: Bool = true

    var body: some View {
        VStack(spacing: 8) {
            Canvas { ctx, size in
                CircuitRenderer.draw(type: circuitType, ctx: ctx,
                                     size: size, phase: phase, showEq: showEq)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 230)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.separator), lineWidth: 1))

            Toggle(isOn: $showEq) {
                Label("等電位カラー", systemImage: "paintpalette")
                    .font(.caption)
            }
            .toggleStyle(.button)
            .buttonStyle(.bordered)
            .tint(.blue)
            .controlSize(.small)
        }
        .onAppear {
            withAnimation(.linear(duration: 2.5).repeatForever(autoreverses: false)) {
                phase = 1.0
            }
        }
    }
}

// ─────────────────────────────────────────────
// レンダラー
// ─────────────────────────────────────────────

struct CircuitRenderer {

    static func draw(type: CircuitDiagramType, ctx: GraphicsContext,
                     size: CGSize, phase: Double, showEq: Bool) {
        let scale = min(size.width / 300, size.height / 230)
        var c = ctx
        c.translateBy(x: (size.width  - 300 * scale) / 2,
                      y: (size.height - 230 * scale) / 2)
        c.scaleBy(x: scale, y: scale)
        switch type {
        case .singleResistor:           drawSingle(c, phase, showEq)
        case .seriesTwoResistors:       drawSeriesTwo(c, phase, showEq)
        case .parallelTwoResistors:     drawParallelTwo(c, phase, showEq)
        case .seriesThreeResistors:     drawSeriesThree(c, phase, showEq)
        case .mixedResistors:           drawMixed(c, phase, showEq)
        case .withInternalResistance:   drawInternal(c, phase, showEq)
        case .kirchhoffTwoLoop:         drawKirchhoff(c, phase, showEq)
        case .bridgeCircuit:            drawBridge(c, phase, showEq)
        case .twoBatteriesSeries:       drawTwoBatteries(c, phase, showEq)
        default: placeholder(c)
        }
    }

    // ── 基本描画プリミティブ ─────────────────────────

    static func wire(_ c: GraphicsContext, _ a: CGPoint, _ b: CGPoint,
                     _ color: Color, _ w: CGFloat = 2.5) {
        var p = Path(); p.move(to: a); p.addLine(to: b)
        c.stroke(p, with: .color(color), lineWidth: w)
    }

    // 長方形の抵抗記号（IEC / 日本規格）
    static func resistor(_ c: GraphicsContext,
                         _ from: CGPoint, _ to: CGPoint,
                         _ label: String,
                         _ col1: Color, _ col2: Color) {
        let dx = to.x - from.x, dy = to.y - from.y
        let len = hypot(dx, dy); guard len > 0 else { return }
        let ux = dx/len, uy = dy/len
        let px = -uy, py = ux           // 垂直方向

        let body: CGFloat = 42, half: CGFloat = 9
        let lead = (len - body) / 2
        let p1 = CGPoint(x: from.x + ux*lead, y: from.y + uy*lead)
        let p2 = CGPoint(x: to.x   - ux*lead, y: to.y   - uy*lead)

        // リード線
        wire(c, from, p1, col1)
        wire(c, p2, to, col2)

        // 長方形ボディ
        let corners: [CGPoint] = [
            CGPoint(x: p1.x + px*half, y: p1.y + py*half),
            CGPoint(x: p2.x + px*half, y: p2.y + py*half),
            CGPoint(x: p2.x - px*half, y: p2.y - py*half),
            CGPoint(x: p1.x - px*half, y: p1.y - py*half),
        ]
        var rect = Path()
        rect.move(to: corners[0])
        corners.dropFirst().forEach { rect.addLine(to: $0) }
        rect.closeSubpath()

        c.fill(rect, with: .color(Color(.systemBackground)))
        c.stroke(rect, with: .color(.primary), lineWidth: 2)

        // ラベル（長方形の外側）
        let mid = CGPoint(x: (from.x+to.x)/2, y: (from.y+to.y)/2)
        c.draw(
            Text(label).font(.system(size: 11, weight: .bold)).foregroundColor(.primary),
            at: CGPoint(x: mid.x + px*(half+11), y: mid.y + py*(half+11))
        )
    }

    // 電池記号（from=マイナス側, to=プラス側）
    static func battery(_ c: GraphicsContext,
                        _ from: CGPoint, _ to: CGPoint,
                        _ label: String,
                        _ colNeg: Color, _ colPos: Color) {
        let dx = to.x-from.x, dy = to.y-from.y
        let len = hypot(dx, dy); guard len > 0 else { return }
        let ux = dx/len, uy = dy/len
        let px = -uy, py = ux

        let gap: CGFloat = 7
        let mid = CGPoint(x: (from.x+to.x)/2, y: (from.y+to.y)/2)
        let negPt = CGPoint(x: mid.x - ux*gap, y: mid.y - uy*gap) // マイナス板
        let posPt = CGPoint(x: mid.x + ux*gap, y: mid.y + uy*gap) // プラス板

        // リード線
        wire(c, from, negPt, colNeg)
        wire(c, posPt, to,   colPos)

        // 短い線（−）
        var neg = Path()
        neg.move(to: CGPoint(x: negPt.x + px*7,  y: negPt.y + py*7))
        neg.addLine(to: CGPoint(x: negPt.x - px*7,  y: negPt.y - py*7))
        c.stroke(neg, with: .color(.primary), lineWidth: 2.5)

        // 長い線（＋）
        var pos = Path()
        pos.move(to: CGPoint(x: posPt.x + px*13, y: posPt.y + py*13))
        pos.addLine(to: CGPoint(x: posPt.x - px*13, y: posPt.y - py*13))
        c.stroke(pos, with: .color(.primary), lineWidth: 2.5)

        // ＋ / − ラベル
        c.draw(Text("+").font(.system(size: 10, weight: .bold)).foregroundColor(.primary),
               at: CGPoint(x: posPt.x + px*17, y: posPt.y + py*17))
        c.draw(Text("−").font(.system(size: 10, weight: .bold)).foregroundColor(.primary),
               at: CGPoint(x: negPt.x - px*17, y: negPt.y - py*17))

        // ラベル（E など）
        c.draw(Text(label).font(.system(size: 11, weight: .bold)).foregroundColor(.primary),
               at: CGPoint(x: mid.x + px*22, y: mid.y + py*22))
    }

    // 接続点（ジャンクションドット）
    static func dot(_ c: GraphicsContext, _ pt: CGPoint, _ col: Color) {
        c.fill(Path(ellipseIn: CGRect(x: pt.x-4, y: pt.y-4, width: 8, height: 8)),
               with: .color(col))
    }

    // 電流アニメーション（粒子）
    static func particles(_ c: GraphicsContext, _ path: [CGPoint],
                          _ phase: Double, _ col: Color = .yellow) {
        guard path.count >= 2 else { return }
        var segs: [(CGPoint, CGPoint, CGFloat)] = []
        var total: CGFloat = 0
        for i in 0..<path.count-1 {
            let d = hypot(path[i+1].x-path[i].x, path[i+1].y-path[i].y)
            segs.append((path[i], path[i+1], d)); total += d
        }
        for k in 0..<5 {
            let t = (phase + Double(k)/5).truncatingRemainder(dividingBy: 1) * Double(total)
            var rem = CGFloat(t)
            var pt = path[0]
            for (s, e, l) in segs {
                if rem <= l {
                    let r = rem/l
                    pt = CGPoint(x: s.x + (e.x-s.x)*r, y: s.y + (e.y-s.y)*r); break
                }
                rem -= l
            }
            c.fill(Path(ellipseIn: CGRect(x: pt.x-4, y: pt.y-4, width: 8, height: 8)),
                   with: .color(col))
        }
    }

    static func lbl(_ c: GraphicsContext, _ pt: CGPoint, _ text: String, _ size: CGFloat = 11) {
        c.draw(Text(text).font(.system(size: size, weight: .medium)).foregroundColor(.primary),
               at: pt)
    }

    static func placeholder(_ c: GraphicsContext) {
        c.draw(Text("回路図準備中").font(.title3).foregroundColor(.secondary),
               at: CGPoint(x: 150, y: 115))
    }

    // ─────────────────────────────────────────────
    // 各回路
    // 原則:
    //   battery(from=負極側, to=正極側)
    //   HIGH(赤,group0) = 正極側につながる部分
    //   LOW (青,group3) = 負極側につながる部分
    // ─────────────────────────────────────────────

    // 1. 1電池 + 1抵抗
    static func drawSingle(_ c: GraphicsContext, _ ph: Double, _ eq: Bool) {
        let T: CGFloat=55, B: CGFloat=175, L: CGFloat=35, R: CGFloat=265
        let bL: CGFloat=100, bR: CGFloat=200   // 電池の端子位置
        let hi = eq ? eqColor(0) : Color.primary
        let lo = eq ? eqColor(3) : Color.primary

        // HIGH側（電池+→左辺→上辺左→R左端）
        wire(c, CGPoint(x:bL,y:B), CGPoint(x:L,y:B), hi)
        wire(c, CGPoint(x:L,y:B),  CGPoint(x:L,y:T), hi)
        wire(c, CGPoint(x:L,y:T),  CGPoint(x:bL,y:T), hi)

        // LOW側（R右端→上辺右→右辺→電池−）
        wire(c, CGPoint(x:bR,y:T), CGPoint(x:R,y:T), lo)
        wire(c, CGPoint(x:R,y:T),  CGPoint(x:R,y:B), lo)
        wire(c, CGPoint(x:R,y:B),  CGPoint(x:bR,y:B), lo)

        resistor(c, CGPoint(x:bL,y:T), CGPoint(x:bR,y:T), "R", hi, lo)
        battery(c,  CGPoint(x:bR,y:B), CGPoint(x:bL,y:B), "E", lo, hi)

        particles(c, [CGPoint(x:L,y:T), CGPoint(x:R,y:T), CGPoint(x:R,y:B),
                      CGPoint(x:L,y:B), CGPoint(x:L,y:T)], ph)
    }

    // 2. 直列2抵抗
    static func drawSeriesTwo(_ c: GraphicsContext, _ ph: Double, _ eq: Bool) {
        let T: CGFloat=55, B: CGFloat=175, L: CGFloat=25, R: CGFloat=275
        let bL: CGFloat=100, bR: CGFloat=200
        let jct: CGFloat=150  // R1-R2 接続点
        let hi  = eq ? eqColor(0) : Color.primary
        let mid = eq ? eqColor(2) : Color.primary
        let lo  = eq ? eqColor(3) : Color.primary

        // HIGH: 電池+ → 左辺 → 上辺左 → R1左
        wire(c, CGPoint(x:bL,y:B), CGPoint(x:L,y:B), hi)
        wire(c, CGPoint(x:L,y:B),  CGPoint(x:L,y:T), hi)
        wire(c, CGPoint(x:L,y:T),  CGPoint(x:80,y:T), hi)

        // MID: R1右 = R2左 の接続点
        // LOW: R2右 → 上辺右 → 右辺 → 電池−
        wire(c, CGPoint(x:220,y:T), CGPoint(x:R,y:T), lo)
        wire(c, CGPoint(x:R,y:T),   CGPoint(x:R,y:B), lo)
        wire(c, CGPoint(x:R,y:B),   CGPoint(x:bR,y:B), lo)

        resistor(c, CGPoint(x:80,y:T),  CGPoint(x:jct,y:T), "R₁", hi,  mid)
        resistor(c, CGPoint(x:jct,y:T), CGPoint(x:220,y:T), "R₂", mid, lo)

        battery(c, CGPoint(x:bR,y:B), CGPoint(x:bL,y:B), "E", lo, hi)

        if eq { dot(c, CGPoint(x:jct,y:T), mid) }

        particles(c, [CGPoint(x:L,y:T), CGPoint(x:R,y:T), CGPoint(x:R,y:B),
                      CGPoint(x:L,y:B), CGPoint(x:L,y:T)], ph)
    }

    // 3. 並列2抵抗
    // LEFT BUS = HIGH, RIGHT BUS = LOW（トップをつなぐ水平線なし）
    static func drawParallelTwo(_ c: GraphicsContext, _ ph: Double, _ eq: Bool) {
        let R1y: CGFloat=85, R2y: CGFloat=145
        let T: CGFloat=45,  B: CGFloat=195
        let L: CGFloat=35,  Rv: CGFloat=265
        let bL: CGFloat=100, bR: CGFloat=200
        let hi = eq ? eqColor(0) : Color.primary
        let lo = eq ? eqColor(3) : Color.primary

        // LEFT BUS（全てHIGH）
        wire(c, CGPoint(x:bL,y:B), CGPoint(x:L,y:B),   hi)
        wire(c, CGPoint(x:L,y:B),  CGPoint(x:L,y:R1y), hi)
        wire(c, CGPoint(x:L,y:R1y),CGPoint(x:L,y:R2y), hi)
        wire(c, CGPoint(x:L,y:R2y),CGPoint(x:L,y:T),   hi)

        // RIGHT BUS（全てLOW）
        wire(c, CGPoint(x:Rv,y:T),  CGPoint(x:Rv,y:R1y), lo)
        wire(c, CGPoint(x:Rv,y:R1y),CGPoint(x:Rv,y:R2y), lo)
        wire(c, CGPoint(x:Rv,y:R2y),CGPoint(x:Rv,y:B),   lo)
        wire(c, CGPoint(x:Rv,y:B),  CGPoint(x:bR,y:B),   lo)

        resistor(c, CGPoint(x:L,y:R1y), CGPoint(x:Rv,y:R1y), "R₁", hi, lo)
        resistor(c, CGPoint(x:L,y:R2y), CGPoint(x:Rv,y:R2y), "R₂", hi, lo)
        battery(c,  CGPoint(x:bR,y:B),  CGPoint(x:bL,y:B),   "E",  lo, hi)

        if eq {
            dot(c, CGPoint(x:L,y:R1y),  hi)
            dot(c, CGPoint(x:L,y:R2y),  hi)
            dot(c, CGPoint(x:Rv,y:R1y), lo)
            dot(c, CGPoint(x:Rv,y:R2y), lo)
        }

        particles(c, [CGPoint(x:L,y:R1y), CGPoint(x:Rv,y:R1y),
                      CGPoint(x:Rv,y:B),  CGPoint(x:L,y:B),
                      CGPoint(x:L,y:R1y)], ph)
        particles(c, [CGPoint(x:L,y:R2y), CGPoint(x:Rv,y:R2y),
                      CGPoint(x:Rv,y:B),  CGPoint(x:L,y:B),
                      CGPoint(x:L,y:R2y)], ph+0.5, .orange)
    }

    // 4. 直列3抵抗（等電位4段階）
    static func drawSeriesThree(_ c: GraphicsContext, _ ph: Double, _ eq: Bool) {
        let T: CGFloat=55, B: CGFloat=175, L: CGFloat=18, R: CGFloat=282
        let bL: CGFloat=95, bR: CGFloat=205
        let j1: CGFloat=124, j2: CGFloat=176  // 接続点
        let h0 = eq ? eqColor(0) : Color.primary
        let h1 = eq ? eqColor(1) : Color.primary
        let h2 = eq ? eqColor(2) : Color.primary
        let h3 = eq ? eqColor(3) : Color.primary

        wire(c, CGPoint(x:bL,y:B), CGPoint(x:L,y:B),  h0)
        wire(c, CGPoint(x:L,y:B),  CGPoint(x:L,y:T),  h0)
        wire(c, CGPoint(x:L,y:T),  CGPoint(x:70,y:T), h0)

        wire(c, CGPoint(x:230,y:T), CGPoint(x:R,y:T), h3)
        wire(c, CGPoint(x:R,y:T),   CGPoint(x:R,y:B), h3)
        wire(c, CGPoint(x:R,y:B),   CGPoint(x:bR,y:B),h3)

        resistor(c, CGPoint(x:70, y:T), CGPoint(x:j1, y:T), "R₁", h0, h1)
        resistor(c, CGPoint(x:j1, y:T), CGPoint(x:j2, y:T), "R₂", h1, h2)
        resistor(c, CGPoint(x:j2, y:T), CGPoint(x:230,y:T), "R₃", h2, h3)
        battery(c,  CGPoint(x:bR,y:B), CGPoint(x:bL,y:B), "E", h3, h0)

        if eq {
            dot(c, CGPoint(x:j1,y:T), h1)
            dot(c, CGPoint(x:j2,y:T), h2)
        }
        particles(c, [CGPoint(x:L,y:T), CGPoint(x:R,y:T), CGPoint(x:R,y:B),
                      CGPoint(x:L,y:B), CGPoint(x:L,y:T)], ph)
    }

    // 5. 直並列混合（R1直列 + R2||R3並列）
    static func drawMixed(_ c: GraphicsContext, _ ph: Double, _ eq: Bool) {
        let T: CGFloat=55, B: CGFloat=175, L: CGFloat=28, R: CGFloat=272
        let bL: CGFloat=95, bR: CGFloat=205
        let mx: CGFloat=148  // 並列部分の左端
        let R2y: CGFloat=85, R3y: CGFloat=145
        let hi  = eq ? eqColor(0) : Color.primary
        let mid = eq ? eqColor(2) : Color.primary
        let lo  = eq ? eqColor(3) : Color.primary

        // HIGH: 電池+ → 左辺 → 上辺左 → R1左
        wire(c, CGPoint(x:bL,y:B), CGPoint(x:L,y:B),  hi)
        wire(c, CGPoint(x:L,y:B),  CGPoint(x:L,y:T),  hi)
        wire(c, CGPoint(x:L,y:T),  CGPoint(x:65,y:T), hi)

        // R1（直列）上辺
        resistor(c, CGPoint(x:65,y:T), CGPoint(x:mx,y:T), "R₁", hi, mid)

        // 接続点から並列部分へ縦に分岐
        wire(c, CGPoint(x:mx,y:T),   CGPoint(x:mx,y:R2y), mid)
        wire(c, CGPoint(x:mx,y:R2y), CGPoint(x:mx,y:R3y), mid)
        wire(c, CGPoint(x:mx,y:R3y), CGPoint(x:mx,y:B),   lo)  // ← ここは並列出口側

        // R2（上の並列枝）
        resistor(c, CGPoint(x:mx,y:R2y), CGPoint(x:R,y:R2y), "R₂", mid, lo)
        // R3（下の並列枝）
        resistor(c, CGPoint(x:mx,y:R3y), CGPoint(x:R,y:R3y), "R₃", mid, lo)

        // RIGHT BUS（LOW）
        wire(c, CGPoint(x:R,y:R2y), CGPoint(x:R,y:R3y), lo)
        wire(c, CGPoint(x:R,y:R3y), CGPoint(x:R,y:B),   lo)
        wire(c, CGPoint(x:R,y:B),   CGPoint(x:bR,y:B),  lo)

        // 下辺左
        wire(c, CGPoint(x:mx,y:B),  CGPoint(x:L,y:B), hi)  // 実際は電池+ 側→ここHIGH

        battery(c, CGPoint(x:bR,y:B), CGPoint(x:bL,y:B), "E", lo, hi)

        if eq {
            dot(c, CGPoint(x:mx,y:R2y), mid)
            dot(c, CGPoint(x:mx,y:R3y), mid)
        }
    }

    // 6. 内部抵抗付き電池
    static func drawInternal(_ c: GraphicsContext, _ ph: Double, _ eq: Bool) {
        let T: CGFloat=55, B: CGFloat=175, L: CGFloat=30, R: CGFloat=270
        let hi = eq ? eqColor(0) : Color.primary
        let lo = eq ? eqColor(3) : Color.primary

        // 上辺：外部抵抗R
        wire(c,  CGPoint(x:L,y:T),   CGPoint(x:75,y:T),  hi)
        resistor(c, CGPoint(x:75,y:T), CGPoint(x:225,y:T), "R（外部）", hi, lo)
        wire(c,  CGPoint(x:225,y:T), CGPoint(x:R,y:T),   lo)

        // 右辺・左辺
        wire(c, CGPoint(x:R,y:T), CGPoint(x:R,y:B), lo)
        wire(c, CGPoint(x:L,y:T), CGPoint(x:L,y:B), hi)

        // 下辺：電池E＋内部抵抗r（内部抵抗は電池の内部として右側に描く）
        // 配置: L → [+E-] → 中央 → [r] → R
        // 電池: from=中央(neg), to=L寄り(pos)
        battery(c,  CGPoint(x:160,y:B), CGPoint(x:90,y:B),  "E",  lo, hi)
        // 内部抵抗r: 右側
        wire(c,  CGPoint(x:R,y:B),    CGPoint(x:240,y:B), lo)
        resistor(c, CGPoint(x:240,y:B), CGPoint(x:160,y:B), "r（内部）", lo, lo)

        // 電池+端子 → L
        wire(c, CGPoint(x:90,y:B), CGPoint(x:L,y:B), hi)

        // 端子電圧の補足ラベル
        c.draw(Text("V = E − rI").font(.system(size: 10)).foregroundColor(.secondary),
               at: CGPoint(x: 150, y: 210))

        particles(c, [CGPoint(x:L,y:T), CGPoint(x:R,y:T), CGPoint(x:R,y:B),
                      CGPoint(x:L,y:B), CGPoint(x:L,y:T)], ph)
    }

    // 7. キルヒホッフ（2ループ）
    static func drawKirchhoff(_ c: GraphicsContext, _ ph: Double, _ eq: Bool) {
        let T: CGFloat=40, B: CGFloat=190, x0: CGFloat=20, x1: CGFloat=148, x2: CGFloat=280
        let p = Color.primary

        wire(c, CGPoint(x:x0,y:T), CGPoint(x:x2,y:T), p)
        wire(c, CGPoint(x:x0,y:B), CGPoint(x:x2,y:B), p)
        wire(c, CGPoint(x:x0,y:T), CGPoint(x:x0,y:B), p)
        wire(c, CGPoint(x:x2,y:T), CGPoint(x:x2,y:B), p)
        wire(c, CGPoint(x:x1,y:T), CGPoint(x:x1,y:B), p)

        resistor(c, CGPoint(x:x0,y:T), CGPoint(x:x1,y:T), "R₁", p, p)
        resistor(c, CGPoint(x:x1,y:T), CGPoint(x:x2,y:T), "R₃", p, p)

        // 中央縦の抵抗
        resistor(c, CGPoint(x:x1,y:T+40), CGPoint(x:x1,y:B-40), "R₂", p, p)

        battery(c, CGPoint(x:x0,y:B-10), CGPoint(x:x0,y:B+10), "E₁", p, p)
        battery(c, CGPoint(x:x2,y:B-10), CGPoint(x:x2,y:B+10), "E₂", p, p)

        lbl(c, CGPoint(x:80,y:120),  "I₁", 12)
        lbl(c, CGPoint(x:152,y:130), "I₂", 12)
        lbl(c, CGPoint(x:215,y:120), "I₃", 12)
    }

    // 8. ブリッジ回路（ホイートストン）
    static func drawBridge(_ c: GraphicsContext, _ ph: Double, _ eq: Bool) {
        let cx: CGFloat=150, cy: CGFloat=115
        let top    = CGPoint(x:cx,  y:30)
        let left   = CGPoint(x:55,  y:cy)
        let right  = CGPoint(x:245, y:cy)
        let bottom = CGPoint(x:cx,  y:200)
        let p = Color.primary

        resistor(c, top,    left,   "R₁", p, p)
        resistor(c, top,    right,  "R₂", p, p)
        resistor(c, left,   bottom, "R₃", p, p)
        resistor(c, right,  bottom, "R₄", p, p)

        // 検流計（破線）
        var g = Path(); g.move(to: left); g.addLine(to: right)
        c.stroke(g, with: .color(eq ? Color.green : p),
                 style: StrokeStyle(lineWidth: 2, dash: [6,4]))
        lbl(c, CGPoint(x:cx,y:cy-14), "G", 12)

        battery(c, CGPoint(x:bottom.x+25,y:bottom.y),
                   CGPoint(x:bottom.x-25,y:bottom.y), "E", p, p)

        if eq {
            c.draw(Text("平衡: R₁/R₂ = R₃/R₄").font(.system(size:10)).foregroundColor(.green),
                   at: CGPoint(x:150, y:220))
        }
    }

    // 9. 2電池直列（内部抵抗あり）
    static func drawTwoBatteries(_ c: GraphicsContext, _ ph: Double, _ eq: Bool) {
        let T: CGFloat=55, B: CGFloat=175, L: CGFloat=30, R: CGFloat=270
        let p = Color.primary

        wire(c, CGPoint(x:L,y:T),   CGPoint(x:80,y:T),  p)
        resistor(c, CGPoint(x:80,y:T), CGPoint(x:220,y:T), "R", p, p)
        wire(c, CGPoint(x:220,y:T), CGPoint(x:R,y:T),   p)
        wire(c, CGPoint(x:R,y:T),   CGPoint(x:R,y:B),   p)
        wire(c, CGPoint(x:R,y:B),   CGPoint(x:230,y:B), p)
        battery(c, CGPoint(x:230,y:B), CGPoint(x:165,y:B), "E₁", p, p)
        battery(c, CGPoint(x:165,y:B), CGPoint(x:100,y:B), "E₂", p, p)
        wire(c, CGPoint(x:100,y:B), CGPoint(x:L,y:B), p)
        wire(c, CGPoint(x:L,y:B),   CGPoint(x:L,y:T), p)

        particles(c, [CGPoint(x:L,y:T), CGPoint(x:R,y:T), CGPoint(x:R,y:B),
                      CGPoint(x:L,y:B), CGPoint(x:L,y:T)], ph)
    }
}
