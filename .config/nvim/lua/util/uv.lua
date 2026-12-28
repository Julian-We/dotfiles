-- Helpers for using uv in Python projects. Files outside a uv project fall back to the default python.
local M = {}

local function has_uv()
  return vim.fn.executable("uv") == 1
end

local function warn_no_uv()
  vim.notify("uv not found. Install it with: brew install uv", vim.log.levels.WARN, { title = "uv" })
end

local function exists(path)
  return vim.uv.fs_stat(path) ~= nil
end

-- Project root of a buffer number or path: nearest parent with uv.lock, pyproject.toml or .venv
function M.root(source)
  return vim.fs.root(source or 0, { { "uv.lock", "pyproject.toml", ".venv" } })
end

-- Interpreter of the nearest .venv, searching upward (covers workspaces, where only the root has one)
function M.python(source)
  local dir = vim.fs.root(source or 0, function(name, path)
    return name == ".venv" and exists(vim.fs.joinpath(path, name, "bin", "python"))
  end)
  return dir and vim.fs.joinpath(dir, ".venv", "bin", "python") or nil
end

-- True when the root is managed by uv, rather than only containing a .venv
local function has_project(root)
  return exists(vim.fs.joinpath(root, "pyproject.toml")) or exists(vim.fs.joinpath(root, "uv.lock"))
end

-- Script with inline dependencies (PEP 723)
local function is_inline_script(file)
  if not exists(file) then
    return false
  end
  for line in io.lines(file) do
    if line:match("^# /// script%s*$") then
      return true
    end
  end
  return false
end

-- Shell command that runs a Python file. Without uv, uses the project's .venv or the default python.
function M.run_cmd(file)
  local esc = vim.fn.shellescape
  if has_uv() and is_inline_script(file) then
    return "uv run --script " .. esc(file)
  end
  local root = M.root(file)
  if has_uv() and root and has_project(root) then
    return "uv run --project " .. esc(root) .. " " .. esc(file)
  end
  return (root and M.python(file) and esc(M.python(file)) or "python") .. " " .. esc(file)
end

-- Run a uv subcommand in the project root, e.g. exec({ "add", "requests" })
function M.exec(args)
  if not has_uv() then
    return warn_no_uv()
  end
  local root = M.root()
  if not root then
    vim.notify("Not in a uv project", vim.log.levels.WARN, { title = "uv" })
    return
  end
  local label = "uv " .. table.concat(args, " ")
  vim.notify(label .. " …", vim.log.levels.INFO, { title = "uv" })
  vim.system(vim.list_extend({ "uv" }, args), { cwd = root, text = true }, function(res)
    vim.schedule(function()
      local output = vim.trim((res.stdout or "") .. (res.stderr or ""))
      if res.code ~= 0 then
        vim.notify(label .. " failed\n" .. output, vim.log.levels.ERROR, { title = "uv" })
        return
      end
      vim.notify(label .. " done\n" .. output, vim.log.levels.INFO, { title = "uv" })
      -- Pick up a new .venv or newly installed packages
      if #vim.lsp.get_clients({ name = "pyright" }) > 0 then
        vim.cmd("lsp restart pyright")
      end
    end)
  end)
end

-- Ask for package names, then run e.g. `uv add <packages>`
function M.prompt(args)
  if not has_uv() then
    return warn_no_uv()
  end
  vim.ui.input({ prompt = "uv " .. table.concat(args, " ") .. ": " }, function(input)
    if input and vim.trim(input) ~= "" then
      M.exec(vim.list_extend(vim.deepcopy(args), vim.split(vim.trim(input), "%s+")))
    end
  end)
end

-- Open IPython in a split and make it the vim-slime target of the current buffer
function M.repl()
  if not has_uv() and M.root() then
    return warn_no_uv()
  end
  local source_buf, source_win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
  local root = M.root(source_buf)
  local cmd = { "ipython" }
  if root and has_project(root) then
    cmd = { "uv", "run", "--project", root, "--with", "ipython", "ipython" }
  elseif root and M.python(source_buf) then
    cmd = { "uv", "run", "--python", M.python(source_buf), "--with", "ipython", "ipython" }
  end
  vim.cmd("botright 15new")
  local job = vim.fn.jobstart(cmd, { term = true, cwd = root })
  vim.cmd("normal! G") -- follow the output
  vim.b[source_buf].slime_config = { jobid = job, pid = vim.fn.jobpid(job) }
  vim.api.nvim_set_current_win(source_win)
end

return M
