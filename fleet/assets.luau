--!strict
-- The fleet's assets. A ship of the fleet is one of the original's ships
-- with another hull: each object and actor here is a section of the
-- original's with this ship's fields over it, mapped as the base game
-- maps its own (docs/addons.md). The art lies in the folders beside this
-- file.
local data: C3AssetData = ...

local Base = require("@vanilla/base")
local Enums = require("@lib/enums")
local extend = Base.extend

-- Objects and actors ------------------------------------------------------------
local Content = require("@vanilla/content")(data, "fleet")
local object, actor, clips, meshes = Content.object, Content.actor, Content.clips, Content.meshes
local part, flag, sail = Content.part, Content.flag, Content.sail

-- A hull rocks through one cycle of frames whatever it does; a ship with
-- two batteries fires the second the same way.
local HULL = clips { { "idle", 1, 280 }, { "walk", 1, 280 }, { "death", 1, 280 }, { "attack0", 1, 280 } }
local TWO_BATTERIES = clips { { "idle", 1, 280 }, { "walk", 1, 280 }, { "death", 1, 280 }, { "attack0", 1, 280 }, { "attack1", 1, 280 } }
-- Sails and oars that also row: the ketch's sails and all the galleass carries.
local ROWED = clips {
  { "idle", 1, 60 }, { "idle_to_walk", 61, 90 }, { "walk", 91, 170 }, { "walk2", 181, 269 }, { "walk_to_idle", 271, 299 },
}

-- Whole hull, four construction stages, then two sinking stages.
local STATES = { "", "1", "2", "3", "4", "_death1", "_death2" }

