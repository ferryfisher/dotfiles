local api = vim.api
local get_buf_var = api.nvim_buf_get_var
local set_buf_var = api.nvim_buf_set_var
local redraw = api.nvim__redraw
local diagnostic = vim.diagnostic
local lsp = vim.lsp
local schedule = vim.schedule
local next = next
local pcall = pcall

local basename = vim.fs.basename
local dirname = vim.fs.dirname

local statusline = "%{%get(b:, 'ferry_statusline', '')%}"
local buffers = {}
local redraw_pending = {}

local function escape(value)
  return (value:gsub("%%", "%%%%"))
end

local function highlight(group, value)
  return "%#" .. group .. "#" .. value .. "%*"
end

local function request_redraw(bufnr)
  if redraw_pending[bufnr] then
    return
  end

  redraw_pending[bufnr] = true

  schedule(function()
    redraw_pending[bufnr] = nil

    if api.nvim_buf_is_loaded(bufnr) then
      redraw({ buf = bufnr, statusline = true })
    end
  end)
end

local function refresh(buffer)
  local meta = buffer.filetype ~= ""
      and (buffer.diagnostics ~= "" and buffer.filetype .. " " .. buffer.diagnostics or buffer.filetype)
    or buffer.diagnostics

  local value = buffer.file
    .. (buffer.progress ~= "" and " " .. buffer.progress or "")
    .. (buffer.git ~= "" and " " .. buffer.git or "")
    .. "%="
    .. buffer.lsp
    .. (meta ~= "" and " (" .. meta .. ")" or "")
    .. " %P (L%-3l, C%-2c)"

  if value == buffer.statusline then
    return
  end

  buffer.statusline = value
  set_buf_var(buffer.bufnr, "ferry_statusline", value)
  request_redraw(buffer.bufnr)
end

local function update_buffer(bufnr, update, ...)
  local buffer = buffers[bufnr]

  if not buffer then
    return
  end

  update(buffer, ...)
  refresh(buffer)
end

local update_diagnostics
do
  local count = diagnostic.count
  local is_enabled = diagnostic.is_enabled
  local severity = diagnostic.severity
  local ERROR = severity.ERROR
  local WARN = severity.WARN
  local INFO = severity.INFO

  update_diagnostics = function(buffer)
    local bufnr = buffer.bufnr

    if buffer.lsp == "" or not is_enabled({ bufnr = bufnr }) then
      buffer.diagnostics = ""
      return
    end

    local counts = count(bufnr)
    buffer.diagnostics = "["
      .. highlight("DiagnosticError", counts[ERROR] or 0)
      .. " "
      .. highlight("DiagnosticWarn", counts[WARN] or 0)
      .. " "
      .. highlight("DiagnosticInfo", counts[INFO] or 0)
      .. "]"
  end
end

local update_file
do
  local bo = vim.bo
  local o = vim.o
  local format = string.format
  local encoding = {
    [""] = "U",
    ["utf-8"] = "U",
    ["latin1"] = "1",
  }
  local fileformat = {
    unix = ":",
    dos = "\\",
    mac = "/",
  }
  local flags = "%{&ro ? (&mod ? '%*' : '%%') : (&mod ? '**' : '--')}"

  local function render(options, name)
    local path = name == "" and "[No Name]"
      or escape(format("%s/%s", basename(dirname(name)), basename(name)))

    return (encoding[options.fileencoding] or "-")
      .. (o.encoding == "utf-8" and "U" or "")
      .. (fileformat[options.fileformat] or ":")
      .. flags
      .. "-  T%{tabpagenr()} "
      .. highlight("Title", path)
  end

  update_file = function(buffer)
    local bufnr = buffer.bufnr
    buffer.file = render(bo[bufnr], api.nvim_buf_get_name(bufnr))
  end
end

local update_filetype
do
  local bo = vim.bo

  update_filetype = function(buffer)
    local ft = bo[buffer.bufnr].filetype
    buffer.filetype = ft ~= "" and escape(ft:sub(1, 1):upper() .. ft:sub(2)) or ""
  end
end

local update_git
do
  local function render(head, added, changed, removed)
    local out = head ~= "" and "Git:" .. escape(head) or ""

    if added > 0 then
      out = (out ~= "" and out .. " " or "") .. highlight("diffAdded", "+" .. added)
    end

    if changed > 0 then
      out = (out ~= "" and out .. " " or "") .. highlight("diffChanged", "~" .. changed)
    end

    if removed > 0 then
      out = (out ~= "" and out .. " " or "") .. highlight("diffRemoved", "-" .. removed)
    end

    return out
  end

  update_git = function(buffer)
    local ok, status = pcall(get_buf_var, buffer.bufnr, "gitsigns_status_dict")

    if not ok or type(status) ~= "table" then
      buffer.git = ""
      return
    end

    buffer.git = render(
      type(status.head) == "string" and status.head or "",
      type(status.added) == "number" and status.added or 0,
      type(status.changed) == "number" and status.changed or 0,
      type(status.removed) == "number" and status.removed or 0
    )
  end
end

local update_lsp
do
  local concat = table.concat
  local names = {}

  local function render(clients, detached)
    local count = 0

    for i = 1, #clients do
      local client = clients[i]
      if client.id ~= detached then
        count = count + 1
        names[count] = client.name
      end
    end

    if count == 0 then
      return ""
    end

    return "[" .. escape(concat(names, ",", 1, count)) .. "]"
  end

  update_lsp = function(buffer, detached)
    buffer.lsp = render(lsp.get_clients({ bufnr = buffer.bufnr }), detached)
  end
end

