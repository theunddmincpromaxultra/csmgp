# CS2 Manager

Современный менеджер по Counter-Strike 2 на C++ / Qt Quick (QML).
Главное меню → выбор/создание команды → внутриигровое меню с трансферами,
сохранениями и эпичной анимированной графикой. Реальные топ-команды CS2
поставляются с актуальным составом «из коробки».

![screenshot placeholder — заменится после первого билда](docs/screenshot_main_menu.png)

---

## 📜 Правила проекта (НЕ НАРУШАТЬ)

1. **Описывать каждый шаг в README.** Каждый этап разработки (новая фича,
   рефакторинг, фикс CI, изменение схемы сохранений и т. д.) ОБЯЗАТЕЛЬНО
   фиксировать в разделе [«История разработки»](#-история-разработки) с
   максимальной детализацией: что именно изменено, в каком файле, и зачем.
2. **Пушить в репозиторий и собирать `.exe` через GitHub Actions.** Любая
   итерация должна попадать в `main` (или PR) и иметь рабочий
   `.github/workflows/cs2-build.yml`, который собирает `cs2-manager.exe`
   под Windows и публикует артефакт. Ломать релизный билд = ломать правило.
3. **После окончания задачи всегда предлагать, что добавить.** В конце каждой
   итерации в чате/PR/changelog нужно предложить минимум одну идею для
   развития проекта (новая фича, улучшение UI, дополнительные данные,
   баланс, и т. д.) — либо что-то своё, либо что-то из похожего жанра
   (Football Manager, MM!2, Esports Life Tycoon и т. п.).

---

## Что уже сделано

- **Главное меню** (`Новая игра` / `Загрузить игру` / `Настройки`) с
  пульсирующим CS-стилем, анимированным фоном и тактическим HUD-кардом.
- **Настройки**:
    - смена фона между 5 эпичными CS2-фонами (Inferno, Mirage, Dust 2, Nuke, Anubis);
    - включение/выключение фоновой музыки;
    - регулировка громкости (слайдер).
  Все настройки сразу применяются и сохраняются через `QSettings`.
- **Загрузка игры**: 6 слотов, по каждому слоту подробнейшая статистика
  (неделя, матчи, победы/поражения, win%, бюджет, репутация, трофеи,
  размер ростера, дата сохранения) + кнопки `Играть` и `Удалить`.
- **Новая игра**:
    - **Создание команды**: загрузка кастомного логотипа или выбор из
      набора, название команды, тэг, имя менеджера. Кнопка `Готово`
      переходит сразу в игровое меню.
    - **Выбор существующей команды**: топ-команды CS2 (Vitality, Spirit,
      MOUZ, FaZe, NAVI, G2, The MongolZ, Astralis, FURIA, 3DMAX, Heroic,
      paiN) с их **актуальным 5-составом** на момент сборки (с ролями,
      рейтингами, картовым пулом, ценами). Вводишь имя менеджера →
      `Готово` → игровое меню.
- **Игровое меню**: верхняя HUD-панель (логотип, бюджет, репутация,
  неделя, трофеи), боковая навигация по вкладкам:
    - **Обзор** — сводка статистики карьеры;
    - **Трансферы** — подписать или освободить игроков (см. ниже);
    - **Расписание** — заглушка;
    - **Слоты сохранения** — сохранение в один из 6 слотов прямо из игры.
  Симуляция матчей по кнопке `▶ МАТЧ` (вероятность победы зависит от
  среднего рейтинга ростера + репутации).
- **Трансферы**: текущий ростер с кнопкой «освободить» (возврат 50% цены),
  пул свободных агентов с ценами и характеристиками, лимит 7 игроков.
- **Эпичная музыка**: процедурно сгенерированный 12-секундный
  бесшовно-зацикленный трек (C-minor дроун + остинато + хайхэты),
  встроенный в qrc как WAV. См. `scripts/gen_audio.py`.
- **Эпичные фоны**: 5 SVG-фонов (Inferno-огонь, Mirage-пески, Dust 2-кальпа,
  Nuke-завод, Anubis-пирамиды) с медленным параллаксом + Ken-Burns +
  CRT-сканлайнами. См. `resources/images/`.
- **Логотипы**: 6 дефолтных логотипов для кастомных команд +
  12 стилизованных лого реальных команд, сгенерированы скриптом
  `scripts/gen_logos.py`.

---

## Технологии

| Компонент       | Версия                              |
|-----------------|--------------------------------------|
| Qt              | 6.2+ (Core, Gui, Qml, Quick, QuickControls2, Svg, Multimedia) |
| C++             | C++17                                |
| CMake           | ≥ 3.21 (Ninja generator)             |
| Платформы       | Windows (релизный exe через GH Actions) + Linux (локальный билд) |
| Сохранения      | JSON в `QStandardPaths::AppDataLocation/saves/slot_<n>.json` |
| Настройки       | `QSettings` (по умолчанию реестр на Win, INI на Linux) |

---

## Сборка локально

### Linux (Ubuntu 22.04+)

```bash
sudo apt-get install -y \
  qt6-base-dev qt6-declarative-dev qt6-svg-dev qt6-multimedia-dev \
  qml6-module-qtquick qml6-module-qtquick-controls qml6-module-qtquick-layouts \
  qml6-module-qtqml-workerscript qml6-module-qtquick-templates \
  qml6-module-qtquick-window qml6-module-qtquick-dialogs \
  qml6-module-qtmultimedia \
  cmake ninja-build

cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
./build/cs2-manager
```

### Windows (или скачать готовый exe)

CI собирает Windows-релиз через
[`.github/workflows/cs2-build.yml`](.github/workflows/cs2-build.yml):
Qt 6.7 + MSVC + `windeployqt` → `cs2-manager.exe` со всеми DLL.
Скачать артефакт из вкладки **Actions → cs2-build → Artifacts → cs2-manager-windows**.

---

## Структура

```
csd/
├── CMakeLists.txt
├── src/                    # C++ модели + контроллер
│   ├── main.cpp
│   ├── GameController.{h,cpp}    # вся игровая логика и persist
│   ├── TeamModel.{h,cpp}         # топ-команды CS2 + их состав
│   ├── RosterModel.{h,cpp}       # текущий ростер игрока
│   ├── FreeAgentsModel.{h,cpp}   # свободные агенты
│   └── SaveSlotModel.{h,cpp}     # 6 слотов сохранения
├── qml/
│   ├── Main.qml
│   ├── components/         # переиспользуемые элементы UI
│   └── pages/              # экраны (главное меню, настройки, ...)
├── resources/
│   ├── cs2.qrc             # бандл всех ресурсов
│   ├── data/cs2_teams.json
│   ├── data/free_agents.json
│   ├── images/             # 5 SVG-фонов
│   ├── logos/              # лого команд + дефолтные
│   └── audio/theme_loop.wav
├── scripts/                # генераторы ассетов (запускаются вручную)
│   ├── gen_audio.py
│   └── gen_logos.py
└── .github/workflows/cs2-build.yml
```

---

## 📓 История разработки

> Согласно правилу #1, каждый шаг здесь фиксируется в деталях.

### v0.1.0 — первая итерация (16 мая 2026)

1. **Bootstrap репозитория.**
   - `.gitignore` (Qt/CMake-стандартный, исключает `build/`, `*.user`, `.idea`, `.vscode`).
   - `LICENSE` (MIT).
2. **Сборочная конфигурация.**
   - `CMakeLists.txt` ищет Qt 6.2 (`Core Gui Qml Quick QuickControls2 Svg Multimedia`),
     включает `AUTOMOC`/`AUTORCC`, кладёт все исходники и `resources/cs2.qrc`
     в `qt_add_executable(CS2Manager WIN32 MACOSX_BUNDLE ...)`. Имя выходного
     файла → `cs2-manager`.
3. **Контроллер игры (`src/GameController.h/cpp`).**
   - Все `Q_PROPERTY` для идентификации карьеры и стат.
   - `loadSettings()`/`persistSettings()` через `QSettings`.
   - `snapshotCareer()`/`restoreCareer()` сериализуют состояние карьеры в
     JSON; формат: версия, manager, team/tag/logo, флаг кастомной команды,
     статы (budget, reputation, matchesPlayed, wins, losses, trophies,
     week), roster и `savedAt` (ISO8601 UTC).
   - `rescanSlots()` сканирует `<AppData>/saves/slot_<n>.json` и кладёт
     summary каждого слота в `SaveSlotModel`, включая precomputed
     `winRate` и `rosterSize`.
   - `signPlayer()` проверяет бюджет + лимит ростера (7), снимает
     стоимость, переносит игрока из FreeAgentsModel в RosterModel.
   - `releasePlayer()` возвращает 50% цены и переносит обратно в пул.
   - `simulateMatch()` — формула: `prob = clamp(0.15, (avg-65)/30 + (rep-50)/100 + 0.5, 0.9)`,
     при `currentWeek % 8 == 0 && winRate > 60%` начисляет трофей.
4. **Модели (`src/Team/Roster/FreeAgents/SaveSlot Model.{h,cpp}`).**
   - Каждая модель — `QAbstractListModel` с явными ролями и `roleNames()`.
   - `RosterModel`/`FreeAgentsModel` экспонируют `count` через `Q_PROPERTY`
     с `NOTIFY countChanged()` (нужно для QML биндингов «6 / 7»).
5. **Данные.**
   - `resources/data/cs2_teams.json` — 12 топ-команд с их актуальным
     5-составом и метаданными (`worldRank`, `founded`, `country`,
     `reputation`, `budget`). У каждого игрока: nickname, fullName,
     country, role, age, rating (HLTV-стиль), kdr, headshots%, clutches%,
     map pool (CSV), price.
   - `resources/data/free_agents.json` — 24 свободных агента, тот же схема.
6. **Ассеты.**
   - `scripts/gen_logos.py` рисует SVG-логотипы (щиты / круги / ромбы)
     для всех 12 команд и 6 дефолтных кастомных лого.
   - `scripts/gen_audio.py` синтезирует с помощью numpy 12-секундный
     зацикленный трек (C-minor пэд + ostinato + hi-hats + low-pass),
     сохраняет в WAV 44.1 kHz/16-bit/stereo (~2 MB).
   - `resources/images/bg_*.svg` — 5 эпичных SVG-фонов (Inferno, Mirage,
     Dust 2, Nuke, Anubis).
7. **QML-сцена.**
   - `qml/Main.qml`: `ApplicationWindow` 1280×780, `EpicBackground`,
     `ScanlineOverlay`, `MediaPlayer + AudioOutput` для музыки,
     `StackView` с slide+fade-переходами, `nav` API
     (`go/back/home`), всплывающий тост на `game.toast(msg)`.
   - `qml/components/` — `NeonButton`, `HudCard`, `StatBar`,
     `EpicBackground`, `ScanlineOverlay`, `HudHeader`.
   - `qml/pages/` — `MainMenuPage`, `NewGameChoicePage`, `CreateTeamPage`,
     `ChooseTeamPage`, `LoadGamePage`, `SettingsPage`, `GameMainPage`,
     `TransfersPage`.
8. **CI.**
   - `.github/workflows/cs2-build.yml`:
     - Job **linux-smoke**: Ubuntu 22.04, ставит Qt6 из apt, выполняет
       `cmake configure` и `cmake --build` (smoke-тест, что ничего не
       упало).
     - Job **windows-build**: `windows-latest`, через `jurplel/install-qt-action`
       ставит Qt 6.7 + MSVC, `cmake --build`, `windeployqt`,
       пакует папку в артефакт `cs2-manager-windows`.

---

## Что добавить дальше (правило #3)

Возможные идеи для следующей итерации (выбирай любую):

- **Турниры по веткам.** Сетки double-elimination Major / Tier-1 /
  Tier-2 с непредсказуемыми результатами других команд и денежным призовым.
- **Травмы и форма игроков.** У каждого игрока есть `form` (0–100) и
  шанс травмы, после матчей форма меняется, можно «отдохнуть».
- **Спонсорские контракты.** Логотип на форме, недельный доход,
  бонусы за победы.
- **Авто-генерация молодёжных игроков.** Случайные «новички» в
  пуле каждые 4 недели с непредсказуемым потенциалом.
- **Мультяризыковая локализация.** EN/RU/UA/DE через `Qt Linguist`.
- **Сетевые трансферы.** Команды-боты иногда забирают игроков из
  пула свободных агентов, делая рынок живым.
- **Тренерский штаб.** Тренер с уровнем, бонусы к рейтингу команды.

---

## Лицензия

MIT — см. [LICENSE](LICENSE).
