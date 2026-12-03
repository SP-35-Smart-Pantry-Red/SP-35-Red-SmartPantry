// NEW FILE (added by this change).
// In-memory grocery list shared between pages (Manual Add Item writes to it,
// Grocery List reads from it). Replace with the real backend when connected.
import 'package:flutter/foundation.dart';

class GroceryItem {
  GroceryItem(this.name, this.quantity);

  final String name;
  final String quantity;
  bool done = false;
}

class GroceryStore extends ChangeNotifier {
  GroceryStore._();

  static final GroceryStore instance = GroceryStore._();

  final List<GroceryItem> _items = [];

  List<GroceryItem> get items => List.unmodifiable(_items);

  void add(String name, {String quantity = '1'}) {
    _items.add(GroceryItem(name, quantity));
    notifyListeners();
  }

  void setDone(GroceryItem item, bool done) {
    item.done = done;
    notifyListeners();
  }

  void clearCompleted() {
    _items.removeWhere((i) => i.done);
    notifyListeners();
  }
}
