import Foundation

/// Biography of Anna Maria Hussey (née Reed), 1805–1853.
/// Sources: Wikipedia; Hayes (Kent) History Society; Linda Hall Library, "Women's Work";
/// Kent Maps Online; her own 1847 text (Internet Archive / Biodiversity Heritage Library);
/// Maroske & May (2017), "Naming names: the first women taxonomists in mycology", Studies in Mycology 89.
enum HusseyContent {
    struct Chapter: Identifiable {
        let id = UUID()
        let year: String
        let titleEN: String, titleDE: String
        let textEN: String, textDE: String
        /// A plate that illustrates the chapter.
        let plate: Int?
        var title: String { Lang.pick(titleEN, titleDE) }
        var text: String { Lang.pick(textEN, textDE) }
    }

    struct Quote: Identifiable {
        let id = UUID()
        let text: String
        let sourceEN: String, sourceDE: String
        var source: String { Lang.pick(sourceEN, sourceDE) }
    }

    static var lede: String {
        Lang.pick(
            "Mycologist, writer and illustrator, and among the first women in Britain to write and illustrate a work on fungi. In 1847, as “Mrs. T. J. Hussey”, she published ninety hand-coloured plates of British fungi, drawn by herself and her sister Frances Reed, with text that is part science, part cookery and part wry commentary on Victorian life.",
            "Mykologin, Schriftstellerin und Illustratorin, und eine der ersten Frauen in Britannien, die ein Werk über Pilze schrieb und bebilderte. 1847 veröffentlichte sie als „Mrs. T. J. Hussey“ neunzig handkolorierte Tafeln britischer Pilze, gezeichnet von ihr und ihrer Schwester Frances Reed, mit einem Text, der zugleich Wissenschaft, Kochbuch und spöttischer Kommentar zum viktorianischen Leben ist.")
    }

    static var noPortrait: String {
        Lang.pick(
            "No portrait or photograph of Anna Maria Hussey is known to survive. Her likeness is lost; her hand is not. The portraits here are the plates she and her sister signed.",
            "Von Anna Maria Hussey ist kein Porträt und keine Fotografie bekannt. Ihr Gesicht ist verloren, ihre Hand nicht. Die Porträts hier sind die Tafeln, die sie und ihre Schwester signierten.")
    }

