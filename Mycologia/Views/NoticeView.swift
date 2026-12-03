import SwiftUI

/// The safety notice shown once, the first time the folio is opened.
enum SafetyNotice {
    private static let acknowledgedKey = "safetyNoticeAcknowledged"

    static var acknowledged: Bool {
        get { UserDefaults.standard.bool(forKey: acknowledgedKey) }
        set { UserDefaults.standard.set(newValue, forKey: acknowledgedKey) }
    }

    /// Whether to show the notice now. Screenshot runs skip it unless `-screenNotice YES` is set.
    static var shouldShow: Bool {
        if ScreenshotHooks.notice { return true }
        if ScreenshotHooks.skipCover { return false }
        return !acknowledged
    }
}

struct NoticeView: View {
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(Theme.carmine)
                        .accessibilityHidden(true)
                    Text("A book from 1847")
                        .font(Theme.latin(24))
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                }

                Text("The plates and texts date from 1847 to 1855. Some fungi then thought edible are now known to be poisonous, and many names have changed. This app is not a field guide: never identify or eat a mushroom on the strength of it.")
                    .font(Theme.display(16))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)

                Button(action: onDismiss) {
                    Text("Understood")
                        .font(Theme.display(17))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.glassProminent)
                .tint(Theme.carmine)
                .padding(.top, 4)
            }
            .padding(24)
            .frame(maxWidth: 440)
            .background(PaperBackground().clipShape(RoundedRectangle(cornerRadius: 24)))
            .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(Theme.inkSoft.opacity(0.2), lineWidth: 1))
            .shadow(color: .black.opacity(0.25), radius: 24, y: 10)
            .padding(.horizontal, 24)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
        }
    }
}
