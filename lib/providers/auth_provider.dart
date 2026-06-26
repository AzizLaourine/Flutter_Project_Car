import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get error => _error;

  AuthProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        _user = UserModel.fromJson(
            Map<String, dynamic>.from(Map.from(jsonDecode(userJson))));
      }
    } catch (e) {
      _error = 'Error loading user';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> register(
      String email, String password, String displayName) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simple validation
      if (email.isEmpty || password.isEmpty || displayName.isEmpty) {
        _error = 'Tous les champs sont requis';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (password.length < 6) {
        _error = 'Le mot de passe doit contenir au moins 6 caractères';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Create user
      _user = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        email: email,
        displayName: displayName,
        createdAt: DateTime.now(),
      );

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', jsonEncode(_user!.toJson()));
      await prefs.setString('password', password);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Une erreur est survenue';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      final savedPassword = prefs.getString('password');

      if (userJson == null || savedPassword == null) {
        _error = 'Aucun compte trouvé';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final user = UserModel.fromJson(
          Map<String, dynamic>.from(Map.from(jsonDecode(userJson))));

      if (user.email != email || savedPassword != password) {
        _error = 'Email ou mot de passe incorrect';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _user = user;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Une erreur est survenue';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }
}
