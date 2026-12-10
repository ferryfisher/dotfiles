local api = vim.api
local get_buf_var = api.nvim_buf_get_var
local set_buf_var = api.nvim_buf_set_var
local redraw = api.nvim__redraw
local diagnostic = vim.diagnostic
local lsp = vim.lsp
local schedule = vim.schedule
local next = next
local pcall = pcall

local basename
local dirname
do
  local fs = vim.fs
  basename = fs.basename
  dirname = fs.dirname
end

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

    if api.nvim_buf_is_valid(bufnr) then
      redraw({ buf = bufnr, statusline = true })
    end
  end)
end

local function refresh(buffer)
  local value = buffer.file
    .. " "
    .. buffer.progress
    .. " "
    .. buffer.git
    .. "%="
    .. buffer.lsp
    .. " ("
    .. "%{toupper(strpart(&ft, 0, 1)) . strpart(&ft, 1)}"
    .. (buffer.diagnostics ~= "" and " " .. buffer.diagnostics or "")
    .. ") %P (L%-3l, C%-2c)"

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

local update_git
local stop_git
do
  local bo = vim.bo
  local schedule_wrap = vim.schedule_wrap
  local system = vim.system
  local trim = vim.trim

  local function render(head, added, changed, removed)
    if head == "" and added == 0 and changed == 0 and removed == 0 then
      return ""
    end

    return (head ~= "" and "Git:" .. escape(head) or "")
      .. (added > 0 and " " .. highlight("diffAdded", "+" .. added) or "")
      .. (changed > 0 and " " .. highlight("diffChanged", "~" .. changed) or "")
      .. (removed > 0 and " " .. highlight("diffRemoved", "-" .. removed) or "")
  end

  local function diffstat(stdout)
    local added, changed, removed = 0, 0, 0
    local from = 1

    while true do
      local _, finish, old, new = stdout:find("\n@@ %-%d+,?(%d*) %+%d+,?(%d*) @@", from)

      if not finish then
        return added, changed, removed
      end

      old = old ~= "" and old * 1 or 1
      new = new ~= "" and new * 1 or 1

      local common = old < new and old or new

      changed = changed + common
      added = added + new - common
      removed = removed + old - common

      from = finish + 1
    end
  end

  stop_git = function(buffer)
    local process = buffer.git_process

    if not process then
      return
    end

    buffer.git_process = nil
    process:kill("sigterm")
  end

  local function start_diff(buffer, head, name)
    local process

    process = system(
      {
        "git",
        "-C",
        dirname(name),
        "diff",
        "-U0",
        "--no-color",
        "--no-ext-diff",
        "--",
        name,
      },
      {
        text = true,
        stderr = false,
      },
      schedule_wrap(function(result)
        if buffer.git_process ~= process then
          return
        end

        buffer.git_process = nil

        local added, changed, removed = 0, 0, 0
        if result.code == 0 then
          added, changed, removed = diffstat(result.stdout or "")
        end

        buffer.git = render(head, added, changed, removed)
        refresh(buffer)
      end)
    )

    buffer.git_process = process
  end

  local function start_head(buffer, name)
    local process
    process = system(
      {
        "git",
        "-C",
        dirname(name),
        "rev-parse",
        "--abbrev-ref",
        "HEAD",
      },
      {
        text = true,
        stderr = false,
      },
      schedule_wrap(function(result)
        if buffer.git_process ~= process then
          return
        end

        if result.code ~= 0 then
          buffer.git_process = nil
          buffer.git = ""
          refresh(buffer)
          return
        end

        start_diff(buffer, trim(result.stdout or ""), name)
      end)
    )

    buffer.git_process = process
  end

  local function gitsigns(bufnr)
    local ok, value = pcall(get_buf_var, bufnr, "gitsigns_status_dict")

    if not ok or type(value) ~= "table" then
      return
    end

    return type(value.head) == "string" and value.head or "",
      type(value.added) == "number" and value.added or 0,
      type(value.changed) == "number" and value.changed or 0,
      type(value.removed) == "number" and value.removed or 0
  end

  update_git = function(buffer)
    local bufnr = buffer.bufnr

    if bo[bufnr].buftype ~= "" then
      stop_git(buffer)
      buffer.git = ""
      return
    end

    local head, added, changed, removed = gitsigns(bufnr)

    if head ~= nil then
      stop_git(buffer)
      buffer.git = render(head, added, changed, removed)
      return
    end

    stop_git(buffer)

    local name = api.nvim_buf_get_name(bufnr)

    if name == "" then
      buffer.git = ""
      return
    end

    start_head(buffer, name)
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

    return "[" .. concat(names, ",", 1, count) .. "]"
  end

  update_lsp = function(buffer, detached)
    buffer.lsp = render(lsp.get_clients({ bufnr = buffer.bufnr }), detached)
  end
