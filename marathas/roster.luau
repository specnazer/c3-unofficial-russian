--!strict
-- icon_cell names an authored portrait. Other buildings use the original role glyph.
-- The artwork bake reads a copy of this list, so the two change together.
export type Entry = { base: string, id: string, kind: string, en: string, uk: string, ru: string?, icon_cell: number? }
local entries: { Entry } = {}
local function add(kind: string, base: string, id: string, ru: string, en: string, uk: string, iconCell: number?)
    table.insert(entries, { base = base, id = id, kind = kind, en = en, uk = uk, ru = ru, icon_cell = iconCell })
end

add("unit", "peatur", "peamar", "Маратхский крестьянин", "Maratha peasant", "Маратхський селянин", 0)
add("unit", "pikemantur", "mavala", "Пехотинец-мавала", "Mavala infantryman", "Піхотинець-мавала", 1)
add("unit", "jannisary", "marmus", "Маратхский мушкетёр", "Maratha matchlockman", "Маратхський мушкетер", 2)
add("unit", "spakh", "bargir", "Копейщик-баргир", "Bargir lancer", "Вершник-баргір", 3)
add("unit", "sipahi", "shiledar", "Всадник-шиледар", "Shiledar horseman", "Вершник-шиледар", 4)
add("unit", "officertur", "maroff", "Маратхский хавалдар", "Maratha havaldar", "Маратхський хавалдар", 5)
add("unit", "drummertur", "mardrum", "Маратхский барабанщик", "Maratha drummer", "Маратхський барабанщик", 6)
add("unit", "archertur", "marbow", "Деканский лучник", "Deccan bowman", "Деканський лучник", 7)

add("building", "turcen", "marcen", "Ратуша-вада", "Wada town hall", "Резиденція-вада")
add("building", "turhou", "marhou", "Конканский дом", "Konkan house", "Конканська оселя")
add("building", "turbar", "marbar", "Казарма мавалов", "Mavala barracks", "Казарма мавалів")
add("building", "tursta", "marsta", "Конный двор", "Paga stables", "Кінний двір")
add("building", "turpor", "marpor", "Конканская верфь", "Konkan shipyard", "Конканська верф")
add("building", "turtow", "martow", "Береговой бастион", "Coastal bastion", "Береговий бастіон", 8)
add("building", "turbla", "marbla", "Кузнечный двор", "Blacksmith's courtyard", "Двір коваля")
add("building", "turtem", "martem", "Деканский храм", "Deccan temple", "Деканський храм", 9)
add("building", "turaca", "maraca", "Зал учёных", "Scholars' hall", "Дім учених")
add("building", "turart", "marart", "Маратхская литейная", "Maratha foundry", "Маратхська ливарня")
add("building", "turmil", "marmil", "Деревенская мельница", "Village mill", "Сільський млин")
add("building", "tursto", "marsto", "Амбар", "Granary", "Комора")
add("building", "turmar", "marmar", "Конканский базар", "Konkan bazaar", "Конканський базар")
add("building", "turdip", "mardip", "Посольский двор", "Envoys' courtyard", "Посольський двір")

add("ship", "yachttur", "gallivat", "Галибат", "Gallivat", "Галівата", 10)
add("ship", "xebec", "ghurab", "Гураб", "Ghurab", "Гураб", 11)
return entries
