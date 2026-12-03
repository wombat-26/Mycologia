import SwiftUI
import UIKit

enum Theme {
    /// Laid paper of the 1847 folio.
    static let paper = Color(light: 0xF3EAD6, dark: 0x241C15)
    static let paperDeep = Color(light: 0xE6D8BC, dark: 0x1A140F)
    static let ink = Color(light: 0x2B2118, dark: 0xEFE3CC)
    static let inkSoft = Color(light: 0x6B5A47, dark: 0xB9A88E)
    /// Carmine of the fly agaric on Plate I.
    static let carmine = Color(light: 0x9E2B25, dark: 0xE66B61)
    static let moss = Color(light: 0x4F6B3A, dark: 0x9DB884)
    static let gilt = Color(light: 0xA9842E, dark: 0xD9B865)
    static let walnut = Color(red: 0.11, green: 0.08, blue: 0.06)

    static func display(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    static func latin(_ size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .serif).italic()
    }
}

extension Color {
    /// Light/dark colour. The provider is nonisolated: SwiftUI resolves colours on its
    /// background render thread, and a main-actor closure there traps at runtime.
    nonisolated init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor(dynamicProvider: Color.provider(light: light, dark: dark)))
    }

    nonisolated private static func provider(light: UInt32, dark: UInt32) -> @Sendable (UITraitCollection) -> UIColor {
        { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1)
        }
    }
}

/// Small-caps label in the manner of the plate lettering, e.g. "PLATE XII".
struct Lettering: View {
    let text: String
    var size: CGFloat = 12
    var color: Color = Theme.inkSoft

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .medium, design: .serif))
            .textCase(.uppercase)
            .tracking(size * 0.22)
            .foregroundStyle(color)
    }
}
