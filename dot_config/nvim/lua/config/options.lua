local opt = vim.opt

-- Display
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes:2"
opt.termguicolors = true
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8

-- Indentation
opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4

-- Search
opt.ignorecase = true
opt.smartcase = true

-- Splits
opt.splitright = true
opt.splitbelow = true

-- Persistence
opt.undofile = true

-- Interface
opt.laststatus = 3
opt.showmode = false
opt.confirm = true
opt.winborder = "rounded"

-- Completion
opt.autocomplete = true
opt.completeopt = { "menuone", "noselect", "popup", "fuzzy" }
opt.pumheight = 12

-- Responsiveness
opt.updatetime = 250
opt.timeoutlen = 400

-- Whitespace
opt.list = true
opt.listchars = {
    tab = "» ",
    trail = "·",
    nbsp = "␣",
}

-- Live substitution preview
opt.inccommand = "split"

-- Folding
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldcolumn = "auto:1"

-- Unused remote plugin providers
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
