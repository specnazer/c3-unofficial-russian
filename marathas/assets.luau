--!strict
local data: C3AssetData = ...
local Assets = require("@lib/assets")
local Data = require("@lib/data")
local Enums = require("@lib/enums")
local Base = require("@vanilla/base")
local Content = require("@vanilla/content")(data, "marathas")
local roster = require("@marathas/roster")
local objects = data.objects :: { C3ObjectRow }
local names = data.object_names :: { C3ObjectNameRow }
local actors = data.actors :: { C3ActorRow }
local materials = data.materials :: { C3ObjectMaterialRow }
local decals = data.decals :: { C3DecalRow }

-- Retain the original surface response, filtering and player-colour behaviour.
local function surface(id: string, original: string, texture: string, sewn: boolean?): string
    local material = Data.extend(Data.get(materials, original, "name")) {
        name = id, library = "units", texture = Assets.asset("textures/" .. texture .. ".dds"),
    }
    if sewn then material.face_culling = Enums.MaterialFaceCulling.Cull end
    table.insert(materials, material)
    return id
end
local masonry = surface("maratha_masonry", "turbar", "maratha_atlas")
local snowyMasonry = surface("maratha_masonry_winter", "turbarw", "maratha_winter")
local hull = surface("maratha_hull", "xebec", "maratha_atlas")
local gallivatCanvas = surface("maratha_canvas", "yachttur", "maratha_atlas", true)
local ghurabCanvas = surface("maratha_ghurab_canvas", "xebec", "maratha_atlas", true)

local function meshNames(name: string, suffixes: { string }, ending: string?): { string }
    local result = {}
    for i, suffix in ipairs(suffixes) do result[i] = name .. suffix .. (ending or "") end
    return result
end

