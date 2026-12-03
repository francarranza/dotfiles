# dotfiles

Configs de la Mac. Se instalan con:

```bash
./install.sh
```

- **Symlinks** (se editan acá y listo): nvim, fish (`config.fish`, `fish_plugins`, funciones), git (`~/.gitconfig`, `~/.gitignore_global`, `~/.config/git/ignore`), kitty.
- **Copias** (las reescribe la propia app y un symlink no sobrevive): herdr (`settings.json`, `keys.json`) y htop. Si las cambiás desde la app, corré `./install.sh --pull` y commiteá.

Lo que ya existe en `$HOME` y no es el symlink correcto se guarda como `<archivo>.bak-<fecha>`.

## Qué no está, a propósito

- **herdr**: sólo `settings.json` y `keys.json`. Los layouts, mods, temas e iconos los trae la app, y el resto (`shared.json`, `view.json`, `data/`, …) es estado.
- **fish**: `fish_variables` (variables universales, puede tener secretos) y los plugins (los instala fisher desde `fish_plugins`: `fisher update`).
- **iTerm2**: su config vive en `~/Library/Preferences/com.googlecode.iterm2.plist`; para versionarla, *Settings → General → Settings → Load settings from a custom folder*.
- `gh`, `gcloud`, `rclone`, `1Password`, `claude-perso`: credenciales.
