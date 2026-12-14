local permissions_hlgroup = {
  ["-"] = "NonText",
  ["r"] = "DiagnosticHint",
  ["w"] = "DiagnosticWarn",
  ["x"] = "DiagnosticError",
  ["s"] = "DiagnosticInfo",
}

local type_hlgroup = {
  ["-"] = "NonText",
  ["d"] = "Directory",
  ["l"] = "Special",
  ["p"] = "Conceal",
  ["s"] = "Underlined",
}

return {
  "stevearc/oil.nvim",
  cmd = "Oil",
  event = "BufReadCmd oil://*",

  init = function()
    local api = vim.api
    local isdirectory = vim.fn.isdirectory
    local group = api.nvim_create_augroup("plugins.oil", { clear = true })

    api.nvim_create_autocmd("BufEnter", {
      group = group,
      pattern = "oil://*",
      callback = function()
        require("oil.actions").cd.callback({
          scope = "win",
          silent = true,
        })
      end,
    })

    local function load_oil(bufs)
      require("oil")
      for i = 1, #bufs do
        api.nvim_exec_autocmds("BufAdd", { group = "Oil", buffer = bufs[i] })
      end
    end

    if not vim.o.diff then
      local bufs = api.nvim_list_bufs()
      for i = 1, #bufs do
        if isdirectory(api.nvim_buf_get_name(bufs[i])) == 1 then
          load_oil(bufs)
          return
        end
      end
    end

    api.nvim_create_autocmd("BufAdd", {
      group = group,
      nested = true,
      callback = function(args)
        if package.loaded.oil then
          return true
        end

        if isdirectory(args.file) == 1 then
          load_oil({ args.buf })
          return true
        end
      end,
    })
  end,

  keys = {
    {
      "-",
      "<cmd>Oil<cr>",
      desc = "Oil parent directory",
    },
  },

  opts = {
    delete_to_trash = true,
    watch_for_changes = true,
    columns = {
      {
        "type",
        icons = {
          directory = "d",
          fifo = "p",
          file = "-",
          link = "l",
          socket = "s",
        },
        highlight = function(string)
          return type_hlgroup[string] or type_hlgroup["-"]
        end,
      },
      {
        "permissions",
        highlight = function(string)
          local hl = {}

          for i = 1, #string do
            hl[i] = {
              permissions_hlgroup[string:sub(i, i)] or permissions_hlgroup["-"],
              i - 1,
              i,
            }
          end

          return hl
        end,
      },
      { "size", align = "right", highlight = "Number" },
      { "mtime", highlight = "String" },
    },
    keymaps = {
      ["<M-s>"] = { "actions.select", opts = { horizontal = true } },
      ["<M-v>"] = { "actions.select", opts = { vertical = true } },
      ["<C-h>"] = false,
      ["<C-j>"] = false,
      ["<C-k>"] = false,
      ["<C-l>"] = false,
      ["<C-s>"] = false,
    },
    view_options = {
      show_hidden = true,
      is_always_hidden = function(name)
        return name == ".."
      end,
    },
  },
}
