-- Snacks.explorer (LazyVim's default file explorer) is a floating window under the hood
-- (Snacks.win), not a real split, even though it's laid out to look like a left-side sidebar
-- (picker.sources.explorer default: layout.preset = "sidebar", position "left"). vim-tmux-
-- navigator's <C-h/j/k/l> detect "reached the edge, forward to tmux" by checking whether
-- `wincmd h` actually changed winnr() -- that check is unreliable from inside a floating
-- window, so <C-h> at the explorer (the leftmost pane) dead-ends instead of crossing into the
-- tmux pane to its left, unlike every real editor split.
--
-- First attempt (kept for the record): mapped <C-h> to plain `TmuxNavigateLeft`. Didn't
-- work -- that command has its OWN "is there really nothing to the left" gate (wincmd h,
-- compare winnr() before/after), which is exactly as unreliable from inside a floating
-- window as the global mapping was. So the keymap fired, but its internal edge-check still
-- decided not to forward to tmux.
--
-- Real fix: skip that gate entirely and shell out to tmux directly, the same way
-- vim-tmux-navigator does internally (see TmuxAwareNavigate/TmuxCommand in
-- vim-tmux-navigator/plugin/tmux_navigator.vim) -- safe unconditionally since the explorer
-- is always the leftmost thing when open, so there's nothing to detect.
--
-- Except when the tmux pane is zoomed: this bypasses TmuxNavigateLeft entirely, so it also
-- bypasses that plugin's own g:tmux_navigator_disable_when_zoomed check (set in
-- tmux-navigator.lua) -- has to be replicated here or <C-h> would un-zoom from inside the
-- explorer even though every other pane respects the zoom lock.
local function tmux(socket, ...)
  return vim.fn.system({ "tmux", "-S", socket, ... })
end

local function is_tmux_zoomed(socket)
  return vim.trim(tmux(socket, "display-message", "-p", "#{window_zoomed_flag}")) == "1"
end

local function tmux_select_pane_left()
  local socket = vim.env.TMUX and vim.split(vim.env.TMUX, ",")[1]
  if socket and not is_tmux_zoomed(socket) then
    tmux(socket, "select-pane", "-t", vim.env.TMUX_PANE, "-L")
  else
    vim.cmd("wincmd h")
  end
end

return {
  "snacks.nvim",
  opts = function(_, opts)
    opts.picker = opts.picker or {}
    opts.picker.sources = opts.picker.sources or {}
    opts.picker.sources.explorer = vim.tbl_deep_extend("force", opts.picker.sources.explorer or {}, {
      win = {
        list = {
          keys = {
            ["<c-h>"] = tmux_select_pane_left,
          },
        },
      },
    })
  end,
}
