import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/project.dart';
import 'editor_screen.dart';

class HomeScreen extends StatefulWidget {
  final String lang;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLang;

  const HomeScreen({
    super.key,
    required this.lang,
    required this.onToggleTheme,
    required this.onToggleLang,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Project> projects = [];
  final Set<String> _selected = {};
  bool get _selectionMode => _selected.isNotEmpty;

  static const _t = {
    'ru': {
      'app_title': 'Мои проекты',
      'empty': 'Проектов пока нет',
      'delete': 'Удалить',
      'cancel': 'Отмена',
      'delete_confirm': 'Удалить проект?',
      'delete_confirm_many': 'Удалить выбранные?',
      'new_project': 'Новый проект',
      'new_element': 'Новый элемент',
      'name': 'Название',
      'orientation': 'Ориентация',
      'device': 'Устройство',
      'bg': 'Фон',
      'white': 'Белый',
      'black': 'Чёрный',
      'custom': 'Свой',
      'transparent': 'Прозрачный',
      'create': 'Создать',
      'custom_size': 'Свой размер',
      'project_kind': 'Проект',
      'element_kind': 'Элемент',
      'format': 'Формат',
      'no_preset': 'Без макета',
      'duplicate': 'Дублировать',
      'export': 'Экспорт',
      'selected': 'Выбрано',
      'in_dev': 'В разработке',
    },
    'en': {
      'app_title': 'My Projects',
      'empty': 'No projects yet',
      'delete': 'Delete',
      'cancel': 'Cancel',
      'delete_confirm': 'Delete project?',
      'delete_confirm_many': 'Delete selected?',
      'new_project': 'New project',
      'new_element': 'New element',
      'name': 'Name',
      'orientation': 'Orientation',
      'device': 'Device',
      'bg': 'Background',
      'white': 'White',
      'black': 'Black',
      'custom': 'Custom',
      'transparent': 'Transparent',
      'create': 'Create',
      'custom_size': 'Custom size',
      'project_kind': 'Project',
      'element_kind': 'Element',
      'format': 'Format',
      'no_preset': 'No preset',
      'duplicate': 'Duplicate',
      'export': 'Export',
      'selected': 'Selected',
      'in_dev': 'Coming soon',
    },
  };

  String tr(String key) => _t[widget.lang]?[key] ?? key;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('projects');
    if (raw == null) return;
    final list = jsonDecode(raw) as List;
    setState(() {
      projects = list.map((e) => Project.fromJson(e)).toList();
    });
  }

  Future<void> _saveProjects() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'projects',
      jsonEncode(projects.map((p) => p.toJson()).toList()),
    );
  }

  Future<void> _addProject() async {
    final result = await showModalBottomSheet<Project>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CreateProjectSheet(lang: widget.lang),
    );
    if (result == null) return;
    setState(() => projects.add(result));
    await _saveProjects();
    await _ensureFolder(result);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditorScreen(project: result, lang: widget.lang),
      ),
    );
  }

  Future<void> _ensureFolder(Project p) async {
    try {
      final dir = await _projectFolder(p);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
    } catch (_) {}
  }

  Future<Directory> _projectFolder(Project p) async {
    Directory base;
    if (Platform.isAndroid) {
      base = Directory('/storage/emulated/0/eiaproject');
      try {
        if (!await base.exists()) await base.create(recursive: true);
        return Directory(
          '${base.path}/${p.kind == ProjectKind.project ? 'project' : 'elements'}/${p.id}',
        );
      } catch (_) {
        final ext = await getExternalStorageDirectory();
        if (ext != null) {
          return Directory(
            '${ext.path}/eiaproject/${p.kind == ProjectKind.project ? 'project' : 'elements'}/${p.id}',
          );
        }
      }
    }
    final docs = await getApplicationDocumentsDirectory();
    return Directory(
      '${docs.path}/eiaproject/${p.kind == ProjectKind.project ? 'project' : 'elements'}/${p.id}',
    );
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        _selected.add(id);
      }
    });
  }

  void _enterSelection(String id) {
    setState(() => _selected.add(id));
  }

  void _clearSelection() {
    setState(() => _selected.clear());
  }

  void _openEditor(Project p) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditorScreen(project: p, lang: widget.lang),
      ),
    );
  }

  Future<void> _deleteSelected() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          _selected.length == 1
              ? tr('delete_confirm')
              : tr('delete_confirm_many'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('delete')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() {
      projects.removeWhere((p) => _selected.contains(p.id));
      _selected.clear();
    });
    await _saveProjects();
  }

  Future<void> _duplicateSelected() async {
    final toDup = projects.where((p) => _selected.contains(p.id)).toList();
    final copies = <Project>[];
    for (final p in toDup) {
      final copy = Project(
        id: DateTime.now().microsecondsSinceEpoch.toString() +
            copies.length.toString(),
        name: '${p.name} copy',
        createdAt: DateTime.now(),
        kind: p.kind,
        orientationWidth: p.orientationWidth,
        orientationHeight: p.orientationHeight,
        category: p.category,
        deviceModelId: p.deviceModelId,
        bgColor: p.bgColor,
        customColor: p.customColor,
        format: p.format,
        showFrame: p.showFrame,
      );
      copies.add(copy);
      await _ensureFolder(copy);
    }
    setState(() {
      projects.addAll(copies);
      _selected.clear();
    });
    await _saveProjects();
  }

  Future<void> _exportSelected() async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('export'))),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.'
      '${d.month.toString().padLeft(2, '0')}.'
      '${d.year}';

  String _formatSize(Project p) {
    final total = p.orientationWidth * p.orientationHeight;
    if (total >= 1000000) {
      return '${(total / 1000000).toStringAsFixed(1)} MP';
    }
    if (total >= 1000) {
      return '${(total / 1000).toStringAsFixed(0)} K px';
    }
    return '$total px';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: _selectionMode
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: _clearSelection,
              ),
              title: Text(
                '${tr('selected')}: ${_selected.length}',
                style: const TextStyle(fontSize: 16),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.copy_outlined),
                  tooltip: tr('duplicate'),
                  onPressed: _duplicateSelected,
                ),
                IconButton(
                  icon: const Icon(Icons.download_outlined),
                  tooltip: tr('export'),
                  onPressed: _exportSelected,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: tr('delete'),
                  onPressed: _deleteSelected,
                ),
              ],
            )
          : AppBar(
              title: Text(tr('app_title')),
              centerTitle: false,
            ),
      body: projects.isEmpty
          ? Center(
              child: Text(
                tr('empty'),
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 120),
              itemCount: projects.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) {
                final p = projects[i];
                final isProject = p.kind == ProjectKind.project;
                final isSelected = _selected.contains(p.id);
                return GestureDetector(
                  onLongPress: () => _enterSelection(p.id),
                  onTap: () {
                    if (_selectionMode) {
                      _toggleSelection(p.id);
                    } else {
                      _openEditor(p);
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primary.withValues(alpha: 0.15)
                          : theme.cardColor,
                      border: isSelected
                          ? Border.all(
                              color: theme.colorScheme.primary,
                              width: 2,
                            )
                          : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        if (_selectionMode) ...[
                          Icon(
                            isSelected
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurface
                                    .withValues(alpha: 0.4),
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                        ],
                        _miniPreview(p),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    isProject
                                        ? Icons.folder_outlined
                                        : Icons.widgets_outlined,
                                    size: 14,
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      p.name,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isProject
                                    ? '${p.orientationWidth}×${p.orientationHeight}  ·  ${_formatSize(p)}  ·  ${p.format.name.toUpperCase()}'
                                    : '${_formatSize(p)}  ·  ${p.format.name.toUpperCase()}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.55),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  if (isProject) ...[
                                    Icon(
                                      _categoryIcon(p.category),
                                      size: 11,
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.45),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _deviceLabel(p),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.45),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Text(
                                    _formatDate(p.createdAt),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.45),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (!_selectionMode) ...[
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () {
                              _selected.add(p.id);
                              _deleteSelected();
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.settings_outlined),
                            onPressed: () {},
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _selectionMode ? null : _fabBar(),
    );
  }

  Widget _fabBar() {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _circleButton(icon: Icons.translate, onTap: widget.onToggleLang),
        const SizedBox(width: 20),
        FloatingActionButton(
          onPressed: _addProject,
          backgroundColor: const Color(0xFF3DDC84),
          foregroundColor: Colors.black,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, size: 32),
        ),
        const SizedBox(width: 20),
        _circleButton(
          icon: theme.brightness == Brightness.dark
              ? Icons.light_mode_outlined
              : Icons.dark_mode_outlined,
          onTap: widget.onToggleTheme,
        ),
      ],
    );
  }

  String _deviceLabel(Project p) {
    if (p.category == DeviceCategory.none) return tr('no_preset');
    final m = deviceModels.firstWhere(
      (d) => d.id == p.deviceModelId,
      orElse: () => deviceModels.first,
    );
    return m.name;
  }

  IconData _categoryIcon(DeviceCategory c) {
    switch (c) {
      case DeviceCategory.phone:
        return Icons.smartphone;
      case DeviceCategory.tablet:
        return Icons.tablet_mac;
      case DeviceCategory.desktop:
        return Icons.desktop_windows;
      case DeviceCategory.none:
        return Icons.crop_square;
    }
  }

  Widget _miniPreview(Project p) {
    if (p.kind == ProjectKind.element) {
      return SizedBox(
        width: 46,
        height: 46,
        child: Icon(
          Icons.widgets_outlined,
          size: 34,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
        ),
      );
    }

    final aspect = p.aspect;
    const maxSide = 46.0;
    final w = aspect >= 1 ? maxSide : maxSide * aspect;
    final h = aspect >= 1 ? maxSide / aspect : maxSide;

    Color color;
    switch (p.bgColor) {
      case BgColor.white:
        color = Colors.white;
        break;
      case BgColor.black:
        color = Colors.black;
        break;
      case BgColor.custom:
        color = Color(p.customColor);
        break;
      case BgColor.transparent:
        color = Colors.transparent;
        break;
    }

    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
        ),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    final theme = Theme.of(context);
    return Material(
      color: theme.cardColor,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(icon, size: 24),
        ),
      ),
    );
  }
}

