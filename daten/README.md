# Daten und Variablen

Die Arbeitsmappen sind zusammen mit Bericht und R-Supplement auf [Zenodo (Version 1.0.0, DOI 10.5281/zenodo.25280127)](https://doi.org/10.5281/zenodo.25280127) archiviert.

Die beiden Excel-Dateien entsprechen dem Datenstand des [Vorabzugs](https://github.com/mawa-things/Review-Leuchtenlichtausbeute_2026/tree/a5c18062c95ccee94b5413d52bfcd4e635cc10fe). Die unveränderten Dateien halten fest, welche Werte, Ausschlüsse und statistischen Ausgaben damals vorlagen. Maßgeblich für die aktuelle Auswertung ist das [R-Supplement](../analyse.qmd). Das [Prüfprotokoll](../pruefung/README.md) beschreibt Abweichungen.

## Recherche

Im Blatt *Daten* der [Recherchemappe](Leuchtenlichtausbeuten_Recherche.xlsx) entspricht jede Zeile ab Zeile 2 einer erfassten Variante oder Einstellung. Die Excel-Zeilennummer erlaubt die Zuordnung zu den Quellenprüfungen. Mehrere Zeilen können zum selben Artikel gehören. Eine Familie wird über die Kombination aus Hersteller und Familienname bestimmt.

| Spalten | Felder und Verwendung |
| --- | --- |
| A bis D | Hersteller oder Marke, Segment, Familie, Artikel. Das Segment bezeichnet die Herstellergruppe der Recherche. |
| E und F | Typ und Lichtverteilung. Der Typ fasst Merkmale der Bauform, Montage und Lichtverteilung zusammen. |
| G und H | Ra-Klasse 80 oder 90 für die Auswertung und gesonderte Angabe zur Farbwiedergabe aus der Quelle, soweit vorhanden. |
| I bis K | Farbtemperatur (CCT) in Kelvin, Kennzeichen für Tunable White und angegebener Einstellbereich. Einzelne Schaltstufen zählen als feste Einstellungen. |
| L bis N | Leuchtenlichtstrom in lm, elektrische Leistung in W und Lichtausbeute in lm/W aus der Quelle. R bildet den Quotienten aus L und M und greift bei fehlenden Angaben auf N zurück. |
| O bis Q | Modullichtstrom, Modulleistung und Blendungsangabe (UGR), soweit erfasst. Sie fließen nicht in die Berechnung der Leuchtenlichtausbeute ein. |
| R bis T | Quellenverweis, Bemerkung und Erhebungsrunde. Die Quellenverweise können mehrere Angaben enthalten. |
| U bis W | Gerundete Lichtausbeute, dokumentierter Ausschlussgrund und Verwendung (1 eingeschlossen, 0 ausgeschlossen). R verwendet U zur Rundungskontrolle. |

Die Blätter *Auswertung* und *Segmente* enthalten frühere Zusammenfassungen. *Farbtemperatur*, *Ra-Vergleich* und *Tunable White* dienen dem Abgleich der rekonstruierten Quotienten. *Hinweise* dokumentiert die Erhebung und die damaligen Regeln. Für die Reproduktion werden die gespeicherten Werte eingelesen. Eine Neuberechnung von Excel-Formeln ist nicht erforderlich.

## Frühere Varianzanalyse

Die [ANOVA-Arbeitsmappe](ANOVA_Leuchtentypen.xlsx) enthält einen Auszug der 1.686 festen Einstellungen, eine Übersicht, drei Vergleichsblätter und eine Methodenbeschreibung. Die Übersicht liefert die ursprüngliche Buchstabenschreibweise für Abbildung 1. R prüft diese Schreibweise für jede Ra-Klasse gegen alle Tukey-Vergleiche der Varianten. **In der Familienauswertung der Klasse 90 sind die Kennzeichnungen für Hallenleuchten fehlerhaft.** Details und die betroffenen Zellen stehen im [Prüfprotokoll](../pruefung/README.md).

## Neu berechnete Tabellen

Die [CSV-Dateien](../docs/ergebnisse/) verwenden UTF-8, Kommas als Feldtrenner, einen Dezimalpunkt und `NA` für fehlende oder nicht definierte Werte. Ein Quotient oder Anteil von 1 entspricht 100 %.

- [Marktdaten nach Farbtemperatur](../docs/ergebnisse/markt_farbtemperatur.csv) enthält für alle festen Einstellungen die Anzahl der Varianten, Familien und Marken sowie Quartile und Median der Lichtausbeute in lm/W. Bei 4.500 K ist nur ein Einzelwert vorhanden.
- [Marktdaten nach Leuchtentyp](../docs/ergebnisse/markt_leuchtentypen.csv) enthält je Typ und Ra-Klasse die Quartile, den Median und den Interquartilsabstand (`iqr`) in lm/W, die Anzahl der Varianten und Familien sowie den Variationskoeffizienten (`cv`).
- [Referenzvergleich nach Farbtemperatur](../docs/ergebnisse/farbtemperatur.csv) enthält den Referenzwert (`ref`), Fallzahl (`n`), Quartile (`q1`, `mitte` für den Median, `q3`) in lm/W, Familienzahl, Anzahl (`erreicht`) und Anteil der Varianten mit mindestens der Referenzlichtausbeute.
- [Referenzquotienten](../docs/ergebnisse/referenzquotienten.csv) enthält für jede Kombination aus Typ und Ra-Klasse die Quartile der individuellen Quotienten und den Anteil der Varianten mit einem Quotienten von mindestens 1.
- [Typvergleiche](../docs/ergebnisse/typvergleiche.csv) enthält je Typenpaar A und B die geschätzte Mittelwertdifferenz A minus B in lm/W bei gleicher Ra-Klasse und den nach Holm korrigierten p-Wert. `var` bezeichnet einzelne Varianten und `fam` die Mediane je Familie, Typ und Ra-Klasse.
- [Typvergleiche nach Ra-Klasse](../docs/ergebnisse/typvergleiche_je_klasse.csv) enthält den Tukey-Test für Varianten und die Games-Howell-Tests für Varianten bzw. Gruppenmediane. `beide_gh` zeigt, ob die p-Werte beider Games-Howell-Tests unter 0,05 liegen. Bei fehlendem Familienvergleich steht dort „nicht geprüft“. Durch numerische Rundung können sehr kleine p-Werte als 0 erscheinen.