local clear_lsp_progress
local has_lsp_progress
local track_lsp_progress
local update_lsp_progress
do
  local spinner = { "|", "/", "-", "\\" }
  local active = {}

  clear_lsp_progress = function(client_id)
    active[client_id] = nil
  end

  has_lsp_progress = function(bufnr, detached)
    local clients = lsp.get_clients({ bufnr = bufnr })

    for i = 1, #clients do
      local id = clients[i].id
      if id ~= detached then
        local tokens = active[id]
        if tokens and next(tokens) ~= nil then
          return true
        end
      end
    end

    return false
  end

  track_lsp_progress = function(client_id, token, kind)
    if token == nil then
      return kind ~= "end"
    end

    local tokens = active[client_id]

    if kind == "end" then
      if tokens then
        tokens[token] = nil
        if next(tokens) == nil then
          active[client_id] = nil
        end
      end
      return false
    end

    if not tokens then
      tokens = {}
      active[client_id] = tokens
    end
    tokens[token] = true
    return true
  end

  update_lsp_progress = function(buffer, running)
    if running or has_lsp_progress(buffer.bufnr) then
      local index = buffer.spinner % #spinner + 1
      buffer.spinner = index
      buffer.progress = spinner[index]
    else
      buffer.spinner = 0
      buffer.progress = ""
    end
  end
end

do
  local group = api.nvim_create_augroup("ferry.statusline", { clear = true })
  local autocmd = api.nvim_create_autocmd
  local get_option = api.nvim_get_option_value
  local set_option = api.nvim_set_option_value
  local win_type = vim.fn.win_gettype

  local function initialize(bufnr)
    local buffer = {
      bufnr = bufnr,
      file = "",
      filetype = "",
      progress = "",
      git = "",
      lsp = "",
      diagnostics = "",
      statusline = "",
      spinner = 0,
    }

    buffers[bufnr] = buffer

    update_file(buffer)
    update_filetype(buffer)
    update_lsp(buffer)
    if buffer.lsp ~= "" and has_lsp_progress(bufnr) then
      update_lsp_progress(buffer, true)
    end
    update_diagnostics(buffer)
    update_git(buffer)
    refresh(buffer)

    return buffer
  end

  local function install(win, bufnr)
    if win_type(win) ~= "" or api.nvim_win_get_buf(win) ~= bufnr then
      return
    end

    if not buffers[bufnr] then
      initialize(bufnr)
    end

    if get_option("statusline", { win = win }) ~= statusline then
      set_option("statusline", statusline, { win = win })
    end
  end

  autocmd({ "BufDelete", "BufWipeout" }, {
    group = group,
    callback = function(args)
      local buf = args.buf
      redraw_pending[buf] = nil
      buffers[buf] = nil
    end,
  })

  autocmd({ "BufEnter", "BufWinEnter" }, {
    group = group,
    callback = function(args)
      install(0, args.buf)
    end,
  })

  autocmd("BufFilePost", {
    group = group,
    callback = function(args)
      local buf = args.buf
      local b = vim.b[buf]

      if b.gitsigns_head ~= nil or b.gitsigns_status_dict ~= nil or b.gitsigns_status ~= nil then
        b.gitsigns_head = nil
        b.gitsigns_status_dict = nil
        b.gitsigns_status = nil
      end

      local buffer = buffers[buf]

      if not buffer then
        return
      end

      update_file(buffer)
      update_git(buffer)
      refresh(buffer)
    end,
  })

  autocmd("BufWritePost", {
    group = group,
    callback = function(args)
      update_buffer(args.buf, update_file)
    end,
  })

  autocmd("DiagnosticChanged", {
    group = group,
    callback = function(args)
      update_buffer(args.buf, update_diagnostics)
    end,
  })

  autocmd("FileType", {
    group = group,
    callback = function(args)
      update_buffer(args.buf, update_filetype)
    end,
  })

  autocmd({ "LspAttach", "LspDetach" }, {
    group = group,
    callback = function(args)
      local detached = args.event == "LspDetach" and args.data and args.data.client_id or nil

      if detached then
        local client = lsp.get_client_by_id(detached)
        if not client or client:is_stopped() then
          clear_lsp_progress(detached)
        end
      end

      local buffer = buffers[args.buf]

      if not buffer then
        return
      end

      update_lsp(buffer, detached)
      if buffer.lsp == "" or not has_lsp_progress(buffer.bufnr, detached) then
        buffer.progress = ""
        buffer.spinner = 0
      elseif buffer.progress == "" then
        update_lsp_progress(buffer, true)
      end
      update_diagnostics(buffer)
      refresh(buffer)
    end,
  })

  autocmd("LspProgress", {
    group = group,
    callback = function(args)
      local data = args.data
      if not data or not data.params then
        return
      end

      local params = data.params
      local value = params.value
      if type(value) ~= "table" then
        return
      end

      local kind = value.kind
      if kind ~= "begin" and kind ~= "report" and kind ~= "end" then
        return
      end

      local client_id = data.client_id
      local client = client_id and lsp.get_client_by_id(client_id)

      if not client then
        return
      end

      local running = track_lsp_progress(client_id, params.token, kind)

      for bufnr in next, client.attached_buffers do
        update_buffer(bufnr, update_lsp_progress, running)
      end
    end,
  })

  autocmd("OptionSet", {
    group = group,
    pattern = { "fileencoding", "fileformat" },
    callback = function(args)
      local buf = args.buf ~= 0 and args.buf or api.nvim_get_current_buf()
      update_buffer(buf, update_file)
    end,
  })

  autocmd("User", {
    group = group,
    pattern = "GitSignsUpdate",
    callback = function(args)
      local buf = args.data and args.data.buffer or args.buf
      update_buffer(buf, update_git)
    end,
  })

  local wins = api.nvim_list_wins()
  for i = 1, #wins do
    local win = wins[i]
    install(win, api.nvim_win_get_buf(win))
  end
end
