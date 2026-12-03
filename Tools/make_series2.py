# Generates Mycologia/Resources/plates2.json for the Second Series (1855, 50 plates).
# Source: Biodiversity Heritage Library, item 21722 ("ser.2 (1855)"),
# New York Botanical Garden, LuEsther T. Mertz Library. Not in copyright.
# Plate lettering, Hussey's English names and signatures were read from the scans
# (signatures: "A.M.H. del.", "F.R. del.", and "M.J.B. del." on Plate L).
# Fields as in make_plates.py, plus series (2) and bhl (BHL page ID of the plate).
import json, os

G_AGARIC, G_BOLETE, G_POLY, G_GASTER, G_ASCO, G_JELLY, G_CRUST, G_CLUB = (
    "agarics", "boletes", "polypores", "gasteroid", "ascomycetes", "jelly", "crusts", "clubs")

ROOT = os.path.join(os.path.dirname(__file__), "..", "Mycologia", "Resources")
BHL_FIRST_PAGE = 2893674          # Plate I; each plate is followed by three text pages
ASPECTS = json.load(open("/tmp/bm/s2/aspects.json")) if os.path.exists("/tmp/bm/s2/aspects.json") else {}

UNCERTAIN_EN = "Hussey's name has no secure modern equivalent; the plate is listed under her name."
UNCERTAIN_DE = "Für Husseys Namen gibt es keine gesicherte heutige Entsprechung; die Tafel steht unter ihrem Namen."

P = []
def add(n, plate, latin, en, de, hussey, artist, group, noteEN, noteDE, caution=False,
        enT=False, deT=False, idEN=None, idDE=None, quote=None):
    P.append(dict(n=n, plate=plate, latin=latin, en=en, de=de, enT=enT, deT=deT,
                  hussey=hussey, artist=artist, group=group, caution=caution,
                  noteEN=noteEN, noteDE=noteDE, idEN=idEN, idDE=idDE, quote=quote))

add(1, "Agaricus cyathiformis, Bulliard", "Pseudoclitocybe cyathiformis", "Goblet", "Kaffeebrauner Gabeltrichterling", "Cup-shaped Agaric", "FR", G_AGARIC,
    "A dark, dull-brown funnel of pastures and woodland grass. Hussey admitted it had little to recommend it and figured it because common species teach beginners more than rarities.",
    "Ein dunkler, mattbrauner Trichter auf Weiden und im Waldgras. Hussey räumte ein, dass er wenig Reiz hat, und bildete ihn ab, weil häufige Arten Anfänger mehr lehren als Raritäten.",
    quote="Inodorous, innocuous, insipid, insignificant if you please, it may be asked, why figure it?")
add(2, "Boletus elephantinus, Withering", "Boletus elephantinus", "Elephant bolete", "Elefanten-Röhrling", "Elephant Boletus", "AMH", G_BOLETE,
    "A massive, dead-white bolete with short yellow tubes. Withering named it for its thick, clumsy stem and heavy bulk.",
    "Ein massiger, kalkweißer Röhrling mit kurzen gelben Röhren. Withering benannte ihn nach seinem dicken, plumpen Stiel und seiner Schwere.",
    enT=True, deT=True, idEN=UNCERTAIN_EN, idDE=UNCERTAIN_DE)
add(3, "Lycogala epidendrum, Linnaeus", "Lycogala epidendrum", "Wolf's milk", "Blutmilchpilz", "Scarlet Lycogala", "FR", G_GASTER,
    "Not a fungus but a slime mould: pinkish-red cushions on rotten stumps that ooze a coral paste when pressed. Hussey explained the old name 'wolf's milk' with Macaulay's she-wolf of Rome.",
    "Kein Pilz, sondern ein Schleimpilz: rosarote Polster auf morschen Stümpfen, die auf Druck eine korallenrote Paste austreten lassen. Hussey erklärte den alten Namen ‚Wolfsmilch‘ mit Macaulays römischer Wölfin.",
    idEN="Slime moulds were classed with the puffballs in Hussey's day.",
    idDE="Schleimpilze wurden zu Husseys Zeit zu den Bauchpilzen gezählt.")
