-- Nord Deep -- custom colorscheme built from Ryan's VS Code theme of the same name
-- (marlosirapuan.nord-deep, themes/nord-deep-color-theme.json). Palette is straight
-- Nord with a darker-than-stock background/panel pair (#1d2129 / #292e39 instead of
-- Nord0/Nord1's #2e3440 / #3b4252), which is the whole point of the "Deep" variant.
--
-- Base: loads tokyonight (LazyVim's own default, and this repo's previous fallback)
-- first, then overrides on top of it. Anything not explicitly set below -- including
-- every group in the two categories called out next -- keeps tokyonight's colors.
-- This is intentional per the JSON source, not a coverage gap.
--
-- DO NOT add overrides for these on a future pass without re-confirming with Ryan --
-- both were explicitly called out as off-limits when this file was created:
--   * git indicators: GitSigns*, Diff*, @diff.*, gitcommit*, gitrebase*
--   * bracket-area section lines: MatchParen, @punctuation.bracket, and every
--     indent-guide group (IndentBlankline*, SnacksIndent*, MiniIndentscope*)
--
-- Scope of what IS covered: per-filetype syntax/token coloring (comments, strings,
-- keywords, functions, types, numbers, ...), both as legacy :h group-name links (for
-- filetypes without a treesitter parser) and as `@capture` treesitter highlights (what
-- LazyVim actually uses for languages that do have one), plus a handful of core editor
-- colors (background/foreground/cursor/line-numbers) that are needed for the theme to
-- read as "Nord Deep" at all. Everything else -- statusline, popups, telescope, etc. --
-- is deliberately left for a later, fancier pass.
--
-- A first pass here also visibly recolored the lualine statusline -- not something set
-- directly above, but LazyVim's default lualine theme is "auto", which (for a colors_name
-- it doesn't recognize, like "nord-deep") derives a fresh palette from live highlight
-- state -- Normal, Diagnostic*, etc -- instead of reusing a bundled theme. Fixed by
-- pinning lualine to a static "tokyonight" theme in colorscheme.lua, so it stops deriving
-- from live state altogether regardless of what this file does. Diagnostic*
-- (Error/Warn/Info/Hint) is also left unoverridden as a precaution, further down.

vim.cmd("colorscheme tokyonight")
vim.g.colors_name = "nord-deep"

-- Colors below are copied verbatim from nord-deep-color-theme.json's `colors` and
-- `tokenColors` keys (alpha channels stripped -- nvim_set_hl's fg/bg take 6-digit hex
-- only; the one tokenColor that shipped with an alpha suffix, markdown blockquote text
-- at #616e887e, has it dropped here for the same reason).
local c = {
  bg = "#1d2129", -- editor.background
  fg = "#d8dee9", -- editor.foreground
  fg_bright = "#eceff4", -- Punctuation
  gray = "#4c566a", -- editorLineNumber.foreground
  comment = "#78849b", -- Comment
  red = "#bf616a", -- Constant Numeric
  orange = "#d08770", -- decorators / CSS media queries
  yellow = "#ebcb8b", -- Constant Character/Escape/Regexp
  green = "#a3be8c", -- String
  cyan = "#8fbcbb", -- Entity Name Class/Type, Support Class/Type
  cyan_bright = "#88c0d0", -- Entity/Support Name Function
  blue = "#81a1c1", -- Keyword, Constant Language, Entity Name Tag
  blue_dark = "#5e81ac", -- Meta Preprocessor
  purple = "#b48ead", -- Token Debug
  quote = "#616e88", -- Markdown blockquote text
}

local function hl(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- Core editor colors ----------------------------------------------------------
hl("Normal", { fg = c.fg, bg = c.bg })
hl("Cursor", { fg = c.bg, bg = c.fg })
hl("LineNr", { fg = c.gray })
hl("CursorLineNr", { fg = c.fg })

-- Comments ----------------------------------------------------------------------
-- No italic: Ryan dislikes italic text (see colorscheme.lua, where tokyonight's own
-- default italic comments/keywords are switched off too) -- keep this plain if this file
-- ever gets more @markup.italic-style additions.
hl("Comment", { fg = c.comment })
hl("@comment", { fg = c.comment })
hl("@comment.documentation", { fg = c.comment })

-- Strings / characters / regex ---------------------------------------------------
-- NB: legacy `Special` is deliberately NOT overridden here even though the JSON gives
-- it a color (Constant Character/Escape) -- tokyonight's own default links
-- SnacksIndentScope (the bracket/indent-scope line) to Special, so touching it would
-- break the "leave bracket-area lines alone" rule indirectly. The @string.escape /
-- @character.special treesitter captures below cover the same intent without that
-- collision -- confirmed via a link-chain audit of tokyonight's own highlight table.
hl("String", { fg = c.green })
hl("Character", { fg = c.yellow })
hl("@string", { fg = c.green })
hl("@string.documentation", { fg = c.green })
hl("@string.regexp", { fg = c.yellow })
hl("@string.escape", { fg = c.yellow })
hl("@string.special", { fg = c.yellow })
hl("@string.special.symbol", { fg = c.yellow })
hl("@character", { fg = c.yellow })
hl("@character.special", { fg = c.yellow })

-- Numbers / booleans / language constants ----------------------------------------
hl("Number", { fg = c.red })
hl("Float", { fg = c.red })
hl("Boolean", { fg = c.blue })
hl("@number", { fg = c.red })
hl("@number.float", { fg = c.red })
hl("@boolean", { fg = c.blue })
hl("@constant.builtin", { fg = c.blue })
hl("@constant.macro", { fg = c.blue })

-- Keywords / operators / storage --------------------------------------------------
hl("Keyword", { fg = c.blue })
hl("Statement", { fg = c.blue })
hl("Conditional", { fg = c.blue })
hl("Repeat", { fg = c.blue })
hl("Exception", { fg = c.blue })
hl("Operator", { fg = c.blue })
hl("Include", { fg = c.blue })
hl("StorageClass", { fg = c.cyan })
hl("PreProc", { fg = c.blue_dark })
hl("Define", { fg = c.blue_dark, bold = true })
hl("@keyword", { fg = c.blue })
hl("@keyword.function", { fg = c.blue })
hl("@keyword.operator", { fg = c.blue })
hl("@keyword.import", { fg = c.blue })
hl("@keyword.return", { fg = c.blue })
hl("@keyword.repeat", { fg = c.blue })
hl("@keyword.conditional", { fg = c.blue })
hl("@keyword.exception", { fg = c.blue })
hl("@keyword.coroutine", { fg = c.blue })
hl("@keyword.debug", { fg = c.purple })
hl("@keyword.directive", { fg = c.blue_dark, bold = true })
hl("@operator", { fg = c.blue })

-- Variables / properties -----------------------------------------------------------
hl("@variable.builtin", { fg = c.blue })
hl("@variable.member", { fg = c.cyan })
hl("@property", { fg = c.cyan })

-- Functions / types / constructors --------------------------------------------------
hl("Function", { fg = c.cyan_bright })
hl("Type", { fg = c.cyan })
hl("Structure", { fg = c.cyan })
hl("Tag", { fg = c.blue })
hl("Title", { fg = c.cyan_bright, bold = true })
hl("@function", { fg = c.cyan_bright })
hl("@function.call", { fg = c.cyan_bright })
hl("@function.builtin", { fg = c.cyan_bright })
hl("@function.macro", { fg = c.cyan_bright })
hl("@method", { fg = c.cyan_bright })
hl("@method.call", { fg = c.cyan_bright })
hl("@constructor", { fg = c.cyan })
hl("@type", { fg = c.cyan })
hl("@type.builtin", { fg = c.blue })
hl("@type.definition", { fg = c.cyan })
hl("@attribute", { fg = c.orange })

-- Punctuation (general only -- brackets are explicitly off-limits, see header) ------
-- NB: legacy `Delimiter` is deliberately NOT overridden -- Neovim's own builtin
-- NvimParenthesis group (command-line Lua paren highlighting) links to it by default,
-- which would be exactly the kind of bracket-area change to avoid. The
-- @punctuation.delimiter treesitter capture below has no such link from anything
-- bracket/indent/paren-related (audited against tokyonight's highlight table).
hl("@punctuation.delimiter", { fg = c.fg_bright })
hl("@punctuation.special", { fg = c.blue })

-- Tags (HTML/JSX) --------------------------------------------------------------------
hl("@tag", { fg = c.blue })
hl("@tag.attribute", { fg = c.cyan })
hl("@tag.delimiter", { fg = c.blue })

-- Markdown -----------------------------------------------------------------------------
hl("@markup.heading", { fg = c.cyan_bright, bold = true })
hl("@markup.strong", { bold = true })
hl("@markup.italic", { italic = true })
hl("@markup.link", { fg = c.cyan_bright, underline = true })
hl("@markup.link.url", { fg = c.comment, underline = true })
hl("@markup.raw", { fg = c.cyan })
hl("@markup.raw.block", { fg = c.cyan })
hl("@markup.list", { fg = c.blue })
hl("@markup.quote", { fg = c.quote })

-- NB: DiagnosticError/Warn/Info/Hint are deliberately NOT overridden. Diagnostics aren't
-- per-filetype syntax coloring anyway, and a live-highlight audit showed a bare, not-yet-
-- colorscheme-integrated mini.icons/Snacks-picker default link from some of their icon
-- and git-status groups to these -- leaving Diagnostic* alone avoids that risk entirely.
--
-- mini.icons itself needed no pin, despite the project memory above suggesting one might:
-- confirmed (once tokyonight is loaded far enough for its own mini.icons integration to
-- register, i.e. after the `User VeryLazy` event) that all 9 MiniIcons* groups become
-- literal colors from tokyonight's own palette, not links to Function/Diagnostic*/etc --
-- so overriding Function above does not retint explorer icons. That memory's caveat was
-- about the reverted nord.nvim/nordic.nvim attempt, which lacked this integration; it
-- doesn't apply to tokyonight as the base here.
