-- Server configs come from nvim-lspconfig's lsp/*.lua. Overrides live in after/lsp/*.lua,
-- since lsp/*.lua files merge in runtimepath order and lspconfig's would win.
vim.lsp.config("*", {
  capabilities = {
    workspace = {
      fileOperations = { didRename = true, willRename = true },
    },
  },
})

vim.lsp.enable({
  "bashls",
  "cssls",
  "html",
  "jsonls",
  "just",
  "lua_ls",
  "m68k",
  "marksman",
  "nixd",
  "ruby_lsp",
  "ruff",
  "rust_analyzer",
  "taplo",
  "tsc",
  "ty",
})

local group = vim.api.nvim_create_augroup("user_lsp", { clear = true })

-- Set up per-server features on attach, or detach the server in big files.
vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(ev)
    local buf = ev.buf
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    if vim.b[buf].bigfile then
      return vim.schedule(function()
        vim.lsp.buf_detach_client(buf, client.id)
      end)
    end

    if
      client:supports_method("textDocument/inlayHint", buf)
      and vim.bo[buf].buftype == ""
      and vim.bo[buf].filetype ~= "vue"
    then
      vim.lsp.inlay_hint.enable(true, { bufnr = buf })
    end

    if client:supports_method("textDocument/foldingRange", buf) then
      local win = vim.api.nvim_get_current_win()
      vim.wo[win][0].foldmethod = "expr"
      vim.wo[win][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
    end

    if client:supports_method("textDocument/linkedEditingRange", buf) then
      vim.lsp.linked_editing_range.enable(true, { client_id = client.id })
    end

    if client:supports_method("textDocument/documentHighlight", buf) then
      local hl_group = vim.api.nvim_create_augroup("user_lsp_highlight_" .. buf, { clear = true })
      -- Highlight other references to the symbol under the cursor.
      vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
        group = hl_group,
        buffer = buf,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "BufLeave" }, {
        group = hl_group,
        buffer = buf,
        callback = vim.lsp.buf.clear_references,
      })
    end
  end,
})

-- Clear reference highlights once no server that supports them is left on the buffer.
vim.api.nvim_create_autocmd("LspDetach", {
  group = group,
  callback = function(ev)
    local remaining = vim.lsp.get_clients({ bufnr = ev.buf, method = "textDocument/documentHighlight" })
    if #remaining <= 1 then
      vim.lsp.buf.clear_references()
      pcall(vim.api.nvim_del_augroup_by_name, "user_lsp_highlight_" .. ev.buf)
    end
  end,
})