add(4, "Daedalea gibbosa, Persoon", "Trametes gibbosa", "Lumpy bracket", "Buckel-Tramete", "Gibbous Daedalea", "AMH", G_POLY,
    "A pale, humped bracket on beech stumps whose pores are drawn out into short slits. Its surface often turns green with algae.",
    "Ein heller, buckliger Konsolenpilz auf Buchenstümpfen, dessen Poren zu kurzen Schlitzen gestreckt sind. Die Oberfläche wird oft von Algen grün.")
add(5, "Agaricus acutesquamosus, Fries", "Echinoderma asperum", "Freckled dapperling", "Spitzschuppiger Stachelschirmling", None, "AMH", G_AGARIC,
    "A parasol-like mushroom of rich soil and leaf litter, its brown cap studded with pointed, pyramid-shaped scales.",
    "Ein schirmlingsartiger Pilz auf nährstoffreichem Boden und Laub; der braune Hut ist mit spitzen, pyramidenförmigen Schuppen besetzt.",
    caution=True)
add(6, "Auricularia mesenterica, Fries", "Auricularia mesenterica", "Tripe fungus", "Gezonter Ohrlappenpilz", None, "FR", G_JELLY,
    "Rubbery, hairy brackets on old elm and other stumps, zoned grey above and purplish and veined below. It swells in wet weather and shrivels when dry.",
    "Gummiartige, behaarte Konsolen an alten Ulmen- und anderen Stümpfen, oben grau gezont, unten violett und aderig. Bei Nässe quillt er auf, bei Trockenheit schrumpft er.")
add(7, "Peziza reticulata, Greville", "Disciotis venosa", "Bleach cup", "Aderbecherling", "Reticulated Peziza", "AMH", G_ASCO,
    "A large spring cup fungus with a brown, veined inner surface. Fresh specimens smell distinctly of chlorine bleach.",
    "Ein großer Frühjahrs-Becherling mit brauner, aderiger Innenseite. Frische Fruchtkörper riechen deutlich nach Chlor.")
add(8, "Agaricus stypticus, Bulliard", "Panellus stipticus", "Bitter oysterling", "Herber Zwergknäueling", "Styptic Agaric", "FR", G_AGARIC,
    "Small, kidney-shaped tiers on dead oak. The name refers to its astringent taste, once thought to staunch bleeding; some strains glow faintly in the dark.",
    "Kleine, nierenförmige Konsolen an totem Eichenholz. Der Name bezieht sich auf den zusammenziehenden Geschmack, dem man blutstillende Wirkung nachsagte; manche Stämme leuchten schwach im Dunkeln.")
add(9, "Agaricus nebularis, Batsch", "Clitocybe nebularis", "Clouded agaric", "Nebelkappe", "New-cheese Agaric", "AMH", G_AGARIC,
    "A stout grey funnel that forms large rings in autumn leaf litter. Its strong smell reminded Hussey of new cheese; it upsets many stomachs.",
    "Ein kräftiger grauer Trichterling, der im Herbstlaub große Hexenringe bildet. Sein starker Geruch erinnerte Hussey an frischen Käse; viele Menschen vertragen ihn nicht.",
    caution=True)
add(10, "Peziza tuberosa, Bulliard", "Dumontinia tuberosa", "Anemone cup", "Anemonen-Becherling", "Tuberous Peziza", "FR", G_ASCO,
    "A long-stalked brown cup that rises in spring from a black tuber attached to the roots of wood anemone.",
    "Ein langgestielter brauner Becher, der im Frühjahr aus einem schwarzen Sklerotium an den Wurzeln des Buschwindröschens wächst.")
add(11, "Agaricus virescens, Schaeffer", "Russula virescens", "Greencracked brittlegill", "Grüngefelderter Täubling", None, "AMH", G_AGARIC,
    "A brittlegill whose verdigris-green cap cracks into a mosaic of small patches. One of the best edible Russulas.",
    "Ein Täubling, dessen grünspanfarbener Hut in ein Mosaik kleiner Felder aufreißt. Einer der besten Speisetäublinge.")
add(12, "Boletus elegans, Fries", "Suillus grevillei", "Larch bolete", "Goldröhrling", "Elegant Boletus", "FR", G_BOLETE,
    "A slimy golden-yellow bolete that grows only under larch, with a ring on the stem.",
    "Ein schleimiger goldgelber Röhrling mit Ring am Stiel, der nur unter Lärchen wächst.")
