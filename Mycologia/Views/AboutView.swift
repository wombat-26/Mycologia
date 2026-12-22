import SwiftUI

struct AboutView: View {
    private static let authorURL = URL(string: "https://quelltext-klartext.de/projects/#mycologia")!

    /// "1.0.1 (20.3)": the version, with the build number for bug reports.
    private static var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "–"
        let build = info?["CFBundleVersion"] as? String ?? "–"
        return "\(short) (\(build))"
    }

    /// Who made the app, and which version this is.
    private var imprint: some View {
        VStack(alignment: .leading, spacing: 4) {
            Divider()
            Link(destination: Self.authorURL) {
                HStack(spacing: 6) {
                    Text("App by Matthias Eckardt")
                    Image(systemName: "arrow.up.right.square").font(.system(size: 13))
                }
                .font(Theme.display(15))
                .foregroundStyle(Theme.carmine)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityHint(Text("Opens the author's website in the browser"))
            Text("Version \(Self.version)")
                .font(Theme.display(13))
                .foregroundStyle(Theme.inkSoft)
                .textSelection(.enabled)
                .accessibilityIdentifier("appVersion")
        }
    }

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Mycologia presents the ninety hand-coloured plates of the first series of Illustrations of British Mycology (1847) by Anna Maria Hussey and her sister Frances Reed, and, as a separate volume, the fifty plates of the second series, published in 1855 after her death.")
                        .font(Theme.display(17))
                    Label {
                        Text("Not a field guide. Never eat a wild mushroom on the strength of a picture or of this app. Nineteenth-century advice on edibility is often wrong.")
                            .font(Theme.display(15))
                    } icon: {
                        Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Theme.carmine)
                    }
                    Text("Every enlarged sheet shows the name lettered on the plate, the Latin name used today, and the English and German common names. An asterisk marks names rendered from Hussey's where no established common name exists.")
                        .font(Theme.display(15))
                    Text("The plates are in the public domain. The scans of the first series come from Artvee; where the lettering at the foot of a plate is cut off, the name is taken from Hussey's own text. The second series comes from the Biodiversity Heritage Library; every plate links to its page there.")
                        .font(Theme.display(15))
                    Link(destination: ReviewReminder.writeReviewURL) {
                        Label("Rate Mycologia in the App Store", systemImage: "star")
                            .font(Theme.display(15))
                            .foregroundStyle(Theme.carmine)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    SectionTitle(title: String(localized: "Sources"))
                    ForEach(Sources.all, id: \.self) { line in
                        Text(line).font(Theme.display(13)).foregroundStyle(Theme.inkSoft)
                    }
                    imprint
                }
                .foregroundStyle(Theme.ink)
                .padding(20)
            }
            .background(PaperBackground())
            .navigationTitle(Text("About"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                        .accessibilityLabel(Text("Close"))
                }
            }
        }
    }
}
