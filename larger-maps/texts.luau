--!strict
-- The sizes' labels, in the style of the original's "Large 2x" and
-- "Huge 4x".
local texts: { [string]: { [string]: string } } = ...

local LABELS: { [string]: { string } } = {
  ru = { "Гигантский 8x", "Колоссальный 16x", "Титанический 32x" },
  en = { "Giant 8x", "Colossal 16x", "Titanic 32x" },
  cs = { "Gigantická 8x", "Kolosální 16x", "Titánská 32x" },
  pl = { "Gigantyczna 8x", "Kolosalna 16x", "Tytaniczna 32x" },
  tu = { "Dev 8x", "Muazzam 16x", "Titanik 32x" },
  uk = { "Гігантський 8x", "Колосальний 16x", "Титанічний 32x" },
}

for locale, labels in pairs(LABELS) do
  texts[locale]["larger-maps.size.giant"] = labels[1]
  texts[locale]["larger-maps.size.colossal"] = labels[2]
  texts[locale]["larger-maps.size.titanic"] = labels[3]
end
