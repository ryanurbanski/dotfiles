-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- LazyVim defaults to hybrid line numbers (relativenumber=true alongside number=true). Keep
-- absolute numbers only, static, so a line number seen on screen (e.g. when reporting a fold
-- bug) is always the real buffer line, not a cursor-relative distance.
vim.o.relativenumber = false

-- WSL2: clipboard integration with Windows via clip.exe
vim.g.clipboard = {
  name = "wsl-clipboard",
  copy = {
    ["+"] = { "clip.exe" },
    ["*"] = { "clip.exe" },
  },
  paste = {
    ["+"] = { "powershell.exe", "-Command", "Get-Clipboard" },
    ["*"] = { "powershell.exe", "-Command", "Get-Clipboard" },
  },
  cache_enabled = 1,
}
