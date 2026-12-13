# Aufruf nach quarto render mit Rscript --vanilla pruefung/bericht.R
# Vergleich der neu berechneten Resultate mit den abgedruckten Tabellen
# des Vorabzugs. Zahlen in diesem Skript sind ausschließlich Prüfsollwerte.
if (!file.exists("_arbeit/bericht.rds")) stop("Zuerst quarto render ausführen.")
b <- readRDS("_arbeit/bericht.rds")
stopifnot(identical(tools::md5sum(names(b$md5)), b$md5))
message(R.version.string)
print(b$md5)
abgleich <- function(ort, neu, alt, schritt = 1) {
  stopifnot(length(neu) == length(alt), all(is.finite(neu)))
  fehler <- which(abs(neu - alt) > schritt / 2 + 1e-8)
  if (length(fehler)) {
    j <- fehler[1]
    stop(ort, " | Position ", j, " | R ", neu[j], " | Vorabzug ", alt[j])
  }
}

# 1. Referenzwerte und abgedruckte Kennwerte nach Farbtemperatur.
t <- b$niveau
stopifnot(all(t$kelvin == c(2200,2700,3000,3500,4000,5000,5700,6500)))
abgleich("Referenz", t$ref, c(117,122,126,131,136,136,136,131), 0)
abgleich("Anzahl", t$n, c(0,111,559,78,882,24,9,22), 0)
abgleich("Median", t$mitte[c(2:6,8)], c(99,122,123,136.5,173,170),
         c(1,1,1,.1,1,1))
k <- subset(b$nach_ra, n >= 6 & kelvin != 5700)
abgleich("Median je Klasse", k$mitte, c(99,131,116,146,118,146,125,178,170))
abgleich("Anteil je Klasse", 100 * k$anteil, c(19,62,25,57,21,65,27,89,100))
stopifnot(sum(t$n) == 1685, sum(t$erreicht, na.rm = TRUE) == 779,
          identical(b$lage4$n, c(882L, 412L)))
abgleich("Median nach Gewichtung", b$lage4$mitte, c(136.5,132.2), .1)
abgleich("Anteil an der Referenz", 100 * b$klassen$relation, c(107,91))
message("Fallzahlen, Referenzwerte, Mediane und Anteile nach Farbtemperatur bestätigt.")

# 2. Die alten Bootstrap-Einstellungen sind unbekannt. Die Differenzen
# zwischen neu berechneten und berichteten Intervallgrenzen offen ausgeben.
alt <- data.frame(kelvin = c(2700,3000,3500,4000,5000,6500),
                  von = c(91,121,114,134,150,159), bis = c(105,125,128,139,180,175))
grenzen <- merge(alt, b$einzeln, by = "kelvin", all.x = TRUE)
stopifnot(!anyNA(grenzen))
message("Frühere Grenzen (von, bis) und Neuberechnung (unten, oben) in lm/W")
print(round(grenzen, 2))

# 3. Abgedruckte Gruppen der Variantenvergleiche und zentrale Quotienten.
v <- subset(b$kurve, n >= 5 & !is.na(ref))
abgleich("Anzahl je Vergleichsgruppe", v$n, c(75,196,206,7,48,13,5,8,14), 0)
abgleich("Relative Referenz", 100 * v$soll, c(90,93,93,96,96,100,100,100,96))
abgleich("Verlauf", 100 * v$mitte, c(90,95,95,93,98,98,96,98,100))
abgleich("Ra und Tunable White", 100 * c(b$ra_lage$mitte, b$tw_lage$mitte), c(87,89))
stopifnot(sum(b$kurve$n) == 575, b$ra_lage$n == 70, b$tw_lage$n == 91)
message("Vergleiche bestätigt. Größter Abstand der abgedruckten Gruppenmediane in Prozentpunkten")
print(max(abs(v$differenz)))
message("Einzelvergleiche in Abbildung 3 oberhalb der alten Achse des Vorabzugs")
print(sum(b$cct$quotient[b$cct$kelvin %in% t$kelvin] > 1.12))

# 4. Sämtliche abgedruckten Typkennwerte, abwechselnd Klasse 80 und 90.
typen <- c("Lichtband", "Halle", "Steh", "Einbau", "Pendel direkt/indirekt",
           "Anbau", "Pendel direkt", "Downlight", "Asymmetrisch", "Lichtdecke")
ordnen <- function(d) {
  x <- d[order(match(d$typ, typen), d$ra), ]
  stopifnot(all(x$typ == rep(typen, each = 2)), all(x$ra == rep(c(80,90), 10)))
  x
}
a <- ordnen(b$absolut)
r <- ordnen(b$relativ)
stopifnot(sum(a$n) == 1686, sum(r$n) == 1685)
abgleich("Typ, Median", a$mitte,
         c(175,146,164,128,142,129,138,133,139,121,130,117,126,114,122,111,120,96,84,70))
