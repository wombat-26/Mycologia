import SwiftUI

/// The title page. The cover swings open like the board of the 1847 folio.
/// The lettering and the button live inside the safe area and shrink to fit,
/// so the button is fully visible on every screen size and text size.
struct CoverView: View {
    let onOpen: () -> Void

    @Environment(PlateStore.self) private var store
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast
    @State private var drift = false
    @State private var opening = false
    @State private var appeared = false
    /// Where the lettering begins, as a share of the page height; the picture is dark from there on.
    @State private var letteringTop: CGFloat = 0.62

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 24)

            ViewThatFits(in: .vertical) {
                lettering(titleSize: 44, subtitle: true)
                lettering(titleSize: 36, subtitle: true)
                lettering(titleSize: 32, subtitle: false)
            }
            .padding(.horizontal, 28)
            .onGeometryChange(for: CGFloat.self) { proxy in
                let page = proxy.bounds(of: .named("cover"))?.height ?? 0
                return page > 0 ? proxy.frame(in: .named("cover")).minY / page : 0.62
            } action: { letteringTop = min(max($0, 0.25), 0.7) }

            openButton
                .padding(.top, 28)
                .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .coordinateSpace(.named("cover"))
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 24)
        .background { backdrop }
        .rotation3DEffect(.degrees(opening ? -95 : 0), axis: (x: 0, y: 1, z: 0),
                          anchor: .leading, perspective: 0.45)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .onAppear {
            drift = true
            withAnimation(.easeOut(duration: 1.2).delay(0.2)) { appeared = true }
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: opening)
        .accessibilityAddTraits(.isModal)
    }

    // MARK: Parts

    private func lettering(titleSize: CGFloat, subtitle: Bool) -> some View {
        VStack(spacing: 16) {
            Lettering(text: String(localized: "Illustrations of"), size: 13, color: Theme.gilt)
            Text("British Mycology")
                .font(Theme.display(titleSize, weight: .light))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.5), radius: 8, y: 2)
            Rectangle().fill(Theme.gilt).frame(width: 64, height: 1)
            if subtitle {
                Text("Containing figures and descriptions of the funguses of interest and novelty indigenous to Britain")
                    .font(Theme.display(15).italic())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 12)
            }
            Text(verbatim: "Mrs. T. J. Hussey · 1847")
                .font(Theme.display(16))
                .foregroundStyle(Theme.gilt)
        }
    }

    private var openButton: some View {
        Button {
            open()
        } label: {
            Label("Open the folio", systemImage: "book.pages")
                .font(Theme.display(18))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 22)
                .padding(.vertical, 12)
        }
        .buttonStyle(.glass)
        .tint(.white)
        // The app is always light, but the title page is dark. Without dark glass here, "Reduce
        // Transparency" turns the button solid white, and its white lettering disappears.
        .environment(\.colorScheme, .dark)
        .overlay {
            // Solid dark glass hardly stands out from the dark page, so it gets an outline.
            if reduceTransparency || contrast == .increased {
                Capsule().strokeBorder(.white.opacity(0.6), lineWidth: 1).allowsHitTesting(false)
            }
        }
    }

    private var backdrop: some View {
        ZStack {
            Theme.walnut
            // A slowly drifting plate behind the lettering (Ken Burns).
            if let plate = store.plate(1) {
                Color.clear
                    .overlay {
                        PlateImageView(plate: plate, variant: .full, maxPixel: 1800, contentMode: .fill)
                            .scaleEffect(drift ? 1.18 : 1.04, anchor: drift ? .topLeading : .center)
                            .offset(x: drift ? -18 : 12, y: drift ? -10 : 8)
                            .animation(.easeInOut(duration: 28).repeatForever(autoreverses: true), value: drift)
                    }
                    .clipped()
                    .opacity(0.9)
            }
            LinearGradient(stops: [.init(color: .black.opacity(0.05), location: 0),
                                   .init(color: .black.opacity(0.25), location: letteringTop - 0.2),
                                   .init(color: .black.opacity(0.74), location: letteringTop + 0.02),
                                   .init(color: .black.opacity(0.92), location: 1)],
                           startPoint: .top, endPoint: .bottom)
            SporeField(count: 80)
        }
        .ignoresSafeArea()
    }

    private func open() {
        withAnimation(.easeIn(duration: 0.75)) { opening = true }
        Task {
            try? await Task.sleep(for: .milliseconds(650))
            withAnimation(.easeOut(duration: 0.35)) { onOpen() }
        }
    }
}
