# Generates Mycologia/Resources/plates.json
# Fields: n, plate (lettering on the plate), latin (current name), en, de,
# enT/deT (True = no established common name, translated from Hussey),
# hussey (her 1847 English name), artist (AMH, FR, AMH+FR or ""), group,
# caution (poisonous), noteEN/noteDE, idEN/idDE (identification notes), quote.
import json, os

G_AGARIC, G_BOLETE, G_POLY, G_GASTER, G_ASCO, G_JELLY, G_CRUST, G_CLUB = (
    "agarics", "boletes", "polypores", "gasteroid", "ascomycetes", "jelly", "crusts", "clubs")

CROPPED_EN = "The lettering at the foot of this plate is cut off in the scan; the name comes from Hussey's text for this plate."
CROPPED_DE = "Die Beschriftung am Fuß dieser Tafel ist im Scan abgeschnitten; der Name stammt aus Husseys Text zu dieser Tafel."

P = []
def add(n, plate, latin, en, de, hussey, artist, group, noteEN, noteDE, caution=False,
        enT=False, deT=False, idEN=None, idDE=None, quote=None):
    P.append(dict(n=n, plate=plate, latin=latin, en=en, de=de, enT=enT, deT=deT,
                  hussey=hussey, artist=artist, group=group, caution=caution,
                  noteEN=noteEN, noteDE=noteDE, idEN=idEN, idDE=idDE, quote=quote))

add(1, "Agaricus muscarius, Linn.", "Amanita muscaria", "Fly agaric", "Fliegenpilz", "Fly Agaric", "FR", G_AGARIC,
    "The fairy-tale toadstool of birch and pine woods. The white flecks on the scarlet cap are remnants of the veil that wrapped the young mushroom.",
    "Der Märchenpilz der Birken- und Kiefernwälder. Die weißen Flocken auf dem scharlachroten Hut sind Reste der Hülle, die den jungen Pilz umgab.",
    caution=True)
add(2, "Geaster limbatus, Fries", "Geastrum coronatum", "Crowned earthstar", "Dunkler Erdstern", "Multifid Starry Puff-ball", "AMH", G_GASTER,
    "An earthstar: the outer skin splits into rays that fold back and raise the spore sac, which puffs out brown spores when raindrops strike it.",
    "Ein Erdstern: Die äußere Hülle reißt sternförmig auf und hebt die Sporenkugel an, die bei Regentropfen braune Sporen ausstäubt.",
    idEN="Hussey's Geaster limbatus is now treated as a synonym of Geastrum coronatum.",
    idDE="Husseys Geaster limbatus gilt heute als Synonym von Geastrum coronatum.",
    quote="On making a careful section (which those feminine implements, scissors, will execute far better than a knife), the outer case will be found to consist of two layers.")
add(3, "Merulius lachrymans, Wulfen", "Serpula lacrymans", "Dry rot", "Echter Hausschwamm", "Dry-rot", "FR", G_CRUST,
    "The scourge of damp timber in houses and ships. It beads with droplets of water, hence lacrymans, 'weeping'. Hussey wrote at length about the damage it did.",
    "Die Geißel feuchten Bauholzes in Häusern und Schiffen. Er scheidet Wassertropfen aus, daher lacrymans, ‚weinend‘. Hussey schrieb ausführlich über seine Schäden.",
    quote="And how came Dry-rot there? It was in the sap when the tree was felled.")
add(4, "Cantharellus cibarius, Fries", "Cantharellus cibarius", "Chanterelle", "Pfifferling", "Esculent Chanterelle", "", G_CLUB,
    "Instead of true gills the chanterelle has blunt, forking ridges that run down the stem. It smells faintly of apricots.",
    "Statt echter Lamellen trägt der Pfifferling stumpfe, gegabelte Leisten, die am Stiel herablaufen. Er duftet leicht nach Aprikosen.",
    quote="In place of the gills, which in Agarics resemble the plaits of a fan, a Cantharellus has folds, disposed in the same manner, but much shallower, resembling veins.")
add(5, "Boletus subtomentosus, Linn.", "Xerocomus subtomentosus", "Suede bolete", "Ziegenbart", None, "", G_BOLETE,
    "A bolete with a velvety olive-brown cap and broad yellow pores that may bruise slightly blue.",
    "Ein Röhrling mit samtigem, olivbraunem Hut und weiten gelben Poren, die auf Druck leicht blauen können.")
add(6, "Polyporus intybaceus, Fries", "Grifola frondosa", "Hen of the woods", "Klapperschwamm", None, "", G_POLY,
    "A many-capped cluster at the foot of ancient oaks. Hussey likened it to the grey hen of the woodland grouse sitting in the grass; today its English name is hen of the woods.",
    "Ein vielhütiger Büschel am Fuß uralter Eichen. Hussey verglich ihn mit einer grauen Waldhenne im Gras; sein englischer Name lautet heute ‚hen of the woods‘.",
    quote="There the grey \"cock of the woods\" still crows in undisturbed regality.")
add(7, "Boletus luridus, var. b, Fries", "Suillellus luridus", "Lurid bolete", "Netzstieliger Hexen-Röhrling", "Crimson-pored Boletus", "FR", G_BOLETE,
    "Olive-brown cap, red pores and a red net on the stem. The flesh turns deep blue the moment it is cut.",
    "Olivbrauner Hut, rote Poren und ein rotes Netz am Stiel. Das Fleisch blaut beim Anschnitt sofort tiefblau.",
    caution=True)