add(13, "Peziza badia, var., Persoon", "Peziza badia", "Bay cup", "Kastanienbrauner Becherling", "Bright-brown Peziza", "AMH", G_ASCO,
    "Dark chestnut-brown cups on bare clay soil and path edges, olive-brown on the outside.",
    "Dunkel kastanienbraune Becher auf nacktem Lehmboden und an Wegrändern, außen olivbraun.")
add(14, "Agaricus atramentarius, Bulliard", "Coprinopsis atramentaria", "Common inkcap", "Grauer Faltentintling", "Inky Agaric", "FR", G_AGARIC,
    "Grey bells that dissolve into black ink. Hussey thought its fluid would hardly do as ketchup; eaten with alcohol it causes severe sickness.",
    "Graue Glocken, die zu schwarzer Tinte zerfließen. Hussey hielt die Flüssigkeit kaum für Ketchup geeignet; zusammen mit Alkohol löst er heftige Vergiftungen aus.",
    caution=True,
    quote="Agaricus atramentarius affords a considerable quantity of black fluid, which is not to be recommended as ketchup.")
add(15, "Agaricus fascicularis, Hudson", "Hypholoma fasciculare", "Sulphur tuft", "Grünblättriger Schwefelkopf", "Smaller Fasciculate Agaric", "FR", G_AGARIC,
    "Dense sulphur-yellow clusters on stumps all year round, with greenish gills. Bitter and poisonous.",
    "Dichte schwefelgelbe Büschel auf Baumstümpfen fast das ganze Jahr, mit grünlichen Lamellen. Bitter und giftig.",
    caution=True)
add(16, "Cantharellus crispus, Fries", "Plicatura crispa", "Crimped gill", "Krauser Adernzähling", "Crisped Chanterelle", "FR", G_CRUST,
    "Small fan-shaped brackets on birch and beech, with crisped, forking folds underneath instead of gills.",
    "Kleine fächerförmige Konsolen an Birke und Buche, unterseits mit krausen, gegabelten Falten statt Lamellen.")
add(17, "Boletus castaneus, Bulliard", "Gyroporus castaneus", "Chestnut bolete", "Hasenröhrling", "Chestnut Boletus", "FR", G_BOLETE,
    "A small bolete with a velvety chestnut cap, white pores and a hollow, brittle stem.",
    "Ein kleiner Röhrling mit samtigem kastanienbraunem Hut, weißen Poren und hohlem, brüchigem Stiel.")
add(18, "Agaricus domesticus, Bolton", "Coprinellus domesticus", "Firerug inkcap", "Haus-Tintling", "House Agaric", "FR", G_AGARIC,
    "An inkcap of damp timber and cellars, often springing from a rust-coloured mat of threads on the wood.",
    "Ein Tintling an feuchtem Holz und in Kellern, oft aus einem rostbraunen Fadenfilz auf dem Holz wachsend.")
add(19, "Agaricus ostreatus, Jacquin", "Pleurotus ostreatus", "Oyster mushroom", "Austern-Seitling", "Oyster Agaric", "FR", G_AGARIC,
    "Overlapping grey-brown shells on dead hardwood, now one of the most widely cultivated mushrooms.",
    "Dachziegelig übereinanderstehende graubraune Hüte an totem Laubholz, heute einer der meistangebauten Speisepilze.")
add(20, "Agaricus maculatus, Albertini & Schweinitz", "Rhodocollybia maculata", "Spotted toughshank", "Gefleckter Rübling", "Spotted Agaric", "AMH", G_AGARIC,
    "A tough white mushroom of conifer litter that becomes spotted with rust-red as it ages.",
    "Ein zäher weißer Pilz in Nadelstreu, der im Alter rostrot gefleckt wird.")
add(21, "Cantharellus lutescens, Greville", "Craterellus lutescens", "Golden chanterelle", "Gelbe Kraterelle", None, "FR", G_CLUB,
    "A slender trumpet with a grey-brown cap and bright orange-yellow stem, growing in mossy conifer woods. Fragrant and edible.",
    "Eine schlanke Trompete mit graubraunem Hut und leuchtend orangegelbem Stiel in moosigen Nadelwäldern. Duftend und essbar.")
