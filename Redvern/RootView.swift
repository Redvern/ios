import SwiftUI

struct RootView: View {
    @StateObject private var browser = BrowserModel()
    @State private var showAbout = false

    var body: some View {
        VStack(spacing: 0) {
            ChromeBar(browser: browser, showAbout: $showAbout)
            ZStack(alignment: .top) {
                BrowserView(browser: browser)
                if browser.isLoading {
                    ProgressView(value: max(0.03, browser.progress))
                        .progressViewStyle(.linear)
                        .tint(Theme.red)
                        .frame(height: 2)
                }
                if let message = browser.errorMessage, !browser.hasLoadedOnce {
                    ErrorView(message: message) { browser.retry() }
                        .transition(.opacity)
                }
            }
            .overlay(alignment: .bottom) {
                if let message = browser.errorMessage, browser.hasLoadedOnce {
                    OfflineBanner(message: message) { browser.retry() }
                        .padding(12)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .background(Theme.background)
        .sheet(isPresented: $showAbout) { AboutView() }
        .animation(.easeInOut(duration: 0.2), value: browser.isLoading)
        .animation(.easeInOut(duration: 0.2), value: browser.errorMessage)
    }
}

private struct ChromeBar: View {
    @ObservedObject var browser: BrowserModel
    @Binding var showAbout: Bool

    var body: some View {
        HStack(spacing: 6) {
            if browser.canGoBack {
                Button(action: browser.goBackSmart) {
                    Image(systemName: "chevron.left")
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Back")
            }
            Image("BrandMark")
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: 26, height: 26)
                .accessibilityHidden(true)
            Text("Redvern")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Theme.text)
            Spacer(minLength: 8)
            Button(action: browser.reload) {
                Image(systemName: "arrow.clockwise")
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Reload")
            Menu {
                Button(action: browser.loadHome) {
                    Label("Home", systemImage: "house")
                }
                Button(action: browser.goForward) {
                    Label("Forward", systemImage: "chevron.forward")
                }
                .disabled(!browser.canGoForward)
                Divider()
                Button(action: browser.openModSettings) {
                    Label("Redvern settings", systemImage: "slider.horizontal.3")
                }
                Divider()
                ShareLink(item: browser.currentURL ?? BrowserModel.homeURL) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
                Button(action: browser.openInSafari) {
                    Label("Open in Safari", systemImage: "safari")
                }
                Button(action: browser.copyLink) {
                    Label("Copy link", systemImage: "doc.on.doc")
                }
                Divider()
                Button { showAbout = true } label: {
                    Label("About Redvern", systemImage: "info.circle")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("More")
        }
        .font(.system(size: 17, weight: .medium))
        .foregroundStyle(Theme.muted)
        .padding(.horizontal, 12)
        .frame(height: 48)
        .background(Theme.background)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Theme.line).frame(height: 1)
        }
    }
}

private struct ErrorView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image("BrandMark")
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: 68, height: 68)
            Text("Can't reach Flackle")
                .font(.headline)
                .foregroundStyle(Theme.text)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            Button(action: retry) {
                Text("Try again")
                    .font(.system(size: 16, weight: .semibold))
                    .padding(.horizontal, 24)
                    .padding(.vertical, 11)
                    .background(Theme.red, in: Capsule())
                    .foregroundStyle(.white)
            }
        }
        .padding(30)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }
}

private struct OfflineBanner: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .foregroundStyle(Theme.red)
            Text(message)
                .font(.footnote)
                .foregroundStyle(Theme.text)
                .lineLimit(2)
            Spacer(minLength: 4)
            Button("Retry", action: retry)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.red)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.line, lineWidth: 1))
    }
}