abgleich("Typ, relative Mediane", 100 * r$mitte,
         c(130,108,121,95,107,100,104,101,105,94,99,89,94,87,93,85,91,76,62,54))
abgleich("Typ, Anteile", 100 * r$anteil,
         c(99,100,96,25,76,49,67,52,65,20,49,25,38,23,34,19,25,7,0,0))
abgleich("Typ, Quartilsabstände", a$iqr[1:18],
         c(25,8,25,13,18,30,33,24,26,16,26,31,26,36,26,29,18,31))
message("Typentabelle bestätigt. Spannweite der Variationskoeffizienten in Prozent")
print(rbind(alle = 100 * range(a$cv), ab_zehn = 100 * range(a$cv[a$n >= 10])))
message("Erklärte Streuung in Prozent, Vorabzug und neue Modelle")
print(data.frame(Vorabzug = c(42,47,50,50,60), neu = round(100 * b$anpassung$R2, 2)))
stopifnot(abs(sum(b$shapley) - b$anpassung$R2[3]) < 1e-10,
          abs(b$anpassung$R2[5] - .594914) < 1e-5)
message("Prüfung der Tabellen abgeschlossen.")

# 5. Alle nach Klassen getrennten Paarvergleiche der neuen Downloadtabelle
# auf die ursprünglichen Zellwerte zurückführen, auch bei vertauschter Reihenfolge.
csv <- read.csv("docs/ergebnisse/typvergleiche_je_klasse.csv", fileEncoding = "UTF-8")
stopifnot(nrow(csv) == 64, sum(is.na(csv$p_gh_fam)) == 7,
          all((csv$beide_gh == "nicht geprüft") == is.na(csv$p_gh_fam)))
paar_id <- function(a, b) paste(pmin(a, b), pmax(a, b), sep = "/")
for (klasse in c(80, 90)) {
  x <- subset(csv, ra == klasse)
  alt <- readxl::read_excel("daten/ANOVA_Leuchtentypen.xlsx", paste0("Paare Ra", klasse))
  alt <- alt[!is.na(alt[["Typ B"]]), ]
  idx <- match(paar_id(x$A, x$B), paar_id(alt[["Typ A"]], alt[["Typ B"]]))
  stopifnot(!anyNA(idx), !anyDuplicated(idx), length(idx) == nrow(alt))
  for (j in 1:3) {
    neu <- x[[3 + j]]
    soll <- alt[[5 + j]][idx]
    stopifnot(identical(is.na(neu), is.na(soll)),
              all(abs(neu - soll) < 1e-8, na.rm = TRUE))
  }
}
message("64 Paarvergleiche nach Klasse samt fehlenden Werten bestätigt.")

# 6. Marktüberblick und Rechenbeispiel direkt aus den Quelldaten prüfen.
daten <- readxl::read_excel("daten/Leuchtenlichtausbeuten_Recherche.xlsx",
                             sheet = "Daten", guess_max = 5000)
fest <- subset(daten, `verwendet (1/0)` == 1 & `Tunable White` == "nein")
eta <- with(fest, `Lichtstrom [lm]` / `Leistung [W]`)
eta[is.na(eta)] <- fest[["lm/W (Quelle)"]][is.na(eta)]
stopifnot(length(eta) == b$markt$n, all(is.finite(eta)),
          b$markt$n + b$n_tw == b$n_daten, sum(b$markt_k$n) == b$markt$n,
          b$markt$familien == nrow(unique(fest[c("Hersteller", "Familie")])))
abgleich("Marktquartile", unlist(b$markt[c("q1","mitte","q3")]),
         quantile(eta, c(.25, .5, .75)), 1e-8)
for (k in b$markt_k$kelvin) {
  werte <- eta[fest[["CCT [K]"]] == k]
  z <- subset(b$markt_k, kelvin == k)
  stopifnot(length(werte) == z$n, abs(median(werte) - z$mitte) < 1e-8)
}
for (art in b$typ4$typ) {
  werte <- eta[fest[["CCT [K]"]] == 4000 & fest[["Ra-Klasse"]] == 80 & fest$Typ == art]
  z <- subset(b$typ4, typ == art)
  stopifnot(length(werte) == z$n, abs(median(werte) - z$mitte) < 1e-8,
            abs(4000 / median(werte) - z$watt) < 1e-8)
}
soll <- t$ref[match(b$cct$kelvin, t$kelvin)] / t$ref[t$kelvin == 4000]
abstand <- na.omit(100 * (b$cct$quotient - soll))
stopifnot(length(abstand) == b$abstaende$n,
          sum(abs(abstand) > 10) == b$abstaende$mehr_als_zehn)
message("Marktübersicht, Leistungsschätzungen und Einzelabstände bestätigt.")
