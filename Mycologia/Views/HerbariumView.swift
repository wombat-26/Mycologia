import SwiftUI

/// The cabinet: every plate as a specimen card, searchable in Latin, English and German.
struct HerbariumView: View {
    @Environment(PlateStore.self) private var store
    @State private var query = ""
    @State private var group: FungusGroup?
    @State private var journalOnly = false
    @State private var sheet: SheetSelection?
    @State private var showAbout = false

    /// 0 for both series, otherwise only the First (1) or the Second Series (2).
    private var volume: Int { store.herbariumVolume }
    private var shownVolumes: [Int] { volume == 0 ? [1, 2] : [volume] }

    /// Plates of one series that pass the search and every filter except the series itself.
    private func matching(in volume: Int) -> [Plate] {
        store.plates(in: volume).filter { plate in
            (group == nil || plate.groupKind == group) &&
            (store.herbariumArtist == nil || plate.artistKind.includes(store.herbariumArtist!)) &&
            (!journalOnly || store.isFavorite(plate)) &&
            plate.matches(query)
        }
    }

    /// Everything on show, First Series before Second, so the enlarged sheet leafs through both.
    private var filtered: [Plate] { shownVolumes.flatMap { matching(in: $0) } }

    /// Search hits hidden only because the other series is switched off.
    private var hiddenHits: Int {
        guard volume != 0, !query.trimmingCharacters(in: .whitespaces).isEmpty else { return 0 }
        return matching(in: volume == 1 ? 2 : 1).count
    }

    private let columns = [GridItem(.adaptive(minimum: 158, maximum: 240), spacing: 14)]

    var body: some View {
        let filtered = filtered
        let hiddenHits = hiddenHits
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    filterBar
                    if hiddenHits > 0 { otherSeriesButton(hiddenHits) }
                    if filtered.isEmpty {
                        ContentUnavailableView("No specimens", systemImage: "leaf",
                                               description: Text("Try another name or remove a filter."))
                            .padding(.top, 60)
                    } else {
                        LazyVGrid(columns: columns, spacing: 18) {
                            ForEach(shownVolumes, id: \.self) { series in
                                let plates = filtered.filter { $0.volume == series }
                                if !plates.isEmpty {
                                    Section {
                                        ForEach(plates) { plate in card(plate, in: filtered) }
                                    } header: {
                                        // Both series number their plates from I, so each gets its heading.
                                        if volume == 0 { seriesHeader(series, count: plates.count) }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .background(PaperBackground())
            .navigationTitle(Text("Herbarium"))
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: Text("Latin, English or German name"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAbout = true } label: { Image(systemName: "info.circle") }
                        .accessibilityLabel(Text("About this app"))
                }
            }
            .sheet(isPresented: $showAbout) { AboutView() }
            .fullScreenCover(item: $sheet) { selection in
                PlateSheetView(plates: selection.plates, index: selection.index)
            }
        }
    }

    private func card(_ plate: Plate, in plates: [Plate]) -> some View {
        Button {
            sheet = SheetSelection(plates: plates, index: plates.firstIndex(of: plate) ?? 0)
        } label: {
            SpecimenCard(plate: plate, favorite: store.isFavorite(plate))
        }
        .buttonStyle(.plain)
        .scrollTransition(.animated(.easeOut(duration: 0.3))) { content, phase in
            content
                .opacity(phase.isIdentity ? 1 : 0.4)
                .scaleEffect(phase.isIdentity ? 1 : 0.94)
                .rotation3DEffect(.degrees(phase.value * 6), axis: (x: 1, y: 0, z: 0))
        }
    }

    private func seriesHeader(_ series: Int, count: Int) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(series == 2 ? "Second Series · 1855" : "First Series · 1847")
                .font(Theme.display(20))
                .foregroundStyle(Theme.ink)
            Spacer()
            Text("\(count) plates")
                .font(Theme.display(13))
                .foregroundStyle(Theme.carmine)
        }
        .padding(.top, 4)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
        .accessibilityIdentifier("seriesHeader\(series)")
    }

