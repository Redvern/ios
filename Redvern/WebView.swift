import SwiftUI
import UIKit
import WebKit

struct BrowserView: UIViewRepresentable {
    @ObservedObject var browser: BrowserModel

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.applicationNameForUserAgent = "Redvern-iOS/1.0"

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        webView.scrollView.keyboardDismissMode = .interactive
        webView.isOpaque = false
        webView.backgroundColor = UIColor(Theme.background)
        webView.scrollView.backgroundColor = UIColor(Theme.background)

        let refresh = UIRefreshControl()
        refresh.tintColor = UIColor(Theme.red)
        refresh.addTarget(browser, action: #selector(BrowserModel.pullToRefresh), for: .valueChanged)
        webView.scrollView.refreshControl = refresh

        browser.attach(webView)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}
}
