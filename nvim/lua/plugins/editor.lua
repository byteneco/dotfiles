return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {},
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
