# Проект eiadesing — структура файлов и как запустить

## Как запустить

```powershell
cd C:\Users\minec\Desktop\eiadesing
flutter pub get           # один раз после клонирования / смены зависимостей
flutter run -d windows    # открыть окно на Windows (размер окна — как у телефона)
# другие варианты:
flutter run -d chrome                     # в браузере
flutter run -d 0N14925I24108BA8           # на телефоне RMX3834 (Android)
flutter devices                           # посмотреть доступные устройства
```

Горячие клавиши в консоли `flutter run`: `r` — hot reload, `R` — hot restart, `q` — выход.
Если сборка странно падает: `flutter clean`, затем снова `flutter pub get` и `flutter run`.

Проверка кода: `flutter analyze lib` (ошибок быть не должно).

---

## Карта проекта

### lib/core/ — общие модули (используются и меню, и редактором)

| Файл | Что внутри |
|---|---|
| `lib/core/l10n.dart` | Единая локализация RU/EN (`L10n.tr(lang, key)`) для всех экранов. |
| `lib/core/canvas/borders.dart` | `BorderMode` (`none`/`doubleBorder`/`outer`/`inner`) и `paintCanvasBorder(...)` — реальная внешняя/внутренняя обводка холста. |
| `lib/core/widgets/checkerboard.dart` | `Checkerboard` — шахматка прозрачного фона (как в Alight Motion). |
| `lib/core/widgets/scroll.dart` | `HorizontalWheelScroll` (колесо мыши + drag) и `DragScrollBehavior` (перетаскивание списков мышью на ПК). |

### lib/screens/ — экраны

| Файл | Что внутри |
|---|---|
| `lib/screens/home_screen.dart` | Главное меню: сетка проектов (2–3 в ряд), мультивыбор, карточка с меню, боковая панель (Настройки / EiaDesign / Все настройки / Обновления / Язык, Справка, О приложении / Сообщить о проблеме, Предложить функцию), внизу «Туториалы» и «Шаблоны», диалог создания (`_CreateProjectSheet` с анимированной панелью «Проект/Элемент»), информационные экраны. |
| `lib/screens/editor_screen.dart` | Ядро редактора: модели `_Layer` / `_OrientationPage` / `_PageSnapshot` / эффекты, состояние `_EditorScreenState`, холст (`_CanvasPainter`), верхние панели, нижняя панель, слои, undo/redo. Панели и настройки вынесены в `editor_screen_panels.dart` (`part of`). |
| `lib/screens/editor_screen_panels.dart` | Часть редактора (`extension _EditorPanels`): настройки/сброс, панели слоёв и ориентации, фигуры, медиа, параметры слоя, `_topPanel()`. |

### lib/ — остальное

| Файл | Что внутри |
|---|---|
| `lib/main.dart` | Точка входа: тема/язык из `shared_preferences`, `MaterialApp` с `DragScrollBehavior`, передаёт колбэки в `HomeScreen`. |
| `lib/models/project.dart` | `Project` (`toJson`/`fromJson`), `DeviceModel` + `deviceModels`, enum-ы `DeviceCategory`, `ProjectKind`, `ExportFormat`, `BgColor`. |
| `lib/theme/app_theme.dart` | `AppTheme.dark` (по умолчанию) и `AppTheme.light`, акцент `#3DDC84`. |

### Корень репозитория

| Путь | Назначение |
|---|---|
| `pubspec.yaml` | Зависимости: `shared_preferences`, `flutter_colorpicker`, `path_provider`, `photo_manager`. |
| `analysis_options.yaml` | Правила линтера (`flutter_lints`). |
| `windows/runner/main.cpp` | Размер окна Windows — 393×852 (как iPhone 15 Pro). |
| `android/`, `ios/`, `macos/`, `linux/`, `windows/`, `web/` | Стандартные оболочки Flutter. |
| `.dart_tool/`, `build/` | Кэши и артефакты сборки. |

---

## Поток данных

1. `main.dart` → prefs → `HomeScreen`.
2. `HomeScreen` → список `Project` в prefs (`projects`, JSON) → тап по карточке → `EditorScreen(project: ...)`.
3. `EditorScreen` → локальные `_pages` + `_layers` (main/frame/border) → кнопка «галочка» отдаёт обновлённый проект через `EditorScreen.onSave`, меню сохраняет его в prefs.

## Где что править (шпаргалка)

- Тексты интерфейса → `lib/core/l10n.dart`.
- Экран списка проектов и боковое меню → `lib/screens/home_screen.dart`.
- Холст / эффекты / нижняя панель → `lib/screens/editor_screen.dart` (`_CanvasPainter` — отрисовка).
- Панели, настройки, слои → `lib/screens/editor_screen_panels.dart`.
- Поле проекта → `lib/models/project.dart` (`Project`, `toJson`, `fromJson`).
- Цвета и темы → `lib/theme/app_theme.dart`.

## Известные ограничения

- Экспорт (PNG/JPG/WebP/PDF/SVG) — пока только выбор формата.
- Содержимое слоёв (фигуры) в проект не сериализуется — сохраняются размер, фон, рамка, формат.
- Панель «Медиа» требует `photo_manager` → на Windows/Web показывает сообщение о недоступности.
- На Android проекты пишутся в `/storage/emulated/0/eiaproject/`.
