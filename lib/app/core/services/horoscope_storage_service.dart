import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import 'dart:convert';

/// Data model cho lưu trữ thông tin lá số
class SavedHoroscopeItem {
  final String id;
  final String title;
  final String name;
  final String gender; // "Nam" hoặc "Nữ"
  final DateTime birthDate;
  final String birthHour;
  final String birthPlace;
  final String viewYear;
  final bool isLunar; // True nếu là âm lịch
  final String? cungMenh;
  final String? cungThan;
  final DateTime createdAt;
  final Map<String, dynamic>? horoscopeData; // Dữ liệu chi tiết lá số từ API
  final String? imageUrl;
  final String? localImagePath;
  final int? lasoId; // ID của lá số từ API

  const SavedHoroscopeItem({
    required this.id,
    required this.title,
    required this.name,
    required this.gender,
    required this.birthDate,
    required this.birthHour,
    required this.birthPlace,
    required this.viewYear,
    required this.isLunar,
    this.cungMenh,
    this.cungThan,
    required this.createdAt,
    this.horoscopeData,
    this.imageUrl,
    this.localImagePath,
    this.lasoId,
  });

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'name': name,
      'gender': gender,
      'birthDate': birthDate.toIso8601String(),
      'birthHour': birthHour,
      'birthPlace': birthPlace,
      'viewYear': viewYear,
      'isLunar': isLunar,
      'cungMenh': cungMenh,
      'cungThan': cungThan,
      'createdAt': createdAt.toIso8601String(),
      'horoscopeData': horoscopeData,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (localImagePath != null) 'localImagePath': localImagePath,
      if (lasoId != null) 'lasoId': lasoId,
    };
  }

  /// Create from JSON stored data
  factory SavedHoroscopeItem.fromJson(Map<String, dynamic> json) {
    return SavedHoroscopeItem(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      name: json['name'] ?? '',
      gender: json['gender'] ?? '',
      birthDate: DateTime.tryParse(json['birthDate'] ?? '') ?? DateTime.now(),
      birthHour: json['birthHour'] ?? '',
      birthPlace: json['birthPlace'] ?? '',
      viewYear: json['viewYear'] ?? '',
      isLunar: json['isLunar'] ?? false,
      cungMenh: json['cungMenh'],
      cungThan: json['cungThan'],
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      horoscopeData: json['horoscopeData'],
      imageUrl: json['imageUrl'],
      localImagePath: json['localImagePath'],
      lasoId: json['lasoId'] is int ? json['lasoId'] : int.tryParse(json['lasoId']?.toString() ?? ''),
    );
  }

  /// Copy with updated fields
  SavedHoroscopeItem copyWith({
    String? id,
    String? title,
    String? name,
    String? gender,
    DateTime? birthDate,
    String? birthHour,
    String? birthPlace,
    String? viewYear,
    bool? isLunar,
    String? cungMenh,
    String? cungThan,
    DateTime? createdAt,
    Map<String, dynamic>? horoscopeData,
    String? imageUrl,
    String? localImagePath,
    int? lasoId,
  }) {
    return SavedHoroscopeItem(
      id: id ?? this.id,
      title: title ?? this.title,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      birthHour: birthHour ?? this.birthHour,
      birthPlace: birthPlace ?? this.birthPlace,
      viewYear: viewYear ?? this.viewYear,
      isLunar: isLunar ?? this.isLunar,
      cungMenh: cungMenh ?? this.cungMenh,
      cungThan: cungThan ?? this.cungThan,
      createdAt: createdAt ?? this.createdAt,
      horoscopeData: horoscopeData ?? this.horoscopeData,
      imageUrl: imageUrl ?? this.imageUrl,
      localImagePath: localImagePath ?? this.localImagePath,
      lasoId: lasoId ?? this.lasoId,
    );
  }
}

/// Service quản lý storage cho horoscope
class HoroscopeStorageService extends GetxService {
  static const String _horoscopeListKey = 'horoscope_list';
  static HoroscopeStorageService? _instance;
  SharedPreferences? _prefs;

  static HoroscopeStorageService get instance {
    _instance ??= HoroscopeStorageService();
    return _instance!;
  }