add(8, "Agaricus squarrosus, Müll.", "Pholiota squarrosa", "Shaggy scalycap", "Sparriger Schüppling", None, "FR", G_AGARIC,
    "Dense tufts at the base of trees, covered in upturned shaggy scales.",
    "Dichte Büschel am Stammgrund, mit abstehenden, sparrigen Schuppen bedeckt.")
add(9, "Mitrula paludosa, Fries", "Mitrula paludosa", "Bog beacon", "Sumpf-Haubenpilz", "Marsh Mitrula", "", G_ASCO,
    "A tiny yellow-headed club rising from waterlogged leaves in bogs and ditches in spring.",
    "Eine winzige Keule mit gelbem Köpfchen auf nassem Laub in Mooren und Gräben, im Frühjahr.")
add(10, "Merulius tremellosus, Fries", "Phlebia tremellosa", "Jelly rot", "Gallertfleischiger Fältling", None, "AMH", G_CRUST,
    "A rubbery bracket on rotten wood whose underside is folded into a pinkish-orange network of wrinkles.",
    "Ein gummiartiger Pilz auf morschem Holz, dessen Unterseite ein rosa-orangefarbenes Netz aus Falten bildet.")
add(11, "Tuber cibarium, Sibth.", "Tuber aestivum", "Summer truffle", "Sommertrüffel", "The Common Truffle", "AMH", G_ASCO,
    "Britain's native truffle, growing underground beneath beech and oak. The Hussey household even had a fork made specially for truffle hunting.",
    "Die heimische Trüffel Britanniens, unterirdisch unter Buchen und Eichen. Im Haushalt der Husseys gab es sogar eine eigens angefertigte Gabel für die Trüffelsuche.",
    idEN="Hussey's Tuber cibarium is now included in Tuber aestivum.",
    idDE="Husseys Tuber cibarium wird heute zu Tuber aestivum gestellt.")
add(12, "Agaricus violaceus, Linn.", "Cortinarius violaceus", "Violet webcap", "Dunkelvioletter Schleierling", None, "AMH+FR", G_AGARIC,
    "Deep violet all over, with a finely scaly cap. M. C. Cooke later called it one of the brightest and most beautiful of fungi.",
    "Durch und durch tiefviolett, mit feinschuppigem Hut. M. C. Cooke nannte ihn später einen der prächtigsten und schönsten Pilze.")
add(13, "Morchella esculenta, Dillen.", "Morchella esculenta", "Morel", "Speise-Morchel", "The Morel", "AMH", G_ASCO,
    "The honeycombed spring morel. Hussey noted that it had fallen out of favour in England, though she ranked it among the most delicate fungi.",
    "Die wabige Frühlingsmorchel. Hussey bemerkte, sie sei in England aus der Mode gekommen, zählte sie aber zu den feinsten Pilzen.",
    quote="The Morel was formerly much used and esteemed in England, but of late years has declined in public favour.")
add(14, "Lycoperdon saccatum, Fries", "Lycoperdon excipuliforme", "Pestle puffball", "Beutel-Stäubling", None, "AMH", G_GASTER,
    "A tall, pestle-shaped puffball. Hussey found it at Keston, Kent, in 1840 and 1842 and believed these to be the first English records.",
    "Ein hoher, keulenförmiger Stäubling. Hussey fand ihn 1840 und 1842 in Keston (Kent) und hielt dies für die ersten Funde in England.",
    quote="Probably no foot but that of the inveterate Fungus-hunter invaded the pet nook.")
add(15, "Agaricus rufus, Scopoli", "Lactarius rufus", "Rufous milkcap", "Rotbrauner Milchling", "Rufous Milky Agaric", "AMH", G_AGARIC,
    "A rusty-red milkcap of pine and birch woods. Its white milk is fiercely hot to the taste.",
    "Ein fuchsroter Milchling der Kiefern- und Birkenwälder. Seine weiße Milch schmeckt brennend scharf.")
add(16, "Hydnum repandum, Linn.", "Hydnum repandum", "Wood hedgehog", "Semmel-Stoppelpilz", "The common Hydnum", "FR", G_CLUB,
    "Instead of gills or pores the underside bears soft spines, like a hedgehog.",
    "Statt Lamellen oder Poren trägt die Unterseite weiche Stacheln wie ein Igel.")
add(17, "1. Scleroderma verrucosum, Bull.  2. S. vulgare, Fries", "Scleroderma verrucosum · Scleroderma citrinum",
    "Scaly earthball · Common earthball", "Braunwarziger Hartbovist · Dickschaliger Kartoffelbovist", "Warty Scleroderma · Common Scleroderma", "AMH", G_GASTER,
    "Two earthballs: hard-skinned relatives of the puffballs whose insides turn purple-black.",
    "Zwei Hartboviste: hartschalige Verwandte der Stäublinge, innen schwarzviolett.",
    caution=True)
add(18, "Clavaria fusiformis, Sowerby", "Clavulinopsis fusiformis", "Golden spindles", "Spindelförmige Wiesenkeule", "Irregular Yellow Clavaria", "FR", G_CLUB,
    "Tufts of bright yellow spindles in old, unimproved grassland.",
    "Büschel leuchtend gelber Keulen auf alten, ungedüngten Wiesen.",
    idEN="The lithograph is lettered Clavaria fusiformis, while Hussey's text heads the plate Clavaria inaequalis.",
    idDE="Die Lithografie ist mit Clavaria fusiformis beschriftet, Husseys Text überschreibt die Tafel jedoch mit Clavaria inaequalis.")