-- A ship: its hull and, behind it, the object that shows it through its
-- states. Every hull is the original frigate's object in this ship's box
-- (its minimum and maximum corner), and moves as the original ship named.
local function ship(name: string, original: string, yardMaterial: string, box: { number }, animations: { any }?)
  local hull, states, stateMeshes, stateMaterials = {}, {}, {}, {}
  for index, state in ipairs(STATES) do
    hull[index], states[index] = name .. state, name .. state .. "a"
    local material = if tonumber(state) ~= nil then yardMaterial else name
    stateMeshes[index] = { DefaultMaterialName = material, UseableMaterials = { material } }
    stateMaterials[index] = material
  end
  local frames = { TransformationFrameList = { LoadFromFile = "models/" .. name .. ".tlf" } }
  object(name .. "a", "data/objects/units/attach/ferrya.prop", { MaterialProperty = { Mesh = stateMeshes } })
  object(name, "data/objects/units/frigate.prop", {
    MaterialProperty = { Mesh = meshes(name, #hull) },
    FrameAnimationProperty = { FrameAnimationCyclesLibName = name },
    AutoChildrenProperty = { Mesh = { { Enabled = true, Children = { {
      Enabled = true, Useable = true, BaseName = name .. "a", RaceName = "units", DefaultMeshName = name .. "a.mesh",
      Mesh = states, DefaultMaterialName = name, Materials = stateMaterials,
    } } } } },
    CollisionMeshProperty = {
      CustomBoundingAABBMin = { X = box[1], Y = box[2], Z = box[3] },
      CustomBoundingAABBMax = { X = box[4], Y = box[5], Z = box[6] },
    },
  })
  actor(name .. "a", "data/actors/units/attach/" .. original .. "a.actor", "osm", states, animations or HULL, frames)
  actor(name, "data/actors/units/" .. original .. ".actor", "osm", hull, animations or HULL, frames)
end

flag("linearship18", "battleship_flag2", "linearship18_cloth", 150)
flag("linearship18", "battleship_flag3", "linearship18_cloth", 150)
flag("linearship18", "battleship_flag4", "linearship18_cloth", 150)
sail("linearship18", "battleship_sail", clips { { "idle", 1, 60 }, { "idle_to_walk", 60, 90 }, { "walk", 90, 150 }, { "walk_to_idle", 150, 180 } })
ship("linearship18", "battleship", "xebeca", { -1.82104063, -0.9998913, -5.743718, 1.82104063, 2.73972774, 4.737207 })

flag("cutter18", "yacht_flag1", "cutter18_flag", 149)
sail("cutter18", "yacht_sail", clips { { "idle", 1, 60 }, { "idle_to_walk", 61, 90 }, { "walk", 91, 120 }, { "walk_to_idle", 121, 149 } })
ship("cutter18", "yacht", "xebeca", { -0.362947434, -0.203684047, -1.18723762, 0.362947434, 0.646412253, 1.09448469 })

flag("ketch18", "galley_flag1", "ketch18_flag", 299)
flag("ketch18", "galley_flag2", "ketch18_flag", 299)
sail("ketch18", "galley_sail", ROWED)
ship("ketch18", "galley", "xebeca", { -0.7011664, -0.280466557, -2.92152667, 0.7011664, 0.8004983, 2.92152667 }, TWO_BATTERIES)

flag("frigate18", "battleship_flag1", "frigate18_flag", 59)
flag("frigate18", "battleship_flag2", "frigate18_flag", 59)
flag("frigate18", "battleship_flag3", "frigate18_flag", 59)
sail("frigate18", "battleship_sail", clips { { "idle", 1, 60 }, { "idle_to_walk", 61, 89 }, { "walk", 90, 120 }, { "walk_to_idle", 121, 150 } })
ship("frigate18", "battleship", "frigate", { -0.886662543, -0.512293935, -3.28393531, 0.886662543, 1.116538, 3.28393531 })

-- The galleass rows as it sails: its flag, oars and three sails are the
-- original galley's parts on one clock, the sails in the cloth shader.
local ROWING = { Interval = 30 }
local CLOTH = { Interval = 30, ShaderLODList = { List = { { ShaderID = 7, ShaderIDNoBones = 7 } } } }
part("galleass_flag1", "galley_flag1", "galleass_flag", ROWED, "galleass_sail", ROWING)
part("galleass_paddle_l", "galley_paddle_l", "galleass", ROWED, "galleass_sail", ROWING)
part("galleass_paddle_r", "galley_paddle_r", "galleass", ROWED, "galleass_sail", ROWING)
part("galleass_sail_fore", "galley_flag1", "galleass_sails", ROWED, "galleass_sail", CLOTH)
part("galleass_sail_main", "galley_flag1", "galleass_sails", ROWED, "galleass_sail", CLOTH)
part("galleass_sail_mizzen", "galley_flag1", "galleass_sails", ROWED, "galleass_sail", CLOTH)
ship("galleass", "galley", "galleass", { -0.8266453, -0.19, -3.375, 0.8266453, 0.86, 3.375 }, TWO_BATTERIES)

-- Animation cycles -------------------------------------------------------------
local cycle_libraries = data.cycle_libraries :: { C3AnimationCycleLibraryRow }

local function cycles(name: string, rows: { C3AnimationCycleRow })
  cycle_libraries[#cycle_libraries + 1] = { name = name, cycles = rows }
end

-- A ship that moves as none of the original's does says its cycles as
-- rows. A cycle turns and moves the object as it runs (track), plays an
-- animation a number of times (play) and calls a state of the unit (call).
local Action = Enums.AnimationCycleActionType
local function track(turn: number, move: number): C3AnimationCycleActionRow
  return { action = Action.TrackPoint, track_point_turn_step = turn, track_point_move_step = move, animation_name = "", execute_state_name = "" }
end
local function play(animation: string, times: number): C3AnimationCycleActionRow
  return { action = Action.Animation, animation_name = animation, execute_state_name = "", number_cycle = times }
end
local function call(state: string): C3AnimationCycleActionRow
  return { action = Action.ExecuteState, animation_name = "", execute_state_name = state }
end

cycles("linearship18", Base.cycles(Base.section("data/animations/acl/battleship.acl")))
cycles("linearship18_sail", Base.cycles(Base.section("data/animations/acl/shipsail.acl")))
cycles("cutter18", Base.cycles(Base.section("data/animations/acl/yacht.acl")))
cycles("cutter18_sail", Base.cycles(Base.section("data/animations/acl/shipsail.acl")))
cycles("ketch18", {
  { name = "idle", from = "idle", global = track(4.45, 0), items = { play("idle", 1) } },
  { name = "walk", from = "walk", global = track(4.45, 0.0375), items = { play("walk", 1) } },
  {
    name = "attack0", from = "attack0", global = track(4.45, 0),
    items = { call("OnAclAnimationReachedAttack"), play("attack0", 1), call("OnAclAnimationReachedAttackEnd") },
  },
  {
    name = "attack1", from = "attack1", global = track(4.45, 0),
    items = { call("OnAclAnimationReachedAttack"), play("attack1", 1), call("OnAclAnimationReachedAttackEnd") },
  },
  { name = "death", from = "death", global = track(10, 0), items = { play("death", 1) } },
})
cycles("ketch18_sail", Base.cycles(Base.section("data/animations/acl/shipsail.acl")))
cycles("frigate18", Base.cycles(Base.section("data/animations/acl/frigate.acl")))
cycles("frigate18_sail", Base.cycles(Base.section("data/animations/acl/shipsail.acl")))
cycles("galleass", {
  { name = "idle", from = "idle", global = track(4.45, 0), items = { play("idle", 1) } },
  { name = "walk", from = "walk", global = track(4.45, 0.0375), items = { play("walk", 1) } },
  {
    name = "attack1", from = "attack1", global = track(4.45, 0),
    items = { call("OnAclAnimationReachedAttack"), play("attack1", 1), call("OnAclAnimationReachedAttackEnd") },
  },
  { name = "death", from = "death", global = track(10, 0), items = { play("death", 1) } },
})
cycles("galleass_sail", {
  { name = "idle", from = "idle", items = { play("idle", 1) } },
  { name = "walk", from = "idle", items = { play("walk", 1) } },
  { name = "idle", from = "walk", items = { play("idle", 1) } },
  { name = "walk", from = "walk", items = { play("walk", 1) } },
})

-- Materials -------------------------------------------------------------------
-- A ship's material, as the original's ships have theirs: the reference
-- unit material, seen from both sides, without a highlight.
local SHIP = extend("data/materials/ref/refunit.mat") {
  Material = { FaceCulling = "fcNoCull", FrontProperties = { Specular = { Red = 0, Green = 0, Blue = 0 } } },
}
for _, name in ipairs({
  "linearship18", "linearship18_cloth", "linearship18_sails", "cutter18", "cutter18_sails", "cutter18_flag",
  "ketch18", "ketch18_sails", "ketch18_flag", "frigate18", "frigate18_sails", "frigate18_flag", "galleass",
  "galleass_sails", "galleass_flag",
}) do
  Content.material(name, SHIP)
end

-- Icons -----------------------------------------------------------------------
-- Every ship and its research, in the order the atlas holds them.
local icon = Content.icon("fleet_icons", "icons/ships.bmp", 512, 64, 46)
for cell, name in ipairs({
  "icons.unit.linearship18", "icons.unit.galleass", "icons.upg.%nat%newvict", "icons.upg.%nat%healingvic",
  "icons.unit.cutter18", "icons.upg.%nat%newkutt", "icons.unit.ketch18", "icons.upg.%nat%newkech",
  "icons.unit.frigate18", "icons.upg.%nat%newfreg",
}) do
  icon(name, cell - 1)
end

-- Texts -----------------------------------------------------------------------
-- What the fleet is called, by locale and by the table the game keeps such
-- a text in: one file a locale under locale/. A locale without its own
-- reads the English.
local TEXTS: { [string]: { [string]: { [string]: string } } } = {
  cs = require("@fleet/locale/cs"),
  de = require("@fleet/locale/de"),
  en = require("@fleet/locale/en"),
  es = require("@fleet/locale/es"),
  fr = require("@fleet/locale/fr"),
  it = require("@fleet/locale/it"),
  pl = require("@fleet/locale/pl"),
  ru = require("@fleet/locale/ru"),
  po = require("@fleet/locale/po"),
  tu = require("@fleet/locale/tu"),
  uk = require("@fleet/locale/uk"),
}

for _, locale in ipairs((data.texts :: C3TextsRow).locales :: { C3LocaleRow }) do
  local own = TEXTS[string.lower(locale.locale :: string)] or TEXTS.en
  local added = locale.texts or {}
  for _, name in ipairs({ "units", "upgrades" }) do
    local keys = {}
    local entries = own[name] or TEXTS.en[name]
    for key in pairs(entries) do keys[#keys + 1] = key end
    table.sort(keys)
    for _, key in ipairs(keys) do added[#added + 1] = { table = name, key = key, text = entries[key] } end
  end
  locale.texts = added
end
