# Writes App Store Connect metadata for Mycologia (fastlane "deliver" layout) and checks Apple's limits.
import os
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "metadata")
REPO = "https://github.com/wombat-26/Mycologia"

GB = dict(
name="Mycologia: Vintage Mushrooms",
subtitle="Victorian Fungi Illustrations",
promotional_text="All 140 hand-coloured plates from Anna Maria Hussey's Illustrations of British Mycology (1847–1855), with today's Latin names and English and German common names.",
keywords="mycology,fungus,toadstool,botanical,plates,Hussey,natural,history,art,book,lithograph,herbarium",
description="""Mycologia brings back one of the most beautiful books ever made about fungi: Illustrations of British Mycology by Anna Maria Hussey, published in London between 1847 and 1855.

Hussey and her sister Frances Reed drew and hand-coloured every plate themselves, at a time when women were expected to paint roses rather than toadstools. Their lithographs show fungi as they found them in the woods and pastures of Kent: with moss, rot, beech-mast and the occasional slug.

THE FOLIO
Leaf through all 90 plates of the First Series (1847) and the 50 plates of the Second Series (1855), published after Hussey's death. Every page turns like real paper, on aged leaves with their own foxing and stains.

EVERY PLATE, NAMED
Each enlarged plate shows the name lettered on the stone, the Latin name in use today, and the English and German common names. Notes on every species, quotations from Hussey's witty text, and who drew the plate: A.M.H. for Anna Maria Hussey, F.R. for Frances Reed, and one plate by the mycologist Miles Joseph Berkeley.

THE HERBARIUM
Search all plates by Latin, English or German name. Filter by series, by group (gilled mushrooms, boletes, puffballs, cups and morels, brackets and more) or by the sister who drew them. Keep favourites in your own field journal.

MRS HUSSEY
The life of a rector's wife who corresponded with the leading mycologist of her day, raised the money for her book by subscription, with Charles Darwin among the subscribers, and stands among the first women in Britain to study fungi in earnest. With a timeline, her own words and the species named in honour of the sisters.

DETAILS
• Zoom into every plate to see the lithographer's line
• Share a plate as an image together with its full label
• Plates of poisonous species are clearly marked
• Made for iPhone and iPad, with layouts for wide and foldable screens
• Works entirely offline: no account, no tracking, no advertising
• English and German

SOURCES
The plates are in the public domain. The First Series comes from Artvee, the Second Series from the Biodiversity Heritage Library (New York Botanical Garden), and every plate links to its source.

NOT A FIELD GUIDE
Mycologia presents a book from the 1840s. Some fungi then thought edible are now known to be poisonous, and many names have changed. Never identify or eat a wild mushroom on the strength of this app.""",
)

US = dict(GB)
US.update(
promotional_text="All 140 hand-colored plates from Anna Maria Hussey's Illustrations of British Mycology (1847–1855), with today's Latin names and English and German common names.",
keywords="mycology,fungus,toadstool,botanical,plates,Hussey,natural,history,art,book,lithograph,herbarium",
)
US["description"] = (GB["description"]
    .replace("hand-coloured", "hand-colored")
    .replace("favourites", "favorites")
    .replace("honour", "honor"))

