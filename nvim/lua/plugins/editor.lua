return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {},
  },
  {
    "stevearc/oil.nvim",
    lazy = false,
    dependencies = {
      { "nvim-mini/mini.icons", opts = {} },
    },
    opts = {
      default_file_explorer = true,
      columns = {
        "icon",
        "permissions",
        "size",
        "mtime",
      },
      win_options = {
        signcolumn = "yes:2",
      },
      delete_to_trash = true,
      skip_confirm_for_simple_edits = true,
      view_options = {
        show_hidden = true,
        natural_order = "fast",
      },
      float = {
        padding = 2,
        border = "rounded",
      },
      preview_win = {
        update_on_cursor_moved = true,
      },
    },
    config = function(_, opts)
      require("oil").setup(opts)

      local group = vim.api.nvim_create_augroup("dotfiles_oil_refresh", { clear = true })
      local refresh = require("oil.actions").refresh
      local oil_git_status = require("oil-git-status")

      local function refresh_oil_buffer(buf)
        if not vim.api.nvim_buf_is_valid(buf) then
          return
        end

        if vim.bo[buf].filetype ~= "oil" or vim.bo[buf].modified then
          return
        end

        vim.api.nvim_buf_call(buf, function()
          refresh.callback({ force = true })
          oil_git_status.refresh_buffer(buf)
        end)
      end

      vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
        group = group,
        callback = function(args)
          refresh_oil_buffer(args.buf)
        end,
      })
    end,
  },
  {
    "refractalize/oil-git-status.nvim",
    dependencies = {
      "stevearc/oil.nvim",
    },
    config = function()
      require("oil-git-status").setup({
        show_ignored = false,
        symbols = {
          index = {
            ["!"] = " ",
          },
          working_tree = {
            ["!"] = " ",
          },
        },
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      local supported = {
        go = true,
        gomod = true,
        gosum = true,
        gowork = true,
        lua = true,
        vim = true,
        query = true,
      }

      ts.setup({})

      local group = vim.api.nvim_create_augroup("dotfiles_treesitter", { clear = true })

      local function enable_treesitter(buf)
        local ft = vim.bo[buf].filetype
        if not supported[ft] then
          return
        end

        local lang = vim.treesitter.language.get_lang(ft)
        local ok = lang and vim.treesitter.language.add(lang)

        if not ok then
          return
        end

        if not vim.treesitter.highlighter.active[buf] then
          vim.treesitter.start(buf, lang)
        end

        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end

      vim.api.nvim_create_autocmd({ "FileType", "BufEnter" }, {
        group = group,
        callback = function(args)
          enable_treesitter(args.buf)
        end,
      })
    end,
  },
}
