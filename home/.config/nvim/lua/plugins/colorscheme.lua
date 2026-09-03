-- Default colorscheme is nord (shaunsingh/nord.nvim, plugins/nord.lua), promoted here on
-- 2026-09-03 after tryout. tokyonight (this repo's original default) and nord-deep
-- (colors/nord-deep.lua, the custom theme built from Ryan's VS Code "Nord Deep" theme,
-- itself layered on top of tokyonight) are both kept installed and switchable, just not
-- the boot default. nord.nvim's own italics are also off (plugins/nord.lua) and
-- tokyonight's are switched off here too -- Ryan dislikes italic text and tokyonight
-- italicizes comments AND keywords by default (lua/tokyonight/config.lua's `styles` table).
--
-- tokyonight.nvim is `lazy = false` (not the lazy.nvim default of `true`) even though it
-- isn't the active colorscheme: lazy.nvim only loads a colorscheme plugin onto the
-- runtimepath when its exact `:colorscheme <name>` is actually invoked (it hooks
-- `ColorSchemePre` and stat's each unloaded plugin's `colors/<name>.lua` on disk -- see
-- lazy/core/loader.lua's `M.colorscheme`), and `getcompletion('', 'color')` -- which is
-- what both `:colorscheme <Tab>` and Snacks' picker below read from -- only sees colors/
-- dirs already on the runtimepath. With `lazy = true`, tokyonight's variants would appear
-- in completion only after being selected once in that session, then vanish again on the
-- next restart -- confirmed by checking `getcompletion` before/after loading it manually.
-- nord and nord-deep don't need this: nord is the default so LazyVim's own startup
-- `vim.cmd.colorscheme("nord")` loads it via that same ColorSchemePre hook, and nord-deep
-- is a plain file in this config's own colors/, which is always on the runtimepath.
--
-- Switch between any of the three any time with `<leader>uC` (Snacks' colorscheme picker,
-- live-preview, lists every colors/*.lua file including nord-deep) or
-- `:colorscheme nord` / `tokyonight` / `nord-deep`. That only changes the running session,
-- though -- to make a switch stick across restarts, flip `opts.colorscheme` below to match.
--
-- The lualine theme is pinned to a literal "nord" (lualine ships one, matching nord.nvim's
-- palette) rather than LazyVim's default "auto" so the statusline doesn't regenerate its
-- palette from whatever colorscheme (or overrides on top of one, like nord-deep.lua's)
-- happens to be active -- see nord-deep.lua's header for how that bit Ryan the first time.
return {
  { "folke/tokyonight.nvim", lazy = false, opts = { styles = { comments = { italic = false }, keywords = { italic = false } } } },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "nord" },
  },
  {
    "nvim-lualine/lualine.nvim",
    opts = { options = { theme = "nord" } },
  },
}
