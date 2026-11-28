--!strict
-- The game's own interface text and bot player names, as the text stage's
-- first layer: by the original's locale folder name, then by key. English
-- holds every key; the engine reads a key a locale lacks in English.
local texts: { [string]: { [string]: string } } = ...

local TABLES: { [string]: { { [string]: string } } } = {
  en = { require("@vanilla/locale/en"), require("@vanilla/locale/botnames/en") },
	ru = { require("@vanilla/locale/ru"), require("@vanilla/locale/botnames/ru") },
  uk = { require("@vanilla/locale/uk"), require("@vanilla/locale/botnames/uk") },
  pl = { require("@vanilla/locale/pl"), require("@vanilla/locale/botnames/pl") },
  cs = { require("@vanilla/locale/cs"), require("@vanilla/locale/botnames/cs") },
  tu = { require("@vanilla/locale/tu"), require("@vanilla/locale/botnames/tu") },
}

for locale, tables in pairs(TABLES) do
  local own = texts[locale] or {}
  for _, entries in ipairs(tables) do
    for key, text in pairs(entries) do
      if own[key] ~= nil then error(locale .. " repeats the key " .. key, 0) end
      own[key] = text
    end
  end
  texts[locale] = own
end
