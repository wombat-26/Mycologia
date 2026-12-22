import Foundation
import Observation

/// Decides when to ask iOS for Apple's own rating dialog.
///
/// The app cannot learn whether somebody has rated it, and iOS has the last word on showing the
/// dialog: at most three times a year, and never if the user has switched rating requests off.
/// So this only picks good moments: right after an enlarged plate is closed, never at launch.
/// First once several plates have been looked at (or on the third use), then on every third use.
@Observable
final class ReviewReminder {
    static let platesBeforeFirstRequest = 10
    static let usesBetweenRequests = 3
    static let daysBetweenRequests = 14.0
    /// Coming back after a longer break counts as a new use, a quick app switch does not.
    static let breakBetweenUses: TimeInterval = 30 * 60

    /// Goes up each time the dialog should be requested; RootView watches it.
    private(set) var requests = 0

    @ObservationIgnored private var platesSeen: Int
    @ObservationIgnored private var usesSinceRequest: Int
    @ObservationIgnored private var lastRequest: Date?
    @ObservationIgnored private var leftAt: Date?
    @ObservationIgnored private var inUse = false
    private let defaults = UserDefaults.standard

    init() {
        platesSeen = defaults.integer(forKey: "reviewPlatesSeen")
        usesSinceRequest = defaults.integer(forKey: "reviewUses")
        lastRequest = defaults.object(forKey: "reviewLastRequest") as? Date
    }

    func becameActive(now: Date = .now) {
        guard !inUse else { return }
        inUse = true
        if let leftAt, now.timeIntervalSince(leftAt) < Self.breakBetweenUses { return }
        usesSinceRequest += 1
        defaults.set(usesSinceRequest, forKey: "reviewUses")
    }

    func wentToBackground(now: Date = .now) {
        inUse = false
        leftAt = now
    }

    func plateOpened() {
        platesSeen += 1
        defaults.set(platesSeen, forKey: "reviewPlatesSeen")
    }

    func sheetClosed(now: Date = .now) {
        guard ScreenshotHooks.reviewAllowed, isDue(now: now) else { return }
        lastRequest = now
        usesSinceRequest = 0
        defaults.set(now, forKey: "reviewLastRequest")
        defaults.set(0, forKey: "reviewUses")
        requests += 1
    }

    private func isDue(now: Date) -> Bool {
        guard let lastRequest else {
            return platesSeen >= Self.platesBeforeFirstRequest || usesSinceRequest >= Self.usesBetweenRequests
        }
        return usesSinceRequest >= Self.usesBetweenRequests
            && now.timeIntervalSince(lastRequest) >= Self.daysBetweenRequests * 86_400
    }

    /// Opens the review form in the App Store, for the button on the "About" page.
    static let writeReviewURL = URL(string: "https://apps.apple.com/app/id6848523565?action=write-review")!
}
