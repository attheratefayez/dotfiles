-- Behavior of this file
-- On startup, .venv/bin/python3 in the cwd is selected if available, otherwise /usr/bin/python3.
-- :SwitchPython picks another interpreter; running pyright clients pick it up immediately.

local cached_python_path = nil

-- ----------------------------
-- PATH HANDLING
-- ----------------------------

local active_bin = nil

-- Put the selected venv first in PATH, replacing the previously selected one
local function set_vim_path(python_path)
  if active_bin then
    vim.env.PATH = (vim.env.PATH:gsub(vim.pesc(active_bin .. ":"), "", 1))
    active_bin = nil
  end

  local bin = vim.fs.dirname(python_path)
  -- /usr/bin is already in PATH; moving it first would shadow user-installed tools
  if bin ~= "/usr/bin" then
    active_bin = bin
    vim.env.PATH = bin .. ":" .. vim.env.PATH
  end
end

local function collect_python_paths(workspace)
  local paths = {}

  local venv = workspace .. "/.venv/bin/python3"
  if vim.fn.filereadable(venv) == 1 then
    table.insert(paths, venv)
  end

  if vim.fn.filereadable("/usr/bin/python3") == 1 then
    table.insert(paths, "/usr/bin/python3")
  end

  return paths
end

local function get_default_python(workspace)
  if cached_python_path then
    return cached_python_path
  end

  local paths = collect_python_paths(workspace)
  cached_python_path = paths[1] or "/usr/bin/python3"

  set_vim_path(cached_python_path)

  return cached_python_path
end

-- ----------------------------
-- SELECTOR
-- ----------------------------

local function apply_python_path(path)
  cached_python_path = path
  set_vim_path(path)

  -- pyright re-reads its settings on this notification, no restart needed
  for _, client in ipairs(vim.lsp.get_clients({ name = "pyright" })) do
    client.settings = vim.tbl_deep_extend("force", client.settings, { python = { pythonPath = path } })
    client:notify("workspace/didChangeConfiguration", { settings = client.settings })
  end

  vim.notify("Pyright switched to: " .. path, vim.log.levels.INFO)
end

local function select_python_interpreter()
  local paths = collect_python_paths(vim.fn.getcwd())

  if #paths == 0 then
    vim.notify("No Python interpreters found", vim.log.levels.WARN)
    return
  end

  vim.ui.select(paths, { prompt = "Select Python interpreter" }, function(path)
    if path then apply_python_path(path) end
  end)
end

-- ----------------------------
-- LSP CONFIG
-- ----------------------------

vim.lsp.config["pyright"] = {
  before_init = function(_, config)
    config.settings = config.settings or {}
    config.settings.python = config.settings.python or {}

    config.settings.python.pythonPath =
      get_default_python(vim.fn.getcwd())
  end,
}

-- initialize cache early
get_default_python(vim.fn.getcwd())

-- ----------------------------
-- USER COMMAND
-- ----------------------------

vim.api.nvim_create_user_command("SwitchPython", function()
  select_python_interpreter()
end, {
  desc = "Select Python interpreter for Pyright",
})
