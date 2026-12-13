# Geometrie, Farbpalette und Schrift der Vorlagen vom 6. Dezember 2026.
# Nur die Anordnung der Grafikelemente ist festgelegt. Alle Daten, Quartile,
# Antennen und geprüften Buchstaben kommen aus dem R-Supplement.
library(grid)
blau <- "#1F4E79"
rost <- "#B5502A"
grau <- "#555555"
palette_typ <- c(Lichtband = blau, Halle = "#6A3D9A", Steh = "#8C564B",
                 "Pendel direkt/indirekt" = "#E08E5A", Einbau = "#2E7D63",
                 Anbau = "#7FB069", "Pendel direkt" = rost, Downlight = "#C08A00",
                 Asymmetrisch = "#0E8FA0", Lichtdecke = "#9C755F")
namen <- c(Lichtband = "Lichtband", Halle = "Hallen-\nleuchte", Steh = "Steh-\nleuchte",
           "Pendel direkt/indirekt" = "Pendel-\nleuchte\ndirekt/\nindirekt",
           Einbau = "Einbau-/\nEinlege-\nleuchte", Anbau = "Anbau-\nleuchte",
           "Pendel direkt" = "Pendel-\nleuchte\ndirekt", Downlight = "Downlight",
           Asymmetrisch = "Asymme-\ntrische\nLeuchte", Lichtdecke = "Licht-\ndecke")

# Für alle drei Ausgabegeräte dasselbe Gestaltungsraster wie bei 200 dpi.
# Ursprung links oben, Seitenbreite 16 cm. Schriftgrößen in Punkt.
strich <- function(x, y, x2, y2, farbe = "black", dicke = 1.5) {
  grid.segments(x, y, x2, y2, default.units = "native",
                gp = gpar(col = farbe, lwd = dicke * 96/200, lineend = "butt"))
}
textzeile <- function(x, y, wert, pt = 7.5, farbe = "black", h = .5,
                      fett = FALSE, winkel = 0) {
  grid.text(wert, x, y, hjust = h, vjust = .5, rot = winkel, default.units = "native",
            gp = gpar(fontfamily = "Arial", fontface = if (fett) "bold" else "plain",
                      fontsize = pt, col = farbe))
}
rechteck <- function(x, y, breite, hoehe, innen, rand, dicke = 2.5) {
  grid.rect(x, y, breite, hoehe, default.units = "native",
            gp = gpar(fill = innen, col = rand, lwd = dicke * 96/200, linejoin = "mitre"))
}
punkt <- function(x, y, r, innen, rand = NA, dicke = 1.6) {
  if (length(y)) grid.circle(x, y, r = unit(r/200, "in"),
                             default.units = "native",
                             gp = gpar(fill = innen, col = rand, lwd = dicke * 96/200))
}

# Die Koordinatenumrechnung nutzt volle Präzision, auch bei Prozentwerten.
skala <- function(minimum, maximum, oben, unten) {
  function(x) unten - (x - minimum) / (maximum - minimum) * (unten - oben)
}
achsen <- function(x0, x1, oben, unten, y, stufen, titel, prozent = FALSE, links = 31) {
  strich(x0, y(stufen), x1, y(stufen), "#DDDDDD", 1.35)
  strich(x0, oben, x0, unten)
  strich(x0, unten, x1, unten)
  strich(x0 - 9, y(stufen), x0, y(stufen))
  labels <- if (prozent) paste0(round(100 * stufen), " %") else stufen
  textzeile(x0 - 19, y(stufen), labels, 8.5, h = 1)
  textzeile(links, (oben + unten)/2, titel, 8.5, winkel = 90)
}

box <- function(d, x, y, breite, innen, rand, medianfarbe, symbol = "Kreis") {
  if (d$n < 6) {
    werte <- y(d$punkte[[1]])
    if (symbol == "Kreis") punkt(x, werte, 4.9, innen, rand, 2.6)
    if (symbol == "Quadrat") rechteck(x, werte, 11, 11, innen, rand, 2.6)
    if (symbol == "Kreuz") {
      rechteck(x, werte, 5, 13, innen, rand, 1.8)
      rechteck(x, werte, 13, 5, innen, rand, 1.8)
      rechteck(x, werte, 5, 6, innen, NA)
    }
  } else {
    kappen <- y(c(d$unten, d$oben))
    strich(x, kappen[1], x, kappen[2], rand, 2.2)
    strich(x - breite/4, kappen, x + breite/4, kappen, rand, 2.2)
    rechteck(x, y((d$q1 + d$q3) / 2), breite, abs(y(d$q3) - y(d$q1)), innen, rand)
    strich(x - breite/2, y(d$mitte), x + breite/2, y(d$mitte), medianfarbe, 3.9)
    punkt(x, y(d$punkte[[1]]), 3.5, innen, rand, 1.8)
  }
  textzeile(x, y(d$maximum) - 13, paste0("n=", d$n), 6.3, grau)
}

