// Quarto liefert Titel, Namen, ORCID und Institutionen aus den Projektmetadaten.
#let blau = rgb("#1f4e79")
#let tinte = rgb("#1a2936")
#let grau = rgb("#465d70")
#let hell = rgb("#c9d8e3")
#set document(title: [$title$], author: ($for(by-author)$"$it.name.literal$",$endfor$))
#set text(lang: "de", region: "DE", font: "Libertinus Serif", size: 11.5pt, fill: tinte)
#set par(justify: true, leading: .6em, spacing: 1em)
#set heading(numbering: none)
#set page(
  footer: context [
    #set text(font: "Arial", size: 8.5pt, fill: grau)
    #line(length: 100%, stroke: .5pt + hell)
    #v(3pt)
    Lichtausbeute von LED-Innenleuchten #h(4pt) · #h(4pt) Marktrecherche 2026
    #h(1fr) #counter(page).display("1 / 1", both: true)
  ],
)
#show link: set text(fill: blau)
#show ref: set text(fill: blau)
#show "OpenAI": it => box(it)
#show heading: set text(font: "Arial", fill: blau, hyphenate: false)
#show heading: set par(justify: false, leading: .42em)
#show heading: set block(above: 16pt, below: 10pt)
#show heading.where(level: 1): set text(size: 15pt)
#show heading.where(level: 2): set text(size: 12pt)
#show heading.where(level: 3): set text(size: 11pt)
#show figure.caption: set text(font: "Arial", size: 9pt, fill: grau)
#show figure.caption: set par(justify: false, leading: .55em)
#show figure.caption: set align(left)
#set table(inset: (x: 8pt, y: 7pt))
#show <refs>: it => {
  set par(justify: false, hanging-indent: 14pt)
  set block(above: 13pt, below: 13pt)
  show link: ziel => {
    if type(ziel.dest) == str and ziel.dest.starts-with("https://") {
      linebreak()
    }
    ziel
  }
  it
}
#show quote.where(block: true): it => {
  set par(justify: false)
  show link: ziel => box(ziel)
  block(inset: (left: 10pt), stroke: (left: 1.5pt + hell), it.body)
}
#block(width: 100%, below: 12pt)[
  #set text(font: "Arial", fill: blau)
  #set par(justify: false, leading: .54em, spacing: 8.5pt)
  #text(size: 22pt, weight: "bold")[$title$]

  #text(size: 12pt, fill: grau)[$subtitle$] #h(1fr) #text(size: 9pt)[#link("https://doi.org/$doi$")[DOI $doi$]]
  #v(11pt)
  #grid(columns: (1fr, 1fr), gutter: 16pt,
$for(by-author)$
    [
      #set text(size: 9pt, fill: tinte)
      #set par(spacing: 8pt)
      #text(size: 10.5pt, weight: "bold")[$it.name.literal$] \
      #link("https://orcid.org/$it.orcid$")[ORCID $it.orcid$]

      $for(it.affiliations)$$it.name$$sep$, $endfor$
    ],
$endfor$
  )
  #v(7pt)
  #line(length: 100%, stroke: .8pt + blau)
]
