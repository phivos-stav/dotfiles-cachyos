-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Compile & run the current C++ file in a floating terminal
vim.keymap.set("n", "<F5>", function()
  vim.cmd("write")
  local file = vim.fn.expand("%:p")
  local out = vim.fn.expand("%:p:r")
  -- run through bash explicitly so it works regardless of $SHELL (fish/zsh)
  Snacks.terminal({
    "bash", "-c",
    'g++ -std=c++20 -Wall -g "$1" -o "$2" && "$2"; echo; read -n1 -rsp "Press any key to close..."',
    "_", file, out,
  }, { win = { position = "float" } })
end, { desc = "Compile & Run C++" })

-- SUPER+C (Hyprland -> Ctrl+Shift+C) copies the visual selection to the system clipboard
vim.keymap.set("v", "<C-S-c>", '"+y', { desc = "Copy to system clipboard" })
