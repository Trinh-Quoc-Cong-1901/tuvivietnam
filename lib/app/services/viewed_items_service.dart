import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tu_vi_dau_so/app/data/models/viewed_item_model.dart';
import 'package:tu_vi_dau_so/app/utils/logger_utils.dart';

/// Service for managing viewed/saved items
/// Service để quản lý các item đã xem/lưu
class ViewedItemsService extends GetxService {
  static const String _storageKey = 'viewed_items';
  static const int _maxItems = 50; // Maximum number of items to keep

  final RxList<ViewedItem> _items = <ViewedItem>[].obs;

  /// Get all viewed items
  /// Lấy tất cả items đã xem
  List<ViewedItem> get items => _items.toList();

  /// Get items as observable list
  /// Lấy items dưới dạng list có thể quan sát
  RxList<ViewedItem> get itemsObs => _items;

  @override
  Future<void> onInit() async {
    super.onInit();
    await _loadItemsFromStorage();
  }

  /// Save a new item
  /// Lưu item mới
  Future<void> saveItem(ViewedItem item) async {
    try {
      // Remove existing item with same id if exists
      _items.removeWhere((existingItem) => existingItem.id == item.id);

      // Add new item to the beginning
      _items.insert(0, item);

      // Keep only the latest items
      if (_items.length > _maxItems) {
        _items.removeRange(_maxItems, _items.length);
      }

      await _saveItemsToStorage();
      LoggerUtils.info('Item saved successfully: ${item.title}');
    } catch (e, s) {
      LoggerUtils.error('Failed to save item', e, s);
      rethrow;
    }
  }

  /// Get items by type
  /// Lấy items theo loại
  List<ViewedItem> getItemsByType(String type) {
    return _items.where((item) => item.type == type).toList();
  }

  /// Delete an item
  /// Xóa item
  Future<void> deleteItem(String id) async {
    try {
      _items.removeWhere((item) => item.id == id);
      await _saveItemsToStorage();
      LoggerUtils.info('Item deleted successfully: $id');
    } catch (e, s) {
      LoggerUtils.error('Failed to delete item', e, s);
      rethrow;
    }
  }

  /// Clear all items
  /// Xóa tất cả items
  Future<void> clearAll() async {
    try {
      _items.clear();
      await _saveItemsToStorage();
      LoggerUtils.info('All items cleared');
    } catch (e, s) {
      LoggerUtils.error('Failed to clear items', e, s);
      rethrow;
    }
  }

  /// Load items from storage
  /// Tải items từ bộ nhớ
  Future<void> _loadItemsFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);

      if (jsonString != null) {
        final List<dynamic> jsonList = json.decode(jsonString);
        final items = jsonList
            .map((jsonItem) => ViewedItem.fromJson(Map<String, dynamic>.from(jsonItem)))
            .toList();

        _items.value = items;
        LoggerUtils.info('Loaded ${items.length} items from storage');
      }
    } catch (e, s) {
      LoggerUtils.error('Failed to load items from storage', e, s);
    }
  }

  /// Save items to storage
  /// Lưu items vào bộ nhớ
  Future<void> _saveItemsToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _items.map((item) => item.toJson()).toList();
      final jsonString = json.encode(jsonList);

      await prefs.setString(_storageKey, jsonString);
      LoggerUtils.info('Saved ${_items.length} items to storage');
    } catch (e, s) {
      LoggerUtils.error('Failed to save items to storage', e, s);
      rethrow;
    }
  }
}