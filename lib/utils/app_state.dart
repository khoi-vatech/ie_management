import 'package:flutter/foundation.dart';

import '../entities/user_entity.dart';

class AppState extends ChangeNotifier {
  bool? _isDarkMode;
  bool get isDarkMode => _isDarkMode ?? false;
  UserEntity? _user;
  DateTime? _time;
  DateTime? get time => _time;
  UserEntity? get user => _user;

  bool get isLoggedIn => _time != null && !isTimeExpired();

  void setDarkMode(bool? isDarkMode) {
    _isDarkMode = isDarkMode;
    notifyListeners(); // báo cho GoRouter biết state đã đổi
  }

  void setTime(DateTime? newTime) {
    _time = newTime;
    notifyListeners(); // báo cho GoRouter biết state đã đổi
  }

  void setUser(UserEntity? user) {
    _user = user;
    notifyListeners();
  }

  void clearTime() {
    _time = null;
    notifyListeners();
  }

  void clearUser() {
    _user = null;
    notifyListeners();
  }

  bool isTimeExpired() {
    return _user == null || _time == null || DateTime.now().isAfter(_time!);
  }

  void clear() {
    _user = null;
    _time = null;
    notifyListeners();
  }

  void set({required UserEntity user, required DateTime time}) {
    _user = user;
    _time = time;
    notifyListeners();
  }
}