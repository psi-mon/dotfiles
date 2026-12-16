-- indent-blankline v3 ("ibl")
require("ibl").setup {
  indent = { char = "▏" },
  scope = { enabled = true, show_start = false, show_end = false },
  exclude = {
    buftypes = { "terminal", "nofile" },
    filetypes = { "help", "alpha", "dashboard", "lazy", "mason", "NvimTree", "Trouble" },
  },
}
