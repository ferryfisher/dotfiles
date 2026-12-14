local api = vim.api
local autocmd = api.nvim_create_autocmd
local augroup = api.nvim_create_augroup
local diagnostic = vim.diagnostic
local keymap = vim.keymap.set
local lsp = vim.lsp
local buf = lsp.buf

local map
local nmap
do
  -- Create a buffer to reuse for options.
  local opts = { silent = true }

  --- Maps `key` in `mode` to `mapped` with `desc` as the description.
  --- @param mode string|string[]
  --- @param key string
  --- @param mapped string|function
  --- @param desc? string
  map = function(mode, key, mapped, desc)
    opts.desc = desc

    keymap(mode, key, mapped, opts)
  end

  --- Maps `key` in normal mode to `mapped` with `desc` as the description.
  --- @param key string
  --- @param mapped string|function
  --- @param desc? string
  nmap = function(key, mapped, desc)
    map("n", key, mapped, desc)
  end
end

--- Removes boilerplate for command mappings.
--- @param command string
local function cmd(command)
  return "<cmd>" .. command .. "<cr>"
end

-- LSP mappings
autocmd("LspAttach", {
  group = augroup("ferry.keymap", { clear = true }),
  once = true,

  callback = function()
    nmap("<leader>ld", buf.definition, "Find definition of symbol at point")
    nmap("<leader>lr", buf.references, "List all references to symbol at point")
    nmap("<leader>ln", buf.rename, "Rename symbol at point")
    map({ "n", "x" }, "<leader>la", buf.code_action, "Perform code action at point")
    nmap("<leader>ls", buf.signature_help, "Show signature help for function at point")
    nmap("<leader>li", buf.implementation, "Go to implementation of symbol at point")
    nmap("<leader>lt", buf.type_definition, "Find type definition of symbol at point")
    nmap("<leader>le", diagnostic.open_float, "Show diagnostics for line at point")
  end,
})
-- General
nmap("<C-q>", cmd("q"))
nmap("<C-s>", cmd("write"))
nmap("<C-n>", cmd("set number!"))

-- Move lines
nmap("<A-j>", cmd("move .+1") .. "==")
nmap("<A-k>", cmd("move .-2") .. "==")

-- Windows
nmap("<C-h>", "<C-w>h")
nmap("<C-j>", "<C-w>j")
nmap("<C-k>", "<C-w>k")
nmap("<C-l>", "<C-w>l")
nmap("<A-]>", cmd("vertical resize -5"))
nmap("<A-[>", cmd("vertical resize +5"))

-- Multicursors
do
  local multicursor_ns = api.nvim_create_namespace("nvim.multicursor")
  nmap("<leader>mc", function()
    api.nvim_buf_clear_namespace(0, multicursor_ns, 0, -1)
  end, "Multicursors clear")
end

-- Hybrid mode
do
  local modes = { "i", "c" }

  keymap(modes, "<C-d>", "<Del>")
  keymap(modes, "<C-e>", "<End>")
  keymap(modes, "<C-b>", "<Left>")
  keymap(modes, "<C-f>", "<Right>")
  keymap(modes, "<C-n>", "<Down>")
  keymap(modes, "<C-p>", "<Up>")
end

keymap("c", "<C-a>", "<Home>")
keymap("i", "<C-a>", "<C-o>^")