add(19, "Agaricus aimatochelis, Bull.", "Cortinarius haematochelis", "Bloody-cinctured webcap", "Kupferbrauner Wasserkopf", "Bloody-cinctured Agaric", "AMH", G_AGARIC,
    "A webcap with a reddish girdle on the stem, the 'bloody cincture' of Hussey's English name.",
    "Ein Schleierling mit rötlichem Gürtel am Stiel, dem ‚blutigen Gürtel‘ aus Husseys englischem Namen.",
    enT=True)
add(20, "A. Thelephora purpurea, Persoon.  B. T. caerulea, Schrader", "Chondrostereum purpureum · Terana caerulea",
    "Silverleaf fungus · Cobalt crust", "Violetter Knorpelschichtpilz · Blauer Rindenpilz", None, "AMH", G_CRUST,
    "A: a purple crust that causes silver-leaf disease in plum and cherry trees. B: a vivid cobalt-blue film on dead wood.",
    "A: eine violette Kruste, die an Pflaumen und Kirschen die Bleiglanzkrankheit verursacht. B: ein leuchtend kobaltblauer Überzug auf totem Holz.")
add(21, "Polyporus dryadeus, Persoon", "Pseudoinonotus dryadeus", "Oak bracket", "Tropfender Schillerporling", "False Amadou", "", G_POLY,
    "A bracket at the foot of old oaks that weeps amber droplets from its pale margin.",
    "Ein Porling am Stammfuß alter Eichen, der an seinem hellen Rand bernsteinfarbene Tropfen ausscheidet.",
    idEN=CROPPED_EN, idDE=CROPPED_DE)
add(22, "Boletus pachypus, Berk.", "Caloboletus (identity uncertain)", "Thick-stemmed bolete", "Dickfuß-Röhrling", None, "AMH", G_BOLETE,
    "A massive bolete with a swollen, net-patterned stem, found on a hedge-bank at Wymondham, Norfolk.",
    "Ein massiger Röhrling mit geschwollenem, genetztem Stiel, gefunden an einer Hecke in Wymondham (Norfolk).",
    enT=True, deT=True,
    idEN="The name Boletus pachypus has been applied both to the bitter beech bolete (Caloboletus calopus) and to the rooting bolete (C. radicans).",
    idDE="Der Name Boletus pachypus wurde sowohl auf den Schönfuß-Röhrling (Caloboletus calopus) als auch auf den Wurzelnden Bitterröhrling (C. radicans) angewandt.")
add(23, "Agaricus rubescens, Persoon", "Amanita rubescens", "The blusher", "Perlpilz", "Reddening Fly Agaric", "AMH", G_AGARIC,
    "Its flesh and any bruises slowly turn pinkish red, hence the blusher.",
    "Fleisch und Druckstellen färben sich langsam rosarot.")
add(24, "Polyporus versicolor, Linn.", "Trametes versicolor", "Turkeytail", "Schmetterlings-Tramete", "Parti-coloured Polyporus", "FR", G_POLY,
    "The commonest bracket of all, banded like a turkey's tail. Hussey chose it as a simple first example for beginners.",
    "Der häufigste aller Porlinge, gebändert wie ein Truthahnschwanz. Hussey wählte ihn als einfaches erstes Beispiel für Anfänger.",
    quote="Every little plot of out-door premises affords specimens; if we saunter into the kitchen garden, the espalier or raspberry stakes probably have ruffles of it.")
add(25, "Boletus laricinus, Berkeley", "Suillus grevillei", "Larch bolete", "Gold-Röhrling", "The Larch Boletus", "AMH", G_BOLETE,
    "A slimy golden bolete that grows only with larch.",
    "Ein schmieriger, goldgelber Röhrling, der nur mit Lärchen wächst.")
add(26, "Lycoperdon giganteum, Batsch", "Calvatia gigantea", "Giant puffball", "Riesenbovist", "Giant Puff-ball", "AMH", G_GASTER,
    "Hussey recorded one specimen as large as a half-peck loaf, and insisted that her skull-like picture was exact, not humoured into a fancied resemblance.",
    "Hussey verzeichnete ein Exemplar so groß wie ein Brotlaib und betonte, ihr schädelähnliches Bild sei genau, keine eingebildete Ähnlichkeit.",
    quote="It is an exact portrait, not humoured in the least into a fancied resemblance.")
add(27, "Tremella mesenterica, Retz.", "Tremella mesenterica", "Yellow brain", "Goldgelber Zitterling", "Orange Tremella", "FR", G_JELLY,
    "A jelly fungus on dead branches that is in fact a parasite of crust fungi growing in the wood.",
    "Ein Gallertpilz auf totem Astholz, der in Wahrheit Rindenpilze im Holz parasitiert.",
    quote="Translucent and jelly-like, this pretty Tremella has yet a firm texture, and does not melt between the fingers.")
add(28, "Dædalia betulina, Persoon", "Lenzites betulinus", "Birch mazegill", "Birken-Blättling", "Birch-tree Dædalia", "", G_POLY,
    "A bracket whose underside carries gill-like plates instead of pores. Despite its name it grows on many hardwoods, not only birch.",
    "Ein Porling mit lamellenartiger Unterseite. Trotz seines Namens wächst er auf vielen Laubhölzern, nicht nur auf Birke.")
add(29, "Polyporus hispidus, Bulliard", "Inonotus hispidus", "Shaggy bracket", "Zottiger Schillerporling", "Hispid Polyporus", "FR", G_POLY,
    "A soft, hairy, rusty-brown bracket on ash and apple trees that weeps droplets when young.",
    "Ein weicher, behaarter, rostbrauner Porling an Esche und Apfelbaum, der in der Jugend Tropfen ausscheidet.",
    idEN=CROPPED_EN, idDE=CROPPED_DE)
