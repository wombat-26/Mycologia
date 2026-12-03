import SwiftUI

/// The enlarged sheet: the full plate with pinch-zoom or a brass hand lens, and its herbarium label.
struct PlateSheetView: View {
    let plates: [Plate]
    @State var index: Int

    @Environment(\.dismiss) private var dismiss
    @Environment(PlateStore.self) private var store
    @State private var lensOn = ScreenshotHooks.lens
    @State private var labelExpanded = ScreenshotHooks.expandLabel
    @State private var chromeHidden = false
    @State private var sheetHeight: CGFloat = 800
    @State private var detailsHeight: CGFloat = 0
    @State private var shareButtonFrame: CGRect = .zero

    private var plate: Plate { plates[index] }

    var body: some View {
        VStack(spacing: 0) {
            // The toolbar always sits above the plate, even when it is zoomed in.
            topBar
                .opacity(chromeHidden ? 0 : 1)
                .zIndex(2)

            // The plate takes whatever space the label leaves, so an expanded label
            // pushes it up and shrinks it instead of covering it.
            ZoomableSheet(plate: plate, lensOn: lensOn, onSwipe: { step($0) }) {
                if labelExpanded {
                    collapseLabel()
                } else {
                    withAnimation(.easeInOut(duration: 0.25)) { chromeHidden.toggle() }
                }
            }
            .id(plate.key)
            .transition(.opacity)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.vertical, 8)

            // The Latin name stays on screen even when the rest of the chrome is hidden.
            label
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
                .zIndex(1)
        }
        .background {
            PaperBackground()
                .ignoresSafeArea()
                .onTapGesture { if labelExpanded { collapseLabel() } }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { sheetHeight = $0 }
        .task {
            if ScreenshotHooks.share {
                try? await Task.sleep(for: .seconds(1.5))
                print(PlateSharing.text(for: plate))
                PlateSharing.present(plate, anchor: shareButtonFrame)
            }
            guard ScreenshotHooks.autoExpand else { return }
            try? await Task.sleep(for: .seconds(1.5))
            withAnimation(.spring(duration: 0.35)) { labelExpanded = true }
        }
        .statusBarHidden(chromeHidden)
        .sensoryFeedback(.selection, trigger: index)
        .sensoryFeedback(.impact(weight: .light), trigger: lensOn)
    }

