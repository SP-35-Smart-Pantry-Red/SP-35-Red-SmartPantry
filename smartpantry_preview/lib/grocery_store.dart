
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'auth_util.dart';
import 'services/api_service.dart';

class GroceryItem {
  GroceryItem({
    required this.itemId,
    required this.name,
    required this.quantity,
    required this.done,
  });

  final int itemId;
  final String name;
  final String quantity;
  final bool done;

  factory GroceryItem.fromJson(Map<String, dynamic> json) {
    return GroceryItem(
      itemId: json['itemId'] as int,
      name: json['foodName'] as String,
      quantity: json['quantity'].toString(),
      done: json['done'] == true,
    );
  }
}

class GroceryStore extends ChangeNotifier {
  final List<GroceryItem> _items = [];

  final int? _ownerId = currentUserId;

  bool _disposed = false;
  bool _isBusy = false;
  String? _error;

  List<GroceryItem> get items =>
      List.unmodifiable(_items);

  bool get isBusy => _isBusy;
  String? get error => _error;

  bool get _sessionValid =>
      !_disposed &&
      _ownerId != null &&
      currentUserId == _ownerId &&
      currentUserToken != null &&
      currentUserToken!.isNotEmpty;

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  bool contains(String name) {
    return _items.any(
      (item) =>
          item.name.trim().toLowerCase() ==
          name.trim().toLowerCase(),
    );
  }

  Future<bool> _execute(
    Future<void> Function() operation,
  ) async {
    if (_isBusy || !_sessionValid) return false;

    _isBusy = true;
    _error = null;
    _notify();

    try {
      await operation();
      return _sessionValid;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      debugPrint('Grocery store error: $e');
      return false;
    } finally {
      _isBusy = false;
      _notify();
    }
  }

  Future<void> _fetchItems() async {
    final response = await ApiService.getGroceryItems();

    if (!_sessionValid) return;

    if (response.statusCode != 200) {
      throw Exception(
        'Unable to load grocery list (${response.statusCode})',
      );
    }

    final data = jsonDecode(response.body) as List;

    final loadedItems = data.map(
      (item) => GroceryItem.fromJson(
        item as Map<String, dynamic>,
      ),
    ).toList();

    _items
      ..clear()
      ..addAll(loadedItems);
  }

  Future<bool> load() {
    return _execute(_fetchItems);
  }

  Future<bool> add(
    String name, {
    String quantity = '1',
  }) async {
    name = name.trim();

    if (name.isEmpty) return false;

    return _execute(() async {
      final response = await ApiService.addGroceryItem(
        foodName: name,
        quantity: quantity,
      );

      if (!_sessionValid) return;

      if (response.statusCode == 409) {
        await _fetchItems();
        throw Exception('Item already exists in grocery list');
      }

      if (response.statusCode != 201) {
        throw Exception(
          'Unable to add grocery item (${response.statusCode})',
        );
      }

      await _fetchItems();
    });
  }

  Future<bool> setDone(
    GroceryItem item,
    bool done,
  ) {
    return _execute(() async {
      final response = await ApiService.updateGroceryItem(
        item.itemId,
        done,
      );

      if (!_sessionValid) return;

      if (response.statusCode != 204) {
        throw Exception(
          'Unable to update grocery item (${response.statusCode})',
        );
      }

      await _fetchItems();
    });
  }

  Future<bool> remove(GroceryItem item) {
    return _execute(() async {
      final response = await ApiService.deleteGroceryItem(
        item.itemId,
      );

      if (!_sessionValid) return;

      if (response.statusCode != 204) {
        throw Exception(
          'Unable to delete grocery item (${response.statusCode})',
        );
      }

      await _fetchItems();
    });
  }

  Future<bool> clearCompleted() {
    return _execute(() async {
      final response =
          await ApiService.clearCompletedGroceryItems();

      if (!_sessionValid) return;

      if (response.statusCode != 204) {
        throw Exception(
          'Unable to clear completed items (${response.statusCode})',
        );
      }

      await _fetchItems();
    });
  }

  Future<bool> clearAll() {
    return _execute(() async {
      final response =
          await ApiService.clearAllGroceryItems();

      if (!_sessionValid) return;

      if (response.statusCode != 204) {
        throw Exception(
          'Unable to clear grocery list (${response.statusCode})',
        );
      }

      await _fetchItems();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _items.clear();
    super.dispose();
  }
}
