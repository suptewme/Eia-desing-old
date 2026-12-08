# eiadesing — Flutter Design App

Кроссплатформенное приложение для создания дизайн-макетов (аналог Canva/Figma-подобного редактора экранов):
список проектов → создание проекта/элемента → редактор с холстом, слоями, эффектами и ориентациями.

- **Package name:** `design_app` (см. `pubspec.yaml`)
- **Flutter:** 3.x, Dart SDK `>=3.0.0 <4.0.0`
- **Платформы:**Android, Windows, Web, iOS, macOS, Linux
- **Язык интерфейса:** RU / EN (переключается в приложении, сохраняется в `shared_preferences`)

---

## Быстрый старт (запуск)

```powershell
# 1. Подтянуть зависимости (обязательно после клонирования)
flutter pub get

# 2. Запустить на нужной платформе
flutter run -d windows              # Windows desktop (самый быстрый способ увидеть окно)
flutter run -d chrome               # Web
flutter run -d 0N14925I24108BA8     # Android-устройство по ID (RMX3834)
```

Полезные команды:

```powershell
flutter devices          # список доступных устройств/эмуляторов
flutter emulators        # список эмуляторов
flutter clean            # очистка build-кэша при странных ошибках
flutter pub get          # восстановление зависимостей
flutter analyze          # статический анализ кода
```

### Заметки по платформам

- **Android**: приложение использует `photo_manager` (доступ к галерее) и пишет файлы проектов
  в `/storage/emulated/0/eiaproject/` (при неудаче — во внешний каталог приложения).
  Для полноценной работы галереи нужны разрешения на чтение медиа в `AndroidManifest.xml`.
- **Windows / Web / iOS**: папка проектов создаётся через `getApplicationDocumentsDirectory()`
  (на web — виртуальная ФС браузера). `photo_manager` на web/Windows фактически не работает —
  панель «Медиа» там пустая.
- **Web-сборка**: есть пустой `web_entrypoint.dart` в корне (сейчас не используется как точка входа;
  точка входа — стандартный `lib/main.dart`).

---

## Структура проекта

```
eiadesing/
├── lib/                          # ВЕСЬ ИСХОДНЫЙ КОД (Dart)
│   ├── main.dart                 # Точка входа: инициализация SharedPreferences,
│   │                             #   загрузка темы/языка, MaterialApp, роутинг на HomeScreen
│   ├── models/
│   │   └── project.dart          # Модели данных проекта:
│   │                             #   - DeviceModel + список deviceModels (пресеты устройств)
│   │                             #   - enum-ы: DeviceCategory, ProjectKind, ExportFormat, BgColor
│   │                             #   - class Project (toJson/fromJson для хранения в prefs)
│   ├── screens/
│   │   ├── home_screen.dart      # Экран "Мои проекты": список, выбор/мультивыбор,
│   │   │                         #   дублирование, удаление, создание проекта (bottom sheet),
│   │   │                         #   создание папок проекта на диске, локализация _t
│   │   └── editor_screen.dart    # Главный редактор (~6100 строк, всё внутри файла):
│   │                             #   - модельные классы: _Layer, _OrientationPage, _PageSnapshot,
│   │                             #     _GradStop, _EffectControl, _EffectGroup
│   │                             #   - _EditorScreenState: состояние страниц/слоёв/панелей
│   │                             #   - строки локализации _trMap (ru/en)
│   │                             #   - панели UI: слои, настройки, эффекты, ориентации, фигуры,
│   │                             #     медиа, градиент, нижняя панель
│   │                             #   - painters: _CanvasPainter (рендер холста),
│   │                             #     _ShapeIconPainter, _FrameIconPainter и др.
│   │                             #   - undo/redo: _UndoAction и его наследники
│   └── theme/
│       └── app_theme.dart        # AppTheme.dark / AppTheme.light (цвета, ColorScheme)
│
├── web_entrypoint.dart           # Пустой файл-заглушка в корне (не используется)
├── pubspec.yaml                  # Зависимости и метаданные Flutter-проекта
├── pubspec.lock                  # Зафиксированные версии пакетов (не редактировать вручную)
├── analysis_options.yaml         # Правила линтера (flutter_lints)
├── .metadata                     # Метаданные flutter create (версия, миграции)
├── eiadesing.iml                 # Модуль IntelliJ IDEA
│
├── android/                      # Нативный Android-проект (Gradle, Manifest, MainActivity)
├── ios/                          # Нативный iOS-проект (Xcode, Info.plist)
├── macos/                        # Нативный macOS-проект
├── linux/                        # Нативный Linux-проект (CMake)
├── windows/                      # Нативный Windows-проект (CMake, C++ runner)
├── web/                          # Web-хост (index.html, manifest.json, иконки)
│
├── build/                        # Артефакты сборки (генерируется, в .gitignore)
├── .dart_tool/                   # Кэш pub/dart (генерируется, в .gitignore)
├── .idea/                        # Настройки IDE (можно игнорировать)
└── .vscode/                      # Настройки VS Code (launch.json и т.п.)
```

