import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/horoscope_api_models.dart';

class SavedCouplePerson {
  final String name;
  final String destiny;
  final String cungThan;
  final DateTime birthDate;
  final bool isLunar;
  final String birthHour;
  final String gender;
  final String? imageUrl;
  final HoroscopeData? horoscopeData;

  const SavedCouplePerson({
    required this.name,
    required this.destiny,
    required this.cungThan,
    required this.birthDate,
    required this.isLunar,
    required this.birthHour,
    required this.gender,
    this.imageUrl,
    this.horoscopeData,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'destiny': destiny,
      'cungThan': cungThan,
      'birthDate': birthDate.toIso8601String(),
      'isLunar': isLunar,
      'birthHour': birthHour,
      'gender': gender,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (horoscopeData != null) 'horoscopeData': horoscopeData!.toJson(),
    };
  }

  factory SavedCouplePerson.fromJson(Map<String, dynamic> json) {
    return SavedCouplePerson(
      name: json['name'] ?? '',
      destiny: json['destiny'] ?? '',
      cungThan: json['cungThan'] ?? '',
      birthDate: DateTime.tryParse(json['birthDate'] ?? '') ?? DateTime.now(),
      isLunar: json['isLunar'] ?? false,
      birthHour: json['birthHour'] ?? '',
      gender: json['gender'] ?? '',
      imageUrl: json['imageUrl'],
      horoscopeData: json['horoscopeData'] != null
          ? HoroscopeData.fromJson(json['horoscopeData'])
          : null,
    );
  }
}

class SavedCoupleData {
  final SavedCouplePerson personOne;
  final SavedCouplePerson personTwo;

  const SavedCoupleData({
    required this.personOne,
    required this.personTwo,
  });

  Map<String, dynamic> toJson() {
    return {
      'personOne': personOne.toJson(),
      'personTwo': personTwo.toJson(),
    };
  }

  factory SavedCoupleData.fromJson(Map<String, dynamic> json) {
    return SavedCoupleData(
      personOne: SavedCouplePerson.fromJson(
        json['personOne'] as Map<String, dynamic>? ?? {},
      ),
      personTwo: SavedCouplePerson.fromJson(
        json['personTwo'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

class CompatibilityCoupleStorageService {
  static const String _coupleKey = 'compatibility_couple_data';
  static const String _couplesListKey = 'compatibility_couples_list';
  static CompatibilityCoupleStorageService? _instance;
  SharedPreferences? _prefs;

  static CompatibilityCoupleStorageService get instance {
    _instance ??= CompatibilityCoupleStorageService();
    return _instance!;
  }

  Future<void> _init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> saveCoupleData(SavedCoupleData data) async {
    await _init();
    final jsonString = jsonEncode(data.toJson());
    await _prefs?.setString(_coupleKey, jsonString);
  }

  Future<SavedCoupleData?> loadCoupleData() async {
    await _init();
    final jsonString = _prefs?.getString(_coupleKey);
    if (jsonString == null || jsonString.isEmpty) return null;
    final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
    return SavedCoupleData.fromJson(jsonMap);
  }

  // Methods for multiple couples
  Future<void> saveCouplesList(List<SavedCoupleData> couples) async {
    await _init();
    final List<Map<String, dynamic>> jsonList = couples.map((couple) => couple.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await _prefs?.setString(_couplesListKey, jsonString);
  }

  Future<List<SavedCoupleData>> loadCouplesList() async {
    await _init();
    final jsonString = _prefs?.getString(_couplesListKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;
    return jsonList.map((json) => SavedCoupleData.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<void> addCoupleToList(SavedCoupleData newCouple) async {
    final currentList = await loadCouplesList();
    currentList.add(newCouple);
    await saveCouplesList(currentList);
  }

  Future<void> removeCoupleFromList(int index) async {
    final currentList = await loadCouplesList();
    if (index >= 0 && index < currentList.length) {
      currentList.removeAt(index);
      await saveCouplesList(currentList);
    }
  }
}
