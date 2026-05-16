# CS2 Manager

Современный менеджер по Counter-Strike 2 на C++ / Qt Quick (QML).
Главное меню → выбор/создание команды → внутриигровое меню с трансферами,
сохранениями и эпичной анимированной графикой. Реальные топ-команды CS2
поставляются с актуальным составом «из коробки».

![screenshot placeholder — заменится после первого билда](docs/screenshot_main_menu.png)

---

## Правила проекта (НЕ НАРУШАТЬ)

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
- **Музыка и звук**:
    - включение/выключение фоновой музыки;
    - выбор между 3 пользовательскими треками;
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
  Симуляция матчей по кнопке `СЫГРАТЬ МАТЧ` (вероятность победы зависит от
  среднего рейтинга ростера + репутации).
- **Трансферы**: текущий ростер с кнопкой «освободить» (возврат 50% цены),
  пул свободных агентов с ценами и характеристиками, лимит 7 игроков.
- **Музыкальное сопровождение**: в игру добавлена возможность выбора
  саундтрека. Доступно 3 трека: **Track 1 / 2 / 3** — атмосферные
  композиции, предоставленные пользователем. Система поддерживает
  бесшовное переключение и сохранение выбранного трека.
  См. `resources/audio/*.wav`.
- **Эпичные фоны (PNG 2560×1440)**: 5 качественных артов, предоставленных
  пользователем:
    - **Mirage Night** — ночной вид на Mirage (отель, апартаменты) с
      мягким освещением окон.
    - **Neon Tech** — абстрактный темно-серый хай-тек фон с неоновыми
      зелеными линиями.
    - **Anarchy AK** — стилизованный арт с AK-47 в стиле Anarchy (граффити,
      розово-зеленые брызги).
    - **Golden Operative** — золотой силуэт оперативника на темном
      текстурированном фоне.
    - **CS Clash** — классический арт CS:GO с противостоянием CT и T лицом к лицу.
  Все изображения оптимизированы под разрешение 2560×1440.
  См. `resources/images/bg_*.png`.
- **Логотипы команд**: каждое лого — щит с радиальным градиентом +
  команд-специфичный глиф (молния, прицел, орёл, ягуар, кинжал и т. д.) +
  моно-абревиатура. Сгенерированы `scripts/gen_logos.py`.
