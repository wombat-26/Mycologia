import SwiftUI
import UIKit

/// The book: every plate in order, turned with a real page curl.
struct FolioView: View {
    @Environment(PlateStore.self) private var store
    @Environment(TiltMotion.self) private var motion
    @State private var showContents = false
    @State private var sheet: SheetSelection?

    private var plates: [Plate] { store.plates(in: store.folioVolume) }

    var body: some View {
        @Bindable var store = store
        ZStack(alignment: .top) {
            Theme.paperDeep.ignoresSafeArea()

            PageCurlView(plates: plates, index: $store.folioPage, motion: motion) { plate in
                sheet = SheetSelection(plates: plates, index: plates.firstIndex(of: plate) ?? 0)
            }
            // A fresh book when the series changes.
            .id(store.folioVolume)
            .ignoresSafeArea(edges: .bottom)

            GlassEffectContainer {
                HStack(spacing: 12) {
                    Button { showContents = true } label: {
                        Image(systemName: "list.bullet")
                            .frame(width: 22, height: 22)
                    }
                    .buttonStyle(.glass)
                    .accessibilityLabel(Text("Contents"))

                    Spacer()

                    Menu {
                        Picker(selection: $store.folioVolume) {
                            Text("First Series · 1847 · 90 plates").tag(1)
                            Text("Second Series · 1855 · 50 plates").tag(2)
                        } label: { EmptyView() }
                    } label: {
                        HStack(spacing: 6) {
                            Text(verbatim: store.folioVolume == 2 ? "II" : "I")
                                .foregroundStyle(Theme.carmine)
                            Text(verbatim: "\(store.folioPage + 1) / \(plates.count)")
                                .contentTransition(.numericText())
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(Theme.inkSoft)
                        }
                        .font(Theme.display(15).monospacedDigit())
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .glassEffect(.regular.interactive(), in: .capsule)
                    }
                    .accessibilityLabel(Text("Choose series"))

                    Spacer()

                    Button {
                        sheet = SheetSelection(plates: plates, index: store.folioPage)
                    } label: {
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                            .frame(width: 22, height: 22)
                    }
                    .buttonStyle(.glass)
                    .accessibilityLabel(Text("Enlarge sheet"))
                }
                .padding(.horizontal, 16)
                .padding(.top, 6)
                .cornerClearance()
            }
        }
        .sensoryFeedback(.selection, trigger: store.folioPage)
        .onAppear {
            motion.start()
            if let volume = ScreenshotHooks.volume { store.folioVolume = volume }
            if let page = ScreenshotHooks.page { store.folioPage = page - 1 }
            if ScreenshotHooks.contents { showContents = true }
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-screenCurl") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    for scene in UIApplication.shared.connectedScenes {
                        (scene as? UIWindowScene)?.windows.forEach { $0.layer.speed = 0.08 }
                    }
                    store.folioPage += 1
                }
            }
            #endif
            if let n = ScreenshotHooks.sheetPlate, store.selectedTab == .folio {
                sheet = SheetSelection(plates: plates, index: n - 1)
            }
        }
        .onDisappear { motion.stop() }
        .sheet(isPresented: $showContents) {
            ContentsView { i in
                showContents = false
                withAnimation { store.folioPage = i }
            }
            .presentationDetents([.medium, .large])
        }
        .fullScreenCover(item: $sheet) { selection in
            PlateSheetView(plates: selection.plates, index: selection.index)
        }
    }
}

struct SheetSelection: Identifiable {
    let id = UUID()
    let plates: [Plate]
    let index: Int
}

/// One page of the folio.
struct FolioPage: View {
    let plate: Plate
    let motion: TiltMotion
    let onOpen: (Plate) -> Void

