enum DeviceCategory { phone, tablet, desktop, none }

enum ProjectKind { project, element }

enum ExportFormat { png, jpg, webp, pdf, svg }

class DeviceModel {
  final String id;
  final String name;
  final int width;
  final int height;
  final DeviceCategory category;

  const DeviceModel({
    required this.id,
    required this.name,
    required this.width,
    required this.height,
    required this.category,
  });
}

const List<DeviceModel> deviceModels = [
  DeviceModel(id: 'iphone15pro', name: 'iPhone 15 Pro', width: 393, height: 852, category: DeviceCategory.phone),
  DeviceModel(id: 'iphone15', name: 'iPhone 15', width: 393, height: 852, category: DeviceCategory.phone),
  DeviceModel(id: 'iphone14', name: 'iPhone 14', width: 390, height: 844, category: DeviceCategory.phone),
  DeviceModel(id: 'iphone13', name: 'iPhone 13', width: 390, height: 844, category: DeviceCategory.phone),
  DeviceModel(id: 'iphonese', name: 'iPhone SE', width: 375, height: 667, category: DeviceCategory.phone),
  DeviceModel(id: 'pixel8', name: 'Pixel 8', width: 412, height: 915, category: DeviceCategory.phone),
  DeviceModel(id: 'pixel7', name: 'Pixel 7', width: 412, height: 915, category: DeviceCategory.phone),
  DeviceModel(id: 'galaxys24', name: 'Galaxy S24', width: 360, height: 780, category: DeviceCategory.phone),
  DeviceModel(id: 'galaxys23', name: 'Galaxy S23', width: 360, height: 780, category: DeviceCategory.phone),

  DeviceModel(id: 'ipadpro11', name: 'iPad Pro 11"', width: 834, height: 1194, category: DeviceCategory.tablet),
  DeviceModel(id: 'ipadpro129', name: 'iPad Pro 12.9"', width: 1024, height: 1366, category: DeviceCategory.tablet),
  DeviceModel(id: 'ipadair', name: 'iPad Air', width: 820, height: 1180, category: DeviceCategory.tablet),
  DeviceModel(id: 'ipadmini', name: 'iPad Mini', width: 744, height: 1133, category: DeviceCategory.tablet),
  DeviceModel(id: 'galaxytabs9', name: 'Galaxy Tab S9', width: 800, height: 1280, category: DeviceCategory.tablet),

  DeviceModel(id: 'desktop_fhd', name: 'Full HD 1920×1080', width: 1920, height: 1080, category: DeviceCategory.desktop),
  DeviceModel(id: 'desktop_qhd', name: 'QHD 2560×1440', width: 2560, height: 1440, category: DeviceCategory.desktop),
  DeviceModel(id: 'desktop_4k', name: '4K 3840×2160', width: 3840, height: 2160, category: DeviceCategory.desktop),
  DeviceModel(id: 'macbook_air', name: 'MacBook Air 13"', width: 1440, height: 900, category: DeviceCategory.desktop),
  DeviceModel(id: 'macbook_pro', name: 'MacBook Pro 14"', width: 1512, height: 982, category: DeviceCategory.desktop),
];

enum BgColor { white, black, custom, transparent }

class Project {
  final String id;
  final String name;
  final DateTime createdAt;
  final ProjectKind kind;
  final int orientationWidth;
  final int orientationHeight;
  final DeviceCategory category;
  final String? deviceModelId;
  final BgColor bgColor;
  final int customColor;
  final ExportFormat format;
  final bool showFrame;

  Project({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.kind,
    required this.orientationWidth,
    required this.orientationHeight,
    required this.category,
    required this.deviceModelId,
    required this.bgColor,
    required this.customColor,
    required this.format,
    required this.showFrame,
  });

  double get aspect => orientationWidth / orientationHeight;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'createdAt': createdAt.toIso8601String(),
        'kind': kind.index,
        'orientationWidth': orientationWidth,
        'orientationHeight': orientationHeight,
        'category': category.index,
        'deviceModelId': deviceModelId,
        'bgColor': bgColor.index,
        'customColor': customColor,
        'format': format.index,
        'showFrame': showFrame,
      };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'],
        name: json['name'],
        createdAt: DateTime.parse(json['createdAt']),
        kind: ProjectKind.values[json['kind'] ?? 0],
        orientationWidth: json['orientationWidth'] ?? 1080,
        orientationHeight: json['orientationHeight'] ?? 1920,
        category: DeviceCategory.values[json['category'] ?? 3],
        deviceModelId: json['deviceModelId'],
        bgColor: BgColor.values[json['bgColor'] ?? 0],
        customColor: json['customColor'] ?? 0xFFFFFFFF,
        format: ExportFormat.values[json['format'] ?? 0],
        showFrame: json['showFrame'] ?? false,
      );
}