add(30, "Agaricus cinnamomeus, Linn.", "Cortinarius cinnamomeus", "Cinnamon webcap", "Zimtbrauner Hautkopf", "Cinnamon-flavoured Agaric", "AMH", G_AGARIC,
    "A small webcap with a cinnamon-brown cap and saffron gills; its pigments have long been used to dye wool.",
    "Ein kleiner Hautkopf mit zimtbraunem Hut und safrangelben Lamellen; seine Farbstoffe dienen seit Langem zum Wollefärben.")
add(31, "Polyporus hispidus, Bull. var.", "Inonotus hispidus", "Shaggy bracket", "Zottiger Schillerporling", "Hispid Polyporus", "FR", G_POLY,
    "A second form of the shaggy bracket, lettered 'var.' on the plate.",
    "Eine zweite Form des Zottigen Schillerporlings, auf der Tafel als ‚var.‘ bezeichnet.")
add(32, "Bulgaria inquinans, Persoon", "Bulgaria inquinans", "Black bulgar", "Schmutzbecherling", None, "FR", G_ASCO,
    "Rubbery black cups on fallen oak logs. The black spores stain the fingers.",
    "Gummiartige schwarze Becher auf liegenden Eichenstämmen. Die schwarzen Sporen färben die Finger.")
add(33, "Polyporus squamosus, Hudson", "Cerioporus squamosus", "Dryad's saddle", "Schuppiger Stielporling", "Scaly Polyporus", "FR", G_POLY,
    "A large, scaly, saddle-shaped bracket on elm and sycamore that smells of watermelon rind.",
    "Ein großer, geschuppter, sattelförmiger Porling an Ulme und Ahorn, der nach Melonenschale riecht.")
add(34, "Boletus bovinus, Linn.", "Suillus bovinus", "Bovine bolete", "Kuh-Röhrling", "Cow Boletus", "AMH", G_BOLETE,
    "A pine-wood bolete with wide, angular, compound pores.",
    "Ein Röhrling der Kiefernwälder mit weiten, eckigen, zusammengesetzten Poren.")
add(35, "Agaricus æruginosus, Curtis", "Stropharia aeruginosa", "Verdigris agaric", "Grünspan-Träuschling", "Verdigris Agaric", "FR", G_AGARIC,
    "One of the very few blue-green mushrooms: a slimy verdigris cap that fades to yellow.",
    "Einer der ganz wenigen blaugrünen Pilze: ein schleimiger, grünspanfarbener Hut, der zu Gelb verblasst.",
    caution=True)
add(36, "Agaricus radicatus, Fries", "Hymenopellis radicata", "Rooting shank", "Grubiger Wurzelrübling", "Rooting Agaric", "AMH", G_AGARIC,
    "A long, taproot-like stem anchors it to buried wood far below the surface.",
    "Ein langer, wurzelartiger Stiel verankert ihn tief im vergrabenen Holz.")
add(37, "Peziza aurantia, Persoon", "Aleuria aurantia", "Orange peel fungus", "Orangeroter Becherling", "Orange Peziza", "FR", G_ASCO,
    "Bright orange cups on bare soil and gravel paths, like discarded orange peel.",
    "Leuchtend orange Becher auf nackter Erde und Kieswegen, wie weggeworfene Orangenschalen.")
add(38, "Agaricus oreades, Bolton", "Marasmius oreades", "Fairy ring champignon", "Nelken-Schwindling", "Champignons", "AMH", G_AGARIC,
    "It forms fairy rings in lawns. Hussey wondered why the French word champignon had settled on this one species in England.",
    "Er bildet Hexenringe im Rasen. Hussey wunderte sich, warum das französische Wort Champignon in England gerade an dieser Art hängen blieb.",
    quote="Why, of all the esculent Funguses, the French name \"Champignon\" should in England have become affixed to the Agaricus oreades, is a question that may, perhaps, be answered.")
add(39, "Agaricus dealbatus, Sowerby", "Clitocybe rivulosa", "Fool's funnel", "Feld-Trichterling", None, "AMH", G_AGARIC,
    "Part of Hussey's warning plate of agarics liable to be confused with the fairy ring champignon. The fool's funnel is deadly poisonous.",
    "Teil von Husseys Warntafel mit Pilzen, die man mit dem Nelken-Schwindling verwechseln kann. Der Feld-Trichterling ist tödlich giftig.",
    caution=True,
    idEN="Hussey's text for this plate also discusses other look-alikes, such as Agaricus semiglobatus and A. dryophilus.",
    idDE="Husseys Text zu dieser Tafel behandelt auch andere Doppelgänger wie Agaricus semiglobatus und A. dryophilus.",
    quote="It is well to repeat Mr. Berkeley's caution, that people cannot be too careful in the use of dark-gilled Agarics.")
add(40, "Agaricus pratensis, Persoon", "Cuphophyllus pratensis", "Meadow waxcap", "Wiesen-Ellerling", "Meadow Agaric", "AMH", G_AGARIC,
    "Apricot-orange with thick, widely spaced gills; a sign of old, unfertilised grassland.",
    "Aprikosenfarben, mit dicken, entfernt stehenden Lamellen; ein Zeiger für alte, ungedüngte Wiesen.")
add(41, "Agaricus emeticus, Schæffer", "Russula emetica", "The sickener", "Kirschroter Spei-Täubling", None, "AMH", G_AGARIC,
    "A scarlet brittlegill with pure white gills. Hussey called it extremely acrid and poisonous, yet praised its elegance.",
    "Ein scharlachroter Täubling mit reinweißen Lamellen. Hussey nannte ihn äußerst scharf und giftig und lobte doch seine Eleganz.",
    caution=True,
    quote="Few Agarics can boast so elegant a developement as this.")
