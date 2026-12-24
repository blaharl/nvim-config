---@param repo string
---@return string
local function gh(repo) return 'https://github.com/' .. repo end

vim.pack.add {
  { src = gh 'mrcjkb/rustaceanvim', version = vim.version.range '^9' },
}

-- TODO: lazy = false

vim.g.rustaceanvim = {
  server = {
    on_attach = function()
      vim.keymap.set('n', '<leader>ca', function()
        vim.cmd.RustLsp 'codeAction' -- supports rust-analyzer's grouping
        -- or vim.lsp.buf.codeAction() if you don't want grouping.
        vim.keymap.set('n', 'K', function() vim.cmd.RustLsp('hover', 'actions') end, { desc = 'LSP Hover Actions' })
      end, { desc = 'LSP Code Action' })
    end,
    settings = {
      ['rust-analyzer'] = {
        cargo = {
          allFeatures = true,
        },
        check = {
          command = 'clippy',
        },
      },
    },
  },
}
