-- shaunsingh/nord.nvim -- installed and selectable via `:colorscheme nord` (or
-- `<leader>uC`, Snacks' colorscheme picker), but NOT set as the default. See
-- colorscheme.lua for what the default actually is.
--
-- nord_italic defaults to true upstream; set false here for consistency with how
-- tokyonight and nord-deep are configured elsewhere in this repo -- Ryan dislikes
-- italic text.
return {
  {
    "shaunsingh/nord.nvim",
    lazy = true,
    init = function()
      vim.g.nord_italic = false
    end,
  },
}
