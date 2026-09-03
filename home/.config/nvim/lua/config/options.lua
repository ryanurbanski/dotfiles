-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- LazyVim defaults to hybrid line numbers (relativenumber=true alongside number=true). Keep
-- absolute numbers only, static, so a line number seen on screen (e.g. when reporting a fold
-- bug) is always the real buffer line, not a cursor-relative distance.
vim.o.relativenumber = false

-- WSL2: clipboard integration with Windows via clip.exe
-- Paste must strip \r explicitly: `Get-Clipboard`'s own output formatting appends a \r\n
-- terminator on top of whatever \r\n is already in the clipboard text, and nvim's job-output
-- reader only splits on \n, so the leftover \r lands as a literal ^M in the buffer (doubled,
-- since one \r comes from PowerShell's terminator and one from the clipboard content itself).
-- `-Raw` + `-replace` + `[Console]::Out.Write` avoids both the reformatting and the extra
-- trailing newline. Verified byte-for-byte against clip.exe/Get-Clipboard on 2026-09-02.
vim.g.clipboard = {
  name = "wsl-clipboard",
  copy = {
    ["+"] = { "clip.exe" },
    ["*"] = { "clip.exe" },
  },
  paste = {
    ["+"] = {
      "powershell.exe",
      "-NoProfile",
      "-Command",
      '[Console]::Out.Write(((Get-Clipboard -Raw) -replace "`r`n", "`n"))',
    },
    ["*"] = {
      "powershell.exe",
      "-NoProfile",
      "-Command",
      '[Console]::Out.Write(((Get-Clipboard -Raw) -replace "`r`n", "`n"))',
    },
  },
  cache_enabled = 1,
}
