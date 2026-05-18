return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    opts = {
      formatters = {
        goimports = {
          args = { "-local", "guardmdm/backend" },
        },
      },
      formatters_by_ft = {
        go = { "goimports" },
        lua = { "stylua" },
      },
      format_on_save = {
        timeout_ms = 500,
        lsp_format = "never",
      },
    },
  },
}
