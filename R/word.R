# Nach dem Quarto-Export werden nur die Word-Formatierung und die Links
# ergänzt. Tabellen, Grafiken und Literatur bleiben Ergebnisse aus index.qmd.
word_bericht <- function(datei, autoren, doi) {
  stopifnot(file.exists(datei))
  ordner <- tempfile("word-")
  dir.create(ordner)
  on.exit(unlink(ordner, recursive = TRUE))
  utils::unzip(datei, exdir = ordner)
  xml <- file.path(ordner, "word/document.xml")
  rels <- file.path(ordner, "word/_rels/document.xml.rels")
  doc <- xml2::read_xml(xml)
  rel <- xml2::read_xml(rels)
  ns <- xml2::xml_ns(doc)
  alle <- function(x, pfad) xml2::xml_find_all(x, pfad, ns)
  eins <- function(x, pfad) xml2::xml_find_first(x, pfad, ns)
  attr_w <- function(x, a) xml2::xml_attr(x, paste0("w:", a), ns = ns)
  element <- function(x) {
    wurzel <- xml2::read_xml(paste0('<root xmlns:w="', ns[['w']], '" xmlns:r="', ns[['r']], '">',
                                    x, '</root>'))
    xml2::xml_child(wurzel)
  }
  davor <- function(knoten, inhalt) xml2::xml_add_sibling(knoten, inhalt, .where = "before")
  stil <- function(absatz, name, extra = "") {
    xml2::xml_remove(alle(absatz, "./w:pPr"))
    pr <- element(sprintf('<w:pPr><w:pStyle w:val="%s"/>%s</w:pPr>', name, extra))
    xml2::xml_add_child(absatz, pr, .where = 0)
  }
  # Bei einem isolierten HTML-Render kann bereits eine fertige Word-Datei vorliegen.
  if (length(alle(doc, '//w:pStyle[@w:val="Affiliation"]'))) return(invisible(NULL))

  # Word zeigt die ORCID direkt neben dem Namen an. Alle Metadaten stammen
  # aus demselben Autorenblock wie in der Webausgabe.
  autorzeilen <- alle(doc, '//w:body/w:p[w:pPr/w:pStyle[@w:val="Author"]]')
  stopifnot(length(autorzeilen) == length(autoren))
  for (i in seq_along(autoren)) {
    a <- autoren[[i]]
    p <- autorzeilen[[i]]
    stopifnot(xml2::xml_text(p) == a$name, grepl("^[0-9X-]+$", a$orcid))
    rid <- paste0("rIdOrcid", i)
    xml2::xml_add_child(rel, "Relationship", Id = rid, TargetMode = "External",
                        Type = paste0(ns[["r"]], "/hyperlink"),
                        Target = paste0("https://orcid.org/", a$orcid))
    link <- sprintf(paste0('<w:hyperlink r:id="%s"><w:r><w:rPr><w:rStyle w:val="Hyperlink"/>',
                           '<w:b w:val="0"/><w:sz w:val="18"/></w:rPr>',
                           '<w:t>ORCID %s</w:t></w:r></w:hyperlink>'), rid, a$orcid)
    xml2::xml_add_child(p, element('<w:r><w:t xml:space="preserve">    </w:t></w:r>'))
    xml2::xml_add_child(p, element(link))
    zeile <- element('<w:p><w:pPr><w:pStyle w:val="Affiliation"/></w:pPr><w:r><w:t/></w:r></w:p>')
    xml2::xml_set_text(eins(zeile, ".//w:t"), a$affiliation)
    xml2::xml_add_sibling(p, zeile, .where = "after")
  }
  links <- xml2::xml_children(rel)
  ziele <- xml2::xml_attr(links, "Target")
  # Den DOI aus dem Zitiervorschlag auch im Untertitel anklickbar machen.
  untertitel <- alle(doc, '//w:body/w:p[w:pPr/w:pStyle[@w:val="Subtitle"]]')
  doi_link <- links[ziele == paste0("https://doi.org/", doi)]
  stopifnot(length(untertitel) == 1, length(doi_link) == 1)
  rid <- xml2::xml_attr(doi_link, "Id")
  xml2::xml_add_child(untertitel[[1]], element('<w:r><w:t xml:space="preserve">    </w:t></w:r>'))
  link <- element(sprintf(paste0('<w:hyperlink r:id="%s"><w:r><w:rPr><w:rStyle w:val="Hyperlink"/>',
                                '<w:sz w:val="18"/></w:rPr><w:t/></w:r></w:hyperlink>'), rid))
  xml2::xml_set_text(eins(link, ".//w:t"), paste("DOI", doi))
  xml2::xml_add_child(untertitel[[1]], link)
  lokal <- grepl("^analyse[.]qmd($|#)", ziele)
  xml2::xml_set_attr(links[lokal], "Target", sub("^analyse[.]qmd", "analyse.html", ziele[lokal]))
  titel <- alle(doc, '//w:body/w:p[w:r/w:t="Literatur und Software"]')
  stopifnot(length(titel) == 1)
  stil(titel[[1]], "Heading1", "<w:pageBreakBefore/>")

  # Quarto legt für nummerierte Abbildungen und Tabellen einen einzelligen
  # Rahmen um das Objekt. In Word sind Absätze und Tabellen direkt im Text
  # besser editierbar. Die Sprungmarken bleiben an der gleichen Stelle.
  rahmen <- alle(doc, '//w:body/w:tbl[w:tr/w:tc/w:bookmarkStart]')
  for (tab in rahmen) {
    inhalt <- alle(tab, "./w:tr/w:tc/*[not(self::w:tcPr)]")
    mit_tabelle <- length(alle(tab, ".//w:tbl")) > 0
    for (k in inhalt) {
      if (xml2::xml_name(k) == "p") {
        if (length(alle(k, ".//w:drawing"))) {
          stil(k, "CaptionedFigure", "<w:keepNext/>")
        } else {
          stil(k, if (mit_tabelle) "TableCaption" else "ImageCaption")
        }
      }
      davor(tab, k)
    }
    xml2::xml_remove(tab)
  }
  # Pandoc nennt den Bildpfad in den Word-Eigenschaften. Dort auf den
  # mitgelieferten Download statt auf das temporäre Verzeichnis verweisen.
  for (bild in alle(doc, '//*[starts-with(@descr, "_arbeit/abbildungen/")]')) {
    xml2::xml_set_attr(bild, "descr", sub("^_arbeit/", "", xml2::xml_attr(bild, "descr")))
  }

  # Webadressen im Literaturverzeichnis auf einer eigenen Zeile setzen.
  for (link in alle(doc, '//w:p[w:pPr/w:pStyle[@w:val="Bibliography"]]/w:hyperlink')) {
    if (startsWith(xml2::xml_text(link), "https://")) {
      davor(link, element("<w:r><w:br/></w:r>"))
    }
  }

  # Das Word-Backend von gt liefert variable Spaltenbreiten. Ein festes
  # Raster verhindert Umbrüche in den Zahlen und erhält verbundene Köpfe.
  tabellen <- alle(doc, "//w:body/w:tbl")
  for (tab in tabellen) {
    zeilen <- alle(tab, "./w:tr")
    kopf <- length(alle(tab, "./w:tr[w:trPr/w:tblHeader]"))
    if (!kopf) next
    n <- length(alle(zeilen[[kopf]], "./w:tc"))
    breiten <- switch(as.character(n),
                      "6" = c(1510, 1150, 1720, 1450, 1740, 1490),
                      "5" = c(1600, 1890, 1850, 1900, 1820))
    stopifnot(length(breiten) == n, sum(breiten) == 9060)
    pr <- eins(tab, "./w:tblPr")
    xml2::xml_remove(alle(pr, "./*"))
    xml2::xml_add_child(pr, element('<w:tblW w:type="dxa" w:w="9060"/>'))
    xml2::xml_add_child(pr, element('<w:jc w:val="center"/>'))
    xml2::xml_add_child(pr, element('<w:tblLayout w:type="fixed"/>'))
    raster <- element(paste0("<w:tblGrid>", paste(sprintf('<w:gridCol w:w="%d"/>', breiten),
                                                  collapse = ""), "</w:tblGrid>"))
    xml2::xml_remove(alle(tab, "./w:tblGrid"))
    xml2::xml_add_sibling(pr, raster, .where = "after")
    for (i in seq_along(zeilen)) {
      j <- 1
      for (z in alle(zeilen[[i]], "./w:tc")) {
        span <- alle(z, "./w:tcPr/w:gridSpan")
        k <- if (length(span)) as.integer(attr_w(span, "val")) else 1
        breite <- sum(breiten[j:(j+k-1)])
        zellpr <- eins(z, "./w:tcPr")
        xml2::xml_remove(alle(zellpr, "./*[not(self::w:gridSpan)]"))
        xml2::xml_add_child(zellpr, element(sprintf('<w:tcW w:w="%d" w:type="dxa"/>', breite)), .where = 0)
        farbe <- if (i <= kopf) "DCE8F2" else if ((i-kopf) %% 2 == 0) "F1F5F8" else "FFFFFF"
        xml2::xml_add_child(zellpr, element(sprintf('<w:shd w:val="clear" w:fill="%s"/>', farbe)))
        absatz <- eins(z, "./w:p")
        stil(absatz, "Compact", paste0(if (i < length(zeilen)) "<w:keepNext/>",
                                        '<w:spacing w:before="44" w:after="44"/>',
                                        if (k > 1) '<w:jc w:val="center"/>' else '<w:jc w:val="right"/>'))
        xml2::xml_remove(alle(absatz, "./w:r/w:rPr"))
        if (i <= kopf) for (lauf in alle(absatz, "./w:r")) {
          xml2::xml_add_child(lauf, element('<w:rPr><w:b/><w:color w:val="183F60"/></w:rPr>'), .where = 0)
        }
        j <- j + k
      }
      stopifnot(j == n + 1)
    }
  }

  # Seitenwechsel vor zusammenhängenden Abschnitten, unabhängig von der
  # Zahl der Textabsätze und der Position der Tabellen im Dokument.
  for (id in c("leuchten", "temperatur", "ra", "anwendung", "fig-temperatur", "dateien")) {
    pfad <- sprintf('//w:body/w:bookmarkStart[@w:name="%s"]/following-sibling::w:p[1]/w:pPr', id)
    absatz <- alle(doc, pfad)
    stopifnot(length(absatz) == 1)
    xml2::xml_add_child(absatz[[1]], element("<w:pageBreakBefore/>"))
  }
  # Zwischen Tabellenende und folgendem Text etwas Abstand lassen.
  for (pr in alle(doc, "//w:body/w:tbl/following-sibling::w:p[1]/w:pPr")) {
    xml2::xml_add_child(pr, element('<w:spacing w:before="120"/>'))
  }

  stopifnot(length(alle(doc, "//w:p[w:pPr[2]]")) == 0,
            length(alle(doc, "//w:body/w:p[.//w:drawing]")) == 4,
            length(alle(doc, "//w:body/w:tbl[w:tblGrid and w:tr/w:trPr/w:tblHeader]")) == 2)
  xml2::write_xml(doc, xml, options = "no_declaration")
  xml2::write_xml(rel, rels, options = "no_declaration")
  neu <- tempfile(fileext = ".docx")
  on.exit(unlink(neu), add = TRUE)
  zip::zipr(neu, list.files(ordner, all.files = TRUE, no.. = TRUE),
            root = ordner, include_directories = FALSE)
  stopifnot("word/document.xml" %in% zip::zip_list(neu)$filename,
            file.copy(neu, datei, overwrite = TRUE))
}