abb_temperatur <- function(b) {
  y <- skala(30, 230, 78, 531.5)
  achsen(113.4, 1247.4, 78, 531.5, y, seq(40, 220, 20), "Leuchtenlichtausbeute in lm/W")
  textzeile(113.4, 47, "Referenzwerte und Marktstichprobe je Farbtemperatur (alle Leuchtentypen, ohne Tunable White)",
            8.5, "#222222", 0, TRUE)
  x <- 113.4 + (seq_len(nrow(b$referenz)) - .5) * 1134 / nrow(b$referenz)
  strich(x, 531.5, x, 541)
  textzeile(x, 560, paste0(zahl(b$referenz$kelvin, 0), " K"))
  textzeile(x[1], c(437, 457), c("keine", "Marktdaten"), 6.5, grau)
  for (i in seq_len(nrow(b$box_temperatur))) {
    d <- b$box_temperatur[i, ]
    mitte <- x[match(d$kelvin, b$referenz$kelvin)]
    if (d$ra == 80) box(d, mitte - 23.625, y, 33.1, "#BFBFBF", "#7F7F7F", "black")
    if (d$ra == 90) box(d, mitte + 23.625, y, 33.1, "white", "#333333", "black")
  }
  ref <- y(b$referenz$ref)
  strich(head(x, -1), head(ref, -1), tail(x, -1), tail(ref, -1), blau, 5)
  punkt(x, ref, 7.7, blau)
  strich(120, 625, 166, 625, blau, 5)
  punkt(143, 625, 7.7, blau)
  textzeile(180, 625, "Referenzwert der Lichtausbeute", h = 0)
  rechteck(554, 625, 42, 15, "#BFBFBF", "#7F7F7F")
  textzeile(591, 625, "Stichprobe, Ra-Klasse 80", h = 0)
  rechteck(922, 625, 42, 15, "white", "#333333")
  textzeile(959, 625, "Stichprobe, Ra-Klasse 90", h = 0)
  textzeile(113.4, 688, "Die Box zeigt die mittleren 50 %, der Strich den Median. Antennen bis 1,5 × Quartilsabstand. Einzelwerte bei n < 6.",
            7, grau, 0)
}

abb_verlauf <- function(b) {
  x <- skala(1900, 6900, 1234.8, 126)
  y <- skala(.7, 1.16, 33.4, 562)
  achsen(126, 1234.8, 33.4, 562, y, seq(.7, 1.15, .05),
         "Lichtausbeute bezogen auf 4000 K", TRUE, 15)
  strich(126, y(1), 1234.8, y(1), "#999999", 1.15)
  ticks <- seq(2000, 6500, 500)
  strich(x(ticks), 562, x(ticks), 572)
  textzeile(x(seq(2000, 6000, 1000)), 590, zahl(seq(2000, 6000, 1000), 0), 8.5)
  textzeile(680, 625, "Farbtemperatur in K", 8.5)

  # Nur die horizontale Streuung ist zufällig, die Messwerte bleiben unverändert.
  set.seed(2026)
  for (klasse in c(80, 90)) {
    seite <- if (klasse == 80) -1 else 1
    farbe <- if (klasse == 80) blau else rost
    p <- subset(b$cct, ra == klasse & kelvin %in% b$referenz$kelvin)
    m <- subset(b$kurve, ra == klasse & n >= 5 & !is.na(ref))
    punkt(x(p$kelvin + seite*60 + runif(nrow(p), -20, 20)), y(p$quotient),
          4, adjustcolor(farbe, alpha.f = .35))
    punkt(x(c(m$kelvin, 4000) + seite*60), y(c(m$mitte, 1)), 9.5, farbe, "white", 2.2)
    for (i in seq_len(nrow(m))) {
      k <- m$kelvin[i]
      hoehe <- y(m$mitte[i]) + 34
      pos <- x(k + seite*170)
      if (k == 3000) {
        hoehe <- y(if (klasse == 80) 1.041 else 1.013)
        pos <- if (klasse == 80) x(3030) else x(3130)
      }
      if (k == 2700) {
        hoehe <- y(.855)
        pos <- x(2510)
      }
      if (k == 6500) hoehe <- y(.937)
      textzeile(pos, hoehe, paste0("n=", m$n[i]), 6.5, farbe,
                h = as.integer(klasse == 80))
    }
  }
  a <- x(b$referenz$kelvin)
  z <- y(b$referenz$ref / b$referenz$ref[b$referenz$kelvin == 4000])
  strich(head(a, -1), head(z, -1), tail(a, -1), tail(z, -1), "#222222", 5)
  punkt(a, z, 5.5, "#222222")
  strich(765, 468, 813, 468, "#222222", 5)
  punkt(789, 468, 5.5, "#222222")
  punkt(789, 499, 8.5, blau)
  punkt(789, 530, 8.5, rost)
  textzeile(828, c(468, 499, 530),
            c("Relative Referenzlichtausbeute", "Ra-Klasse 80 (Median)", "Ra-Klasse 90 (Median)"),
            7.8, h = 0)
}

