import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/l10n.dart';
import '../core/widgets/checkerboard.dart';
import '../core/widgets/scroll.dart';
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

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String tr(String key) => L10n.tr(widget.lang, key);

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
    _openEditor(result);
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

  /// Возвращаем обновлённый проект из редактора и сохраняем его.
  Future<void> _openEditor(Project p) async {
    EditorScreen.onSave = (updated) {
      final i = projects.indexWhere((x) => x.id == updated.id);
      if (i >= 0) {
        setState(() => projects[i] = updated);
        _saveProjects();
      }
    };
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EditorScreen(project: p, lang: widget.lang),
      ),
    );
    EditorScreen.onSave = null;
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


  // ---------------------------------------------------------------- Side menu

  void _openInfoScreen(_InfoPage page) {
    Navigator.of(context).pop(); // закрываем drawer
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _InfoScreen(page: page, lang: widget.lang),
      ),
    );
  }

  Widget _drawer() {
    final theme = Theme.of(context);
    return Drawer(
      backgroundColor: theme.colorScheme.surface,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            // Заголовок.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                children: [
                  const Icon(Icons.design_services, size: 26),
                  const SizedBox(width: 10),
                  Text(
                    tr('settings'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            // Панель-заголовок с названием приложения.
            _drawerGroup(
              children: [
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Color(0xFF3DDC84),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'E',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: const Text(
                    'EiaDesign',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'v1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ],
            ),
            // Под ним — «Все настройки».
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.settings_outlined),
                label: Text(tr('all_settings')),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: () => _openInfoScreen(_InfoPage.allSettings),
              ),
            ),
            _drawerGroup(
              children: [
                _drawerTile(
                  icon: Icons.system_update_alt,
                  title: tr('updates'),
                  subtitle: tr('updates_desc'),
                  onTap: () => _openInfoScreen(_InfoPage.updates),
                ),
              ],
            ),
            _drawerGroup(
              children: [
                _drawerTile(
                  icon: Icons.language,
                  title: tr('language'),
                  trailing: Text(widget.lang.toUpperCase()),
                  onTap: widget.onToggleLang,
                ),
                _drawerTile(
                  icon: Icons.help_outline,
                  title: tr('help'),
                  onTap: () => _openInfoScreen(_InfoPage.help),
                ),
                _drawerTile(
                  icon: Icons.info_outline,
                  title: tr('about'),
                  onTap: () => _openInfoScreen(_InfoPage.about),
                ),
              ],
            ),
            _drawerGroup(
              children: [
                _drawerTile(
                  icon: Icons.bug_report_outlined,
                  title: tr('report_issue'),
                  onTap: () => _openInfoScreen(_InfoPage.report),
                ),
                _drawerTile(
                  icon: Icons.lightbulb_outline,
                  title: tr('suggest_feature'),
                  onTap: () => _openInfoScreen(_InfoPage.suggest),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _drawerGroup({required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: Material(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }

  Widget _drawerTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(title),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              style: const TextStyle(fontSize: 12),
            ),
      trailing: trailing,
      onTap: onTap,
    );
  }

  // ------------------------------------------------------------------ Build

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      key: _scaffoldKey,
      drawer: _drawer(),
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
              leading: IconButton(
                icon: const Icon(Icons.menu),
                tooltip: tr('settings'),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),
              title: Text(tr('app_title')),
              centerTitle: false,
            ),
      body: projects.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.dashboard_customize_outlined,
                    size: 56,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tr('empty'),
                    style: TextStyle(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            )
          : LayoutBuilder(
              builder: (ctx, cons) {
                final cols = cons.maxWidth >= 640 ? 3 : 2;
                final pad = 12.0;
                final cellW = (cons.maxWidth - pad * (cols + 1)) / cols;
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 120),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: cellW / (cellW * 1.25),
                  ),
                  itemCount: projects.length,
                  itemBuilder: (ctx, i) {
                    final p = projects[i];
                    final isSelected = _selected.contains(p.id);
                    return _projectTile(p, isSelected);
                  },
                );
              },
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _selectionMode ? null : _fabBar(),
    );
  }

  // ------------------------------------------------------------- Project card

  Widget _projectTile(Project p, bool isSelected) {
    final theme = Theme.of(context);
    final isProject = p.kind == ProjectKind.project;
    return GestureDetector(
      onLongPress: () => _enterSelection(p.id),
      onTap: () => _selectionMode ? _toggleSelection(p.id) : _openEditor(p),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.12)
              : theme.cardColor,
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.08),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                Container(
                  height: 110,
                  alignment: Alignment.center,
                  color: theme.scaffoldBackgroundColor,
                  child: _previewLarge(p),
                ),
                if (_selectionMode)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Icon(
                      isSelected
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                if (!_selectionMode)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, size: 20),
                      tooltip: tr('more_title'),
                      onSelected: (v) {
                        if (v == 'delete') {
                          _selected.add(p.id);
                          _deleteSelected();
                        } else if (v == 'open') {
                          _openEditor(p);
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'open',
                          child: Text(tr('settings')),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(tr('delete')),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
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
                            fontSize: 14,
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
                        ? '${p.orientationWidth}×${p.orientationHeight} · ${p.format.name.toUpperCase()}'
                        : '${_formatSize(p)} · ${p.format.name.toUpperCase()}',
                    style: TextStyle(
                      fontSize: 11,
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.55),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDate(p.createdAt),
                    style: TextStyle(
                      fontSize: 11,
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.45),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _previewLarge(Project p) {
    if (p.kind == ProjectKind.element) {
      return Icon(
        Icons.widgets_outlined,
        size: 46,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
      );
    }
    final aspect = p.aspect;
    const maxH = 84.0;
    const maxW = 110.0;
    var h = maxH;
    var w = h * aspect;
    if (w > maxW) {
      w = maxW;
      h = w / aspect;
    }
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
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.25),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: p.bgColor == BgColor.transparent
            ? const Checkerboard(cell: 6)
            : ColoredBox(color: color),
      ),
    );
  }

  // ----------------------------------------------------------- Bottom buttons

  Widget _fabBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _pillButton(
          icon: Icons.play_circle_outline,
          label: tr('tutorials'),
          onTap: () => _openInfoScreen(_InfoPage.tutorials),
        ),
        FloatingActionButton(
          onPressed: _addProject,
          backgroundColor: const Color(0xFF3DDC84),
          foregroundColor: Colors.black,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, size: 32),
        ),
        _pillButton(
          icon: Icons.auto_awesome_mosaic_outlined,
          label: tr('templates'),
          onTap: () => _openInfoScreen(_InfoPage.templates),
        ),
      ],
    );
  }

  Widget _pillButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: Theme.of(context).cardColor,
        shape: const StadiumBorder(),
        elevation: 2,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 6),
                Text(label, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================== Create sheet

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
  final _presetsCtrl = ScrollController();
  final _formatsCtrl = ScrollController();

  static const List<Map<String, int>> _presets = [
    {'w': 16, 'h': 9},
    {'w': 9, 'h': 16},
    {'w': 4, 'h': 5},
    {'w': 1, 'h': 1},
    {'w': 4, 'h': 3},
  ];

  String tr(String key) => L10n.tr(widget.lang, key);

  @override
  void initState() {
    super.initState();
    _initRootFolder();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _presetsCtrl.dispose();
    _formatsCtrl.dispose();
    super.dispose();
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
            _kindToggle(isProject),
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
                          HorizontalWheelScroll(
                            controller: _presetsCtrl,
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
                              color: theme.cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.12),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.devices_other,
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.4),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  tr('in_dev'),
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.6),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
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
            HorizontalWheelScroll(
              controller: _formatsCtrl,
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

  /// Сегментированная панель «Проект / Элемент» с «переезжающим» выделением.
  Widget _kindToggle(bool isProject) {
    final theme = Theme.of(context);
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.12),
        ),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment:
                isProject ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: theme.colorScheme.primary),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _kindSegment(
                  label: tr('project_kind'),
                  icon: Icons.folder_outlined,
                  selected: isProject,
                  onTap: () => setState(() => _kind = ProjectKind.project),
                ),
              ),
              Expanded(
                child: _kindSegment(
                  label: tr('element_kind'),
                  icon: Icons.widgets_outlined,
                  selected: !isProject,
                  onTap: () => setState(() => _kind = ProjectKind.element),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kindSegment({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 17),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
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
                    ? const ClipRRect(
                        borderRadius: BorderRadius.all(Radius.circular(5)),
                        child: Checkerboard(cell: 5),
                      )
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

// ============================================================== Info screens

enum _InfoPage {
  tutorials,
  templates,
  report,
  suggest,
  help,
  about,
  allSettings,
  updates,
}

class _InfoScreen extends StatelessWidget {
  final _InfoPage page;
  final String lang;
  const _InfoScreen({required this.page, required this.lang});

  String tr(String key) => L10n.tr(lang, key);

  String get _title {
    switch (page) {
      case _InfoPage.tutorials:
        return tr('tutorials');
      case _InfoPage.templates:
        return tr('templates');
      case _InfoPage.report:
        return tr('report_issue');
      case _InfoPage.suggest:
        return tr('suggest_feature');
      case _InfoPage.help:
        return tr('help');
      case _InfoPage.about:
        return tr('about');
      case _InfoPage.allSettings:
        return tr('all_settings');
      case _InfoPage.updates:
        return tr('updates');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: switch (page) {
        _InfoPage.tutorials => _emptyState(
            Icons.play_circle_outline,
            tr('no_tutorials'),
          ),
        _InfoPage.templates => _emptyState(
            Icons.auto_awesome_mosaic_outlined,
            tr('no_templates'),
          ),
        _InfoPage.help => Padding(
            padding: const EdgeInsets.all(20),
            child: Text(tr('help_text'),
                style: const TextStyle(fontSize: 15, height: 1.6)),
          ),
        _InfoPage.about => Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3DDC84),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'E',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Text(
                      'EiaDesign',
                      style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(tr('app_desc')),
                const SizedBox(height: 8),
                Text('${tr('version')}: 1.0.0'),
              ],
            ),
          ),
        _InfoPage.report || _InfoPage.suggest => _MessageForm(
            hint: tr('issue_hint'),
            sendLabel: tr('save'),
            subject:
                '${tr('mail_subject')}: ${page == _InfoPage.report ? tr('report_issue') : tr('suggest_feature')}',
            onSent: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(tr('save'))),
              );
              Navigator.pop(context);
            },
          ),
        _InfoPage.allSettings => _AllSettings(lang: lang),
        _InfoPage.updates => Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: Color(0xFF3DDC84)),
                    const SizedBox(width: 8),
                    Text(tr('updates'),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(tr('updates_desc')),
                const SizedBox(height: 16),
                Text('${tr('version')}: 1.0.0',
                    style: TextStyle(
                        color: Colors.grey.withValues(alpha: 0.8))),
              ],
            ),
          ),
      },
    );
  }

  Widget _emptyState(IconData icon, String text) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: Colors.grey.withValues(alpha: 0.6)),
          const SizedBox(height: 12),
          Text(text, style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 4),
          Text(tr('coming_soon'),
              style: TextStyle(color: Colors.grey.withValues(alpha: 0.7))),
        ],
      ),
    );
  }
}