class _CreateProjectSheet extends StatefulWidget {
  final String lang;
  const _CreateProjectSheet({required this.lang});

  @override
  State<_CreateProjectSheet> createState() => _CreateProjectSheetState();
}

class _CreateProjectSheetState extends State<_CreateProjectSheet> {
  final _nameCtrl = TextEditingController();
  int _orientationWidth = 1080;
  int _orientationHeight = 1920;
  BgColor _bg = BgColor.white;
  int _customColor = 0xFF3DDC84;
  ProjectKind _kind = ProjectKind.project;
  ExportFormat _format = ExportFormat.png;

  static const List<Map<String, int>> _presets = [
    {'w': 16, 'h': 9},
    {'w': 9, 'h': 16},
    {'w': 4, 'h': 5},
    {'w': 1, 'h': 1},
    {'w': 4, 'h': 3},
  ];

  static const _t = {
    'ru': {
      'new_project': 'Новый проект',
      'new_element': 'Новый элемент',
      'name': 'Название',
      'orientation': 'Ориентация',
      'device': 'Устройство',
      'bg': 'Фон',
      'white': 'Белый',
      'black': 'Чёрный',
      'custom': 'Свой',
      'transparent': 'Прозрачный',
      'cancel': 'Отмена',
      'create': 'Создать',
      'custom_size': 'Свой размер',
      'project_kind': 'Проект',
      'element_kind': 'Элемент',
      'format': 'Формат',
      'in_dev': 'В разработке',
    },
    'en': {
      'new_project': 'New project',
      'new_element': 'New element',
      'name': 'Name',
      'orientation': 'Orientation',
      'device': 'Device',
      'bg': 'Background',
      'white': 'White',
      'black': 'Black',
      'custom': 'Custom',
      'transparent': 'Transparent',
      'cancel': 'Cancel',
      'create': 'Create',
      'custom_size': 'Custom size',
      'project_kind': 'Project',
      'element_kind': 'Element',
      'format': 'Format',
      'in_dev': 'Coming soon',
    },
  };

