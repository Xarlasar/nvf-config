-- 'scrolloff' is an integer line count with no percentage form, so
-- to keep the scroll boundary at 25% of the window we recompute it
-- whenever a window's size could have changed. Set the
-- window-local value so splits of differing heights each get their
-- own boundary, and skip non-file windows (neo-tree, trouble, ...)
-- where a large scrolloff just makes the list jumpy.
local function proportional_scrolloff()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_is_valid(win)
      and vim.bo[vim.api.nvim_win_get_buf(win)].buftype == ""
    then
      vim.wo[win].scrolloff =
        math.floor(vim.api.nvim_win_get_height(win) * 0.25)
    end
  end
end

vim.api.nvim_create_autocmd(
  { "WinEnter", "WinNew", "WinResized", "VimResized", "BufWinEnter" },
  {
    group = vim.api.nvim_create_augroup("proportional_scrolloff", {}),
    callback = proportional_scrolloff,
  }
)
proportional_scrolloff()
