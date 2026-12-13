-- Im einzeln heruntergeladenen PDF führen Verweise auf die Dateien im
-- Repository. Zeilen für Sprünge ins R-Supplement aus der Quelle ermitteln.
local repo = "https://github.com/mawa-things/Review-Leuchtenlichtausbeute_2026"
local abschnitte = {}
local nr = 0
for zeile in io.lines("analyse.qmd") do
  nr = nr + 1
  local id = zeile:match("^#+ .-{#([^}]+)}") or zeile:match("^#| label: (%S+)")
  if id then abschnitte[id] = nr end
end

function Link(link)
  local ziel = link.target
  local abschnitt = ziel:match("^analyse%.qmd#(.+)$")
  if abschnitt then
    local pos = assert(abschnitte[abschnitt], "Unbekanntes Sprungziel: " .. abschnitt)
    link.target = repo .. "/blob/main/analyse.qmd#L" .. pos
  elseif ziel == "abbildungen/" or ziel == "ergebnisse/" then
    link.target = repo .. "/tree/main/docs/" .. ziel
  elseif ziel == "analyse.qmd" or ziel == "CITATION.cff" or ziel == "LICENSE"
      or ziel:match("^daten/") then
    link.target = repo .. "/blob/main/" .. ziel
  end
  return link
end

local seitenanfang = {leuchten=true, temperatur=true, ra=true, anwendung=true,
                      buch=true, literatur=true}
function Header(h)
  if seitenanfang[h.identifier] then
    return {pandoc.RawBlock("typst", "#pagebreak(weak: true)"), h}
  end
end

-- Zahl und Einheit gehören im Satz auf dieselbe Zeile.
local einheiten = {["%"]=true, K=true, W=true, lm=true, ["lm/W"]=true}
function Inlines(teile)
  for i = 2, #teile - 1 do
    local links, rechts = teile[i-1], teile[i+1]
    if teile[i].t == "Space" and links.t == "Str" and rechts.t == "Str" then
      local einheit = rechts.text:gsub("[.,)%]]+$", "")
      if (links.text:match("%d$") and einheiten[einheit]) or links.text == "≥" or rechts.text == "≥" then
        teile[i] = pandoc.Str("\u{00a0}")
      end
    end
  end
  return teile
end
