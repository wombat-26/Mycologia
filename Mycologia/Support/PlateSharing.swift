import UIKit
import LinkPresentation

/// Shares a plate as the image plus the herbarium label as plain text.
enum PlateSharing {
    /// The label as plain text, in the app's language, with both common names.
    static func text(for plate: Plate) -> String {
        let de = Lang.isGerman
        var lines: [String] = []
        lines.append("\(plate.plateTitle) · \(plate.latin)")
        lines.append("\(de ? "Beschriftung der Tafel" : "Lettered on the plate"): \(plate.plate)")
        lines.append("English: \(plate.en)\(plate.enT ? " *" : "")")
        lines.append("Deutsch: \(plate.de)\(plate.deT ? " *" : "")")
        if let hussey = plate.hussey {
            lines.append("\(de ? "Husseys Name" : "Hussey's name"): \(hussey)")
        }
        let artist = plate.artistKind
        if artist == .unsigned {
            lines.append("\(de ? "Gezeichnet von" : "Drawn by"): \(artist.displayName)")
        } else {
            lines.append("\(de ? "Gezeichnet von" : "Drawn by"): \(artist.displayName) (\(artist.signature))")
        }
        lines.append("\(de ? "Gruppe" : "Group"): \(plate.groupKind.title)")
        if plate.caution { lines.append(de ? "⚠︎ Giftig" : "⚠︎ Poisonous") }

        lines.append("")
        lines.append(plate.note)

        if let quote = plate.quote {
            lines.append("")
            lines.append("“\(quote)”")
            lines.append("Anna Maria Hussey, \(plate.year)\(de ? " (englisches Original)" : "")")
        }
        if let id = plate.identificationNote {
            lines.append("")
            lines.append(id)
        }
        if plate.enT || plate.deT {
            lines.append(de
                ? "* Kein etablierter Trivialname; nach Husseys Namen oder dem Lateinischen übertragen."
                : "* No established common name; rendered from Hussey's name or the Latin.")
        }
        lines.append("")
        if plate.volume == 2 {
            lines.append(de
                ? "Anna Maria Hussey, Illustrations of British Mycology, zweite Folge (1855), Tafel \(plate.roman). Gemeinfrei."
                : "Anna Maria Hussey, Illustrations of British Mycology, second series (1855), plate \(plate.roman). Public domain.")
        } else {
            lines.append(de
                ? "Anna Maria Hussey, Illustrations of British Mycology, erste Folge (1847), Tafel \(plate.roman). Gemeinfrei."
                : "Anna Maria Hussey, Illustrations of British Mycology, first series (1847), plate \(plate.roman). Public domain.")
        }
        lines.append("\(de ? "Quelle" : "Source"): \(plate.sourceName), \(plate.sourceURL.absoluteString)")
        return lines.joined(separator: "\n")
    }

    /// A copy of the plate with a descriptive file name, e.g. "Plate XXV - Suillus grevillei.jpg".
    static func imageFile(for plate: Plate) -> URL? {
        guard let source = PlateImages.url(for: plate.key, variant: .full) else { return nil }
        let name = "\(Lang.isGerman ? "Tafel" : "Plate") \(plate.roman) - \(plate.latin)"
            .replacingOccurrences(of: "/", with: "-")
        let target = FileManager.default.temporaryDirectory.appendingPathComponent(name).appendingPathExtension("jpg")
        try? FileManager.default.removeItem(at: target)
        do {
            try FileManager.default.copyItem(at: source, to: target)
            return target
        } catch {
            return source
        }
    }

    /// Presents the share sheet with image and text. `anchor` is the button's frame in window
    /// coordinates, used for the popover on iPad.
    static func present(_ plate: Plate, anchor: CGRect) {
        var items: [Any] = []
        if let file = imageFile(for: plate) { items.append(file) }
        items.append(TextItem(plate: plate, text: text(for: plate)))

        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        guard let presenter = topViewController() else { return }
        if let popover = controller.popoverPresentationController {
            popover.sourceView = presenter.view
            popover.sourceRect = anchor == .zero
                ? CGRect(x: presenter.view.bounds.maxX - 40, y: 60, width: 1, height: 1)
                : presenter.view.convert(anchor, from: nil)
        }
        presenter.present(controller, animated: true)
    }

    private static func topViewController() -> UIViewController? {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
        var top = scene?.keyWindow?.rootViewController
        while let next = top?.presentedViewController { top = next }
        return top
    }

    /// Text item that also supplies a subject (Mail) and a title for the share sheet preview.
    final class TextItem: NSObject, UIActivityItemSource {
        let subject: String
        let text: String
        let thumbnail: URL?

        init(plate: Plate, text: String) {
            subject = "\(plate.latin) · \(Lang.isGerman ? plate.de : plate.en)"
            self.text = text
            thumbnail = PlateImages.url(for: plate.key, variant: .thumb)
        }

        func activityViewControllerPlaceholderItem(_ controller: UIActivityViewController) -> Any { text }

        func activityViewController(_ controller: UIActivityViewController,
                                    itemForActivityType activityType: UIActivity.ActivityType?) -> Any? { text }

        func activityViewController(_ controller: UIActivityViewController,
                                    subjectForActivityType activityType: UIActivity.ActivityType?) -> String { subject }

        func activityViewControllerLinkMetadata(_ controller: UIActivityViewController) -> LPLinkMetadata? {
            let metadata = LPLinkMetadata()
            metadata.title = subject
            if let thumbnail {
                metadata.imageProvider = NSItemProvider(contentsOf: thumbnail)
                metadata.iconProvider = metadata.imageProvider
            }
            return metadata
        }
    }
}
