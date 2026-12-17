import SwiftUI

/// Laid-paper background: a tiled texture multiplied over the paper colour, with a soft vignette.
/// With a `seed` (a folio leaf), the texture is shifted and mirrored and the leaf gets its own
/// foxing spots, so no two leaves are stained in the same places.
struct PaperBackground: View {
    var strength: Double = 1
    var seed: Int? = nil
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            Theme.paper
            texture
                .blendMode(scheme == .dark ? .softLight : .multiply)
                .opacity((scheme == .dark ? 0.35 : 0.9) * strength)
            if let seed {
                Foxing(seed: seed)
                    .opacity(strength)
            }
            RadialGradient(colors: [.clear, Theme.paperDeep.opacity(0.55 * strength)],
                           center: .center, startRadius: 120, endRadius: 720)
                .blendMode(.multiply)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    @ViewBuilder private var texture: some View {
        if let seed {
            // One untiled texture, larger than the leaf, shifted and mirrored per leaf:
            // no seams, and the fibres and spots fall differently on every page.
            var g = SeededGenerator(seed: UInt64(seed) &+ 7919)
            let fx = CGFloat.random(in: 0...1, using: &g)
            let fy = CGFloat.random(in: 0...1, using: &g)
            let flipX: CGFloat = Bool.random(using: &g) ? -1 : 1
            let flipY: CGFloat = Bool.random(using: &g) ? -1 : 1
            GeometryReader { geo in
                let side = max(geo.size.width, geo.size.height) * 1.35
                Image("PaperTexture")
                    .resizable()
                    .frame(width: side, height: side)
                    .scaleEffect(x: flipX, y: flipY)
                    .offset(x: -(side - geo.size.width) * fx, y: -(side - geo.size.height) * fy)
            }
            .clipped()
        } else {
            Image("PaperTexture")
                .resizable(resizingMode: .tile)
        }
    }
}

/// Foxing: a few brown age spots, scattered differently on every leaf.
private struct Foxing: View {
    let seed: Int

    private struct Spot: Identifiable {
        let id: Int
        let name: String
        let x, y, size, rotation, opacity: Double
    }

    private var spots: [Spot] {
        var g = SeededGenerator(seed: UInt64(seed) &* 31 &+ 101)
        let count = Int.random(in: 2...6, using: &g)
        return (0..<count).map { i in
            // Mostly small foxing, now and then a larger, fainter tide mark.
            let large = Double.random(in: 0...1, using: &g) < 0.25
            return Spot(id: i,
                        name: "Stain\(Int.random(in: 1...6, using: &g))",
                        x: .random(in: 0.04...0.96, using: &g),
                        y: .random(in: 0.04...0.96, using: &g),
                        size: large ? .random(in: 90...170, using: &g) : .random(in: 14...60, using: &g),
                        rotation: .random(in: 0..<360, using: &g),
                        opacity: large ? .random(in: 0.06...0.12, using: &g) : .random(in: 0.10...0.24, using: &g))
        }
    }

    var body: some View {
        GeometryReader { geo in
            ForEach(spots) { spot in
                Image(spot.name)
                    .resizable()
                    .frame(width: spot.size, height: spot.size)
                    .rotationEffect(.degrees(spot.rotation))
                    .position(x: geo.size.width * spot.x, y: geo.size.height * spot.y)
                    .opacity(spot.opacity)
                    .blendMode(.multiply)
            }
        }
        .drawingGroup()
        .allowsHitTesting(false)
    }
}

/// Keeps a top toolbar clear of rounded display corners. Where the status bar sits at the side
/// (iPhone Duo) the top safe area is zero, so the buttons would run into the corner curve.
struct CornerClearance: ViewModifier {
    @State private var safeTop: CGFloat = 50

    func body(content: Content) -> some View {
        let tight = safeTop < 20
        content
            .padding(.top, tight ? 16 : 0)
            .padding(.horizontal, tight ? 18 : 0)
            .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.top } action: { safeTop = $0 }
    }
}

extension View {
    func cornerClearance() -> some View { modifier(CornerClearance()) }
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
    /// Shows a bookmark when the plate is in the field journal.
    var favorite = false

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 4 : 8) {
            HStack(alignment: .firstTextBaseline) {
                Lettering(text: plate.plateTitle, size: 11)
                Spacer()
                if favorite {
                    Image(systemName: "bookmark.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.carmine)
                        .accessibilityLabel(Text("In the field journal"))
                        .transition(.scale.combined(with: .opacity))
                }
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
