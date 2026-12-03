return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        rust_analyzer = {
          settings = {
            ["rust-analyzer"] = {
              checkOnSave = {
                command = "clippy",
              },
            },
          },
        },
      },
    },
  },
  {
    "simrat39/rust-tools.nvim",
    config = function()
      require("rust-tools").setup({
        server = {
          on_attach = function(_, bufnr)
            -- Keybindings for Rust
            local opts = { noremap = true, silent = true }
            vim.api.nvim_buf_set_keymap(bufnr, "n", "<leader>rr", "<cmd>RustRun<CR>", opts)
            vim.api.nvim_buf_set_keymap(bufnr, "n", "<leader>rd", "<cmd>RustDebuggables<CR>", opts)
          end,
        },
      })
    end,
  },
  {
    "mfussenegger/nvim-dap",
    dependencies = { "rcarriga/nvim-dap-ui", "simrat39/rust-tools.nvim" },
    opts = {},
  },
}
