# Builds Mycologia/Resources/Localizable.xcstrings (EN source, DE translation)
# and reports any literal UI string in the Swift sources that has no entry.
import json, os, re, glob
root = os.path.expanduser('~/BritishMycology/Mycologia')
DE = {
 "In the field journal": "Im Feldbuch",
 "A book from 1847": "Ein Buch von 1847",
 "The plates and texts date from 1847 to 1855. Some fungi then thought edible are now known to be poisonous, and many names have changed. This app is not a field guide: never identify or eat a mushroom on the strength of it.":
   "Tafeln und Texte stammen aus den Jahren 1847 bis 1855. Manche Pilze, die damals als essbar galten, sind heute als giftig bekannt, und viele Namen haben sich geändert. Die App ist kein Pilzführer: Bestimmen oder essen Sie keinen Pilz auf ihrer Grundlage.",
 "Understood": "Verstanden",
 "Mycologia presents the ninety hand-coloured plates of the first series of Illustrations of British Mycology (1847) by Anna Maria Hussey and her sister Frances Reed, and, as a separate volume, the fifty plates of the second series, published in 1855 after her death.":
   "Mycologia zeigt die neunzig handkolorierten Tafeln der ersten Serie der Illustrations of British Mycology (1847) von Anna Maria Hussey und ihrer Schwester Frances Reed und, als eigenen Band, die fünfzig Tafeln der zweiten Serie, die 1855 nach ihrem Tod erschien.",
 "The plates are in the public domain. The scans of the first series come from Artvee; where the lettering at the foot of a plate is cut off, the name is taken from Hussey's own text. The second series comes from the Biodiversity Heritage Library; every plate links to its page there.":
   "Die Tafeln sind gemeinfrei. Die Scans der ersten Serie stammen von Artvee; wo die Beschriftung am Fuß einer Tafel abgeschnitten ist, stammt der Name aus Husseys eigenem Text. Die zweite Serie stammt aus der Biodiversity Heritage Library; jede Tafel verlinkt auf ihre Seite dort.",
 "Second Series · Plate %@": "Zweite Serie · Tafel %@",
 "First Series · 1847 · 90 plates": "Erste Serie · 1847 · 90 Tafeln",
 "Second Series · 1855 · 50 plates": "Zweite Serie · 1855 · 50 Tafeln",
 "First Series · 1847": "Erste Serie · 1847",
 "Second Series · 1855": "Zweite Serie · 1855",
 "Series": "Serie",
 "Choose series": "Serie wählen",
 "Source": "Quelle",
 "Opens the source in the browser": "Öffnet die Quelle im Browser",
 "Illustrations of British Mycology, Second Series (1855), plate %@. %@. Public domain.":
   "Illustrations of British Mycology, zweite Serie (1855), Tafel %@. %@. Gemeinfrei.",
 "Illustrations of British Mycology, First Series (1847), plate %@. Scan: %@. Public domain.":
   "Illustrations of British Mycology, erste Serie (1847), Tafel %@. Scan: %@. Gemeinfrei.",
 "Latin, English or German name": "Latein, Englisch, Deutsch",
 "Folio": "Folio",
 "Herbarium": "Herbarium",
 "Mrs Hussey": "Mrs Hussey",
 "Illustrations of": "Illustrations of",
 "British Mycology": "British Mycology",
 "Containing figures and descriptions of the funguses of interest and novelty indigenous to Britain":
   "Mit Abbildungen und Beschreibungen der bemerkenswerten und neuen Pilze, die in Britannien heimisch sind",
 "Open the folio": "Folio aufschlagen",
 "Contents": "Inhalt",
 "Enlarge sheet": "Tafel vergrößern",
 "Opens the enlarged sheet": "Öffnet die vergrößerte Tafel",
 "Plate %@": "Tafel %@",
 "Close": "Schließen",
 "Previous plate": "Vorherige Tafel",
 "Next plate": "Nächste Tafel",
 "Remove from field journal": "Aus dem Feldbuch entfernen",
 "Add to field journal": "Ins Feldbuch aufnehmen",
 "Share": "Teilen",
 "Hussey's name": "Husseys Name",
 "Drawn by": "Gezeichnet von",
 "Signature": "Signatur",
 "Group": "Gruppe",
 "* No established common name; rendered from Hussey's name or the Latin.":
   "* Kein etablierter Trivialname; nach Husseys Namen oder dem Lateinischen übertragen.",
 "Less": "Weniger",
 "About this plate": "Zu dieser Tafel",
 "No specimens": "Keine Belege",
 "Try another name or remove a filter.": "Versuchen Sie einen anderen Namen oder entfernen Sie einen Filter.",
 "About this app": "Über diese App",
 "App by Matthias Eckardt": "App von Matthias Eckardt",
 "Opens the author's website in the browser": "Öffnet die Website des Autors im Browser",
 "Version %@": "Version %@",
 "Rate Mycologia in the App Store": "Mycologia im App Store bewerten",
 "All groups": "Alle Gruppen",
 "Both sisters": "Beide Schwestern",
 "Both series": "Beide Serien",
 "Show %lld more from the other series": "%lld weitere aus der anderen Serie zeigen",
 "Field journal": "Feldbuch",
 "Poisonous": "Giftig",
 "Rendered from Hussey's name": "Nach Husseys Namen übertragen",
 "née Reed · 1805–1853": "geb. Reed · 1805–1853",
 "Portraits in their own hand": "Porträts von eigener Hand",
 "Life": "Leben",
 "Today": "Heute",
 "In her own words": "In ihren eigenen Worten",
 "Named in their honour": "Ihnen zu Ehren benannt",
 "Sources": "Quellen",
 "Show in herbarium": "Im Herbarium zeigen",
 "About": "Über",
 "Not a field guide. Never eat a wild mushroom on the strength of a picture or of this app. Nineteenth-century advice on edibility is often wrong.":
   "Kein Bestimmungsbuch. Essen Sie niemals einen Wildpilz aufgrund eines Bildes oder dieser App. Angaben des 19. Jahrhunderts zur Essbarkeit sind oft falsch.",
 "Every enlarged sheet shows the name lettered on the plate, the Latin name used today, and the English and German common names. An asterisk marks names rendered from Hussey's where no established common name exists.":
   "Jede vergrößerte Tafel zeigt den auf der Tafel gedruckten Namen, den heute gültigen lateinischen Namen sowie den englischen und den deutschen Namen. Ein Sternchen kennzeichnet Namen, die mangels etablierter Bezeichnung nach Husseys Namen übertragen wurden.",
}
PLURALS = {"%lld plates": (("%lld plate", "%lld plates"), ("%lld Tafel", "%lld Tafeln"))}

