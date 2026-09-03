-- Default colorscheme is tokyonight. nord-deep (colors/nord-deep.lua) -- the custom theme
-- built from Ryan's VS Code "Nord Deep" theme -- was briefly promoted to default (2026-09-02)
-- but reverted 2026-09-03: it's still installed and switchable below, just not the boot
-- default.
--
-- tokyonight (this repo's original default, and nord-deep's own base -- it loads
-- tokyonight first, then overrides syntax colors on top) is kept installed and italics
-- are switched off on it too -- Ryan dislikes italic text and tokyonight italicizes
-- comments AND keywords by default (lua/tokyonight/config.lua's `styles` table).
--
-- Switch between the two any time with `<leader>uC` (Snacks' colorscheme picker,
-- live-preview, lists every colors/*.lua file including nord-deep) or
-- `:colorscheme tokyonight` / `:colorscheme nord-deep`. That only changes the running
-- session, though -- to make a switch stick across restarts, flip `opts.colorscheme`
-- below to match.
--
-- The lualine theme is pinned to a literal "tokyonight" rather than LazyVim's default
-- "auto" so the statusline doesn't regenerate its palette from whatever colorscheme (or
-- overrides on top of one, like nord-deep.lua's) happens to be active -- see nord-deep.lua's
-- header for how that bit Ryan the first time.
return {
  { "folke/tokyonight.nvim", lazy = true, opts = { styles = { comments = { italic = false }, keywords = { italic = false } } } },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "tokyonight" },
  },
  {
    "nvim-lualine/lualine.nvim",
    opts = { options = { theme = "tokyonight" } },
  },
}