    static let chapters: [Chapter] = [
        Chapter(year: "1805",
                titleEN: "A rectory childhood", titleDE: "Kindheit im Pfarrhaus",
                textEN: "Anna Maria Reed was born at Leckhampstead, Buckinghamshire, one of seven children of the Rev. John Theodore Archibald Reed, rector of the parish, and Anna Maria Dayrell. Sources disagree on the day (5 June or 22 August). Little is known of her schooling, but like her sisters Henrietta, Frances and Catherine she painted, and her father shared an interest in science.",
                textDE: "Anna Maria Reed wurde in Leckhampstead (Buckinghamshire) geboren, als eines von sieben Kindern des Pfarrers John Theodore Archibald Reed und der Anna Maria Dayrell. Über den Tag sind sich die Quellen uneins (5. Juni oder 22. August). Über ihre Ausbildung ist wenig bekannt, doch wie ihre Schwestern Henrietta, Frances und Catherine malte sie, und ihr Vater teilte ihr Interesse an der Naturwissenschaft.",
                plate: 9),
        Chapter(year: "1831",
                titleEN: "Hayes, Kent", titleDE: "Hayes in Kent",
                textEN: "On 9 August 1831 she married the Rev. Thomas John Hussey, newly appointed rector of Hayes in Kent. He was an amateur astronomer with an observatory at the rectory and among the first in Britain to record the return of Halley's comet in 1835. They had six children; only two survived to adulthood.",
                textDE: "Am 9. August 1831 heiratete sie Pfarrer Thomas John Hussey, der gerade zum Rektor von Hayes in Kent ernannt worden war. Er war Amateurastronom mit einer Sternwarte im Pfarrhaus und gehörte 1835 zu den Ersten in Britannien, die die Wiederkehr des Halleyschen Kometen beobachteten. Sie bekamen sechs Kinder; nur zwei erreichten das Erwachsenenalter.",
                plate: 82),
        Chapter(year: "1840s",
                titleEN: "Woods full of peat and springs", titleDE: "Wälder voller Torf und Quellen",
                textEN: "Around Hayes she gathered fungi and carried them home to draw, dissect and classify. “We have woods full of peat and springs, we have thousands of acres of heath,” she wrote. Miss Wilhelmina Traill of Hayes Place let her use her greenhouse and often carried her specimens to Berkeley, and Charles Darwin, who lived a few miles away at Down House, called at the rectory to talk about mushrooms.",
                textDE: "Rund um Hayes sammelte sie Pilze und trug sie nach Hause, um sie zu zeichnen, zu zerlegen und zu bestimmen. „Wir haben Wälder voller Torf und Quellen, wir haben tausende Morgen Heide“, schrieb sie. Miss Wilhelmina Traill von Hayes Place ließ sie ihr Gewächshaus nutzen und überbrachte Berkeley oft ihre Proben, und Charles Darwin, der wenige Meilen entfernt in Down House lebte, besuchte das Pfarrhaus, um über Pilze zu sprechen.",
                plate: 72),
        Chapter(year: "1840s",
                titleEN: "Letters to Berkeley", titleDE: "Briefe an Berkeley",
                textEN: "She corresponded candidly with the Rev. Miles Joseph Berkeley, the leading British mycologist, who helped with identifications while she supplied him with finds. Berkeley named the genus Husseia after “my friend, Mrs Hussey, whose talents well deserve such a distinction”, and named Agaricus reedii after her sister Frances. The specimens they exchanged are now at Kew.",
                textDE: "Sie korrespondierte offen mit Pfarrer Miles Joseph Berkeley, dem führenden britischen Mykologen, der ihr beim Bestimmen half, während sie ihn mit Funden versorgte. Berkeley benannte die Gattung Husseia nach „meiner Freundin Mrs Hussey, deren Talente eine solche Auszeichnung wohl verdienen“ und benannte Agaricus reedii nach ihrer Schwester Frances. Die ausgetauschten Belege liegen heute in Kew.",
                plate: 36),
        Chapter(year: "1847",
                titleEN: "Two sisters, two hands", titleDE: "Zwei Schwestern, zwei Hände",
                textEN: "Her younger sister Frances Reed (1810–1872) drew alongside her. Most plates are signed on the stone, A.M.H. del. or F.R. del. Berkeley named Cortinarius reediae after Frances. The sisters' drawings also appeared, uncredited, in Charles Badham's Treatise on the Esculent Funguses of England (1847).",
                textDE: "Ihre jüngere Schwester Frances Reed (1810–1872) zeichnete an ihrer Seite. Die meisten Tafeln sind auf dem Stein signiert: A.M.H. del. oder F.R. del. Berkeley benannte Cortinarius reediae nach Frances. Zeichnungen der Schwestern erschienen auch, ohne Nennung, in Charles Badhams Treatise on the Esculent Funguses of England (1847).",
                plate: 12),
        Chapter(year: "1847",
                titleEN: "Illustrations of British Mycology", titleDE: "Illustrations of British Mycology",
                textEN: "She raised the money by subscription; Charles Darwin, the Astronomer Royal George Airy and the Bishop of Norwich were among the subscribers. Reeve Brothers published the first series of ninety hand-coloured lithographs. Its pages mix exact description with recipes, anecdotes and a firm conviction that hunting fungi in the open air was a fit pursuit for mothers and daughters. It earned less than she had hoped.",
                textDE: "Das Geld brachte sie über Subskriptionen auf; zu den Subskribenten gehörten Charles Darwin, der königliche Astronom George Airy und der Bischof von Norwich. Reeve Brothers veröffentlichte die erste Folge mit neunzig handkolorierten Lithografien. Die Seiten verbinden genaue Beschreibung mit Rezepten, Anekdoten und der festen Überzeugung, dass Pilzsuche im Freien eine angemessene Beschäftigung für Mütter und Töchter sei. Das Werk brachte weniger ein, als sie gehofft hatte.",
                plate: 1),
        Chapter(year: "1847",
                titleEN: "Ladies among the toadstools", titleDE: "Damen unter den Schwämmen",
                textEN: "In an age when a lady's brush was expected to keep to roses and sweet peas, the sisters turned theirs upon toadstools, upon rot and the dirt of the woodland floor. They stand among the first women in Britain to study fungi in earnest and to draw them for a work of science. Before 1850 only two women anywhere, Catharina Dörrien and Marie-Anne Libert, had given a fungus its name; Mrs Hussey, by the reckoning of the historians Sara Maroske and Tom May, came very near to being the third.",
                textDE: "In einer Zeit, da man vom Pinsel einer Dame Rosen und Wicken erwartete, wandten die Schwestern den ihren den Schwämmen zu, der Fäulnis und dem Erdreich des Waldbodens. Sie zählen zu den ersten Frauen in Britannien, die Pilze ernsthaft erforschten und für ein Werk der Wissenschaft zeichneten. Vor 1850 hatten weltweit erst zwei Frauen, Catharina Dörrien und Marie-Anne Libert, einem Pilz seinen Namen gegeben; Mrs Hussey, so rechnen die Historiker Sara Maroske und Tom May, wäre um ein Haar die dritte gewesen.",
                plate: 3),
        Chapter(year: "1848",
                titleEN: "A pen that paid", titleDE: "Eine Feder, die sich bezahlt machte",
                textEN: "She wrote for The Surplice, a paper edited by her husband, and anonymously published “Matrimony” in Fraser's Magazine in 1848–49, a story that satirised the realities of Victorian marriage. Writing, she told Berkeley, “pays well – much better than Mycology”.",
                textDE: "Sie schrieb für The Surplice, ein von ihrem Mann herausgegebenes Blatt, und veröffentlichte 1848–49 anonym „Matrimony“ in Fraser's Magazine, eine Erzählung, die die Wirklichkeit der viktorianischen Ehe verspottete. Schreiben, so schrieb sie an Berkeley, „zahlt sich gut aus, viel besser als Mykologie“.",
                plate: 24),
        Chapter(year: "1853",
                titleEN: "A last journey", titleDE: "Eine letzte Reise",
                textEN: "Illness ran through the family in the 1840s, and in 1851 her favourite sister Catherine died suddenly. In August 1853 she travelled to Paris with her son John, apparently to recover. She died there on 26 August 1853, aged 48, following a stroke, at the Charenton asylum near Paris.",
                textDE: "In den 1840er-Jahren war die Familie immer wieder krank, und 1851 starb plötzlich ihre Lieblingsschwester Catherine. Im August 1853 reiste sie mit ihrem Sohn John nach Paris, offenbar zur Erholung. Dort starb sie am 26. August 1853 im Alter von 48 Jahren nach einem Schlaganfall in der Anstalt Charenton bei Paris.",
                plate: 39),
        Chapter(year: "1855",
                titleEN: "The second series", titleDE: "Die zweite Folge",
                textEN: "A second volume had been planned with sixty plates. Fifty were finished, and Lovell Reeve published them in 1855, two years after her death.",
                textDE: "Ein zweiter Band mit sechzig Tafeln war geplant. Fünfzig wurden fertig, und Lovell Reeve veröffentlichte sie 1855, zwei Jahre nach ihrem Tod.",
                plate: 90),
        Chapter(year: "Today",
                titleEN: "Rediscovered", titleDE: "Wiederentdeckt",
                textEN: "Her letters to Berkeley have been published and she now has an entry in the Oxford Dictionary of National Biography. In 2005 she was one of twelve artists in “Women's Work”, the exhibition of the Linda Hall Library and the Missouri Botanical Garden Library. A four-volume manuscript of 163 original watercolours survives.",
                textDE: "Ihre Briefe an Berkeley sind veröffentlicht, und sie hat einen Eintrag im Oxford Dictionary of National Biography. 2005 war sie eine von zwölf Künstlerinnen in „Women's Work“, der Ausstellung der Linda Hall Library und der Missouri Botanical Garden Library. Ein vierbändiges Manuskript mit 163 Original-Aquarellen ist erhalten.",
                plate: 86)
    ]

