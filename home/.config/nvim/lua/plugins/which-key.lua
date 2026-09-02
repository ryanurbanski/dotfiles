-- Label the <leader>k fold prefix (see lua/config/keymaps.lua) in the which-key popup.
-- Appending to opts.spec via a function (not a plain opts table) so this merges onto
-- LazyVim's own which-key groups instead of clobbering them -- lazy.nvim's default opts
-- merge overwrites colliding array indices rather than appending.
return {
  "folke/which-key.nvim",
  opts = function(_, opts)
    opts.spec = opts.spec or {}
    vim.list_extend(opts.spec, {
      { "<leader>k", group = "fold" },
    })
  end,
}
