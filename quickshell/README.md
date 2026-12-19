# mew.aqua

[![ci](https://github.com/cactozs/quickshell-mew-aqua/actions/workflows/ci.yml/badge.svg)](https://github.com/cactozs/quickshell-mew-aqua/actions/workflows/ci.yml)

Пиксельный аквариум для niri: нижняя панель, кот на кромке, рыба в
стеклянном ящике и панели, собранные как панель аквариумного приложения
2003 года. Визуальный язык — в [STYLE.md](STYLE.md).

## Запуск

```sh
qs -p ~/.config/quickshell
```

## Что есть

- нижняя панель 44 px: аквариум-лончер, воркспейсы, часы, аквариум, статус,
  трей, уведомления, быстрые настройки;
- кот сидит буханкой на кромке панели, свесив брюхо на плашку: дышит, при
  наведении просыпается и моргает, на клик мурчит (жмурится, приседает, ходит
  хвостом, летят сердечки); новое уведомление заставляет его поднять голову;
- лаунчер с поиском: `2+2` или `= 2+2` считает (`,` как десятичная точка,
  `^`/`**` степень) и кладёт результат в буфер с OSD-подтверждением,
  `> cmd` открывает команду в терминале, голый домен или ссылка — в браузере;
  частота запусков копится в `state/launcher.json` и поднимает частые
  приложения выше;
- медиа-плеер по MPRIS: строка «сейчас играет» в панели (клик — play/pause,
  колесо — трек), блок с прогрессом и кнопками в быстрых настройках и OSD
  при смене трека; по полосе прогресса можно кликнуть или потянуть —
  это перематывает трек у плееров, которые поддерживают SetPosition;
- bluetooth: иконка в статусе, тумблер в быстрых настройках и страница в
  настройках с поиском, сопряжением и подключением устройств; безымянные
  BLE-маяки (имя = MAC) отфильтрованы, непарные показываются только на время
  поиска;
- wi-fi список в настройках: клик по сети подключает её, для новой
  защищённой — поле пароля;
- быстрые настройки, календарь, центр уведомлений, меню питания;
  тост с уведомлением не исчезает, пока курсор на нём; кнопки действий,
  которые приложение приложило к уведомлению, видны в тосте и в центре;
- погода — отдельная страница настроек: сейчас и на три дня с wttr.in,
  город хранится в настройках (пусто — wttr.in ищет по сети), ответ
  кэшируется в `state/weather.json`;
- настройки — полноценное окно поверх рабочего стола, а не попап под панелью:
  рельс из двенадцати страниц (оформление, обои, панель, виджеты, звук, уведомления,
  сеть, bluetooth, погода, питание, обновления, о системе), карточки, `↑ ↓` листают
  страницы, `esc` закрывает. Поиск по настройкам — `/` или `Ctrl+F` в окне:
  фильтрует рельс по названиям и ключевым словам, `enter` открывает первое
  совпадение, `esc` очищает запрос. Обои выбираются миниатюрами прямо в окне, обновления —
  по-никсовому: страница показывает поколение, дату сборки и `flake.lock`,
  «проверить» спрашивает github про `nixos-unstable` и сравнивает с lock,
  «обновить» открывает `foot` на `nix flake update && doas nixos-rebuild switch`;
- буфер обмена из `cliphist` (текст и картинки): открывается по `Mod+V`,
  у скопированных картинок видна миниатюра, `enter` копирует выбранную строку,
  `×` забывает её, «очистить»
  требует второго нажатия. Нужны `cliphist` + `wl-clipboard` и
  `wl-paste --type text --watch cliphist store` в автозапуске niri;
- OSD громкости, яркости, микрофона, Caps Lock и раскладки;
- кафеин-режим: не даёт idle-локу и гашению экрана сработать, пока сессия
  не заблокирована. Состояние сохраняется в `state/settings.json`, ручная
  блокировка, сон и закрытие крышки работают как обычно. Inhibitor живёт на
  отдельной 1×1 поверхности (`IdleKeeper`), поэтому не пропадает, когда
  панель скрыта по `Mod+P` или фуллскрином;
- панель сама убирается, когда активное окно развёрнуто на весь экран, и
  возвращается, когда фуллскрин снят;
- батарея в панели показывает процент и время до разрядки/зарядки (если
  UPower ещё не оценил — считает по `energy / changeRate`); на питании от
  сети вместо отсчёта — только молния, потому что UPower в этот момент
  времени до разрядки не отдаёт. Клик по батарее открывает
  страницу «питание», там есть строка «время» и пояснение; профиль питания
  (`power-profiles-daemon`: макс / баланс / эконом) — там же;
- «о системе» умеет сохранить копию настроек в `state/settings-export.json`
  и сбросить их к дефолтам (с подтверждением);
- экран блокировки с внутренней «рамкой аквариума»: часы, приветствие,
  раскладка, колокол с числом непрочитанных и текущий трек с play/pause,
  переключением треков, если плеер о нём сообщает;
- виджеты рабочего стола на нижнем слое niri (над обоями, под окнами):
  часы, погода, солнце (восход/закат из wttr.in), календарь, система
  (ЦП/ОЗУ/диск/батарея + аптайм) и таймер обратного отсчёта. Карточки
  перетаскиваются мышью, прилипают к сетке 8 px, не наезжают друг на друга и
  запоминают позиции по экранам в `state/desktop-widgets.json`; во время
  перетаскивания видна сетка и контур места, куда карточка встанет. Прозрачная
  область вокруг карточек клики не ловит (маска только по карточкам);
  любую карточку можно скрыть и вернуть в настройках на странице «виджеты»
  (или `qs ipc call widgets hideWidget <id>` / `showWidget <id>` / `showAll`);
- выбор обоев: сетка миниатюр из `~/Pictures/Wallpapers` (рекурсивно),
  картинка применяется через `awww`; можно перетащить файл из
  файлового менеджера прямо на рабочий стол;
- обои отдельно для ночной и дневной темы: переключатель «ночь / день»
  в панели обоев или строки «обои · ночь» и «обои · день» в настройках;
  при смене темы картинка меняется сама (выбор хранится в
  `state/settings.json` как `wallpaperNight` / `wallpaperDay`);
- цвета берутся из обоев через [matugen](https://github.com/InioX/matugen)
  (см. «Цвета» ниже);
- темы `night` / `day` (`state/settings.json`).

## Управление

- иконка-аквариум — лаунчер (`↑ ↓`, `enter`, `esc`; `= выражение`,
  `> команда`, ссылка/домен);
- номер — переход на воркспейс;
- часы — календарь;
- иконка громкости — mute, колесо — громкость;
- колокол — уведомления, шестерёнка — быстрые настройки (панель
  открывается под шестерёнкой, у правого края);
- строка трека в панели — play/pause, колесо — следующий/предыдущий;
- кафеин — тумблер в быстрых настройках или `qs ipc call caffeine toggle`;
- панель прячется сама на фуллскрине (niri);
- `Mod+P` — спрятать / вернуть панель (`qs ipc call bar toggle`), состояние
  хранится в `state/settings.json`;
- `Mod+V` — буфер обмена;
- `Mod+Ctrl+W` — меню обоев, клик по миниатюре ставит её;
- перетаскивание картинки на рабочий стол тоже ставит обои;
- карточки виджетов на рабочем столе перетаскиваются за любую свободную часть
  (у кнопок таймера и стрелок календаря свои клики); `qs ipc call widgets reset`
  возвращает раскладку по умолчанию;
- в меню питания опасные действия требуют второго нажатия.

## IPC

```sh
qs ipc call launcher toggle
qs ipc call quicksettings toggle
qs ipc call calendar toggle
qs ipc call notifications toggle
qs ipc call clipboard toggle
qs ipc call powermenu toggle
qs ipc call settings toggle
qs ipc call settings open appearance   # открыть на странице
qs ipc call settings page power        # переключить страницу открытого окна
qs ipc call wallpaper toggle
qs ipc call wallpaper set /path/to/image.jpg
qs ipc call lock lock
qs ipc call theme set day
qs ipc call theme toggle
qs ipc call theme status
qs ipc call dnd toggle
qs ipc call dnd status
qs ipc call nightlight toggle
qs ipc call nightlight status
qs ipc call audio mute
qs ipc call audio toggleMute
qs ipc call audio volumeUp
qs ipc call audio volumeDown
qs ipc call audio setVolumePercent 40
qs ipc call audio toggleMic
qs ipc call audio status
qs ipc call media toggle
qs ipc call media next
qs ipc call media previous
qs ipc call media status
qs ipc call bluetooth toggle
qs ipc call bluetooth status
qs ipc call network toggle
qs ipc call network status
qs ipc call powerprofile set performance
qs ipc call powerprofile cycle
qs ipc call powerprofile status
qs ipc call wallpaper pick day
qs ipc call settings exportCopy
qs ipc call settings resetDefaults
qs ipc call caffeine toggle
qs ipc call caffeine enable
qs ipc call caffeine disable
qs ipc call caffeine status
qs ipc call cat pet      # погладить кота из бинда
qs ipc call widgets toggle
qs ipc call widgets show
qs ipc call widgets hide
qs ipc call widgets reset
qs ipc call widgets showAll
qs ipc call widgets toggleWidget timer
qs ipc call widgets hideWidget clock
qs ipc call widgets showWidget clock
qs ipc call widgets status
qs ipc call widgets dump
```

## Цвета

Палитра не задана в коде: её считает matugen из текущих обоев, и оболочка
следит за файлами — смена картинки перекрашивает всё без перезапуска.

```
обои -> matugen image ... -c ~/.config/matugen/colors.toml
     -> ~/.config/quickshell/style/Colors.json        (тёмная палитра)
     -> matugen -m light image ... -c ~/.config/matugen/light.toml
     -> ~/.config/quickshell/style/ColorsLight.json   (дневная палитра)
```

- `services/Matugen.qml` — два `FileView` с `watchChanges`, два прохода
  matugen (`applyImage`, `sync`);
- `theme/Theme.qml` — маппинг ролей Material 3 на токены оболочки:
  `primary → accent`, `tertiary → signal`, `error → alert`,
  `tertiary_container → dot` (если контраст на поверхности достаточный),
  `surface* → deepest/bg/surface/raised`, `on_surface → text`;
- `services/SystemTheme.qml` (niri, foot, GTK, Qt, bat, nvim, zed) и
  `theme/Theme.qml` берут одну и ту же палитру, поэтому всё меняется вместе;
- светлая/тёмная системная тема всегда следует за темой оболочки
  (`Settings.themeMode`): дневная оболочка -> `Adwaita` + `prefer-light`
  в GTK и `initial-color-theme=light` в foot, ночная -> `Adwaita-dark`;
  смена темы сразу перегенерирует файлы (`SystemTheme.onDarkChanged`);
- CSD foot тоже из палитры: `[csd] color` = фон заголовка, `button-color`
  = цвет заголовка и иконок (контрастный текст, foot рисует им и то, и
  другое), оба в AARRGGBB. Секция пишется в `foot/quickshell.ini`, а
  захардкоженные `color`/`button-*` из `[csd]` в основном `foot.ini`
  один раз удаляются (бэкап в `state/theme-backup/foot.ini`), иначе они
  перебивают включённый файл;
- спрайты (кот, рыбы) остаются со своими цветами — это персонажи, а не хром.

Если файлов ещё нет (свежий клон) или JSON битый, работают запасные
палитры `fallbackNight` / `fallbackDay` из `theme/Theme.qml`, а на старте
`Matugen.sync()` пересоздаёт файлы из текущих обоев.

Требуется matugen и два конфига:

- `~/.config/matugen/colors.toml` — цвета без `[config.wallpaper]`, чтобы
  оболочка сама ставила обои (per-output и свой переход);
- `~/.config/matugen/light.toml` — дневной проход.

Оба указывают на шаблон `templates/quickshell.json` (все 32 роли M3,
`SchemeContent`) и пишут в `~/.config/quickshell/style/`.

```sh
# пересчитать палитру вручную
matugen image ~/Pictures/Wallpapers/foo.png -c ~/.config/matugen/colors.toml
matugen -m light image ~/Pictures/Wallpapers/foo.png -c ~/.config/matugen/light.toml
```

## Дизайн-правила

Короткая версия того, что держит вид в порядке:

- **рамка = контейнер.** Плашка, попап, поле — да. Кнопка, строка, чип,
  день календаря, keycap — нет, у них только заливка состояния;
- **три поверхности и два сигнала.** `deepest → surface → raised`, текст
  `text/muted`, акцент `aqua` для интерактивного, `lemon` для выбранного и
  времени, `coral` только для опасного. Розовый — точка непрочитанного,
  курсор и спрайты;
- **линии вместо коробок.** Разделы разделяет `Rule` (2 px), воздух 8–12 px;
- **сетка 4 px.** Размеры из `Theme.s1…s4`, контролы 24/32/36/40, текст
  10/12/16/24/48. Никаких `Qt.lighter/darker` и bevel-эффектов;
- **состояния заливкой:** hover — `raised`, выбранное — 2 px полоска
  акцента и bold, нажатие — сдвиг на 1 px;
- **текстуры не лежат под текстом.** Вода живёт в обоях, локе и аквариуме
  бара.

Кириллица набрана Pixelify Sans; Silkscreen (без кириллицы) используется
только для цифр — часов и таймера лока. Departure Mono — числа, даты,
проценты, статус, клавиши.

## Структура

```
assets/fonts/     Pixelify Sans, Silkscreen, Departure Mono + лицензии
components/       пиксельные примитивы: PixelPanel, Rule, PanelTitle,
                  PanelRow, SettingRow, NotifRow, PixelIcon, спрайты
modules/bar/      нижняя панель
modules/<panel>/  лаунчер, быстрые настройки, календарь, уведомления,
                  буфер обмена, питание, настройки, OSD, лок, обои
services/         композитор (niri), кафеин, звук, яркость, батарея,
                  сеть, bluetooth, медиа (MPRIS), погода, профиль питания,
                  настройки, IPC, Clipboard (история cliphist), Matugen (палитра
                  из обоев), Wallpaper, SystemTheme
theme/            Theme.qml: палитры (matugen + запасные), семантические
                  роли, шкалы, шрифты
style/            Colors.json / ColorsLight.json от matugen (в git не попадает)
state/            настройки и данные (в git не попадает)
```

## CI/CD

`.github/workflows/ci.yml` — на каждый push в `main` и на pull request:

- `qmllint` всех `*.qml` в контейнере `archlinux` с qt6-declarative и
  quickshell, чтобы импорты `Quickshell.*` резолвились как на машине;
- `check-qml-imports.sh`: каждый относительный `import "..."` указывает
  на существующую папку или файл (ловит переименования без linter'а);
- `state/`, `unslop/` и `style/Colors*.json` не должны попасть в git;
- `shell.qml` всё ещё объявляет `ShellRoot`.

`.github/workflows/release.yml` — на тег `v*` (или вручную через
`workflow_dispatch`): собирает `mew-aqua-<tag>.tar.gz` из
отслеживаемых файлов (`git archive`, поэтому рантайм-состояние не
уезжает), кладёт рядом `sha256` и публикует GitHub Release.

```sh
# проверить локально то же, что делает CI
.github/scripts/check-qml-imports.sh
qmllint $(git ls-files '*.qml')

# выпустить версию
git tag v0.2.0 && git push origin v0.2.0
```

## Шрифты

- Pixelify Sans — OFL, Google Fonts;
- Silkscreen — OFL, Google Fonts;
- Departure Mono — MIT, Helena Zhang & Tobias Fried.

Тексты лицензий лежат рядом со шрифтами в `assets/fonts/`.
