local gh = require('vim_pack_nvim').gh

vim.pack.add({ { src = gh 'mfussenegger/nvim-dap' } }, { load = false })
vim.pack.add({ { src = gh 'rcarriga/nvim-dap-ui' } }, { load = false })
vim.pack.add({ { src = gh 'nvim-neotest/nvim-nio' } }, { load = false })
vim.pack.add({ { src = gh 'mason-org/mason.nvim' } }, { load = false })
vim.pack.add({ { src = gh 'jay-babu/mason-nvim-dap.nvim' } }, { load = false })
vim.pack.add({ { src = gh 'mfussenegger/nvim-dap-python' } }, { load = false })

local loaded = false
local function load_debug()
  -- `once` applies per pattern, so the autocmd below can fire several times
  if loaded then return end
  loaded = true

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

  -- gdb first: codelldb 1.12.3 (LLDB 22) crashes on GCC-built programs using several unique_ptrs.
  -- Fixed in LLDB 23, see https://github.com/vadimcn/codelldb/issues/1422
  dap.adapters.gdb = { type = 'executable', command = 'gdb', args = { '--interpreter=dap' } }
  local gdb_launch = {
    name = 'GDB: Launch',
    type = 'gdb',
    request = 'launch',
    program = function() return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file') end,
    cwd = '${workspaceFolder}',
  }
  local gdb_launch_args = vim.tbl_extend('force', gdb_launch, {
    name = 'GDB: Launch (args)',
    args = function() return vim.split(vim.fn.input 'Args: ', ' +', { trimempty = true }) end,
  })
  for _, ft in ipairs { 'c', 'cpp' } do
    dap.configurations[ft] = vim.list_extend({ gdb_launch, gdb_launch_args }, dap.configurations[ft] or {})
  end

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
  -- Scheduled: when the adapter crashes this runs in a fast event, where most of the API is forbidden.
  dap.listeners.on_session['session_config'] = vim.schedule_wrap(function(old, new)
    sync_focus()
    for key, map in pairs(session_keys) do
      if new and not old then
        vim.keymap.set('n', key, function() map[1]() end, { desc = map[2] })
      elseif old and not new then
        vim.keymap.del('n', key)
      end
    end
  end)

  -- Panels stay open after the program exits; close them with <F7>.
  dap.listeners.after.event_initialized['dapui_config'] = function() dapui.open() end

  vim.keymap.set('n', '<F7>', function()
    vim.g.focus_disable = true
    dapui.toggle()
    sync_focus()
  end, { desc = 'Debug: Toggle panels' })

  local float_elements = { 'scopes', 'stacks', 'watches', 'breakpoints', 'repl', 'console' }

  -- Program output stays readable after the session ends
  dapui.elements.console.allow_without_session = true
  dapui.elements.repl.allow_without_session = true

  local function toggle_float(name)
    if not vim.tbl_contains(float_elements, name) then
      vim.notify('No such dapui element: ' .. name, vim.log.levels.ERROR)
      return
    end
    local element = dapui.elements[name]
    if not element.allow_without_session and not dap.session() then
      vim.notify('No active debug session', vim.log.levels.WARN)
      return
    end

    -- dapui only refocuses an already open float, even when another element is requested: close it first.
    if vim.api.nvim_win_get_config(0).relative ~= '' and vim.bo.filetype:find '^dap' then
      local is_same = vim.api.nvim_get_current_buf() == element.buffer()
      vim.api.nvim_win_close(0, true)
      if is_same then return end
    end

    dapui.float_element(name, {
      width = math.floor(vim.o.columns * 0.8),
      height = math.floor(vim.o.lines * 0.7),
      enter = true,
      title = ' ' .. name .. ' ',
      position = 'center',
    })
  end

  vim.api.nvim_create_user_command('DapFloat', function(opts)
    if opts.args ~= '' then
      toggle_float(opts.args)
    else
      vim.ui.select(float_elements, { prompt = 'Select an element' }, function(name)
        if name then toggle_float(name) end
      end)
    end
  end, {
    nargs = '?',
    complete = function(lead)
      return vim.tbl_filter(function(name) return vim.startswith(name, lead) end, float_elements)
    end,
    desc = 'Toggle floating dapui element',
  })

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
