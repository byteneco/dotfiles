return {
  {
    "lewis6991/gitsigns.nvim",
    opts = function()
      local gitsigns = require("gitsigns")

      return {
        on_attach = function(bufnr)
          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
          end

          map("n", "]c", function()
            if vim.wo.diff then
              vim.cmd.normal({ "]c", bang = true })
            else
              gitsigns.nav_hunk("next")
            end
          end, "Next hunk")

          map("n", "[c", function()
            if vim.wo.diff then
              vim.cmd.normal({ "[c", bang = true })
            else
              gitsigns.nav_hunk("prev")
            end
          end, "Previous hunk")

          map("n", "<leader>hp", gitsigns.preview_hunk, "Preview hunk")
          map("n", "<leader>hr", gitsigns.reset_hunk, "Reset hunk")
          map("v", "<leader>hr", function()
            gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
          end, "Reset selected hunk")
          map("n", "<leader>hd", gitsigns.diffthis, "Diff buffer")
        end,
      }
    end,
  },
}
