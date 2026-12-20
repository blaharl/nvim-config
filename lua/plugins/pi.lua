---@param repo string
---@return string
local function gh(repo) return 'https://github.com/' .. repo end

vim.pack.add {
  gh 'pablopunk/pi.nvim',
}

local pi = require 'pi'
local pi_context = require 'pi.context'
local pi_config = require 'pi.config'
pi.setup {}

vim.api.nvim_create_user_command('PiQuestion', function(opts)
  local bufnr = vim.api.nvim_get_current_buf()
  local range = opts.range > 0 and pi_context.get_visual_selection_range(opts) or nil

  local function ask(input)
    if not input or not input:find '%S' then return end
    local chunks = {}

    pi.run {
      message = input,
      bufnr = bufnr,
      build_context = function()
        if range then return pi_context.get_visual_context(bufnr, pi_config.get(), range) end
        return vim.api.nvim_buf_call(bufnr, pi.get_buffer_context)
      end,
      on_text = function(delta) chunks[#chunks + 1] = delta end,
      on_done = function()
        local text = table.concat(chunks)
        if text == '' then return end

        local buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(text, '\n', { plain = true }))
        vim.bo[buf].filetype = 'markdown'
        vim.bo[buf].bufhidden = 'wipe'
        vim.bo[buf].modifiable = false
        vim.api.nvim_open_win(buf, true, { split = 'right' })
      end,
    }
  end

  if opts.args == '' then
    vim.ui.input({ prompt = pi_context.format_prompt_label(bufnr, range) }, ask)
  else
    ask(opts.args)
  end
end, { nargs = '*', range = true, desc = 'Ask pi and open the answer in a split' })

vim.keymap.set('n', '<leader>ai', ':PiAsk<CR>', { desc = 'Ask pi' })
vim.keymap.set('n', '<leader>aq', '<cmd>PiQuestion<CR>', { desc = 'Ask pi (answer split)' })
vim.keymap.set('v', '<leader>ai', ':PiAskSelection<CR>', { desc = 'Ask pi (selection)' })
vim.keymap.set('x', '<leader>aq', ':PiQuestion<CR>', { desc = 'Ask pi (selection, answer split)' })
vim.keymap.set('n', '<leader>ac', ':PiCancel<CR>', { desc = 'Cancel pi request' })
vim.keymap.set('n', '<leader>at', ':PiToggleSession<CR>', { desc = 'Toggle pi session save' })
vim.keymap.set('n', '<leader>al', ':PiLog<CR>', { desc = 'Open pi session log' })
