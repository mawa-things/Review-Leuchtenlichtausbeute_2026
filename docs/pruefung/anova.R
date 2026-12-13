# Aufruf im Projektverzeichnis: Rscript --vanilla pruefung/anova.R
# Reproduktion der historischen ANOVA-Arbeitsmappe einschließlich ihrer
# Modellannahmen. Die Prüfungen bewerten die rechnerische Übereinstimmung.
# Mehrere Varianten oder Typen derselben Familie bleiben abhängig.

suppressPackageStartupMessages(library(dplyr))
library(readxl)
options(na.action = "na.fail")
recherche <- "daten/Leuchtenlichtausbeuten_Recherche.xlsx"
archiv <- "daten/ANOVA_Leuchtentypen.xlsx"
message(R.version.string, ", readxl ", packageVersion("readxl"),
        ", dplyr ", packageVersion("dplyr"))
print(tools::md5sum(c(recherche, archiv)))

# Excel speichert in der Übersicht Zahlen und Text in denselben Spalten.
# Auch die Position fehlender Werte muss übereinstimmen.
pruefe <- function(ort, excel, neu, absolut = 0) {
  stopifnot(length(excel) == length(neu))
  vorhanden <- !is.na(neu)
  stimmt <- is.na(excel) == is.na(neu)
  if (is.numeric(neu)) {
    alt <- as.numeric(excel)
    stimmt[vorhanden] <- stimmt[vorhanden] & is.finite(alt[vorhanden]) &
      abs(alt[vorhanden] - neu[vorhanden]) <= absolut + 1e-8 * abs(neu[vorhanden])
  } else {
    stimmt[vorhanden] <- stimmt[vorhanden] & excel[vorhanden] == neu[vorhanden]
  }
  if (!all(stimmt)) {
    i <- which(!stimmt)[1]
    stop(ort, ", Position ", i, " | Excel ", excel[i], " | R ", neu[i],
         call. = FALSE)
  }
}

# 1. Die Eingaben aus der Recherche neu bilden. Die ANOVA verwendet den
# ungerundeten Quotienten, auch für die eine Variante mit 4500 K.
daten <- read_excel(recherche, sheet = "Daten") |>
  filter(is.na(Ausschluss), `Tunable White` == "nein") |>
  transmute(Hersteller, Familie, Artikel, Typ, Ra = `Ra-Klasse`, K = `CCT [K]`,
            eta = coalesce(`Lichtstrom [lm]` / `Leistung [W]`, `lm/W (Quelle)`))
kopie <- read_excel(archiv, sheet = "Daten")
stopifnot(nrow(daten) == 1686, ncol(kopie) == ncol(daten), all(is.finite(daten$eta)))
for (j in seq_along(daten)) {
  pruefe(paste("Daten", names(kopie)[j]), kopie[[j]], daten[[j]])
}

varianten <- daten |>
  filter(Typ != "Lichtdecke") |>
  mutate(Typ = factor(Typ), Ra = factor(Ra, levels = c(80, 90)))
zellen <- varianten |>
  summarise(eta = median(eta), .by = c(Hersteller, Familie, Typ, Ra))
message(nrow(daten), " Eingabezeilen bestätigt. Ohne Lichtdecken bleiben ",
        nrow(varianten), " Varianten und ", nrow(zellen), " Mediane aus ",
        n_distinct(zellen$Hersteller, zellen$Familie), " Familien.")

uebersicht <- read_excel(archiv, sheet = "Übersicht", range = "A1:N24",
                         col_names = LETTERS[1:14], col_types = "text")
typen <- uebersicht[16:24, ]
stopifnot(setequal(typen$A, levels(varianten$Typ)), !anyDuplicated(typen$A))

# 2. Globaltests. Bei den additiven Modellen wird jeweils ein Faktor
# entfernt, beim Interaktionstest nur der gemeinsame Term Typ × Ra.
f_test <- function(klein, gross) {
  test <- anova(klein, gross)
  list(C = test$F[2], D = paste(test$Df[2], test$Res.Df[2], sep = "; "),
       E = test[["Pr(>F)"]][2], F = test[["Sum of Sq"]][2] / deviance(klein))
}

# Bei nahezu gleichen Quotienten entscheidet die Rechengenauigkeit über
# Rangbindungen. Deshalb H bis auf 0,001 vergleichen, die Abweichung
# ausgeben und den archivierten p-Wert aus dem archivierten H prüfen.
rangtest <- function(zeile, x) {
  test <- kruskal.test(eta ~ Typ, data = x)
  h <- as.numeric(uebersicht$I[zeile])
  pruefe(paste0("Übersicht!I", zeile), h, test$statistic, absolut = 0.001)
  pruefe(paste0("Übersicht!J", zeile), uebersicht$J[zeile],
         pchisq(h, test$parameter, lower.tail = FALSE))
  message(sprintf("Kruskal-Wallis Klasse %s | H Excel %.7f, H R %.7f, p in R %.4g",
                  levels(x$Ra), h, test$statistic, test$p.value))
}