class _AllSettings extends StatelessWidget {
  final String lang;
  const _AllSettings({required this.lang});

  String tr(String key) => L10n.tr(lang, key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SharedPreferences>(
      future: SharedPreferences.getInstance(),
      builder: (context, snap) {
        final prefs = snap.data;
        final isDark = prefs?.getBool('isDark') ?? true;
        final currentLang = prefs?.getString('lang') ?? lang;
        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: Text(tr('dark_theme')),
              value: isDark,
              onChanged: (v) => prefs?.setBool('isDark', v),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(tr('language')),
              trailing: Text(
                currentLang.toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () => prefs?.setString(
                'lang',
                currentLang == 'ru' ? 'en' : 'ru',
              ),
            ),
            const Divider(height: 24),
            ListTile(
              leading: const Icon(Icons.system_update_alt),
              title: Text(tr('updates')),
              subtitle: Text(tr('updates_desc')),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(tr('version')),
              trailing: const Text('1.0.0'),
            ),
          ],
        );
      },
    );
  }
}

class _MessageForm extends StatefulWidget {
  final String hint;
  final String sendLabel;
  final String subject;
  final VoidCallback onSent;
  const _MessageForm({
    required this.hint,
    required this.sendLabel,
    required this.subject,
    required this.onSent,
  });

  @override
  State<_MessageForm> createState() => _MessageFormState();
}

class _MessageFormState extends State<_MessageForm> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _ctrl,
            maxLines: 8,
            decoration: InputDecoration(
              hintText: widget.hint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                if (_ctrl.text.trim().isEmpty) return;
                widget.onSent();
              },
              child: Text(widget.sendLabel),
            ),
          ),
        ],
      ),
    );
  }
}