-- A new actor uses the base actor's shader, interval and animation library.
-- Its own rig is fitted to those poses. Riders and workers keep the original's
-- synchronized horse and activity-selected tool attachments.
local function model(name: string, base: string, kind: string, material: string, meshes: { string }, skinned: boolean, retainChildren: boolean?)
    local source = "data/objects/" .. kind .. "/" .. base .. ".prop"
    local meshMaterials = Content.meshes(material, #meshes)
    if kind == "buildings" and not skinned then
        for _, slot in ipairs(meshMaterials) do
            slot.UseSeasonMaterial = true
            slot.UseableSummerMaterials = { material }
            slot.UseableWinterMaterials = { snowyMasonry }
        end
    end
    local row = Base.object(Base.extend(source) {
        ActorProperty = { LODActorName = name, DefaultMeshName = meshes[1] .. ".mesh" },
        MaterialProperty = { Mesh = meshMaterials },
    })
    row.key = "marathas/" .. name
    if not retainChildren then row.auto_children = { enabled = false, mesh = {} } end
    table.insert(objects, row)
    table.insert(names, { kind = kind, file_name = name, name = name, key = row.key })
    local items: { C3ActorItemRow } = {}
    for _, mesh in ipairs(meshes) do
        table.insert(items, {
            name = mesh .. ".mesh", lods = { {
                model = Assets.asset("models/" .. mesh .. (if skinned then ".oss" else ".osm")),
                format = if skinned then Enums.ObjectModelFormat.Skinned else Enums.ObjectModelFormat.Static,
            } },
        })
    end
    local originalName = (Base.object(Base.section(source)).actor :: C3ActorPropertyRow).lod_actor_name :: string
    local actor = Data.extend(Data.get(actors, originalName, "lod_actor_name")) {
        lod_actor_name = name, material_library_interface_name = "units", items = items,
    }
    table.insert(actors, actor)
    return actor
end

local stages = { "", "1", "2", "3", "4", "_death1", "_death2" }
local sailClips: { C3AnimationClipRow } = {}
for _, name in ipairs({ "idle", "idle0", "walk_to_idle", "death", "walk", "walk2", "idle_to_walk", "attack0", "attack1" }) do
    local rest = #sailClips < 4
    table.insert(sailClips, { name = name, first = if rest then 1 else 33, last = if rest then 32 else 64, kind = "morph" })
end
-- The original resolver adds <building>anim only to the finished building.
-- The cloth keeps its luff on the pole and uses the same idle clock in winter.
local standards: { [string]: boolean } = {
    marcen = true, marbar = true, mardip = true, maraca = true, martem = true, marpor = true, martow = true,
}
local flagMaterial = surface("maratha_standard", "turbar", "maratha_atlas", true)
local icon = Content.icon("maratha_portraits", "icons/maratha.bmp", 1024, 64, 46)
local hud = (data.hud :: C3HudRow).materials :: { C3UiMaterialRow }
local portraits = 0
for _, entry in ipairs(roster) do
    local id, base = entry.id, entry.base
    if entry.kind == "unit" then
        model(id, base, "units", surface("maratha_" .. id, base, "maratha_" .. id), { id }, true, true)
    elseif entry.kind == "building" then
        model(id, base, "buildings", masonry, meshNames(id, stages), false)
        if standards[id] then
            local flag = id .. "anim"
            local actor = model(flag, "attach/spadipanim", "buildings", flagMaterial, { flag }, true)
            actor.animations, actor.clips, actor.interval = nil, { { name = "idle", first = 0, last = 47, kind = "morph" } }, 33
            actor.shader_lods = { { shader_id = 7, shader_id_no_bones = 7 } }
        end
        local footprint = Data.find(decals, base .. "d", "name")
        if footprint then table.insert(decals, Data.extend(footprint) { name = id .. "d" }) end
    else
        local actor = model(id, base, "units", hull, meshNames(id, stages), false)
        actor.transform_frames = Assets.asset("models/" .. id .. ".tlf")
        local sail = id .. "_sail"
        local canvas = if id == "gallivat" then gallivatCanvas else ghurabCanvas
        local rig = model(sail, "attach/" .. base .. "_sail", "units", canvas, { sail }, true)
        rig.animations, rig.clips, rig.interval = nil, sailClips, 33
        -- Original static sails can use a no-bones shader. The Maratha
        -- rig is skinned and includes the gallivat's articulated sweeps.
        rig.shader_lods = { { shader_id = 7, shader_id_no_bones = 7 } }
        model(id .. "a", "attach/ferrya", "units", hull, meshNames(id, { "1", "2", "3", "4" }, "a"), false)
    end
    local prefix = if entry.kind == "building" then "icons.bld." else "icons.unit."
    if entry.icon_cell ~= nil then
        icon(prefix .. id, entry.icon_cell)
        portraits += 1
    else
        -- Shared roles use the same symbol as their peers in the other nations.
        local original = Data.find(hud, prefix .. base, "name") or Data.get(hud, prefix .. string.sub(base, 4), "name")
        table.insert(hud, Data.extend(original) { name = prefix .. id })
    end
end
icon("icons.upg.marshipwrights", portraits)

-- The nation's texts by locale. A locale without its own reads the English.
type Texts = { nation: string, names: { [string]: string }, descriptions: { [string]: string }, shipwrights: { string } }
local TEXTS: { [string]: Texts } = {
    ru = {
        nation = "Государство маратхов",
        names = {},
        descriptions = {
            peamar = "Добывает ресурсы и возводит маратхские постройки.",
            mavala = "Пехотинец с круглым щитом. Обучается в казарме мавалов.",
            marmus = "Стрелок с фитильным мушкетом. Обучается в казарме.",
            bargir = "Всадник с пикой на государственном содержании. Доступен сразу после постройки конного двора.",
            gallivat = "Лёгкое прибрежное судно с латинскими парусами и вёслами.",
            ghurab = "Широкий вооружённый парусный корабль. Постройте литейную и исследуйте конканских корабелов на верфи.",
        },
        shipwrights = { "Конканские корабелы", "Позволяет строить гурабы на верфи." },
    },
    en = {
        nation = "Maratha State",
        names = {},
        descriptions = {
            peamar = "Gathers resources and raises Maratha buildings.",
            mavala = "Shield-bearing infantry trained at the Mavala barracks.",
            marmus = "A matchlock infantryman trained at the barracks.",
            bargir = "A lancer mounted from the state stables. Available as soon as the paga is built.",
            gallivat = "A light coastal craft with lateen sails and banks of oars.",
            ghurab = "A broad, armed sailing ship. Commission the Konkan shipwrights at a shipyard after building a foundry.",
        },
        shipwrights = { "Konkan shipwrights", "Allows the shipyard to build ghurabs." },
    },
    uk = {
        nation = "Держава маратхів",
        names = {},
        descriptions = {
            peamar = "Збирає ресурси та зводить маратхські будівлі.",
            mavala = "Піхотинець із круглим щитом. Наймається у казармі мавалів.",
            marmus = "Стрілець із ґнотовою рушницею. Наймається у казармі.",
            bargir = "Вершник зі списом на державному утриманні. Доступний після спорудження кінного двору.",
            gallivat = "Легке прибережне судно з латинськими вітрилами та веслами.",
            ghurab = "Вітрильний корабель із широким корпусом. Збудуйте ливарню й дослідіть майстрів Конканської верфі.",
        },
        shipwrights = { "Майстри Конканської верфі", "Дозволяє будувати гураби на верфі." },
    },
    cs = {
        nation = "Maráthský stát",
        names = {
            peamar = "Maráthský rolník", mavala = "Pěšák mávala", marmus = "Maráthský mušketýr",
            bargir = "Kopiník bargír", shiledar = "Jezdec šiledár", maroff = "Maráthský havaldár",
            mardrum = "Maráthský bubeník", marbow = "Dekánský lučištník",
            marcen = "Radnice váda", marhou = "Konkanský dům", marbar = "Kasárna mávalů",
            marsta = "Stáje paga", marpor = "Konkanská loděnice", martow = "Pobřežní bašta",
            marbla = "Kovářský dvůr", martem = "Dekánský chrám", maraca = "Síň učenců",
            marart = "Maráthská slévárna", marmil = "Vesnický mlýn", marsto = "Sýpka",
            marmar = "Konkanský bazar", mardip = "Dvůr vyslanců",
            gallivat = "Galivat", ghurab = "Ghurab",
        },
        descriptions = {
            peamar = "Sbírá suroviny a staví maráthské budovy.",
            mavala = "Pěchota se štítem cvičená v kasárnách mávalů.",
            marmus = "Pěšák s doutnákovou mušketou cvičený v kasárnách.",
            bargir = "Kopiník na koni ze státních stájí. Dostupný ihned po postavení stájí paga.",
            gallivat = "Lehké pobřežní plavidlo s latinskými plachtami a řadami vesel.",
            ghurab = "Široká ozbrojená plachetnice. Po postavení slévárny vyzkoumejte v loděnici konkanské loďaře.",
        },
        shipwrights = { "Konkanští loďaři", "Umožňuje loděnici stavět ghuraby." },
    },
    pl = {
        nation = "Państwo Marathów",
        names = {
            peamar = "Chłop maracki", mavala = "Piechur mawala", marmus = "Maracki muszkieter",
            bargir = "Lansjer bargir", shiledar = "Jeździec szyledar", maroff = "Maracki hawaldar",
            mardrum = "Maracki dobosz", marbow = "Dekański łucznik",
            marcen = "Ratusz wada", marhou = "Dom konkański", marbar = "Koszary mawalów",
            marsta = "Stajnie paga", marpor = "Stocznia konkańska", martow = "Bastion nadbrzeżny",
            marbla = "Dziedziniec kowala", martem = "Świątynia dekańska", maraca = "Dom uczonych",
            marart = "Odlewnia maracka", marmil = "Wiejski młyn", marsto = "Spichlerz",
            marmar = "Bazar konkański", mardip = "Dziedziniec posłów",
            gallivat = "Galiwat", ghurab = "Ghurab",
        },
        descriptions = {
            peamar = "Zbiera surowce i wznosi budynki Marathów.",
            mavala = "Piechota z tarczami szkolona w koszarach mawalów.",
            marmus = "Piechur z muszkietem lontowym szkolony w koszarach.",
            bargir = "Lansjer na koniu ze stajni państwowych. Dostępny od razu po wzniesieniu stajni paga.",
            gallivat = "Lekka jednostka przybrzeżna z żaglami łacińskimi i rzędami wioseł.",
            ghurab = "Szeroki, uzbrojony żaglowiec. Po wzniesieniu odlewni zbadaj w stoczni konkańskich szkutników.",
        },
        shipwrights = { "Konkańscy szkutnicy", "Pozwala stoczni budować ghuraby." },
    },
    tu = {
        nation = "Maratha Devleti",
        names = {
            peamar = "Maratha köylüsü", mavala = "Mavala piyadesi", marmus = "Maratha tüfekçisi",
            bargir = "Bargir mızrakçısı", shiledar = "Şiledar süvarisi", maroff = "Maratha havaldarı",
            mardrum = "Maratha davulcusu", marbow = "Dekken okçusu",
            marcen = "Vada konağı", marhou = "Konkan evi", marbar = "Mavala kışlası",
            marsta = "Paga ahırı", marpor = "Konkan tersanesi", martow = "Kıyı tabyası",
            marbla = "Demirci avlusu", martem = "Dekken tapınağı", maraca = "Âlimler konağı",
            marart = "Maratha dökümhanesi", marmil = "Köy değirmeni", marsto = "Tahıl ambarı",
            marmar = "Konkan çarşısı", mardip = "Elçiler avlusu",
            gallivat = "Galivat", ghurab = "Gurab",
        },
        descriptions = {
            peamar = "Kaynak toplar ve Maratha binalarını inşa eder.",
            mavala = "Mavala kışlasında yetiştirilen kalkanlı piyade.",
            marmus = "Kışlada yetiştirilen fitilli tüfekli piyade.",
            bargir = "Devlet ahırlarından atlanan mızraklı süvari. Paga ahırı inşa edilir edilmez kullanılabilir.",
            gallivat = "Latin yelkenli ve kürek sıralı hafif kıyı teknesi.",
            ghurab = "Geniş, silahlı bir yelkenli. Dökümhane inşa ettikten sonra tersanede Konkan gemi ustalarını araştırın.",
        },
        shipwrights = { "Konkan gemi ustaları", "Tersanenin gurab inşa etmesini sağlar." },
    },
}
for _, entry in ipairs(roster) do
    TEXTS.en.names[entry.id] = entry.en
    TEXTS.ru.names[entry.id] = (entry :: any).ru or entry.en
    TEXTS.uk.names[entry.id] = entry.uk
end

local function text(rows: { C3TextRow }, group: string, key: string, value: string)
    table.insert(rows, { table = group, key = key, text = value })
end
for _, locale in ipairs((data.texts :: C3TextsRow).locales :: { C3LocaleRow }) do
    local own = TEXTS[string.lower(locale.locale :: string)] or TEXTS.en
    local rows = locale.texts or {}
    text(rows, "units", "mar", own.nation)
    for _, entry in ipairs(roster) do
        text(rows, "units", entry.id, own.names[entry.id] or entry.en)
        local description = own.descriptions[entry.id] or TEXTS.en.descriptions[entry.id]
        if description then text(rows, "units", entry.id .. ".ext", description) end
    end
    text(rows, "upgrades", "marshipwrights", own.shipwrights[1])
    text(rows, "upgrades", "marshipwrights.ext", own.shipwrights[2])
    locale.texts = rows
end