> **Важно:** вся логика приложения сосредоточена в 5 файлах в `lib/`. Папки `android/`, `ios/`,
> `windows/` и т.д. — стандартный сгенерированный Flutter-обвязочный код, менять их нужно
> только для разрешений/нативных настроек.

---

## Как устроена логика (поток данных)

1. **`main.dart`** читает из `shared_preferences` флаги `isDark` и `lang`, создаёт `MyApp`,
   который держит состояние темы/языка и передаёт колбэки `toggleTheme`/`toggleLang` в `HomeScreen`.
2. **`HomeScreen`**:
   - хранит список `Project` в памяти, сериализует его в prefs по ключу `projects` (JSON);
   - при создании проекта создаёт папку на диске
     `.../eiaproject/{project|elements}/<id>/`;
   - кнопка «+» открывает `_CreateProjectSheet` (тип, название, ориентация, фон, формат);
   - тап по проекту → `EditorScreen`.
3. **`EditorScreen`** получает `Project` и держит собственную рабочую модель:
   - `_pages` — список `_OrientationPage` (страницы/ориентации, каждая со своими слоями-настройками);
   - `_layers` — список `_Layer` (main / frame / border);
   - `_currentPageIndex`, `_currentLayerIndex` — что сейчас выбрано;
   - `_settingsBackup` (`_PageSnapshot`) — для отмены настроек (Cancel/Save в панели настроек);
   - undo/redo — стек `_UndoAction` на каждой странице (`undoStack`/`redoStack`).
   - Холст рисуется `_CanvasPainter` (CustomPaint) с цветокоррекцией через `ColorFilter.matrix`.

> ⚠️ Изменения в редакторе **сейчас не сохраняются обратно** в `Project` / prefs: редактор работает
> с локальной копией состояния. Если нужна персистентность — добавлять сериализацию
> `_OrientationPage` / `_Layer` в `models/project.dart` и вызывать сохранение из `EditorScreen`.

---

## Зависимости (`pubspec.yaml`)

| Пакет                | Зачем используется                                      |
|----------------------|---------------------------------------------------------|
| `shared_preferences` | Хранение настроек (тема, язык) и списка проектов        |
| `flutter_colorpicker`| Диалог выбора цвета (фон, рамка, градиент)              |
| `path_provider`      | Каталоги приложения для папок проектов                  |
| `photo_manager`      | Доступ к галерее на телефоне (панель «Медиа»)           |
| `device_preview`     | Есть в зависимостях, но в коде **не используется**      |

---

## Текущее состояние / TODO (по коду)

- Экспорт (PNG/JPG/WebP/PDF/SVG) — формат выбирается, но реальный экспорт не реализован
  (`_exportSelected` только показывает SnackBar).
- Сохранение изменений редактора в хранилище — не реализовано.
- Панель «Медиа» на desktop/web не работает (зависит от `photo_manager`).
- Кнопка «глаз» (preview) в AppBar редактора и шестерёнка в карточке проекта — заглушки.
