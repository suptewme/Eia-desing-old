part of 'editor_screen.dart';

/// Часть редактора: панели, настройки и параметры слоёв.
///
/// Вынесено из editor_screen.dart, чтобы класс состояния не разрастался.
// ignore_for_file: invalid_use_of_protected_member

extension _EditorPanels on _EditorScreenState {
  void _toggleGrid() => setState(() => _gridOn = !_gridOn);
  void _setGridSize(double v) => setState(() => _gridSize = v);
  void _backupPage() => _settingsBackup = _page.snapshot();

  /// Возвращает изменённый проект в главное меню (оно сохранит его в prefs).
  void _closeWithResult() {
    EditorScreen.onSave?.call(_buildProject());
    Navigator.pop(context);
  }

  Project _buildProject() {
    final w = widget.project;
    final p = _pages.isNotEmpty ? _pages[_currentPageIndex] : _page;
    return Project(
      id: w.id,
      name: p.name,
      createdAt: w.createdAt,
      kind: w.kind,
      orientationWidth: p.width,
      orientationHeight: p.height,
      category: w.category,
      deviceModelId: w.deviceModelId,
      bgColor: p.gradientOn ? w.bgColor : p.bg,
      customColor: p.customColor,
      format: _format,
      showFrame: p.frameOn,
    );
  }

