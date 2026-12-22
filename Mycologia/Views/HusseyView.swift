import SwiftUI
import UIKit

/// Anna Maria Hussey: biography, portraits and her own words.
struct HusseyView: View {
    @Environment(PlateStore.self) private var store
    @State private var sheet: SheetSelection?
    @State private var handsWidth: CGFloat = 360

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 36) {
                    hero
                    twoHands.id("hands")
                    life.id("life")
                    ownWords.id("words")
                    honours
                    sources
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .onAppear {
                if let anchor = UserDefaults.standard.string(forKey: "screenAnchor") {
                    proxy.scrollTo(anchor, anchor: .top)
                }
            }
            }
            .background(PaperBackground())
            .navigationTitle(Text(verbatim: "Anna Maria Hussey"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Artist.self) { artist in
                ArtistGalleryView(artist: artist)
            }
            .fullScreenCover(item: $sheet) { selection in
                PlateSheetView(plates: selection.plates, index: selection.index)
            }
        }
    }

    // MARK: Sections

    private var hero: some View {
        VStack(spacing: 16) {
            ZStack {
                SporeField(count: 24, color: Theme.gilt.opacity(0.8))
                    .frame(width: 260, height: 240)
                Cameo(size: CGSize(width: 168, height: 214)) {
                    if let portrait = UIImage(named: "HusseyPortrait") {
                        Image(uiImage: portrait).resizable().scaledToFill()
                    } else {
                        Monogram(letters: "A·M·H")
                    }
                }
            }
            Text(verbatim: "Anna Maria Hussey")
                .font(Theme.display(34, weight: .light))
                .foregroundStyle(Theme.ink)
            Lettering(text: String(localized: "née Reed · 1805–1853"), size: 12)
            Text(HusseyContent.lede)
                .font(Theme.display(17))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if UIImage(named: "HusseyPortrait") == nil {
                Text(HusseyContent.noPortrait)
                    .font(Theme.display(14).italic())
                    .foregroundStyle(Theme.inkSoft)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 12)
            }
        }
    }

    private var twoHands: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle(title: String(localized: "Portraits in their own hand"))
            // Two wide oval frames that overlap in the middle, like cameos laid on a table.
            HStack(alignment: .top, spacing: -handsOverlap) {
                portraitCard(artist: .hussey, plateNumber: 26).zIndex(1)
                portraitCard(artist: .reed, plateNumber: 1)
            }
            .frame(maxWidth: .infinity)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { handsWidth = $0 }
        }
    }

    private var handsOverlap: CGFloat { 28 }
    private var cameoWidth: CGFloat { min(260, max(150, (handsWidth + handsOverlap) / 2)) }

    private func portraitCard(artist: Artist, plateNumber: Int) -> some View {
        NavigationLink(value: artist) {
            VStack(spacing: 10) {
                Cameo(size: CGSize(width: cameoWidth, height: cameoWidth * 0.76)) {
                    if let plate = store.plate(plateNumber) {
                        PlateImageView(plate: plate, variant: .thumb, maxPixel: 640, contentMode: .fill)
                    }
                }
                Text(artist.displayName)
                    .font(Theme.display(17))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                Text(artist.signature)
                    .font(Theme.latin(14))
                    .foregroundStyle(Theme.inkSoft)
                Text("\(store.count(by: artist)) plates")
                    .font(Theme.display(13))
                    .foregroundStyle(Theme.carmine)
            }
            .frame(width: cameoWidth)
        }
        .buttonStyle(.plain)
    }

    private var life: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(title: String(localized: "Life"))
                .padding(.bottom, 14)
            ForEach(Array(HusseyContent.chapters.enumerated()), id: \.element.id) { offset, chapter in
                HStack(alignment: .top, spacing: 14) {
                    VStack(spacing: 0) {
                        Text(chapter.year == "Today" ? String(localized: "Today") : chapter.year)
                            .font(Theme.display(13).monospacedDigit())
                            .foregroundStyle(Theme.carmine)
                            .frame(width: 52)
                        Circle().fill(Theme.carmine).frame(width: 9, height: 9).padding(.top, 6)
                        if offset < HusseyContent.chapters.count - 1 {
                            Rectangle().fill(Theme.inkSoft.opacity(0.3)).frame(width: 1)
                                .frame(maxHeight: .infinity)
                        }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text(chapter.title)
                            .font(Theme.display(20))
                            .foregroundStyle(Theme.ink)
                        Text(chapter.text)
                            .font(Theme.display(16))
                            .foregroundStyle(Theme.ink.opacity(0.9))
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                        if let n = chapter.plate, let plate = store.plate(n) {
                            Button {
                                sheet = SheetSelection(plates: [plate], index: 0)
                            } label: {
                                HStack(spacing: 10) {
                                    PlateImageView(plate: plate, variant: .thumb, maxPixel: 200, contentMode: .fill)
                                        .frame(width: 46, height: 46)
                                        .clipShape(RoundedRectangle(cornerRadius: 6))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Lettering(text: String(localized: "Plate \(plate.roman)"), size: 10)
                                        Text(plate.latin).font(Theme.latin(14)).foregroundStyle(Theme.ink)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 4)
                        }
                    }
                    .padding(.bottom, 26)
                    .scrollTransition(.animated(.easeOut(duration: 0.4))) { content, phase in
                        content
                            .opacity(phase.isIdentity ? 1 : 0.25)
                            .offset(x: phase.isIdentity ? 0 : 18)
                    }
                }
            }
        }
    }

    private var ownWords: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle(title: String(localized: "In her own words"))
            TabView {
                ForEach(HusseyContent.quotes) { quote in
                    VStack(spacing: 14) {
                        Text(verbatim: "“\(quote.text)”")
                            .font(Theme.display(21).italic())
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.8)
                        Text(quote.source)
                            .font(Theme.display(13))
                            .foregroundStyle(Theme.inkSoft)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 36)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .frame(height: 250)
            .background(Theme.paperDeep.opacity(0.55), in: RoundedRectangle(cornerRadius: 18))
            if Lang.isGerman {
                Text(verbatim: "Zitate im englischen Original")
                    .font(Theme.display(12))
                    .foregroundStyle(Theme.inkSoft)
            }
        }
    }

    private var honours: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: String(localized: "Named in their honour"))
            ForEach(HusseyContent.honours) { honour in
                VStack(alignment: .leading, spacing: 2) {
                    Text(honour.name).font(Theme.latin(18)).foregroundStyle(Theme.ink)
                    Text(honour.text).font(Theme.display(14)).foregroundStyle(Theme.inkSoft)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var sources: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(title: String(localized: "Sources"))
            ForEach(Sources.all, id: \.self) { line in
                Text(line).font(Theme.display(13)).foregroundStyle(Theme.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct SectionTitle: View {
    let title: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(Theme.display(24, weight: .light))
                .foregroundStyle(Theme.ink)
            Rectangle().fill(Theme.gilt.opacity(0.6)).frame(width: 56, height: 1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

enum Sources {
    static let all: [String] = [
        "Hussey, A. M. [as Mrs T. J. Hussey] (1847). Illustrations of British Mycology. London: Reeve Brothers. Text via Internet Archive / Biodiversity Heritage Library.",
        "Plates, First Series (1847): Artvee, \"Illustrations of British mycology\" (public domain).",
        "Second Series (1855, 50 plates): Biodiversity Heritage Library, item 21722, from the New York Botanical Garden, LuEsther T. Mertz Library. Not in copyright. https://www.biodiversitylibrary.org/item/21722",
        "Signatures read from the scans: A.M.H. (Anna Maria Hussey), F.R. (Frances Reed), M.J.B. (Miles Joseph Berkeley, Second Series plate L).",
        "Wikipedia, \"Anna Maria Hussey\".",
        "Hayes (Kent) History Society, \"Hussey, Anna Maria née Reed\".",
        "Linda Hall Library, \"Women's Work: Anna Maria Hussey\".",
        "Kent Maps Online, \"Anna Maria Hussey\".",
        "Maroske, S. & May, T. W. (2017). Naming names: the first women taxonomists in mycology. Studies in Mycology 89: 63–84.",
        "Current names: Catalogue of Life, NBN Atlas, Rote Liste der Großpilze Deutschlands."
    ]
}

/// All plates signed by one of the sisters.
struct ArtistGalleryView: View {
    let artist: Artist
    @Environment(PlateStore.self) private var store
    @State private var sheet: SheetSelection?
    @State private var handsWidth: CGFloat = 360

    private func plates(in volume: Int) -> [Plate] {
        store.plates(in: volume).filter { $0.artistKind.includes(artist) }
    }
    private let columns = [GridItem(.adaptive(minimum: 158, maximum: 240), spacing: 14)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(artist == .hussey
                     ? Lang.pick("Plates signed A.M.H. del. on the stone: drawn by Anna Maria Hussey herself.",
                                 "Auf dem Stein mit A.M.H. del. signierte Tafeln: von Anna Maria Hussey selbst gezeichnet.")
                     : Lang.pick("Plates signed F.R. del.: drawn by her younger sister Frances Reed (1810–1872).",
                                 "Mit F.R. del. signierte Tafeln: gezeichnet von ihrer jüngeren Schwester Frances Reed (1810–1872)."))
                    .font(Theme.display(15).italic())
                    .foregroundStyle(Theme.inkSoft)
                ForEach([1, 2], id: \.self) { volume in
                    let plates = plates(in: volume)
                    if !plates.isEmpty {
                        HStack(alignment: .firstTextBaseline) {
                            Text(volume == 2 ? "Second Series · 1855" : "First Series · 1847")
                                .font(Theme.display(20))
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            Text("\(plates.count) plates")
                                .font(Theme.display(13))
                                .foregroundStyle(Theme.carmine)
                        }
                        .padding(.top, 8)
                        LazyVGrid(columns: columns, spacing: 18) {
                            ForEach(plates) { plate in
                                Button {
                                    sheet = SheetSelection(plates: plates, index: plates.firstIndex(of: plate) ?? 0)
                                } label: {
                                    SpecimenCard(plate: plate, favorite: store.isFavorite(plate))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(PaperBackground())
        .navigationTitle(Text(verbatim: artist.displayName))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    store.herbariumArtist = artist
                    store.herbariumVolume = 0   // the gallery shows both series, so the herbarium does too
                    store.selectedTab = .herbarium
                } label: {
                    Label("Show in herbarium", systemImage: "square.grid.3x3")
                }
            }
        }
        .fullScreenCover(item: $sheet) { selection in
            PlateSheetView(plates: selection.plates, index: selection.index)
        }
    }
}
