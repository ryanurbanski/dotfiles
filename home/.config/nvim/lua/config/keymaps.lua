-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- VSCode-style folding, under <leader>k (mirrors VSCode's Ctrl+K fold chords; <leader>k was
-- unused). The which-key group label lives in lua/plugins/which-key.lua.
local map = vim.keymap.set

-- Shift-J/Shift-K cycle buffer tabs (mirrors LazyVim's stock <S-h>/<S-l>, which are left as-is).
map("n", "<S-j>", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "<S-k>", "<cmd>bnext<cr>", { desc = "Next Buffer" })

map("n", "<leader>kj", "zR", { desc = "Unfold All" })
map("n", "<leader>kl", "za", { desc = "Toggle Fold" })

-- <leader>k[ ("Fold Recursively") and <leader>k] ("Unfold Recursively"): close/open the fold
-- under the cursor AND every fold nested inside it, without touching its parent or depending
-- on the cursor's exact position within it. Neither zC/zO nor :{range}fold{close,open}! do
-- this correctly on their own -- confirmed against :help fold-commands and by testing on real
-- nested TypeScript:
--   * zC ascends through every fold that *contains* the cursor line (closing parents) instead
--     of descending into the target's own children -- on a method's signature line it
--     collapsed the whole enclosing class instead of just the method.
--   * zO looked fine in isolation (cursor placed exactly on the one outermost closed fold, it
--     does correctly descend and open everything nested inside). But it has the mirror bug:
--     it only acts when the cursor's *own* line is inside a still-closed fold. Sequence that
--     breaks it: <leader>k[ to close a method, <leader>kl to open one level (cursor stays on
--     the method's now-open signature line) -- at that point <leader>k] finds nothing closed
--     AT the cursor's line (the two sibling nested blocks are closed but don't *contain* that
--     line) and silently does nothing, even though they're sitting right there in the body.
-- Both directions need the same fix: find the range of "the fold right here" via a
-- non-destructive probe, then act on every fold-start line strictly inside that range instead
-- of relying on cursor containment.
local function fold_range_at_cursor()
  local win = 0
  local cur = vim.api.nvim_win_get_cursor(win)[1]
  vim.cmd("normal! zc")
  local start_line = vim.fn.foldclosed(cur)
  if start_line == -1 then
    return nil, nil -- cursor wasn't inside any fold at all
  end
  local end_line = vim.fn.foldclosedend(cur)
  vim.cmd("normal! zo")
  return start_line, end_line
end

local function fold_recursive_close()
  local win = 0
  local start_line, end_line = fold_range_at_cursor()
  if not start_line then
    return
  end
  local base_level = vim.fn.foldlevel(start_line)

  -- Repeatedly close the deepest still-open fold strictly inside (start_line, end_line].
  -- Deepest-first matters: closing a shallow one first marks only ITS state closed, leaving
  -- a child's own fold-state untouched -- reopening later would then wrongly show that child
  -- as already fully expanded (the exact zC bug this replaces).
  while true do
    local best_line, best_level, prev_level = nil, base_level, vim.fn.foldlevel(start_line)
    for line = start_line + 1, end_line do
      local lvl = vim.fn.foldlevel(line)
      if lvl > prev_level and lvl > base_level and vim.fn.foldclosed(line) == -1 then
        if not best_line or lvl > best_level then
          best_line, best_level = line, lvl
        end
      end
      prev_level = lvl
    end
    if not best_line then
      break
    end
    local save = vim.api.nvim_win_get_cursor(win)
    vim.api.nvim_win_set_cursor(win, { best_line, 0 })
    vim.cmd("normal! zc")
    vim.api.nvim_win_set_cursor(win, save)
  end

  vim.api.nvim_win_set_cursor(win, { start_line, 0 })
  vim.cmd("normal! zc")
end

local function fold_recursive_open()
  local win = 0
  local start_line, end_line = fold_range_at_cursor()
  if not start_line then
    return
  end

  -- Open every fold-start line strictly inside (start_line, end_line] that's still closed.
  -- Order doesn't matter here (unlike closing): opening a shallow one first can't lose a
  -- deeper one's state, and zO on each is itself already recursive, so sibling closed folds
  -- at the same level (like two nested if-blocks side by side) each get fully expanded in
  -- one pass without needing the close version's repeat-until-none-left loop.
  for line = start_line + 1, end_line do
    if vim.fn.foldclosed(line) == line then
      local save = vim.api.nvim_win_get_cursor(win)
      vim.api.nvim_win_set_cursor(win, { line, 0 })
      vim.cmd("normal! zO")
      vim.api.nvim_win_set_cursor(win, save)
    end
  end
end

map("n", "<leader>k[", fold_recursive_close, { desc = "Fold Recursively" })
map("n", "<leader>k]", fold_recursive_open, { desc = "Unfold Recursively" })

for i = 0, 9 do
  map("n", "<leader>k" .. i, function()
    vim.opt.foldlevel = i
  end, { desc = i == 0 and "Fold All (Level 0)" or ("Fold Level " .. i) })
end

-- <leader>k/ (fold every multi-line comment in the buffer, toggle to unfold) and <leader>ku
-- (same, for import/using statements) both need to find every fold whose *source node type*
-- matches, not just every fold: foldlevel()/foldclosed() only expose fold ranges, not what
-- query capture produced them, so each fold-start line's own treesitter node has to be
-- checked directly.
local function find_fold_starts_by_type(node_types)
  local bufnr = 0
  if not pcall(vim.treesitter.get_parser, bufnr) then
    return {}
  end
  local starts = {}
  local prev_level = 0
  for line = 1, vim.api.nvim_buf_line_count(bufnr) do
    local lvl = vim.fn.foldlevel(line)
    if lvl > prev_level then
      local col = vim.fn.match(vim.fn.getline(line), [[\S]])
      local ok, node = pcall(vim.treesitter.get_node, { bufnr = bufnr, pos = { line - 1, math.max(col, 0) } })
      while ok and node do
        local srow = node:range()
        if srow < line - 1 then
          break -- this ancestor started on an earlier line; nothing here starts at `line`
        end
        if srow == line - 1 and node_types[node:type()] then
          table.insert(starts, line)
          break
        end
        node = node:parent()
      end
    end
    prev_level = lvl
  end
  return starts
end

local function toggle_folds_by_type(node_types, label)
  local starts = find_fold_starts_by_type(node_types)
  if #starts == 0 then
    vim.notify("No " .. label .. " folds found", vim.log.levels.INFO)
    return
  end
  local any_open = false
  for _, line in ipairs(starts) do
    if vim.fn.foldclosed(line) == -1 then
      any_open = true
      break
    end
  end
  local save = vim.api.nvim_win_get_cursor(0)
  for _, line in ipairs(starts) do
    local is_closed = vim.fn.foldclosed(line) ~= -1
    if any_open and not is_closed then
      vim.api.nvim_win_set_cursor(0, { line, 0 })
      vim.cmd("normal! zc")
    elseif not any_open and is_closed then
      vim.api.nvim_win_set_cursor(0, { line, 0 })
      vim.cmd("normal! zo")
    end
  end
  pcall(vim.api.nvim_win_set_cursor, 0, save)
end

-- "comment" covers both // and /* */ styles across languages, but folding was already
-- restricted (in after/queries/*/folds.scm) to comments that actually span multiple lines --
-- see ecma, lua, and json. TOML/YAML/bash/Vimscript comments are single-line-only by their
-- own grammars (no multi-line comment token exists to fold), so this is a no-op there, not a
-- bug; markdown has no distinct "comment" node at all (HTML comments fold under its existing
-- section/code-block folding instead).
map("n", "<leader>k/", function()
  toggle_folds_by_type({ comment = true }, "comment")
end, { desc = "Toggle All Comment Folds" })

-- import_statement covers JS/TS; import_from_statement covers Python (both languages already
-- group consecutive ones into a single combined fold via their shipped folds.scm, so this
-- targets that one combined region rather than each statement individually). No C# using_directive
-- support yet -- no csharp treesitter parser is installed in this config.
map("n", "<leader>ku", function()
  toggle_folds_by_type({ import_statement = true, import_from_statement = true }, "import")
end, { desc = "Toggle All Import Folds" })