add(42, "Exidia glandulosa, Bull.", "Exidia glandulosa", "Witches' butter", "Warziger Drüsling", "Witches Butter", "FR", G_JELLY,
    "Black, jelly-like cushions on dead oak branches, studded with tiny warts.",
    "Schwarze, gallertige Polster auf totem Eichenholz, mit winzigen Warzen besetzt.")
add(43, "Polyporus suaveolens, Linn.", "Trametes suaveolens", "Fragrant bracket", "Anis-Tramete", "Anise-scented Polyporus", "FR", G_POLY,
    "A thick white bracket on willow and poplar that smells of aniseed when fresh.",
    "Ein dicker weißer Porling an Weide und Pappel, frisch mit deutlichem Anisgeruch.")
add(44, "Peziza coccinea, Jacquin", "Sarcoscypha coccinea", "Scarlet elfcup", "Zinnoberroter Kelchbecherling", "Carmine Peziza", "FR", G_ASCO,
    "Brilliant red cups on mossy fallen twigs in late winter and early spring.",
    "Leuchtend rote Becher auf bemoosten, abgefallenen Ästen im Spätwinter und Vorfrühling.")
add(45, "Agaricus granulosus, Batsch", "Cystodermella granulosa", "Brickbrown powdercap", "Rotbrauner Körnchenschirmling", "Small yellow scaly Agaric", "FR", G_AGARIC,
    "A small mushroom whose cap and stem are coated in fine granules.",
    "Ein kleiner Pilz, dessen Hut und Stiel mit feinen Körnchen überzogen sind.")
add(46, "Polyporus sulphureus, Bull.", "Laetiporus sulphureus", "Chicken of the woods", "Gemeiner Schwefelporling", "Sulphur-coloured Polyporus", "FR", G_POLY,
    "Tiers of sulphur-yellow and orange brackets on oak, willow and yew.",
    "Übereinanderstehende schwefelgelbe bis orange Konsolen an Eiche, Weide und Eibe.")
add(47, "Agaricus laccatus, Scopoli", "Laccaria laccata", "Deceiver", "Rötlicher Lacktrichterling", None, "", G_AGARIC,
    "Called the deceiver because it fades and changes colour as it dries, making it hard to recognise.",
    "Er blasst beim Trocknen aus und wechselt die Farbe, deshalb ist er schwer zu erkennen.")
add(48, "Agaricus cristatus, Batsch", "Lepiota cristata", "Stinking dapperling", "Stink-Schirmling", "Crested Agaric", "FR", G_AGARIC,
    "A small white parasol with a brown centre and an unpleasant rubbery smell.",
    "Ein kleiner weißer Schirmling mit brauner Mitte und unangenehm gummiartigem Geruch.",
    caution=True)
add(49, "Agaricus psittacinus, Schæffer", "Gliophorus psittacinus", "Parrot waxcap", "Papageigrüner Saftling", "Parroquet Agaric", "FR", G_AGARIC,
    "Slimy and green at first, then turning yellow or pink, like a parrot's plumage.",
    "Schleimig und zunächst grün, später gelb oder rosa, wie das Gefieder eines Papageis.")
add(50, "Agaricus variabilis, Persoon", "Crepidotus variabilis", "Variable oysterling", "Gemeines Stummelfüßchen", "Variable sessile Agaric", "FR", G_AGARIC,
    "Tiny, stemless white shells on twigs and plant debris.",
    "Winzige, stiellose weiße Muscheln an Zweigen und Pflanzenresten.")
add(51, "Polyporus perennis, Linn.", "Coltricia perennis", "Tiger's eye", "Gebänderter Dauerporling", "Perennial Cinnamon Polyporus", "AMH", G_POLY,
    "A thin, stalked polypore with concentric cinnamon bands, growing on sandy heaths.",
    "Ein dünner, gestielter Porling mit konzentrischen zimtfarbenen Zonen auf sandigen Heiden.")
add(52, "Polyporus quercinus, Fries", "Buglossoporus quercinus", "Oak polypore", "Eichen-Zungenporling", "Oak-tree Polyporus", "AMH", G_POLY,
    "A rare, tongue-shaped bracket of ancient oaks, today protected by law in Britain.",
    "Ein seltener, zungenförmiger Porling uralter Eichen, heute in Großbritannien gesetzlich geschützt.")
add(53, "Exidia Auricula-Judæ, Linnæus", "Auricularia auricula-judae", "Jelly ear", "Judasohr", "Judas's Ears", "FR", G_JELLY,
    "Ear-shaped and rubbery, mostly on elder. The old name recalls the legend that Judas hanged himself on an elder tree.",
    "Ohrförmig und gummiartig, meist an Holunder. Der alte Name erinnert an die Legende, Judas habe sich an einem Holunder erhängt.")
add(54, "Lycoperdon gemmatum, Batsch var.", "Lycoperdon perlatum", "Common puffball", "Flaschen-Stäubling", "Studded Puff-ball", "FR", G_GASTER,
    "Studded with cone-shaped warts that rub off to leave a delicate net pattern.",
    "Mit kegelförmigen Warzen besetzt, die abfallen und ein feines Netzmuster hinterlassen.")
add(55, "Agaricus micaceus, var. Bull.", "Coprinellus micaceus", "Glistening inkcap", "Glimmer-Tintling", "Mica Agaric", "FR", G_AGARIC,
    "Tufts on stumps; the young caps are dusted with glittering, mica-like particles.",
    "Büschel an Baumstümpfen; die jungen Hüte sind mit glitzernden, glimmerartigen Körnchen bestäubt.")
