-- Seamless Ctrl+h/j/k/l navigation across Neovim splits AND tmux panes.
-- The tmux half lives in home/.config/tmux/tmux.conf — both sides are required.
--
-- These keys deliberately override LazyVim's defaults, which map <C-h/j/k/l> to plain
-- window moves. Routing through TmuxNavigate* instead means that when the cursor is at
-- the edge of the outermost split, focus crosses into the neighbouring tmux pane rather
-- than stopping dead.
return {
  {
    "christoomey/vim-tmux-navigator",
    init = function()
      -- Don't let <C-h/j/k/l> kick a zoomed tmux pane back out to its neighbours -- when
      -- the current pane is zoomed, cross-pane navigation is almost never what's wanted.
      -- Must be set before the plugin's own `if !exists(...)` guard runs, hence `init`
      -- (which fires at registration time) rather than `config`/`opts`.
      vim.g.tmux_navigator_disable_when_zoomed = 1
    end,
    cmd = {
      "TmuxNavigateLeft",
      "TmuxNavigateDown",
      "TmuxNavigateUp",
      "TmuxNavigateRight",
      "TmuxNavigatePrevious",
    },
    keys = {
      { "<c-h>", "<cmd><C-U>TmuxNavigateLeft<cr>", desc = "Go to left window/pane" },
      { "<c-j>", "<cmd><C-U>TmuxNavigateDown<cr>", desc = "Go to lower window/pane" },
      { "<c-k>", "<cmd><C-U>TmuxNavigateUp<cr>", desc = "Go to upper window/pane" },
      { "<c-l>", "<cmd><C-U>TmuxNavigateRight<cr>", desc = "Go to right window/pane" },
    },
  },
}
