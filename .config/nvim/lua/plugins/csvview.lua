return {
  {
    "hat0uma/csvview.nvim",
    cmd = { "CsvViewEnable", "CsvViewDisable", "CsvViewToggle" },
    ft = { "csv", "tsv" },
    opts = {
      parser = { comments = { "#", "//" } },
      view = { display_mode = "border" },
    },
    init = function()
      -- Auto-enable csvview whenever a csv/tsv buffer is opened.
      -- Defined in `init` (runs at startup) so it also catches `nvim file.csv`,
      -- which fires FileType before LazyVim loads config/autocmds.lua on VeryLazy.
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("csvview_auto_enable", { clear = true }),
        pattern = { "csv", "tsv" },
        callback = function(ev)
          local csvview = require("csvview")
          if not csvview.is_enabled(ev.buf) then
            csvview.enable(ev.buf)
          end
        end,
      })
    end,
  },
}