add(22, "Agaricus sublanatus, Sowerby", "Cortinarius sublanatus", "Woolly webcap", "Wolliger Schleierling", None, "AMH", G_AGARIC,
    "A webcap with a woolly-scaly brown cap and a cobweb-like veil over the young gills.",
    "Ein Schleierling mit wollig-schuppigem braunem Hut und spinnwebartigem Schleier über den jungen Lamellen.",
    enT=True, deT=True,
    idEN="Sowerby's name; its interpretation among modern Cortinarius species is uncertain.",
    idDE="Sowerbys Name; seine Zuordnung zu einer heutigen Cortinarius-Art ist unsicher.")
add(23, "Lycoperdon caelatum, Bulliard", "Lycoperdon utriforme", "Mosaic puffball", "Hasenbovist", "Embossed Puff-ball", "AMH", G_GASTER,
    "A large puffball of heaths and pastures whose outer skin cracks into a neat mosaic of polygonal plates.",
    "Ein großer Bovist auf Heiden und Weiden, dessen Außenhaut in ein regelmäßiges Mosaik vieleckiger Felder aufreißt.")
add(24, "Agaricus rutilus, Schaeffer", "Chroogomphus rutilus", "Copper spike", "Kupferroter Gelbfuß", "Purplish-red Agaric", "FR", G_AGARIC,
    "A copper-red mushroom with decurrent, purplish-black gills, always under pines.",
    "Ein kupferroter Pilz mit herablaufenden, purpurschwarzen Lamellen, stets unter Kiefern.")
add(25, "Boletus aestivalis, Fries", "Boletus reticulatus", "Summer bolete", "Sommer-Steinpilz", "Summer Boletus", "FR", G_BOLETE,
    "A huge bolete: the specimen figured measured twenty-four inches round the cap. Hussey stressed its firm white flesh that never turns blue.",
    "Ein riesiger Röhrling: Das abgebildete Exemplar maß vierundzwanzig Zoll im Hutumfang. Hussey betonte das feste weiße Fleisch, das nie blau wird.",
    idEN="Boletus aestivalis is a synonym of B. reticulatus, but Hussey describes the stem as not netted, so her bolete may be another species.",
    idDE="Boletus aestivalis ist ein Synonym von B. reticulatus; Hussey beschreibt den Stiel aber als nicht genetzt, ihr Röhrling könnte also eine andere Art sein.")
add(26, "Boletus luridus, var., Fries", "Suillellus luridus", "Lurid bolete", "Netzstieliger Hexen-Röhrling", "Lurid Boletus", "AMH", G_BOLETE,
    "A variety of the lurid bolete with a brown cap and red stem. Its flesh blues instantly when cut; raw it is poisonous.",
    "Eine Varietät des Netzstieligen Hexen-Röhrlings mit braunem Hut und rotem Stiel. Das Fleisch blaut beim Schnitt sofort; roh ist er giftig.",
    caution=True,
    idEN="Hussey's variety may represent another red-pored bolete.",
    idDE="Husseys Varietät könnte ein anderer rotporiger Röhrling sein.")
add(27, "Agaricus mutabilis, Schaeffer", "Kuehneromyces mutabilis", "Sheathed woodtuft", "Gemeines Stockschwämmchen", "Variable Stump Agaric", "AMH", G_AGARIC,
    "Tufts on stumps with two-toned caps that dry from the centre outwards. Edible, but easily confused with the deadly funeral bell.",
    "Büschel auf Baumstümpfen mit zweifarbigen Hüten, die von der Mitte her abtrocknen. Essbar, aber leicht mit dem tödlichen Gifthäubling zu verwechseln.")
add(28, "Agaricus pyxidatus, Bulliard", "Omphalina pyxidata", "Box navel", "Becher-Nabeling", "Box-like Agaric", "FR", G_AGARIC,
    "A tiny reddish-brown navel cap with a depressed centre, growing among moss in dry grassland.",
    "Ein winziger rotbrauner Nabeling mit vertiefter Hutmitte, zwischen Moos in trockenem Grasland.",
    enT=True, deT=True)
add(29, "Agaricus dryinus, Persoon", "Pleurotus dryinus", "Veiled oyster", "Beringter Seitling", "Oak Agaric", "AMH", G_AGARIC,
    "A whitish oyster mushroom with a felty cap and a veil that leaves fragments at the cap margin, on old oaks and other broadleaved trees.",
    "Ein weißlicher Seitling mit filzigem Hut und einem Velum, das Fetzen am Hutrand hinterlässt; an alten Eichen und anderen Laubbäumen.")
