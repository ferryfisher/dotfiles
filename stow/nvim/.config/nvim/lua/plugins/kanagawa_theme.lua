return {
  "rebelot/kanagawa.nvim",

  opts = {
    colors = { theme = { all = { ui = { bg_gutter = "NONE" } } } },
    statementStyle = { bold = false },
    transparent = true,

    overrides = function(colors)
      local c = require("kanagawa.lib.color")

      local theme = colors.theme
      local diag = theme.diag
      local ui = theme.ui

      local function makeDiagnosticColor(color)
        return { fg = color, bg = c(color):blend(ui.bg, 0.95):to_hex() }
      end

      return {
        ColorColumn = { link = "CursorLine" },
        CursorLine = { bg = ui.bg_p1 },
        CursorLineNr = {
          bg = ui.bg_p1,
          bold = false,
          fg = ui.fg,
        },
        DiagnosticVirtualTextHint = makeDiagnosticColor(diag.hint),
        DiagnosticVirtualTextInfo = makeDiagnosticColor(diag.info),
        DiagnosticVirtualTextWarn = makeDiagnosticColor(diag.warning),
        DiagnosticVirtualTextError = makeDiagnosticColor(diag.error),
        FloatBorder = { bg = "NONE" },
        FloatTitle = { bg = "NONE" },
        IndentLine = { fg = ui.whitespace },
        IndentLineCurrent = { fg = ui.special },
        LineNr = { fg = theme.syn.comment },
        LazyNormal = { bg = ui.bg_m3, fg = ui.fg_dim },
        NormalFloat = { bg = "NONE" },
        Pmenu = { bg = ui.bg_dim },
        PmenuKind = { bg = ui.bg_dim },
        PmenuExtra = { bg = ui.bg_dim },
        PmenuKindSel = { fg = "NONE" },
        PmenuExtraSel = { fg = "NONE" },
        PmenuSbar = { bg = ui.bg_m1 },
        PmenuThumb = { bg = ui.bg_p1 },
        WinSeparator = { fg = theme.syn.comment, bg = "NONE" },
      }
    end,
  },
}
