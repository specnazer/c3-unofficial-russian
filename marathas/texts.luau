--!strict
-- A loading hint about the nation's navy, among the other nations' history.
local texts: { [string]: { [string]: string } }, hints: { [string]: { string } } = ...

local KEY = "marathas.hint.angre"
local HINT: { [string]: string } = {
  ru = "Под предводительством Канходжи Ангре маратхские галибаты и гурабы удерживали Конканское побережье против британского, голландского и португальского флотов.",
  en = "Under Kanhoji Angre, Maratha gallivats and ghurabs held the Konkan coast against British, Dutch and Portuguese fleets.",
  cs = "Za Kanhodžího Angreho bránily maráthské galivaty a ghuraby konkanské pobřeží proti britským, nizozemským a portugalským loďstvům.",
  pl = "Pod wodzą Kanhodźiego Angrego marackie galiwaty i ghuraby broniły wybrzeża Konkanu przed flotami brytyjską, holenderską i portugalską.",
  tu = "Kanhoji Angre komutasındaki Maratha galivatları ve gurabları, Konkan kıyısını İngiliz, Hollanda ve Portekiz filolarına karşı korudu.",
  uk = "Під проводом Канходжі Ангре маратхські галівати й гураби боронили Конканське узбережжя від британських, голландських і португальських флотів.",
}

for locale, text in pairs(HINT) do
  local own = texts[locale]
  if own then own[KEY] = text end
end
local group = hints["history.nations"] or {}
table.insert(group, KEY)
hints["history.nations"] = group
