#!/usr/bin/env bash
# Instala los dotfiles en $HOME.
#
#   ./install.sh          symlinks + copia de los archivos que escriben las apps
#   ./install.sh --pull   trae al repo los archivos que escriben las apps
#
# Lo que existe y no es ya el symlink correcto se guarda como <archivo>.bak-<fecha>.
set -euo pipefail

DOT="$(cd "$(dirname "$0")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"

# repo -> destino. Se editan a mano: van como symlink.
LINKS=(
  "config/nvim:$HOME/.config/nvim"
  "config/fish/config.fish:$HOME/.config/fish/config.fish"
  "config/fish/fish_plugins:$HOME/.config/fish/fish_plugins"
  "config/fish/functions/claude-perso.fish:$HOME/.config/fish/functions/claude-perso.fish"
  "config/git/ignore:$HOME/.config/git/ignore"
  "config/kitty/kitty.conf:$HOME/.config/kitty/kitty.conf"
  "home/gitconfig:$HOME/.gitconfig"
  "home/gitignore_global:$HOME/.gitignore_global"
)

# Los reescribe la app (escritura atómica, que pisa el symlink): van copiados.
# Después de cambiarlos desde la app: ./install.sh --pull y commit.
COPIES=(
  "config/herdr-app/settings.json:$HOME/.config/herdr-app/settings.json"
  "config/herdr-app/keys.json:$HOME/.config/herdr-app/keys.json"
  "config/htop/htoprc:$HOME/.config/htop/htoprc"
)

backup() {
  if [ -e "$1" ] || [ -L "$1" ]; then
    mv "$1" "$1.bak-$STAMP"
    echo "  backup: $1.bak-$STAMP"
  fi
}

if [ "${1:-}" = "--pull" ]; then
  for pair in "${COPIES[@]}"; do
    src="${pair%%:*}" dst="${pair#*:}"
    [ -f "$dst" ] && cp "$dst" "$DOT/$src" && echo "pull: $src"
  done
  git -C "$DOT" status --short
  exit 0
fi

for pair in "${LINKS[@]}"; do
  src="$DOT/${pair%%:*}" dst="${pair#*:}"
  if [ "$(readlink "$dst" 2>/dev/null)" = "$src" ]; then echo "ok:   $dst"; continue; fi
  mkdir -p "$(dirname "$dst")"
  backup "$dst"
  ln -s "$src" "$dst"; echo "link: $dst"
done

for pair in "${COPIES[@]}"; do
  src="$DOT/${pair%%:*}" dst="${pair#*:}"
  if cmp -s "$src" "$dst"; then echo "ok:   $dst"; continue; fi
  mkdir -p "$(dirname "$dst")"
  backup "$dst"
  cp "$src" "$dst"; echo "copy: $dst"
done
