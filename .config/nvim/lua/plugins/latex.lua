return {
  {
    "lervag/vimtex",
    init = function()
      vim.g.vimtex_compiler_latexmk = {
        executable = "/Library/TeX/texbin/latexmk",
        aux_dir = ".vimlatex",
      }
      vim.g.vimtex_compiler_latexmk_engines = { _ = "-lualatex" }
    end,
  },
}