    /// Wide screens (iPhone Duo open, iPad and iPhone in landscape) put the plate beside its names.
    static func isWide(_ size: CGSize) -> Bool { size.width > size.height * 1.15 && size.width > 640 }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                PaperBackground(seed: plate.key)
                if Self.isWide(geo.size) {
                    // Whichever arrangement shows the plate larger: beside the names (upright
                    // plates) or above them at full width (landscape plates).
                    if sideArea(geo) >= stackedArea(geo) { wide(geo) } else { wideStacked(geo) }
                } else {
                    tall(geo)
                }
            }
        }
    }

    private func plateImage(maxWidth: CGFloat, maxHeight: CGFloat) -> some View {
        let tilt = motion.tilt
        return PlateImageView(plate: plate, variant: .full, maxPixel: 2000)
            .aspectRatio(plate.aspect, contentMode: .fit)
            .overlay(LampLight(tilt: tilt))
            .overlay(Rectangle().strokeBorder(Theme.ink.opacity(0.08), lineWidth: 1))
            .shadow(color: .black.opacity(0.22), radius: 12, x: tilt.width * -6, y: 8 + tilt.height * 4)
            .offset(x: tilt.width * 3, y: tilt.height * 3)
            .frame(maxWidth: maxWidth, maxHeight: maxHeight)
            .contentShape(Rectangle())
            .onTapGesture { onOpen(plate) }
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(Text("Opens the enlarged sheet"))
    }

    private func names(alignment: HorizontalAlignment, latinSize: CGFloat) -> some View {
        let text: TextAlignment = alignment == .leading ? .leading : .center
        return VStack(alignment: alignment, spacing: 6) {
            Text(plate.latin)
                .font(Theme.latin(latinSize))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(text)
            Text(plate.commonName)
                .font(Theme.display(16))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(text)
            if plate.artistKind != .unsigned {
                Text(plate.artistKind.signature)
                    .font(Theme.latin(12))
                    .foregroundStyle(Theme.inkSoft.opacity(0.8))
                    .padding(.top, 2)
            }
        }
    }

    private static let tabBarInset: CGFloat = 84

    /// Top safe area plus the extra room the toolbar takes when it has to clear rounded corners
    /// (see CornerClearance).
    static func topInset(_ geo: GeometryProxy) -> CGFloat {
        geo.safeAreaInsets.top + (geo.safeAreaInsets.top < 20 ? 16 : 0)
    }   // room for the tab bar on the right edge

    private func fitted(_ w: CGFloat, _ h: CGFloat) -> CGFloat {
        let width = min(w, h * plate.aspect)
        return width * width / plate.aspect
    }

    private func sideArea(_ geo: GeometryProxy) -> CGFloat {
        let column = min(300, geo.size.width * 0.3)
        return fitted(geo.size.width - column - Self.tabBarInset - 72,
                      geo.size.height - geo.safeAreaInsets.top - geo.safeAreaInsets.bottom - 84)
    }

    private func stackedArea(_ geo: GeometryProxy) -> CGFloat {
        fitted(geo.size.width - Self.tabBarInset - 72,
               geo.size.height - geo.safeAreaInsets.top - geo.safeAreaInsets.bottom - 56 - 120)
    }

    /// Landscape plate across the wide screen, with the names in one block underneath.
    private func wideStacked(_ geo: GeometryProxy) -> some View {
        VStack(spacing: 10) {
            Lettering(text: plate.plateTitle, size: 12)
            plateImage(maxWidth: geo.size.width - Self.tabBarInset - 72,
                       maxHeight: geo.size.height - geo.safeAreaInsets.top - geo.safeAreaInsets.bottom - 56 - 120)
            names(alignment: .center, latinSize: 22)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.leading, 36)
        .padding(.trailing, Self.tabBarInset)
        .padding(.top, Self.topInset(geo) + 52)
        .padding(.bottom, geo.safeAreaInsets.bottom + 12)
    }

    /// Plate on the left at nearly full height, the lettering and names in a column beside it.
    private func wide(_ geo: GeometryProxy) -> some View {
        let top = Self.topInset(geo) + 60
        let bottom = geo.safeAreaInsets.bottom + 24
        let column: CGFloat = min(300, geo.size.width * 0.3)
        let trailing = Self.tabBarInset
        return HStack(alignment: .center, spacing: 32) {
            plateImage(maxWidth: geo.size.width - column - trailing - 72,
                       maxHeight: geo.size.height - top - bottom)
                .frame(maxWidth: .infinity)
            VStack(alignment: .leading, spacing: 14) {
                Lettering(text: plate.plateTitle, size: 12)
                names(alignment: .leading, latinSize: 26)
            }
            .frame(width: column, alignment: .leading)
        }
        .padding(.leading, 36)
        .padding(.trailing, trailing)
        .padding(.top, top)
        .padding(.bottom, bottom)
    }

    private func tall(_ geo: GeometryProxy) -> some View {
                VStack(spacing: 14) {
                    Lettering(text: plate.plateTitle, size: 12)
                        .padding(.top, Self.topInset(geo) + 56)

                    plateImage(maxWidth: geo.size.width - 40, maxHeight: geo.size.height * 0.62)

                    names(alignment: .center, latinSize: 24)
                        .padding(.horizontal, 24)

                    Spacer(minLength: geo.safeAreaInsets.bottom + 70)
                }
                .frame(maxWidth: .infinity)
    }
}

/// UIPageViewController with the page-curl transition, hosting SwiftUI pages.
/// Double-sided, so the reverse of a turning leaf is aged paper, not a glossy sheet.
struct PageCurlView: UIViewControllerRepresentable {
    let plates: [Plate]
    @Binding var index: Int
    let motion: TiltMotion
    let onOpen: (Plate) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> UIPageViewController {
        let pvc = UIPageViewController(transitionStyle: .pageCurl,
                                       navigationOrientation: .horizontal,
                                       options: [.spineLocation: UIPageViewController.SpineLocation.min.rawValue])
        pvc.dataSource = context.coordinator
        pvc.delegate = context.coordinator
        pvc.isDoubleSided = true
        pvc.view.backgroundColor = UIColor(Theme.paperDeep)
        if let first = context.coordinator.controller(at: index) {
            pvc.setViewControllers([first], direction: .forward, animated: false)
        }
        return pvc
    }

