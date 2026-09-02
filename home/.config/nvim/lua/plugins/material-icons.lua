-- Comprehensive Material Design Icons for mini.icons (LazyVim's actual icon engine here --
-- Snacks.explorer, bufferline, and statusline all read from it, not nvim-web-devicons; see
-- MiniIcons.mock_nvim_web_devicons() in LazyVim's own ui.lua for the legacy compat shim).
--
-- Deliberately NOT the "DaikyXendo/nvim-material-icon" plugin: that plugin is a full
-- replacement for nvim-web-devicons (same module name), which would race LazyVim's own
-- mini.icons shim for that same module slot -- and that shim's set_icon()/set_icon_by_filetype()
-- are literal no-ops (mini/icons.lua:615-616), so the plugin's usual integration path wouldn't
-- even take effect here. Instead, lua/util/material-icons-data.lua carries that project's icon
-- data (MIT-licensed), converted offline into mini.icons' own override shape
-- ({ glyph = ..., hl = "MiniIconsX" }) -- same mechanism LazyVim itself uses for its two
-- built-in overrides below, just with ~1900 more entries so there's no partial-coverage
-- mismatch between old and new icons.
--
-- IMPORTANT: that data file lives under lua/util/, NOT lua/plugins/ -- lazy.nvim's
-- `{ import = "plugins" }` treats every file directly under lua/plugins/ as a plugin spec to
-- validate, and a plain data table (no [1]/dir/url/import key) fails that check with
-- "Invalid plugin spec ...". Confirmed the hard way: it was originally placed in lua/plugins/
-- and threw exactly that error on every startup.
--
-- Colors are theme-relative, on purpose: mini.icons only has 9 fixed highlight groups
-- (Azure/Blue/Cyan/Green/Grey/Orange/Purple/Red/Yellow), each colored by the active
-- colorscheme, so each icon's original hex was bucketed into the nearest one by hue. (A fixed,
-- colorscheme-independent version using literal hex per icon was tried and reverted --
-- theme-tinted was preferred.)
local material = require("util.material-icons-data")

return {
  "nvim-mini/mini.icons",
  opts = function(_, opts)
    opts.extension = vim.tbl_extend("force", opts.extension or {}, material.extension)
    opts.file = vim.tbl_extend("force", opts.file or {}, material.file)
  end,
}