    private var topBar: some View {
        GlassEffectContainer {
            HStack(spacing: 10) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark").frame(width: 22, height: 22)
                }
                .buttonStyle(.glass)
                .accessibilityLabel(Text("Close"))

                Spacer()

                Button { step(-1) } label: {
                    Image(systemName: "chevron.left").frame(width: 22, height: 22)
                }
                .buttonStyle(.glass)
                .disabled(index == 0)
                .accessibilityLabel(Text("Previous plate"))

                Button { step(1) } label: {
                    Image(systemName: "chevron.right").frame(width: 22, height: 22)
                }
                .buttonStyle(.glass)
                .disabled(index == plates.count - 1)
                .accessibilityLabel(Text("Next plate"))

                Spacer()

                Button { lensOn.toggle() } label: {
                    Image(systemName: lensOn ? "magnifyingglass.circle.fill" : "magnifyingglass")
                        .frame(width: 22, height: 22)
                }
                .buttonStyle(.glass)
                .accessibilityLabel(Text(lensOn ? "Put the lens away" : "Hand lens"))

                Button { store.toggleFavorite(plate) } label: {
                    Image(systemName: store.isFavorite(plate) ? "bookmark.fill" : "bookmark")
                        .frame(width: 22, height: 22)
                }
                .buttonStyle(.glass)
                .accessibilityLabel(Text(store.isFavorite(plate) ? "Remove from field journal" : "Add to field journal"))

                Button { PlateSharing.present(plate, anchor: shareButtonFrame) } label: {
                    Image(systemName: "square.and.arrow.up").frame(width: 22, height: 22)
                }
                .buttonStyle(.glass)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { shareButtonFrame = $0 }
                .accessibilityLabel(Text("Share"))
            }
            .padding(.horizontal, 14)
            .padding(.top, 6)
        }
        .tint(Theme.ink)
    }

    /// Height the detail text may take before it scrolls: the card stops at about two thirds of the
    /// screen so the plate above stays visible.
    private var maxDetailsHeight: CGFloat { max(120, sheetHeight * 0.66 - 240) }
    private var detailsScroll: Bool { detailsHeight > maxDetailsHeight + 0.5 }

    private var label: some View {
        let look = AgedLook(seed: plate.key)
        return VStack(alignment: .leading, spacing: 12) {
            SpecimenLabel(plate: plate, compact: !labelExpanded)

            if labelExpanded {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(plate.note)
                            .font(Theme.display(16))
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)

                        if let quote = plate.quote {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(verbatim: "“\(quote)”")
                                    .font(Theme.display(15).italic())
                                    .foregroundStyle(Theme.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text(verbatim: "Anna Maria Hussey, \(plate.year)")
                                    .font(Theme.display(12))
                                    .foregroundStyle(Theme.inkSoft)
                                if Lang.isGerman {
                                    Text(verbatim: "Zitat im englischen Original")
                                        .font(Theme.display(11))
                                        .foregroundStyle(Theme.inkSoft.opacity(0.8))
                                }
                            }
                            .padding(12)
                            .background(Theme.paperDeep.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))
                        }

                        Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
                            if let hussey = plate.hussey {
                                fact("Hussey's name", hussey, italic: false)
                            }
                            fact("Drawn by", plate.artistKind.displayName, italic: false)
                            if plate.artistKind != .unsigned {
                                fact("Signature", plate.artistKind.signature, italic: true)
                            }
                            fact("Group", plate.groupKind.title, italic: false)
                        }

                        sourceLine

                        if let id = plate.identificationNote {
                            Label {
                                Text(id).font(Theme.display(13)).foregroundStyle(Theme.inkSoft)
                                    .fixedSize(horizontal: false, vertical: true)
                            } icon: {
                                Image(systemName: "info.circle").foregroundStyle(Theme.inkSoft)
                            }
                        }
                        if plate.enT || plate.deT {
                            Text("* No established common name; rendered from Hussey's name or the Latin.")
                                .font(Theme.display(11))
                                .foregroundStyle(Theme.inkSoft)
                        }
                    }
                    .padding(.bottom, detailsScroll ? 14 : 0)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { detailsHeight = $0 }
                }
                // As tall as the text needs; scrolls only when the text is longer than the space allows.
                .frame(height: min(max(detailsHeight, 1), maxDetailsHeight))
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(detailsScroll ? .visible : .hidden)
                .mask {
                    VStack(spacing: 0) {
                        Color.black
                        LinearGradient(colors: [.black, detailsScroll ? .clear : .black],
                                       startPoint: .top, endPoint: .bottom)
                            .frame(height: 18)
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            Button {
                withAnimation(.spring(duration: 0.35)) { labelExpanded.toggle() }
            } label: {
                HStack {
                    Spacer()
                    Label(labelExpanded ? "Less" : "About this plate",
                          systemImage: labelExpanded ? "chevron.down" : "chevron.up")
                        .font(Theme.display(13))
                        .foregroundStyle(Theme.inkSoft)
                    Spacer()
                }
            }
            .buttonStyle(.plain)
        }
        .padding(look.contentInsets())
        .background { AgedCardBackground(look: look) }
        .opacity(chromeHidden ? 0.92 : 1)
        .scaleEffect(chromeHidden ? 0.98 : 1, anchor: .bottom)
        .frame(maxWidth: 620)
    }

    /// Where the scan comes from, with a link to the page in the digitised volume.
    private var sourceLine: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Source")
                .font(.system(size: 11, weight: .medium, design: .serif))
                .textCase(.uppercase)
                .tracking(1.2)
                .foregroundStyle(Theme.inkSoft)
            Link(destination: plate.sourceURL) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(plate.volume == 2
                         ? String(localized: "Illustrations of British Mycology, Second Series (1855), plate \(plate.roman). \(plate.sourceName). Public domain.")
                         : String(localized: "Illustrations of British Mycology, First Series (1847), plate \(plate.roman). Scan: \(plate.sourceName). Public domain."))
                        .font(Theme.display(13))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Image(systemName: "arrow.up.right.square")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.carmine)
                }
            }
            .accessibilityHint(Text("Opens the source in the browser"))
        }
    }

    @ViewBuilder
    private func fact(_ title: LocalizedStringKey, _ value: String, italic: Bool) -> some View {
        GridRow {
            Text(title)
                .font(.system(size: 11, weight: .medium, design: .serif))
                .textCase(.uppercase)
                .tracking(1.2)
                .foregroundStyle(Theme.inkSoft)
            Text(value)
                .font(italic ? Theme.latin(15) : Theme.display(15))
                .foregroundStyle(Theme.ink)
        }
    }

    private func collapseLabel() {
        withAnimation(.spring(duration: 0.35)) { labelExpanded = false }
    }

    private func step(_ delta: Int) {
        let next = index + delta
        guard plates.indices.contains(next) else { return }
        withAnimation(.easeInOut(duration: 0.3)) { index = next }
    }
}

