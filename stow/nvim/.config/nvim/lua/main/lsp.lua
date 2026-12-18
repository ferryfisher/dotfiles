local api = vim.api
local autocmd = api.nvim_create_autocmd
local group = api.nvim_create_augroup("ferry.lsp", { clear = true })
local lsp = vim.lsp
local alphabet = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
local patched = {}

local function patch_triggers(id, provider)
  if patched[id] then
    return
  end

  patched[id] = true

  local chars = provider.triggerCharacters or {}
  local seen = {}

  for i = 1, #chars do
    seen[chars[i]] = true
  end

  local n = #chars
  for i = 1, #alphabet do
    local char = alphabet:sub(i, i)
    if not seen[char] then
      n = n + 1
      chars[n] = char
    end
  end

  provider.triggerCharacters = chars
end

autocmd("LspAttach", {
  group = group,
  callback = function(args)
    local client = lsp.get_client_by_id(args.data.client_id)

    if not client or not client:supports_method("textDocument/completion", args.buf) then
      return
    end

    local provider = client.server_capabilities.completionProvider

    if provider then
      patch_triggers(client.id, provider)
    end

    lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
  end,
})

autocmd("LspDetach", {
  group = group,
  callback = function(args)
    local id = args.data.client_id
    local client = lsp.get_client_by_id(id)

    if not client or client:is_stopped() then
      patched[id] = nil
    end
  end,
})

lsp.log.set_level(vim.log.levels.OFF)

do
  local normalize = vim.fs.normalize
  local uri = vim.uri
  local uv = vim.uv

  local function keep_watcher(watcher)
    local pattern = type(watcher) == "table" and watcher.globPattern or nil
    if type(pattern) ~= "table" then
      return true
    end

    local base = pattern.baseUri
    local raw = type(base) == "string" and base or (type(base) == "table" and base.uri or nil)
    if type(raw) ~= "string" then
      return true
    end

    local parsed = uri.parse(raw)
    if not parsed or parsed.scheme ~= "file" then
      return true
    end

    local _, _, err = uv.fs_stat(normalize(uri.to_fname(parsed)))
    return err ~= "ENOENT"
  end

  local function filter_registration(reg)
    if type(reg) ~= "table" or reg.method ~= "workspace/didChangeWatchedFiles" then
      return reg
    end

    local opts = reg.registerOptions
    if type(opts) ~= "table" or type(opts.watchers) ~= "table" then
      return reg
    end

    local watchers = {}
    for i = 1, #opts.watchers do
      local watcher = opts.watchers[i]
      if keep_watcher(watcher) then
        watchers[#watchers + 1] = watcher
      end
    end

    if #watchers == #opts.watchers then
      return reg
    end

    return vim.tbl_extend("force", reg, {
      registerOptions = vim.tbl_extend("force", opts, { watchers = watchers }),
    })
  end

  lsp.config("*", {
    handlers = {
      ["client/registerCapability"] = function(err, params, ctx, cfg)
        if type(params) == "table" and type(params.registrations) == "table" then
          local regs = params.registrations
          local filtered = {}
          local changed = false

          for i = 1, #regs do
            local reg = regs[i]
            local next_reg = filter_registration(reg)
            filtered[i] = next_reg
            changed = changed or next_reg ~= reg
          end

          if changed then
            params = vim.tbl_extend("force", params, { registrations = filtered })
          end
        end

        return lsp.handlers["client/registerCapability"](err, params, ctx, cfg)
      end,
    },
  })
end

lsp.enable({
  "asm-lsp",
  "clangd",
  "lua_ls",
  "nib",
  "ocamllsp",
  "rust_analyzer",
})

vim.diagnostic.config({
  severity_sort = true,
  update_in_insert = true,
  virtual_text = { current_line = true },
  signs = {
    text = { "●", "●", "●", "●" },
  },
})