levene <- function(y, gruppe) {
  abstand <- abs(y - ave(y, gruppe, FUN = median))
  anova(lm(abstand ~ gruppe))[["Pr(>F)"]][1]
}

global <- function(zeile, x, test, weitere) {
  umfang <- sprintf("%d (%d)", nrow(x), nlevels(x$Typ))
  werte <- c(list(B = umfang), test, weitere)
  for (spalte in names(werte)) {
    pruefe(paste0("Übersicht!", spalte, zeile),
           uebersicht[[spalte]][zeile], werte[[spalte]])
  }
}

# 3. Paarvergleiche in der Reihenfolge der Arbeitsmappe. Jede ungeordnete
# Kombination muss genau einmal vorkommen, auch für die Holm-Korrektur.
paare <- function(blatt, gruppen) {
  p <- read_excel(archiv, sheet = blatt) |> filter(!is.na(`Typ B`))
  a <- match(p[["Typ A"]], gruppen)
  b <- match(p[["Typ B"]], gruppen)
  stopifnot(!anyNA(c(a, b)), all(a != b), nrow(p) == choose(length(gruppen), 2),
            !anyDuplicated(paste(pmin(a, b), pmax(a, b))))
  rename(p, A = `Typ A`, B = `Typ B`)
}

games_howell <- function(x, p) {
  gruppen <- split(x$eta, x$Typ, drop = TRUE)
  m <- vapply(gruppen, mean, numeric(1))
  n <- lengths(gruppen)
  v <- vapply(gruppen, var, numeric(1)) / n
  a <- p$A
  b <- p$B
  q <- abs(m[a] - m[b]) / sqrt((v[a] + v[b]) / 2)
  df <- (v[a] + v[b])^2 / (v[a]^2 / (n[a] - 1) + v[b]^2 / (n[b] - 1))
  ptukey(q, length(gruppen), df, lower.tail = FALSE)
}

# Die Gruppenbuchstaben codieren Tukey bzw. Holm für Varianten und
# Games-Howell bzw. Holm für Familienzellen. Fehlende Tests auslassen.
buchstaben <- function(p, spalte, p_wert) {
  zeichen <- strsplit(typen[[spalte]], "")
  a <- zeichen[match(p$A, typen$A)]
  b <- zeichen[match(p$B, typen$A)]
  gleich <- mapply(function(x, y) length(intersect(x, y)) > 0, a, b)
  ok <- !is.na(p_wert)
  pruefe(paste("Übersicht, Gruppenbuchstaben", spalte), gleich[ok], p_wert[ok] >= 0.05)
}

vergleich <- function(blatt, p, mittel, p_var, p_fam, spalten) {
  pruefe(paste(blatt, "Mittel A"), p[["Mittel A"]], mittel[p$A])
  pruefe(paste(blatt, "Mittel B"), p[["Mittel B"]], mittel[p$B])
  pruefe(paste(blatt, "Differenz"), p[["Differenz A − B"]], mittel[p$A] - mittel[p$B])
  # Die numerische Integration der studentisierten Spannweite unterscheidet
  # sich zwischen Programmen geringfügig, vor allem bei sehr kleinen p-Werten.
  toleranz <- if (blatt == "Paare beide Ra") 0 else 1e-8
  pruefe(paste(blatt, names(p)[6]), p[[6]], p_var, toleranz)
  pruefe(paste(blatt, "Familien"), p[["p Familienebene"]], p_fam, toleranz)
  buchstaben(p, spalten[1], p_var)
  buchstaben(p, spalten[2], p_fam)
  pruefe(paste(blatt, "Variantenkennzeichnung"),
         p[["signifikant (Leuchten)"]], ifelse(p_var < 0.05, "ja", "nein"))

  beide <- p_var < 0.05 & p_fam < 0.05
  pruefe(paste(blatt, "Familienkennzeichnung"),
         p[["auch auf Familienebene"]][!is.na(p_fam)],
         ifelse(beide[!is.na(p_fam)], "ja", "nein"))
  if (anyNA(p_fam)) {
    fehlt <- which(is.na(p_fam))
    stopifnot(blatt == "Paare Ra90", length(fehlt) == 7,
              all((p$A == "Halle" | p$B == "Halle") == is.na(p_fam)))
    falsch <- fehlt[p[["auch auf Familienebene"]][fehlt] == "ja"]
    stopifnot(all((falsch + 1L) %in% c(2L, 5L, 7L)))
    if (length(falsch)) {
      message("Bekannter Fehler in ", blatt, "!", paste0("J", falsch + 1L, collapse = ", "),
              ". Hier steht „ja“, obwohl der Familienvergleich fehlt.")
    }
    if (typen$K[typen$A == "Halle"] == "ab") {
      message("Übersicht!K17 zeigt „ab“ für Hallenleuchten trotz sieben fehlender ",
              "Familienvergleiche. Diese Paare sind nicht beurteilbar.")
    }
  }
  message(blatt, " | ", nrow(p), " Paare, ", sum(!is.na(p_fam)),
          " auf beiden Ebenen geprüft, ", sum(beide, na.rm = TRUE),
          " auf beiden Ebenen mit p < 0,05.")
}

