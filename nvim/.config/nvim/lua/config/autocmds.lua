-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Tell kitty when Neovim is in front (user var "in_editor"), so kitty passes
-- Ctrl+Shift+C (what Hyprland's SUPER+C sends to terminals) through to Neovim.
local function kitty_in_editor(on)
  local val = on and vim.base64.encode("1") or ""
  vim.api.nvim_ui_send("\027]1337;SetUserVar=in_editor=" .. val .. "\007")
end
kitty_in_editor(true) -- this file loads after VimEnter, so set it now
local kitty_group = vim.api.nvim_create_augroup("kitty_in_editor", { clear = true })
vim.api.nvim_create_autocmd({ "VimResume", "FocusGained" }, {
  group = kitty_group,
  callback = function() kitty_in_editor(true) end,
})
vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
  group = kitty_group,
  callback = function() kitty_in_editor(false) end,
})
