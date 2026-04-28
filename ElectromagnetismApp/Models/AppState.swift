import Foundation
import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var bookmarkedProblemIds: Set<String> = []
    @Published var solvedProblemIds: Set<String> = []
    @Published var isPremium: Bool = false
    @Published var problemsSinceLastAd: Int = 0

    static let shared = AppState()

    private init() {
        loadFromStorage()
    }

    func toggleBookmark(problemId: String) {
        if bookmarkedProblemIds.contains(problemId) {
            bookmarkedProblemIds.remove(problemId)
        } else {
            bookmarkedProblemIds.insert(problemId)
        }
        saveToStorage()
    }

    func markSolved(problemId: String) {
        solvedProblemIds.insert(problemId)
        problemsSinceLastAd += 1
        saveToStorage()
    }

    // 10問ごとに広告を表示するかチェック
    var shouldShowInterstitialAd: Bool {
        !isPremium && problemsSinceLastAd >= 10
    }

    func adWasShown() {
        problemsSinceLastAd = 0
    }

    private func saveToStorage() {
        UserDefaults.standard.set(Array(bookmarkedProblemIds), forKey: "bookmarks")
        UserDefaults.standard.set(Array(solvedProblemIds), forKey: "solved")
    }

    private func loadFromStorage() {
        if let b = UserDefaults.standard.array(forKey: "bookmarks") as? [String] {
            bookmarkedProblemIds = Set(b)
        }
        if let s = UserDefaults.standard.array(forKey: "solved") as? [String] {
            solvedProblemIds = Set(s)
        }
    }
}
