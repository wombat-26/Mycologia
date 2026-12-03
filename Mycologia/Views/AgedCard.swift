import SwiftUI

/// An old, handled paper card: stains, creases, worn edges and dog-eared corners.
/// Every plate gets its own, reproducible pattern (seeded by the plate number).
struct AgedCardBackground: View {
    let look: AgedLook
    /// Strength of stains, creases and worn edges (0.4 = 60 % transparent).
    var dirt: Double = 0.4

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let shape = AgedCardShape(ears: look.ears, radius: look.radius)
            ZStack(alignment: .topLeading) {
                // Shadow from a plain shape, so the textured layers stay cheap to animate.
                shape
                    .fill(Theme.paper)
                    .shadow(color: .black.opacity(0.35), radius: 14, y: 6)

                textures(width: w, height: h)
                    .frame(width: w, height: h)
                    .drawingGroup()
                    .clipShape(shape)

                ForEach(look.ears) { ear in
                    DogEarFlap(corner: ear.corner, size: ear.size, in: geo.size)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func textures(width w: CGFloat, height h: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            PaperBackground(strength: 0.55)

            ForEach(look.stains) { stain in
                Image(stain.name)
                    .resizable()
                    .frame(width: w * stain.diameter, height: w * stain.diameter)
                    .rotationEffect(.degrees(stain.rotation))
                    .position(x: w * stain.x, y: look.depth * stain.y)
                    .opacity(stain.opacity * dirt)
                    .blendMode(.multiply)
            }

            ForEach(look.creases) { crease in
                Image(crease.name)
                    .resizable()
                    .frame(width: (crease.vertical ? h : w) * 1.4, height: look.creaseThickness)
                    .rotationEffect(.degrees(crease.angle + (crease.vertical ? 90 : 0)))
                    .position(x: crease.vertical ? w * crease.offset : w / 2,
                              y: crease.vertical ? h / 2 : min(h - 20, look.depth * crease.offset))
                    .opacity(crease.opacity * dirt)
            }

            Image("EdgeWear")
                .resizable()
                .opacity(look.edgeOpacity * dirt)
                .blendMode(.multiply)
        }
    }
}

// MARK: - Random but stable look

nonisolated enum CardCorner: CaseIterable, Sendable { case topLeading, topTrailing, bottomLeading, bottomTrailing }

struct AgedLook {
    struct Stain: Identifiable { let id: Int; let name: String; let x, y, diameter, rotation, opacity: Double }
    struct Crease: Identifiable { let id: Int; let name: String; let vertical: Bool; let offset, angle, opacity: Double }
    struct Ear: Identifiable { var id: CardCorner { corner }; let corner: CardCorner; let size: CGFloat }

    let stains: [Stain]
    let creases: [Crease]
    let ears: [Ear]
    let edgeOpacity: Double
    let radius: CGFloat = 5
    /// Stains are placed in points down the card, so an expanding card reveals more of them
    /// instead of stretching them.
    let depth: CGFloat = 520
    let creaseThickness: CGFloat = 26

    init(seed: Int) {
        var g = SeededGenerator(seed: UInt64(seed) &* 2_654_435_761 &+ 17)
        edgeOpacity = .random(in: 0.4...0.8, using: &g)

        stains = (0..<Int.random(in: 1...3, using: &g)).map { i in
            Stain(id: i,
                  name: "Stain\(Int.random(in: 1...6, using: &g))",
                  x: .random(in: 0.05...0.95, using: &g),
                  y: .random(in: 0.05...0.95, using: &g),
                  diameter: .random(in: 0.25...0.7, using: &g),
                  rotation: .random(in: 0...360, using: &g),
                  opacity: .random(in: 0.45...0.95, using: &g))
        }

        creases = (0..<Int.random(in: 0...2, using: &g)).map { i in
            Crease(id: i,
                   name: "Crease\(Int.random(in: 1...2, using: &g))",
                   vertical: Bool.random(using: &g),
                   offset: .random(in: 0.25...0.75, using: &g),
                   angle: .random(in: -5...5, using: &g),
                   opacity: .random(in: 0.55...0.95, using: &g))
        }

        var ears: [Ear] = []
        for corner in CardCorner.allCases where Double.random(in: 0...1, using: &g) < 0.33 {
            ears.append(Ear(corner: corner, size: .random(in: 18...30, using: &g)))
        }
        self.ears = ears
    }

