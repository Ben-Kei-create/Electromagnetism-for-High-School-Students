import SwiftUI

struct CalculatorView: View {
    @Binding var isPresented: Bool
    @State private var display = "0"
    @State private var first: Double = 0
    @State private var op: String = ""
    @State private var justEvaluated = false

    private let rows: [[String]] = [
        ["C", "±", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "−"],
        ["1", "2", "3", "+"],
        ["0",       ".", "="],
    ]

    var body: some View {
        VStack(spacing: 0) {
            // ヘッダー
            HStack {
                Text("電卓")
                    .font(.headline)
                Spacer()
                Button { isPresented = false } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            // ディスプレイ
            HStack {
                Spacer()
                Text(display)
                    .font(.system(size: 36, weight: .light, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
            }
            .frame(maxWidth: .infinity)
            .background(Color(.tertiarySystemBackground))

            Divider()

            // ボタングリッド
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 1) {
                    ForEach(row, id: \.self) { label in
                        CalcButton(label: label, isOp: isOperator(label), isZero: label == "0") {
                            handleTap(label)
                        }
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .frame(width: 280)
    }

    private func isOperator(_ s: String) -> Bool {
        ["÷", "×", "−", "+", "="].contains(s)
    }

    private func handleTap(_ label: String) {
        switch label {
        case "C":
            display = "0"; first = 0; op = ""; justEvaluated = false
        case "±":
            if let v = Double(display) { display = format(-v) }
        case "%":
            if let v = Double(display) { display = format(v / 100) }
        case "÷", "×", "−", "+":
            first = Double(display) ?? 0
            op = label
            justEvaluated = true
        case "=":
            guard !op.isEmpty, let second = Double(display) else { return }
            let result: Double
            switch op {
            case "÷": result = second == 0 ? 0 : first / second
            case "×": result = first * second
            case "−": result = first - second
            case "+": result = first + second
            default:  result = second
            }
            display = format(result)
            op = ""
            justEvaluated = true
        case ".":
            if justEvaluated { display = "0"; justEvaluated = false }
            if !display.contains(".") { display += "." }
        default: // digit
            if justEvaluated || display == "0" {
                display = label; justEvaluated = false
            } else {
                if display.count < 10 { display += label }
            }
        }
    }

    private func format(_ v: Double) -> String {
        if v == v.rounded() && abs(v) < 1e9 {
            return String(Int(v))
        }
        let s = String(format: "%.6g", v)
        return s
    }
}

private struct CalcButton: View {
    let label: String
    let isOp: Bool
    let isZero: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 20, weight: .medium, design: .rounded))
                .foregroundStyle(isOp ? .white : .primary)
                .frame(maxWidth: isZero ? .infinity : nil)
                .frame(width: isZero ? nil : 68, height: 56)
                .background(buttonColor, in: Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var buttonColor: Color {
        switch label {
        case "=":           return .orange
        case "÷","×","−","+": return .blue
        case "C","±","%":   return Color(.systemGray4)
        default:            return Color(.systemGray5)
        }
    }
}