add(30, "Agaricus glaucopus, Sowerby", "Cortinarius glaucopus", "Bluefoot webcap", "Blaustiel-Schleimkopf", None, "AMH", G_AGARIC,
    "A heavy webcap with a sticky ochre cap and bluish tints on the stem apex and young gills.",
    "Ein schwerer Schleierling mit klebrigem ockerfarbenem Hut und bläulichen Tönen an der Stielspitze und den jungen Lamellen.")
add(31, "Agaricus pudicus, Bulliard", "Agaricus pudicus", "Modest agaric", "Bescheidener Blätterpilz", "Modest Agaric", "AMH", G_AGARIC,
    "A pale, rosy-tinged agaric that Hussey placed with the Pholiotas, drawn with a sprig of speedwell.",
    "Ein heller, rosa getönter Blätterpilz, den Hussey zu den Schüpplingen stellte, gezeichnet mit einem Zweig Ehrenpreis.",
    enT=True, deT=True, idEN=UNCERTAIN_EN, idDE=UNCERTAIN_DE)
add(32, "Agaricus lepidus, Fries", "Russula rosea", "Rosy brittlegill", "Harter Zinnober-Täubling", "Dainty Agaric", "AMH", G_AGARIC,
    "A brittlegill with a rose-red, chalky-matt cap and unusually firm flesh, often under beech.",
    "Ein Täubling mit rosenrotem, kreidig-mattem Hut und ungewöhnlich festem Fleisch, oft unter Buchen.")
add(33, "Agaricus dryinus, Persoon", "Pleurotus dryinus", "Veiled oyster", "Beringter Seitling", "Oak Agaric", "AMH", G_AGARIC,
    "A second plate of the oak agaric, showing older specimens and the gills running down the short stem.",
    "Eine zweite Tafel des Beringten Seitlings mit älteren Exemplaren und den am kurzen Stiel herablaufenden Lamellen.")
add(34, "Agaricus vaginatus, Bulliard", "Amanita vaginata", "Grisette", "Grauer Scheidenstreifling", "Sheathed Agaric", "AMH", G_AGARIC,
    "A slender grey Amanita without a ring, its stem base set in a white bag-like volva and its cap margin finely grooved.",
    "Ein schlanker grauer Wulstling ohne Ring; die Stielbasis steckt in einer weißen, sackartigen Scheide, der Hutrand ist fein gerieft.",
    idEN="Edible when cooked, but close relatives of the grisette are deadly; never pick Amanitas without expert identification.",
    idDE="Gekocht essbar, doch nahe Verwandte sind tödlich giftig; Wulstlinge nie ohne Fachkenntnis sammeln.")
add(35, "Boletus luridus, Schaeffer", "Suillellus luridus", "Lurid bolete", "Netzstieliger Hexen-Röhrling", "Poisonous Boletus", "AMH", G_BOLETE,
    "The typical lurid bolete, with orange-red pores and a red net on the stem. Hussey's name for it was simply 'Poisonous Boletus'.",
    "Der typische Netzstielige Hexen-Röhrling mit orangeroten Poren und rotem Netz am Stiel. Hussey nannte ihn schlicht ‚giftiger Röhrling‘.",
    caution=True)
add(36, "Agaricus dealbatus, Sowerby", "Clitocybe rivulosa", "Fool's funnel", "Rinnigbereifter Trichterling", "Dirty White Agaric", "AMH", G_AGARIC,
    "A small chalky-white funnel of lawns and pastures, growing in rings. It contains muscarine and is dangerously poisonous; Hussey warned it could be mistaken for the fairy-ring champignon.",
    "Ein kleiner kreideweißer Trichterling auf Rasen und Weiden, oft in Ringen. Er enthält Muskarin und ist gefährlich giftig; Hussey warnte vor Verwechslung mit dem Nelkenschwindling.",
    caution=True,
    idEN="Sowerby's A. dealbatus is now included in Clitocybe rivulosa.",
    idDE="Sowerbys A. dealbatus wird heute zu Clitocybe rivulosa gestellt.")
