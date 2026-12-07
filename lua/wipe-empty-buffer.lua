-- Starting nvim always leaves one empty, unnamed buffer behind, and
-- bufferline shows it as a tab forever. Once it stops being
-- displayed in any window (i.e. you've opened a real file), wipe it.
vim.api.nvim_create_autocmd("BufAdd", {
  group = vim.api.nvim_create_augroup("wipe_empty_scratch", {}),
  callback = function()
    vim.schedule(function()
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_valid(buf)
          and vim.bo[buf].buflisted
          and vim.bo[buf].buftype == ""
          and not vim.bo[buf].modified
          and vim.api.nvim_buf_get_name(buf) == ""
          and vim.fn.bufwinid(buf) == -1
          and vim.api.nvim_buf_line_count(buf) == 1
          and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ""
        then
          vim.api.nvim_buf_delete(buf, {})
        end
      end
    end)
  end,
})
