local bind = rex.bind
local prefix = "ctrl+space"
local lead = prefix .. ">"
local shift_lead = lead .. "shift+"

local keymap = {
  { prefix, "pane.send_key", { key = prefix } },

  { "c", "client.tab.new" },
  { "shift+7", "client.tab.close" },
  { "n", "client.tab.next" },
  { "p", "client.tab.previous" },
  { ",", "client.tab.rename" },
  { "shift+,", "client.tab.move.backward" },
  { "shift+.", "client.tab.move.forward" },

  { "=", "pane.balance" },
  { "shift+\\", "pane.split.right" },
  { "shift+5", "pane.split.right" },
  { "-", "pane.split.down" },
  { "shift+'", "pane.split.down" },
  { "z", "pane.zoom" },
  { "x", "pane.close" },
  { "[", "pane.copy_mode.enter" },

  { "s", "session.switch" },
  { "shift+9", "session.previous" },
  { "shift+0", "session.next" },
  { "shift+4", "session.rename" },

  { "shift+r", "client.config.reload" },
}

for i = 1, #keymap do
  local map = keymap[i]
  bind(lead .. map[1], map[2], map[3])
end

for i = 1, 9 do
  bind(lead .. i, "client.tab.goto", { index = i })
end

local dirs = { h = "left", j = "down", k = "up", l = "right" }
for key, dir in next, dirs do
  bind(lead .. key, "pane.focus." .. dir)
  bind(shift_lead .. key, "pane.resize", { direction = dir })
end