    /// Offered when the search also finds plates in the series that is switched off.
    private func otherSeriesButton(_ count: Int) -> some View {
        Button { store.herbariumVolume = 0 } label: {
            Label("Show \(count) more from the other series", systemImage: "books.vertical")
                .font(Theme.display(14))
                .foregroundStyle(Theme.carmine)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("otherSeries")
    }

    private var volumeTitle: String {
        switch volume {
        case 1: String(localized: "First Series · 1847")
        case 2: String(localized: "Second Series · 1855")
        default: String(localized: "Both series")
        }
    }

    private var filterBar: some View {
        @Bindable var store = store
        return ScrollView(.horizontal) {
            HStack(spacing: 8) {
                Menu {
                    Picker(selection: $store.herbariumVolume) {
                        Text("Both series").tag(0)
                        Text("First Series · 1847").tag(1)
                        Text("Second Series · 1855").tag(2)
                    } label: { EmptyView() }
                } label: {
                    chip(volumeTitle, systemImage: "books.vertical", active: volume != 0)
                }
                .accessibilityIdentifier("seriesFilter")
                .onChange(of: store.herbariumVolume) { _, new in
                    // Berkeley signed only in the Second Series and is not offered for the First.
                    if new == 1, store.herbariumArtist == .berkeley { store.herbariumArtist = nil }
                }

                Menu {
                    Button { group = nil } label: { Label("All groups", systemImage: "square.grid.2x2") }
                    Divider()
                    ForEach(FungusGroup.allCases) { g in
                        Button { group = g } label: { Label(g.title, systemImage: g.symbol) }
                    }
                } label: {
                    chip(group?.title ?? String(localized: "All groups"), systemImage: "line.3.horizontal.decrease", active: group != nil)
                }

                Menu {
                    Button { store.herbariumArtist = nil } label: { Text("Both sisters") }
                    Button { store.herbariumArtist = .hussey } label: { Text(verbatim: "Anna Maria Hussey · A.M.H.") }
                    Button { store.herbariumArtist = .reed } label: { Text(verbatim: "Frances Reed · F.R.") }
                    if volume != 1 {
                        Button { store.herbariumArtist = .berkeley } label: { Text(verbatim: "Miles Joseph Berkeley · M.J.B.") }
                    }
                } label: {
                    chip(artistTitle, systemImage: "paintbrush.pointed", active: store.herbariumArtist != nil)
                }

                Button { journalOnly.toggle() } label: {
                    chip(String(localized: "Field journal"), systemImage: journalOnly ? "bookmark.fill" : "bookmark", active: journalOnly)
                }

                Text("\(filtered.count) plates")
                    .font(Theme.display(13))
                    .foregroundStyle(Theme.inkSoft)
                    .padding(.leading, 4)
            }
            .padding(.vertical, 4)
        }
        .scrollIndicators(.hidden)
    }

    private var artistTitle: String {
        switch store.herbariumArtist {
        case .hussey: "A.M.H. del."
        case .reed: "F.R. del."
        case .berkeley: "M.J.B. del."
        default: String(localized: "Both sisters")
        }
    }

    private func chip(_ title: String, systemImage: String, active: Bool) -> some View {
        Label(title, systemImage: systemImage)
            .font(Theme.display(14))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .foregroundStyle(active ? .white : Theme.ink)
            .background(active ? AnyShapeStyle(Theme.carmine) : AnyShapeStyle(Theme.paperDeep), in: Capsule())
            .overlay(Capsule().strokeBorder(Theme.inkSoft.opacity(active ? 0 : 0.25), lineWidth: 1))
    }
}

struct SpecimenCard: View {
    let plate: Plate
    var favorite = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                Color.clear
                    .frame(height: 150)
                    .frame(maxWidth: .infinity)
                    .overlay {
                        PlateImageView(plate: plate, variant: .thumb, maxPixel: 640, contentMode: .fill)
                    }
                    .clipped()
                    .overlay(Rectangle().strokeBorder(Theme.ink.opacity(0.08), lineWidth: 1))
                if favorite {
                    Image(systemName: "bookmark.fill")
                        .foregroundStyle(Theme.carmine)
                        .padding(6)
                        .background(.ultraThinMaterial, in: Circle())
                        .padding(6)
                }
            }
            Lettering(text: String(localized: "Plate \(plate.roman)"), size: 10)
            Text(plate.latin)
                .font(Theme.latin(16))
                .foregroundStyle(Theme.ink)
                .lineLimit(2, reservesSpace: true)
            HStack(spacing: 4) {
                Text(plate.commonName)
                    .font(Theme.display(13))
                    .foregroundStyle(Theme.inkSoft)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if plate.caution {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.carmine)
                        .accessibilityLabel(Text("Poisonous"))
                }
            }
        }
        .padding(10)
        .background(Theme.paper, in: RoundedRectangle(cornerRadius: 4))
        .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Theme.inkSoft.opacity(0.18), lineWidth: 1))
        .shadow(color: .black.opacity(0.12), radius: 6, y: 3)
        .accessibilityElement(children: .combine)
    }
}
