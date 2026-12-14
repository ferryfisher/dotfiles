package.path = "/run/current-system/sw/share/hammerspoon/Spoons/?.spoon/init.lua;" .. package.path

local PaperWM = assert(hs.loadSpoon("PaperWM"), "PaperWM.spoon could not be loaded.")
local alert = hs.alert
alert.defaultStyle = {
  strokeWidth = 2,
  strokeColor = { white = 1, alpha = 0.65 },
  fillColor = { white = 0, alpha = 0.75 },
  textColor = { white = 1, alpha = 0.75 },
  textFont = ".AppleSystemUIFont",
  textSize = 15,
  radius = 15,
  atScreenEdge = 2,
  fadeInDuration = 0,
  fadeOutDuration = 0,
  padding = nil,
}
local modal = hs.hotkey.modal.new({ "alt" }, "space")

local actions = PaperWM.actions.actions()
local none = {}
local shift = { "shift" }
local ctrl_shift = { "ctrl", "shift" }

local hotkeys = {
  { none, "h", actions.focus_left },
  { none, "j", actions.focus_down },
  { none, "k", actions.focus_up },
  { none, "l", actions.focus_right },

  { none, "n", actions.focus_next },
  { shift, "N", actions.focus_prev },

  { shift, "H", actions.swap_left },
  { shift, "J", actions.swap_down },
  { shift, "K", actions.swap_up },
  { shift, "L", actions.swap_right },

  { none, "c", actions.center_window },
  { none, "f", actions.full_width },

  { shift, "=", actions.increase_width },
  { none, "-", actions.decrease_width },
  { shift, "\\", actions.increase_height },
  { shift, "-", actions.decrease_height },

  { none, "i", actions.slurp_in },
  { none, "o", actions.barf_out },

  { none, "s", actions.split_screen },
  { shift, "S", actions.toggle_stack },

  { none, "q", actions.toggle_floating },
  { shift, "F", actions.focus_floating },
}

local uuid

function modal:entered()
  uuid = alert("PaperWM", "")
end

function modal:exited()
  if uuid then
    alert.closeSpecific(uuid)
    uuid = nil
  end
end

modal:bind(none, "escape", function()
  modal:exit()
end)

local function bind(mods, key, fn)
  assert(fn, "missing PaperWM action for key: " .. key)

  modal:bind(mods, key, function()
    fn()
    modal:exit()
  end)
end

for i = 1, #hotkeys do
  local hotkey = hotkeys[i]
  bind(hotkey[1], hotkey[2], hotkey[3])
end

for i = 1, 9 do
  local key = tostring(i)
  bind(ctrl_shift, key, actions["move_window_" .. key])
end

PaperWM.default_width = 1
PaperWM.external_bar = { top = 32 }
PaperWM.window_gap = 5

PaperWM:start()