add(56, "Agaricus velutipes, Curtis", "Flammulina velutipes", "Velvet shank", "Gemeiner Samtfußrübling", "Velvet-stemmed Agaric", "", G_AGARIC,
    "A winter mushroom on dead hardwood with a dark, velvety stem. It survives hard frost.",
    "Ein Winterpilz an totem Laubholz mit dunklem, samtigem Stiel. Er übersteht auch starken Frost.")
add(57, "Boletus scaber, Bull.", "Leccinum scabrum", "Brown birch bolete", "Gemeiner Birkenpilz", "Rough-stemmed Boletus", "FR", G_BOLETE,
    "Its stem is covered in dark scabers; it grows only with birch.",
    "Sein Stiel ist mit dunklen Schüppchen besetzt; er wächst nur bei Birken.")
add(58, "Thelephora hirsuta, Willd.", "Stereum hirsutum", "Hairy curtain crust", "Striegeliger Schichtpilz", "Common Buff Thelephora", "FR", G_CRUST,
    "Wavy yellow-orange shelves with a hairy upper side on dead hardwood.",
    "Wellige, gelborange Hütchen mit haariger Oberseite auf totem Laubholz.")
add(59, "Agaricus flexuosus, Persoon", "Lactarius flexuosus", "Flexuous milkcap", "Verbogener Milchling", "Flexuous Milky Agaric", "AMH", G_AGARIC,
    "A large milkcap with a crisped and waved margin, up to eight inches across by Hussey's measure.",
    "Ein großer Milchling mit krausem, welligem Rand, nach Husseys Maß bis 20 cm breit.",
    enT=True, deT=True)
add(60, "A. lateritius, var. Schæffer", "Hypholoma lateritium", "Brick tuft", "Ziegelroter Schwefelkopf", "Red-brick Agaric", "AMH", G_AGARIC,
    "Brick-red caps in tufts on oak and beech stumps.",
    "Ziegelrote Hüte in Büscheln an Eichen- und Buchenstümpfen.")
add(61, "Agaricus coccineus, Wulfen", "Hygrocybe coccinea", "Scarlet waxcap", "Kirschroter Saftling", "Changeable Scarlet Agaric", "FR", G_AGARIC,
    "A jewel of old pastures whose colours fade with age.",
    "Ein Juwel alter Weiden, dessen Farben im Alter verblassen.")
add(62, "Clavaria pistillaris, Linn.", "Clavariadelphus pistillaris", "Giant club", "Herkuleskeule", "Hercules' Club", "AMH", G_CLUB,
    "A single swollen club up to 30 cm tall, mainly under beech on chalk.",
    "Eine einzelne, bis 30 cm hohe Keule, meist unter Buchen auf Kalk.")
add(63, "Agaricus vellereus, Fries", "Lactifluus vellereus", "Fleecy milkcap", "Wolliger Milchling", "Downy Agaric", "FR", G_AGARIC,
    "A large white funnel with a downy cap and sparse gills; its milk is hot.",
    "Ein großer weißer Trichter mit filzigem Hut und entfernten Lamellen; die Milch ist scharf.")
add(64, "Polyporus ulmarius, Sow.", "Rigidoporus ulmarius", "Giant elm bracket", "Ulmen-Baumschwamm", "Elm-tree Polyporus", "FR", G_POLY,
    "A hard, knobbly, often moss-covered bracket at the base of elms and other broadleaved trees.",
    "Ein harter, knolliger, oft bemooster Porling am Stammfuß von Ulmen und anderen Laubbäumen.")
add(65, "Fistulina hepatica, Withering", "Fistulina hepatica", "Beefsteak fungus", "Leberreischling", "Liver of the Oak", "", G_POLY,
    "When cut it looks like raw meat and bleeds red juice. Oak timber stained by it was prized as 'brown oak'.",
    "Angeschnitten sieht er aus wie rohes Fleisch und blutet roten Saft. Von ihm verfärbtes Eichenholz war als ‚Brown Oak‘ begehrt.",
    idEN=CROPPED_EN, idDE=CROPPED_DE,
    quote="There are but two members of the genus Fistulina known, one only, our present subject, being European.")
add(66, "Agaricus pileolarius, Sowerby", "Infundibulicybe geotropa", "Trooping funnel", "Mönchskopf", None, "AMH", G_AGARIC,
    "Tall, pale funnels that march in large rings through open woodland.",
    "Hohe, blasse Trichter, die in großen Hexenringen durch lichte Wälder ziehen.",
    idEN="Hussey lists Agaricus geotropus among the synonyms of her A. pileolarius; today this is the trooping funnel.",
    idDE="Hussey führt Agaricus geotropus unter den Synonymen ihres A. pileolarius; heute ist das der Mönchskopf.")
add(67, "Agaricus deliciosus, Linn.", "Lactarius deliciosus", "Saffron milkcap", "Edel-Reizker", "Orange-milked Agaric", "AMH", G_AGARIC,
    "Carrot-orange milk and green stains with age; under pines.",
    "Karottenrote Milch und im Alter grüne Flecken; unter Kiefern.")
add(68, "Agaricus caulicinalis, Bulliard", "Crinipellis scabella", "Hairy parachute", "Wiesen-Haarschwindling", "Small scaly Agaric", "FR", G_AGARIC,
    "A minute mushroom on dead grass stems, its cap streaked with radiating red-brown hairs.",
    "Ein winziger Pilz auf toten Grashalmen, der Hut mit strahligen rotbraunen Haaren gezeichnet.",
    quote="\"When in perfection few Agarics are more elegant\"; with this opinion of Mr. Berkeley's every one will coincide.")
