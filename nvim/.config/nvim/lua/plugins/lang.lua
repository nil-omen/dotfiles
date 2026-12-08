return {
  -- Additional DevOps & shell parsers beyond LazyVim core + language extras
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "caddy",
        "csv",
        "editorconfig",
        "fish",
        "gotmpl",
        "http",
        "ini",
        "jinja",
        "jinja_inline",
        "jq",
        "just",
        "kdl",
        "make",
        "nginx",
        "pem",
        "properties",
        "proto",
        "requirements",
        "ssh_config",
        "zsh",
        -- Uncomment if working with Jenkinsfiles, Prometheus rules, or OPA policies:
        -- "groovy",
        -- "promql",
        -- "rego",
      },
    },
  },

  -- LSPs complementing LazyVim extras
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        bashls = {},
        -- fish_lsp = {}, -- Uncomment for Fish LSP completions/diagnostics
        gopls = {
          settings = {
            gopls = {
              gofumpt = false,
            },
          },
        },
        pyright = { enabled = false },
        basedpyright = { enabled = false },
        ty = {},
      },
    },
  },

  -- CLI linters and formatters managed by Mason
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = vim.tbl_filter(function(tool)
        return tool ~= "gofumpt"
      end, opts.ensure_installed or {})
      vim.list_extend(opts.ensure_installed, {
        "clang-format",
        "shellcheck",
      })
    end,
  },

  -- Linting for shell scripts
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = {
      linters_by_ft = {
        sh = { "shellcheck" },
        bash = { "shellcheck" },
      },
    },
  },

  -- Formatting (shfmt, ruff, clang-format, goimports + gofmt)
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        bash = { "shfmt" },
        c = { "clang-format" },
        cpp = { "clang-format" },
        go = { "goimports", "gofmt" },
        python = { "ruff_format", "ruff_organize_imports" },
      },
    },
  },
}