  String tr(String key) => _t[widget.lang]?[key] ?? key;

  @override
  void initState() {
    super.initState();
    _initRootFolder();
  }

  Future<void> _initRootFolder() async {
    try {
      final root = await _defaultRootPath();
      await Directory('$root/project').create(recursive: true);
      await Directory('$root/elements').create(recursive: true);
    } catch (_) {}
  }

  Future<String> _defaultRootPath() async {
    if (Platform.isAndroid) {
      final base = Directory('/storage/emulated/0/eiaproject');
      try {
        if (!await base.exists()) await base.create(recursive: true);
        return base.path;
      } catch (_) {
        final ext = await getExternalStorageDirectory();
        if (ext != null) return '${ext.path}/eiaproject';
      }
    }
    final docs = await getApplicationDocumentsDirectory();
    return '${docs.path}/eiaproject';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCustomColor() async {
    Color picked = Color(_customColor);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: picked,
            onColorChanged: (c) => picked = c,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (ok == true) {
      setState(() {
        _customColor = picked.toARGB32();
        _bg = BgColor.custom;
      });
    }
  }

  Future<void> _pickCustomOrientation() async {
    final wCtrl = TextEditingController(text: _orientationWidth.toString());
    final hCtrl = TextEditingController(text: _orientationHeight.toString());
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('custom_size')),
        content: Row(
          children: [
            Expanded(
              child: TextField(
                controller: wCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'W'),
              ),
            ),
            const SizedBox(width: 8),
            const Text('×'),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: hCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'H'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final w = int.tryParse(wCtrl.text.trim());
    final h = int.tryParse(hCtrl.text.trim());
    if (w == null || h == null || w <= 0 || h <= 0) return;
    setState(() {
      _orientationWidth = w;
      _orientationHeight = h;
    });
  }

  void _create() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(
      context,
      Project(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        createdAt: DateTime.now(),
        kind: _kind,
        orientationWidth: _orientationWidth,
        orientationHeight: _orientationHeight,
        category: DeviceCategory.none,
        deviceModelId: null,
        bgColor: _bg,
        customColor: _customColor,
        format: _format,
        showFrame: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final isProject = _kind == ProjectKind.project;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _kindButton(
                    label: tr('project_kind'),
                    icon: Icons.folder_outlined,
                    selected: isProject,
                    onTap: () => setState(() => _kind = ProjectKind.project),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _kindButton(
                    label: tr('element_kind'),
                    icon: Icons.widgets_outlined,
                    selected: !isProject,
                    onTap: () => setState(() => _kind = ProjectKind.element),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SizeTransition(
                  sizeFactor: anim,
                  alignment: Alignment.topCenter,
                  child: child,
                ),
              ),
              child: Text(
                isProject ? tr('new_project') : tr('new_element'),
                key: ValueKey(isProject),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameCtrl,
              autofocus: false,
              decoration: InputDecoration(
                hintText: tr('name'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: isProject ? 1 : 0,
                child: isProject
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          Text(tr('orientation'),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (int i = 0; i < _presets.length; i++) ...[
                                  _orientationCard(
                                    w: _presets[i]['w']!,
                                    h: _presets[i]['h']!,
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                _customOrientationCard(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(tr('device'),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Container(
                            height: 96,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              tr('in_dev'),
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 20),
            Text(tr('bg'),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(
              children: [
                _colorSwatch(
                  color: Colors.white,
                  label: tr('white'),
                  selected: _bg == BgColor.white,
                  onTap: () => setState(() => _bg = BgColor.white),
                ),
                const SizedBox(width: 10),
                _colorSwatch(
                  color: Colors.black,
                  label: tr('black'),
                  selected: _bg == BgColor.black,
                  onTap: () => setState(() => _bg = BgColor.black),
                ),
                const SizedBox(width: 10),
                _colorSwatch(
                  color: Color(_customColor),
                  label: tr('custom'),
                  selected: _bg == BgColor.custom,
                  onTap: _pickCustomColor,
                ),
                const SizedBox(width: 10),
                _colorSwatch(
                  color: Colors.transparent,
                  label: tr('transparent'),
                  selected: _bg == BgColor.transparent,
                  onTap: () => setState(() => _bg = BgColor.transparent),
                  isTransparent: true,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(tr('format'),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final f in ExportFormat.values) ...[
                    _formatCard(f),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _create,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF3DDC84),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(tr('create')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _formatCard(ExportFormat f) {
    final theme = Theme.of(context);
    final selected = _format == f;
    final label = f.name.toUpperCase();
    final icon = switch (f) {
      ExportFormat.png => Icons.image_outlined,
      ExportFormat.jpg => Icons.photo_outlined,
      ExportFormat.webp => Icons.web_outlined,
      ExportFormat.pdf => Icons.picture_as_pdf_outlined,
      ExportFormat.svg => Icons.code_outlined,
    };
    return InkWell(
      onTap: () => setState(() => _format = f),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 78,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.15)
              : theme.scaffoldBackgroundColor,
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.2),
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 26),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _kindButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.2)
              : theme.scaffoldBackgroundColor,
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.2),
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _orientationCard({required int w, required int h}) {
    final theme = Theme.of(context);
    const boxSize = 44.0;
    final ratio = w / h;
    final sw = ratio >= 1 ? boxSize : boxSize * ratio;
    final sh = ratio >= 1 ? boxSize / ratio : boxSize;
    final selected = _orientationWidth == w * 100 &&
        _orientationHeight == h * 100;

    return InkWell(
      onTap: () => setState(() {
        _orientationWidth = w * 100;
        _orientationHeight = h * 100;
      }),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 78,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.15)
              : theme.scaffoldBackgroundColor,
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.2),
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: boxSize,
              child: Center(
                child: Container(
                  width: sw,
                  height: sh,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.6),
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text('$w:$h', style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _customOrientationCard() {
    final theme = Theme.of(context);
    final isCustom = !_presets.any((p) =>
        _orientationWidth == p['w']! * 100 &&
        _orientationHeight == p['h']! * 100);

    return InkWell(
      onTap: _pickCustomOrientation,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 78,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isCustom
              ? theme.colorScheme.primary.withValues(alpha: 0.15)
              : theme.scaffoldBackgroundColor,
          border: Border.all(
            color: isCustom
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.2),
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              height: 44,
              child: Center(
                child: Icon(Icons.edit_outlined, size: 26),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isCustom
                  ? '$_orientationWidth×$_orientationHeight'
                  : 'Custom',
              style: const TextStyle(fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _colorSwatch({
    required Color color,
    required String label,
    required bool selected,
    required VoidCallback onTap,
    bool isTransparent = false,
  }) {
    final theme = Theme.of(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.2),
              width: selected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isTransparent ? null : color,
                  border: Border.all(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: isTransparent
                    ? CustomPaint(painter: _CheckerPainter())
                    : null,
              ),
              const SizedBox(height: 4),
              Text(label,
                  style: const TextStyle(fontSize: 11),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cell = 6.0;
    final light = Paint()..color = Colors.white;
    final dark = Paint()..color = Colors.grey.shade400;
    for (double y = 0; y < size.height; y += cell) {
      for (double x = 0; x < size.width; x += cell) {
        final isDark = ((x / cell).floor() + (y / cell).floor()) % 2 == 0;
        canvas.drawRect(
          Rect.fromLTWH(x, y, cell, cell),
          isDark ? dark : light,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}