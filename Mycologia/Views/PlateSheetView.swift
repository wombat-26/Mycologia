import SwiftUI

/// The enlarged sheet: the full plate with pinch-zoom, and its herbarium label.
struct PlateSheetView: View {
    let plates: [Plate]
    @State var index: Int

    @Environment(\.dismiss) private var dismiss
    @Environment(PlateStore.self) private var store
    @Environment(ReviewReminder.self) private var reviewReminder
    @State private var labelExpanded = ScreenshotHooks.expandLabel
    @State private var chromeHidden = false
    @State private var sheetHeight: CGFloat = 800
    @State private var sheetWidth: CGFloat = 400
    @State private var detailsHeight: CGFloat = 0
    /// Wide layout: height of the row beside the plate, and of the card minus its scrolling text,
    /// so the text gets exactly the room that is left instead of a guessed share of the screen.
    @State private var wideRowHeight: CGFloat = 0
    @State private var cardChromeHeight: CGFloat = 0
    @State private var shareButtonFrame: CGRect = .zero

    private var plate: Plate { plates[index] }

    /// Wide screens (iPhone Duo open, iPad, landscape): plate on the left, label in a column on the right.
    private var isWide: Bool { FolioPage.isWide(CGSize(width: sheetWidth, height: sheetHeight)) }

    private var zoomable: some View {
        ZoomableSheet(plate: plate, onSwipe: { step($0) }) {
            if labelExpanded {
                collapseLabel()
            } else {
                withAnimation(.easeInOut(duration: 0.25)) { chromeHidden.toggle() }
            }
        }
        .id(plate.key)
        .transition(.opacity)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    var body: some View {
        VStack(spacing: 0) {
            // The toolbar always sits above the plate, even when it is zoomed in.
            topBar
                .opacity(chromeHidden ? 0 : 1)
                .zIndex(2)

            if isWide {
                HStack(alignment: .bottom, spacing: 20) {
                    zoomable
                        .padding(.vertical, 8)
                    label
                        .frame(width: min(400, sheetWidth * 0.38))
                        .padding(.bottom, 8)
                        .zIndex(1)
                }
                .padding(.horizontal, 16)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { wideRowHeight = $0 }
            } else {
                // The plate takes whatever space the label leaves, so an expanded label
                // pushes it up and shrinks it instead of covering it.
                zoomable
                    .padding(.vertical, 8)

                // The Latin name stays on screen even when the rest of the chrome is hidden.
                label
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)
                    .zIndex(1)
            }
        }
        .background {
            PaperBackground(seed: plate.key)
                .ignoresSafeArea()
                .onTapGesture { if labelExpanded { collapseLabel() } }
        }
        .onGeometryChange(for: CGSize.self) { $0.size } action: { sheetHeight = $0.height; sheetWidth = $0.width }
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
        .onChange(of: index, initial: true) { reviewReminder.plateOpened() }
        .onDisappear { reviewReminder.sheetClosed() }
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

                Button { withAnimation(.spring(duration: 0.3)) { store.toggleFavorite(plate) } } label: {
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
            .cornerClearance()
        }
        .tint(Theme.ink)
    }

    /// Height the detail text may take before it scrolls: the card stops at about two thirds of the
    /// screen so the plate above stays visible.
    private var maxDetailsHeight: CGFloat {
        // Beside the plate the card may grow up to the toolbar: the row height minus the card's
        // own name block, button and insets, with a small gap at the top.
        if isWide, wideRowHeight > 0, cardChromeHeight > 0 {
            return max(120, wideRowHeight - 8 - 12 - cardChromeHeight)
        }
        return isWide ? max(120, sheetHeight - 300) : max(120, sheetHeight * 0.66 - 240)
    }
    private var detailsScroll: Bool { detailsHeight > maxDetailsHeight + 0.5 }

    private var label: some View {
        let look = AgedLook(seed: plate.key)
        return VStack(alignment: .leading, spacing: 12) {
            // The whole name block opens and closes the card, not only the small button.
            SpecimenLabel(plate: plate, compact: !labelExpanded, favorite: store.isFavorite(plate))
                .contentShape(Rectangle())
                .onTapGesture { toggleLabel() }
                // VoiceOver reads the names one by one; the button below opens and closes the card.
                .accessibilityElement(children: .contain)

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
                .scrollIndicatorsFlash(trigger: detailsScroll)
                .mask {
                    VStack(spacing: 0) {
                        Color.black
                        // A long, soft fade, so the text clearly runs on instead of looking cut off.
                        LinearGradient(colors: [.black, detailsScroll ? .clear : .black],
                                       startPoint: .top, endPoint: .bottom)
                            .frame(height: detailsScroll ? 44 : 18)
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            Button(action: toggleLabel) {
                Label(labelExpanded ? "Less" : "About this plate",
                      systemImage: labelExpanded ? "chevron.down" : "chevron.up")
                    .font(Theme.display(13))
                    .foregroundStyle(Theme.inkSoft)
                    // Full width and at least 44 pt tall, so a tap beside the words still counts.
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("labelToggle")
        }
        .padding(look.contentInsets())
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { total in
            // Everything in the card except the scrolling text.
            let chrome = total - (labelExpanded ? min(max(detailsHeight, 1), maxDetailsHeight) : 0)
            if labelExpanded, abs(chrome - cardChromeHeight) > 0.5 { cardChromeHeight = chrome }
        }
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

    private func toggleLabel() {
        withAnimation(.spring(duration: 0.35)) { labelExpanded.toggle() }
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

/// Pinch to zoom, drag to pan, double-tap to toggle.
struct ZoomableSheet: View {
    let plate: Plate
    let onSwipe: (Int) -> Void
    let onSingleTap: () -> Void

    @State private var scale: CGFloat = 1
    @State private var baseScale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var baseOffset: CGSize = .zero

    private let maxScale: CGFloat = 5

    var body: some View {
        GeometryReader { geo in
            let fitted = fittedSize(in: geo.size)
            ZStack {
                sheetImage(fitted: fitted)
                    .scaleEffect(scale)
                    .offset(offset)
                    .frame(width: geo.size.width, height: geo.size.height)
            }
                .contentShape(Rectangle())
                .gesture(zoomGesture(fitted: fitted, container: geo.size))
                .onTapGesture(count: 2) { toggleZoom(fitted: fitted, container: geo.size) }
                .onTapGesture(count: 1) { onSingleTap() }
                .onAppear {
                    if ScreenshotHooks.zoom { scale = 3; baseScale = 3 }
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