DE = dict(
name="Mycologia: Historische Pilze",
subtitle="Husseys Pilztafeln 1847 – 1855",
promotional_text="Alle 140 handkolorierten Tafeln aus Anna Maria Husseys Illustrations of British Mycology (1847–1855), mit heutigen lateinischen, deutschen und englischen Namen.",
keywords="Pilz,Pilzbuch,Schwammerl,Botanik,Illustration,Hussey,Naturkunde,Natur,Herbarium,Kunst,Mykologie",
description="""Mycologia bringt eines der schönsten Pilzbücher zurück, die je gedruckt wurden: Illustrations of British Mycology von Anna Maria Hussey, erschienen in London zwischen 1847 und 1855.

Hussey und ihre Schwester Frances Reed zeichneten und kolorierten jede Tafel selbst, zu einer Zeit, in der man von Damen Rosen erwartete und keine Schwämme. Ihre Lithografien zeigen die Pilze so, wie sie sie in den Wäldern und Weiden von Kent fanden: mit Moos, Fäulnis, Bucheckern und gelegentlich einer Schnecke.

DAS FOLIO
Blättern Sie durch alle 90 Tafeln der ersten Serie (1847) und die 50 Tafeln der zweiten Serie (1855), die nach Husseys Tod erschien. Jede Seite wendet sich wie echtes Papier, auf gealterten Blättern mit eigenen Stockflecken.

JEDE TAFEL MIT NAMEN
Jede vergrößerte Tafel zeigt den Namen, wie er auf dem Stein steht, den heute gültigen lateinischen Namen sowie den deutschen und den englischen Namen. Dazu Notizen zu jeder Art, Zitate aus Husseys geistreichem Text und wer die Tafel gezeichnet hat: A.M.H. für Anna Maria Hussey, F.R. für Frances Reed und eine Tafel vom Mykologen Miles Joseph Berkeley.

DAS HERBARIUM
Suchen Sie alle Tafeln nach lateinischem, deutschem oder englischem Namen. Filtern Sie nach Serie, nach Gruppe (Blätterpilze, Röhrlinge, Bauchpilze, Becherlinge und Morcheln, Porlinge und mehr) oder nach der Schwester, die sie gezeichnet hat. Lieblingstafeln kommen in Ihr eigenes Feldbuch.

MRS HUSSEY
Das Leben einer Pfarrersfrau, die mit dem führenden Mykologen ihrer Zeit korrespondierte, das Geld für ihr Buch über Subskriptionen aufbrachte, darunter von Charles Darwin, und zu den ersten Frauen in Britannien gehört, die Pilze ernsthaft erforschten. Mit Zeitleiste, ihren eigenen Worten und den Arten, die zu Ehren der Schwestern benannt wurden.

AUSSERDEM
• In jede Tafel hineinzoomen bis zum Strich des Lithografen
• Tafeln als Bild mit vollständiger Beschriftung teilen
• Giftige Arten sind deutlich gekennzeichnet
• Für iPhone und iPad, mit eigenen Ansichten für breite und faltbare Bildschirme
• Funktioniert vollständig offline: kein Konto, kein Tracking, keine Werbung
• Deutsch und Englisch

QUELLEN
Die Tafeln sind gemeinfrei. Die erste Serie stammt von Artvee, die zweite aus der Biodiversity Heritage Library (New York Botanical Garden); jede Tafel verlinkt auf ihre Quelle.

KEIN PILZFÜHRER
Mycologia zeigt ein Buch aus den 1840er-Jahren. Manche Pilze, die damals als essbar galten, sind heute als giftig bekannt, und viele Namen haben sich geändert. Bestimmen oder essen Sie niemals einen Wildpilz auf Grundlage dieser App.""",
)

COMMON = dict(support_url=REPO + "/issues", marketing_url=REPO,
              privacy_url=REPO + "/blob/main/PRIVACY.md")
# "What's New" for the version named in the Deliverfile.
EN_NEWS = """The herbarium now searches both volumes of the book at once. Results are grouped by series, 1847 and 1855, and you can still limit the view to one of them.

On wide screens, the label beside a plate has more room for its text."""
GB["release_notes"] = US["release_notes"] = EN_NEWS
DE["release_notes"] = """Das Herbarium durchsucht jetzt beide Bände des Buches zugleich. Die Treffer sind nach Serie geordnet, 1847 und 1855, und lassen sich weiterhin auf eine davon beschränken.

Auf breiten Bildschirmen hat das Etikett neben der Tafel mehr Platz für seinen Text."""
LIMITS = dict(name=30, subtitle=30, promotional_text=170, keywords=100, description=4000, release_notes=4000)

ok = True
for loc, d in (("en-GB", GB), ("en-US", US), ("de-DE", DE)):
    os.makedirs(os.path.join(ROOT, loc), exist_ok=True)
    for k, v in {**d, **COMMON}.items():
        open(os.path.join(ROOT, loc, k + ".txt"), "w", encoding="utf-8").write(v + "\n")
        if k in LIMITS:
            n = len(v.encode("utf-8")) if k == "keywords" else len(v)
            flag = "OK " if n <= LIMITS[k] else "TOO LONG"
            ok &= n <= LIMITS[k]
            print(f"{loc:6} {k:17} {n:5}/{LIMITS[k]:<5} {flag}")
for k, v in dict(copyright="2026 Matthias Eckardt", primary_category="REFERENCE",
                 secondary_category="BOOKS").items():
    open(os.path.join(ROOT, k + ".txt"), "w").write(v + "\n")
print("ALL OK" if ok else "FIX LIMITS")
