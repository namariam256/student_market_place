import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saved (favourite) product ids, kept on the phone. The products themselves
/// are still loaded from the backend.
class SavedProvider extends ChangeNotifier {
  static const _key = 'saved_ids';
  final Set<int> _ids = {};
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _ids
      ..clear()
      ..addAll((_prefs!.getStringList(_key) ?? const []).map(int.parse));
    notifyListeners();
  }

  bool isSaved(int id) => _ids.contains(id);
  Set<int> get ids => Set.unmodifiable(_ids);

  /// Returns true when the item is now saved.
  bool toggle(int id) {
    final nowSaved = !_ids.remove(id);
    if (nowSaved) _ids.add(id);
    _prefs?.setStringList(_key, _ids.map((e) => e.toString()).toList());
    notifyListeners();
    return nowSaved;
  }
}
