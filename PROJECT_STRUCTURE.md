# Проект eiadesing — структура файлов и как запустить

## Как запустить

```powershell
cd C:\Users\minec\Desktop\eiadesing
flutter pub get           # один раз после клонирования / смены зависимостей
flutter run -d windows    # открыть окно на Windows (быстро)
# другие варианты:
flutter run -d chrome                     # в браузере
flutter run -d 0N14925I24108BA8           # на телефоне RMX3834 (Android)
flutter devices                           # посмотреть доступные устройства
```

Горячие клавиши в консоли `flutter run`: `r` — hot reload, `R` — hot restart, `q` — выход.

Если сборка странно падает: `flutter clean`, затем снова `flutter pub get` и `flutter run`.

---

## Карта проекта

### lib/ — весь исходный код (5 файлов)

| Файл | Что внутри |
|---|---|
| `lib/main.dart` | Точка входа. Читает тему/язык из `shared_preferences`, запускает `MyApp`, который держит `isDark`/`lang` и передаёт колбэки переключения в `HomeScreen`. |
| `lib/models/project.dart` | Модели данных: `Project` (с `toJson`/`fromJson`), `DeviceModel` + список `deviceModels` (пресеты устройств), enum-ы `DeviceCategory`, `ProjectKind`, `ExportFormat`, `BgColor`. |
| `lib/screens/home_screen.dart` | Экран «Мои проекты». Список проектов, мультивыбор (долгое нажатие), дублирование/удаление, создание проекта через bottom sheet (`_CreateProjectSheet`), создание папок на диске, локальные строки `_t` (ru/en), свой painter `_CheckerPainter`. |
| `lib/screens/editor_screen.dart` | Весь редактор (большой файл). Модели `_Layer`, `_OrientationPage`, `_PageSnapshot`, `_GradStop`, `_EffectControl`, `_EffectGroup`. Состояние `_EditorScreenState`, строки `_trMap` (ru/en), панели (слои, настройки, эффекты, ориентации, фигуры, медиа, градиент), `_CanvasPainter` (рендер холста), undo/redo через `_UndoAction`. |
| `lib/theme/app_theme.dart` | Две темы: `AppTheme.dark` (по умолчанию) и `AppTheme.light`. Основной акцент — зелёный `#3DDC84`. |

### Корень репозитория

| Путь | Назначение |
|---|---|
| `pubspec.yaml` | Зависимости: `shared_preferences`, `flutter_colorpicker`, `path_provider`, `photo_manager`, `device_preview` (в коде не используется). |
| `pubspec.lock` | Зафиксированные версии пакетов — не править вручную. |
| `analysis_options.yaml` | Правила линтера (`flutter_lints`). |
| `web_entrypoint.dart` | Пустая заглушка, **не используется** — вход всегда `lib/main.dart`. |
| `.dart_tool/`, `build/` | Генерируемые кэши и артефакты сборки — можно удалять, пересоздаются. |
| `android/`, `ios/`, `macos/`, `linux/`, `windows/`, `web/` | Стандартные нативные «обёртки» Flutter. Менять только для разрешений/настроек платформы. |

---

## Поток данных кратко

1. `main.dart` → читает prefs → `HomeScreen`.
2. `HomeScreen` → список `Project` хранится в prefs по ключу `projects` (JSON) → тап по проекту → `EditorScreen(project: ...)`.
3. `EditorScreen` → работает со своей локальной копией: `_pages` (страницы/ориентации) + `_layers` (main/frame/border). Undo-стек у каждой страницы.

## Где что править (шпаргалка)

- Добавить поле в проект → `lib/models/project.dart` (`Project`, `toJson`, `fromJson`).
- Добавить пресет устройства → `deviceModels` в `lib/models/project.dart`.
- Изменить экран списка проектов → `lib/screens/home_screen.dart`.
- Холст/эффекты/панели редактора → `lib/screens/editor_screen.dart` (`_CanvasPainter` — отрисовка).
- Тексты интерфейса → словари `_t` / `_trMap` (ищи по `'ru': {`).
- Цвета/темы → `lib/theme/app_theme.dart`.

## Известные ограничения

- Изменения в редакторе пока **не сохраняются** обратно в проект/на диск.
- Экспорт (PNG/JPG/WebP/PDF/SVG) — только выбор формата, сам экспорт не реализован.
- Панель «Медиа» требует `photo_manager` → на Windows/Web не работает.
- На Android проекты пишутся в `/storage/emulated/0/eiaproject/`.
