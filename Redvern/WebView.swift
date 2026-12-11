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

        func inject(_ name: String, at time: WKUserScriptInjectionTime) -> Bool {
            guard let url = Bundle.main.url(forResource: name, withExtension: "js"),
                  let script = try? String(contentsOf: url, encoding: .utf8) else {
                return false
            }
            configuration.userContentController.addUserScript(
                WKUserScript(source: script, injectionTime: time, forMainFrameOnly: true)
            )
            return true
        }

        // Flackle shows a mobile "coming soon" page to the iPhone user agent.
        // Present as desktop Safari so the real web client loads. The mods run
        // before the page so settings and plugins are ready on first render,
        // and the phone layout runs after the DOM exists.
        if !inject("RedvernMods", at: .atDocumentStart) {
            assertionFailure("RedvernMods.js is missing from the app bundle.")
        }
        if !inject("MobileMode", at: .atDocumentEnd) {
            assertionFailure("MobileMode.js is missing from the app bundle.")
        }

        let webView = WKWebView(frame: .zero, configuration: configuration)
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        webView.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Safari/605.1.15 Redvern-iOS/\(version)"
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