    static let quotes: [Quote] = [
        Quote(text: "I am always under the uncomfortable impression that the thing that I am doing is not the right thing to be doing.",
              sourceEN: "Letter, 1849", sourceDE: "Brief, 1849"),
        Quote(text: "We have woods full of peat and springs, we have thousands of acres of heath.",
              sourceEN: "Letter to M. J. Berkeley", sourceDE: "Brief an M. J. Berkeley"),
        Quote(text: "On making a careful section (which those feminine implements, scissors, will execute far better than a knife)…",
              sourceEN: "Plate II, 1847", sourceDE: "Tafel II, 1847"),
        Quote(text: "It is an exact portrait, not humoured in the least into a fancied resemblance.",
              sourceEN: "Plate XXVI, the giant puffball", sourceDE: "Tafel XXVI, der Riesenbovist"),
        Quote(text: "Happily for the gourmand, however unlike it may be to itself, it is still less like anything else.",
              sourceEN: "Plate LXXXI, the penny bun", sourceDE: "Tafel LXXXI, der Steinpilz"),
        Quote(text: "[Writing] pays well – much better than Mycology.",
              sourceEN: "Letter to M. J. Berkeley", sourceDE: "Brief an M. J. Berkeley")
    ]

    struct Honour: Identifiable {
        let id = UUID()
        let name: String
        let textEN: String, textDE: String
        var text: String { Lang.pick(textEN, textDE) }
    }

    static let honours: [Honour] = [
        Honour(name: "Husseia", textEN: "Genus named by Berkeley for Anna Maria Hussey.", textDE: "Von Berkeley nach Anna Maria Hussey benannte Gattung."),
        Honour(name: "Agaricus reedii", textEN: "Named by Berkeley for Frances Reed (Second Series, plate XLV); later Cortinarius reediae.", textDE: "Von Berkeley nach Frances Reed benannt (zweite Serie, Tafel XLV); später Cortinarius reediae.")
    ]
}