  Future<Color?> _pickColor(Color initial) async {
    Color picked = initial;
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
              child: Text(tr('cancel'))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('OK')),
        ],
      ),
    );
    return ok == true ? picked : null;
  }

  Future<void> _pickBgCustom() async {
    final c = await _pickColor(_bgColorOf(_page) == Colors.transparent
        ? Colors.white
        : _bgColorOf(_page));
    if (c != null) {
      setState(() {
        _page.customColor = c.toARGB32();
        _page.bg = BgColor.custom;
        _page.gradientOn = false;
      });
    }
  }

  Future<void> _pickFrameColor() async {
    final c = await _pickColor(_page.frameColor);
    if (c != null) setState(() => _page.frameColor = c);
  }

  Future<void> _pickFrameBorderColor() async {
    final c = await _pickColor(_page.frameBorderColor);
    if (c != null) setState(() => _page.frameBorderColor = c);
  }

  Future<void> _resetSettings() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('reset_confirm')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(tr('cancel'))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(tr('reset'))),
        ],
      ),
    );
    if (ok != true) return;
    setState(() {
      _page.bg = BgColor.white;
      _page.customColor = 0xFFFFFFFF;
      _page.corner = 0;
      _page.frameOn = false;
      _page.frameThickness = 2;
      _page.frameColor = Colors.black;
      _page.frameOpacity = 1.0;
      _page.gradientOn = false;
      _format = ExportFormat.png;
    });
  }

  void _openSettings() {
    _backupPage();
    setState(() {
      _settingsOpen = true;
      _settingsTab = 'main';
      _layersOpen = false;
      _orientOpen = false;
      _listOpen = false;
      _sidePanel = 'none';
    });
  }

  void _saveSettings() {
    final backup = _settingsBackup;
    if (backup != null) {
      final current = _page.snapshot();
      _page.restore(backup);
      _pushUndo(_RestorePageAction(current));
      _page.restore(current);
    }
    _settingsBackup = null;
    setState(() => _settingsOpen = false);
  }

  void _cancelSettings() {
    final backup = _settingsBackup;
    if (backup != null) setState(() => _page.restore(backup));
    _settingsBackup = null;
    setState(() => _settingsOpen = false);
  }

  Future<void> _addOrientation() async {
    final result = await showModalBottomSheet<_OrientationPage>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _OrientationSheet(
        lang: widget.lang,
        lastBg: _page.bg,
        lastCustom: _page.customColor,
      ),
    );
    if (result == null) return;
    setState(() {
      _pages.add(result);
      _currentPageIndex = _pages.length - 1;
    });
  }

  void _deleteOrientation(int index) {
    if (_pages.length <= 1) return;
    if (index < 0 || index >= _pages.length) return;
    setState(() {
      _pages.removeAt(index);
      if (_currentPageIndex >= _pages.length) {
        _currentPageIndex = _pages.length - 1;
      }
    });
  }

  void _duplicateOrientation(int index) {
    if (index < 0 || index >= _pages.length) return;
    final src = _pages[index];
    final copy = _OrientationPage(
      id: 'page_${DateTime.now().microsecondsSinceEpoch}',
      name: '${src.name} copy',
      width: src.width,
      height: src.height,
      bg: src.bg,
      customColor: src.customColor,
      corner: src.corner,
      frameOn: src.frameOn,
      frameThickness: src.frameThickness,
      frameColor: src.frameColor,
      frameOpacity: src.frameOpacity,
      flipH: src.flipH,
      flipV: src.flipV,
      frameBorderMode: src.frameBorderMode,
      frameBorderThickness: src.frameBorderThickness,
      frameBorderOpacity: src.frameBorderOpacity,
      frameBorderCorner: src.frameBorderCorner,
      frameBorderColor: src.frameBorderColor,
      gradientOn: src.gradientOn,
      gradientType: src.gradientType,
      gradientAngle: src.gradientAngle,
      gradientCenterX: src.gradientCenterX,
      gradientCenterY: src.gradientCenterY,
      gradientStops: src.gradientStops.map((s) => s.copy()).toList(),
      warmth: src.warmth,
      tint: src.tint,
      tintGreen: src.tintGreen,
      satRed: src.satRed,
      satGreen: src.satGreen,
      satBlue: src.satBlue,
      satMaster: src.satMaster,
      hue: src.hue,
      hueShadows: src.hueShadows,
      hueHighlights: src.hueHighlights,
      vibrance: src.vibrance,
      vibranceSkin: src.vibranceSkin,
      grainAmount: src.grainAmount,
      grainSize: src.grainSize,
      grainContrast: src.grainContrast,
      chromaAmount: src.chromaAmount,
      chromaAngle: src.chromaAngle,
      chromaRadius: src.chromaRadius,
      chromaRadial: src.chromaRadial,
      vignetteAmount: src.vignetteAmount,
      vignetteRadius: src.vignetteRadius,
      vignetteSoftness: src.vignetteSoftness,
      vignetteRoundness: src.vignetteRoundness,
      vignetteX: src.vignetteX,
      vignetteY: src.vignetteY,
      vignetteCenter: src.vignetteCenter,
      vignetteColor: src.vignetteColor,
      vignetteShape: src.vignetteShape,
      sharpnessAmount: src.sharpnessAmount,
      sharpnessRadius: src.sharpnessRadius,
      sharpnessThreshold: src.sharpnessThreshold,
      selectiveHue: src.selectiveHue,
      selectiveRange: src.selectiveRange,
      selectiveAmount: src.selectiveAmount,
      selectiveFeather: src.selectiveFeather,
      cMasterS: src.cMasterS,
      cMasterM: src.cMasterM,
      cMasterH: src.cMasterH,
      cRedS: src.cRedS,
      cRedM: src.cRedM,
      cRedH: src.cRedH,
      cGreenS: src.cGreenS,
      cGreenM: src.cGreenM,
      cGreenH: src.cGreenH,
      cBlueS: src.cBlueS,
      cBlueM: src.cBlueM,
      cBlueH: src.cBlueH,
      inverted: src.inverted,
    );
    setState(() {
      _pages.insert(index + 1, copy);
      _currentPageIndex = index + 1;
    });
  }

  Future<void> _renameOrientation(int index) async {
    if (index < 0 || index >= _pages.length) return;
    final ctrl = TextEditingController(text: _pages[index].name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('rename')),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(tr('cancel'))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: const Text('OK')),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    setState(() => _pages[index].name = name);
  }

  void _toggleShapePanel() {
    setState(() => _sidePanel = _sidePanel == 'shapes' ? 'none' : 'shapes');
  }

  void _toggleMediaPanel() async {
    final next = _sidePanel == 'media' ? 'none' : 'media';
    setState(() => _sidePanel = next);
    if (next == 'media') {
      await _loadMedia();
    }
  }

  Future<void> _loadMedia() async {
    if (!_EditorScreenState._mediaSupported) {
      setState(() {
        _mediaLoading = false;
        _mediaPermissionDenied = false;
        _mediaUnsupported = true;
        _mediaAssets = [];
      });
      return;
    }
    setState(() {
      _mediaLoading = true;
      _mediaPermissionDenied = false;
      _mediaUnsupported = false;
      _mediaAssets = [];
    });
    try {
      final permission = await PhotoManager.requestPermissionExtend(
        requestOption: const PermissionRequestOption(
          androidPermission: AndroidPermission(
            type: RequestType.image,
            mediaLocation: false,
          ),
        ),
      );
      if (!permission.hasAccess &&
          !permission.isAuth &&
          !permission.isLimited) {
        if (!mounted) return;
        setState(() {
          _mediaLoading = false;
          _mediaPermissionDenied = true;
        });
        return;
      }
      final albums = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        onlyAll: true,
      );
      if (albums.isEmpty) {
        if (!mounted) return;
        setState(() => _mediaLoading = false);
        return;
      }
      final assets = await albums.first.getAssetListPaged(page: 0, size: 800);
      if (!mounted) return;
      setState(() {
        _mediaAssets = assets;
        _mediaLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _mediaLoading = false;
        _mediaPermissionDenied = true;
      });
    }
  }



  /// Верхняя открытая панель (настройки / слои / ориентация).
  Widget _topPanel() {

  return _settingsOpen
      ? _settingsPanel()
      : _layersOpen
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [_layersBar(), _layersActions()],
            )
          : _orientOpen
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [_orientBar(), _orientActions()],
                )
              : const SizedBox(width: double.infinity);
  }
}
