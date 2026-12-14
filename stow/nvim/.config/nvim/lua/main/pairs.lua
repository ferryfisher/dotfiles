local api = vim.api
local get_cursor = api.nvim_win_get_cursor
local get_line = api.nvim_get_current_line
local map = vim.keymap.set
local pumvisible = vim.fn.pumvisible
local expr = { expr = true }

local pair = {
  ['"'] = '"',
  ["'"] = "'",
  ["("] = ")",
  ["["] = "]",
  ["`"] = "`",
  ["{"] = "}",
}

local function in_pair()
  local col = get_cursor(0)[2]

  if col == 0 then
    return false
  end

  local line = get_line()

  return pair[line:sub(col, col)] == line:sub(col + 1, col + 1)
end

local function next_char()
  local col = get_cursor(0)[2]
  return get_line():sub(col + 1, col + 1)
end

local left = "<C-g>U<Left>"
local right = "<C-g>U<Right>"

for open, close in next, pair do
  local insert = open .. close .. left

  if open == "'" then
    map("i", "'", function()
      local col = get_cursor(0)[2]
      local line = get_line()

      if line:sub(col + 1, col + 1) == "'" then
        return right
      end

      if col > 0 and line:sub(col, col):match("%a") then
        return "'"
      end

      return insert
    end, expr)
  elseif open == close then
    map("i", open, function()
      return next_char() == open and right or insert
    end, expr)
  else
    map("i", open, insert)

    map("i", close, function()
      return next_char() == close and right or close
    end, expr)
  end
end

map("i", "<BS>", function()
  return in_pair() and "<BS><Del>" or "<BS>"
end, expr)

map("i", "<CR>", function()
  if pumvisible() ~= 0 then
    return "<CR>"
  end

  return in_pair() and "<CR><Esc>O" or "<CR>"
end, expr)
