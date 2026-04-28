import SwiftUI

// AdMob を後から差し込むためのプレースホルダー
// 本番実装時: Google Mobile Ads SDK を追加し、
// GADBannerView を UIViewRepresentable でラップする
struct AdBannerView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        if !appState.isPremium {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.systemFill))
                    .frame(height: 50)
                Text("広告スペース（AdMob）")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
