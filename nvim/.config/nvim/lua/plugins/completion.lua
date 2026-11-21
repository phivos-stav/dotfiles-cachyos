-- Accept completion suggestions with <Tab> (instead of LazyVim's default <Enter>).
-- "super-tab": Tab accepts the selected item (or the first one), jumps through
-- snippet placeholders, and falls back to a normal Tab when no menu is open.
-- Shift-Tab goes back; Ctrl-n / Ctrl-p move through the list.
return {
  {
    "saghen/blink.cmp",
    opts = {
      keymap = {
        preset = "super-tab",
      },
    },
  },
}
