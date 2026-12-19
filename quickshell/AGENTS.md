# Repository Guidelines

Quickshell (QML) desktop shell for the niri Wayland compositor — a pixel-art
aquarium UI. Visual language: `STYLE.md`; UI copy is Russian.

## Project Structure & Module Organization

`shell.qml` is the only entry point: a `ShellRoot` that instantiates every
panel via `Variants { model: Quickshell.screens }` and, in `onCompleted`, boots
the wallpaper, the system theme and the matugen palette.

- `services/` — `pragma Singleton` state and backends: niri, audio, network,
  battery, notifications, settings, `Panels` (the whole popup/IPC contract),
  `Matugen` (palette), `Wallpaper`, `SystemTheme`.
- `theme/Theme.qml` — design tokens: semantic colour roles, spacing scale,
  fonts. Its `fallbackNight`/`fallbackDay` palettes are the fallback for a
  fresh clone; otherwise colours come from `style/Colors.json` written by
  matugen out of the current wallpaper.
- `components/` — shared pixel primitives (`PixelPanel`, `PixelButton`, `Rule`,
  `PixelText`, `SettingRow`, sprites).
- `modules/<panel>/` — one folder per surface: bar, launcher, quicksettings,
  calendar, notifs, osd, powermenu, settings, wallpaper, lock.
- `state/`, `style/Colors*.json`, `unslop/` are runtime output and must stay
  untracked; CI enforces this.

## Build, Test, and Development Commands

```sh
qs -p ~/.config/quickshell         # run the shell (hot-reloads on save)
qmllint $(git ls-files '*.qml')    # on Arch: /usr/lib/qt6/bin/qmllint
./.github/scripts/check-qml-imports.sh   # every quoted import must resolve
qs ipc call launcher toggle        # exercise a panel (see README for all)
```

CI runs the import check, the untracked-state check, a `ShellRoot` grep and
`qmllint` in an `archlinux` container (warnings reported, syntax errors fail).
Releases: push a `v*` tag.

## Coding Style & Naming Conventions

QML has no formatter here; match surrounding files: 4-space indent, one
property per block, `id: root` at the top of every file.

- Never hardcode hex colours — use `Theme.aqua`, `Theme.text`, `Theme.raised`,
  etc. Sizes stay on the 4 px grid via `Theme.s1…s4`, text sizes 10/12/16/24/48.
- Frames belong to containers only; buttons and rows signal state with fill,
  not borders (see `STYLE.md` §14 and the README design rules).
- Singletons declare both `pragma Singleton` and
  `pragma ComponentBehavior: Bound`; give functions explicit QML type
  signatures (`function toggle(screen: string): void`).
- Quote relative imports (`import "../services"`); the import checker keys on
  them.

## Commit & Pull Request Guidelines

Commit subjects follow `area: lowercase imperative summary` as in history —
`theme: take colors from the wallpaper through matugen`,
`fix: close popups on outside click`. Areas match folders (`ci`, `icons`,
`wallpaper`, `system theme`) or `chore`. Keep a push to `main` green: the
`ci` workflow is the gate.
