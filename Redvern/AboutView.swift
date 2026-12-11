import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    private let inviteURL = URL(string: "https://flackle.com/invite/AEEA-IEE")!
    private let sourceURL = URL(string: "https://github.com/Redvern/ios")!
    private let flackleURL = URL(string: "https://flackle.com")!

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    private var build: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    hero
                    serverCard
                    linksCard
                    privacyCard
                    Text("Not an official Flackle app.")
                        .font(.caption)
                        .foregroundStyle(Theme.muted.opacity(0.8))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 18)
                .padding(.top, 6)
                .padding(.bottom, 30)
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

    private var hero: some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(LinearGradient(
                    colors: [Theme.red.opacity(0.17), Theme.surface],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
            Circle()
                .fill(Theme.red.opacity(0.17))
                .frame(width: 180, height: 180)
                .blur(radius: 55)
                .offset(x: 65, y: -70)
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 13) {
                    Image("BrandMark")
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 56, height: 56)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Redvern")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(Theme.text)
                        Text("for iOS")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Theme.red)
                    }
                }
                Text("A small client for Flackle, with the Redvern mark.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.text.opacity(0.88))
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 6) {
                    Text("Version \(version)")
                    Text("·")
                    Text("Build \(build)")
                }
                .font(.caption.weight(.medium))
                .foregroundStyle(Theme.muted)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Theme.background.opacity(0.4), in: Capsule())
                .overlay(Capsule().stroke(Theme.line, lineWidth: 1))
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Theme.red.opacity(0.22), lineWidth: 1)
        )
    }

    private var serverCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("COMMUNITY")
                        .font(.caption2.weight(.semibold))
                        .tracking(1.1)
                        .foregroundStyle(Theme.red)
                    Text("Flackle server")
                        .font(.headline)
                        .foregroundStyle(Theme.text)
                }
                Spacer()
                Image(systemName: "person.2.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.red)
            }
            Text("Say hi, share your setup and hear what is coming next for Redvern.")
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
            Link(destination: inviteURL) {
                HStack(spacing: 7) {
                    Image(systemName: "arrow.up.forward.app.fill")
                    Text("Join server")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(Theme.red, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            Text("flackle.com/invite/AEEA-IEE")
                .font(.caption2)
                .foregroundStyle(Theme.muted)
        }
        .padding(18)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Theme.red.opacity(0.25), lineWidth: 1)
        )
    }

    private var linksCard: some View {
        VStack(spacing: 0) {
            LinkRow(icon: "globe", title: "Flackle", detail: "flackle.com", url: flackleURL)
            Divider().overlay(Theme.line)
            LinkRow(icon: "chevron.left.forwardslash.chevron.right", title: "Source", detail: "github.com/Redvern/ios", url: sourceURL)
        }
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Theme.line, lineWidth: 1)
        )
    }

    private var privacyCard: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.red)
                .frame(width: 32, height: 32)
                .background(Theme.red.opacity(0.12), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text("Your login stays on this phone")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.text)
                Text("Redvern keeps the Flackle session in WebKit storage on this device. The app does not collect anything.")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Theme.line, lineWidth: 1)
        )
    }
}

private struct LinkRow: View {
    let icon: String
    let title: String
    let detail: String
    let url: URL

    var body: some View {
        Link(destination: url) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.red)
                    .frame(width: 30, height: 30)
                    .background(Theme.red.opacity(0.12), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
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
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.muted)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
    }
}
