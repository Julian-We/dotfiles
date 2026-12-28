return {
  -- dressing.nvim for improved vim.ui.select / vim.ui.input
  { "stevearc/dressing.nvim", opts = {} },

  -- neotest-python: match original runner/dap settings
  {
    "nvim-neotest/neotest",
    optional = true,
    dependencies = { "nvim-neotest/neotest-python" },
    opts = {
      adapters = {
        ["neotest-python"] = {
          dap = { justMyCode = false, console = "integratedTerminal" },
          args = { "--log-level", "DEBUG", "--quiet" },
          runner = "pytest",
        },
      },
    },
  },

  -- ruff: ignore E203 ("whitespace before ':'", suppressed when using black)
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- pyright: use the project's .venv (edit settings in place, the client already references them)
        pyright = {
          before_init = function(_, config)
            local python = config.root_dir and require("util.uv").python(config.root_dir)
            if python then
              config.settings.python = config.settings.python or {}
              config.settings.python.pythonPath = python
            end
          end,
        },
        ruff = {
          init_options = {
            settings = {
              lint = { ignore = { "E203" } },
            },
          },
        },
      },
    },
  },
}
