import Foundation
import Observation

@Observable
final class PlateStore {
    /// First Series, 1847.
    let plates: [Plate]
    /// Second Series, 1855, kept separate from the first.
    let plates2: [Plate]
    private(set) var favorites: Set<Int>

    /// Shared selection used to hand a filter from the biography to the herbarium tab.
    var herbariumArtist: Artist? = nil
    /// Series shown and searched in the herbarium: 0 for both, 1 or 2 for one of them.
    var herbariumVolume: Int = ScreenshotHooks.volume ?? 0
    var selectedTab: AppTab = .folio
    /// Which series the folio shows: 1 or 2.
    var folioVolume: Int = 1
    private var pages: [Int: Int] = [:]

    /// The open page of the folio, remembered separately for each series.
    var folioPage: Int {
        get { pages[folioVolume] ?? 0 }
        set { pages[folioVolume] = newValue }
    }

    func plates(in volume: Int) -> [Plate] { volume == 2 ? plates2 : plates }

    private static let favoritesKey = "favoritePlates"

    init() {
        plates = PlateStore.loadPlates("plates")
        plates2 = PlateStore.loadPlates("plates2")
        let saved = UserDefaults.standard.array(forKey: PlateStore.favoritesKey) as? [Int] ?? []
        favorites = Set(saved)
    }

    func plate(_ n: Int) -> Plate? { plates.first { $0.n == n } }

    func isFavorite(_ plate: Plate) -> Bool { favorites.contains(plate.key) }

    func toggleFavorite(_ plate: Plate) {
        if favorites.contains(plate.key) { favorites.remove(plate.key) } else { favorites.insert(plate.key) }
        UserDefaults.standard.set(Array(favorites).sorted(), forKey: PlateStore.favoritesKey)
    }

    /// Plates signed by `artist` in both series together.
    func count(by artist: Artist) -> Int {
        (plates + plates2).filter { $0.artistKind.includes(artist) }.count
    }

    private static func loadPlates(_ name: String) -> [Plate] {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([Plate].self, from: data) else {
            assertionFailure("\(name).json missing or invalid")
            return []
        }
        return decoded.sorted { $0.n < $1.n }
    }
}

enum AppTab: Hashable {
    case folio, herbarium, hussey
}
