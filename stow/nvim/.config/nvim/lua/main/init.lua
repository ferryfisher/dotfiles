local api = vim.api
local autocmd = api.nvim_create_autocmd
local group = api.nvim_create_augroup("ferry", {})

do
  local filetypes = {
    "asm",
    "bash",
    "c",
    "cpp",
    "diff",
    "gitattributes",
    "gitcommit",
    "gitconfig",
    "gitignore",
    "go",
    "json",
    "jsonc",
    "llvm",
    "lua",
    "markdown",
    "nasm",
    "nix",
    "ocaml",
    "proto",
    "python",
    "query",
    "rust",
    "sh",
    "sql",
    "sshconfig",
    "tex",
    "toml",
    "typst",
    "vim",
    "vimdoc",
    "yaml",
    "zig",
  }

  local auxiliary_parsers = { "comment", "luadoc" }
  local win_findbuf = vim.fn.win_findbuf
  local installed
  local installing = {}

  autocmd("FileType", {
    desc = "Treesitter",
    pattern = filetypes,
    group = group,
    callback = function(opts)
      local buf = opts.buf
      local bo = vim.bo[buf]
      local ft = bo.filetype
      local nvim_ts = require("nvim-treesitter")
      local ts = vim.treesitter
      local lang = ts.language.get_lang(ft)
        or error(string.format("unable to determine parser for buffer %d (filetype: %q)", buf, ft))

      if not installed then
        installed = {}
        local parsers = nvim_ts.get_installed("parsers")
        for i = 1, #parsers do
          installed[parsers[i]] = true
        end

        local missing = {}
        for i = 1, #auxiliary_parsers do
          local parser = auxiliary_parsers[i]
          if not installed[parser] then
            missing[#missing + 1] = parser
          end
        end

        if #missing > 0 then
          nvim_ts.install(missing):await(function(err, ok)
            if err or not ok then
              return
            end

            vim.schedule(function()
              for i = 1, #missing do
                local parser = missing[i]
                if ts.language.add(parser) then
                  installed[parser] = true
                end
              end
            end)
          end)
        end
      end

      local wins = win_findbuf(buf)
      for i = 1, #wins do
        local wo = vim.wo[wins[i]][0]
        if not wo.diff then
          wo.foldexpr = ts.foldexpr
          wo.foldmethod = "expr"
        end
      end

      bo.indentexpr = nvim_ts.indentexpr

      if installed[lang] then
        ts.start(buf, lang)
        return
      end

      local waiters = installing[lang]
      if waiters then
        waiters[buf] = ft
        return
      end

      waiters = { [buf] = ft }
      installing[lang] = waiters

      nvim_ts.install(lang):await(function(err, ok)
        vim.schedule(function()
          installing[lang] = nil

          if err or not ok or not ts.language.add(lang) then
            return
          end

          installed[lang] = true

          for waiter_buf, expected_ft in next, waiters do
            if
              api.nvim_buf_is_loaded(waiter_buf) and vim.bo[waiter_buf].filetype == expected_ft
            then
              ts.start(waiter_buf, lang)
            end
          end
        end)
      end)
    end,
  })
end

do
  local match = string.match
  local mode = api.nvim_get_mode
  local wo = vim.wo

  local function is_visual_mode(m)
    return match(m, "^[vV\x16]") ~= nil
  end

  autocmd("ModeChanged", {
    desc = "Relative lines in visual mode",
    group = group,
    pattern = { "*:[vV\x16]*", "[vV\x16]*:*" },
    callback = function()
      wo.relativenumber = wo.number and is_visual_mode(mode().mode)
    end,
  })

  autocmd({ "WinEnter", "WinLeave" }, {
    desc = "Sync visual-mode numbering",
    group = group,
    callback = function(args)
      wo.relativenumber = args.event == "WinEnter" and wo.number and is_visual_mode(mode().mode)
    end,
  })
end

autocmd({ "TextPutPost", "TextYankPost" }, {
  desc = "Highlight yank",
  group = group,
  callback = function()
    vim.hl.hl_op({ higroup = "IncSearch" })
  end,
})

autocmd("InsertEnter", {
  desc = "Autopairs",
  group = group,
  once = true,
  callback = function()
    require("main.pairs")
  end,
})

autocmd("UIEnter", {
  desc = "Entry point",
  group = group,
  once = true,
  callback = function()
    vim.schedule(function()
      require("main.keymap")
      require("main.statusline")
      require("main.lsp")
      require("vim._core.ui2").enable({
        msg = {
          targets = { default = "cmd", progress = "msg" },
        },
      })

      local packadd = vim.cmd.packadd
      packadd("nohlsearch")
      packadd("nvim.undotree")
    end)
  end,
})

require("main.options")
