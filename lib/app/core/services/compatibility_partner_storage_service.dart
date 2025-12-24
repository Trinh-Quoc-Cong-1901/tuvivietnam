import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/horoscope_api_models.dart';

class SavedPartnerPerson {
  final String name;
  final String destiny;
  final String cungThan;
  final DateTime birthDate;
  final bool isLunar;
  final String birthHour;
  final String gender;
  final String? imageUrl;
  final HoroscopeData? horoscopeData;

  const SavedPartnerPerson({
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

  factory SavedPartnerPerson.fromJson(Map<String, dynamic> json) {
    return SavedPartnerPerson(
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

class SavedPartnerData {
  final SavedPartnerPerson personOne;
  final SavedPartnerPerson personTwo;

  const SavedPartnerData({
    required this.personOne,
    required this.personTwo,
  });

  Map<String, dynamic> toJson() {
    return {
      'personOne': personOne.toJson(),
      'personTwo': personTwo.toJson(),
    };
  }

  factory SavedPartnerData.fromJson(Map<String, dynamic> json) {
    return SavedPartnerData(
      personOne: SavedPartnerPerson.fromJson(
        json['personOne'] as Map<String, dynamic>? ?? {},
      ),
      personTwo: SavedPartnerPerson.fromJson(
        json['personTwo'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

class CompatibilityPartnerStorageService {
  static const String _partnerKey = 'compatibility_partner_data';
  static const String _partnersListKey = 'compatibility_partners_list';
  static CompatibilityPartnerStorageService? _instance;
  SharedPreferences? _prefs;

  static CompatibilityPartnerStorageService get instance {
    _instance ??= CompatibilityPartnerStorageService();
    return _instance!;
  }

  Future<void> _init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> savePartnerData(SavedPartnerData data) async {
    await _init();
    final jsonString = jsonEncode(data.toJson());
    await _prefs?.setString(_partnerKey, jsonString);
  }

  Future<SavedPartnerData?> loadPartnerData() async {
    await _init();
    final jsonString = _prefs?.getString(_partnerKey);
    if (jsonString == null || jsonString.isEmpty) return null;
    final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
    return SavedPartnerData.fromJson(jsonMap);
  }

  // Methods for multiple partners
  Future<void> savePartnersList(List<SavedPartnerData> partners) async {
    await _init();
    final List<Map<String, dynamic>> jsonList = partners.map((partner) => partner.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await _prefs?.setString(_partnersListKey, jsonString);
  }

  Future<List<SavedPartnerData>> loadPartnersList() async {
    await _init();
    final jsonString = _prefs?.getString(_partnersListKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;
    return jsonList.map((json) => SavedPartnerData.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<void> addPartnerToList(SavedPartnerData newPartner) async {
    final currentList = await loadPartnersList();
    currentList.add(newPartner);
    await savePartnersList(currentList);
  }

  Future<void> removePartnerFromList(int index) async {
    final currentList = await loadPartnersList();
    if (index >= 0 && index < currentList.length) {
      currentList.removeAt(index);
      await savePartnersList(currentList);
    }
  }
}