  /// Initialize SharedPreferences
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Load saved horoscope list
  Future<List<SavedHoroscopeItem>> loadHoroscopeList() async {
    try {
      await init();
      final savedDataString = _prefs?.getString(_horoscopeListKey);
      if (savedDataString != null && savedDataString.isNotEmpty) {
        final savedData = jsonDecode(savedDataString) as List<dynamic>;
        final items = savedData
            .whereType<Map<String, dynamic>>()
            .map((item) => SavedHoroscopeItem.fromJson(item))
            .toList();

        print('🔍 Loaded ${items.length} horoscope items from storage');
        return items;
      } else {
        print('🔍 No saved horoscope data found');
        return [];
      }
    } catch (e) {
      print('❌ Error loading horoscope data: $e');
      return [];
    }
  }

  /// Save horoscope list
  Future<void> saveHoroscopeList(List<SavedHoroscopeItem> items) async {
    try {
      await init();
      final dataToSave = items.map((item) => item.toJson()).toList();
      final jsonString = jsonEncode(dataToSave);
      await _prefs?.setString(_horoscopeListKey, jsonString);
      print('✅ Saved ${dataToSave.length} horoscope items to storage');
    } catch (e) {
      print('❌ Error saving horoscope data: $e');
    }
  }

  /// Add new horoscope item (free users can create horoscopes)
  Future<void> addHoroscopeItem(SavedHoroscopeItem item) async {
    final currentList = await loadHoroscopeList();
    currentList.insert(0, item); // Add at the beginning (most recent first)
    await saveHoroscopeList(currentList);

    // Note: Do not sync premium count when creating horoscopes
    // Premium count is only for purchased access, not created horoscopes
    print('✅ Added new horoscope item: ${item.name}');
  }

  /// Update horoscope item by ID
  Future<void> updateHoroscopeItem(String id, SavedHoroscopeItem updatedItem) async {
    try {
      final currentList = await loadHoroscopeList();
      final index = currentList.indexWhere((item) => item.id == id);

      if (index != -1) {
        currentList[index] = updatedItem;
        await saveHoroscopeList(currentList);
        print('✅ Updated horoscope item: $id');
      } else {
        print('⚠️ Horoscope item not found for update: $id');
      }
    } catch (e) {
      print('❌ Error updating horoscope item: $e');
    }
  }

  /// Remove horoscope item by ID
  Future<void> removeHoroscopeItem(String id) async {
    try {
      final currentList = await loadHoroscopeList();
      final originalLength = currentList.length;
      currentList.removeWhere((item) => item.id == id);

      if (currentList.length < originalLength) {
        await saveHoroscopeList(currentList);
        // Note: Do not sync premium count when removing horoscopes
        print('✅ Removed horoscope item: $id');
      } else {
        print('⚠️ Horoscope item not found for removal: $id');
      }
    } catch (e) {
      print('❌ Error removing horoscope item: $e');
    }
  }

  /// Get horoscope item by ID
  Future<SavedHoroscopeItem?> getHoroscopeItem(String id) async {
    try {
      final currentList = await loadHoroscopeList();
      return currentList.firstWhere(
        (item) => item.id == id,
        orElse: () => throw Exception('Not found'),
      );
    } catch (e) {
      print('⚠️ Horoscope item not found: $id');
      return null;
    }
  }

  /// Clear all saved horoscopes
  Future<void> clearAll() async {
    try {
      await init();
      await _prefs?.remove(_horoscopeListKey);
      print('🗑️ Cleared all horoscope data');
    } catch (e) {
      print('❌ Error clearing horoscope data: $e');
    }
  }

  /// Generate unique title for new horoscope
  String generateTitle(List<SavedHoroscopeItem> existingItems) {
    final count = existingItems.length + 1;
    return 'Lá số $count';
  }

  /// Generate unique ID for new horoscope
  String generateId() {
    return 'horoscope_${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  void onInit() {
    super.onInit();
    // Initialize SharedPreferences
    init().then((_) {
      print('📦 HoroscopeStorageService initialized');
    });
  }
}
