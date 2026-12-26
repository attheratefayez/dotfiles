local gh = require('vim_pack_nvim').gh

vim.pack.add({ { src = gh 'mfussenegger/nvim-dap' } }, { load = false })
vim.pack.add({ { src = gh 'rcarriga/nvim-dap-ui' } }, { load = false })
vim.pack.add({ { src = gh 'nvim-neotest/nvim-nio' } }, { load = false })
vim.pack.add({ { src = gh 'mason-org/mason.nvim' } }, { load = false })
vim.pack.add({ { src = gh 'jay-babu/mason-nvim-dap.nvim' } }, { load = false })
vim.pack.add({ { src = gh 'mfussenegger/nvim-dap-python' } }, { load = false })

local function load_debug()
  vim.cmd.packadd { 'mfussenegger/nvim-dap' }
  vim.cmd.packadd { 'rcarriga/nvim-dap-ui' }
  vim.cmd.packadd { 'nvim-neotest/nvim-nio' }
  vim.cmd.packadd { 'mason-org/mason.nvim' }
  vim.cmd.packadd { 'jay-babu/mason-nvim-dap.nvim' }
  vim.cmd.packadd { 'mfussenegger/nvim-dap-python' }

  -- Basic debugging keymaps, feel free to change to your liking!
  vim.keymap.set('n', '<F5>', function() require('dap').continue() end, { desc = 'Debug: Start/Continue' })
  vim.keymap.set('n', '<leader>b', function() require('dap').toggle_breakpoint() end, { desc = 'Debug: Toggle Breakpoint' })
  vim.keymap.set('n', '<leader>B', function() require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ') end, { desc = 'Debug: Set Breakpoint' })

  local dap = require 'dap'
  local dapui = require 'dapui'

  require('mason-nvim-dap').setup {
    -- Makes a best effort to setup the various debuggers with
    -- reasonable debug configurations
    automatic_installation = true,

    -- You can provide additional configuration to the handlers,
    -- see mason-nvim-dap README for more information
    handlers = {
      function(config) require('mason-nvim-dap').default_setup(config) end,
    },

    -- You'll need to check that you have the required things installed
    -- online, please don't ask me how to install them :)
    ensure_installed = {
      -- Update this to ensure that you have the debuggers for the langs you want
      'debugpy',
      'codelldb',
    },
  } -- end of mason-nvim-dap setup

  -- Dap UI setup
  -- For more information, see |:help nvim-dap-ui|
  ---@diagnostic disable-next-line: missing-fields
  dapui.setup {
    layouts = {
      {
        elements = {
          {
            id = 'scopes',
            size = 0.50,
          },
          {
            id = 'breakpoints',
            size = 0.20,
          },
          {
            id = 'stacks',
            size = 0.30,
          },
        },
        position = 'left',
        size = 0.30,
      },
      {
        elements = { {
          id = 'watches',
          size = 0.4,
        }, {
          id = 'repl',
          size = 0.6,
        } },
        position = 'bottom',
        size = 0.30,
      },
    },

    -- Set icons to characters that are more likely to work in every terminal.
    --    Feel free to remove or use ones that you like more! :)
    --    Don't feel like these are good choices.
    icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
    ---@diagnostic disable-next-line: missing-fields
    controls = {
      icons = {
        pause = '⏸',
        play = '▶',
        step_into = '⏎',
        step_over = '⏭',
        step_out = '⏮',
        step_back = 'b',
        run_last = '▶▶',
        terminate = '⏹',
        disconnect = '⏏',
      },
    },
  }

  -- focus.nvim resizes windows on WinEnter, which breaks the dapui layout: keep it off during a session or while panels are open.
  local function sync_focus()
    local panels_open = vim.iter(vim.api.nvim_list_wins()):any(function(win) return vim.bo[vim.api.nvim_win_get_buf(win)].filetype:find '^dapui_' ~= nil end)
    vim.g.focus_disable = dap.session() ~= nil or panels_open
  end

  local session_keys = {
    ['<Up>'] = { dap.continue, 'Debug: Continue' },
    ['<Right>'] = { dap.step_into, 'Debug: Step Into' },
    ['<Down>'] = { dap.step_over, 'Debug: Step Over' },
    ['<Left>'] = { dap.step_out, 'Debug: Step Out' },
  }

  -- Arrow keys only debug while a session is running.
  dap.listeners.on_session['session_config'] = function(old, new)
    sync_focus()
    for key, map in pairs(session_keys) do
      if new and not old then
        vim.keymap.set('n', key, function() map[1]() end, { desc = map[2] })
      elseif old and not new then
        vim.keymap.del('n', key)
      end
    end
  end

  -- Panels stay open after the program exits; close them with <F7>.
  dap.listeners.after.event_initialized['dapui_config'] = function() dapui.open() end

  vim.keymap.set('n', '<F7>', function()
    vim.g.focus_disable = true
    dapui.toggle()
    sync_focus()
  end, { desc = 'Debug: Toggle panels' })

vim.api.nvim_create_user_command(
  "DapFloat",
  function(opts)
    local element = opts.args ~= "" and opts.args or nil

    -- dapui only refocuses an already open float, even when another element is requested: close it first.
    if vim.api.nvim_win_get_config(0).relative ~= "" and vim.bo.filetype:find "^dap" then
      vim.api.nvim_win_close(0, true)
    end

    require("dapui").float_element(element, {
      width = 70,
      height = 30,
      enter = true,
      title = "DapFloat",
      position = "center",
    })
  end,
  {
    nargs = "?",
    desc = "Open dapui floating element",
  }
)

  require('dap-python').setup 'uv'

  -- table.insert(dap.configurations.python, {
  --   type = 'python',
  --   request = 'launch',
  --   name = 'FastAPI (Debug)',
  --   module = 'fastapi',
  --   args = { 'dev' },
  --   console = 'integratedTerminal',
  --   justMyCode = false,
  -- })
end

-- load debug modules just before entering a python, c or cpp file
vim.api.nvim_create_autocmd('BufWinEnter', {
  once = true,
  pattern = { '*.py', '*.c', '*.cpp' },
  callback = load_debug,
})