abb_typ <- function(b, relativ = FALSE, sw = FALSE) {
  d <- if (relativ) b$box_relativ else b$box_typ
  folge <- if (relativ) b$folge_relativ else b$folge_typ
  if (relativ) {
    y <- skala(.3, 1.7, 81, 512)
    achsen(113.4, 1247.4, 81, 512, y, seq(.3, 1.7, .1),
           "Anteil am Referenzwert", TRUE, 14)
    titel <- "Stichprobe im Verhältnis zum Referenzwert derselben Farbtemperatur, sortiert nach Median"
    linie <- if (sw) "#252525" else blau
    strich(113.4, y(1), 1247.4, y(1), linie, 4)
    textzeile(1244, y(1) - 12, "Referenzwert", 7, linie, 1)
  } else {
    y <- skala(30, 240, 81, 512)
    achsen(113.4, 1247.4, 81, 512, y, seq(40, 240, 20), "Leuchtenlichtausbeute in lm/W")
    titel <- "Alle Farbtemperaturen (2.700–6.500 K), ohne Tunable White, sortiert nach Median der Ra-Klasse 80"
  }
  textzeile(113.4, 51, titel, 8.3, "#222222", 0, TRUE)
  x <- 113.4 + (seq_along(folge) - .5) * 113.4
  strich(x, 512, x, 522)
  for (i in seq_along(folge)) {
    worte <- strsplit(namen[folge[i]], "\n")[[1]]
    textzeile(x[i], 540 + (seq_along(worte) - 1) * 23, worte)
  }
  for (i in seq_len(nrow(d))) {
    s <- d[i, ]
    voll <- s$ra == 80
    pos <- x[match(s$typ, folge)] + if (voll) -18.9 else 18.9
    farbe <- if (sw) "#333333" else palette_typ[s$typ]
    innen <- if (!voll) "white" else if (sw) "#A6A6A6" else farbe
    medianfarbe <- if (!voll) farbe else if (sw) "black" else "white"
    symbol <- if (sw) "Kreis" else if (s$typ == "Lichtdecke") "Kreuz" else "Quadrat"
    box(s, pos, y, 26.46, innen, farbe, medianfarbe, symbol)
    if (!relativ) textzeile(pos, y(s$maximum) - 29, s$code, 7.5, farbe, fett = s$n >= 10)
  }
  rechteck(143, 646, 42, 15, if (sw) "#A6A6A6" else grau, if (sw) "#333333" else grau)
  rechteck(413, 646, 42, 15, "white", if (sw) "#333333" else grau)
  textzeile(c(180, 450), 646, c("Ra-Klasse 80", "Ra-Klasse 90"), h = 0)
  if (relativ) {
    fuss <- c("Jede Variante bezieht sich auf den Referenzwert ihrer Farbtemperatur (2.700–6.500 K), ohne Tunable White.",
              "Die Box zeigt die mittleren 50 %, der Strich den Median. Antennen bis 1,5 × Quartilsabstand. Einzelwerte bei n < 6.")
    textzeile(113.4, c(686, 708), fuss, 7, grau, 0)
  } else {
    fuss <- c("Die Box zeigt die mittleren 50 %, der Strich den Median. Antennen bis 1,5 × Quartilsabstand.",
              "Punkte außerhalb der Antennen sind Ausreißer. Bei n < 6 sind alle Einzelwerte dargestellt.",
              "Ohne gemeinsamen Buchstaben unterscheiden sich die Mittelwerte im Tukey-Test auf Variantenebene (p < 0,05).",
              "Großbuchstaben für Ra-Klasse 80, Kleinbuchstaben für Ra-Klasse 90. Ein Strich bedeutet n < 10, ohne Test.")
    textzeile(113.4, c(700, 723, 746, 769), fuss, 7.25, grau, 0)
  }
}

ausgeben <- function(name, hoehe, zeichnen) {
  dir.create("_arbeit/abbildungen", recursive = TRUE, showWarnings = FALSE)
  pfad <- file.path("_arbeit", "abbildungen", name)
  speichern <- function(format) {
    datei <- paste0(pfad, ".", format)
    switch(format,
           png = ragg::agg_png(datei, 16, hoehe, units = "cm", res = 200, background = "white"),
           svg = svglite::svglite(datei, width = 16/2.54, height = hoehe/2.54),
           pdf = grDevices::cairo_pdf(datei, width = 16/2.54, height = hoehe/2.54))
    on.exit(grDevices::dev.off())
    grid.newpage()
    pushViewport(viewport(xscale = c(0, 1260), yscale = c(1260 * hoehe / 16, 0)))
    zeichnen()
    popViewport()
  }
  for (format in c("png", "svg", "pdf")) speichern(format)
  endung <- if (knitr::pandoc_to("typst")) ".svg" else ".png"
  knitr::include_graphics(paste0(pfad, endung))
}
