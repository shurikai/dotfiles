require("mini.ai").setup({
    custom_textobjects = {
        f = false,
    },
    mappings = {
        around_next = "",
        inside_next = "",
    },
})

require("mini.surround").setup()
require("mini.align").setup()
