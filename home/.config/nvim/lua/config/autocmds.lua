-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

vim.api.nvim_create_autocmd("VimEnter", {
  group = vim.api.nvim_create_augroup("open_readme_on_entry", { clear = true }),
  nested = true,
  callback = function()
    local argv = vim.fn.argv()
    local target
    if #argv == 0 then
      target = vim.fn.getcwd()
    elseif #argv == 1 and vim.fn.isdirectory(argv[1]) == 1 then
      target = vim.fn.fnamemodify(argv[1], ":p")
    else
      return
    end

    for _, name in ipairs({ "README.md", "Readme.md", "readme.md", "README.markdown", "README" }) do
      local path = target .. "/" .. name
      if vim.fn.filereadable(path) == 1 then
        vim.cmd.edit(vim.fn.fnameescape(path))
        return
      end
    end
  end,
})
