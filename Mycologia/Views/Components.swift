import SwiftUI

/// Laid-paper background: a tiled texture multiplied over the paper colour, with a soft vignette.
struct PaperBackground: View {
    var strength: Double = 1
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            Theme.paper
            Image("PaperTexture")
                .resizable(resizingMode: .tile)
                .blendMode(scheme == .dark ? .softLight : .multiply)
                .opacity((scheme == .dark ? 0.35 : 0.9) * strength)
            RadialGradient(colors: [.clear, Theme.paperDeep.opacity(0.55 * strength)],
                           center: .center, startRadius: 120, endRadius: 720)
                .blendMode(.multiply)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// A warm lamp-light sheen that slides with the tilt of the device.
struct LampLight: View {
    let tilt: CGSize
    var body: some View {
        GeometryReader { geo in
            RadialGradient(colors: [Color(red: 1, green: 0.93, blue: 0.78).opacity(0.28), .clear],
                           center: UnitPoint(x: 0.5 - tilt.width * 0.6, y: 0.32 - tilt.height * 0.5),
                           startRadius: 0, endRadius: max(geo.size.width, geo.size.height) * 0.55)
                .blendMode(.softLight)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// A brass-rimmed Victorian hand lens drawn over magnified content.
struct HandLens<Content: View>: View {
    let center: CGPoint
    let radius: CGFloat
    let zoom: CGFloat
    let containerSize: CGSize
    @ViewBuilder var content: Content

    var body: some View {
        ZStack {
            content
                .scaleEffect(zoom, anchor: UnitPoint(x: center.x / max(containerSize.width, 1),
                                                     y: center.y / max(containerSize.height, 1)))
                .frame(width: containerSize.width, height: containerSize.height)
                .mask(
                    Circle()
                        .frame(width: radius * 2, height: radius * 2)
                        .position(center)
                )
            // Glass: inner shadow and glint.
            Circle()
                .fill(RadialGradient(colors: [.clear, .clear, .black.opacity(0.28)],
                                     center: .center, startRadius: 0, endRadius: radius))
                .frame(width: radius * 2, height: radius * 2)
                .position(center)
            Circle()
                .fill(RadialGradient(colors: [.white.opacity(0.45), .clear],
                                     center: .center, startRadius: 0, endRadius: radius * 0.35))
                .frame(width: radius * 0.7, height: radius * 0.7)
                .position(x: center.x - radius * 0.38, y: center.y - radius * 0.42)
            // Brass rim and handle.
            Circle()
                .strokeBorder(
                    AngularGradient(colors: [Theme.gilt, Color(red: 0.42, green: 0.30, blue: 0.12), Theme.gilt,
                                             Color(red: 0.95, green: 0.82, blue: 0.5), Theme.gilt],
                                    center: .center),
                    lineWidth: 7)
                .frame(width: radius * 2 + 7, height: radius * 2 + 7)
                .position(center)
                .shadow(color: .black.opacity(0.45), radius: 8, y: 4)
            Capsule()
                .fill(LinearGradient(colors: [Color(red: 0.36, green: 0.22, blue: 0.12), Color(red: 0.2, green: 0.12, blue: 0.07)],
                                     startPoint: .leading, endPoint: .trailing))
                .frame(width: 16, height: radius * 0.95)
                .rotationEffect(.degrees(-38))
                .position(x: center.x + radius * 0.98, y: center.y + radius * 1.18)
                .shadow(color: .black.opacity(0.4), radius: 4, y: 3)
        }
        .frame(width: containerSize.width, height: containerSize.height)
        .allowsHitTesting(false)
    }
}

/// Drifting spores in lamplight: a quiet particle field drawn with Canvas.
struct SporeField: View {
    var count = 70
    var color: Color = Theme.gilt

    private struct Spore {
        let x: Double, y: Double, r: Double, speed: Double, sway: Double, phase: Double
    }

    private let spores: [Spore]

    init(count: Int = 70, color: Color = Theme.gilt) {
        self.count = count
        self.color = color
        var gen = SeededGenerator(seed: 1847)
        spores = (0..<count).map { _ in
            Spore(x: .random(in: 0...1, using: &gen), y: .random(in: 0...1, using: &gen),
                  r: .random(in: 0.6...2.4, using: &gen), speed: .random(in: 0.004...0.018, using: &gen),
                  sway: .random(in: 4...18, using: &gen), phase: .random(in: 0...(2 * .pi), using: &gen))
        }
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                for spore in spores {
                    let y = (spore.y - t * spore.speed).truncatingRemainder(dividingBy: 1)
                    let yy = (y < 0 ? y + 1 : y) * (size.height + 20) - 10
                    let xx = spore.x * size.width + sin(t * 0.4 + spore.phase) * spore.sway
                    let flicker = 0.35 + 0.65 * (0.5 + 0.5 * sin(t * 1.3 + spore.phase * 3))
                    let rect = CGRect(x: xx, y: yy, width: spore.r * 2, height: spore.r * 2)
                    context.opacity = flicker * 0.8
                    context.fill(Path(ellipseIn: rect), with: .color(color))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed &* 0x9E3779B97F4A7C15 }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

struct CautionBadge: View {
    var body: some View {
        Label("Poisonous", systemImage: "exclamationmark.triangle.fill")
            .font(.system(size: 11, weight: .semibold, design: .serif))
            .textCase(.uppercase)
            .tracking(1.2)
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Theme.carmine, in: Capsule())
            .accessibilityLabel(Text("Poisonous"))
    }
}

/// The herbarium label: Latin, English and German names for a plate.
struct SpecimenLabel: View {
    let plate: Plate
    var compact = false

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 4 : 8) {
            HStack(alignment: .firstTextBaseline) {
                Lettering(text: plate.plateTitle, size: 11)
                Spacer()
                if plate.caution { CautionBadge() }
            }
            Text(plate.latin)
                .font(Theme.latin(compact ? 22 : 28))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(plate.plate)
                .font(Theme.latin(compact ? 13 : 14))
                .foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            Divider().overlay(Theme.inkSoft.opacity(0.4))
            NameRow(language: "English", name: plate.en, translated: plate.enT)
            NameRow(language: "Deutsch", name: plate.de, translated: plate.deT)
        }
    }
}

private struct NameRow: View {
    let language: String
    let name: String
    let translated: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(language)
                .font(.system(size: 11, weight: .medium, design: .serif))
                .textCase(.uppercase)
                .tracking(1.5)
                .foregroundStyle(Theme.inkSoft)
                .frame(width: 74, alignment: .leading)
            Text(name)
                .font(Theme.display(17))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            if translated {
                Text(verbatim: "*")
                    .font(Theme.display(13))
                    .foregroundStyle(Theme.carmine)
                    .accessibilityLabel(Text("Rendered from Hussey's name"))
            }
        }
    }
}

/// An oval cameo frame, used for the portrait slot and the two signatures.
struct Cameo<Content: View>: View {
    var size: CGSize = CGSize(width: 150, height: 190)
    @ViewBuilder var content: Content

    var body: some View {
        ZStack {
            Ellipse()
                .fill(Theme.paperDeep)
            Color.clear
                .overlay { content }
                .clipShape(Ellipse().inset(by: 9))
            Ellipse()
                .strokeBorder(
                    LinearGradient(colors: [Theme.gilt, Theme.gilt.opacity(0.45), Theme.gilt],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 6)
            Ellipse()
                .inset(by: 10)
                .strokeBorder(Theme.gilt.opacity(0.6), lineWidth: 1)
        }
        .frame(width: size.width, height: size.height)
        .shadow(color: .black.opacity(0.25), radius: 10, y: 6)
    }
}

/// Engraved monogram shown where no likeness survives.
struct Monogram: View {
    let letters: String
    var body: some View {
        ZStack {
            PaperBackground(strength: 0.6)
            Text(letters)
                .font(.system(size: 34, weight: .light, design: .serif).italic())
                .foregroundStyle(Theme.ink.opacity(0.75))
                .tracking(2)
        }
    }
}
