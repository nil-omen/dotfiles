return {
  -- Show a clear unsaved indicator (●) on the statusline filename even with 1 file open
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      if opts.sections and opts.sections.lualine_c and opts.sections.lualine_c[4] then
        opts.sections.lualine_c[4] = {
          LazyVim.lualine.pretty_path({
            modified_sign = " ●",
            modified_hl = "DiagnosticWarn",
          }),
        }
      end
    end,
  },

  -- Uncomment if you also want the top bufferline (with its green dot) shown for a single file:
  -- {
  --   "akinsho/bufferline.nvim",
  --   opts = {
  --     options = {
  --       always_show_bufferline = true,
  --     },
  --   },
  -- },
}
