import Foundation

/// Launch arguments for simulator screenshots, e.g.
/// `xcrun simctl launch <sim> de.wombat26.Mycologia -skipCover YES -screenTab herbarium`.
/// Only active in debug builds.
enum ScreenshotHooks {
    private static var defaults: UserDefaults { .standard }

    static var skipCover: Bool {
        #if DEBUG
        defaults.bool(forKey: "skipCover")
        #else
        false
        #endif
    }

    static var tab: AppTab? {
        #if DEBUG
        switch defaults.string(forKey: "screenTab") {
        case "folio": .folio
        case "herbarium": .herbarium
        case "hussey": .hussey
        default: nil
        }
        #else
        nil
        #endif
    }

    static var page: Int? { intValue("screenPage") }
    /// 2 opens the Second Series in the folio and herbarium.
    static var volume: Int? { intValue("screenVolume") }
    static var sheetPlate: Int? { intValue("screenSheet") }
    static var expandLabel: Bool { flag("screenExpand") }
    static var contents: Bool { flag("screenContents") }
    /// Expands the label 1.5 s after the sheet appears, to profile the animation.
    static var autoExpand: Bool { flag("screenAutoExpand") }
    static var share: Bool { flag("screenShare") }
    /// Shows the first-launch safety notice even if it was dismissed before.
    static var notice: Bool { flag("screenNotice") }
    /// Opens the sheet zoomed in, to check that the toolbar stays above the plate.
    static var zoom: Bool { flag("screenZoom") }

    /// Screenshot and test runs never ask for a rating, unless -screenReview YES is given.
    static var reviewAllowed: Bool { !skipCover || flag("screenReview") }

    private static func intValue(_ key: String) -> Int? {
        #if DEBUG
        let v = defaults.integer(forKey: key)
        return v > 0 ? v : nil
        #else
        return nil
        #endif
    }

    private static func flag(_ key: String) -> Bool {
        #if DEBUG
        defaults.bool(forKey: key)
        #else
        false
        #endif
    }
}
