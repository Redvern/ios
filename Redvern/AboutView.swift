import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    private var build: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    Image("BrandMark")
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 88, height: 88)
                    VStack(spacing: 4) {
                        Text("Redvern for iOS")
                            .font(.title2.bold())
                            .foregroundStyle(Theme.text)
                        Text("Version \(version) (\(build))")
                            .font(.footnote)
                            .foregroundStyle(Theme.muted)
                    }
                    Text("A small client for Flackle, with the Redvern mark.")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Theme.muted)
                        .padding(.horizontal, 30)

                    VStack(spacing: 0) {
                        LinkRow(title: "Flackle", detail: "flackle.com", url: URL(string: "https://flackle.com")!)
                        Divider().overlay(Theme.line)
                        LinkRow(title: "Flackle server", detail: "flackle.com/invite/AEEA-IEE", url: URL(string: "https://flackle.com/invite/AEEA-IEE")!)
                        Divider().overlay(Theme.line)
                        LinkRow(title: "Source", detail: "github.com/Redvern/ios", url: URL(string: "https://github.com/Redvern/ios")!)
                    }
                    .background(Theme.surface, in: RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal, 20)

                    Text("Your login stays in the WebKit storage on this device. This app does not collect anything.")
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                        .padding(.top, 4)
                }
                .padding(.vertical, 26)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Theme.red)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

private struct LinkRow: View {
    let title: String
    let detail: String
    let url: URL

    var body: some View {
        Link(destination: url) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Theme.text)
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(Theme.muted)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
    }
}
