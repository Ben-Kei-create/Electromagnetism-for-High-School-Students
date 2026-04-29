import SwiftUI

struct Stroke {
    var points: [CGPoint]
    var color: Color
    var width: CGFloat
}

struct DrawingCanvasView: View {
    @Binding var isVisible: Bool
    @State private var strokes: [Stroke] = []
    @State private var current: Stroke = Stroke(points: [], color: .blue, width: 2)
    @State private var selectedColor: Color = .blue
    @State private var selectedWidth: CGFloat = 2

    private let penColors: [(Color, String)] = [
        (.blue,   "blue"),
        (.red,    "red"),
        (.orange, "orange"),
        (.black,  "black"),
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            // 透明な描画レイヤー
            Canvas { ctx, size in
                for s in strokes { drawStroke(ctx, s) }
                drawStroke(ctx, current)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .local)
                    .onChanged { v in
                        current.points.append(v.location)
                        current.color = selectedColor
                        current.width = selectedWidth
                    }
                    .onEnded { _ in
                        if current.points.count > 1 { strokes.append(current) }
                        current = Stroke(points: [], color: selectedColor, width: selectedWidth)
                    }
            )

            // ツールバー
            HStack(spacing: 16) {
                // ペン色
                ForEach(penColors, id: \.1) { (col, _) in
                    Circle()
                        .fill(col)
                        .frame(width: 26, height: 26)
                        .overlay(
                            Circle().stroke(Color.white, lineWidth: selectedColor == col ? 3 : 0)
                        )
                        .shadow(color: .black.opacity(0.3), radius: 2)
                        .onTapGesture { selectedColor = col }
                }

                Divider().frame(height: 24)

                // 太さ
                Button { selectedWidth = 2 } label: {
                    RoundedRectangle(cornerRadius: 1)
                        .frame(width: 20, height: 2)
                        .foregroundStyle(selectedWidth == 2 ? Color.primary : .secondary)
                }
                Button { selectedWidth = 4 } label: {
                    RoundedRectangle(cornerRadius: 2)
                        .frame(width: 20, height: 4)
                        .foregroundStyle(selectedWidth == 4 ? Color.primary : .secondary)
                }

                Divider().frame(height: 24)

                Button {
                    guard !strokes.isEmpty else { return }
                    strokes.removeLast()
                } label: {
                    Label("元に戻す", systemImage: "arrow.uturn.backward")
                        .font(.caption)
                }
                .disabled(strokes.isEmpty)

                Button {
                    strokes = []
                    current = Stroke(points: [], color: selectedColor, width: selectedWidth)
                } label: {
                    Label("全消去", systemImage: "trash")
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                Spacer()

                Button {
                    isVisible = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
        }
    }

    private func drawStroke(_ ctx: GraphicsContext, _ stroke: Stroke) {
        guard stroke.points.count > 1 else { return }
        var path = Path()
        path.move(to: stroke.points[0])
        for i in 1..<stroke.points.count - 1 {
            let mid = CGPoint(
                x: (stroke.points[i].x + stroke.points[i+1].x) / 2,
                y: (stroke.points[i].y + stroke.points[i+1].y) / 2
            )
            path.addQuadCurve(to: mid, control: stroke.points[i])
        }
        path.addLine(to: stroke.points[stroke.points.count - 1])
        ctx.stroke(path, with: .color(stroke.color),
                   style: StrokeStyle(lineWidth: stroke.width, lineCap: .round, lineJoin: .round))
    }
}
