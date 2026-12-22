import 'package:flutter/foundation.dart';

/// The search text, category and location chosen in the green header / search screen.
class FiltersProvider extends ChangeNotifier {
  String query = '';
  int? categoryId; // null = All
  String? location; // null = all locations

  void setQuery(String v) {
    query = v;
    notifyListeners();
  }

  void setCategory(int? id) {
    categoryId = id;
    notifyListeners();
  }

  void setLocation(String? v) {
    location = v;
    notifyListeners();
  }

  void reset() {
    query = '';
    categoryId = null;
    location = null;
    notifyListeners();
  }
}