- **Иконка приложения**: `resources/icons/app_icon.{svg,png,ico}` +
  `resources/app.rc` встраивают иконку в `cs2-manager.exe`, `setWindowIcon`
  в `main.cpp` ставит её на окно/таскбар во время выполнения.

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
  qt6-base-dev qt6-declarative-dev libqt6svg6-dev qt6-multimedia-dev \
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
│   ├── app.rc              # Windows app-icon resource
│   ├── data/cs2_teams.json
│   ├── data/free_agents.json
│   ├── images/             # 5 PNG-фонов 2560×1440
│   ├── logos/              # лого команд + дефолтные
│   ├── icons/              # app_icon.{svg,png,ico}
│   └── audio/theme_loop.wav
├── scripts/                # генераторы ассетов (запускаются вручную)
│   ├── gen_audio.py
│   ├── gen_backgrounds.py
│   └── gen_logos.py
└── .github/workflows/cs2-build.yml
```

---

## История разработки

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
   - `resources/images/bg_*.png` — 5 PNG-сцен
     (`mirage_night`, `neon_tech`, `anarchy_ak`, `golden_operative`,
     `cs_clash`).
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

### v0.2.0 — патч качества (16 мая 2026)

По фидбэку в треде PR #1 — фоны слишком "пиксельные", эмодзи мешают,
музыка не по теме, лого скучные, нет иконки, сохранения с багом, среди
свободных агентов есть игроки с реальными командами. Всё перерабатано:

1. **Фикс бага сохранений.** В `GameController::saveToSlot` `QFile` не
   успевал сбросить буфер на диск до того, как `rescanSlots()` читал
   директорию обратно — следующий вызов `save` видел старый набор файлов.
   Добавлены явные `f.flush()` и `f.close()` перед `rescanSlots()`,
   см. `src/GameController.cpp:354-356`.
2. **Удалены все эмодзи.** Полный grep по `✦ ★ ▶ ✕ 💾 ↩ 🏆 ⇄ ◯ ▤ 📅 ✓ ♪ ⚙ 📜 📓`
   по `qml/`, `src/` и README — заменены на текстовые лейблы
   («СЫГРАТЬ МАТЧ», «СОХРАНИТЬ», «01/02/03/04» для иконок вкладок).
3. **Новые фоны (PNG 2560×1440).** Полностью переписаны: убраны SVG,
   взамен `scripts/gen_backgrounds.py` рисует каждую сцену в PIL
   несколькими слоями — вертикальный градиент неба → радиальные ореолы
   (солнце/огонь/луна) → сглаженные ridge-силуэты (три октавы sin) →
   landmark-силуэт (церковь / минареты / песчаная крепость / градирни /
   пирамиды) → ember-частицы/звёзды → зерно (RGBA-шум, билинейный
   upscale) → виньетирование. Каждый фон 2560×1440 PNG (~2 МБ).
   QRC и `EpicBackground.qml` переключены на `.png`.
4. **Кинематографическая музыка.** Чиптюн-пад заменён на:
   – орган-войс из 4 синус-партиалов + ADSR + detune,
   – сабовый бас, идущий по прогрессии Cm → Ab → Fm → G,
   – малет-мелодия (sin + экспоненциальный envelope) с C-минорным мотивом,
   – мягкий кинематический кик (питч 90→45 Hz за 80 ms),
   – «городской ambient» (pink-noise + bandpass),
   – стерео-декорреляция и reverb (one-tap IIR).
   Длина ~16 с, crossfade 150 ms head↔tail для бесшовной петли.
   Скрипт переписан в `scripts/gen_audio.py`, WAV пересобран.
5. **Лого с богатой геометрией.** Все 12 команд + 6 дефолтных лого
   переделаны в `scripts/gen_logos.py`: каждый щит теперь имеет
   радиальный градиент основного цвета, диагональный glossy-хайлайт,
   команд-специфичный глиф (молния VIT, прицел SPT, hex MZ, шеврон FAZ,
   звезда NAV, ягуар FUR, кинжал PAIN и т. д.) и абревиатуру.
6. **Иконка приложения.** `resources/icons/app_icon.svg` (мишень +
   молния + надпись CS2 MANAGER) экспортирована в PNG (256×256) и в
   мультиразмерный `.ico` (16/24/32/48/64/128/256). Подключена к
   Windows-сборке через `resources/app.rc` (`IDI_ICON1 ICON ...`) +
   условный `${WINDOWS_RC_FILE}` в `qt_add_executable`. В рантайме
   `QGuiApplication::setWindowIcon` грузит PNG из qrc.
7. **Аудит свободных агентов.** Старый список содержал имена реальных
   игроков (s1mple, Twistzz, NAF, shox, kennyS), что и было причиной
   жалобы «не все агенты актуальные». Список полностью заменён на 24
   полностью вымышленных персонажа (zerg, kanto, vyrtl, knuckle, …) с
   правдоподобной национальностью/возрастом/ролью/статами, чтобы
   избежать конфликта с реальными ростерами.
8. **CI остаётся зелёным.** `linux-smoke` (Ubuntu 22.04 + Qt 6.2 apt) и
   `windows-build` (Qt 6.7 + MSVC + windeployqt) собирают v0.2.0 без
   изменений в workflow — артефакт `cs2-manager-windows` всё так же
   содержит `cs2-manager.exe` с встроенной иконкой.

### v0.2.2 — фикс сборки MSVC при больших WAV-треках (16 мая 2026)

Пользовательские WAV-треки (по 30+ МБ каждый) при сборке через MSVC
вызывали `fatal error C1060: compiler is out of heap space` —
сгенерированный `qrc_cs2.cpp` со встроенным бинарным содержимым WAV
превышал лимит кучи компилятора. Это ломало и локальный билд в Qt
Creator, и `windows-build` CI.

Решение — **вынести аудио из Qt-ресурсов на файловую систему**:

1. `resources/cs2.qrc` — удалены 4 строки с `audio/*.wav` (они больше
   не «вшиваются» в .exe).
2. `src/GameController.cpp::musicSource()` — теперь возвращает
   `file://`-URL: сначала проверяет `applicationDirPath()/audio/`
   (рядом с .exe), затем три dev-fallback пути в `resources/audio/`
   (для запуска из IDE без копирования).
3. `CMakeLists.txt` — `add_custom_command(POST_BUILD)` копирует
   `resources/audio/` рядом с собранным `cs2-manager.exe`.
4. `.github/workflows/cs2-build.yml` — `Stage deploy folder`
   дополнительно копирует `resources/audio/` в `dist/audio/`, чтобы
   артефакт `cs2-manager-windows` сразу содержал треки.
5. `qml/Main.qml` — обновлён комментарий рядом с `MediaPlayer`,
   объясняющий, что источник — `file://` URL, а не qrc.

Размер `cs2-manager.exe` упал примерно со 100+ МБ до ~5–10 МБ. Треки
лежат рядом с .exe в подпапке `audio/`, что также позволяет
пользователю подменять свою музыку без пересборки игры.

### v0.2.3 — фикс: смена трека больше не глушит игру (16 мая 2026)

После v0.2.2 пользователь сообщил, что выбор другого трека в Settings
останавливает музыку, и только перезапуск приложения возвращает звук.
Это особенность Qt 6 `MediaPlayer`: при изменении `source` плеер
автоматически переходит в `StoppedState`, и автоматического
возобновления не происходит.

`qml/Main.qml` дополнен:

1. `onSourceChanged` — если музыка включена, сразу вызывается `play()`
   после смены источника. Покрывает обычный сценарий «клик по другому
   треку в Settings».
2. `onMediaStatusChanged` — если `mediaStatus === LoadedMedia`,
   плеер не играет, а музыка включена, форсируем `play()`. Это
   страховка на случай, когда `play()` из `onSourceChanged` срабатывает
   ещё до того, как новый файл реально загрузился, и Qt молча его
   проглатывает.
3. В `Connections { target: game }` добавлен `onMusicSourceChanged()`,
   который тоже зовёт `play()` при включённой музыке — это третий
   независимый путь к восстановлению воспроизведения и гарантирует,
   что хотя бы один из них сработает.

### v0.2.4 — убран стандартный трек (16 мая 2026)

> *«Только убери дефолтную музыку она не нужна.»*

Удалена процедурно сгенерированная тема `theme_loop.wav`: пользователь
оставляет только свои три композиции.

1. `src/GameController.cpp::availableMusicTracks()` — список ужат до
   `track_1 / track_2 / track_3`.
2. `src/GameController.cpp::loadSettings()` — миграция старого
   `musicTrack == "theme_loop"` в `track_1`, чтобы у людей с
   сохранёнными настройками плеер не уехал на несуществующий файл.
3. `qml/pages/SettingsPage.qml` — выпил спецлэйбла «DEFAULT»; теперь
   все кнопки рендерят имя трека одинаково (`TRACK 1` / `TRACK 2` /
   `TRACK 3`).
4. `resources/audio/theme_loop.wav` удалён из репозитория.
5. README — в «Что уже сделано» зафиксировано, что треков теперь 3.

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
