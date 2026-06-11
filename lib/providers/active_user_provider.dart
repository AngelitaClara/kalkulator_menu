import 'package:flutter/foundation.dart';

import '../models/user.dart';

class ActiveUserProvider extends ChangeNotifier {
  User? _user;

  User? get user => _user;
  String? get userId => _user?.id;
  String? get email => _user?.email;
  String? get role => _user?.role;
  String get businessName => _user?.businessName ?? 'Kalkulator Menu';
  String get businessAddress => _user?.businessAddress ?? '';
  bool get isLoggedIn => _user != null;

  void setUser(User user) {
    _user = user;
    notifyListeners();
  }

  void clear() {
    _user = null;
    notifyListeners();
  }
}
