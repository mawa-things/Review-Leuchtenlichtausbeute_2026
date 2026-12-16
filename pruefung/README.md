# Prüfprotokoll zur Marktrecherche 2026

Dieses Protokoll gehört zur [archivierten Fassung der Marktrecherche (Version 1.0.0, DOI 10.5281/zenodo.25280127)](https://doi.org/10.5281/zenodo.25280127).

**Prüfstand 13. Dezember 2026.** Ausgangspunkte waren der [Repository-Stand a5c1806](https://github.com/mawa-things/Review-Leuchtenlichtausbeute_2026/tree/a5c18062c95ccee94b5413d52bfcd4e635cc10fe), die zugehörigen Excel-Dateien, der [historische Vorabzug](https://github.com/mawa-things/Review-Leuchtenlichtausbeute_2026/blob/5ebe5d7013a5e29969f35ab1f28422c9a815c512/Bericht_Lichtausbeute_LED-Innenleuchten_2026_Vorabzug.pdf) und die kommentierte Berichtsfassung. Die Neuberechnung erfolgte in R. Beide Excel-Dateien sind unverändert. Die aktuelle Interpretation steht im [Bericht](../index.qmd), die Rechnungen im [Supplement](../analyse.qmd).

## Ergebnis in Kürze

Die Tabellen zu Lichtausbeute, Anteilen und Streuung lassen sich bis auf die angegebene Rundung reproduzieren. Der Median bei 4.000 K kommt der Referenz nahe. Seine genaue Lage hängt davon ab, ob Varianten oder Familien gleich gewichtet werden. Pauschale Aussagen zur Gleichheit, zu Produkteigenschaften und zur Unsicherheit einzelner Leuchten gehen über die Daten hinaus.

| Gegenstand | Befund und Konsequenz |
| --- | --- |
| Auswahl | Von 2.126 Zeilen bleiben nach 297 Ausschlüssen 1.829 Varianten aus 518 Familien und 40 Marken. Die 88 früher zusammengefassten ERCO-Ausschlüsse teilen sich auf 66 alte Datenblätter und 22 Großhandelseinträge auf. |
| Nenner | 143 Zeilen betreffen Tunable White. Von 1.686 festen Einstellungen aus 478 Familien fehlt für eine Schaltstufe bei 4.500 K die Referenz. Deshalb zählt Abbildung 1 eine Hallenleuchte mehr als Abbildung 4. 779 von 1.685 Varianten erreichen mindestens den Referenzwert. |
| Marktstichprobe | Die 1.686 Varianten mit fester Einstellung haben einen Median von 128,8 lm/W. Die mittlere Hälfte liegt zwischen 111,9 und 147,1 lm/W. Bei 4.000 K in Klasse 80 ergeben sich 177,2 lm/W für 82 Lichtbänder und 125,0 lm/W für 68 Downlights. |
| Farbwiedergabe | Die Klassen beruhen auf den Zuordnungen der Recherche. Bei 42 verwendeten Zeilen ist das separate Feld für die Quellenangabe zum Ra-Wert leer. Die Klassenmediane betragen 106,9 % und 90,5 % der jeweiligen Referenz. Bei gleichem Lichtstrom ergeben sich über die Kehrwerte 93,5 % bzw. 110,5 % der Referenzleistung. |
| 4.000 K | Median 136,5 lm/W für 882 Varianten, 132,2 lm/W für 412 Familienmediane, Referenz 136 lm/W. Wilcoxon ergibt p = 0,342 bzw. 0,031. Unter der schwächeren Annahme des Vorzeichentests ergeben sich p = 0,662 bzw. 0,068. Keines dieser Ergebnisse belegt Gleichwertigkeit. |
| Bootstrap | Die ursprünglichen Einstellungen sind unbekannt. Die Neuberechnung mit 5.000 Wiederholungen und Startwert 2026 liefert bei 4.000 K 133,8 bis 139,0 lm/W für einzelne Zeilen und 130,8 bis 141,9 lm/W für ganze Marken. Bei 3.000 K liegt die obere Grenze für Zeilen bei 124,4 statt der früher angegebenen 125 lm/W. |
| 2.700 K | 21 von 111 erreichen die Referenz. 110 gehören zur Klasse 90, 102 zur Gruppe Architektur/Design, 70 sind Downlights. Diese überlappenden Gruppen erlauben keine eindeutige Ursachenzuordnung. |
| Höhere Farbtemperaturen | Die Mediane bei 5.000 und 6.500 K liegen über der Referenz. Bei 5.700 K liegt der Median der neun Varianten mit 123 lm/W darunter. Für 2.200 K fehlt jede Beobachtung. |
| Vergleichsgruppen | Alle 575 Farbtemperatur-, 70 Farbwiedergabe- und 91 Tunable-White-Quotienten stimmen auf 0,05 Prozentpunkte mit den gespeicherten Werten überein. Hersteller, Familie, Typ und gerundete Leistung garantieren keine identische Bauweise. Teilweise verwenden mehrere Quotienten denselben Nenner. |
| Relative Kurve | Die größte Abweichung eines dargestellten Gruppenmedians beträgt 3,85 Prozentpunkte bei nur fünf Vergleichen. Die Begrenzung auf etwa drei Prozentpunkte traf weder für alle Mediane noch für Einzelwerte zu. Die neue Achse zeigt auch fünf zuvor abgeschnittene Einzelwerte. 29 der 574 Einzelvergleiche mit Referenz weichen um mehr als zehn Prozentpunkte ab. Die Linie in Abbildung 3 bezeichnet die relative Lichtausbeute. |
| Tunable White und Ra | Median der Quotienten 88,7 % bei Tunable White und 87,1 % bei Klasse 90 im Vergleich zu 80. Tunable White wurde mit festen Varianten derselben Familie und desselben Typs abgeglichen. Die Leistung und die Ra-Klasse können abweichen. Ein allgemein gültiger Abschlag lässt sich daraus nicht ableiten. |
| Typen und Streuung | Die auf ganze Zahlen gerundeten absoluten und relativen Mediane, Anteile und ausgewiesenen Quartilsabstände der Typentabelle stimmen. Die Variationskoeffizienten liegen bei 4,0 bis 25,7 %. Die frühere Spanne von etwa 10 bis 26 % gilt für Gruppen ab zehn Varianten. |
| Gewichtung | 207 der 296 Downlights in Klasse 90 stammen von ERCO. Der Median von 110,6 lm/W verändert sich auf 113,5 ohne ERCO und auf 112,1 bei gleichem Gewicht je Familie. Gleiches Familiengewicht ist keine Gewichtung nach Absatz. |

## Varianzanalysen und Modellannahmen

Die sieben Lichtdecken bleiben wegen der geringen Zahl außerhalb der Modelle. Für getrennte Vergleiche je Klasse berücksichtigt die historische Analyse zusätzlich nur Typen ab zehn Varianten. Im gemeinsamen Modell sind auch die vier Lichtbänder der Klasse 90 enthalten.

- **Getrennte Analysen.** Für Klasse 80 ergibt sich F = 86,95 bei 897 Varianten, für Klasse 90 F = 15,32 bei 778. Der medianzentrierte Levene-Test ergibt p = 0,138 und p = 0,0006. Die Aussage gleicher Varianzen in Klasse 80 war zu stark. Die Welch-Tests stützen Unterschiede zwischen Typen in beiden Klassen. Die Kruskal-Wallis-Statistiken weichen um weniger als 0,001 von den früheren Zahlen ab.
- **Fehler der alten Kennzeichnungen.** Bei Hallenleuchten in Klasse 90 stammen zwölf Varianten aus nur zwei Familien. Für alle sieben zugehörigen Familienvergleiche fehlen p-Werte. Dennoch steht im Blatt *Paare Ra90* in J2, J5 und J7 „ja“. Im Blatt *Übersicht* zeigt K17 „ab“. Diese Einträge sind für die Familienebene nicht verwertbar. Die [neue Ergebnistabelle](../docs/ergebnisse/typvergleiche_je_klasse.csv) weist die sieben Fälle als „nicht geprüft“ aus. Von 28 Paaren sind 21 auf beiden Ebenen prüfbar. Nur Downlight und Einbauleuchte erreichen auf beiden Ebenen p < 0,05. Die Buchstaben der Grafik beruhen ausschließlich auf den 36 und 28 nachgerechneten Tukey-Vergleichen der **Varianten**.
- **Gemeinsame Analyse.** Die 1.679 Varianten bilden 582 Kombinationen aus Familie, Typ und Klasse, die aus 475 Familien stammen. Bei 24 von 36 Paaren liegen die Holm-korrigierten p-Werte sowohl für Varianten als auch für die entsprechenden Gruppenmediane unter 0,05. Das trägt keine allgemeine Rangfolge aller Produkte. Die Typ-Ra-Wechselwirkung hängt vom Modell ab (p = 0,042 für Varianten, 0,449 für Gruppenmediane und 0,029 im gemischten Modell mit Farbtemperatur).
- **Erklärte Streuung.** R² steigt von 41,53 % für den Typ über 47,21 % mit Ra-Klasse auf 50,29 % mit Farbtemperatur. Mit Herstellergruppe sind es 50,34 %, mit einzelnen Marken 59,49 % (im Vorabzug rund 60 %). Die Shapley-Zerlegung des Dreifaktormodells ergibt 28,55, 12,02 und 9,72 Prozentpunkte. Der Unterschied der Klasse 90 zu 80 beträgt im Modell mit Typ −14,4 lm/W und unter zusätzlicher Berücksichtigung der Farbtemperatur −12,2 lm/W.
- **Familien und Marken.** In separaten Modellen entfallen 72,5 % der verbleibenden Varianz auf Familien bzw. 23,5 % auf Marken. Im gemeinsamen Modell sind es 62,2 % für Familien innerhalb der Marken, 10,8 % für Marken und 27,0 % für die Reststreuung. Für die zusätzliche Herstellergruppe ergibt sich p = 0,461 im linearen und p = 0,258 im gemischten Modell. Die Daten erlauben weder die Gleichsetzung der Gruppen noch eine belastbare Rangliste der Marken.
- **Planung.** Eine Reststandardabweichung von 19,31 lm/W ergibt keine einheitliche prozentuale Fehlergrenze für einzelne Leuchten. Die frühere Angabe ±28 %, die feste 10-%-Entscheidungsschwelle und pauschale Korrekturfaktoren wurden durch Szenarien mit Quartilen und ein Leistungsbeispiel ersetzt.

## Quellen, Bestand und Rechte

Die Prüfung umfasste die beiden erreichbaren Ausgangscommits, die enthaltenen Dateien und die internen Bestandteile der Arbeitsmappen. Gefunden wurden strukturierte Produktauszüge, Quellenverweise und Notizen, eigene Auswertungen und 16 Grafikdateien. Ein im ersten Commit vorhandener PDF-Bericht wurde im zweiten entfernt. Der Vorabzug und die [ursprünglichen Abbildungen](https://github.com/mawa-things/Review-Leuchtenlichtausbeute_2026/tree/5ebe5d7013a5e29969f35ab1f28422c9a815c512/abbildungen) bleiben in der Git-Historie zugänglich. Die neuen Abbildungen 1 bis 4 entsprechen inhaltlich den früheren Nummern 3, 1, 2 und 4.

Es gab keine Hinweise auf mitgelieferte Herstellerkataloge, originale Herstellerdatenblätter, Produktfotos, Lichtverteilungsdateien, eingebettete Objekte, Makros oder externe Excel-Arbeitsmappen. Auch die kommentierte Word-Fassung, das Buchmanuskript und das Buchcover gehören nicht zum Repository. Der Lizenzhinweis bezieht sich auf eigene Beiträge. Die Bestandsprüfung klärt keine individuellen Vertragsbedingungen oder Rechte an umfangreichen Auszügen aus fremden Datenbanken.

Alle 2.126 Quellenfelder sind befüllt. Manche enthalten mehrere Angaben, die ausgeschlossenen Zeilen 760 bis 765 enthalten Leerzeichen in den Verweisen. Die bloße Angabe eines Links bestätigt weder Erreichbarkeit noch Inhalt. Neben neueren Katalogen finden sich ältere Unterlagen, darunter eine Nimbus-Preisliste von 2022, sowie eingestellte Produkte. Die 277 im Blatt *Hinweise* genannten ERCO-Datenblätter sind nicht mitgeliefert. Die Anzahl der Dokumente und eine lückenlose Übereinstimmung aller Herstellerangaben sind daher nicht unabhängig bestätigt.

**[Elf gezielt ausgewählte Zeilen](./_quellen.md)** wurden anhand weiterer Quellen geprüft. Bei GRAU GX94-2 (Zeile 1576) stehen 147,96 lm/W aus Lichtstrom und Leistung neben 125 lm/W in den [Herstellerangaben](https://www.grau.art/products/xt-a-plus-t?variant=43277443006712&view=tech-spec). Die Differenz von 18,4 % überschreitet die in der Mappe genannte Ausschlussgrenze von 15 %. Die Hauptrechnung erhält die dokumentierte Auswahl, damit sie sich mit dem Vorabzug vergleichen lässt. Ohne diesen Eintrag sinkt der Median bei 3.500 K von 122,5 auf 121,0 lm/W. Bei 4.000 K bleibt er bei 136,5 lm/W. Ohne alle elf Prüfzeilen liegt er bei 136,6 lm/W. Die Gegenrechnungen sind im Supplement wiederholbar.

## Reproduktion und Nachweise

Die [Projektanleitung](../README.md) nennt die Programmversionen. Die Reihenfolge im Projektverzeichnis ist `quarto render`, danach `Rscript --vanilla pruefung/bericht.R` und `Rscript --vanilla pruefung/anova.R`. Die Prüfungen vergleichen gespeicherte Excel-Werte und die Zahlen des Vorabzugs mit R. Sie ändern keine Eingabedateien.

| Eingang im Ordner `daten/` | MD5 |
| --- | --- |
| `Leuchtenlichtausbeuten_Recherche.xlsx` | `d5f9029ad2e2895a4118263aece465da` |
| `ANOVA_Leuchtentypen.xlsx` | `7ef913fbdc4374d277e17a27d7b1b025` |

Die Bezeichnung „Referenzwert“ trennt die statistische Auswertung vom Anwendungsfall im Buch. Die acht im Vorabzug genannten Werte stimmen mit der Tabelle des Buchmanuskripts überein. Dieter Lang hat die acht Referenzwerte 2024 recherchiert. Die Ausgangsdaten dieser Recherche gehören nicht zum geprüften Bestand.
