import SwiftUI
import WidgetKit

struct ContentView: View {
    @State private var text = "برای دریافت متن، دکمه زیر را بزنید."
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.045, blue: 0.085).ignoresSafeArea()
            VStack(spacing: 22) {
                Image(systemName: "sparkles")
                    .font(.system(size: 38, weight: .light))
                    .foregroundStyle(Color(red: 0.75, green: 0.67, blue: 1))
                Text("STΛRLIGHTS")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .tracking(4)
                    .foregroundStyle(.white.opacity(0.65))
                Text(text)
                    .font(.system(size: 23, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .environment(\.layoutDirection, .rightToLeft)
                    .frame(maxWidth: .infinity, minHeight: 150)
                    .padding(22)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 24))
                if let errorMessage {
                    Text(errorMessage).font(.footnote).foregroundStyle(.orange)
                }
                Button {
                    Task { await refresh() }
                } label: {
                    HStack {
                        if isLoading { ProgressView().tint(.white) }
                        Text(isLoading ? "در حال دریافت..." : "دریافت متن جدید")
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color(red: 0.39, green: 0.31, blue: 0.75), in: Capsule())
                }
                .disabled(isLoading)
                Text("متن‌ها از starlights.ir دریافت می‌شوند")
                    .font(.caption).foregroundStyle(.white.opacity(0.4))
            }
            .padding(26)
        }
        .preferredColorScheme(.dark)
        .task { await refresh() }
    }

    @MainActor
    private func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            text = try await TextAPI.fetch()
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            errorMessage = "دریافت متن ناموفق بود. اتصال اینترنت را بررسی کنید."
        }
    }
}
