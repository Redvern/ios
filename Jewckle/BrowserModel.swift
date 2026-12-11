import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers
import WebKit

final class BrowserModel: NSObject, ObservableObject {
    static let homeURL = URL(string: "https://flackle.com/app")!

    private var documentPicker: UIDocumentPickerViewController?
    private var openPanelCompletion: (([URL]?) -> Void)?

    @Published var isLoading = true
    @Published var progress: Double = 0
    @Published var errorMessage: String?
    @Published var hasLoadedOnce = false
    @Published var currentURL: URL?
    @Published var canGoBack = false
    @Published var canGoForward = false

    private weak var webView: WKWebView?
    private var observations: [NSKeyValueObservation] = []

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

    func goForward() {
        webView?.goForward()
    }

    func openInSafari() {
        UIApplication.shared.open(currentURL ?? Self.homeURL)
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
        let code = (error as NSError).code
        if code == NSURLErrorCancelled { return }
        isLoading = false
        errorMessage = message(for: error)
        endRefresh()
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        let code = (error as NSError).code
        if code == NSURLErrorCancelled { return }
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

extension BrowserModel: UIDocumentPickerDelegate {
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        openPanelCompletion?(urls)
        openPanelCompletion = nil
        documentPicker = nil
    }

    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        openPanelCompletion?(nil)
        openPanelCompletion = nil
        documentPicker = nil
    }
}

extension BrowserModel: WKUIDelegate {
    func webView(_ webView: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping ([URL]?) -> Void) {
        guard openPanelCompletion == nil, let host = webView.window?.rootViewController else {
            completionHandler(nil)
            return
        }
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.image, .movie, .audio, .data], asCopy: true)
        picker.allowsMultipleSelection = parameters.allowsMultipleSelection
        picker.delegate = self
        openPanelCompletion = completionHandler
        documentPicker = picker
        host.present(picker, animated: true)
    }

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
}