add(69, "Agaricus peronatus, Bolton", "Gymnopus peronatus", "Wood woollyfoot", "Brennender Rübling", "Spatterdash Agaric", "FR", G_AGARIC,
    "The base of the stem is woolly, as if wearing spatterdashes (gaiters). Burning hot to the taste.",
    "Die Stielbasis ist wollig behaart, als trüge sie Gamaschen. Brennend scharf im Geschmack.")
add(70, "Lycoperdon pyriforme, Schæffer", "Apioperdon pyriforme", "Stump puffball", "Birnen-Stäubling", "Pear-shaped Puff-ball", "AMH", G_GASTER,
    "Pear-shaped puffballs in crowds on rotting wood.",
    "Birnenförmige Stäublinge in Scharen auf morschem Holz.")
add(71, "Agaricus aureus, Bull.", "Gymnopilus junonius", "Spectacular rustgill", "Beringter Flämmling", "Golden Agaric", "AMH", G_AGARIC,
    "Large golden tufts on stumps, with a bulbous stem and a bitter taste.",
    "Große goldgelbe Büschel an Stümpfen, mit knolligem Stiel und bitterem Geschmack.",
    caution=True,
    idEN="Hussey's description (tufted on stumps, bitter, rusty spores, a ring) points to Gymnopilus junonius.",
    idDE="Husseys Beschreibung (büschelig an Stümpfen, bitter, rostbraune Sporen, beringt) deutet auf Gymnopilus junonius.")
add(72, "Agaricus psammocephalus, Bulliard", "Cortinarius psammocephalus", "Sandy-capped webcap", "Sandköpfiger Gürtelfuß", None, "FR", G_AGARIC,
    "Found among furze on Hayes Common, its cap 'as if powdered with grit-sand'. Hussey reports it was new to English botany.",
    "Gefunden zwischen Stechginster auf dem Hayes Common, der Hut ‚wie mit Sand bepudert‘. Laut Hussey war er neu für England.",
    enT=True, deT=True)
add(73, "Agaricus adustus, Persoon", "Russula adusta", "Winecork brittlegill", "Rauchbrauner Schwarz-Täubling", "Scorched Agaric", "AMH", G_AGARIC,
    "A stout grey-brown brittlegill that blackens with age.",
    "Ein kräftiger, graubrauner Täubling, der im Alter schwärzt.")
add(74, "Agaricus mollis, Schæffer", "Crepidotus mollis", "Peeling oysterling", "Gallertfleischiges Stummelfüßchen", "Soft stemless Agaric", "FR", G_AGARIC,
    "Soft, stemless shells on dead wood; the jelly-like cap skin peels away.",
    "Weiche, stiellose Muscheln auf Totholz; die gallertige Huthaut lässt sich abziehen.")
add(75, "Agaricus euosmus, Berkeley MSS.", "Pleurotus euosmus", "Tarragon oyster", "Estragon-Seitling", "Sweet-scented Agaric", "AMH", G_AGARIC,
    "Like the oyster mushroom, but with a strong smell of tarragon. Hussey printed Berkeley's manuscript name.",
    "Wie der Austern-Seitling, aber mit starkem Estragongeruch. Hussey druckte Berkeleys Manuskriptnamen.",
    deT=True)
add(76, "Agaricus arvensis, Schæffer, var. exquisitus, Vittadini", "Agaricus arvensis", "Horse mushroom", "Schaf-Champignon", "Horse Mushroom", "AMH", G_AGARIC,
    "Large and white, yellowing when bruised, with a scent of aniseed.",
    "Groß und weiß, auf Druck gilbend, mit Anisduft.")
add(77, "Agaricus arvensis var., Schæffer", "Agaricus arvensis", "Horse mushroom", "Schaf-Champignon", None, "AMH", G_AGARIC,
    "A large tawny-yellow form of the horse mushroom; Hussey measured caps eight to fourteen inches across.",
    "Eine große, gelbbraune Form des Schaf-Champignons; Hussey maß Hüte von 20 bis 36 cm.")
add(78, "Agaricus Orcellus, Bull.", "Clitopilus prunulus", "The miller", "Mehl-Räsling", "The Orcella", "AMH", G_AGARIC,
    "White cap, pink gills running down the stem, and a strong smell of fresh meal.",
    "Weißer Hut, rosa herablaufende Lamellen und ein starker Geruch nach frischem Mehl.")
add(79, "Agaricus giganteus, Sowerby", "Leucopaxillus giganteus", "Giant funnel", "Riesen-Krempenritterling", "Giant Agaric", "", G_AGARIC,
    "A creamy funnel that can exceed 30 cm across, often in rings at woodland edges.",
    "Ein cremefarbener Trichter von oft über 30 cm, häufig in Ringen an Waldrändern.",
    idEN=CROPPED_EN, idDE=CROPPED_DE)
add(80, "Agaricus pudens, Persoon", "Xerula pudens", "Velvet rooting shank", "Braunhaariger Wurzelrübling", None, "AMH", G_AGARIC,
    "A velvety brown cap on a long, hairy stem; Hussey noted stems up to eighteen inches, most of it underground.",
    "Ein samtig brauner Hut auf langem, behaartem Stiel; Hussey notierte Stiele bis 45 cm, größtenteils unter der Erde.",
    enT=True)
