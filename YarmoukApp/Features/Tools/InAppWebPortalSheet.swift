import SwiftUI
import WebKit

// MARK: - In-App Official University Portal WebView (Drop/Add Registration & Assignment Upload)
// Matches the exact safeguard from the video: opens the official YU page inside the app so zero mistakes happen.

struct InAppWebPortalSheet: View {
    let destination: WebPortalDestination
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading = true

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(YUTheme.Colors.emeraldText)
                    Text(destination.urlString)
                        .font(YUTheme.Typography.micro)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                        .environment(\.layoutDirection, .leftToRight)
                        .lineLimit(1)
                    Spacer()
                    if isLoading {
                        ProgressView().scaleEffect(0.75)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(YUTheme.Colors.card)

                Divider().overlay(YUTheme.Colors.separator)

                if let url = URL(string: destination.urlString) {
                    YUWebViewRepresentable(url: url, isLoading: $isLoading)
                        .ignoresSafeArea(edges: .bottom)
                }
            }
            .navigationTitle(destination.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
    }
}

private struct YUWebViewRepresentable: UIViewRepresentable {
    let url: URL
    @Binding var isLoading: Bool

    func makeCoordinator() -> Coordinator { Coordinator(isLoading: $isLoading) }

    func makeUIView(context: Context) -> WKWebView {
        let web = WKWebView()
        web.navigationDelegate = context.coordinator
        web.load(URLRequest(url: url))
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate {
        @Binding var isLoading: Bool
        init(isLoading: Binding<Bool>) { _isLoading = isLoading }
        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) { isLoading = true }
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { isLoading = false }
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { isLoading = false }
    }
}
