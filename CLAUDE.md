# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

Dotfiles repo for system configuration using home-manager (Nix) and Neovim (LazyVim).

### Directory Structure

- `config/nvim/` — Neovim configuration using LazyVim framework
- `config/nix/home-manager/` — System setup via home-manager
- `config/fish/` — Fish shell configuration
- `config/{git,kitty,htop,herdr-app}/`, `home/` — configs de la Mac (`home/` va directo en `~`, como `~/.gitconfig`)
- `config/omarchy/`, `config/hypr/` — configs de la Omarchy (Linux), sólo de referencia: `install.sh` no las instala
- `install.sh` — instala en la Mac: symlinks para lo que se edita a mano, copias para lo que reescribe la app (herdr, htop). `./install.sh --pull` las trae de vuelta al repo. Al sumar una config, agregarla a `LINKS` o `COPIES`

## Neovim Configuration

### Architecture

LazyVim starter with customizations in `config/nvim/lua/`:
- `config/lazy.lua` — Plugin specs (LazyVim extras + custom plugins)
- `config/options.lua` — Editor options (loaded before plugins)
- `config/keymaps.lua` — Custom keybindings (loaded on VeryLazy)
- `plugins/` — Custom plugin configurations

### Key Files

- `init.lua` — Entry point (just loads `config.lazy`)
- `lazy-lock.json` — Plugin version lock (commit this when updating)
- `lazyvim.json` — LazyVim schema metadata
- `.neoconf.json` — Per-project Neovim settings

### Adding Plugins

1. Edit `config/nvim/lua/config/lazy.lua` — add to `spec` table:
   ```lua
   { "repo/name", opts = { ... }, keys = { ... }, event = "..." }
   ```
   Plugin loading follows [LazyVim conventions](https://lazyvim.github.io/plugins).

2. Custom plugins go in `lua/plugins/` (auto-loaded by `spec = { import = "plugins" }`).

### Language Support

**Treesitter parsers** — `lua/plugins/treesitter.lua`  
**Mason tools** — `lua/plugins/mason.lua` (LSP, formatters, linters, DAP)  
**LazyVim extras** — Configured in `lazy.lua`:
- TypeScript/JavaScript (`lazyvim.plugins.extras.lang.typescript`)
- Java (`lazyvim.plugins.extras.lang.java`)
- Rust (via Treesitter + test adapter in `lua/plugins/test.lua`)

Adding language: add Treesitter parser + Mason tools + optional LazyVim extra.

## Nix / Home-Manager

System packages and Neovim enablement live in `config/nix/home-manager/modules/neovim.nix`.

Key tools:
- LSP/formatter/linter runtimes: Node.js 20, Python 3.11, ripgrep, fzf
- lazygit, jq, wget, make

To add runtime: update `home.packages` in `neovim.nix` and rebuild.

## Making Changes

**Neovim:** Edit files in `config/nvim/lua/`. Changes hot-reload on plugin save via LazyVim.

**System packages:** Edit `config/nix/home-manager/modules/neovim.nix`, rebuild with home-manager.

**Lock file:** `lazy-lock.json` tracks exact plugin revisions. Commit after `:Lazy update` if intentional.

## Recent Focus

Latest work: Rust support (Treesitter parser, Neotest adapter via rustaceanvim).
