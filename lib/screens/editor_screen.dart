import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:photo_manager/photo_manager.dart';

import '../core/canvas/borders.dart';
import '../core/widgets/checkerboard.dart';
import '../core/widgets/scroll.dart';
import '../models/project.dart';

class _Layer {
  final String id;
  String name;
  bool visible;
  int zMode;
  String type;
  double offsetX, offsetY;
  double frameThickness;
  double frameOpacity;
  double frameCorner;
  Color frameColor;
  int borderMode;
  double borderThickness, borderOpacity, borderCorner;
  Color borderColor;

  _Layer({
    required this.id,
    required this.name,
    this.visible = true,
    this.zMode = 1,
    this.type = 'main',
    this.offsetX = 0,
    this.offsetY = 0,
    this.frameThickness = 6,
    this.frameOpacity = 1.0,
    this.frameCorner = 20,
    this.frameColor = Colors.white,
    this.borderMode = 0,
    this.borderThickness = 4,
    this.borderOpacity = 1.0,
    this.borderCorner = 0,
    this.borderColor = Colors.black,
  });

  _Layer copy(String newId, String newName) => _Layer(
        id: newId,
        name: newName,
        visible: visible,
        zMode: zMode,
        type: type,
        offsetX: offsetX,
        offsetY: offsetY,
        frameThickness: frameThickness,
        frameOpacity: frameOpacity,
        frameCorner: frameCorner,
        frameColor: frameColor,
        borderMode: borderMode,
        borderThickness: borderThickness,
        borderOpacity: borderOpacity,
        borderCorner: borderCorner,
        borderColor: borderColor,
      );
}

class _GradStop {
  double pos;
  Color color;
  _GradStop(this.pos, this.color);
  _GradStop copy() => _GradStop(pos, color);
}

enum _CtrlKind { slider, segmented, chips }

class _EffectControl {
  final _CtrlKind kind;
  final String label;
  final double? value;
  final double? min;
  final double? max;
  final ValueChanged<double>? onChanged;
  final List<String>? options;
  final int? selectedIndex;
  final ValueChanged<int>? onSelected;

  _EffectControl.slider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  })  : kind = _CtrlKind.slider,
        options = null,
        selectedIndex = null,
        onSelected = null;

  _EffectControl.segmented({
    required this.label,
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
  })  : kind = _CtrlKind.segmented,
        value = null,
        min = null,
        max = null,
        onChanged = null;

  _EffectControl.chips({
    required this.label,
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
  })  : kind = _CtrlKind.chips,
        value = null,
        min = null,
        max = null,
        onChanged = null;
}

class _EffectGroup {
  final IconData icon;
  final String title;
  final String description;
  final List<_EffectControl> Function() controls;
  final List<Map<String, double>> Function()? presets;
  _EffectGroup({
    required this.icon,
    required this.title,
    required this.description,
    required this.controls,
    this.presets,
  });
}

class _PageSnapshot {
  final int width, height;
  final BgColor bg;
  final int customColor;
  final double corner;
  final bool frameOn;
  final double frameThickness;
  final Color frameColor;
  final double frameOpacity;
  final bool flipH, flipV;
  final int frameBorderMode;
  final double frameBorderThickness, frameBorderOpacity, frameBorderCorner;
  final Color frameBorderColor;
  final bool gradientOn;
  final int gradientType;
  final double gradientAngle, gradientCenterX, gradientCenterY;
  final List<_GradStop> gradientStops;
  final double warmth, tint, tintGreen;
  final double satRed, satGreen, satBlue, satMaster;
  final double hue, hueShadows, hueHighlights;
  final double vibrance, vibranceSkin;
  final double grainAmount, grainSize, grainContrast;
  final double chromaAmount, chromaAngle, chromaRadius;
  final bool chromaRadial;
  final double vignetteAmount,
      vignetteRadius,
      vignetteSoftness,
      vignetteRoundness,
      vignetteX,
      vignetteY,
      vignetteCenter;
  final int vignetteColor;
  final int vignetteShape;
  final double sharpnessAmount, sharpnessRadius, sharpnessThreshold;
  final double selectiveHue,
      selectiveRange,
      selectiveAmount,
      selectiveFeather;
  final double cMasterS, cMasterM, cMasterH;
  final double cRedS, cRedM, cRedH;
  final double cGreenS, cGreenM, cGreenH;
  final double cBlueS, cBlueM, cBlueH;
  final bool inverted;

  _PageSnapshot({
    required this.width,
    required this.height,
    required this.bg,
    required this.customColor,
    required this.corner,
    required this.frameOn,
    required this.frameThickness,
    required this.frameColor,
    required this.frameOpacity,
    required this.flipH,
    required this.flipV,
    required this.frameBorderMode,
    required this.frameBorderThickness,
    required this.frameBorderOpacity,
    required this.frameBorderCorner,
    required this.frameBorderColor,
    required this.gradientOn,
    required this.gradientType,
    required this.gradientAngle,
    required this.gradientCenterX,
    required this.gradientCenterY,
    required this.gradientStops,
    required this.warmth,
    required this.tint,
    required this.tintGreen,
    required this.satRed,
    required this.satGreen,
    required this.satBlue,
    required this.satMaster,
    required this.hue,
    required this.hueShadows,
    required this.hueHighlights,
    required this.vibrance,
    required this.vibranceSkin,
    required this.grainAmount,
    required this.grainSize,
    required this.grainContrast,
    required this.chromaAmount,
    required this.chromaAngle,
    required this.chromaRadius,
    required this.chromaRadial,
    required this.vignetteAmount,
    required this.vignetteRadius,
    required this.vignetteSoftness,
    required this.vignetteRoundness,
    required this.vignetteX,
    required this.vignetteY,
    required this.vignetteCenter,
    required this.vignetteColor,
    required this.vignetteShape,
    required this.sharpnessAmount,
    required this.sharpnessRadius,
    required this.sharpnessThreshold,
    required this.selectiveHue,
    required this.selectiveRange,
    required this.selectiveAmount,
    required this.selectiveFeather,
    required this.cMasterS,
    required this.cMasterM,
    required this.cMasterH,
    required this.cRedS,
    required this.cRedM,
    required this.cRedH,
    required this.cGreenS,
    required this.cGreenM,
    required this.cGreenH,
    required this.cBlueS,
    required this.cBlueM,
    required this.cBlueH,
    required this.inverted,
  });
}

class _OrientationPage {
  final String id;
  String name;
  int width, height;
  BgColor bg;
  int customColor;
  double corner;
  bool frameOn;
  double frameThickness;
  Color frameColor;
  double frameOpacity;
  bool flipH, flipV;
  int frameBorderMode;
  double frameBorderThickness, frameBorderOpacity, frameBorderCorner;
  Color frameBorderColor;
  bool gradientOn;
  int gradientType;
  double gradientAngle, gradientCenterX, gradientCenterY;
  List<_GradStop> gradientStops;

  double warmth, tint, tintGreen;
  double satRed, satGreen, satBlue, satMaster;
  double hue, hueShadows, hueHighlights;
  double vibrance, vibranceSkin;
  double grainAmount, grainSize, grainContrast;
  double chromaAmount, chromaAngle, chromaRadius;
  bool chromaRadial;
  double vignetteAmount,
      vignetteRadius,
      vignetteSoftness,
      vignetteRoundness,
      vignetteX,
      vignetteY,
      vignetteCenter;
  int vignetteColor;
  int vignetteShape;
  double sharpnessAmount, sharpnessRadius, sharpnessThreshold;
  double selectiveHue, selectiveRange, selectiveAmount, selectiveFeather;
  double cMasterS, cMasterM, cMasterH;
  double cRedS, cRedM, cRedH;
  double cGreenS, cGreenM, cGreenH;
  double cBlueS, cBlueM, cBlueH;
  bool inverted;

  final List<_UndoAction> undoStack;
  final List<_UndoAction> redoStack;

  _OrientationPage({
    required this.id,
    required this.name,
    required this.width,
    required this.height,
    required this.bg,
    required this.customColor,
    this.corner = 0,
    this.frameOn = false,
    this.frameThickness = 2,
    this.frameColor = Colors.black,
    this.frameOpacity = 1.0,
    this.flipH = false,
    this.flipV = false,
    this.frameBorderMode = 0,
    this.frameBorderThickness = 4,
    this.frameBorderOpacity = 1.0,
    this.frameBorderCorner = 0,
    this.frameBorderColor = Colors.black,
    this.gradientOn = false,
    this.gradientType = 0,
    this.gradientAngle = 0,
    this.gradientCenterX = 0.5,
    this.gradientCenterY = 0.5,
    List<_GradStop>? gradientStops,
    this.warmth = 0,
    this.tint = 0,
    this.tintGreen = 0,
    this.satRed = 0,
    this.satGreen = 0,
    this.satBlue = 0,
    this.satMaster = 0,
    this.hue = 0,
    this.hueShadows = 0,
    this.hueHighlights = 0,
    this.vibrance = 0,
    this.vibranceSkin = 0,
    this.grainAmount = 0,
    this.grainSize = 2,
    this.grainContrast = 50,
    this.chromaAmount = 0,
    this.chromaAngle = 0,
    this.chromaRadius = 50,
    this.chromaRadial = true,
    this.vignetteAmount = 0,
    this.vignetteRadius = 50,
    this.vignetteSoftness = 50,
    this.vignetteRoundness = 0,
    this.vignetteX = 0,
    this.vignetteY = 0,
    this.vignetteCenter = 100,
    this.vignetteColor = 0xFF000000,
    this.vignetteShape = 0,
    this.sharpnessAmount = 0,
    this.sharpnessRadius = 2,
    this.sharpnessThreshold = 0,
    this.selectiveHue = 0,
    this.selectiveRange = 60,
    this.selectiveAmount = 0,
    this.selectiveFeather = 20,
    this.cMasterS = 0,
    this.cMasterM = 0,
    this.cMasterH = 0,
    this.cRedS = 0,
    this.cRedM = 0,
    this.cRedH = 0,
    this.cGreenS = 0,
    this.cGreenM = 0,
    this.cGreenH = 0,
    this.cBlueS = 0,
    this.cBlueM = 0,
    this.cBlueH = 0,
    this.inverted = false,
  })  : undoStack = [],
        redoStack = [],
        gradientStops = gradientStops ??
            [
              _GradStop(0, const Color(0xFF3DDC84)),
              _GradStop(1, const Color(0xFF10192B)),
            ];

  _PageSnapshot snapshot() => _PageSnapshot(
        width: width,
        height: height,
        bg: bg,
        customColor: customColor,
        corner: corner,
        frameOn: frameOn,
        frameThickness: frameThickness,
        frameColor: frameColor,
        frameOpacity: frameOpacity,
        flipH: flipH,
        flipV: flipV,
        frameBorderMode: frameBorderMode,
        frameBorderThickness: frameBorderThickness,
        frameBorderOpacity: frameBorderOpacity,
        frameBorderCorner: frameBorderCorner,
        frameBorderColor: frameBorderColor,
        gradientOn: gradientOn,
        gradientType: gradientType,
        gradientAngle: gradientAngle,
        gradientCenterX: gradientCenterX,
        gradientCenterY: gradientCenterY,
        gradientStops: gradientStops.map((s) => s.copy()).toList(),
        warmth: warmth,
        tint: tint,
        tintGreen: tintGreen,
        satRed: satRed,
        satGreen: satGreen,
        satBlue: satBlue,
        satMaster: satMaster,
        hue: hue,
        hueShadows: hueShadows,
        hueHighlights: hueHighlights,
        vibrance: vibrance,
        vibranceSkin: vibranceSkin,
        grainAmount: grainAmount,
        grainSize: grainSize,
        grainContrast: grainContrast,
        chromaAmount: chromaAmount,
        chromaAngle: chromaAngle,
        chromaRadius: chromaRadius,
        chromaRadial: chromaRadial,
        vignetteAmount: vignetteAmount,
        vignetteRadius: vignetteRadius,
        vignetteSoftness: vignetteSoftness,
        vignetteRoundness: vignetteRoundness,
        vignetteX: vignetteX,
        vignetteY: vignetteY,
        vignetteCenter: vignetteCenter,
        vignetteColor: vignetteColor,
        vignetteShape: vignetteShape,
        sharpnessAmount: sharpnessAmount,
        sharpnessRadius: sharpnessRadius,
        sharpnessThreshold: sharpnessThreshold,
        selectiveHue: selectiveHue,
        selectiveRange: selectiveRange,
        selectiveAmount: selectiveAmount,
        selectiveFeather: selectiveFeather,
        cMasterS: cMasterS,
        cMasterM: cMasterM,
        cMasterH: cMasterH,
        cRedS: cRedS,
        cRedM: cRedM,
        cRedH: cRedH,
        cGreenS: cGreenS,
        cGreenM: cGreenM,
        cGreenH: cGreenH,
        cBlueS: cBlueS,
        cBlueM: cBlueM,
        cBlueH: cBlueH,
        inverted: inverted,
      );

  void restore(_PageSnapshot s) {
    width = s.width;
    height = s.height;
    bg = s.bg;
    customColor = s.customColor;
    corner = s.corner;
    frameOn = s.frameOn;
    frameThickness = s.frameThickness;
    frameColor = s.frameColor;
    frameOpacity = s.frameOpacity;
    flipH = s.flipH;
    flipV = s.flipV;
    frameBorderMode = s.frameBorderMode;
    frameBorderThickness = s.frameBorderThickness;
    frameBorderOpacity = s.frameBorderOpacity;
    frameBorderCorner = s.frameBorderCorner;
    frameBorderColor = s.frameBorderColor;
    gradientOn = s.gradientOn;
    gradientType = s.gradientType;
    gradientAngle = s.gradientAngle;
    gradientCenterX = s.gradientCenterX;
    gradientCenterY = s.gradientCenterY;
    gradientStops = s.gradientStops.map((g) => g.copy()).toList();
    warmth = s.warmth;
    tint = s.tint;
    tintGreen = s.tintGreen;
    satRed = s.satRed;
    satGreen = s.satGreen;
    satBlue = s.satBlue;
    satMaster = s.satMaster;
    hue = s.hue;
    hueShadows = s.hueShadows;
    hueHighlights = s.hueHighlights;
    vibrance = s.vibrance;
    vibranceSkin = s.vibranceSkin;
    grainAmount = s.grainAmount;
    grainSize = s.grainSize;
    grainContrast = s.grainContrast;
    chromaAmount = s.chromaAmount;
    chromaAngle = s.chromaAngle;
    chromaRadius = s.chromaRadius;
    chromaRadial = s.chromaRadial;
    vignetteAmount = s.vignetteAmount;
    vignetteRadius = s.vignetteRadius;
    vignetteSoftness = s.vignetteSoftness;
    vignetteRoundness = s.vignetteRoundness;
    vignetteX = s.vignetteX;
    vignetteY = s.vignetteY;
    vignetteCenter = s.vignetteCenter;
    vignetteColor = s.vignetteColor;
    vignetteShape = s.vignetteShape;
    sharpnessAmount = s.sharpnessAmount;
    sharpnessRadius = s.sharpnessRadius;
    sharpnessThreshold = s.sharpnessThreshold;
    selectiveHue = s.selectiveHue;
    selectiveRange = s.selectiveRange;
    selectiveAmount = s.selectiveAmount;
    selectiveFeather = s.selectiveFeather;
    cMasterS = s.cMasterS;
    cMasterM = s.cMasterM;
    cMasterH = s.cMasterH;
    cRedS = s.cRedS;
    cRedM = s.cRedM;
    cRedH = s.cRedH;
    cGreenS = s.cGreenS;
    cGreenM = s.cGreenM;
    cGreenH = s.cGreenH;
    cBlueS = s.cBlueS;
    cBlueM = s.cBlueM;
    cBlueH = s.cBlueH;
    inverted = s.inverted;
  }

  double get aspect => height == 0 ? 1.0 : width / height;
}

const List<Map<String, String>> _androidPhones = [
  {'id': 'samsung_s20', 'name': 'Samsung Galaxy S20'},
  {'id': 'xiaomi_mi_11', 'name': 'Xiaomi Mi 11'},
  {'id': 'pixel_5', 'name': 'Google Pixel 5'},
  {'id': 'pixel_6', 'name': 'Google Pixel 6'},
  {'id': 'pixel_8', 'name': 'Google Pixel 8'},
  {'id': 'pixel_11', 'name': 'Google Pixel 11'},
  {'id': 'pixel_12', 'name': 'Google Pixel 12'},
  {'id': 'pixel_6_pro', 'name': 'Google Pixel 6 Pro'},
  {'id': 'pixel_11_pro', 'name': 'Google Pixel 11 Pro'},
  {'id': 'pixel_12_pro', 'name': 'Google Pixel 12 Pro'},
  {'id': 'galaxy_a12', 'name': 'Samsung Galaxy A12'},
  {'id': 'xiaomi_12', 'name': 'Xiaomi 12'},
  {'id': 'galaxy_s24', 'name': 'Samsung Galaxy S24'},
];

const List<Map<String, String>> _applePhones = [
  {'id': 'iphone_5', 'name': 'iPhone 5'},
  {'id': 'iphone_10', 'name': 'iPhone 10'},
  {'id': 'iphone_11', 'name': 'iPhone 11'},
  {'id': 'iphone_13', 'name': 'iPhone 13'},
  {'id': 'iphone_15', 'name': 'iPhone 15'},
  {'id': 'iphone_16', 'name': 'iPhone 16'},
  {'id': 'iphone_17', 'name': 'iPhone 17'},
  {'id': 'iphone_13_pro', 'name': 'iPhone 13 Pro'},
  {'id': 'iphone_15_pro', 'name': 'iPhone 15 Pro'},
  {'id': 'iphone_16_pro', 'name': 'iPhone 16 Pro'},
  {'id': 'iphone_17_pro', 'name': 'iPhone 17 Pro'},
  {'id': 'iphone_13_pro_max', 'name': 'iPhone 13 Pro Max'},
  {'id': 'iphone_15_pro_max', 'name': 'iPhone 15 Pro Max'},
  {'id': 'iphone_16_pro_max', 'name': 'iPhone 16 Pro Max'},
  {'id': 'iphone_17_pro_max', 'name': 'iPhone 17 Pro Max'},
];

