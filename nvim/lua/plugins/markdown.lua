return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-mini/mini.icons",
    },
    keys = {
      {
        "<leader>mp",
        function()
          require("render-markdown").buf_toggle()
        end,
        ft = "markdown",
        desc = "Markdown: toggle preview",
      },
    },
    opts = {
      -- プレビュー中はどのモードでも装飾する（プレビューを外すのは下の InsertEnter）
      render_modes = true,
      -- カーソル行も元に戻さず常に装飾して表示する
      anti_conceal = { enabled = false },
    },
    config = function(_, opts)
      require("render-markdown").setup(opts)

      -- 挿入モードに入ったら原文に切り替え、<leader>mp で戻すまで原文のままにする
      vim.api.nvim_create_autocmd("InsertEnter", {
        group = vim.api.nvim_create_augroup("dotfiles_render_markdown", { clear = true }),
        pattern = "*",
        callback = function(args)
          if vim.bo[args.buf].filetype ~= "markdown" then
            return
          end
          local rm = require("render-markdown")
          if rm.get(args.buf) then
            rm.set_buf(false)
          end
        end,
      })
    end,
  },
}
