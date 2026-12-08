# Neovim (LazyVim) Configuration

Personal [LazyVim](https://www.lazyvim.org/) configuration managed in `~/dotfiles` via GNU Stow (`neovim` installed via `mise`).

## Setup & File Layout

The `nvim` Stow package links `~/.config/nvim -> ../dotfiles/nvim/.config/nvim`:

```sh
cd ~/dotfiles
stow nvim
```

Key files under `lua/`:

| File | Purpose |
| --- | --- |
| `init.lua` | Entry point (`require("config.lazy")`) |
| `lua/config/lazy.lua` | `lazy.nvim` bootstrap and LazyVim language extra imports (active & commented-out) |
| `lua/config/options.lua` | Neovim options and DevOps filetype detection (`docker-compose`, `Caddyfile`, `.env`) |
| `lua/config/keymaps.lua` | Custom keymaps |
| `lua/config/autocmds.lua` | Custom autocommands |
| `lua/plugins/lang.lua` | Custom Treesitter parsers, LSP server configs/overrides, Mason tools, `nvim-lint`, and `conform.nvim` |
| `lazyvim.json` | Kept with `"extras": []` because language extras are managed in `lua/config/lazy.lua` (which supports comments) |
| `lazy-lock.json` | Plugin version lockfile updated by `lazy.nvim` |

> **Note:** On first launch (or after enabling new extras), `lazy.nvim` installs plugins, `nvim-treesitter` compiles missing parsers, and `mason.nvim` / `mason-lspconfig.nvim` install the configured LSP servers, linters, and formatters. Once installed, LSP servers and filetype plugins only start when you open a matching file.

---

## Current Language & DevOps Support

### Active Now

| Language / Area | Source | LSP / Tools |
| --- | --- | --- |
| **C / C++** | `lang.clangd` + `lang.lua` | `clangd`, `clangd_extensions.nvim`, `clang-format` |
| **Docker / Compose** | `lang.docker` + `options.lua` | `dockerls`, `docker_compose_language_service`, `hadolint` |
| **Git** | `lang.git` | Treesitter (`git_config`, `gitcommit`, `git_rebase`, `gitignore`, `gitattributes`) |
| **Go** | `lang.go` + `lang.lua` | `gopls`, `goimports`, `gofmt`, `golangci-lint` (`gofumpt` disabled) |
| **JSON / JSONC / JSON5** | `lang.json` | `jsonls`, `SchemaStore.nvim` |
| **Markdown** | `lang.markdown` | `marksman`, `markdownlint-cli2`, `render-markdown.nvim`, `markdown-preview.nvim` |
| **Python** | `lang.python` + `lang.lua` | `ty`, `ruff` (`pyright`/`basedpyright` disabled), `ruff_format`, `ruff_organize_imports`, `venv-selector.nvim` |
| **Shell (Bash / sh / Fish)** | LazyVim core + `lang.lua` | `bashls`, `shellcheck`, `shfmt`, `fish_indent`, `fish` linter & parser |
| **TOML** | `lang.toml` | `taplo` |
| **YAML** | `lang.yaml` | `yamlls`, `SchemaStore.nvim` (Kubernetes, GitHub Actions, etc.) |
| **Extra DevOps Parsers** | `lang.lua` | `caddy`, `csv`, `editorconfig`, `fish`, `gotmpl`, `http`, `ini`, `jinja`, `jinja_inline`, `jq`, `just`, `kdl`, `make`, `nginx`, `pem`, `properties`, `proto`, `requirements`, `ssh_config`, `zsh` |

### Commented Out (Ready to Enable)

- **Extras in `lua/config/lazy.lua`**: `ansible`, `helm`, `rust`, `sql`, `terraform`, `zig`
- **Entries in `lua/plugins/lang.lua`**: `fish_lsp`, and Treesitter parsers `groovy`, `promql`, `rego`

---

## How to Add or Re-enable Language & LSP Support

### 1. Using a Built-in LazyVim Extra (Recommended First Step)

LazyVim ships ready-made language extras (`lazyvim.plugins.extras.lang.*`) that wire up Treesitter, `nvim-lspconfig`, `mason.nvim`, `conform.nvim`, and `nvim-lint`.

1. **Re-enable a commented extra** in `lua/config/lazy.lua` by removing the leading `-- `:
   ```lua
   { import = "lazyvim.plugins.extras.lang.terraform" },
   ```
   Or add any other extra listed in `:LazyExtras` (remember to place extras **before** `{ import = "plugins" }`).
2. Restart `nvim` (or run `:Lazy sync`) so plugins, Treesitter parsers, and Mason tools install.

> You can also browse available extras interactively inside Neovim with `:LazyExtras` (toggling there writes to `lazyvim.json`).

### 2. Adding a Custom Language, LSP, Linter, or Formatter

Edit `lua/plugins/lang.lua` and add to the relevant plugin blocks:

```lua
-- 1. Treesitter syntax highlighting / indentation / folding
{
  "nvim-treesitter/nvim-treesitter",
  opts = {
    ensure_installed = { "example_lang" },
  },
},

-- 2. LSP server (must match a server name in nvim-lspconfig)
{
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      example_ls = {
        -- Optional: set mason = false to use a system/mise binary instead of Mason
        -- mason = false,
      },
    },
  },
},

-- 3. Non-LSP CLI tools (linters / formatters) installed by Mason
{
  "mason-org/mason.nvim",
  opts = {
    ensure_installed = { "example-linter", "example-formatter" },
  },
},

-- 4. Linter mapping (nvim-lint)
{
  "mfussenegger/nvim-lint",
  optional = true,
  opts = {
    linters_by_ft = {
      example = { "example-linter" },
    },
  },
},

-- 5. Formatter mapping (conform.nvim)
{
  "stevearc/conform.nvim",
  optional = true,
  opts = {
    formatters_by_ft = {
      example = { "example-formatter" },
    },
  },
},
```

If Neovim doesn't recognize a custom filename or extension automatically, add it in `lua/config/options.lua` via `vim.filetype.add({ ... })`.

---

## How to Remove or Disable Language & LSP Support

### 1. Remove / Disable a Language Extra

1. Comment out or delete its `{ import = "lazyvim.plugins.extras.lang.<name>" },` line in `lua/config/lazy.lua` (and remove any extra-specific overrides from `lua/plugins/lang.lua`).
2. Restart `nvim`, then clean up unused components if desired:
   - Plugins: `:Lazy clean`
   - Mason LSPs / CLI tools: `:Mason` (or `<leader>cm`), move to the package, and press `X` to uninstall
   - Treesitter parsers: `:TSUninstall <parser>`

### 2. Disable Only a Specific LSP Server (While Keeping the Extra)

If a LazyVim extra enables an LSP you want to replace or turn off (like `pyright` being replaced by `ty` in `lua/plugins/lang.lua`), disable it in `nvim-lspconfig`:

```lua
{
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      pyright = { enabled = false },
    },
  },
}
```

---

## Useful Commands & Keymaps

| Command / Keymap | Action |
| --- | --- |
| `:Lazy` / `:Lazy sync` / `:Lazy clean` | Manage, update, or remove plugins |
| `:LazyExtras` | Browse LazyVim extras |
| `:LazyHealth` | Load all plugins and run `:checkhealth` |
| `<leader>cm` or `:Mason` | View / install / uninstall LSPs, linters, and formatters |
| `<leader>cl` | Show attached LSP clients and config for the current buffer |
| `:ConformInfo` | Show active formatters (`conform.nvim`) for the current buffer |
| `gd` / `gr` / `K` | Goto definition / references / hover documentation |
| `<leader>co` | Organize imports (when supported by LSP) |
