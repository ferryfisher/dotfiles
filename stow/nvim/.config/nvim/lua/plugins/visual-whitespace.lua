return {
  "mcauley-penney/visual-whitespace.nvim",
  event = "ModeChanged *:[vV\x16]*",

  opts = {
    list_chars = {
      nbsp = "+",
      space = "·",
      tab = "»",
    },
  },
}
