import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/intervention_model.dart';
import 'vehicle_provider.dart';

class InterventionProvider extends ChangeNotifier {
  final VehicleProvider _vehicleProvider;

  List<InterventionModel> _interventions = [];
  bool _isLoading = false;
  String? _error;

  List<InterventionModel> get interventions => _interventions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  InterventionProvider(this._vehicleProvider) {
    _loadInterventions();
  }

  Future<void> _loadInterventions() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final interventionsJson = prefs.getStringList('interventions') ?? [];

      _interventions = interventionsJson.map((jsonString) {
        return InterventionModel.fromJson(
            Map<String, dynamic>.from(Map.from(jsonDecode(jsonString))));
      }).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Erreur lors du chargement des interventions';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addIntervention(InterventionModel intervention) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newIntervention = intervention.copyWith(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      _interventions.insert(0, newIntervention);
      await _saveInterventions();

      // Update vehicle last maintenance date
      final vehicle = _vehicleProvider.getVehicleById(intervention.vehicleId);
      if (vehicle != null) {
        final updatedVehicle = vehicle.copyWith(
          lastMaintenanceDate: intervention.date,
          mileage: intervention.mileage,
          updatedAt: DateTime.now(),
        );
        await _vehicleProvider.updateVehicle(updatedVehicle);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Erreur lors de l\'ajout de l\'intervention';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateIntervention(InterventionModel intervention) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final index = _interventions.indexWhere((i) => i.id == intervention.id);
      if (index != -1) {
        _interventions[index] =
            intervention.copyWith(updatedAt: DateTime.now());
        await _saveInterventions();
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Erreur lors de la mise à jour de l\'intervention';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteIntervention(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _interventions.removeWhere((i) => i.id == id);
      await _saveInterventions();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Erreur lors de la suppression de l\'intervention';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  List<InterventionModel> getInterventionsForVehicle(String vehicleId) {
    return _interventions.where((i) => i.vehicleId == vehicleId).toList();
  }

  double getTotalSpent() {
    return _interventions.fold(0.0, (sum, i) => sum + i.price);
  }

  double getTotalSpentForVehicle(String vehicleId) {
    return _interventions
        .where((i) => i.vehicleId == vehicleId)
        .fold(0.0, (sum, i) => sum + i.price);
  }

  Future<void> refreshInterventions() async {
    await _loadInterventions();
  }

  Future<void> _saveInterventions() async {
    final prefs = await SharedPreferences.getInstance();
    final interventionsJson =
        _interventions.map((i) => jsonEncode(i.toJson())).toList();
    await prefs.setStringList('interventions', interventionsJson);
  }
}
