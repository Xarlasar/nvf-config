-- nvim picks html vs htmldjango by sniffing the first 40 lines for a
-- Django *tag* ({% if %}, {% block %}, {# ...). A template that only
-- uses {{ variables }}, or a new file that's still empty, comes up as
-- plain html -- no djlsp, no djlint -- until it's reopened with a tag
-- near the top. Decide by location instead: an .html file under a
-- templates/ directory in a Django project (manage.py above it).
-- Returning nil falls through to the normal content check.
vim.filetype.add({
  pattern = {
    [".*/templates/.*%.html"] = function(path)
      if vim.fs.root(path, "manage.py") then
        return "htmldjango"
      end
    end,
  },
})