end

local update_lsp_progress
do
  local spinner = { "|", "/", "-", "\\" }

  local function render(index, args)
    local params = args.data and args.data.params
    local value = params and params.value

    if value and value.kind ~= "end" then
      index = index % #spinner + 1
      return spinner[index], index
    end

    return "", index
  end

  update_lsp_progress = function(buffer, args)
    buffer.progress, buffer.spinner = render(buffer.spinner, args)
  end
end

do
  local group = api.nvim_create_augroup("ferry.statusline", { clear = true })
  local autocmd = api.nvim_create_autocmd
  local set_option = api.nvim_set_option_value
  local win_type = vim.fn.win_gettype

  local function install(win, buffer)
    if not buffer or win_type(win) ~= "" or api.nvim_win_get_buf(win) ~= buffer.bufnr then
      return
    end

    set_option("statusline", statusline, { win = win })
  end

  local function update_all(buffer)
    update_file(buffer)
    update_lsp(buffer)
    update_diagnostics(buffer)
    update_git(buffer)
    refresh(buffer)
  end

  local function initialize(bufnr)
    local buffer = {
      bufnr = bufnr,
      file = "",
      progress = "",
      git = "",
      lsp = "",
      diagnostics = "",
      statusline = "",
      spinner = 0,
      git_process = nil,
    }

    buffers[bufnr] = buffer

    update_all(buffer)
    return buffer
  end

  autocmd({ "BufDelete", "BufWipeout" }, {
    group = group,
    callback = function(args)
      local buf = args.buf

      stop_git(buffers[buf] or {})
      redraw_pending[buf] = nil
      buffers[buf] = nil
    end,
  })

  autocmd({ "BufEnter", "BufFilePost", "BufWritePost" }, {
    group = group,
    callback = function(args)
      local buffer = buffers[args.buf]

      if buffer then
        update_all(buffer)
        return
      end

      install(0, initialize(args.buf))
    end,
  })

  autocmd("BufWinEnter", {
    group = group,
    callback = function(args)
      install(0, buffers[args.buf] or initialize(args.buf))
    end,
  })

  autocmd("DiagnosticChanged", {
    group = group,
    callback = function(args)
      update_buffer(args.buf, update_diagnostics)
    end,
  })

  autocmd({ "LspAttach", "LspDetach" }, {
    group = group,
    callback = function(args)
      local buffer = buffers[args.buf]

      if not buffer then
        return
      end

      local detached = args.event == "LspDetach" and args.data.client_id or nil

      update_lsp(buffer, detached)
      if buffer.lsp == "" then
        buffer.progress = ""
      end
      update_diagnostics(buffer)
      refresh(buffer)
    end,
  })

  autocmd("LspProgress", {
    group = group,
    callback = function(args)
      local client = lsp.get_client_by_id(args.data.client_id)

      if not client then
        return
      end

      for bufnr in next, client.attached_buffers do
        update_buffer(bufnr, update_lsp_progress, args)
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
      update_buffer(args.buf, update_git)
    end,
  })

  local wins = api.nvim_list_wins()
  for i = 1, #wins do
    local win = wins[i]
    local buf = api.nvim_win_get_buf(win)
    install(win, buffers[buf] or initialize(buf))
  end
end
