import SwiftUI
import UIKit

@main
struct MycologiaApp: App {
    @State private var store = PlateStore()
    @State private var motion = TiltMotion()
    @State private var reviewReminder = ReviewReminder()

    init() {
        // Serif titles in ink, in keeping with the 1847 lettering.
        let ink = UIColor(Theme.ink)
        func serif(_ style: UIFont.TextStyle, _ weight: UIFont.Weight) -> UIFont {
            let base = UIFont.preferredFont(forTextStyle: style)
            let system = UIFont.systemFont(ofSize: base.pointSize, weight: weight)
            let descriptor = system.fontDescriptor.withDesign(.serif) ?? system.fontDescriptor
            return UIFont(descriptor: descriptor, size: base.pointSize)
        }
        let bar = UINavigationBar.appearance()
        bar.largeTitleTextAttributes = [.font: serif(.largeTitle, .regular), .foregroundColor: ink]
        bar.titleTextAttributes = [.font: serif(.headline, .semibold), .foregroundColor: ink]
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(motion)
                .environment(reviewReminder)
                // The parchment look is the design; the app stays light in system dark mode.
                .preferredColorScheme(.light)
        }
    }
}
