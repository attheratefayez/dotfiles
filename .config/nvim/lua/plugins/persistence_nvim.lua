local gh = require('vim_pack_nvim').gh

vim.pack.add({ { src = gh 'folke/persistence.nvim' } }, { load = false })

local configured = false
local stopped = false

local function persistence()
  if not configured then
    configured = true
    vim.cmd.packadd 'persistence.nvim'
    require('persistence').setup { need = 0 }
    -- With need = 0, quitting an empty nvim would overwrite the saved session: only save once a file is opened
    require('persistence').stop()
  end
  return require 'persistence'
end

vim.api.nvim_create_autocmd('BufReadPre', {
  once = true,
  callback = function()
    if not stopped then persistence().start() end
  end,
})

-- load the session for the current directory
vim.keymap.set('n', '<leader>pl', function() persistence().load() end, { desc = 'load session for cwd' })

-- select a session to load
vim.keymap.set('n', '<leader>pS', function() persistence().select() end, { desc = 'select a session (if exists)' })

-- load the last session
vim.keymap.set('n', '<leader>pp', function() persistence().load { last = true } end, { desc = 'load the last session' })

-- stop Persistence => session won't be saved on exit
vim.keymap.set('n', '<leader>pq', function()
  stopped = true
  persistence().stop()
end, { desc = "stop persistence (session won't be saved)" })
