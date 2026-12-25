-- Go 製ツールは `go` が必要なので、Go ファイルを開いたときに go があれば遅延インストールする
local go_tools = { "gopls", "goimports", "gofumpt", "gomodifytags", "impl", "delve" }

local go_tools_requested = false
local function install_go_tools()
  if go_tools_requested then
    return
  end
  go_tools_requested = true

  if vim.fn.executable("go") ~= 1 then
    vim.notify("go が見つからないため Go ツールのインストールをスキップしました", vim.log.levels.WARN)
    return
  end

  local registry = require("mason-registry")
  registry.refresh(function()
    for _, name in ipairs(go_tools) do
      local ok, pkg = pcall(registry.get_package, name)
      if ok and not pkg:is_installed() and not pkg:is_installing() then
        vim.notify("[mason] installing " .. name)
        pkg:install()
      end
    end
  end)
end

return {
  {
    "mason-org/mason.nvim",
    config = function()
      require("mason").setup()

      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "go", "gomod", "gowork", "gotmpl" },
        callback = install_go_tools,
      })
      vim.api.nvim_create_user_command("MasonInstallGoTools", function()
        go_tools_requested = false
        install_go_tools()
      end, { desc = "Install Go tools via mason" })
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = { "lua_ls" },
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
        "lua_ls",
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

      -- gopls も go も無い環境では起動しない
      if vim.fn.executable("gopls") ~= 1 and vim.fn.executable("go") ~= 1 then
        servers.gopls = nil
      end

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