# 4. Klassen getrennt. Das historische Blatt enthält ab zehn Varianten
# je Typ einen Test. Für Halle in Klasse 90 liegen nur zwei Familien vor.
# Die archivierten Tests auf Familienebene lassen diesen Typ dort aus.
for (klasse in c(80, 90)) {
  alle <- filter(varianten, Ra == klasse)
  gruppen <- split(alle$eta, alle$Typ)[typen$A]
  spalten <- if (klasse == 80) c("B", "C", "D", "E", "F") else c("G", "H", "I", "J", "K")
  pruefe("Übersicht, Anzahl", typen[[spalten[1]]], lengths(gruppen))
  pruefe("Übersicht, Mittel", typen[[spalten[2]]], sapply(gruppen, mean))
  pruefe("Übersicht, Median", typen[[spalten[3]]], sapply(gruppen, median))
  x <- alle |> add_count(Typ) |> filter(n >= 10) |> droplevels()
  f <- zellen |>
    filter(Ra == klasse, Typ %in% x$Typ, !(Ra == "90" & Typ == "Halle")) |>
    droplevels()
  welch <- oneway.test(eta ~ Typ, data = x)
  zeile <- if (klasse == 80) 6 else 7
  rangtest(zeile, x)
  familie <- oneway.test(eta ~ Typ, data = f)
  global(zeile, x, f_test(lm(eta ~ 1, x), lm(eta ~ Typ, x)),
         list(G = welch$statistic, H = welch$p.value,
              K = levene(x$eta, x$Typ), L = nrow(f),
              M = familie$statistic, N = familie$p.value))

  blatt <- paste0("Paare Ra", klasse)
  p <- paare(blatt, levels(x$Typ))
  tukey <- TukeyHSD(aov(eta ~ Typ, data = x))$Typ
  a <- as.integer(factor(p$A, levels = levels(x$Typ)))
  b <- as.integer(factor(p$B, levels = levels(x$Typ)))
  namen <- paste(levels(x$Typ)[pmax(a, b)], levels(x$Typ)[pmin(a, b)], sep = "-")
  pruefe(paste(blatt, "Games-Howell"), p[["p Games-Howell"]], games_howell(x, p), 1e-8)
  vergleich(blatt, p, sapply(gruppen, mean), tukey[namen, "p adj"],
            games_howell(f, p), spalten[4:5])
}

# 5. Beide Klassen. Das additive Modell vergleicht Typen bei gleicher
# Ra-Klasse. Für den Interaktionstest wird es um Typ × Ra erweitert.
modell <- lm(eta ~ Typ + Ra, data = varianten)
familienmodell <- lm(eta ~ Typ + Ra, data = zellen)
for (zeile in 8:9) {
  reduziert <- if (zeile == 8) eta ~ Ra else eta ~ Typ
  familie <- f_test(update(familienmodell, reduziert), familienmodell)
  extra <- list(L = nrow(zellen), M = familie$C, N = familie$E)
  if (zeile == 8) extra$K <- with(varianten, levene(eta, interaction(Typ, Ra)))
  global(zeile, varianten, f_test(update(modell, reduziert), modell), extra)
}
global(10, varianten, f_test(modell, update(modell, eta ~ Typ * Ra)), list())

# Differenzen der vorhergesagten Mittelwerte auf dem Niveau der Klasse 80.
# Alle 36 Kontraste werden je Auswertung gemeinsam nach Holm korrigiert.
p <- paare("Paare beide Ra", levels(varianten$Typ))
basis <- data.frame(Typ = levels(varianten$Typ), Ra = factor("80", levels = c("80", "90")))
X <- model.matrix(~ Typ + Ra, basis)
rownames(X) <- basis$Typ
kontraste <- X[p$A, ] - X[p$B, ]
holm <- function(modell) {
  differenz <- drop(kontraste %*% coef(modell))
  se <- sqrt(diag(kontraste %*% vcov(modell) %*% t(kontraste)))
  p.adjust(2 * pt(-abs(differenz / se), df.residual(modell)), method = "holm")
}
mittel <- drop(X %*% coef(modell))
pruefe("Übersicht, bereinigte Mittel", typen$L, mittel[typen$A])
vergleich("Paare beide Ra", p, mittel, holm(modell), holm(familienmodell), c("M", "N"))
message("Globaltests, Kennwerte und numerische Paarvergleiche liegen innerhalb der Toleranzen.")