add(81, "Boletus edulis, Bull.", "Boletus edulis", "Penny bun", "Steinpilz", "Esculent Boletus", "", G_BOLETE,
    "The cep of the kitchen. Hussey observed that however variable it is, it is still less like anything else.",
    "Der Steinpilz der Küche. Hussey bemerkte, wie wandelbar er auch sei, er gleiche doch nichts anderem.",
    quote="Happily for the gourmand, however unlike it may be to itself, it is still less like anything else.")
add(82, "Polyporus gigantius, Persoon", "Meripilus giganteus", "Giant polypore", "Riesenporling", "Giant Polyporus", "AMH", G_POLY,
    "Huge overlapping fans at the base of beech. Hussey's group appeared at Hayes in 1847 and again in 1848.",
    "Mächtige, überlappende Fächer am Fuß von Buchen. Husseys Gruppe erschien 1847 und erneut 1848 in Hayes.",
    quote="The group of this splendid fungus, of which the plate represents a very small portion, was first observed at Hayes in 1847.")
add(83, "Agaricus Georgii, Clusius", "Calocybe gambosa", "St George's mushroom", "Mairitterling", "St. George's Agaric", "AMH", G_AGARIC,
    "Traditionally appears around St George's Day, 23 April, and smells of fresh meal.",
    "Erscheint traditionell um den Georgstag am 23. April und riecht nach frischem Mehl.")
add(84, "Agaricus heterophyllus, Fries", "Russula heterophylla", "Greasy green brittlegill", "Gabel-Täubling", "Forked-gilled Agaric", "AMH", G_AGARIC,
    "A green-capped brittlegill with crowded, forking gills.",
    "Ein grünhütiger Täubling mit gedrängten, gegabelten Lamellen.")
add(85, "Agaricus Vittadini, Fries", "Amanita vittadinii", "Barefoot amanita", "Vittadinis Wulstling", "Vittadini's Agaric", "AMH", G_AGARIC,
    "A showy white amanita covered in pyramidal warts, recorded at Wymondham, Norfolk, by the Rev. Dr Badham in July 1847. Hussey noted it as poisonous.",
    "Ein auffälliger weißer Wulstling mit pyramidenförmigen Warzen, im Juli 1847 von Rev. Dr. Badham in Wymondham (Norfolk) gefunden. Hussey verzeichnete ihn als giftig.",
    caution=True, deT=True)
add(86, "Clathrus cancellatus, Micheli", "Clathrus ruber", "Red cage", "Roter Gitterling", "Latticed Clathrus", "AMH", G_GASTER,
    "A latticed red sphere that hatches from an 'egg' and smells of carrion to attract flies.",
    "Eine rote Gitterkugel, die aus einem ‚Hexenei‘ schlüpft und nach Aas riecht, um Fliegen anzulocken.")
add(87, "Agaricus Volemum, Fries", "Lactifluus volemus", "Fishy milkcap", "Milchbrätling", "Warden-Pear Agaric", "AMH", G_AGARIC,
    "Copious white milk and, with age, a fishy smell. A warden was an old English cooking pear.",
    "Reichlich weiße Milch und im Alter ein fischiger Geruch. ‚Warden‘ war eine alte englische Kochbirne.")
add(88, "Agaricus procerus, Scopoli", "Macrolepiota procera", "Parasol", "Parasol", "Snake Agaric", "AMH", G_AGARIC,
    "A tall mushroom whose snakeskin-patterned stem gave Hussey her English name for it.",
    "Ein hoher Pilz, dessen natterartig gemusterter Stiel Hussey ihren englischen Namen eingab.",
    quote="The speckled-snake stemmed Procerus raises a pileus, which at first scarcely exceeds in diameter the lofty pedestal on which it is placed.")
add(89, "Agaricus vescus, Clusius", "Russula vesca", "The flirt", "Speise-Täubling", "Esculent Russula", "AMH", G_AGARIC,
    "The cap skin stops short of the margin, showing the gill ends like bared teeth.",
    "Die Huthaut endet vor dem Rand, sodass die Lamellen wie gebleckte Zähne hervorschauen.")
add(90, "Agaricus campestris, Linn.", "Agaricus campestris", "Field mushroom", "Wiesen-Champignon", "The Mushroom", "FR", G_AGARIC,
    "The mushroom of pastures, with pink gills turning chocolate brown. The last plate of the first series.",
    "Der Champignon der Weiden, mit rosa, später schokoladenbraunen Lamellen. Die letzte Tafel der ersten Folge.")

ROMAN = ["","I","II","III","IV","V","VI","VII","VIII","IX","X"]
def roman(n):
    vals=[(90,"XC"),(50,"L"),(40,"XL"),(10,"X"),(9,"IX"),(5,"V"),(4,"IV"),(1,"I")]
    s=""
    for v,r in vals:
        while n>=v: s+=r; n-=v
    return s

sizes=json.load(open('/tmp/bm/sizes.json'))
assert len(P)==90 and [p['n'] for p in P]==list(range(1,91))
for p in P:
    p['roman']=roman(p['n'])
    w,h=sizes[str(p['n'])]; p['aspect']=round(w/h,4)
out=os.path.expanduser('~/BritishMycology/Mycologia/Resources/plates.json')
json.dump(P, open(out,'w',encoding='utf-8'), ensure_ascii=False, indent=1)
for p in P:
    for k in ('noteEN','idEN','quote','en','hussey'):
        if p.get(k) and ('—' in p[k]): print('EM DASH in', p['n'], k)
print('ok', len(P), sum(1 for p in P if p['artist']=='AMH'), sum(1 for p in P if p['artist']=='FR'))
