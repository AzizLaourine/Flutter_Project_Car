import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vehicle_model.dart';

class VehicleProvider extends ChangeNotifier {
  List<VehicleModel> _vehicles = [];
  bool _isLoading = false;
  String? _error;

  List<VehicleModel> get vehicles => _vehicles;
  bool get isLoading => _isLoading;
  String? get error => _error;

  VehicleProvider() {
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final vehiclesJson = prefs.getStringList('vehicles') ?? [];

      _vehicles = vehiclesJson.map((jsonString) {
        return VehicleModel.fromJson(
            Map<String, dynamic>.from(Map.from(jsonDecode(jsonString))));
      }).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Erreur lors du chargement des véhicules';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addVehicle(VehicleModel vehicle) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newVehicle = vehicle.copyWith(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      _vehicles.insert(0, newVehicle);
      await _saveVehicles();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Erreur lors de l\'ajout du véhicule';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateVehicle(VehicleModel vehicle) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final index = _vehicles.indexWhere((v) => v.id == vehicle.id);
      if (index != -1) {
        _vehicles[index] = vehicle.copyWith(updatedAt: DateTime.now());
        await _saveVehicles();
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Erreur lors de la mise à jour du véhicule';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteVehicle(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _vehicles.removeWhere((v) => v.id == id);
      await _saveVehicles();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Erreur lors de la suppression du véhicule';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  VehicleModel? getVehicleById(String id) {
    try {
      return _vehicles.firstWhere((v) => v.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> refreshVehicles() async {
    await _loadVehicles();
  }

  Future<void> _saveVehicles() async {
    final prefs = await SharedPreferences.getInstance();
    final vehiclesJson = _vehicles.map((v) => jsonEncode(v.toJson())).toList();
    await prefs.setStringList('vehicles', vehiclesJson);
  }
}
