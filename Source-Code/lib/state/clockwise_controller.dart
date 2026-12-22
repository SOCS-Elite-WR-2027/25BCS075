import 'package:flutter/foundation.dart';

class ClockWiseController extends ChangeNotifier {
  bool _loaded = false;
  bool get loaded => _loaded;

  Future<void> load() async {
    _loaded = true;
    notifyListeners();
  }
}
