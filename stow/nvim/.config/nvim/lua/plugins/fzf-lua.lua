return {
  "ibhagwan/fzf-lua",
  cmd = { "FzfLua" },

  init = function()
    local ui = vim.ui
    local orig = ui.select

    ---@diagnostic disable-next-line: duplicate-set-field
    ui.select = function(...)
      ui.select = orig
      require("fzf-lua").register_ui_select()
      return ui.select(...)
    end
  end,

  keys = {
    {
      "<leader>fb",
      "<cmd>FzfLua buffers<cr>",
      desc = "FzfLua buffers",
    },
    {
      "<leader>ff",
      "<cmd>FzfLua files<cr>",
      desc = "FzfLua files",
    },
    {
      "<leader>fh",
      "<cmd>FzfLua help_tags<cr>",
      desc = "FzfLua help_tags",
    },
    {
      "<leader>f/",
      "<cmd>FzfLua lgrep_curbuf<cr>",
      desc = "FzfLua lgrep_curbuf",
    },
    {
      "<leader>fl",
      "<cmd>FzfLua live_grep<cr>",
      desc = "FzfLua live_grep",
    },
    {
      "<leader>fd",
      "<cmd>FzfLua diagnostics_document<cr>",
      desc = "FzfLua diagnostics_document",
    },
    {
      "<leader>fs",
      "<cmd>FzfLua lsp_document_symbols<cr>",
      desc = "FzfLua lsp_document_symbols",
    },
    {
      "<leader>fD",
      "<cmd>FzfLua diagnostics_workspace<cr>",
      desc = "FzfLua diagnostics_workspace",
    },
    {
      "<leader>fo",
      "<cmd>FzfLua oldfiles<cr>",
      desc = "FzfLua oldfiles",
    },
    {
      "<leader>fq",
      "<cmd>FzfLua quickfix<cr>",
      desc = "FzfLua quickfix list",
    },
    {
      "<leader>fQ",
      "<cmd>FzfLua lgrep_quickfix<cr>",
      desc = "FzfLua search quickfix list",
    },
    {
      "<leader>gc",
      "<cmd>FzfLua git_commits<cr>",
      desc = "FzfLua git_commits",
    },
    {
      "<leader>gs",
      "<cmd>FzfLua git_status<cr>",
      desc = "FzfLua git_status",
    },
    {
      "<leader>gf",
      "<cmd>FzfLua git_files<cr>",
      desc = "FzfLua git_files",
    },
  },

  opts = {
    { "max-perf", "ivy" },
    files = { cwd_prompt_shorten_len = 96 },
    winopts = {
      backdrop = 100,
      height = 0.4,
      preview = {
        default = "builtin",
        horizontal = "right:50%",
        layout = "horizontal",
      },
    },
    lsp = { symbols = { symbol_style = 3 } },
  },
}
