import Foundation
import SwiftUI

struct Subtopic: Identifiable {
    let id: String
    let title: String
    let description: String
}

struct Topic: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let iconName: String     // SF Symbols
    let color: Color
    let subtopics: [Subtopic]
    var problemCount: Int = 0
}
