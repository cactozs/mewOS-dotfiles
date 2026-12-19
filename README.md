# mewOS dotfiles

Конфиги моей NixOS-машины (niri + quickshell «mew.aqua»), собранные в один
репозиторий.

```
mewOS-dotfiles/
├── nixos-config/     # NixOS flake + home-manager (система целиком)
├── quickshell/       # mew.aqua шелл (~/.config/quickshell)
├── config/           # остальные ~/.config (niri, foot, nvim, gtk, qt, ...)
├── install.sh        # раскидать config/ и quickshell/ по ~/.config симлинками
└── README.md
```

## Что где

| Путь в репо | Куда кладётся / откуда |
| --- | --- |
| `nixos-config/` | флейк: `nixos-rebuild switch --flake path:$PWD/nixos-config#nixos` |
| `quickshell/` | `~/.config/quickshell` (запуск: `qs -p ~/.config/quickshell`) |
| `config/niri/` | `~/.config/niri` (niri + quickshell-интеграция) |
| `config/foot/` | `~/.config/foot` |
| `config/nvim/` | `~/.config/nvim` (LazyVim + темы `mew-aqua`, `quickshell`) |
| `config/bat/`, `config/qt5ct/`, `config/qt6ct/`, `config/gtk-3.0/`, `config/gtk-4.0/` | темы и настройки |
| `config/matugen/` | `~/.config/matugen` (палитра из обоев) |

## Установка

Системная часть (NixOS):

```sh
cp -r nixos-config /etc/nixos         # или сразу клонировать репо в ~/nixos-config
doas nixos-rebuild switch --flake path:$HOME/nixos-config#nixos
```

Пользовательские конфиги (если без NixOS):

```sh
./install.sh            # симлинки config/* -> ~/.config, quickshell -> ~/.config/quickshell
./install.sh --copy     # копиями вместо симлинков
```

Существующие файлы скрипт не затирает: старое уезжает в `*.pre-mewos-backup`.
