import SwiftUI

/// The cabinet: every plate as a specimen card, searchable in Latin, English and German.
struct HerbariumView: View {
    @Environment(PlateStore.self) private var store
    @State private var query = ""
    @State private var group: FungusGroup?
    @State private var journalOnly = false
    @State private var sheet: SheetSelection?
    @State private var showAbout = false
    /// First Series (1) or Second Series (2); the two are never mixed.
    @State private var volume = ScreenshotHooks.volume ?? 1

    private var filtered: [Plate] {
        store.plates(in: volume).filter { plate in
            (group == nil || plate.groupKind == group) &&
            (store.herbariumArtist == nil || plate.artistKind.includes(store.herbariumArtist!)) &&
            (!journalOnly || store.isFavorite(plate)) &&
            plate.matches(query)
        }
    }

    private let columns = [GridItem(.adaptive(minimum: 158, maximum: 240), spacing: 14)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    filterBar
                    if filtered.isEmpty {
                        ContentUnavailableView("No specimens", systemImage: "leaf",
                                               description: Text("Try another name or remove a filter."))
                            .padding(.top, 60)
                    } else {
                        LazyVGrid(columns: columns, spacing: 18) {
                            ForEach(filtered) { plate in
                                Button {
                                    sheet = SheetSelection(plates: filtered, index: filtered.firstIndex(of: plate) ?? 0)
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

    private var filterBar: some View {
        @Bindable var store = store
        return ScrollView(.horizontal) {
            HStack(spacing: 8) {
                Menu {
                    Picker(selection: $volume) {
                        Text("First Series · 1847").tag(1)
                        Text("Second Series · 1855").tag(2)
                    } label: { EmptyView() }
                } label: {
                    chip(volume == 2 ? String(localized: "Second Series · 1855") : String(localized: "First Series · 1847"),
                         systemImage: "books.vertical", active: volume == 2)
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
                    if volume == 2 {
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