    func updateUIViewController(_ pvc: UIPageViewController, context: Context) {
        context.coordinator.parent = self
        guard let current = pvc.viewControllers?.first as? PageHost, current.pageIndex != index,
              let target = context.coordinator.controller(at: index) else { return }
        let direction: UIPageViewController.NavigationDirection = index > current.pageIndex ? .forward : .reverse
        pvc.setViewControllers([target, context.coordinator.back(of: min(index, current.pageIndex))], direction: direction, animated: true)
    }

    final class PageHost: UIHostingController<FolioPage> {
        var pageIndex = 0
    }

    /// The verso of a leaf: plain laid paper, a touch darker than the recto.
    final class BackHost: UIHostingController<LeafVerso> {
        var pageIndex = 0
    }

    final class Coordinator: NSObject, UIPageViewControllerDataSource, UIPageViewControllerDelegate {
        var parent: PageCurlView
        init(_ parent: PageCurlView) { self.parent = parent }

        func controller(at i: Int) -> PageHost? {
            guard parent.plates.indices.contains(i) else { return nil }
            let page = FolioPage(plate: parent.plates[i], motion: parent.motion) { [weak self] plate in
                self?.parent.onOpen(plate)
            }
            let host = PageHost(rootView: page)
            host.pageIndex = i
            host.view.backgroundColor = UIColor(Theme.paper)
            return host
        }

        func back(of i: Int) -> BackHost {
            let host = BackHost(rootView: LeafVerso(seed: parent.plates[min(i, parent.plates.count - 1)].key + 5000))
            host.pageIndex = i
            host.view.backgroundColor = UIColor(Theme.paper)
            return host
        }

        // Double-sided order: front(i) -> back(i) -> front(i+1) -> back(i+1) ...
        func pageViewController(_ pvc: UIPageViewController, viewControllerBefore vc: UIViewController) -> UIViewController? {
            if let host = vc as? PageHost {
                return host.pageIndex > 0 ? back(of: host.pageIndex - 1) : nil
            }
            if let host = vc as? BackHost { return controller(at: host.pageIndex) }
            return nil
        }

        func pageViewController(_ pvc: UIPageViewController, viewControllerAfter vc: UIViewController) -> UIViewController? {
            if let host = vc as? PageHost {
                return host.pageIndex < parent.plates.count - 1 ? back(of: host.pageIndex) : nil
            }
            if let host = vc as? BackHost { return controller(at: host.pageIndex + 1) }
            return nil
        }

        func pageViewController(_ pvc: UIPageViewController, didFinishAnimating finished: Bool,
                                previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
            guard completed, let host = pvc.viewControllers?.first as? PageHost else { return }
            parent.index = host.pageIndex
        }
    }
}

/// Reverse side of a folio leaf: matte, aged paper with a soft fold shadow at the spine.
struct LeafVerso: View {
    let seed: Int

    var body: some View {
        ZStack {
            PaperBackground(strength: 1.15, seed: seed)
            LinearGradient(colors: [Theme.paperDeep.opacity(0.35), .clear, .clear],
                           startPoint: .trailing, endPoint: .leading)
                .blendMode(.multiply)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// Table of contents in the manner of the index at the back of the volume.
/// The series picker switches the folio between the First and the Second Series.
struct ContentsView: View {
    @Environment(PlateStore.self) private var store
    let onSelect: (Int) -> Void

    var body: some View {
        @Bindable var store = store
        let plates = store.plates(in: store.folioVolume)
        NavigationStack {
            List {
                Section {
                    Picker("Series", selection: $store.folioVolume) {
                        Text("First Series · 1847").tag(1)
                        Text("Second Series · 1855").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                }
                ForEach(Array(plates.enumerated()), id: \.element.id) { i, plate in
                Button { onSelect(i) } label: {
                    HStack(spacing: 14) {
                        PlateImageView(plate: plate, variant: .thumb, maxPixel: 160, contentMode: .fill)
                            .frame(width: 44, height: 44)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(plate.latin).font(Theme.latin(16)).foregroundStyle(Theme.ink)
                            Text(plate.commonName).font(Theme.display(13)).foregroundStyle(Theme.inkSoft)
                        }
                        Spacer()
                        Text(plate.roman)
                            .font(Theme.display(13).monospacedDigit())
                            .foregroundStyle(Theme.inkSoft)
                    }
                }
                .listRowBackground(Theme.paper)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.paper)
            .navigationTitle(Text("Contents"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