    private func ear(_ corner: CardCorner) -> CGFloat { ears.first { $0.corner == corner }?.size ?? 0 }

    /// Content insets that keep every letter clear of the folded corners:
    /// a fold at the top pushes the first line down below the flap, one at the bottom lifts the last.
    func contentInsets(base: CGFloat = 16, sides: CGFloat = 22, gap: CGFloat = 8) -> EdgeInsets {
        EdgeInsets(top: max(base, max(ear(.topLeading), ear(.topTrailing)) + gap),
                   leading: sides,
                   bottom: max(base, max(ear(.bottomLeading), ear(.bottomTrailing)) + gap),
                   trailing: sides)
    }
}

// MARK: - Shapes

/// Rectangle with slightly rounded corners, cut diagonally where a corner is dog-eared.
nonisolated struct AgedCardShape: Shape {
    let tl: CGFloat, tr: CGFloat, bl: CGFloat, br: CGFloat
    let radius: CGFloat

    init(ears: [AgedLook.Ear], radius: CGFloat) {
        func ear(_ c: CardCorner) -> CGFloat { ears.first { $0.corner == c }?.size ?? 0 }
        tl = ear(.topLeading); tr = ear(.topTrailing); bl = ear(.bottomLeading); br = ear(.bottomTrailing)
        self.radius = radius
    }

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let r = radius
        p.move(to: CGPoint(x: rect.minX + max(tl, r), y: rect.minY))
        if tr > 0 {
            p.addLine(to: CGPoint(x: rect.maxX - tr, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + tr))
        } else {
            p.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
            p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + r), control: CGPoint(x: rect.maxX, y: rect.minY))
        }
        if br > 0 {
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - br))
            p.addLine(to: CGPoint(x: rect.maxX - br, y: rect.maxY))
        } else {
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
            p.addQuadCurve(to: CGPoint(x: rect.maxX - r, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
        }
        if bl > 0 {
            p.addLine(to: CGPoint(x: rect.minX + bl, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - bl))
        } else {
            p.addLine(to: CGPoint(x: rect.minX + r, y: rect.maxY))
            p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - r), control: CGPoint(x: rect.minX, y: rect.maxY))
        }
        if tl > 0 {
            p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + tl))
            p.addLine(to: CGPoint(x: rect.minX + tl, y: rect.minY))
        } else {
            p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
            p.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.minY))
        }
        p.closeSubpath()
        return p
    }
}

/// The folded-over corner: the cut-off triangle mirrored across the fold, showing the back of the paper.
struct DogEarFlap: View {
    let corner: CardCorner
    let size: CGFloat
    let container: CGSize

    init(corner: CardCorner, size: CGFloat, in container: CGSize) {
        self.corner = corner; self.size = size; self.container = container
    }

    var body: some View {
        let s = size, w = container.width, h = container.height
        let (a, b, tip): (CGPoint, CGPoint, CGPoint) = {
            switch corner {
            case .topLeading: (CGPoint(x: s, y: 0), CGPoint(x: 0, y: s), CGPoint(x: s, y: s))
            case .topTrailing: (CGPoint(x: w - s, y: 0), CGPoint(x: w, y: s), CGPoint(x: w - s, y: s))
            case .bottomLeading: (CGPoint(x: 0, y: h - s), CGPoint(x: s, y: h), CGPoint(x: s, y: h - s))
            case .bottomTrailing: (CGPoint(x: w, y: h - s), CGPoint(x: w - s, y: h), CGPoint(x: w - s, y: h - s))
            }
        }()
        let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
        let flap = Path { p in p.move(to: a); p.addLine(to: b); p.addLine(to: tip); p.closeSubpath() }
        ZStack {
            flap.fill(LinearGradient(colors: [Theme.paperDeep, Theme.paper],
                                     startPoint: UnitPoint(x: mid.x / max(w, 1), y: mid.y / max(h, 1)),
                                     endPoint: UnitPoint(x: tip.x / max(w, 1), y: tip.y / max(h, 1))))
                .shadow(color: .black.opacity(0.28), radius: 2.5,
                        x: tip.x > mid.x ? 1.5 : -1.5, y: tip.y > mid.y ? 1.5 : -1.5)
            Path { p in p.move(to: a); p.addLine(to: b) }
                .stroke(Theme.inkSoft.opacity(0.35), lineWidth: 0.6)
        }
        .frame(width: w, height: h, alignment: .topLeading)
        .allowsHitTesting(false)
    }
}
