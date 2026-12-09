vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.packages")
require("config.theme")

require("plugins.picker")
require("plugins.explorer")

require("config.lsp")
require("config.winbar")
require("config.statusline")

require("plugins.treesitter")
require("plugins.mini")
require("plugins.textobjects")
require("plugins.gitsigns")
require("plugins.formatting")
require("plugins.linting")