add(37, "Cantharellus cornucopioides, Linnaeus", "Craterellus cornucopioides", "Horn of plenty", "Herbsttrompete", "Cornucopia Chanterelle", "AMH", G_CLUB,
    "Sooty black trumpets in beech leaf litter, almost invisible on the forest floor. Despite the French name 'trompette des morts' a fine edible species.",
    "Rußschwarze Trompeten im Buchenlaub, auf dem Waldboden fast unsichtbar. Trotz des französischen Namens ‚Totentrompete‘ ein vorzüglicher Speisepilz.")
add(38, "Agaricus rachodes, Vittadini", "Chlorophyllum rhacodes", "Shaggy parasol", "Safran-Riesenschirmling", "Shaggy Agaric", "AMH", G_AGARIC,
    "A large parasol with a shaggy cap whose flesh turns saffron-red when cut. Some people react badly to it.",
    "Ein großer Schirmling mit zottig-schuppigem Hut, dessen Fleisch sich beim Anschnitt safranrot verfärbt. Manche Menschen vertragen ihn nicht.")
add(39, "Agaricus subpulverulentus, Fries", "Agaricus subpulverulentus", "Powdery agaric", "Bereifter Trichterling", None, "AMH", G_AGARIC,
    "A pale, mealy-surfaced funnel that Hussey compared with the dirty white agaric of Plate XXXVI for its colour and off-centre stem.",
    "Ein heller Trichterling mit mehlig bereifter Oberfläche, den Hussey wegen Farbe und exzentrischem Stiel mit dem Pilz auf Tafel XXXVI verglich.",
    enT=True, deT=True, idEN=UNCERTAIN_EN, idDE=UNCERTAIN_DE)
add(40, "Agaricus personatus, Fries", "Lepista saeva", "Field blewit", "Lilastiel-Rötelritterling", "Blue-stemmed Agaric", "AMH", G_AGARIC,
    "A stout pale-capped mushroom of pastures with a lilac-blue stem, sold in English markets as 'blewits'. Edible when cooked.",
    "Ein kräftiger Pilz auf Weiden mit hellem Hut und lilablauem Stiel, auf englischen Märkten als ‚blewits‘ verkauft. Gekocht essbar.")
add(41, "Agaricus grammopodius, Bulliard", "Melanoleuca grammopodia", "Grooved cavalier", "Rillstieliger Weichritterling", "Sulcate-stemmed Agaric", "AMH", G_AGARIC,
    "A large grey-brown mushroom of grassland whose tough stem is marked with dark lengthwise grooves.",
    "Ein großer graubrauner Pilz auf Grasland, dessen zäher Stiel dunkle Längsrillen trägt.",
    enT=True)
add(42, "Agaricus mammosus, Bolton", "Entoloma mammosum", "Nippled pinkgill", "Gebuckelter Rötling", "Umbonate Rose-gilled Agaric", "AMH", G_AGARIC,
    "A brown pinkgill with a pointed boss on the cap; its gills turn pink as the spores ripen.",
    "Ein brauner Rötling mit spitzem Buckel auf dem Hut; seine Lamellen werden mit reifenden Sporen rosa.",
    enT=True, deT=True)
add(43, "Agaricus lobatus, Sowerby", "Agaricus lobatus", "Lobed agaric", "Gelappter Trichterling", None, "AMH", G_AGARIC,
    "A tawny funnel with a wavy, lobed margin, drawn with wild strawberries.",
    "Ein lohfarbener Trichterling mit welligem, gelapptem Rand, gezeichnet mit Walderdbeeren.",
    enT=True, deT=True, idEN=UNCERTAIN_EN, idDE=UNCERTAIN_DE)
add(44, "Phlebia merismoides, Fries, var. aurantia, Berkeley MSS", "Phlebia radiata", "Wrinkled crust", "Orangeroter Kammpilz", None, "AMH", G_CRUST,
    "A waxy orange crust on dead wood, its surface wrinkled into radiating folds. Berkeley named the orange variety in manuscript for this plate.",
    "Eine wachsartige orange Kruste auf Totholz, deren Oberfläche strahlig gefaltet ist. Berkeley benannte die orange Varietät handschriftlich für diese Tafel.")
