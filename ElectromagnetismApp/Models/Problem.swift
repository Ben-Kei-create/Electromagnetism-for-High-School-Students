import Foundation
import SwiftUI

enum Difficulty: Int, CaseIterable, Codable {
    case basic = 1
    case standard = 2
    case advanced = 3
    case university = 4

    var label: String {
        switch self {
        case .basic:      return "基礎"
        case .standard:   return "標準"
        case .advanced:   return "応用"
        case .university: return "国立大レベル"
        }
    }

    var color: Color {
        switch self {
        case .basic:      return .green
        case .standard:   return .blue
        case .advanced:   return .orange
        case .university: return .red
        }
    }

    var stars: Int { rawValue }
}

// 解説の1ステップ
struct SolutionStep: Identifiable {
    let id: String
    let stepNumber: Int
    let title: String
    let formula: String?      // 数式（テキスト形式）
    let explanation: String   // 日本語での説明
    let insight: String?      // 「なぜ？」「ここが核心」
}

// 回路図の種類（どの図を描くか決める）
enum CircuitDiagramType {
    case singleResistor
    case seriesTwoResistors
    case parallelTwoResistors
    case seriesThreeResistors
    case mixedResistors        // 直並列混合
    case withInternalResistance
    case kirchhoffTwoLoop
    case kirchhoffComplex
    case bridgeCircuit
    case twoBatteriesSeries
    case none
}

struct Problem: Identifiable {
    let id: String
    let title: String
    let question: String
    let topicId: String
    let difficulty: Difficulty
    let circuitType: CircuitDiagramType
    let solutionSteps: [SolutionStep]
    let answer: String
    let hints: [String]
    var isBookmarked: Bool = false
}