/// Pinch to zoom, drag to pan, double-tap to toggle. With the lens on, dragging moves a hand lens instead.
struct ZoomableSheet: View {
    let plate: Plate
    let lensOn: Bool
    let onSwipe: (Int) -> Void
    let onSingleTap: () -> Void

    @State private var scale: CGFloat = 1
    @State private var baseScale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var baseOffset: CGSize = .zero
    @State private var lensCenter: CGPoint = .zero
    @State private var lensPlaced = false

    private let maxScale: CGFloat = 5
    private let lensRadius: CGFloat = 92

    var body: some View {
        GeometryReader { geo in
            let fitted = fittedSize(in: geo.size)
            ZStack {
                sheetImage(fitted: fitted)
                    .scaleEffect(scale)
                    .offset(offset)
                    .frame(width: geo.size.width, height: geo.size.height)
                if lensOn && lensPlaced {
                    HandLens(center: lensCenter, radius: lensRadius, zoom: 2.6, containerSize: geo.size) {
                        sheetImage(fitted: fitted)
                            .frame(width: geo.size.width, height: geo.size.height)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.8)))
                }
            }
                .contentShape(Rectangle())
                .gesture(zoomGesture(fitted: fitted, container: geo.size), isEnabled: !lensOn)
                .simultaneousGesture(lensGesture, isEnabled: lensOn)
                .onTapGesture(count: 2) { if !lensOn { toggleZoom(fitted: fitted, container: geo.size) } }
                .onTapGesture(count: 1) { onSingleTap() }
                .onAppear {
                    if ScreenshotHooks.zoom { scale = 3; baseScale = 3 }
                    if lensOn {
                        lensCenter = CGPoint(x: geo.size.width * 0.55, y: geo.size.height * 0.4)
                        lensPlaced = true
                    }
                }
                .onChange(of: lensOn) { _, on in
                    if on {
                        withAnimation(.easeOut(duration: 0.25)) { scale = 1; baseScale = 1; offset = .zero; baseOffset = .zero }
                        lensCenter = CGPoint(x: geo.size.width / 2, y: geo.size.height * 0.42)
                        lensPlaced = true
                    } else {
                        lensPlaced = false
                    }
                }
                .accessibilityElement()
                .accessibilityLabel(Text(plate.latin))
                .accessibilityValue(Text(plate.commonName))
        }
    }

    private func sheetImage(fitted: CGSize) -> some View {
        PlateImageView(plate: plate, variant: .full, maxPixel: 3600)
            .frame(width: fitted.width, height: fitted.height)
    }

    private var lensGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                // Hold the glass just above the fingertip so the finger does not hide it.
                lensCenter = CGPoint(x: value.location.x, y: value.location.y - lensRadius * 0.9)
                lensPlaced = true
            }
    }

    private func zoomGesture(fitted: CGSize, container: CGSize) -> some Gesture {
        let magnify = MagnifyGesture()
            .onChanged { value in
                scale = min(maxScale, max(1, baseScale * value.magnification))
            }
            .onEnded { _ in
                baseScale = scale
                clamp(fitted: fitted, container: container)
            }
        let pan = DragGesture()
            .onChanged { value in
                guard scale > 1.01 else { return }
                offset = CGSize(width: baseOffset.width + value.translation.width,
                                height: baseOffset.height + value.translation.height)
            }
            .onEnded { value in
                let dx = value.translation.width, dy = value.translation.height
                if scale <= 1.01, abs(dx) > 60, abs(dx) > abs(dy) * 1.5 {
                    onSwipe(dx < 0 ? 1 : -1)
                    return
                }
                clamp(fitted: fitted, container: container)
            }
        return magnify.simultaneously(with: pan)
    }

    private func toggleZoom(fitted: CGSize, container: CGSize) {
        withAnimation(.spring(duration: 0.35)) {
            if scale > 1.01 {
                scale = 1; baseScale = 1; offset = .zero; baseOffset = .zero
            } else {
                scale = 2.6; baseScale = 2.6
            }
        }
    }

    private func clamp(fitted: CGSize, container: CGSize) {
        let maxX = max(0, (fitted.width * scale - container.width) / 2)
        let maxY = max(0, (fitted.height * scale - container.height) / 2)
        withAnimation(.spring(duration: 0.3)) {
            if scale <= 1.01 { scale = 1; baseScale = 1 }
            offset = CGSize(width: min(maxX, max(-maxX, offset.width)),
                            height: min(maxY, max(-maxY, offset.height)))
        }
        baseOffset = offset
    }

    private func fittedSize(in container: CGSize) -> CGSize {
        let aspect = CGFloat(plate.aspect)
        let width = min(container.width, container.height * aspect)
        return CGSize(width: width, height: width / aspect)
    }
}
