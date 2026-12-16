# Lichtausbeute von LED-Innenleuchten

**Marktrecherche 2026 · Datenstand 6. Dezember 2026**

[Version 1.0.0](https://github.com/mawa-things/Review-Leuchtenlichtausbeute_2026/releases/tag/v1.0.0) · [DOI 10.5281/zenodo.25280127](https://doi.org/10.5281/zenodo.25280127)

Mathias Wambsganß ([ORCID 0009-0001-5887-7169](https://orcid.org/0009-0001-5887-7169)) und Johannes Zauner ([ORCID 0000-0003-2171-4566](https://orcid.org/0000-0003-2171-4566))

Wie viel Licht liefern LED-Innenleuchten pro Watt? Die Marktrecherche umfasst **1.829 Varianten von 40 Herstellern und Marken**. Wir vergleichen Leuchtentypen, Farbtemperaturen und Farbwiedergabeklassen und untersuchen, wie stark die Verteilung der Produktfamilien und Marken die Ergebnisse beeinflusst.

Bei den 1.686 Varianten mit fester Farbtemperatur beträgt der Median **128,8 lm/W**. Die mittlere Hälfte liegt zwischen 111,9 und 147,1 lm/W. Auch bei gleicher Farbtemperatur und Ra-Klasse unterscheiden sich die Leuchtentypen. Bei 4.000 K und Ra-Klasse 80 erreichen Lichtbänder im Median 177,2 lm/W und Downlights 125,0 lm/W. Wir betrachten die 143 Tunable-White-Varianten gesondert. Die Stichprobe ist gezielt ausgewählt und nicht nach Verkaufszahlen gewichtet.

## Bericht und Analyse

**[Onlinebericht](https://mawa-things.github.io/Review-Leuchtenlichtausbeute_2026/)** · [R-Supplement](https://mawa-things.github.io/Review-Leuchtenlichtausbeute_2026/analyse.html) · [Archivierte Fassung auf Zenodo](https://doi.org/10.5281/zenodo.25280127)

**[Bericht als PDF](docs/Lichtausbeute_LED-Innenleuchten_2026.pdf)** · [Word-Datei](docs/Lichtausbeute_LED-Innenleuchten_2026.docx) · [Gesamtes Projekt als ZIP](https://github.com/mawa-things/Review-Leuchtenlichtausbeute_2026/archive/refs/heads/main.zip)

Die PDF-Fassung enthält den vollständigen Bericht mit vier Vektorgrafiken, zwei Tabellen und Literaturverzeichnis. Die Word-Fassung lässt sich direkt bearbeiten.

Für die **Offline-Version** das ZIP-Archiv entpacken und [docs/index.html](docs/index.html) im Browser öffnen. Über **Supplement · R-Analyse** gelangt man zur [Auswertung mit Datenaufbereitung, Tests und R-Code](docs/analyse.html). Beide Seiten und die Downloads im Ordner `docs/` funktionieren offline. Externe Quellen und ORCID-Profile benötigen eine Internetverbindung.

![Lichtausbeute nach Leuchtentyp und Ra-Klasse. Die Mediane der Klasse 80 reichen von etwa 84 lm/W bei Lichtdecken bis 175 lm/W bei Lichtbändern.](docs/abbildungen/01_leuchtentypen.png)

Die Buchstaben beziehen sich auf Tukey-Vergleiche der Mittelwerte innerhalb derselben Ra-Klasse auf Variantenebene. Die wiederholte Erfassung ähnlicher Varianten derselben Familie begrenzt die Aussagekraft. Das Supplement zeigt Vergleichsrechnungen mit Familienmedianen und gemischten Modellen.

## Dateien

| Pfad | Inhalt |
| --- | --- |
| [index.qmd](index.qmd) | Marktübersicht, Ergebnisse, Planungsbeispiel und Referenzvergleich |
| [analyse.qmd](analyse.qmd) | R-Analyse mit knitr, vom Import bis zur Ergebnisübergabe |
| [daten](daten/) | Unveränderte Recherche und ANOVA-Auswertung, mit Beschreibung der Variablen |
| [docs](docs/) | Website mit Bericht, Supplement, [PDF](docs/Lichtausbeute_LED-Innenleuchten_2026.pdf) und [Word-Datei](docs/Lichtausbeute_LED-Innenleuchten_2026.docx) |
| [docs/abbildungen](docs/abbildungen/) | Vier neu berechnete Abbildungen in PDF, SVG und PNG, davon zwei zusätzlich in Schwarzweiß |
| [literatur.bib](literatur.bib) | Methodenliteratur, Normen und Softwarezitate |
| [vorlagen](vorlagen/) | Word-Formatvorlage, Typst-Layout und Linkziele für das PDF |
| [R](R/) | Zeichenfunktionen, Word-Formatierung und Zusammenstellung der Downloads |
| [docs/ergebnisse](docs/ergebnisse/) | Kennwerte und Typvergleiche als CSV |
| [pruefung](pruefung/) | Abgleich mit dem Vorabzug, Quellenkonflikte und Prüfskripte |

Als Anwendung prüfen wir, wie gut sich die elektrische Leistung mit je einem Wert pro Farbtemperatur schätzen lässt. Die acht Referenzwerte stammen aus den Planungsbeispielen in [*Licht richtig planen. Human Centric Lighting verstehen und umsetzen*](https://shop.huethig.de/Licht-richtig-planen/978-3-8101-0690-2) von Dieter Lang, Peter Dehoff, Mathias Wambsganß und Johannes Zauner. Hüthig kündigt die erste Auflage für den 8. Februar 2027 an.

| Ausgabe bei Hüthig | ISBN |
| --- | --- |
| [Buch](https://shop.huethig.de/Licht-richtig-planen/978-3-8101-0689-6) | 978-3-8101-0689-6 |
| [E-Book (PDF)](https://shop.huethig.de/Licht-richtig-planen/978-3-8101-0690-2) | 978-3-8101-0690-2 |
| [Buch und E-Book](https://shop.huethig.de/Licht-richtig-planen/978-3-8101-0691-9) | 978-3-8101-0691-9 |

## Reproduktion

Vom Projektordner aus mit Quarto und R ausführen. Die Befehle benötigen weder Excel noch Zugriff auf die Herstellerseiten.

```sh
quarto render
Rscript --vanilla pruefung/bericht.R
Rscript --vanilla pruefung/anova.R
```

Quarto führt zuerst das Supplement aus. Der Bericht übernimmt die Ergebnisse aus `_arbeit/bericht.rds` und prüft die Eingaben anhand ihrer Prüfsummen. Der vollständige Lauf erzeugt die Website in `docs/`, beide Berichtsexporte, alle Grafiken und die CSV-Dateien neu. Für die Weitergabe der Offline-Fassung genügt der Ordner `docs/`. Die temporären Verzeichnisse `_arbeit/` und `.quarto/` entstehen beim nächsten Durchlauf neu.

Für das PDF verwendet Quarto [Typst](https://quarto.org/docs/output-formats/typst.html). Die Datei `vorlagen/typst-show.typ` regelt den A4-Satz. `vorlagen/pdf.lua` verlinkt die Methoden im PDF mit den entsprechenden Abschnitten in `analyse.qmd` auf GitHub.

Der Word-Export verwendet die A4-Vorlage in `vorlagen/`. `R/word.R` setzt die Autorenangaben, die Word-Tabellen und die lokalen Links. Für den Offline-Zugriff auf das verlinkte Supplement die Word-Datei zusammen mit dem übrigen Ordner `docs/` aufbewahren. Quarto erzeugt das Literaturverzeichnis aus `literatur.bib` im Chicago-Autor-Jahr-Stil. Die Prüfskripte vergleichen die Rechnungen mit den Tabellen der Arbeitsmappen. Bekannte Abweichungen sind im [Prüfprotokoll](pruefung/README.md) erklärt.

Getestet mit Quarto 1.9.37, Typst 0.14.2 und R 4.6.1 auf macOS. Verwendet wurden knitr 1.51, rmarkdown 2.31, readxl 1.5.0, dplyr 1.2.1, tidyr 1.3.2, lme4 2.1.0, gt 1.3.0, ragg 1.5.0, svglite 2.2.2, yaml 2.3.12, xml2 1.6.0 und zip 3.0.1. Für die Grafiken werden Arial und die Cairo-Unterstützung von R benötigt. Das PDF verwendet Libertinus Serif und Arial. Ersatzschriften können den Umbruch verändern.

Bei Bedarf die fehlenden R-Pakete vor dem ersten Lauf installieren.

```r
pakete <- c("knitr", "rmarkdown", "readxl", "dplyr", "tidyr", "lme4",
            "gt", "ragg", "svglite", "yaml", "xml2", "zip")
fehlen <- setdiff(pakete, rownames(installed.packages()))
if (length(fehlen)) install.packages(fehlen)
```

## Danksagung

Wir danken Peter Dehoff und Dieter Lang für ihre Rückmeldungen zu einer frühen Fassung des Berichts. Dieter Lang danken wir außerdem für die Recherche der Referenzwerte im Jahr 2024.

## KI-Unterstützung

Claude (Anthropic) unterstützte die Marktrecherche und die Ausarbeitung des Berichts. Codex (OpenAI) unterstützte den Abgleich von Quellen und Bericht, die Textredaktion, die Programmierung der R-Analyse und die Erstellung der Abbildungen.

Wir haben die Kennwerte und Grafiken mit R aus den erfassten Produktdaten berechnet. Die Verantwortung für Datenauswahl, Interpretation und Schlussfolgerungen liegt bei den Autoren.

## Nutzung und Zitation

### Zitiervorschlag

> Wambsganß, Mathias, und Johannes Zauner. 2026. *Lichtausbeute von LED-Innenleuchten – Marktrecherche 2026*. Version 1.0.0. Datensatz mit Bericht und R-Supplement. Zenodo. <https://doi.org/10.5281/zenodo.25280127>.

Bei einzelnen Tabellen oder Abbildungen nennen Sie zusätzlich den Dokumentteil und die Nummer. Wenn Sie einen anderen Stand aus dem Repository verwenden, verlinken Sie den zugehörigen Commit.

Der DOI im Zitiervorschlag bezeichnet die am 16. Dezember 2026 archivierte Version 1.0.0. Für einen Verweis auf das Werk über alle Versionen hinweg verwenden Sie <https://doi.org/10.5281/zenodo.25280126>.

[Zitierdaten (CITATION.cff)](CITATION.cff) · Beide HTML-Seiten stellen den BibTeX-Eintrag zum Kopieren bereit.

### Lizenz und Weiterverwendung

Sie dürfen die eigenen Beiträge der Autoren zu Bericht, Datensammlung, R-Code und Abbildungen unter [Creative Commons Namensnennung 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/deed.de) teilen und bearbeiten, auch für kommerzielle Zwecke. Nennen Sie beide Autoren, verlinken Sie Quelle und Lizenz und kennzeichnen Sie Änderungen. Für verlinkte Herstellerunterlagen und eingebundene Software Dritter gelten die jeweiligen Nutzungsbedingungen.

[Vollständiger Lizenztext](LICENSE)
