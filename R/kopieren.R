# Namen, ORCID-Links, Affiliationen und Werkangaben auf beiden Seiten
# mit den Zitierdaten für GitHub und Zenodo abgleichen.
projekt <- yaml::read_yaml("_quarto.yml")
cff <- yaml::read_yaml("CITATION.cff")
stopifnot(length(projekt$author) == length(cff$authors),
          identical(projekt$citation$title, cff$title),
          identical(projekt$doi, cff$doi),
          identical(projekt$citation$version, cff$version),
          identical(projekt$citation$issued, cff[["date-released"]]),
          identical(projekt$citation$url, cff$url),
          identical(projekt$website$navbar$right[[1]]$href, cff[["repository-code"]]))
for (datei in c("README.md", "_hinweise.qmd")) {
  text <- readLines(datei, encoding = "UTF-8")
  stopifnot(any(grepl(paste0("https://doi.org/", cff$doi), text, fixed = TRUE)))
}
for (i in seq_along(cff$authors)) {
  a <- projekt$author[[i]]
  b <- cff$authors[[i]]
  stopifnot(identical(a$name, paste(b[["given-names"]], b[["family-names"]])),
            identical(paste0("https://orcid.org/", a$orcid), b$orcid),
            identical(a$affiliation, b$affiliation))
}

# Quarto ermittelt die Projektressourcen vor der Ausführung der R-Zellen.
# Neu erzeugte Downloads deshalb nach dem Rendern im aktuellen Stand kopieren.
ziel <- Sys.getenv("QUARTO_PROJECT_OUTPUT_DIR", "docs")
stopifnot(dir.exists(ziel))
for (ordner in c("abbildungen", "ergebnisse")) {
  quelle <- file.path("_arbeit", ordner)
  if (ordner == "abbildungen" && !dir.exists(quelle)) next
  dateien <- list.files(quelle, pattern = "[.](png|svg|pdf|csv)$", full.names = TRUE)
  ausgabe <- file.path(ziel, ordner)
  dir.create(ausgabe, showWarnings = FALSE)
  stopifnot(length(dateien) > 0, all(file.copy(dateien, ausgabe, overwrite = TRUE)))

  # Quarto kopiert die eingebetteten Bilder teilweise noch einmal unter
  # docs/_arbeit/. Nur bytegleiche Dubletten der fertigen Downloads entfernen.
  kopien <- file.path(ziel, quelle, basename(dateien))
  kopien <- kopien[file.exists(kopien)]
  if (length(kopien)) {
    original <- file.path(ausgabe, basename(kopien))
    stopifnot(all(tools::md5sum(kopien) == tools::md5sum(original)))
    stopifnot(all(file.remove(kopien)))
  }
}
if (!file.exists(file.path(ziel, ".nojekyll"))) {
  stopifnot(file.create(file.path(ziel, ".nojekyll")))
}

# Word ist nur für die Startseite vorgesehen.
docx <- file.path(ziel, "Lichtausbeute_LED-Innenleuchten_2026.docx")
if (file.exists(docx)) {
  source("R/word.R")
  word_bericht(docx, projekt$author, projekt$doi)
}