add(45, "Agaricus Reedii, Berkeley MSS", "Agaricus reedii", "Reed's webcap", "Reeds Schleierling", None, "AMH", G_AGARIC,
    "Found twice among moss and beech-mast on Hayes Common. Berkeley named it after Frances Reed, whose drawings grace the First Series; by then she had left for Valparaiso.",
    "Zweimal zwischen Moos und Bucheckern auf dem Hayes Common gefunden. Berkeley benannte ihn nach Frances Reed, deren Zeichnungen die erste Serie zieren; sie war inzwischen nach Valparaíso gegangen.",
    enT=True, deT=True,
    idEN="A webcap (Cortinarius) described from Hussey's specimens; its modern status is unclear.",
    idDE="Ein Schleierling (Cortinarius), beschrieben nach Husseys Funden; sein heutiger Status ist ungeklärt.",
    quote="Mr. Berkeley therefore, considering it a new species, has named it after the sister whose drawings, signed F. R., so liberally grace Mrs. Hussey's First Series of British Mycology.")
add(46, "Agaricus nictitans, Bulliard", "Tricholoma fulvum", "Birch knight", "Gelbblättriger Ritterling", None, "AMH", G_AGARIC,
    "A tawny-brown knight under birch, with yellow gills that develop rusty spots.",
    "Ein fuchsbrauner Ritterling unter Birken mit gelben Lamellen, die rostige Flecken bekommen.",
    idEN="Hussey's A. nictitans is usually equated with Tricholoma fulvum.",
    idDE="Husseys A. nictitans wird meist mit Tricholoma fulvum gleichgesetzt.")
add(47, "Agaricus prunulus, Fries", "Clitopilus prunulus", "The miller", "Mehlräsling", None, "AMH", G_AGARIC,
    "A soft white mushroom with pinkish decurrent gills and a strong smell of fresh meal. It often grows near ceps.",
    "Ein weicher weißer Pilz mit rosa, herablaufenden Lamellen und starkem Geruch nach frischem Mehl. Er wächst oft in der Nähe von Steinpilzen.")
add(48, "Agaricus fusipes, Bulliard", "Gymnopus fusipes", "Spindle toughshank", "Spindeliger Rübling", "Spindle-stemmed Agaric", "AMH", G_AGARIC,
    "Red-brown clusters at the foot of oaks, with tough, spindle-shaped, rooting stems.",
    "Rotbraune Büschel am Fuß von Eichen mit zähen, spindelförmigen, wurzelnden Stielen.")
add(49, "Agaricus purus, Persoon", "Mycena pura", "Lilac bonnet", "Rettich-Helmling", "Radish-scented Agaric", "FR", G_AGARIC,
    "A small lilac-pink bonnet smelling of radish. Hussey noted its many tints; it contains muscarine.",
    "Ein kleiner lilarosa Helmling mit Rettichgeruch. Hussey vermerkte seine vielen Farbtöne; er enthält Muskarin.",
    caution=True)
add(50, "Hygrophorus ovinus, Fries", "Neohygrocybe ovina", "Blackening waxcap", "Schwärzender Saftling", "Sheep Mushroom", "MJB", G_AGARIC,
    "A grey-brown waxcap of old, unimproved pastures whose flesh reddens and then blackens. The last plate of the Second Series is signed M.J.B., for Miles Joseph Berkeley.",
    "Ein graubrauner Saftling alter, ungedüngter Weiden, dessen Fleisch sich rötet und dann schwärzt. Die letzte Tafel der zweiten Serie ist mit M.J.B. signiert, für Miles Joseph Berkeley.",
    deT=True)

ROMAN = ["I","II","III","IV","V","VI","VII","VIII","IX","X","XI","XII","XIII","XIV","XV","XVI","XVII","XVIII","XIX","XX",
         "XXI","XXII","XXIII","XXIV","XXV","XXVI","XXVII","XXVIII","XXIX","XXX","XXXI","XXXII","XXXIII","XXXIV","XXXV",
         "XXXVI","XXXVII","XXXVIII","XXXIX","XL","XLI","XLII","XLIII","XLIV","XLV","XLVI","XLVII","XLVIII","XLIX","L"]

assert len(P) == 50 and [p["n"] for p in P] == list(range(1, 51))
for p in P:
    p["roman"] = ROMAN[p["n"] - 1]
    p["aspect"] = ASPECTS.get(str(p["n"]), 1.3274)
    p["series"] = 2
    p["bhl"] = BHL_FIRST_PAGE + (p["n"] - 1) * 4

with open(os.path.join(ROOT, "plates2.json"), "w", encoding="utf-8") as f:
    json.dump(P, f, ensure_ascii=False, indent=1)
print("wrote", len(P), "plates")
