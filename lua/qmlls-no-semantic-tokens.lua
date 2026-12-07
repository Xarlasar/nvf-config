-- qmlls emits semanticTokens/full/delta edits at offsets that
-- aren't token-aligned (5 ints per token), so once its idea of the
-- token array drifts from nvim's cached copy every later token
-- shifts -- highlighting starts mid-word -- and a truncated merge
-- throws "arithmetic on a nil value" out of the token decoder.
-- Clearing the capability stops nvim requesting them at all;
-- treesitter still highlights QML, and completion/diagnostics/hover
-- are unaffected.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("qmlls_no_semantic_tokens", {}),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == "qmlls" then
      client.server_capabilities.semanticTokensProvider = nil
    end
  end,
})