const List<Map<String, String>> _tablets = [
  {'id': 'ipad_mini', 'name': 'iPad Mini'},
  {'id': 'galaxy_tab_s7', 'name': 'Galaxy Tab S7'},
  {'id': 'ipad_11_pro', 'name': 'iPad 11 Pro'},
];

class EditorScreen extends StatefulWidget {
  final Project project;
  final String lang;
  const EditorScreen({
    super.key,
    required this.project,
    required this.lang,
  });

  /// Изменения, сохранённые из редактора (страницы, фон, формат).
  static void Function(Project p)? onSave;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen>
    with SingleTickerProviderStateMixin {
  bool _panelOpen = false;
  late AnimationController _panelCtrl;
  late Animation<double> _panelAnim;
  final TransformationController _tc = TransformationController();
  final ScrollController _formatsScroll = ScrollController();
  final _orientBarScroll = ScrollController();
  final _layersScroll = ScrollController();

  bool _layersOpen = false;
  bool _moreOpen = false;
  bool _settingsOpen = false;
  bool _orientOpen = false;
  bool _listOpen = false;
  bool _gridOn = false;
  double _gridSize = 40;
  String _sidePanel = 'none';
  String _settingsTab = 'main';
  String? _selectedDeviceId;

  List<AssetEntity> _mediaAssets = [];
  bool _mediaLoading = false;
  bool _mediaPermissionDenied = false;
  bool _mediaUnsupported = false;

  /// photo_manager реализован только на Android/iOS. На web/desktop
  /// вызовы падают с MissingPluginException, поэтому галерею там не грузим.
  static bool get _mediaSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  int _currentLayerIndex = 0;
  final List<_Layer> _layers = [
    _Layer(id: 'layer_1', name: 'Layer 1', zMode: 1),
  ];
  final List<_OrientationPage> _pages = [];
  int _currentPageIndex = 0;
  late ExportFormat _format;
  _PageSnapshot? _settingsBackup;

  _OrientationPage get _page {
    if (_pages.isEmpty) {
      _pages.add(_OrientationPage(
        id: 'page_1',
        name: widget.project.name,
        width: widget.project.orientationWidth <= 0
            ? 1080
            : widget.project.orientationWidth,
        height: widget.project.orientationHeight <= 0
            ? 1920
            : widget.project.orientationHeight,
        bg: widget.project.bgColor,
        customColor: widget.project.customColor,
      ));
      _currentPageIndex = 0;
    }
    if (_currentPageIndex < 0 || _currentPageIndex >= _pages.length) {
      _currentPageIndex = 0;
    }
    return _pages[_currentPageIndex];
  }

  /// Реордер в UI (список показан инвертировано): переводим в индексы модели.
  void _onLayerReorder(int oldDisplay, int newDisplay) {
    final n = _layers.length;
    var target = newDisplay;
    if (target > oldDisplay) target -= 1;
    if (target == oldDisplay || target < 0 || target >= n) return;
    _reorderLayer(n - 1 - oldDisplay, n - 1 - target);
  }

  static const Map<String, Map<String, String>> _trMap = {
    'ru': {
      'undo': 'Отменить',
      'redo': 'Вернуть',
      'layers': 'Слои',
      'shape': 'Фигура',
      'media': 'Медиа',
      'element': 'Элемент',
      'text': 'Текст',
      'vector': 'Векторный',
      'pixel': 'Пиксельный',
      'effects': 'Эффекты',
      'grid': 'Сетка',
      'invert': 'Инверсия',
      'flip_h': 'Отзеркалить по горизонтали',
      'flip_v': 'Отзеркалить по вертикали',
      'z_above': 'Наверх',
      'z_behind': 'Назад',
      'z_normal': 'Обычный',
      'visibility': 'Видимость',
      'new_layer': 'Новый слой',
      'new_border': 'Обводка',
      'delete': 'Удалить',
      'duplicate': 'Дублировать',
      'rename': 'Переименовать',
      'settings': 'Настройки',
      'main_tab': 'Основные',
      'models_tab': 'Модели',
      'android_phones': 'Телефоны Android',
      'apple_phones': 'Телефоны Apple',
      'tablets': 'Планшеты',
      'bg': 'Фон',
      'white': 'Белый',
      'black': 'Чёрный',
      'custom': 'Свой',
      'transparent': 'Прозрачный',
      'gradient': 'Градиент',
      'corner': 'Округление',
      'corner_value': 'Округление',
      'frame': 'Рамка',
      'frame_color': 'Цвет рамки',
      'thickness': 'Толщина',
      'opacity': 'Прозрачность',
      'format': 'Формат',
      'save': 'Сохранить',
      'cancel': 'Отмена',
      'reset': 'Сброс',
      'ok': 'OK',
      'reset_confirm': 'Сбросить настройки?',
      'orientation': 'Ориентация',
      'new_orientation': 'Новая ориентация',
      'name': 'Название',
      'create': 'Создать',
      'custom_size': 'Свой размер',
      'no_gallery': 'Нет доступа к галерее',
      'open_settings': 'Открыть настройки',
      'no_photos': 'Нет фото',
      'show_original': 'Оригинал',
      'apply_all': 'Ко всем страницам',
      'soft': 'Мягко',
      'standard': 'Стандарт',
      'strong': 'Сильно',
      'auto': 'Авто',
      'warmth': 'Теплота',
      'warmth_desc': 'Баланс белого',
      'temperature': 'Температура',
      'tint': 'Пурпурный / Зелёный',
      'tint_green': 'Зелёный тон',
      'saturation': 'Сочность',
      'saturation_desc': 'Насыщенность',
      'sat_master': 'Общая',
      'sat_red': 'Красный',
      'sat_green': 'Зелёный',
      'sat_blue': 'Синий',
      'hue': 'Цветовой тон',
      'hue_desc': 'Сдвиг оттенков',
      'hue_master': 'Общий сдвиг',
      'hue_shadows': 'Тени',
      'hue_highlights': 'Светлые',
      'vibrance': 'Красочность',
      'vibrance_desc': 'Насыщенность приглушённых',
      'vibrance_master': 'Общая',
      'vibrance_skin': 'Защита кожи',
      'grain': 'Зернистость',
      'grain_desc': 'Плёночный шум',
      'grain_amount': 'Количество',
      'grain_size': 'Размер',
      'grain_contrast': 'Контраст',
      'chromatic': 'Хроматическая аберрация',
      'chromatic_desc': 'Цветные контуры',
      'chroma_amount': 'Сила',
      'chroma_angle': 'Угол',
      'chroma_radius': 'Радиус',
      'chroma_radial': 'Режим',
      'chroma_radial_l': 'Радиальный',
      'chroma_linear_l': 'Линейный',
      'vignette': 'Виньетка',
      'vignette_desc': 'Затемнение краёв',
      'vig_amount': 'Сила',
      'vig_radius': 'Радиус',
      'vig_softness': 'Мягкость',
      'vig_roundness': 'Округлость',
      'vig_x': 'Сдвиг по X',
      'vig_y': 'Сдвиг по Y',
      'vig_center': 'Прозрачность центра',
      'vig_color': 'Цвет',
      'vig_shape': 'Форма',
      'vig_shape_circle': 'Круг',
      'vig_shape_ellipse': 'Эллипс',
      'vig_shape_rect': 'Прямоугольник',
      'vig_color_black': 'Чёрный',
      'vig_color_white': 'Белый',
      'vig_color_custom': 'Свой',
      'curves': 'Цветокоррекция',
      'curves_desc': 'Тени, средние и светлые',
      'curves_master': 'Общая',
      'curves_red': 'Красный',
      'curves_green': 'Зелёный',
      'curves_blue': 'Синий',
      'shadows': 'Тени',
      'midtones': 'Средние',
      'highlights': 'Светлые',
      'selective': 'Выборочная замена',
      'selective_desc': 'Меняет оттенок',
      'sel_hue': 'Оттенок',
      'sel_range': 'Диапазон',
      'sel_feather': 'Мягкость',
      'sel_amount': 'Сила',
      'sharpness': 'Резкость',
      'sharpness_desc': 'Чёткость контуров',
      'sharp_amount': 'Сила',
      'sharp_radius': 'Радиус',
      'sharp_threshold': 'Порог',
      'frame_border': 'Обводка рамки',
      'fb_double': 'Двойная',
      'fb_left': 'Слева',
      'fb_right': 'Справа',
      'fb_none': 'Нет',
      'fb_thickness': 'Толщина обводки',
      'fb_opacity': 'Прозрачность обводки',
      'fb_corner': 'Округление обводки',
      'fb_color': 'Цвет обводки',
      'make_object': 'Сделать объектом',
      'layers_list': 'Список элементов',
      'close': 'Закрыть',
      'shapes_row': 'Формы',
      'frames_row': 'Рамки',
      'main_row': 'Основные',
      'borders_row': 'Обводки',
      'gradient_editor': 'Градиент',
      'linear': 'Линейный',
      'radial': 'Радиальный',
      'angle': 'Угол',
      'center': 'Центр',
      'stops': 'Точки',
      'add_stop': 'Добавить точку',
      'layer_props': 'Свойства слоя',
      'exposure': 'Экспозиция',
      'exposure_desc': 'Яркость и контраст',
      'brightness': 'Яркость',
      'contrast': 'Контраст',
      'black_point': 'Чёрная точка',
      'white_point': 'Белая точка',
      'blur': 'Размытие',
      'blur_desc': 'Управление размытием',
      'blur_amount': 'Сила',
      'blur_radius': 'Радиус',
      'transp': 'Прозрачность',
      'transp_desc': 'Общая прозрачность',
      'transp_amount': 'Прозрачность',
      'mode': 'Режим',
      'none': 'Нет',
      'double': 'Двойная',
      'left': 'Слева',
      'right': 'Справа',
    },
    'en': {
      'undo': 'Undo',
      'redo': 'Redo',
      'layers': 'Layers',
      'shape': 'Shape',
      'media': 'Media',
      'element': 'Element',
      'text': 'Text',
      'vector': 'Vector',
      'pixel': 'Pixel',
      'effects': 'Effects',
      'grid': 'Grid',
      'invert': 'Invert',
      'flip_h': 'Flip horizontally',
      'flip_v': 'Flip vertically',
      'z_above': 'Above',
      'z_behind': 'Behind',
      'z_normal': 'Normal',
      'visibility': 'Visibility',
      'new_layer': 'New layer',
      'new_border': 'Border',
      'delete': 'Delete',
      'duplicate': 'Duplicate',
      'rename': 'Rename',
      'settings': 'Settings',
      'main_tab': 'Main',
      'models_tab': 'Models',
      'android_phones': 'Android phones',
      'apple_phones': 'Apple phones',
      'tablets': 'Tablets',
      'bg': 'Background',
      'white': 'White',
      'black': 'Black',
      'custom': 'Custom',
      'transparent': 'Transparent',
      'gradient': 'Gradient',
      'corner': 'Corner radius',
      'corner_value': 'Corner radius',
      'frame': 'Frame',
      'frame_color': 'Frame color',
      'thickness': 'Thickness',
      'opacity': 'Opacity',
      'format': 'Format',
      'save': 'Save',
      'cancel': 'Cancel',
      'reset': 'Reset',
      'ok': 'OK',
      'reset_confirm': 'Reset settings?',
      'orientation': 'Orientation',
      'new_orientation': 'New orientation',
      'name': 'Name',
      'create': 'Create',
      'custom_size': 'Custom size',
      'no_gallery': 'No gallery access',
      'open_settings': 'Open settings',
      'no_photos': 'No photos',
      'show_original': 'Original',
      'apply_all': 'Apply to all pages',
      'soft': 'Soft',
      'standard': 'Standard',
      'strong': 'Strong',
      'auto': 'Auto',
      'warmth': 'Warmth',
      'warmth_desc': 'White balance',
      'temperature': 'Temperature',
      'tint': 'Magenta / Green',
      'tint_green': 'Green tone',
      'saturation': 'Saturation',
      'saturation_desc': 'Channel and master',
      'sat_master': 'Master',
      'sat_red': 'Red',
      'sat_green': 'Green',
      'sat_blue': 'Blue',
      'hue': 'Hue',
      'hue_desc': 'Hue shift',
      'hue_master': 'Master',
      'hue_shadows': 'Shadows',
      'hue_highlights': 'Highlights',
      'vibrance': 'Vibrance',
      'vibrance_desc': 'Boost muted colors',
      'vibrance_master': 'Master',
      'vibrance_skin': 'Skin protect',
      'grain': 'Grain',
      'grain_desc': 'Film-like noise',
      'grain_amount': 'Amount',
      'grain_size': 'Size',
      'grain_contrast': 'Contrast',
      'chromatic': 'Chromatic aberration',
      'chromatic_desc': 'Color fringes',
      'chroma_amount': 'Amount',
      'chroma_angle': 'Angle',
      'chroma_radius': 'Radius',
      'chroma_radial': 'Mode',
      'chroma_radial_l': 'Radial',
      'chroma_linear_l': 'Linear',
      'vignette': 'Vignette',
      'vignette_desc': 'Darken edges',
      'vig_amount': 'Amount',
      'vig_radius': 'Radius',
      'vig_softness': 'Softness',
      'vig_roundness': 'Roundness',
      'vig_x': 'Shift X',
      'vig_y': 'Shift Y',
      'vig_center': 'Center opacity',
      'vig_color': 'Color',
      'vig_shape': 'Shape',
      'vig_shape_circle': 'Circle',
      'vig_shape_ellipse': 'Ellipse',
      'vig_shape_rect': 'Rectangle',
      'vig_color_black': 'Black',
      'vig_color_white': 'White',
      'vig_color_custom': 'Custom',
      'curves': 'Curves',
      'curves_desc': 'Shadows, midtones, highlights',
      'curves_master': 'Master',
      'curves_red': 'Red',
      'curves_green': 'Green',
      'curves_blue': 'Blue',
      'shadows': 'Shadows',
      'midtones': 'Midtones',
      'highlights': 'Highlights',
      'selective': 'Selective color',
      'selective_desc': 'Replace one hue',
      'sel_hue': 'Hue',
      'sel_range': 'Range',
      'sel_feather': 'Feather',
      'sel_amount': 'Amount',
      'sharpness': 'Sharpness',
      'sharpness_desc': 'Edge definition',
      'sharp_amount': 'Amount',
      'sharp_radius': 'Radius',
      'sharp_threshold': 'Threshold',
      'frame_border': 'Frame border',
      'fb_double': 'Double',
      'fb_left': 'Left',
      'fb_right': 'Right',
      'fb_none': 'None',
      'fb_thickness': 'Border thickness',
      'fb_opacity': 'Border opacity',
      'fb_corner': 'Border corner',
      'fb_color': 'Border color',
      'make_object': 'Make object',
      'layers_list': 'Elements list',
      'close': 'Close',
      'shapes_row': 'Shapes',
      'frames_row': 'Frames',
      'main_row': 'Main',
      'borders_row': 'Borders',
      'gradient_editor': 'Gradient',
      'linear': 'Linear',
      'radial': 'Radial',
      'angle': 'Angle',
      'center': 'Center',
      'stops': 'Stops',
      'add_stop': 'Add stop',
      'layer_props': 'Layer properties',
      'exposure': 'Exposure',
      'exposure_desc': 'Brightness and contrast',
      'brightness': 'Brightness',
      'contrast': 'Contrast',
      'black_point': 'Black point',
      'white_point': 'White point',
      'blur': 'Blur',
      'blur_desc': 'Blur control',
      'blur_amount': 'Amount',
      'blur_radius': 'Radius',
      'transp': 'Transparency',
      'transp_desc': 'Overall transparency',
      'transp_amount': 'Transparency',
      'mode': 'Mode',
      'none': 'None',
      'double': 'Double',
      'left': 'Left',
      'right': 'Right',
    },
  };

  String tr(String key) => _trMap[widget.lang]?[key] ?? key;

  double _scaleFor(BuildContext ctx) {
    final s = MediaQuery.of(ctx).size;
    return (s.shortestSide / 400).clamp(0.85, 1.25);
  }

  @override
  void initState() {
    super.initState();
    _format = widget.project.format;
    final w = widget.project.orientationWidth <= 0
        ? 1080
        : widget.project.orientationWidth;
    final h = widget.project.orientationHeight <= 0
        ? 1920
        : widget.project.orientationHeight;
    _pages.add(_OrientationPage(
      id: 'page_1',
      name: widget.project.name,
      width: w,
      height: h,
      bg: widget.project.bgColor,
      customColor: widget.project.customColor,
    ));
    _currentPageIndex = 0;
    _panelCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _panelAnim = CurvedAnimation(parent: _panelCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _panelCtrl.dispose();
    _tc.dispose();
    _formatsScroll.dispose();
    _layersScroll.dispose();
    _orientBarScroll.dispose();
    super.dispose();
  }

  void _togglePanel() {
    if (_panelOpen) {
      _panelCtrl.reverse().then((_) {
        if (mounted) setState(() => _panelOpen = false);
      });
    } else {
      setState(() => _panelOpen = true);
      _panelCtrl.forward();
    }
  }

  Color _bgColorOf(_OrientationPage p) {
    switch (p.bg) {
      case BgColor.white:
        return Colors.white;
      case BgColor.black:
        return Colors.black;
      case BgColor.custom:
        return Color(p.customColor);
      case BgColor.transparent:
        return Colors.transparent;
    }
  }

  bool get _selectedLayerExists =>
      _currentLayerIndex >= 0 && _currentLayerIndex < _layers.length;
  _Layer? get _currentLayer =>
      _selectedLayerExists ? _layers[_currentLayerIndex] : null;

  void _pushUndo(_UndoAction a) {
    _page.undoStack.add(a);
    _page.redoStack.clear();
  }

  void _undo() {
    final p = _page;
    if (p.undoStack.isEmpty) return;
    final a = p.undoStack.removeLast();
    a.undo(this);
    p.redoStack.add(a);
    setState(() {});
  }

  void _redo() {
    final p = _page;
    if (p.redoStack.isEmpty) return;
    final a = p.redoStack.removeLast();
    a.redo(this);
    p.undoStack.add(a);
    setState(() {});
  }

  void _addLayer() {
    final newIndex = _layers.length;
    final layer = _Layer(
        id: 'layer_${DateTime.now().microsecondsSinceEpoch}',
        name: 'Layer ${newIndex + 1}');
    _pushUndo(_AddLayerAction(layer, newIndex));
    setState(() {
      _layers.add(layer);
      _currentLayerIndex = newIndex;
    });
  }

  void _addBorderLayer() {
    final newIndex = _layers.length;
    final l = _Layer(
      id: 'border_${DateTime.now().microsecondsSinceEpoch}',
      name: 'Border ${newIndex + 1}',
      type: 'border',
      borderMode: 1,
      borderThickness: _page.frameBorderThickness,
      borderOpacity: _page.frameBorderOpacity,
      borderCorner: _page.frameBorderCorner,
      borderColor: _page.frameBorderColor,
    );
    _pushUndo(_AddLayerAction(l, newIndex));
    setState(() {
      _layers.add(l);
      _currentLayerIndex = newIndex;
    });
  }

  void _deleteLayer(int index) {
    if (_layers.length <= 1) return;
    if (index < 0 || index >= _layers.length) return;
    final removed = _layers[index];
    _pushUndo(_DeleteLayerAction(removed, index));
    setState(() {
      _layers.removeAt(index);
      if (_currentLayerIndex >= _layers.length) {
        _currentLayerIndex = _layers.length - 1;
      }
    });
  }

  void _duplicateLayer(int index) {
    if (index < 0 || index >= _layers.length) return;
    final src = _layers[index];
    final newIndex = _layers.length;
    final copy = src.copy('layer_${DateTime.now().microsecondsSinceEpoch}',
        '${src.name} copy');
    _pushUndo(_AddLayerAction(copy, newIndex));
    setState(() {
      _layers.insert(newIndex, copy);
      _currentLayerIndex = newIndex;
    });
  }

  Future<void> _renameLayer(int index) async {
    if (index < 0 || index >= _layers.length) return;
    final ctrl = TextEditingController(text: _layers[index].name);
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
    final old = _layers[index].name;
    _pushUndo(_RenameLayerAction(index, old, name));
    setState(() => _layers[index].name = name);
  }

  void _selectLayer(int i) => setState(() => _currentLayerIndex = i);

  void _reorderLayer(int from, int to) {
    if (to < 0 || to >= _layers.length || from == to) return;
    _pushUndo(_ReorderLayerAction(from, to));
    setState(() {
      final l = _layers.removeAt(from);
      _layers.insert(to, l);
      _currentLayerIndex = to;
    });
  }

  void _cycleZMode() {
    final layer = _currentLayer;
    if (layer == null) return;
    final old = layer.zMode;
    final next = (old + 1) % 3;
    _pushUndo(_SetZModeAction(_currentLayerIndex, old, next));
    setState(() => layer.zMode = next);
  }

  void _toggleVisibility() {
    final layer = _currentLayer;
    if (layer == null) return;
    final old = layer.visible;
    _pushUndo(_SetVisibilityAction(_currentLayerIndex, old, !old));
    setState(() => layer.visible = !old);
  }

  void _makeFrameLayer() {
    if (!_page.frameOn) return;
    final newIndex = _layers.length;
    final newLayer = _Layer(
      id: 'frame_${DateTime.now().microsecondsSinceEpoch}',
      name: 'Frame ${newIndex + 1}',
      type: 'frame',
      frameThickness: _page.frameThickness,
      frameOpacity: _page.frameOpacity,
      frameCorner: _page.corner,
      frameColor: _page.frameColor,
    );
    _pushUndo(_AddLayerAction(newLayer, newIndex));
    setState(() {
      _layers.add(newLayer);
      _currentLayerIndex = newIndex;
    });
  }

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
    if (!_mediaSupported) {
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

  Widget _elementsListPanel() {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    final shapes = _ShapeKind.values;

    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: _listOpen
          ? Container(
              color: theme.cardColor,
              padding: EdgeInsets.only(
                top: 6 * scale,
                bottom: 8 * scale,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12 * scale),
                    child: Row(
                      children: [
                        Icon(Icons.list_alt, size: 18 * scale),
                        SizedBox(width: 6 * scale),
                        Text(
                          tr('layers_list'),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13 * scale,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: Icon(Icons.close, size: 20 * scale),
                          padding: EdgeInsets.all(4 * scale),
                          constraints: const BoxConstraints(),
                          onPressed: () =>
                              setState(() => _listOpen = false),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 4 * scale),
                  SizedBox(
                    height: 92 * scale,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 12 * scale),
                      child: Row(
                        children: [
                          _listGroup(
                            tr('shapes_row'),
                            [
                              for (final s in shapes)
                                _textCell(
                                    s.label, scale, theme,
                                    color: theme.colorScheme.primary),
                            ],
                            scale,
                          ),
                          _listGroup(
                            tr('main_row'),
                            [
                              for (final l
                                  in _layers.where((l) => l.type == 'main'))
                                _textCell(l.name, scale, theme,
                                    onTap: () {
                                  final i = _layers.indexOf(l);
                                  setState(() {
                                    _currentLayerIndex = i;
                                    _layersOpen = true;
                                    _listOpen = false;
                                  });
                                }),
                            ],
                            scale,
                          ),
                          _listGroup(
                            tr('frames_row'),
                            [
                              for (final l
                                  in _layers.where((l) => l.type == 'frame'))
                                _textCell(l.name, scale, theme,
                                    onTap: () {
                                  final i = _layers.indexOf(l);
                                  setState(() {
                                    _currentLayerIndex = i;
                                    _layersOpen = true;
                                    _listOpen = false;
                                  });
                                }),
                            ],
                            scale,
                          ),
                          _listGroup(
                            tr('borders_row'),
                            [
                              for (final l
                                  in _layers.where((l) => l.type == 'border'))
                                _textCell(l.name, scale, theme,
                                    onTap: () {
                                  final i = _layers.indexOf(l);
                                  setState(() {
                                    _currentLayerIndex = i;
                                    _layersOpen = true;
                                    _listOpen = false;
                                  });
                                }),
                            ],
                            scale,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            )
          : const SizedBox(width: double.infinity, height: 0),
    );
  }

  Widget _listGroup(String title, List<Widget> items, double scale) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(right: 10 * scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 10 * scale,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
          SizedBox(height: 4 * scale),
          Row(children: items),
        ],
      ),
    );
  }

  Widget _textCell(
    String label,
    double scale,
    ThemeData theme, {
    Color? color,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8 * scale),
      child: Container(
        constraints: BoxConstraints(
          minWidth: 64 * scale,
          maxWidth: 88 * scale,
        ),
        height: 62 * scale,
        margin: EdgeInsets.only(right: 6 * scale),
        padding: EdgeInsets.symmetric(horizontal: 8 * scale),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(8 * scale),
          border: Border.all(
            color: color?.withValues(alpha: 0.4) ??
                theme.colorScheme.onSurface.withValues(alpha: 0.12),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11 * scale,
            color: color,
          ),
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _shapesGrid() {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    return Container(
      margin: EdgeInsets.fromLTRB(12 * scale, 12 * scale, 8 * scale, 12 * scale),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12 * scale),
      ),
      child: GridView.builder(
        padding: EdgeInsets.all(10 * scale),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 8 * scale,
          crossAxisSpacing: 8 * scale,
          childAspectRatio: 0.82,
        ),
        itemCount: _ShapeKind.values.length,
        itemBuilder: (ctx, i) {
          final kind = _ShapeKind.values[i];
          return InkWell(
            borderRadius: BorderRadius.circular(10 * scale),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(kind.label),
                  duration: const Duration(milliseconds: 900),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(10 * scale),
                border: Border.all(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 34 * scale,
                    height: 34 * scale,
                    child: CustomPaint(painter: _ShapeIconPainter(kind)),
                  ),
                  SizedBox(height: 4 * scale),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2 * scale),
                    child: Text(
                      kind.label,
                      style: TextStyle(fontSize: 9 * scale),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _mediaGrid() {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    return Container(
      margin: EdgeInsets.fromLTRB(12 * scale, 12 * scale, 8 * scale, 12 * scale),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12 * scale),
      ),
      child: _mediaLoading
          ? const Center(child: CircularProgressIndicator())
          : _mediaUnsupported
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.photo_library_outlined, size: 40),
                        const SizedBox(height: 8),
                        const Text(
                          'Галерея доступна только на Android/iOS',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : _mediaPermissionDenied
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lock_outline, size: 40),
                        const SizedBox(height: 8),
                        Text(tr('no_gallery')),
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: () async {
                            if (!_mediaSupported) return;
                            try {
                              await PhotoManager.openSetting();
                            } catch (_) {}
                            if (mounted) _loadMedia();
                          },
                          child: Text(tr('open_settings')),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _loadMedia,
                          child: Text(tr('reset')),
                        ),
                      ],
                    ),
                  ),
                )
              : _mediaAssets.isEmpty
                  ? Center(child: Text(tr('no_photos')))
                  : GridView.builder(
                      padding: const EdgeInsets.all(6),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 6,
                      ),
                      itemCount: _mediaAssets.length,
                      itemBuilder: (ctx, i) {
                        final asset = _mediaAssets[i];
                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(asset.title ?? 'Photo')),
                            );
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: FutureBuilder<Uint8List?>(
                              future: asset.thumbnailDataWithSize(
                                const ThumbnailSize(200, 200),
                              ),
                              builder: (ctx, snap) {
                                if (!snap.hasData) {
                                  return Container(color: theme.cardColor);
                                }
                                return Image.memory(
                                  snap.data!,
                                  fit: BoxFit.cover,
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mq = MediaQuery.of(context);
    final canvasSize = mq.size.width * 1.5;

    final topOpen = _settingsOpen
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

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Color.alphaBlend(
            Colors.black.withValues(alpha: 0.2), theme.cardColor),
        leading: IconButton(
          iconSize: 28,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Text(
          _page.name,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            iconSize: 26,
            icon: const Icon(Icons.check),
            tooltip: tr('save'),
            onPressed: _closeWithResult,
          ),
          IconButton(
            iconSize: 28,
            icon: const Icon(Icons.settings_outlined),
            tooltip: tr('settings'),
            onPressed: _openSettings,
          ),
          IconButton(
            iconSize: 28,
            icon: Icon(_gridOn ? Icons.grid_on : Icons.grid_off),
            tooltip: tr('grid'),
            onPressed: _toggleGrid,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: mq.size.height * 0.5,
              ),
              child: AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: topOpen,
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      color: theme.scaffoldBackgroundColor,
                      child: InteractiveViewer(
                        transformationController: _tc,
                        minScale: 0.02,
                        maxScale: 60.0,
                        boundaryMargin: const EdgeInsets.all(double.infinity),
                        panEnabled: true,
                        scaleEnabled: true,
                        constrained: false,
                        interactionEndFrictionCoefficient: 0.000001,
                        child: SizedBox(
                          width: canvasSize,
                          height: canvasSize / _page.aspect,
                          child: ClipRect(
                            child: Stack(
                              children: [
                                // Checkerboard for a transparent background.
                                if (_page.bg == BgColor.transparent)
                                  const Positioned.fill(
                                      child: Checkerboard(cell: 12)),
                                Positioned.fill(
                                  child: Transform.flip(
                                    flipX: _page.flipH,
                                    flipY: _page.flipV,
                                    child: ColorFiltered(
                                      colorFilter: ColorFilter.matrix(
                                          _buildColorMatrix()),
                                      child: CustomPaint(
                                        painter: _CanvasPainter(
                                          bgColor: _bgColorOf(_page),
                                          layers: _layers,
                                          gridOn: _gridOn,
                                          gridSize: _gridSize,
                                          corner: _page.corner,
                                          frameOn: _page.frameOn,
                                          frameThickness: _page.frameThickness,
                                          frameColor: _page.frameColor,
                                          frameOpacity: _page.frameOpacity,
                                          frameBorderMode: _page.frameBorderMode,
                                          frameBorderThickness:
                                              _page.frameBorderThickness,
                                          frameBorderOpacity:
                                              _page.frameBorderOpacity,
                                          frameBorderCorner: _page.frameBorderCorner,
                                          frameBorderColor: _page.frameBorderColor,
                                          gradientOn: _page.gradientOn,
                                          gradientType: _page.gradientType,
                                          gradientAngle: _page.gradientAngle,
                                          gradientCenterX: _page.gradientCenterX,
                                          gradientCenterY: _page.gradientCenterY,
                                          gradientStops: _page.gradientStops,
                                          vignetteAmount: _page.vignetteAmount,
                                          vignetteRadius: _page.vignetteRadius,
                                          vignetteSoftness: _page.vignetteSoftness,
                                          vignetteRoundness:
                                              _page.vignetteRoundness,
                                          vignetteX: _page.vignetteX,
                                          vignetteY: _page.vignetteY,
                                          vignetteCenter: _page.vignetteCenter,
                                          vignetteColor:
                                              Color(_page.vignetteColor),
                                          vignetteShape: _page.vignetteShape,
                                          grainAmount: _page.grainAmount,
                                          grainSize: _page.grainSize,
                                          grainContrast: _page.grainContrast,
                                          chromaAmount: _page.chromaAmount,
                                          chromaAngle: _page.chromaAngle,
                                          chromaRadius: _page.chromaRadius,
                                          chromaRadial: _page.chromaRadial,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    top: 8,
                    right: _moreOpen ? 8 : -360,
                    child: _morePanel(),
                  ),
                ],
              ),
            ),
            _elementsListPanel(),
            _bottomPanel(),
          ],
        ),
      ),
      floatingActionButton: _fab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  List<double> _buildColorMatrix() {
    final p = _page;
    List<double> m = <double>[
      1, 0, 0, 0, 0,
      0, 1, 0, 0, 0,
      0, 0, 1, 0, 0,
      0, 0, 0, 1, 0,
    ];
    final sat = 1.0 + (p.satMaster + p.vibrance * 0.6) / 100.0;
    if ((sat - 1.0).abs() > 0.001) {
      final sr = (1 - sat) * 0.2126;
      final sg = (1 - sat) * 0.7152;
      final sb = (1 - sat) * 0.0722;
      m = _mulMat(<double>[
        sr + sat, sg, sb, 0, 0,
        sr, sg + sat, sb, 0, 0,
        sr, sg, sb + sat, 0, 0,
        0, 0, 0, 1, 0,
      ], m);
    }
    if (p.satRed.abs() + p.satGreen.abs() + p.satBlue.abs() > 0.5) {
      m = _mulMat(<double>[
        1.0 + p.satRed / 100.0, 0, 0, 0, 0,
        0, 1.0 + p.satGreen / 100.0, 0, 0, 0,
        0, 0, 1.0 + p.satBlue / 100.0, 0, 0,
        0, 0, 0, 1, 0,
      ], m);
    }
    if (p.warmth != 0 || p.tint != 0 || p.tintGreen != 0) {
      final w = p.warmth / 100.0;
      final t = p.tint / 100.0;
      final g = p.tintGreen / 100.0;
      m = _mulMat(<double>[
        1, 0, 0, 0, w * 30 - t * 10,
        0, 1, 0, 0, t * 20 - g * 20,
        0, 0, 1, 0, -w * 30 + g * 15,
        0, 0, 0, 1, 0,
      ], m);
    }
    if (p.hue != 0 || p.hueShadows != 0 || p.hueHighlights != 0) {
      final rad =
          (p.hue + (p.hueShadows + p.hueHighlights) * 0.4) * math.pi / 180.0;
      final c = math.cos(rad);
      final s = math.sin(rad);
      m = _mulMat(<double>[
        0.213 + c * 0.787 - s * 0.213,
        0.715 - c * 0.715 - s * 0.715,
        0.072 - c * 0.072 + s * 0.928,
        0, 0,
        0.213 - c * 0.213 + s * 0.143,
        0.715 + c * 0.285 + s * 0.140,
        0.072 - c * 0.072 - s * 0.283,
        0, 0,
        0.213 - c * 0.213 - s * 0.787,
        0.715 - c * 0.715 + s * 0.715,
        0.072 + c * 0.928 + s * 0.072,
        0, 0,
        0, 0, 0, 1, 0,
      ], m);
    }
    final totalCurves = p.cMasterS.abs() +
        p.cMasterM.abs() +
        p.cMasterH.abs() +
        p.cRedS.abs() +
        p.cRedM.abs() +
        p.cRedH.abs() +
        p.cGreenS.abs() +
        p.cGreenM.abs() +
        p.cGreenH.abs() +
        p.cBlueS.abs() +
        p.cBlueM.abs() +
        p.cBlueH.abs();
    if (totalCurves > 0.5) {
      final masterScale =
          1.0 + (p.cMasterH - p.cMasterS) / 200.0 + p.cMasterM / 300.0;
      final masterOff = p.cMasterM * 1.5 + (p.cMasterH + p.cMasterS) * 0.5;
      double scl(double sh, double mid, double hi) =>
          masterScale * (1 + (hi - sh) / 200.0 + mid / 300.0);
      double off(double sh, double mid, double hi) =>
          masterOff + mid * 1.5 + (hi + sh) * 0.5;
      m = _mulMat(<double>[
        scl(p.cRedS, p.cRedM, p.cRedH), 0, 0, 0,
        off(p.cRedS, p.cRedM, p.cRedH),
        0, scl(p.cGreenS, p.cGreenM, p.cGreenH), 0, 0,
        off(p.cGreenS, p.cGreenM, p.cGreenH),
        0, 0, scl(p.cBlueS, p.cBlueM, p.cBlueH), 0,
        off(p.cBlueS, p.cBlueM, p.cBlueH),
        0, 0, 0, 1, 0,
      ], m);
    }
    if (p.selectiveAmount.abs() > 0.5) {
      final a = p.selectiveAmount / 100.0;
      final satB = 1.0 + a * 0.5;
      final sr = (1 - satB) * 0.2126;
      final sg = (1 - satB) * 0.7152;
      final sb = (1 - satB) * 0.0722;
      m = _mulMat(<double>[
        sr + satB, sg, sb, 0, 0,
        sr, sg + satB, sb, 0, 0,
        sr, sg, sb + satB, 0, 0,
        0, 0, 0, 1, 0,
      ], m);
    }
    if (p.vibranceSkin.abs() > 0.5) {
      final vs = p.vibranceSkin / 100.0;
      m = _mulMat(<double>[
        1, 0, 0, 0, vs * 8,
        0, 1, 0, 0, vs * 3,
        0, 0, 1, 0, -vs * 5,
        0, 0, 0, 1, 0,
      ], m);
    }
    if (p.sharpnessAmount.abs() > 0.5) {
      final k = 1.0 + p.sharpnessAmount / 100.0 * 0.5;
      final t = (1.0 - k) * 128;
      m = _mulMat(<double>[
        k, 0, 0, 0, t,
        0, k, 0, 0, t,
        0, 0, k, 0, t,
        0, 0, 0, 1, 0,
      ], m);
    }
    if (p.inverted) {
      m = _mulMat(<double>[
        -1, 0, 0, 0, 255,
        0, -1, 0, 0, 255,
        0, 0, -1, 0, 255,
        0, 0, 0, 1, 0,
      ], m);
    }
    return m;
  }

  List<double> _mulMat(List<double> a, List<double> b) {
    final r = List<double>.filled(20, 0);
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 5; j++) {
        double sum = 0;
        for (int k = 0; k < 4; k++) {
          sum += a[i * 5 + k] * b[k * 5 + j];
        }
        if (j == 4) sum += a[i * 5 + 4];
        r[i * 5 + j] = sum;
      }
    }
    return r;
  }

  List<_EffectGroup> _buildEffectGroups() {
    return [
      _EffectGroup(
        icon: Icons.brightness_6,
        title: tr('exposure'),
        description: tr('exposure_desc'),
        controls: () => [
          _EffectControl.slider(
              label: tr('brightness'),
              value: _page.cMasterM,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cMasterM = v)),
          _EffectControl.slider(
              label: tr('contrast'),
              value: _page.sharpnessAmount,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.sharpnessAmount = v)),
          _EffectControl.slider(
              label: tr('black_point'),
              value: _page.cMasterS,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cMasterS = v)),
          _EffectControl.slider(
              label: tr('white_point'),
              value: _page.cMasterH,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cMasterH = v)),
        ],
      ),
      _EffectGroup(
        icon: Icons.blur_circular,
        title: tr('blur'),
        description: tr('blur_desc'),
        controls: () => [
          _EffectControl.slider(
              label: tr('blur_amount'),
              value: _page.chromaRadius,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _page.chromaRadius = v)),
          _EffectControl.slider(
              label: tr('blur_radius'),
              value: _page.chromaAngle,
              min: 0,
              max: 360,
              onChanged: (v) => setState(() => _page.chromaAngle = v)),
        ],
      ),
      _EffectGroup(
        icon: Icons.opacity,
        title: tr('transp'),
        description: tr('transp_desc'),
        controls: () => [
          _EffectControl.slider(
              label: tr('transp_amount'),
              value: _page.vibranceSkin.abs(),
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _page.vibranceSkin = -v)),
        ],
      ),
      _EffectGroup(
        icon: Icons.wb_sunny_outlined,
        title: tr('warmth'),
        description: tr('warmth_desc'),
        controls: () => [
          _EffectControl.slider(
              label: tr('temperature'),
              value: _page.warmth,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.warmth = v)),
          _EffectControl.slider(
              label: tr('tint'),
              value: _page.tint,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.tint = v)),
          _EffectControl.slider(
              label: tr('tint_green'),
              value: _page.tintGreen,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.tintGreen = v)),
        ],
        presets: () => [
          {'a': 15, 'b': 0, 'c': 0},
          {'a': -15, 'b': 0, 'c': 0},
          {'a': 0, 'b': 20, 'c': 0},
        ],
      ),
      _EffectGroup(
        icon: Icons.water_drop_outlined,
        title: tr('saturation'),
        description: tr('saturation_desc'),
        controls: () => [
          _EffectControl.slider(
              label: tr('sat_master'),
              value: _page.satMaster,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.satMaster = v)),
          _EffectControl.slider(
              label: tr('sat_red'),
              value: _page.satRed,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.satRed = v)),
          _EffectControl.slider(
              label: tr('sat_green'),
              value: _page.satGreen,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.satGreen = v)),
          _EffectControl.slider(
              label: tr('sat_blue'),
              value: _page.satBlue,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.satBlue = v)),
        ],
      ),
      _EffectGroup(
        icon: Icons.color_lens_outlined,
        title: tr('hue'),
        description: tr('hue_desc'),
        controls: () => [
          _EffectControl.slider(
              label: tr('hue_master'),
              value: _page.hue,
              min: -180,
              max: 180,
              onChanged: (v) => setState(() => _page.hue = v)),
          _EffectControl.slider(
              label: tr('hue_shadows'),
              value: _page.hueShadows,
              min: -180,
              max: 180,
              onChanged: (v) => setState(() => _page.hueShadows = v)),
          _EffectControl.slider(
              label: tr('hue_highlights'),
              value: _page.hueHighlights,
              min: -180,
              max: 180,
              onChanged: (v) => setState(() => _page.hueHighlights = v)),
        ],
      ),
      _EffectGroup(
        icon: Icons.auto_awesome,
        title: tr('vibrance'),
        description: tr('vibrance_desc'),
        controls: () => [
          _EffectControl.slider(
              label: tr('vibrance_master'),
              value: _page.vibrance,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.vibrance = v)),
          _EffectControl.slider(
              label: tr('vibrance_skin'),
              value: _page.vibranceSkin,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.vibranceSkin = v)),
        ],
      ),
      _EffectGroup(
        icon: Icons.grain,
        title: tr('grain'),
        description: tr('grain_desc'),
        controls: () => [
          _EffectControl.slider(
              label: tr('grain_amount'),
              value: _page.grainAmount,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _page.grainAmount = v)),
          _EffectControl.slider(
              label: tr('grain_size'),
              value: _page.grainSize,
              min: 1,
              max: 10,
              onChanged: (v) => setState(() => _page.grainSize = v)),
          _EffectControl.slider(
              label: tr('grain_contrast'),
              value: _page.grainContrast,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _page.grainContrast = v)),
        ],
      ),
      _EffectGroup(
        icon: Icons.blur_on,
        title: tr('chromatic'),
        description: tr('chromatic_desc'),
        controls: () => [
          _EffectControl.slider(
              label: tr('chroma_amount'),
              value: _page.chromaAmount,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _page.chromaAmount = v)),
          _EffectControl.slider(
              label: tr('chroma_angle'),
              value: _page.chromaAngle,
              min: 0,
              max: 360,
              onChanged: (v) => setState(() => _page.chromaAngle = v)),
          _EffectControl.slider(
              label: tr('chroma_radius'),
              value: _page.chromaRadius,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _page.chromaRadius = v)),
          _EffectControl.segmented(
            label: tr('chroma_radial'),
            options: [tr('chroma_radial_l'), tr('chroma_linear_l')],
            selectedIndex: _page.chromaRadial ? 0 : 1,
            onSelected: (i) => setState(() => _page.chromaRadial = i == 0),
          ),
        ],
      ),
      _EffectGroup(
        icon: Icons.vignette,
        title: tr('vignette'),
        description: tr('vignette_desc'),
        controls: () => [
          _EffectControl.slider(
              label: tr('vig_amount'),
              value: _page.vignetteAmount,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _page.vignetteAmount = v)),
          _EffectControl.slider(
              label: tr('vig_radius'),
              value: _page.vignetteRadius,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _page.vignetteRadius = v)),
          _EffectControl.slider(
              label: tr('vig_softness'),
              value: _page.vignetteSoftness,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _page.vignetteSoftness = v)),
          _EffectControl.slider(
              label: tr('vig_roundness'),
              value: _page.vignetteRoundness,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.vignetteRoundness = v)),
          _EffectControl.slider(
              label: tr('vig_x'),
              value: _page.vignetteX,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.vignetteX = v)),
          _EffectControl.slider(
              label: tr('vig_y'),
              value: _page.vignetteY,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.vignetteY = v)),
          _EffectControl.slider(
              label: tr('vig_center'),
              value: _page.vignetteCenter,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _page.vignetteCenter = v)),
          _EffectControl.segmented(
            label: tr('vig_shape'),
            options: [
              tr('vig_shape_circle'),
              tr('vig_shape_ellipse'),
              tr('vig_shape_rect'),
            ],
            selectedIndex: _page.vignetteShape,
            onSelected: (i) => setState(() => _page.vignetteShape = i),
          ),
          _EffectControl.chips(
            label: tr('vig_color'),
            options: [
              tr('vig_color_black'),
              tr('vig_color_white'),
              tr('vig_color_custom'),
            ],
            selectedIndex: _page.vignetteColor == 0xFF000000
                ? 0
                : _page.vignetteColor == 0xFFFFFFFF
                    ? 1
                    : 2,
            onSelected: (i) async {
              if (i == 0) {
                setState(() => _page.vignetteColor = 0xFF000000);
              } else if (i == 1) {
                setState(() => _page.vignetteColor = 0xFFFFFFFF);
              } else {
                final c = await _pickColor(Color(_page.vignetteColor));
                if (c != null) {
                  setState(() => _page.vignetteColor = c.toARGB32());
                }
              }
            },
          ),
        ],
      ),
      _EffectGroup(
        icon: Icons.show_chart,
        title: tr('curves'),
        description: tr('curves_desc'),
        controls: () => [
          _EffectControl.slider(
              label: '${tr('curves_master')} · ${tr('shadows')}',
              value: _page.cMasterS,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cMasterS = v)),
          _EffectControl.slider(
              label: '${tr('curves_master')} · ${tr('midtones')}',
              value: _page.cMasterM,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cMasterM = v)),
          _EffectControl.slider(
              label: '${tr('curves_master')} · ${tr('highlights')}',
              value: _page.cMasterH,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cMasterH = v)),
          _EffectControl.slider(
              label: '${tr('curves_red')} · ${tr('shadows')}',
              value: _page.cRedS,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cRedS = v)),
          _EffectControl.slider(
              label: '${tr('curves_red')} · ${tr('midtones')}',
              value: _page.cRedM,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cRedM = v)),
          _EffectControl.slider(
              label: '${tr('curves_red')} · ${tr('highlights')}',
              value: _page.cRedH,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cRedH = v)),
          _EffectControl.slider(
              label: '${tr('curves_green')} · ${tr('shadows')}',
              value: _page.cGreenS,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cGreenS = v)),
          _EffectControl.slider(
              label: '${tr('curves_green')} · ${tr('midtones')}',
              value: _page.cGreenM,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cGreenM = v)),
          _EffectControl.slider(
              label: '${tr('curves_green')} · ${tr('highlights')}',
              value: _page.cGreenH,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cGreenH = v)),
          _EffectControl.slider(
              label: '${tr('curves_blue')} · ${tr('shadows')}',
              value: _page.cBlueS,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cBlueS = v)),
          _EffectControl.slider(
              label: '${tr('curves_blue')} · ${tr('midtones')}',
              value: _page.cBlueM,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cBlueM = v)),
          _EffectControl.slider(
              label: '${tr('curves_blue')} · ${tr('highlights')}',
              value: _page.cBlueH,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.cBlueH = v)),
        ],
      ),
      _EffectGroup(
        icon: Icons.palette_outlined,
        title: tr('selective'),
        description: tr('selective_desc'),
        controls: () => [
          _EffectControl.slider(
              label: tr('sel_hue'),
              value: _page.selectiveHue,
              min: 0,
              max: 360,
              onChanged: (v) => setState(() => _page.selectiveHue = v)),
          _EffectControl.slider(
              label: tr('sel_range'),
              value: _page.selectiveRange,
              min: 0,
              max: 180,
              onChanged: (v) => setState(() => _page.selectiveRange = v)),
          _EffectControl.slider(
              label: tr('sel_feather'),
              value: _page.selectiveFeather,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _page.selectiveFeather = v)),
          _EffectControl.slider(
              label: tr('sel_amount'),
              value: _page.selectiveAmount,
              min: -100,
              max: 100,
              onChanged: (v) => setState(() => _page.selectiveAmount = v)),
        ],
      ),
      _EffectGroup(
        icon: Icons.details,
        title: tr('sharpness'),
        description: tr('sharpness_desc'),
        controls: () => [
          _EffectControl.slider(
              label: tr('sharp_amount'),
              value: _page.sharpnessAmount,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _page.sharpnessAmount = v)),
          _EffectControl.slider(
              label: tr('sharp_radius'),
              value: _page.sharpnessRadius,
              min: 1,
              max: 10,
              onChanged: (v) => setState(() => _page.sharpnessRadius = v)),
          _EffectControl.slider(
              label: tr('sharp_threshold'),
              value: _page.sharpnessThreshold,
              min: 0,
              max: 100,
              onChanged: (v) =>
                  setState(() => _page.sharpnessThreshold = v)),
        ],
      ),
    ];
  }

  Future<void> _openEffectGroup(_EffectGroup group) async {
    final controls = group.controls();
    final originals = <double>[];
    for (final c in controls) {
      if (c.kind == _CtrlKind.slider) originals.add(c.value!);
    }
    bool showOriginal = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final current = group.controls();
            return SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.85,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Theme.of(ctx)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                      child: Row(
                        children: [
                          Icon(group.icon, size: 26),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              group.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTapDown: (_) {
                              setSheetState(() => showOriginal = true);
                              for (int i = 0;
                                  i < current.length && i < originals.length;
                                  i++) {
                                final c = current[i];
                                if (c.kind == _CtrlKind.slider) {
                                  c.onChanged!(originals[i]);
                                }
                              }
                            },
                            onTapUp: (_) {
                              setSheetState(() => showOriginal = false);
                              for (final c in current) {
                                if (c.kind == _CtrlKind.slider) {
                                  c.onChanged!(c.value!);
                                }
                              }
                              setSheetState(() {});
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: showOriginal
                                    ? Theme.of(ctx)
                                        .colorScheme
                                        .primary
                                        .withValues(alpha: 0.3)
                                    : Theme.of(ctx).scaffoldBackgroundColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.compare_outlined,
                                  size: 22),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          group.description,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(ctx)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                    ),
                    if (group.presets != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: Row(
                          children: [
                            Text(
                              '${tr('auto')}:',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _presetChip(
                                tr('soft'),
                                () => _applyPreset(
                                    group, 0, current, setSheetState)),
                            const SizedBox(width: 6),
                            _presetChip(
                                tr('standard'),
                                () => _applyPreset(
                                    group, 1, current, setSheetState)),
                            const SizedBox(width: 6),
                            _presetChip(
                                tr('strong'),
                                () => _applyPreset(
                                    group, 2, current, setSheetState)),
                          ],
                        ),
                      ),
                    Divider(
                      height: 1,
                      color: Theme.of(ctx)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.1),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: Column(
                          children: [
                            for (final c in current)
                              _renderControl(c, () => setSheetState(() {})),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              TextButton.icon(
                                icon: const Icon(Icons.copy_all_outlined,
                                    size: 18),
                                label: Text(tr('apply_all')),
                                onPressed: () {
                                  _applyToAllPages();
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(
                                      content: Text(tr('apply_all')),
                                      duration:
                                          const Duration(milliseconds: 800),
                                    ),
                                  );
                                },
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () {
                                  for (int i = 0;
                                      i < current.length &&
                                          i < originals.length;
                                      i++) {
                                    final c = current[i];
                                    if (c.kind == _CtrlKind.slider) {
                                      c.onChanged!(originals[i]);
                                    }
                                  }
                                  setSheetState(() {});
                                },
                                child: Text(tr('cancel')),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: () => Navigator.pop(ctx),
                                style: FilledButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xFF3DDC84),
                                  foregroundColor: Colors.black,
                                ),
                                child: Text(tr('ok')),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              TextButton.icon(
                                icon:
                                    const Icon(Icons.restart_alt, size: 18),
                                label: Text(tr('reset')),
                                onPressed: () {
                                  for (final c in current) {
                                    if (c.kind == _CtrlKind.slider) {
                                      c.onChanged!(0);
                                    }
                                  }
                                  setSheetState(() {});
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _presetChip(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.15),
          ),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }

  void _applyPreset(
      _EffectGroup group,
      int index,
      List<_EffectControl> current,
      void Function(void Function()) setSheetState) {
    final presets = group.presets?.call();
    if (presets == null || index >= presets.length) return;
    final values = presets[index].values.toList();
    int vi = 0;
    for (final c in current) {
      if (c.kind == _CtrlKind.slider && vi < values.length) {
        c.onChanged!(values[vi]);
        vi++;
      }
    }
    setSheetState(() {});
  }

  void _applyToAllPages() {
    final src = _page.snapshot();
    for (int i = 0; i < _pages.length; i++) {
      if (i == _currentPageIndex) continue;
      final dst = _pages[i];
      dst.warmth = src.warmth;
      dst.tint = src.tint;
      dst.tintGreen = src.tintGreen;
      dst.satMaster = src.satMaster;
      dst.satRed = src.satRed;
      dst.satGreen = src.satGreen;
      dst.satBlue = src.satBlue;
      dst.hue = src.hue;
      dst.hueShadows = src.hueShadows;
      dst.hueHighlights = src.hueHighlights;
      dst.vibrance = src.vibrance;
      dst.vibranceSkin = src.vibranceSkin;
      dst.grainAmount = src.grainAmount;
      dst.grainSize = src.grainSize;
      dst.grainContrast = src.grainContrast;
      dst.chromaAmount = src.chromaAmount;
      dst.chromaAngle = src.chromaAngle;
      dst.chromaRadius = src.chromaRadius;
      dst.chromaRadial = src.chromaRadial;
      dst.vignetteAmount = src.vignetteAmount;
      dst.vignetteRadius = src.vignetteRadius;
      dst.vignetteSoftness = src.vignetteSoftness;
      dst.vignetteRoundness = src.vignetteRoundness;
      dst.vignetteX = src.vignetteX;
      dst.vignetteY = src.vignetteY;
      dst.vignetteCenter = src.vignetteCenter;
      dst.vignetteColor = src.vignetteColor;
      dst.vignetteShape = src.vignetteShape;
      dst.sharpnessAmount = src.sharpnessAmount;
      dst.sharpnessRadius = src.sharpnessRadius;
      dst.sharpnessThreshold = src.sharpnessThreshold;
      dst.selectiveHue = src.selectiveHue;
      dst.selectiveRange = src.selectiveRange;
      dst.selectiveAmount = src.selectiveAmount;
      dst.selectiveFeather = src.selectiveFeather;
      dst.cMasterS = src.cMasterS;
      dst.cMasterM = src.cMasterM;
      dst.cMasterH = src.cMasterH;
      dst.cRedS = src.cRedS;
      dst.cRedM = src.cRedM;
      dst.cRedH = src.cRedH;
      dst.cGreenS = src.cGreenS;
      dst.cGreenM = src.cGreenM;
      dst.cGreenH = src.cGreenH;
      dst.cBlueS = src.cBlueS;
      dst.cBlueM = src.cBlueM;
      dst.cBlueH = src.cBlueH;
      dst.inverted = src.inverted;
    }
    setState(() {});
  }

  Widget _renderControl(_EffectControl c, VoidCallback refresh) {
    switch (c.kind) {
      case _CtrlKind.slider:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      c.label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      c.value!.round().toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 8),
                  overlayShape:
                      const RoundSliderOverlayShape(overlayRadius: 16),
                ),
                child: Slider(
                  value: c.value!.clamp(c.min!, c.max!),
                  min: c.min!,
                  max: c.max!,
                  onChanged: (v) {
                    c.onChanged!(v);
                    refresh();
                  },
                ),
              ),
            ],
          ),
        );
      case _CtrlKind.segmented:
      case _CtrlKind.chips:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (int i = 0; i < c.options!.length; i++)
                    InkWell(
                      onTap: () {
                        c.onSelected!(i);
                        refresh();
                      },
                      borderRadius: BorderRadius.circular(
                          c.kind == _CtrlKind.chips ? 20 : 8),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: c.kind == _CtrlKind.chips ? 14 : 12,
                            vertical: c.kind == _CtrlKind.chips ? 7 : 8),
                        decoration: BoxDecoration(
                          color: c.selectedIndex == i
                              ? Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.25)
                              : Theme.of(context).scaffoldBackgroundColor,
                          border: Border.all(
                            color: c.selectedIndex == i
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.2),
                            width: c.selectedIndex == i ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(
                              c.kind == _CtrlKind.chips ? 20 : 8),
                        ),
                        child: Text(
                          c.options![i],
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
    }
  }

  Widget _morePanel() {
    final theme = Theme.of(context);
    final groups = _buildEffectGroups();
    final scale = _scaleFor(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.72,
        maxWidth: 260 * scale,
      ),
      child: Material(
        color: theme.cardColor,
        elevation: 8,
        borderRadius: BorderRadius.circular(16),
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
              horizontal: 10 * scale, vertical: 10 * scale),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                    4 * scale, 0, 4 * scale, 6 * scale),
                child: Text(
                  tr('more_title'),
                  style: TextStyle(
                    fontSize: 13 * scale,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ),
              _moreRow(
                icon: Icons.flip,
                label: tr('flip_h'),
                active: _page.flipH,
                onTap: () => setState(() => _page.flipH = !_page.flipH),
              ),
              _moreRow(
                icon: Icons.flip_camera_android,
                label: tr('flip_v'),
                active: _page.flipV,
                onTap: () => setState(() => _page.flipV = !_page.flipV),
              ),
              _moreRow(
                icon: _gridOn ? Icons.grid_on : Icons.grid_off,
                label: tr('grid'),
                active: _gridOn,
                onTap: _toggleGrid,
              ),
              _moreRow(
                icon: Icons.grid_4x4,
                label: '${tr('grid_size')}: ${_gridSize.toInt()} px',
                active: _gridOn,
                onTap: _toggleGrid,
              ),
              Slider(
                value: _gridSize.clamp(5, 300),
                min: 5,
                max: 300,
                divisions: 59,
                onChanged: _setGridSize,
              ),
              _moreRow(
                icon: Icons.invert_colors,
                label: tr('invert'),
                active: _page.inverted,
                onTap: () => setState(() => _page.inverted = !_page.inverted),
              ),
              Divider(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.1)),
              // Эффекты — с подписями.
              for (final g in groups)
                _moreRow(
                  icon: g.icon,
                  label: g.title,
                  subtitle: g.description,
                  active: _isGroupActive(g),
                  onTap: () {
                    setState(() => _moreOpen = false);
                    _openEffectGroup(g);
                  },
                ),
              Divider(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.1)),
              _moreRow(
                icon: Icons.layers_outlined,
                label: tr('z_above'),
                active: (_currentLayer?.zMode ?? 0) == 1,
                onTap: _selectedLayerExists ? _cycleZMode : null,
              ),
              _moreRow(
                icon: Icons.visibility_outlined,
                label: tr('visibility'),
                active: _currentLayer?.visible ?? false,
                onTap: _selectedLayerExists ? _toggleVisibility : null,
              ),
              _moreRow(
                icon: Icons.copy_outlined,
                label: tr('duplicate'),
                active: false,
                onTap: _selectedLayerExists
                    ? () => _duplicateLayer(_currentLayerIndex)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Строка пункта меню: иконка + название (+ описание) + индикатор.
  Widget _moreRow({
    required IconData icon,
    required String label,
    String? subtitle,
    required bool active,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    final disabled = onTap == null;
    return Material(
      color: active
          ? theme.colorScheme.primary.withValues(alpha: 0.15)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: 8 * scale, vertical: 9 * scale),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20 * scale,
                color: disabled
                    ? theme.colorScheme.onSurface.withValues(alpha: 0.3)
                    : active
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
              ),
              SizedBox(width: 10 * scale),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13 * scale,
                        color: disabled
                            ? theme.colorScheme.onSurface
                                .withValues(alpha: 0.4)
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 10 * scale,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.45),
                        ),
                      ),
                  ],
                ),
              ),
              if (active)
                Icon(
                  Icons.check,
                  size: 16 * scale,
                  color: theme.colorScheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isGroupActive(_EffectGroup g) {
    try {
      final cs = g.controls();
      for (final c in cs) {
        if (c.kind == _CtrlKind.slider && c.value!.abs() > 0.5) return true;
      }
    } catch (_) {}
    return false;
  }

  Widget _orientBar() {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    return Container(
      height: 136 * scale,
      color: theme.cardColor,
      padding: EdgeInsets.symmetric(horizontal: 8 * scale, vertical: 8 * scale),
      child: Row(
        children: [
          Expanded(
            child: HorizontalWheelScroll(
              controller: _orientBarScroll,
              child: Row(
              children: [
              for (int i = 0; i < _pages.length; i++)
                Builder(builder: (ctx) {
                final p = _pages[i];
                final selected = i == _currentPageIndex;
                final maxSide = 60.0 * scale;
                final w = p.aspect >= 1 ? maxSide : maxSide * p.aspect;
                final h = p.aspect >= 1 ? maxSide / p.aspect : maxSide;
                return GestureDetector(
                  onTap: () => setState(() => _currentPageIndex = i),
                  child: Container(
                    margin: EdgeInsets.only(right: 10 * scale),
                    padding: EdgeInsets.all(6 * scale),
                    decoration: BoxDecoration(
                      color: selected
                          ? theme.colorScheme.primary.withValues(alpha: 0.2)
                          : theme.scaffoldBackgroundColor,
                      border: Border.all(
                        color: selected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface
                                .withValues(alpha: 0.2),
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: maxSide,
                          child: Center(
                            child: Container(
                              width: w,
                              height: h,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: p.bg == BgColor.transparent &&
                                        !p.gradientOn
                                    ? const Checkerboard(cell: 4)
                                    : ColoredBox(
                                        color: p.gradientOn
                                            ? (p.gradientStops.isNotEmpty
                                                ? p.gradientStops.last.color
                                                : _bgColorOf(p))
                                            : _bgColorOf(p),
                                      ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 4 * scale),
                        Text(
                          '${p.width}×${p.height}',
                          style: TextStyle(fontSize: 10 * scale),
                        ),
                      ],
                    ),
                  ),
                );
                }),
              ],
            ),
            ),
          ),
          SizedBox(width: 8 * scale),
          IconButton(
            onPressed: _addOrientation,
            icon: const Icon(Icons.add_circle_outline),
            iconSize: 32 * scale,
            tooltip: tr('new_orientation'),
          ),
        ],
      ),
    );
  }

  Widget _orientActions() {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    return Container(
      height: 52 * scale,
      color: theme.cardColor,
      padding: EdgeInsets.symmetric(horizontal: 8 * scale),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            iconSize: 26 * scale,
            tooltip: tr('delete'),
            onPressed: _pages.length > 1
                ? () => _deleteOrientation(_currentPageIndex)
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.copy_outlined),
            iconSize: 26 * scale,
            tooltip: tr('duplicate'),
            onPressed: () => _duplicateOrientation(_currentPageIndex),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            iconSize: 26 * scale,
            tooltip: tr('rename'),
            onPressed: () => _renameOrientation(_currentPageIndex),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _settingsPanel() {
    final theme = Theme.of(context);
    return Container(
      color: theme.cardColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _settingsTabBar(),
          Flexible(
            child: _settingsTab == 'main'
                ? _settingsMainContent()
                : _settingsModelsContent(),
          ),
        ],
      ),
    );
  }

  Widget _settingsTabBar() {
    final scale = _scaleFor(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(12 * scale, 12 * scale, 12 * scale, 4),
      child: Row(
        children: [
          Expanded(
            child: _tabButton(
              label: tr('main_tab'),
              icon: Icons.tune,
              selected: _settingsTab == 'main',
              onTap: () => setState(() => _settingsTab = 'main'),
            ),
          ),
          SizedBox(width: 8 * scale),
          Expanded(
            child: _tabButton(
              label: tr('models_tab'),
              icon: Icons.phone_iphone,
              selected: _settingsTab == 'models',
              onTap: () => setState(() => _settingsTab = 'models'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10 * scale),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.2)
              : theme.scaffoldBackgroundColor,
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.2),
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18 * scale),
            SizedBox(width: 6 * scale),
            Text(label, style: TextStyle(fontSize: 13 * scale)),
          ],
        ),
      ),
    );
  }

  Widget _settingsMainContent() {
    final scale = _scaleFor(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(12 * scale, 8 * scale, 12 * scale, 12 * scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr('bg'), style: const TextStyle(fontWeight: FontWeight.w600)),
          SizedBox(height: 8 * scale),
          Row(
            children: [
              _colorSwatch(
                  color: Colors.white,
                  label: tr('white'),
                  selected: _page.bg == BgColor.white && !_page.gradientOn,
                  onTap: () => setState(() {
                        _page.bg = BgColor.white;
                        _page.gradientOn = false;
                      })),
              SizedBox(width: 6 * scale),
              _colorSwatch(
                  color: Colors.black,
                  label: tr('black'),
                  selected: _page.bg == BgColor.black && !_page.gradientOn,
                  onTap: () => setState(() {
                        _page.bg = BgColor.black;
                        _page.gradientOn = false;
                      })),
              SizedBox(width: 6 * scale),
              _colorSwatch(
                  color: Color(_page.customColor),
                  label: tr('custom'),
                  selected: _page.bg == BgColor.custom && !_page.gradientOn,
                  onTap: _pickBgCustom),
              SizedBox(width: 6 * scale),
              _colorSwatch(
                  color: Colors.transparent,
                  label: tr('transparent'),
                  selected:
                      _page.bg == BgColor.transparent && !_page.gradientOn,
                  onTap: () => setState(() {
                        _page.bg = BgColor.transparent;
                        _page.gradientOn = false;
                      }),
                  isTransparent: true),
            ],
          ),
          SizedBox(height: 8 * scale),
          InkWell(
            onTap: () {
              setState(() {
                _page.gradientOn = true;
              });
              _openGradientEditor();
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: EdgeInsets.all(10 * scale),
              decoration: BoxDecoration(
                color: _page.gradientOn
                    ? Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.15)
                    : Theme.of(context).scaffoldBackgroundColor,
                border: Border.all(
                  color: _page.gradientOn
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.2),
                  width: _page.gradientOn ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36 * scale,
                    height: 36 * scale,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      gradient: LinearGradient(
                        colors: _page.gradientStops.length >= 2
                            ? ([..._page.gradientStops]
                                  ..sort((a, b) => a.pos.compareTo(b.pos)))
                                .map((s) => s.color)
                                .toList()
                            : [
                                const Color(0xFF3DDC84),
                                const Color(0xFF10192B),
                              ],
                      ),
                    ),
                  ),
                  SizedBox(width: 10 * scale),
                  Text(tr('gradient'),
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                  const Spacer(),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
          SizedBox(height: 16 * scale),
          Row(
            children: [
              Text(tr('corner_value'),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              InkWell(
                onTap: () async {
                  final ctrl = TextEditingController(
                      text: _page.corner.toInt().toString());
                  final v = await showDialog<String>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(tr('corner_value')),
                      content: TextField(
                        controller: ctrl,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                      ),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(tr('cancel'))),
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, ctrl.text),
                            child: const Text('OK')),
                      ],
                    ),
                  );
                  if (v != null) {
                    final n = int.tryParse(v) ?? 0;
                    setState(() =>
                        _page.corner = n.toDouble().clamp(0, 500));
                  }
                },
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 12 * scale, vertical: 6 * scale),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${_page.corner.toInt()}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: _page.corner.clamp(0, 500),
            min: 0,
            max: 500,
            onChanged: (v) => setState(() => _page.corner = v),
          ),
          SizedBox(height: 8 * scale),
          Divider(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.1)),
          Row(
            children: [
              Text(tr('frame'),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              Switch.adaptive(
                value: _page.frameOn,
                onChanged: (v) => setState(() => _page.frameOn = v),
              ),
            ],
          ),
          if (_page.frameOn) ...[
            Row(
              children: [
                Text(tr('frame_color')),
                const Spacer(),
                GestureDetector(
                  onTap: _pickFrameColor,
                  child: Container(
                    width: 32 * scale,
                    height: 32 * scale,
                    decoration: BoxDecoration(
                      color: _page.frameColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.black26),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8 * scale),
            Row(
              children: [
                Text('${tr('thickness')}: ${_page.frameThickness.toInt()}',
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                const Spacer(),
                InkWell(
                  onTap: () async {
                    final ctrl = TextEditingController(
                        text: _page.frameThickness.toInt().toString());
                    final v = await showDialog<String>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(tr('thickness')),
                        content: TextField(
                          controller: ctrl,
                          autofocus: true,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                        ),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text(tr('cancel'))),
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, ctrl.text),
                              child: const Text('OK')),
                        ],
                      ),
                    );
                    if (v != null) {
                      final n = int.tryParse(v) ?? 1;
                      setState(() =>
                          _page.frameThickness = n.toDouble().clamp(1, 50));
                    }
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 12 * scale, vertical: 6 * scale),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${_page.frameThickness.toInt()}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: _page.frameThickness.clamp(1, 50),
              min: 1,
              max: 50,
              onChanged: (v) => setState(() => _page.frameThickness = v),
            ),
            Text('${tr('opacity')}: ${(_page.frameOpacity * 100).toInt()}%'),
            Slider(
              value: _page.frameOpacity,
              min: 0,
              max: 1,
              onChanged: (v) => setState(() => _page.frameOpacity = v),
            ),
            SizedBox(height: 12 * scale),
            Divider(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.1)),
            Text(tr('frame_border'),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            SizedBox(height: 6 * scale),
            Row(
              children: [
                _fbBtn(0, tr('fb_none')),
                SizedBox(width: 6 * scale),
                _fbBtn(1, tr('fb_double')),
                SizedBox(width: 6 * scale),
                _fbBtn(2, tr('fb_left')),
                SizedBox(width: 6 * scale),
                _fbBtn(3, tr('fb_right')),
              ],
            ),
            if (_page.frameBorderMode != 0) ...[
              SizedBox(height: 8 * scale),
              Row(
                children: [
                  Text(tr('fb_color')),
                  const Spacer(),
                  GestureDetector(
                    onTap: _pickFrameBorderColor,
                    child: Container(
                      width: 32 * scale,
                      height: 32 * scale,
                      decoration: BoxDecoration(
                        color: _page.frameBorderColor,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.black26),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4 * scale),
              Text(
                  '${tr('fb_thickness')}: ${_page.frameBorderThickness.toInt()}'),
              Slider(
                value: _page.frameBorderThickness.clamp(1, 50),
                min: 1,
                max: 50,
                onChanged: (v) =>
                    setState(() => _page.frameBorderThickness = v),
              ),
              Text(
                  '${tr('fb_opacity')}: ${(_page.frameBorderOpacity * 100).toInt()}%'),
              Slider(
                value: _page.frameBorderOpacity,
                min: 0,
                max: 1,
                onChanged: (v) =>
                    setState(() => _page.frameBorderOpacity = v),
              ),
              Text('${tr('fb_corner')}: ${_page.frameBorderCorner.toInt()}'),
              Slider(
                value: _page.frameBorderCorner.clamp(0, 500),
                min: 0,
                max: 500,
                onChanged: (v) =>
                    setState(() => _page.frameBorderCorner = v),
              ),
            ],
          ],
          SizedBox(height: 16 * scale),
          Text(tr('format'),
              style: const TextStyle(fontWeight: FontWeight.w600)),
          SizedBox(height: 8 * scale),
          HorizontalWheelScroll(
            controller: _formatsScroll,
            child: Row(
              children: [
                for (final f in ExportFormat.values) ...[
                  _formatCard(f),
                  SizedBox(width: 8 * scale),
                ],
              ],
            ),
          ),
          SizedBox(height: 16 * scale),
          Row(
            children: [
              IconButton(
                onPressed: _resetSettings,
                icon: const Icon(Icons.restart_alt),
                iconSize: 28 * scale,
                tooltip: tr('reset'),
              ),
              SizedBox(width: 8 * scale),
              Expanded(
                child: OutlinedButton(
                  onPressed: _cancelSettings,
                  child: Text(tr('cancel')),
                ),
              ),
              SizedBox(width: 8 * scale),
              Expanded(
                child: FilledButton(
                  onPressed: _saveSettings,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF3DDC84),
                    foregroundColor: Colors.black,
                  ),
                  child: Text(tr('save')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fbBtn(int mode, String label) {
    final selected = _page.frameBorderMode == mode;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _page.frameBorderMode = mode),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)
                : Theme.of(context).scaffoldBackgroundColor,
            border: Border.all(
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.2),
              width: selected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(label,
              style: const TextStyle(fontSize: 11),
              textAlign: TextAlign.center),
        ),
      ),
    );
  }

  Future<void> _openGradientEditor() async {
    final theme = Theme.of(context);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setS) {
            return SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.85),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(tr('gradient_editor'),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    Container(
                      height: 60,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.black26),
                        gradient: _page.gradientStops.length >= 2
                            ? LinearGradient(
                                colors: ([..._page.gradientStops]
                                      ..sort((a, b) =>
                                          a.pos.compareTo(b.pos)))
                                    .map((s) => s.color)
                                    .toList(),
                                stops: ([..._page.gradientStops]
                                      ..sort((a, b) =>
                                          a.pos.compareTo(b.pos)))
                                    .map((s) =>
                                        s.pos.clamp(0.0, 1.0).toDouble())
                                    .toList(),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                            child: _typeBtn(ctx, 0, tr('linear'), setS)),
                        const SizedBox(width: 6),
                        Expanded(
                            child: _typeBtn(ctx, 1, tr('radial'), setS)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('${tr('angle')}: ${_page.gradientAngle.toInt()}°'),
                    Slider(
                      value: _page.gradientAngle,
                      min: 0,
                      max: 360,
                      onChanged: (v) {
                        setState(() => _page.gradientAngle = v);
                        setS(() {});
                      },
                    ),
                    if (_page.gradientType == 1) ...[
                      Text(
                          '${tr('center')}: ${(_page.gradientCenterX * 100).toInt()}% / ${(_page.gradientCenterY * 100).toInt()}%'),
                      Slider(
                        value: _page.gradientCenterX,
                        min: 0,
                        max: 1,
                        onChanged: (v) {
                          setState(() => _page.gradientCenterX = v);
                          setS(() {});
                        },
                      ),
                      Slider(
                        value: _page.gradientCenterY,
                        min: 0,
                        max: 1,
                        onChanged: (v) {
                          setState(() => _page.gradientCenterY = v);
                          setS(() {});
                        },
                      ),
                    ],
                    Divider(
                        color: Colors.grey.withValues(alpha: 0.15),
                        height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Text(tr('stops'),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () {
                              setState(() {
                                _page.gradientStops.add(
                                    _GradStop(0.5, const Color(0xFFFFFFFF)));
                              });
                              setS(() {});
                            },
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _page.gradientStops.length,
                        itemBuilder: (_, i) {
                          final s = _page.gradientStops[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    final c = await _pickColor(s.color);
                                    if (c != null) {
                                      setState(() => s.color = c);
                                      setS(() {});
                                    }
                                  },
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: s.color,
                                      borderRadius: BorderRadius.circular(8),
                                      border:
                                          Border.all(color: Colors.black26),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Slider(
                                    value: s.pos.clamp(0, 1),
                                    min: 0,
                                    max: 1,
                                    onChanged: (v) {
                                      setState(() => s.pos = v);
                                      setS(() {});
                                    },
                                  ),
                                ),
                                Text('${(s.pos * 100).toInt()}%',
                                    style: const TextStyle(fontSize: 11)),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      size: 20),
                                  onPressed: _page.gradientStops.length > 2
                                      ? () {
                                          setState(() => _page
                                              .gradientStops
                                              .removeAt(i));
                                          setS(() {});
                                        }
                                      : null,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: FilledButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF3DDC84),
                          foregroundColor: Colors.black,
                        ),
                        child: Text(tr('ok')),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _typeBtn(BuildContext ctx, int type, String label,
      void Function(void Function()) setS) {
    final sel = _page.gradientType == type;
    return InkWell(
      onTap: () {
        setState(() => _page.gradientType = type);
        setS(() {});
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: sel
              ? Theme.of(ctx).colorScheme.primary.withValues(alpha: 0.2)
              : Theme.of(ctx).scaffoldBackgroundColor,
          border: Border.all(
            color: sel
                ? Theme.of(ctx).colorScheme.primary
                : Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.2),
            width: sel ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(label, style: const TextStyle(fontSize: 13)),
      ),
    );
  }

  Widget _settingsModelsContent() {
    final scale = _scaleFor(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(12 * scale, 8 * scale, 12 * scale, 12 * scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _modelGroup(tr('android_phones'), _androidPhones),
          SizedBox(height: 16 * scale),
          _modelGroup(tr('apple_phones'), _applePhones),
          SizedBox(height: 16 * scale),
          _modelGroup(tr('tablets'), _tablets),
          SizedBox(height: 16 * scale),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _cancelSettings,
                  child: Text(tr('cancel')),
                ),
              ),
              SizedBox(width: 8 * scale),
              Expanded(
                child: FilledButton(
                  onPressed: _saveSettings,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF3DDC84),
                    foregroundColor: Colors.black,
                  ),
                  child: Text(tr('save')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _modelGroup(String title, List<Map<String, String>> models) {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14 * scale,
            color: theme.colorScheme.primary,
          ),
        ),
        SizedBox(height: 8 * scale),
        Wrap(
          spacing: 8 * scale,
          runSpacing: 8 * scale,
          children: [
            for (final m in models)
              _deviceChip(id: m['id']!, name: m['name']!),
          ],
        ),
      ],
    );
  }

  Widget _deviceChip({required String id, required String name}) {
    final theme = Theme.of(context);
    final selected = _selectedDeviceId == id;
    final scale = _scaleFor(context);
    return InkWell(
      onTap: () => setState(() => _selectedDeviceId = id),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: 12 * scale, vertical: 8 * scale),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.2)
              : theme.scaffoldBackgroundColor,
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.2),
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(name, style: TextStyle(fontSize: 12 * scale)),
      ),
    );
  }

  Widget _formatCard(ExportFormat f) {
    final theme = Theme.of(context);
    final selected = _format == f;
    final label = f.name.toUpperCase();
    final scale = _scaleFor(context);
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
        width: 72 * scale,
        padding: EdgeInsets.symmetric(vertical: 10 * scale),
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
            Icon(icon, size: 24 * scale),
            SizedBox(height: 4 * scale),
            Text(label, style: TextStyle(fontSize: 11 * scale)),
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
    final scale = _scaleFor(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8 * scale),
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
                width: 28 * scale,
                height: 28 * scale,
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
              SizedBox(height: 4 * scale),
              Text(
                label,
                style: TextStyle(fontSize: 10 * scale),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _layersBar() {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    return Container(
      color: theme.cardColor,
      padding: EdgeInsets.fromLTRB(8 * scale, 8 * scale, 8 * scale, 0),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                tr('frame_border'),
                style: TextStyle(
                    fontSize: 12 * scale, fontWeight: FontWeight.w600),
              ),
              SizedBox(width: 8 * scale),
              _fbSmallBtn(0, tr('fb_none')),
              _fbSmallBtn(1, tr('fb_double')),
              _fbSmallBtn(2, tr('fb_left')),
              _fbSmallBtn(3, tr('fb_right')),
            ],
          ),
          SizedBox(height: 6 * scale),
          SizedBox(
            height: 84 * scale,
            child: Row(
              children: [
                Expanded(
                  child: ReorderableListView.builder(
                    scrollDirection: Axis.horizontal,
                    scrollController: _layersScroll,
                    buildDefaultDragHandles: false,
                    itemCount: _layers.length,
                    // ignore: deprecated_member_use
                    onReorder: (oldI, newI) => _onLayerReorder(oldI, newI),
                    itemBuilder: (ctx, i) {
                      final l = _layers[_layers.length - 1 - i];
                      final selected =
                          _layers.length - 1 - i == _currentLayerIndex;
                      return ReorderableDelayedDragStartListener(
                        key: ValueKey(l.id),
                        index: i,
                        child: GestureDetector(
                          onTap: () => _selectLayer(_layers.length - 1 - i),
                          child: Container(
                            width: 64 * scale,
                            margin: EdgeInsets.only(right: 8 * scale),
                            decoration: BoxDecoration(
                              color: selected
                                  ? theme.colorScheme.primary
                                      .withValues(alpha: 0.2)
                                  : theme.scaffoldBackgroundColor,
                              border: Border.all(
                                color: selected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface
                                        .withValues(alpha: 0.2),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 30 * scale,
                                  height: 30 * scale,
                                  child: CustomPaint(
                                    painter: l.type == 'frame'
                                        ? _FrameIconPainter(l)
                                        : l.type == 'border'
                                            ? _BorderIconPainter(l)
                                            : _MainIconPainter(l),
                                  ),
                                ),
                                if (!l.visible)
                                  Icon(Icons.visibility_off,
                                      size: 12 * scale, color: Colors.red),
                                SizedBox(height: 2 * scale),
                                Text(
                                  l.name,
                                  style: TextStyle(fontSize: 9 * scale),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                IconButton(
                  onPressed: _addBorderLayer,
                  icon: const Icon(Icons.border_outer),
                  iconSize: 28 * scale,
                  tooltip: tr('new_border'),
                ),
                IconButton(
                  onPressed: _addLayer,
                  icon: const Icon(Icons.add_circle_outline),
                  iconSize: 32 * scale,
                  tooltip: tr('new_layer'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fbSmallBtn(int mode, String label) {
    final selected = _page.frameBorderMode == mode;
    final scale = _scaleFor(context);
    return Padding(
      padding: EdgeInsets.only(right: 4 * scale),
      child: InkWell(
        onTap: () => setState(() => _page.frameBorderMode = mode),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: EdgeInsets.symmetric(
              horizontal: 8 * scale, vertical: 4 * scale),
          decoration: BoxDecoration(
            color: selected
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.25)
                : Theme.of(context).scaffoldBackgroundColor,
            border: Border.all(
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.2),
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(label, style: TextStyle(fontSize: 10 * scale)),
        ),
      ),
    );
  }

  Widget _layersActions() {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    return Container(
      height: 52 * scale,
      color: theme.cardColor,
      padding: EdgeInsets.symmetric(horizontal: 8 * scale),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            iconSize: 26 * scale,
            tooltip: tr('delete'),
            onPressed: _selectedLayerExists
                ? () => _deleteLayer(_currentLayerIndex)
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.copy_outlined),
            iconSize: 26 * scale,
            tooltip: tr('duplicate'),
            onPressed: _selectedLayerExists
                ? () => _duplicateLayer(_currentLayerIndex)
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            iconSize: 26 * scale,
            tooltip: tr('rename'),
            onPressed: _selectedLayerExists
                ? () => _renameLayer(_currentLayerIndex)
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.tune),
            iconSize: 26 * scale,
            tooltip: tr('layer_props'),
            onPressed: _selectedLayerExists
                ? () => _openLayerProps(_currentLayer!)
                : null,
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.layers_outlined),
            iconSize: 26 * scale,
            tooltip: tr('z_above'),
            onPressed: _selectedLayerExists ? _cycleZMode : null,
            color: (_currentLayer?.zMode ?? 0) == 1
                ? null
                : theme.colorScheme.primary,
          ),
          IconButton(
            icon: Icon(
              (_currentLayer?.visible ?? true)
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            iconSize: 26 * scale,
            tooltip: tr('visibility'),
            onPressed: _selectedLayerExists ? _toggleVisibility : null,
          ),
          IconButton(
            icon: const Icon(Icons.ios_share),
            iconSize: 26 * scale,
            tooltip: tr('make_object'),
            onPressed: _page.frameOn ? _makeFrameLayer : null,
          ),
        ],
      ),
    );
  }

  Future<void> _openLayerProps(_Layer l) async {
    final theme = Theme.of(context);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setS) {
            return SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.85),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      if (l.type == 'frame' || l.type == 'border') ...[
                        Text('X: ${l.offsetX.toInt()}'),
                        Slider(
                          value: l.offsetX.clamp(-500, 500),
                          min: -500,
                          max: 500,
                          onChanged: (v) {
                            setState(() => l.offsetX = v);
                            setS(() {});
                          },
                        ),
                        Text('Y: ${l.offsetY.toInt()}'),
                        Slider(
                          value: l.offsetY.clamp(-500, 500),
                          min: -500,
                          max: 500,
                          onChanged: (v) {
                            setState(() => l.offsetY = v);
                            setS(() {});
                          },
                        ),
                      ],
                      if (l.type == 'frame') ...[
                        Text('${tr('thickness')}: ${l.frameThickness.toInt()}'),
                        Slider(
                          value: l.frameThickness.clamp(1, 100),
                          min: 1,
                          max: 100,
                          onChanged: (v) {
                            setState(() => l.frameThickness = v);
                            setS(() {});
                          },
                        ),
                        Text('${tr('corner_value')}: ${l.frameCorner.toInt()}'),
                        Slider(
                          value: l.frameCorner.clamp(0, 500),
                          min: 0,
                          max: 500,
                          onChanged: (v) {
                            setState(() => l.frameCorner = v);
                            setS(() {});
                          },
                        ),
                        Text(
                            '${tr('opacity')}: ${(l.frameOpacity * 100).toInt()}%'),
                        Slider(
                          value: l.frameOpacity,
                          min: 0,
                          max: 1,
                          onChanged: (v) {
                            setState(() => l.frameOpacity = v);
                            setS(() {});
                          },
                        ),
                        Row(
                          children: [
                            Text(tr('frame_color')),
                            const Spacer(),
                            GestureDetector(
                              onTap: () async {
                                final c = await _pickColor(l.frameColor);
                                if (c != null) {
                                  setState(() => l.frameColor = c);
                                  setS(() {});
                                }
                              },
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: l.frameColor,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.black26),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (l.type == 'border') ...[
                        Text(
                            '${tr('mode')}: ${[tr('none'), tr('double'), tr('fb_left'), tr('fb_right')][l.borderMode.clamp(0, 3)]}'),
                        Row(
                          children: [
                            for (int m = 0; m < 4; m++)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: OutlinedButton(
                                    onPressed: () {
                                      setState(() => l.borderMode = m);
                                      setS(() {});
                                    },
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: l.borderMode == m
                                          ? theme.colorScheme.primary
                                              .withValues(alpha: 0.2)
                                          : null,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 4),
                                    ),
                                    child: Text(
                                      [
                                        tr('none'),
                                        tr('double'),
                                        tr('fb_left'),
                                        tr('fb_right'),
                                      ][m],
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                            '${tr('fb_thickness')}: ${l.borderThickness.toInt()}'),
                        Slider(
                          value: l.borderThickness.clamp(1, 50),
                          min: 1,
                          max: 50,
                          onChanged: (v) {
                            setState(() => l.borderThickness = v);
                            setS(() {});
                          },
                        ),
                        Text('${tr('fb_corner')}: ${l.borderCorner.toInt()}'),
                        Slider(
                          value: l.borderCorner.clamp(0, 500),
                          min: 0,
                          max: 500,
                          onChanged: (v) {
                            setState(() => l.borderCorner = v);
                            setS(() {});
                          },
                        ),
                        Text(
                            '${tr('fb_opacity')}: ${(l.borderOpacity * 100).toInt()}%'),
                        Slider(
                          value: l.borderOpacity,
                          min: 0,
                          max: 1,
                          onChanged: (v) {
                            setState(() => l.borderOpacity = v);
                            setS(() {});
                          },
                        ),
                        Row(
                          children: [
                            Text(tr('fb_color')),
                            const Spacer(),
                            GestureDetector(
                              onTap: () async {
                                final c = await _pickColor(l.borderColor);
                                if (c != null) {
                                  setState(() => l.borderColor = c);
                                  setS(() {});
                                }
                              },
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: l.borderColor,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.black26),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF3DDC84),
                            foregroundColor: Colors.black,
                          ),
                          child: Text(tr('ok')),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _fab() {
    final scale = _scaleFor(context);
    final size = 60 * scale;
    return AnimatedBuilder(
      animation: _panelAnim,
      builder: (ctx, _) {
        final t = _panelAnim.value;
        final theme = Theme.of(ctx);
        return Material(
          color: t < 0.5 ? const Color(0xFF3DDC84) : Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _togglePanel,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(
                t < 0.5 ? Icons.add : Icons.close,
                size: 36 * scale,
                color: t < 0.5
                    ? Colors.black
                    : theme.colorScheme.onSurface.withValues(alpha: 0.85),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _bottomPanel() {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    return AnimatedBuilder(
      animation: _panelAnim,
      builder: (ctx, _) {
        final t = _panelAnim.value;
        final baseHeight = 88.0 * scale;
        final fullHeight = MediaQuery.of(context).size.height * 0.5;
        final h = baseHeight + (fullHeight - baseHeight) * t;
        return Container(
          height: h,
          decoration: BoxDecoration(
            color: theme.cardColor,
            border: Border(
              top: BorderSide(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
              ),
            ),
          ),
          child: ClipRect(
            child: t < 0.05 ? _collapsedBar() : _expandedPanel(t),
          ),
        );
      },
    );
  }

  Widget _collapsedBar() {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          10 * scale, 8 * scale, 10 * scale, 10 * scale),
      child: Row(
        children: [
          _barButton(icon: Icons.undo, tooltip: tr('undo'), onTap: _undo),
          SizedBox(width: 2 * scale),
          _barButton(icon: Icons.redo, tooltip: tr('redo'), onTap: _redo),
          SizedBox(width: 8 * scale),
          Container(
            width: 1,
            height: 24 * scale,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.15),
          ),
          SizedBox(width: 8 * scale),
          _orientationBox(),
          SizedBox(width: 6 * scale),
          _listBox(),
          const Spacer(),
          // «+» рисуется FAB-ом поверх панели — оставляем место.
          SizedBox(width: 76 * scale),          _barButton(
            icon: Icons.layers_outlined,
            tooltip: tr('layers'),
            onTap: () => setState(() {
              _layersOpen = !_layersOpen;
              if (_layersOpen) {
                _settingsOpen = false;
                _orientOpen = false;
              }
            }),
            active: _layersOpen,
          ),
          SizedBox(width: 2 * scale),
          _barButton(
            icon: Icons.more_vert,
            tooltip: tr('more_title'),
            onTap: () => setState(() => _moreOpen = !_moreOpen),
            active: _moreOpen,
          ),
        ],
      ),
    );
  }

  Widget _listBox() {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    return Tooltip(
      message: tr('layers_list'),
      child: Material(
        color: _listOpen
            ? theme.colorScheme.primary.withValues(alpha: 0.15)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => setState(() => _listOpen = !_listOpen),
          child: SizedBox(
            width: 42 * scale,
            height: 42 * scale,
            child: Icon(
              Icons.format_list_bulleted,
              size: 22 * scale,
              color: _listOpen ? theme.colorScheme.primary : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _orientationBox() {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    return Tooltip(
      message: tr('orientation'),
      child: Material(
        color: _orientOpen
            ? theme.colorScheme.primary.withValues(alpha: 0.15)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => setState(() {
            _orientOpen = !_orientOpen;
            if (_orientOpen) {
              _settingsOpen = false;
              _layersOpen = false;
            }
          }),
          child: SizedBox(
            width: 42 * scale,
            height: 42 * scale,
            child: Icon(
              Icons.aspect_ratio,
              size: 22 * scale,
              color: _orientOpen ? theme.colorScheme.primary : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _barButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool active = false,
  }) {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active
            ? theme.colorScheme.primary.withValues(alpha: 0.15)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: SizedBox(
            width: 42 * scale,
            height: 42 * scale,
            child: Icon(
              icon,
              size: 24 * scale,
              color: active
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.85),
            ),
          ),
        ),
      ),
    );
  }

  Widget _expandedPanel(double t) {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    return Opacity(
      opacity: t.clamp(0.0, 1.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _sidePanel == 'shapes'
                ? _shapesGrid()
                : _sidePanel == 'media'
                    ? _mediaGrid()
                    : Container(
                        margin: EdgeInsets.fromLTRB(12 * scale, 12 * scale,
                            8 * scale, 12 * scale),
                        decoration: BoxDecoration(
                          color: theme.scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
                0, 8 * scale, 8 * scale, 76 * scale),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _iconOnlyButton(
                    icon: Icons.category_outlined,
                    tooltip: tr('shape'),
                    active: _sidePanel == 'shapes',
                    label: tr('shape'),
                    onTap: _toggleShapePanel,
                  ),
                  _iconOnlyButton(
                    icon: Icons.perm_media_outlined,
                    tooltip: tr('media'),
                    active: _sidePanel == 'media',
                    label: tr('media'),
                    onTap: _toggleMediaPanel,
                  ),
                  _iconOnlyButton(
                      icon: Icons.widgets_outlined,
                      tooltip: tr('element'),
                      label: tr('element'),
                      onTap: () {}),
                  _iconOnlyButton(
                      icon: Icons.text_fields,
                      tooltip: tr('text'),
                      label: tr('text'),
                      onTap: () {}),
                  _iconOnlyButton(
                      icon: Icons.gesture,
                      tooltip: tr('vector'),
                      label: tr('vector'),
                      onTap: () {}),
                  _iconOnlyButton(
                      icon: Icons.grid_on,
                      tooltip: tr('pixel'),
                      label: tr('pixel'),
                      onTap: () {}),
                  _iconOnlyButton(
                      icon: Icons.auto_fix_high,
                      tooltip: tr('effects'),
                      label: tr('effects'),
                      onTap: () {}),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconOnlyButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    String? label,
    bool active = false,
  }) {
    final theme = Theme.of(context);
    final scale = _scaleFor(context);
    final s = 56 * scale;
    return Tooltip(
      message: tooltip,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 2 * scale),
        child: Material(
          color: active
              ? theme.colorScheme.primary.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: SizedBox(
              width: s,
              height: s + 14 * scale,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 24 * scale,
                    color: active ? theme.colorScheme.primary : null,
                  ),
                  if (label != null) ...[
                    SizedBox(height: 2 * scale),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 9 * scale,
                        color: active
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface
                                .withValues(alpha: 0.65),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrientationSheet extends StatefulWidget {
  final String lang;
  final BgColor lastBg;
  final int lastCustom;
  const _OrientationSheet({
    required this.lang,
    required this.lastBg,
    required this.lastCustom,
  });

  @override
  State<_OrientationSheet> createState() => _OrientationSheetState();
}

class _OrientationSheetState extends State<_OrientationSheet> {
  final _nameCtrl = TextEditingController();
  final _orientationSheetPresetsScroll = ScrollController();
  int _w = 1080;
  int _h = 1920;

  static const List<Map<String, int>> _presets = [
    {'w': 16, 'h': 9},
    {'w': 9, 'h': 16},
    {'w': 4, 'h': 5},
    {'w': 1, 'h': 1},
    {'w': 4, 'h': 3},
  ];

  static const Map<String, Map<String, String>> _t = {
    'ru': {
      'new_orientation': 'Новая ориентация',
      'name': 'Название',
      'orientation': 'Ориентация',
      'custom_size': 'Свой размер',
      'cancel': 'Отмена',
      'create': 'Создать',
    },
    'en': {
      'new_orientation': 'New orientation',
      'name': 'Name',
      'orientation': 'Orientation',
      'custom_size': 'Custom size',
      'cancel': 'Cancel',
      'create': 'Create',
    },
  };

  String tr(String key) => _t[widget.lang]?[key] ?? key;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _orientationSheetPresetsScroll.dispose();
    super.dispose();
  }

  Future<void> _pickCustomOrientation() async {
    final wCtrl = TextEditingController(text: _w.toString());
    final hCtrl = TextEditingController(text: _h.toString());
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
              child: Text(tr('cancel'))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('OK')),
        ],
      ),
    );
    if (ok != true) return;
    final w = int.tryParse(wCtrl.text.trim());
    final h = int.tryParse(hCtrl.text.trim());
    if (w == null || h == null || w <= 0 || h <= 0) return;
    setState(() {
      _w = w;
      _h = h;
    });
  }

  void _create() {
    final name = _nameCtrl.text.trim();
    Navigator.pop(
      context,
      _OrientationPage(
        id: 'page_${DateTime.now().microsecondsSinceEpoch}',
        name: name.isEmpty ? '${tr('new_orientation')} $_w×$_h' : name,
        width: _w,
        height: _h,
        bg: widget.lastBg,
        customColor: widget.lastCustom,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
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
            Text(
              tr('new_orientation'),
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                hintText: tr('name'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(tr('orientation'),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            HorizontalWheelScroll(
              controller: _orientationSheetPresetsScroll,
              child: Row(
                children: [
                  for (int i = 0; i < _presets.length; i++) ...[
                    _orientationCard(
                        w: _presets[i]['w']!, h: _presets[i]['h']!),
                    const SizedBox(width: 8),
                  ],
                  _customOrientationCard(),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(tr('cancel')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: _create,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF3DDC84),
                      foregroundColor: Colors.black,
                    ),
                    child: Text(tr('create')),
                  ),
                ),
              ],
            ),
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
    final selected = _w == w * 100 && _h == h * 100;
    return InkWell(
      onTap: () => setState(() {
        _w = w * 100;
        _h = h * 100;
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
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.6),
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
    final isCustom = !_presets.any(
        (p) => _w == p['w']! * 100 && _h == p['h']! * 100);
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
              child: Center(child: Icon(Icons.edit_outlined, size: 26)),
            ),
            const SizedBox(height: 6),
            Text(isCustom ? '$_w×$_h' : 'Custom',
                style: const TextStyle(fontSize: 11),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

enum _ShapeKind {
  circle('Круг'),
  square('Квадрат'),
  triangle('Треугольник'),
  quad('Четырёхугольник'),
  pentagon('Пятиугольник'),
  hexagon('Шестиугольник'),
  heptagon('Семиугольник'),
  octagon('Восьмиугольник'),
  nonagon('Девятиугольник'),
  rhombus('Ромб'),
  oval('Овал'),
  cross('Крест'),
  line('Линия'),
  drop('Капля'),
  arrowSharp('Стрелка'),
  luna('Луна'),
  heart('Сердце'),
  star('Звезда'),
  fingerprint('Отпечаток'),
  bookmark('Закладка'),
  house('Дом'),
  magnifier('Лупа'),
  key('Ключ'),
  sun('Солнце'),
  halfCircle('Полукруг'),
  threeQuarterCircle('3/4 круга'),
  quarterCircle('1/4 круга');

  const _ShapeKind(this.label);
  final String label;
}

class _ShapeIconPainter extends CustomPainter {
  final _ShapeKind kind;
  _ShapeIconPainter(this.kind);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE0E0E0)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = const Color(0xFFE0E0E0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final r = math.min(w, h) * 0.35;

    switch (kind) {
      case _ShapeKind.circle:
        canvas.drawCircle(Offset(cx, cy), r, paint);
        break;
      case _ShapeKind.square:
        canvas.drawRect(
            Rect.fromCenter(
                center: Offset(cx, cy), width: r * 1.85, height: r * 1.85),
            paint);
        break;
      case _ShapeKind.triangle:
        final p = Path()
          ..moveTo(cx, cy - r)
          ..lineTo(cx + r, cy + r * 0.85)
          ..lineTo(cx - r, cy + r * 0.85)
          ..close();
        canvas.drawPath(p, paint);
        break;
      case _ShapeKind.quad:
        final p = Path()
          ..moveTo(cx - r * 0.85, cy - r)
          ..lineTo(cx + r, cy - r * 0.55)
          ..lineTo(cx + r * 0.7, cy + r)
          ..lineTo(cx - r, cy + r * 0.7)
          ..close();
        canvas.drawPath(p, paint);
        break;
      case _ShapeKind.pentagon:
        _drawPolygon(canvas, Offset(cx, cy), r, 5, paint);
        break;
      case _ShapeKind.hexagon:
        _drawPolygon(canvas, Offset(cx, cy), r, 6, paint);
        break;
      case _ShapeKind.heptagon:
        _drawPolygon(canvas, Offset(cx, cy), r, 7, paint);
        break;
      case _ShapeKind.octagon:
        _drawPolygon(canvas, Offset(cx, cy), r, 8, paint);
        break;
      case _ShapeKind.nonagon:
        _drawPolygon(canvas, Offset(cx, cy), r, 9, paint);
        break;
      case _ShapeKind.rhombus:
        final p = Path()
          ..moveTo(cx, cy - r)
          ..lineTo(cx + r * 0.85, cy)
          ..lineTo(cx, cy + r)
          ..lineTo(cx - r * 0.85, cy)
          ..close();
        canvas.drawPath(p, paint);
        break;
      case _ShapeKind.oval:
        canvas.drawOval(
            Rect.fromCenter(
                center: Offset(cx, cy), width: r * 2, height: r * 1.3),
            paint);
        break;
      case _ShapeKind.cross:
        final t = r * 0.45;
        final p = Path()
          ..addRect(Rect.fromCenter(
              center: Offset(cx, cy), width: r * 1.85, height: t))
          ..addRect(Rect.fromCenter(
              center: Offset(cx, cy), width: t, height: r * 1.85));
        canvas.drawPath(p, paint);
        break;
      case _ShapeKind.line:
        canvas.drawLine(Offset(cx - r, cy), Offset(cx + r, cy),
            stroke..strokeWidth = 3);
        break;
      case _ShapeKind.drop:
        final p = Path()
          ..moveTo(cx, cy - r)
          ..quadraticBezierTo(cx + r, cy + r * 0.3, cx, cy + r)
          ..quadraticBezierTo(cx - r, cy + r * 0.3, cx, cy - r)
          ..close();
        canvas.drawPath(p, paint);
        break;
      case _ShapeKind.arrowSharp:
        final p = Path()
          ..moveTo(cx - r, cy)
          ..lineTo(cx + r, cy)
          ..moveTo(cx + r * 0.35, cy - r * 0.55)
          ..lineTo(cx + r, cy)
          ..lineTo(cx + r * 0.35, cy + r * 0.55);
        canvas.drawPath(p, stroke..strokeWidth = 3);
        break;
      case _ShapeKind.luna:
        final outer = Path()
          ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
        final inner = Path()
          ..addOval(Rect.fromCircle(
              center: Offset(cx + r * 0.4, cy - r * 0.15), radius: r));
        canvas.drawPath(
            Path.combine(PathOperation.difference, outer, inner), paint);
        break;
      case _ShapeKind.heart:
        final p = Path()
          ..moveTo(cx, cy + r * 0.85)
          ..cubicTo(cx - r * 1.4, cy - r * 0.3, cx - r * 0.6, cy - r * 1.1,
              cx, cy - r * 0.45)
          ..cubicTo(cx + r * 0.6, cy - r * 1.1, cx + r * 1.4, cy - r * 0.3,
              cx, cy + r * 0.85)
          ..close();
        canvas.drawPath(p, paint);
        break;
      case _ShapeKind.star:
        _drawStar(canvas, Offset(cx, cy), r, r * 0.42, 5, paint);
        break;
      case _ShapeKind.fingerprint:
        for (int i = 1; i <= 6; i++) {
          final rr = r * i / 6;
          canvas.drawArc(
            Rect.fromCircle(center: Offset(cx, cy), radius: rr),
            0,
            math.pi * 2,
            false,
            stroke..strokeWidth = 1.4,
          );
        }
        final erase = Paint()..blendMode = BlendMode.clear;
        canvas.drawCircle(Offset(cx + r * 0.5, cy), r * 0.28, erase);
        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.5),
          -math.pi * 0.5,
          math.pi * 1.3,
          false,
          stroke,
        );
        canvas.drawCircle(Offset(cx, cy), r * 0.06, paint);
        break;
      case _ShapeKind.bookmark:
        final p = Path()
          ..moveTo(cx - r * 0.7, cy - r)
          ..lineTo(cx + r * 0.7, cy - r)
          ..lineTo(cx + r * 0.7, cy + r)
          ..lineTo(cx, cy + r * 0.4)
          ..lineTo(cx - r * 0.7, cy + r)
          ..close();
        canvas.drawPath(p, paint);
        break;
      case _ShapeKind.house:
        final p = Path()
          ..moveTo(cx - r, cy)
          ..lineTo(cx, cy - r)
          ..lineTo(cx + r, cy)
          ..lineTo(cx + r * 0.7, cy)
          ..lineTo(cx + r * 0.7, cy + r)
          ..lineTo(cx - r * 0.7, cy + r)
          ..lineTo(cx - r * 0.7, cy)
          ..close();
        canvas.drawPath(p, paint);
        break;
      case _ShapeKind.magnifier:
        canvas.drawCircle(Offset(cx - r * 0.15, cy - r * 0.15), r * 0.7,
            stroke..strokeWidth = 3);
        canvas.drawLine(Offset(cx + r * 0.45, cy + r * 0.45),
            Offset(cx + r, cy + r), stroke);
        break;
      case _ShapeKind.key:
        canvas.drawCircle(
            Offset(cx - r * 0.55, cy), r * 0.35, stroke..strokeWidth = 3);
        canvas.drawLine(Offset(cx - r * 0.2, cy), Offset(cx + r, cy), stroke);
        canvas.drawLine(Offset(cx + r * 0.7, cy),
            Offset(cx + r * 0.7, cy + r * 0.45), stroke);
        break;
      case _ShapeKind.sun:
        canvas.drawCircle(Offset(cx, cy), r * 0.55, paint);
        for (int i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            Offset(cx + r * 0.78 * math.cos(a), cy + r * 0.78 * math.sin(a)),
            Offset(cx + r * 1.05 * math.cos(a), cy + r * 1.05 * math.sin(a)),
            stroke..strokeWidth = 2.5,
          );
        }
        break;
      case _ShapeKind.halfCircle:
        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: r),
          math.pi,
          math.pi,
          true,
          paint,
        );
        break;
      case _ShapeKind.threeQuarterCircle:
        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: r),
          math.pi / 2,
          math.pi * 1.5,
          true,
          paint,
        );
        break;
      case _ShapeKind.quarterCircle:
        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: r),
          math.pi,
          math.pi / 2,
          true,
          paint,
        );
        break;
    }
  }

  void _drawPolygon(Canvas canvas, Offset c, double r, int sides, Paint p) {
    final path = Path();
    for (int i = 0; i < sides; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / sides;
      final x = c.dx + r * math.cos(a);
      final y = c.dy + r * math.sin(a);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, p);
  }

  void _drawStar(
      Canvas canvas, Offset c, double outer, double inner, int points, Paint p) {
    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outer : inner;
      final a = -math.pi / 2 + i * math.pi / points;
      final x = c.dx + r * math.cos(a);
      final y = c.dy + r * math.sin(a);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _ShapeIconPainter old) => old.kind != kind;
}

class _FrameIconPainter extends CustomPainter {
  final _Layer layer;
  _FrameIconPainter(this.layer);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = layer.frameColor.withValues(alpha: layer.frameOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, layer.frameThickness / 4);
    final rect = Rect.fromLTWH(4, 4, size.width - 8, size.height - 8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect,
        Radius.circular(layer.frameCorner / 10),
      ),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _FrameIconPainter old) => true;
}

class _BorderIconPainter extends CustomPainter {
  final _Layer layer;
  _BorderIconPainter(this.layer);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = layer.borderColor.withValues(alpha: layer.borderOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, layer.borderThickness / 3);
    final rect = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          rect, Radius.circular(layer.borderCorner / 8 + 2)),
      p,
    );
    if (layer.borderMode == 1) {
      final inner = Rect.fromLTWH(6, 6, size.width - 12, size.height - 12);
      canvas.drawRRect(
        RRect.fromRectAndRadius(inner, const Radius.circular(3)),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BorderIconPainter old) => true;
}

class _MainIconPainter extends CustomPainter {
  final _Layer layer;
  _MainIconPainter(this.layer);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.grey.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRect(
      Rect.fromLTWH(4, 4, size.width - 8, size.height - 8),
      p,
    );
    if (!layer.visible) {
      final x = Paint()
        ..color = Colors.red.withValues(alpha: 0.7)
        ..strokeWidth = 2;
      canvas.drawLine(
          Offset(4, 4), Offset(size.width - 4, size.height - 4), x);
    }
  }

  @override
  bool shouldRepaint(covariant _MainIconPainter old) => true;
}

class _CanvasPainter extends CustomPainter {
  final Color bgColor;
  final List<_Layer> layers;
  final bool gridOn;
  final double gridSize;
  final double corner;
  final bool frameOn;
  final double frameThickness;
  final Color frameColor;
  final double frameOpacity;
  final int frameBorderMode;
  final double frameBorderThickness;
  final double frameBorderOpacity;
  final double frameBorderCorner;
  final Color frameBorderColor;
  final bool gradientOn;
  final int gradientType;
  final double gradientAngle;
  final double gradientCenterX;
  final double gradientCenterY;
  final List<_GradStop> gradientStops;

  final double vignetteAmount,
      vignetteRadius,
      vignetteSoftness,
      vignetteRoundness,
      vignetteX,
      vignetteY,
      vignetteCenter;
  final Color vignetteColor;
  final int vignetteShape;

  final double grainAmount, grainSize, grainContrast;
  final double chromaAmount, chromaAngle, chromaRadius;
  final bool chromaRadial;

  _CanvasPainter({
    required this.bgColor,
    required this.layers,
    required this.gridOn,
    required this.gridSize,
    required this.corner,
    required this.frameOn,
    required this.frameThickness,
    required this.frameColor,
    required this.frameOpacity,
    required this.frameBorderMode,
    required this.frameBorderThickness,
    required this.frameBorderOpacity,
    required this.frameBorderCorner,
    required this.frameBorderColor,
    required this.gradientOn,
    required this.gradientType,
    required this.gradientAngle,
    required this.gradientCenterX,
    required this.gradientCenterY,
    required this.gradientStops,
    required this.vignetteAmount,
    required this.vignetteRadius,
    required this.vignetteSoftness,
    required this.vignetteRoundness,
    required this.vignetteX,
    required this.vignetteY,
    required this.vignetteCenter,
    required this.vignetteColor,
    required this.vignetteShape,
    required this.grainAmount,
    required this.grainSize,
    required this.grainContrast,
    required this.chromaAmount,
    required this.chromaAngle,
    required this.chromaRadius,
    required this.chromaRadial,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final maxRadius = math.min(size.width, size.height) / 2;
    final effectiveCorner = math.min(corner, maxRadius);
    final rrect =
        RRect.fromRectAndRadius(rect, Radius.circular(effectiveCorner));

    canvas.save();
    canvas.clipRRect(rrect);

    if (gradientOn && gradientStops.length >= 2) {
      final sorted = [...gradientStops]..sort((a, b) => a.pos.compareTo(b.pos));
      final colors = sorted.map((s) => s.color).toList();
      final positions =
          sorted.map((s) => s.pos.clamp(0.0, 1.0).toDouble()).toList();
      final grad = gradientType == 0
          ? LinearGradient(
              colors: colors,
              stops: positions,
              begin: Alignment(
                math.cos(gradientAngle * math.pi / 180),
                math.sin(gradientAngle * math.pi / 180),
              ),
              end: Alignment(
                -math.cos(gradientAngle * math.pi / 180),
                -math.sin(gradientAngle * math.pi / 180),
              ),
            )
          : RadialGradient(
              colors: colors,
              stops: positions,
              center: Alignment(
                gradientCenterX * 2 - 1,
                gradientCenterY * 2 - 1,
              ),
              radius: 0.9,
            );
      canvas.drawRect(rect, Paint()..shader = grad.createShader(rect));
    } else {
      canvas.drawRect(rect, Paint()..color = bgColor);
    }

    final behind = layers.where((l) => l.visible && l.zMode == 0).toList();
    final middle = layers.where((l) => l.visible && l.zMode == 1).toList();
    final front = layers.where((l) => l.visible && l.zMode == 2).toList();
    _paintLayerGroup(canvas, size, behind);
    _paintLayerGroup(canvas, size, middle);
    _paintLayerGroup(canvas, size, front);

    if (chromaAmount > 0.5) {
      final a = chromaAmount / 100.0;
      final rad = chromaAngle * math.pi / 180.0;
      final amount = a * 6;
      final dx = math.cos(rad) * amount;
      final dy = math.sin(rad) * amount;
      final redGhost = Paint()
        ..color = const Color(0xFFFF0000).withValues(alpha: a * 0.25);
      final blueGhost = Paint()
        ..color = const Color(0xFF0000FF).withValues(alpha: a * 0.25);
      if (chromaRadial) {
        final center = Offset(size.width / 2, size.height / 2);
        final r = size.width * (chromaRadius / 100.0);
        canvas.save();
        canvas.translate(dx, dy);
        canvas.drawCircle(center, r, redGhost);
        canvas.restore();
        canvas.save();
        canvas.translate(-dx, -dy);
        canvas.drawCircle(center, r, blueGhost);
        canvas.restore();
      } else {
        canvas.save();
        canvas.translate(dx, dy);
        canvas.drawRect(rect, redGhost);
        canvas.restore();
        canvas.save();
        canvas.translate(-dx, -dy);
        canvas.drawRect(rect, blueGhost);
        canvas.restore();
      }
    }

    if (gridOn) {
      final gridPaint = Paint()
        ..color = Colors.grey.withValues(alpha: 0.5)
        ..strokeWidth = 1;
      for (double x = 0; x <= size.width; x += gridSize) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      }
      for (double y = 0; y <= size.height; y += gridSize) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
    }

    if (grainAmount > 0.5) {
      final g = grainAmount / 100.0;
      final contrast = grainContrast / 100.0;
      final sz = grainSize.clamp(1.0, 10.0);
      final rand = math.Random(42);
      final count = (size.width * size.height / 700).toInt();
      final gp = Paint();
      for (int i = 0; i < count; i++) {
        final x = rand.nextDouble() * size.width;
        final y = rand.nextDouble() * size.height;
        final alpha = g * 0.15 * (0.5 + contrast * 0.5);
        gp.color = rand.nextBool()
            ? Colors.white.withValues(alpha: alpha)
            : Colors.black.withValues(alpha: alpha);
        canvas.drawRect(Rect.fromLTWH(x, y, sz, sz), gp);
      }
    }

    if (vignetteAmount > 0.5) {
      final amt = vignetteAmount / 100.0;
      final rad = 0.05 + (vignetteRadius / 100.0) * 0.85;
      final soft = 0.05 + (vignetteSoftness / 100.0) * 0.65;
      final round = vignetteRoundness / 100.0;
      final centerOpacity = vignetteCenter / 100.0;
      final offX = vignetteX / 100.0 * size.width * 0.5;
      final offY = vignetteY / 100.0 * size.height * 0.5;
      final center = Offset(size.width / 2 + offX, size.height / 2 + offY);
      canvas.save();
      final vp = Paint();
      if (vignetteShape == 2) {
        final maxR = math.max(size.width, size.height) * (1 + round.abs());
        vp.shader = RadialGradient(
          colors: [
            vignetteColor.withValues(alpha: 0),
            vignetteColor.withValues(alpha: amt),
          ],
          stops: [rad.clamp(0.0, 0.99), (rad + soft).clamp(0.01, 1.0)],
        ).createShader(Rect.fromCircle(center: center, radius: maxR));
        canvas.drawRect(rect, vp);
      } else {
        final scaleX = vignetteShape == 1 ? 1.0 + round.abs() * 0.5 : 1.0;
        final scaleY = vignetteShape == 1 ? 1.0 - round.abs() * 0.3 : 1.0;
        canvas.translate(center.dx, center.dy);
        canvas.scale(scaleX, scaleY);
        canvas.translate(-center.dx, -center.dy);
        final r = size.shortestSide * rad;
        vp.shader = RadialGradient(
          colors: [
            vignetteColor.withValues(alpha: 0),
            vignetteColor.withValues(alpha: amt),
          ],
          stops: [rad.clamp(0.0, 0.99), (rad + soft).clamp(0.01, 1.0)],
        ).createShader(Rect.fromCircle(center: center, radius: r * 2));
        canvas.drawRect(rect, vp);
      }
      canvas.restore();
      if (centerOpacity > 0.01) {
        final c = Offset(size.width / 2, size.height / 2);
        final r = size.shortestSide * rad * 0.5;
        final shader = RadialGradient(
          colors: [
            bgColor.withValues(alpha: centerOpacity * 0.5),
            bgColor.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r));
        canvas.drawRect(rect, Paint()..shader = shader);
      }
    }

    canvas.save();
    canvas.clipRect(rect);
    if (frameOn && frameThickness > 0) {
      final fp = Paint()
        ..color = frameColor.withValues(alpha: frameOpacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = frameThickness;
      final inset = frameThickness / 2;
      final fr = Rect.fromLTRB(
          inset, inset, size.width - inset, size.height - inset);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          fr,
          Radius.circular(math.min(effectiveCorner, maxRadius - inset)),
        ),
        fp,
      );
    }
    canvas.restore();

    // Обводка рисуется ПОСЛЕ restore: внешняя часть больше не обрезается.
    if (frameBorderMode != 0 && frameBorderThickness > 0) {
      final bp = Paint()
        ..color = frameBorderColor.withValues(alpha: frameBorderOpacity);
      paintCanvasBorder(
        canvas,
        rect,
        effectiveCorner,
        frameBorderThickness,
        BorderMode.values[frameBorderMode.clamp(0, 3)],
        bp,
      );
    }
  }

  void _paintLayerGroup(Canvas canvas, Size size, List<_Layer> ls) {
    final rect = Offset.zero & size;
    for (final l in ls) {
      final dx = l.offsetX;
      final dy = l.offsetY;
      if (l.type == 'frame') {
        if (l.frameThickness <= 0) continue;
        final fp = Paint()
          ..color = l.frameColor.withValues(alpha: l.frameOpacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = l.frameThickness;
        final inset = l.frameThickness / 2;
        final r = Rect.fromLTRB(inset + dx, inset + dy,
            size.width - inset + dx, size.height - inset + dy);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            r,
            Radius.circular(math.min(
                l.frameCorner, math.min(size.width, size.height) / 2)),
          ),
          fp,
        );
      } else if (l.type == 'border') {
        if (l.borderMode == 0 || l.borderThickness <= 0) continue;
        final bp = Paint()
          ..color = l.borderColor.withValues(alpha: l.borderOpacity);
        paintCanvasBorder(
          canvas,
          rect,
          l.borderCorner,
          l.borderThickness,
          BorderMode.values[l.borderMode.clamp(0, 3)],
          bp,
        );
      } else {
        canvas.drawRect(
          Offset.zero & size,
          Paint()
            ..color = const Color(0xFF3DDC84).withValues(alpha: 0.03),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CanvasPainter old) => true;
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

abstract class _UndoAction {
  void undo(_EditorScreenState s);
  void redo(_EditorScreenState s);
}

class _AddLayerAction extends _UndoAction {
  final _Layer layer;
  final int index;
  _AddLayerAction(this.layer, this.index);
  @override
  void undo(_EditorScreenState s) {
    s._layers.remove(layer);
    if (s._currentLayerIndex >= s._layers.length) {
      s._currentLayerIndex = s._layers.length - 1;
    }
  }

  @override
  void redo(_EditorScreenState s) {
    s._layers.insert(index, layer);
    s._currentLayerIndex = index;
  }
}

class _DeleteLayerAction extends _UndoAction {
  final _Layer layer;
  final int index;
  _DeleteLayerAction(this.layer, this.index);
  @override
  void undo(_EditorScreenState s) {
    s._layers.insert(index, layer);
    s._currentLayerIndex = index;
  }

  @override
  void redo(_EditorScreenState s) {
    s._layers.removeAt(index);
    if (s._currentLayerIndex >= s._layers.length) {
      s._currentLayerIndex = s._layers.length - 1;
    }
  }
}

class _ReorderLayerAction extends _UndoAction {
  final int from, to;
  _ReorderLayerAction(this.from, this.to);
  @override
  void undo(_EditorScreenState s) {
    final l = s._layers.removeAt(to);
    s._layers.insert(from, l);
    s._currentLayerIndex = from;
  }

  @override
  void redo(_EditorScreenState s) {
    final l = s._layers.removeAt(from);
    s._layers.insert(to, l);
    s._currentLayerIndex = to;
  }
}

class _SetZModeAction extends _UndoAction {
  final int index, oldV, newV;
  _SetZModeAction(this.index, this.oldV, this.newV);
  @override
  void undo(_EditorScreenState s) {
    if (index < s._layers.length) s._layers[index].zMode = oldV;
  }

  @override
  void redo(_EditorScreenState s) {
    if (index < s._layers.length) s._layers[index].zMode = newV;
  }
}

class _SetVisibilityAction extends _UndoAction {
  final int index;
  final bool oldV, newV;
  _SetVisibilityAction(this.index, this.oldV, this.newV);
  @override
  void undo(_EditorScreenState s) {
    if (index < s._layers.length) s._layers[index].visible = oldV;
  }

  @override
  void redo(_EditorScreenState s) {
    if (index < s._layers.length) s._layers[index].visible = newV;
  }
}

class _RenameLayerAction extends _UndoAction {
  final int index;
  final String oldV, newV;
  _RenameLayerAction(this.index, this.oldV, this.newV);
  @override
  void undo(_EditorScreenState s) {
    if (index < s._layers.length) s._layers[index].name = oldV;
  }

  @override
  void redo(_EditorScreenState s) {
    if (index < s._layers.length) s._layers[index].name = newV;
  }
}

class _RestorePageAction extends _UndoAction {
  final _PageSnapshot snapshot;
  _RestorePageAction(this.snapshot);
  @override
  void undo(_EditorScreenState s) {
    if (s._pages.isNotEmpty) s._page.restore(snapshot);
  }

  @override
  void redo(_EditorScreenState s) {
    if (s._pages.isNotEmpty) s._page.restore(snapshot);
  }
}