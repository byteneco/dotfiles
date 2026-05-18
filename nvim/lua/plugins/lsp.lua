return {
  {
    "mason-org/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = { "gopls", "lua_ls" },
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = {
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
    },
    opts = {
      ensure_installed = {
        "gopls",
        "lua_ls",
        "goimports",
        "gofumpt",
        "gomodifytags",
        "impl",
        "delve",
      },
      run_on_start = true,
      start_delay = 3000,
    },
  },
  {
    "neovim/nvim-lspconfig",
    config = function()
      local capabilities = require("blink.cmp").get_lsp_capabilities()

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(event)
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client then
            client.server_capabilities.documentFormattingProvider = false
            client.server_capabilities.documentRangeFormattingProvider = false
          end

          local glance_ok = pcall(require, "glance")
          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, desc = desc })
          end

          map("n", "gd", vim.lsp.buf.definition, "Goto definition")
          map("n", "gi", vim.lsp.buf.implementation, "Implementation")
          map("n", "K", vim.lsp.buf.hover, "Hover")
          map("n", "<leader>rn", vim.lsp.buf.rename, "Rename")
          map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("n", "<leader>f", function()
            require("conform").format({ async = false, lsp_format = "never" })
          end, "Format buffer")

          if glance_ok then
            map("n", "gr", "<cmd>Glance references<CR>", "Peek references")
            map("n", "gpd", "<cmd>Glance definitions<CR>", "Peek definitions")
            map("n", "gpi", "<cmd>Glance implementations<CR>", "Peek implementations")
            map("n", "gpt", "<cmd>Glance type_definitions<CR>", "Peek type definitions")
          else
            map("n", "gr", vim.lsp.buf.references, "References")
          end
        end,
      })

      local servers = {
        gopls = {
          capabilities = capabilities,
          settings = {
            gopls = {
              analyses = {
                unusedparams = true,
              },
              staticcheck = true,
              gofumpt = true,
            },
          },
        },
        lua_ls = {
          capabilities = capabilities,
          settings = {
            Lua = {
              diagnostics = {
                globals = { "vim" },
              },
            },
          },
        },
      }

      if vim.lsp.config and vim.lsp.enable then
        for server, config in pairs(servers) do
          vim.lsp.config(server, config)
          vim.lsp.enable(server)
        end
        return
      end

      local lspconfig = require("lspconfig")
      for server, config in pairs(servers) do
        lspconfig[server].setup(config)
      end
    end,
  },
}
