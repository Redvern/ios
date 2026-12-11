import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers
import WebKit

final class BrowserModel: NSObject, ObservableObject {
    static let homeURL = URL(string: "https://flackle.com/app")!

    @Published var isLoading = true
    @Published var progress: Double = 0
    @Published var errorMessage: String?
    @Published var hasLoadedOnce = false
    @Published var currentURL: URL?
    @Published var canGoBack = false
    @Published var canGoForward = false

    private weak var webView: WKWebView?
    private var observations: [NSKeyValueObservation] = []
    private var uploadHandler: (([URL]?) -> Void)?

    func attach(_ webView: WKWebView) {
        if self.webView === webView { return }
        self.webView = webView
        webView.navigationDelegate = self
        webView.uiDelegate = self
        currentURL = webView.url
        observations = [
            webView.observe(\.estimatedProgress, options: [.new]) { [weak self] view, _ in
                let value = view.estimatedProgress
                DispatchQueue.main.async { self?.progress = value }
            },
            webView.observe(\.isLoading, options: [.new]) { [weak self] view, _ in
                let value = view.isLoading
                DispatchQueue.main.async { self?.isLoading = value }
            },
            webView.observe(\.url, options: [.new]) { [weak self] view, _ in
                let value = view.url
                DispatchQueue.main.async { self?.currentURL = value }
            },
            webView.observe(\.canGoBack, options: [.new]) { [weak self] view, _ in
                let value = view.canGoBack
                DispatchQueue.main.async { self?.canGoBack = value }
            },
            webView.observe(\.canGoForward, options: [.new]) { [weak self] view, _ in
                let value = view.canGoForward
                DispatchQueue.main.async { self?.canGoForward = value }
            }
        ]
        loadHome()
    }

    func loadHome() {
        load(Self.homeURL)
    }

    func load(_ url: URL) {
        errorMessage = nil
        isLoading = true
        webView?.load(URLRequest(url: url, cachePolicy: .reloadRevalidatingCacheData, timeoutInterval: 30))
    }

    func reload() {
        errorMessage = nil
        if let webView, webView.url != nil {
            webView.reload()
        } else {
            loadHome()
        }
    }

    func retry() {
        if let webView, let url = webView.url, url.absoluteString != "about:blank" {
            webView.reload()
        } else {
            loadHome()
        }
    }

    func goBack() {
        webView?.goBack()
    }

    func goBackSmart() {
        guard let webView else { return }
        webView.evaluateJavaScript("(function(){return !!(window.__redvernBack && window.__redvernBack());})()") { [weak self] result, _ in
            if let number = result as? NSNumber, number.boolValue { return }
            if let handled = result as? Bool, handled { return }
            self?.goBack()
        }
    }

    func goForward() {
        webView?.goForward()
    }

    func openInSafari() {
        UIApplication.shared.open(currentURL ?? Self.homeURL)
    }

    // The mods load before Flackle, but the Redvern settings tab appears only
    // after the Flackle settings button exists. Retry for a few seconds so the
    // menu item works on a cold start and right after login.
    func openModSettings() {
        attemptModSettings(tries: 6)
    }

    private func attemptModSettings(tries: Int) {
        guard let webView, tries > 0 else { return }
        let script = "(function(){var r=window.__REDVERN__;if(r&&typeof r.openSettings==='function'){r.openSettings();return true;}return false;})()"
        webView.evaluateJavaScript(script) { [weak self] result, _ in
            if let number = result as? NSNumber, number.boolValue { return }
            if let opened = result as? Bool, opened { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self?.attemptModSettings(tries: tries - 1)
            }
        }
    }

    func copyLink() {
        UIPasteboard.general.url = currentURL ?? Self.homeURL
    }

    @objc func pullToRefresh() {
        reload()
        if errorMessage != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
                self?.webView?.scrollView.refreshControl?.endRefreshing()
            }
        }
    }

    private func endRefresh() {
        webView?.scrollView.refreshControl?.endRefreshing()
    }

    private func message(for error: Error) -> String {
        let code = (error as NSError).code
        if code == NSURLErrorNotConnectedToInternet {
            return "There is no internet connection. Check the connection and try again."
        }
        if code == NSURLErrorTimedOut {
            return "Flackle took too long to answer. Try again in a moment."
        }
        return error.localizedDescription
    }
}

extension BrowserModel: WKNavigationDelegate {
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url, let scheme = url.scheme?.lowercased() else {
            decisionHandler(.allow)
            return
        }
        if ["http", "https", "about", "data", "blob"].contains(scheme) {
            decisionHandler(.allow)
            return
        }
        UIApplication.shared.open(url)
        decisionHandler(.cancel)
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        errorMessage = nil
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        isLoading = false
        hasLoadedOnce = true
        errorMessage = nil
        currentURL = webView.url
        endRefresh()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        fail(error, in: webView)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        fail(error, in: webView)
    }

    // reload() during a pull cancels the old load. Keep the spinner until the
    // replacement load finishes, and only stop it when nothing is loading.
    private func fail(_ error: Error, in webView: WKWebView) {
        if (error as NSError).code == NSURLErrorCancelled {
            if !webView.isLoading { endRefresh() }
            return
        }
        isLoading = false
        errorMessage = message(for: error)
        endRefresh()
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        isLoading = false
        errorMessage = "The page stopped. Reload it to continue."
        endRefresh()
    }
}

extension BrowserModel: WKUIDelegate {
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        guard let url = navigationAction.request.url else { return nil }
        let scheme = url.scheme?.lowercased() ?? ""
        if ["http", "https"].contains(scheme) {
            webView.load(navigationAction.request)
        } else {
            UIApplication.shared.open(url)
        }
        return nil
    }

    // WebKit has its own picker on older iOS. This delegate adds multi-select
    // and a full file browser on iOS 18.4 and newer.
    @available(iOS 18.4, *)
    func webView(_ webView: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping ([URL]?) -> Void) {
        uploadHandler?(nil)
        uploadHandler = nil
        guard let host = Self.topViewController() else {
            completionHandler(nil)
            return
        }
        uploadHandler = completionHandler
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true)
        picker.allowsMultipleSelection = parameters.allowsMultipleSelection
        picker.delegate = self
        host.present(picker, animated: true)
    }

    private static func topViewController() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        var controller = scene?.windows.first(where: { $0.isKeyWindow })?.rootViewController
        while let presented = controller?.presentedViewController {
            controller = presented
        }
        return controller
    }
}

extension BrowserModel: UIDocumentPickerDelegate {
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        uploadHandler?(nil)
        uploadHandler = nil
    }

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        uploadHandler?(urls)
        uploadHandler = nil
    }
}
