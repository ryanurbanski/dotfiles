-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Autosave on InsertLeave and FocusLost (like VSCode) for live reload support
vim.api.nvim_create_augroup("autosave", { clear = true })
vim.api.nvim_create_autocmd({ "InsertLeave", "FocusLost" }, {
  group = "autosave",
  pattern = "*",
  callback = function()
    if vim.fn.getcmdtype() == "" and vim.bo.modified then
      vim.cmd("silent! write")
    end
  end,
})
