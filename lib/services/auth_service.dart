import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class User {
  final String email;
  final String name;
  final String? phone;
  final DateTime registrationDate;

  User({
    required this.email,
    required this.name,
    this.phone,
    required this.registrationDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'name': name,
      'phone': phone,
      'registrationDate': registrationDate.toIso8601String(),
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      email: json['email'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      registrationDate: DateTime.parse(json['registrationDate'] as String),
    );
  }
}

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  User? _currentUser;
  bool _isAuthenticated = false;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final isAuth = prefs.getBool('is_authenticated') ?? false;

    if (isAuth) {
      try {
        final email = prefs.getString('user_email');
        if (email != null && email.isNotEmpty) {
          final name = prefs.getString('user_name') ?? '';
          final phone = prefs.getString('user_phone');
          final regDateStr = prefs.getString('user_reg_date') ?? DateTime.now().toIso8601String();

          _currentUser = User(
            email: email,
            name: name,
            phone: phone,
            registrationDate: DateTime.parse(regDateStr),
          );
          _isAuthenticated = true;
        }
      } catch (e) {
        await logout();
      }
    }
    notifyListeners();
  }

  Future<bool> register({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final existingUsers = prefs.getStringList('registered_users') ?? [];
      if (existingUsers.contains(email)) {
        return false;
      }

      existingUsers.add(email);
      await prefs.setStringList('registered_users', existingUsers);
      
      await prefs.setString('password_$email', password);
      
      final user = User(
        email: email,
        name: name,
        phone: phone,
        registrationDate: DateTime.now(),
      );

      await prefs.setString('user_email', email);
      await prefs.setString('user_name', name);
      if (phone != null) {
        await prefs.setString('user_phone', phone);
      }
      await prefs.setString('user_reg_date', user.registrationDate.toIso8601String());
      await prefs.setBool('is_authenticated', true);

      _currentUser = user;
      _isAuthenticated = true;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final existingUsers = prefs.getStringList('registered_users') ?? [];
      if (!existingUsers.contains(email)) {
        return false;
      }

      final savedPassword = prefs.getString('password_$email');
      if (savedPassword != password) {
        return false;
      }

      final name = prefs.getString('user_name') ?? '';
      final phone = prefs.getString('user_phone');
      final regDateStr = prefs.getString('user_reg_date') ?? DateTime.now().toIso8601String();

      final user = User(
        email: email,
        name: name,
        phone: phone,
        registrationDate: DateTime.parse(regDateStr),
      );

      await prefs.setString('user_email', email);
      await prefs.setBool('is_authenticated', true);

      _currentUser = user;
      _isAuthenticated = true;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_authenticated', false);
    await prefs.remove('user_email');
    
    _currentUser = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  Future<bool> updateProfile({
    String? name,
    String? phone,
  }) async {
    if (_currentUser == null) return false;

    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (name != null) {
        await prefs.setString('user_name', name);
      }
      if (phone != null) {
        await prefs.setString('user_phone', phone);
      }

      _currentUser = User(
        email: _currentUser!.email,
        name: name ?? _currentUser!.name,
        phone: phone ?? _currentUser!.phone,
        registrationDate: _currentUser!.registrationDate,
      );
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}

