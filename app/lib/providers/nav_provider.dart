import 'package:flutter/foundation.dart';

/// Bottom navigation tab: 0 Home, 1 Saved, 2 Sell, 3 Orders, 4 Profile.
class NavProvider extends ChangeNotifier {
  int tab = 0;
  void setTab(int i) {
    if (tab == i) return;
    tab = i;
    notifyListeners();
  }
}
