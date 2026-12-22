import Foundation

/// One lithographed sheet of "Illustrations of British Mycology":
/// first series (1847, 90 plates) or second series (1855, 50 plates).
struct Plate: Codable, Identifiable, Hashable, Sendable {
    let n: Int
    let roman: String
    /// The name exactly as lettered at the foot of the plate.
    let plate: String
    /// The name in use today.
    let latin: String
    let en: String
    let de: String
    /// True when no established common name exists and the name is a rendering of Hussey's.
    let enT: Bool
    let deT: Bool
    /// Hussey's own English name from her 1847 text.
    let hussey: String?
    let artist: String
    let group: String
    let caution: Bool
    let noteEN: String
    let noteDE: String
    let idEN: String?
    let idDE: String?
    let quote: String?
    let aspect: Double
    /// 2 for the Second Series of 1855; absent for the First Series.
    let series: Int?
    /// Biodiversity Heritage Library page ID of the plate (Second Series).
    let bhl: Int?

    /// Unique across both series: the plate number, plus 1000 for the Second Series.
    var key: Int { volume == 2 ? 1000 + n : n }
    var id: Int { key }
    var volume: Int { series ?? 1 }
    var year: Int { volume == 2 ? 1855 : 1847 }

    /// "Plate IV" or, in the Second Series, "Second Series · Plate IV".
    var plateTitle: String {
        volume == 2 ? String(localized: "Second Series · Plate \(roman)") : String(localized: "Plate \(roman)")
    }

    /// Where the scan of this plate comes from.
    var sourceURL: URL {
        if let bhl { return URL(string: "https://www.biodiversitylibrary.org/page/\(bhl)")! }
        return URL(string: "https://artvee.com/books/illustrations-of-british-mycology/")!
    }

    var sourceName: String {
        volume == 2
            ? "Biodiversity Heritage Library · NYBG, LuEsther T. Mertz Library"
            : "Artvee"
    }

    var artistKind: Artist { Artist(rawValue: artist) ?? .unsigned }
    var groupKind: FungusGroup { FungusGroup(rawValue: group) ?? .agarics }

    var commonName: String { Lang.isGerman ? de : en }
    var otherLanguageName: String { Lang.isGerman ? en : de }
    var note: String { Lang.isGerman ? noteDE : noteEN }
    var identificationNote: String? { Lang.isGerman ? idDE : idEN }

    /// True when every word of the query occurs in one of the names, in any order.
    func matches(_ query: String) -> Bool {
        let words = query.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .split(whereSeparator: \.isWhitespace)
        guard !words.isEmpty else { return true }
        let haystack = [plate, latin, en, de, hussey ?? "", roman, String(n)]
            .joined(separator: " ")
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        return words.allSatisfy { haystack.contains($0) }
    }
}

enum Artist: String, CaseIterable, Identifiable, Sendable {
    case hussey = "AMH"
    case reed = "FR"
    case both = "AMH+FR"
    /// Miles Joseph Berkeley signed the last plate of the Second Series.
    case berkeley = "MJB"
    case unsigned = ""

    var id: String { rawValue }

    /// The signature as it appears on the stone: "A.M.H. del." or "F.R. del."
    var signature: String {
        switch self {
        case .hussey: "A.M.H. del."
        case .reed: "F.R. del."
        case .both: "F.R. & A.M.H. del."
        case .berkeley: "M.J.B. del."
        case .unsigned: "—"
        }
    }

    var displayName: String {
        switch self {
        case .hussey: "Anna Maria Hussey"
        case .reed: "Frances Reed"
        case .both: "Frances Reed & Anna Maria Hussey"
        case .berkeley: "Miles Joseph Berkeley"
        case .unsigned: Lang.isGerman ? "Ohne Signatur im Scan" : "No signature visible in the scan"
        }
    }

    func includes(_ other: Artist) -> Bool {
        self == other || (self == .both && (other == .hussey || other == .reed))
    }
}

enum FungusGroup: String, CaseIterable, Identifiable, Sendable {
    case agarics, boletes, polypores, gasteroid, ascomycetes, jelly, crusts, clubs

    var id: String { rawValue }

    var title: String {
        switch self {
        case .agarics: Lang.isGerman ? "Blätterpilze" : "Gilled mushrooms"
        case .boletes: Lang.isGerman ? "Röhrlinge" : "Boletes"
        case .polypores: Lang.isGerman ? "Porlinge" : "Brackets and polypores"
        case .gasteroid: Lang.isGerman ? "Bauchpilze" : "Puffballs and earthstars"
        case .ascomycetes: Lang.isGerman ? "Becher, Morcheln, Trüffeln" : "Cups, morels and truffles"
        case .jelly: Lang.isGerman ? "Gallertpilze" : "Jelly fungi"
        case .crusts: Lang.isGerman ? "Rindenpilze und Hausschwamm" : "Crusts and dry rot"
        case .clubs: Lang.isGerman ? "Leisten, Keulen, Stacheln" : "Chanterelles, clubs and teeth"
        }
    }

    var symbol: String {
        switch self {
        case .agarics: "umbrella"
        case .boletes: "circle.grid.3x3"
        case .polypores: "square.3.layers.3d.down.right"
        case .gasteroid: "circle.dotted"
        case .ascomycetes: "cup.and.saucer"
        case .jelly: "drop"
        case .crusts: "square.on.square.dashed"
        case .clubs: "wand.and.stars"
        }
    }
}