def unit(v): return {"stringUnit": {"state": "translated", "value": v}}
strings = {}
for k, v in DE.items():
    strings[k] = {"localizations": {"de": unit(v)}}
for k, ((en1, enN), (de1, deN)) in PLURALS.items():
    strings[k] = {"localizations": {
        "en": {"variations": {"plural": {"one": unit(en1), "other": unit(enN)}}},
        "de": {"variations": {"plural": {"one": unit(de1), "other": unit(deN)}}}}}
# Write the catalog exactly as Xcode does, so building in Xcode leaves the file unchanged:
# two-space indent, " : " after keys, string keys in Foundation's localizedCompare order
# (done by Tools/sort_keys.swift), other keys alphabetically, no trailing newline.
import subprocess
def xcode_sort(keys):
    swift = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'sort_keys.swift')
    out = subprocess.run(['swift', swift], input="\n".join(keys) + "\n",
                         capture_output=True, text=True, check=True).stdout
    order = out.split("\n")[:len(keys)]
    assert sorted(order) == sorted(keys), "key round trip failed"
    return order

def dump(v, level, top_order=None):
    pad = "  " * level
    if isinstance(v, dict):
        if not v: return "{\n\n" + pad + "}"
        keys = top_order if top_order is not None else sorted(v)
        items = [pad + "  " + json.dumps(k, ensure_ascii=False) + " : " + dump(v[k], level + 1) for k in keys]
        return "{\n" + ",\n".join(items) + "\n" + pad + "}"
    return json.dumps(v, ensure_ascii=False)

body = dump(strings, 1, top_order=xcode_sort(list(strings)))
text = ('{\n  "sourceLanguage" : "en",\n  "strings" : ' + body + ',\n  "version" : "1.0"\n}')
out = os.path.join(root, 'Resources', 'Localizable.xcstrings')
open(out, 'w', encoding='utf-8').write(text)

# Check sources for literal keys
pat = re.compile(r'(?:Text|Label|Button|Tab|ContentUnavailableView|String\(localized:|fact)\(\s*"((?:[^"\\]|\\.)*)"')
tern = re.compile(r'\?\s*"((?:[^"\\]|\\.)*)"\s*:\s*"((?:[^"\\]|\\.)*)"')
missing = set()
for f in glob.glob(root + '/**/*.swift', recursive=True):
    src = open(f, encoding='utf-8').read()
    found = pat.findall(src) + [x for pair in tern.findall(src) for x in pair]
    for key in found:
        key = re.sub(r'\\\([^)]*\)', '%@', key)
        if key.startswith('%@ plates'): key = '%lld plates'
        if key not in strings and key not in ('',) and not key.startswith('systemImage'):
            missing.add((os.path.basename(f), key))
for m in sorted(missing): print('MISSING', m)
print('catalog entries:', len(strings))
