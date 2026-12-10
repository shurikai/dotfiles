vim.g.mapleader = " "
vim.g.maplocalleader = " "

local development = require("config.profile") == "development"

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.packages")
require("config.theme")

require("plugins.picker")
require("plugins.explorer")

if development then
    require("config.lsp")
end
require("config.winbar")
require("config.statusline")

if development then
    require("plugins.treesitter")
end

require("plugins.mini")

if development then
    require("plugins.textobjects")
end

require("plugins.gitsigns")

if development then
    require("plugins.formatting")
    require("plugins.linting")
end
