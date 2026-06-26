import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/vehicle_provider.dart';
import '../models/vehicle_model.dart';

class EditVehicleScreen extends StatefulWidget {
  const EditVehicleScreen({super.key});

  @override
  State<EditVehicleScreen> createState() => _EditVehicleScreenState();
}

class _EditVehicleScreenState extends State<EditVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  late VehicleModel _vehicle;
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late TextEditingController _yearController;
  late TextEditingController _licensePlateController;
  late TextEditingController _vinController;
  late TextEditingController _mileageController;
  late TextEditingController _colorController;
  late DateTime _purchaseDate;
  DateTime? _nextMaintenanceDate;
  bool _isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isLoading) {
      final args = ModalRoute.of(context)?.settings.arguments as String?;
      if (args != null) {
        final vehicle = context.read<VehicleProvider>().getVehicleById(args);
        if (vehicle != null) {
          _initializeControllers(vehicle);
          _vehicle = vehicle;
          _isLoading = false;
        }
      }
    }
  }

  void _initializeControllers(VehicleModel vehicle) {
    _brandController = TextEditingController(text: vehicle.brand);
    _modelController = TextEditingController(text: vehicle.model);
    _yearController = TextEditingController(text: vehicle.year);
    _licensePlateController = TextEditingController(text: vehicle.licensePlate);
    _vinController = TextEditingController(text: vehicle.vin);
    _mileageController =
        TextEditingController(text: vehicle.mileage.toString());
    _colorController = TextEditingController(text: vehicle.color ?? '');
    _purchaseDate = vehicle.purchaseDate;
    _nextMaintenanceDate = vehicle.nextMaintenanceDate;
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _licensePlateController.dispose();
    _vinController.dispose();
    _mileageController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isPurchase) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          isPurchase ? _purchaseDate : (_nextMaintenanceDate ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF0A84FF),
              onPrimary: Colors.white,
              surface: Color(0xFF1C1C1E),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isPurchase) {
          _purchaseDate = picked;
        } else {
          _nextMaintenanceDate = picked;
        }
      });
    }
  }

  Future<void> _updateVehicle() async {
    if (!_formKey.currentState!.validate()) return;

    final vehicleProvider = context.read<VehicleProvider>();

    final updatedVehicle = _vehicle.copyWith(
      brand: _brandController.text.trim(),
      model: _modelController.text.trim(),
      year: _yearController.text.trim(),
      licensePlate: _licensePlateController.text.trim().toUpperCase(),
      vin: _vinController.text.trim().toUpperCase(),
      mileage: int.parse(_mileageController.text.trim()),
      purchaseDate: _purchaseDate,
      nextMaintenanceDate: _nextMaintenanceDate,
      color: _colorController.text.isNotEmpty ? _colorController.text : null,
      updatedAt: DateTime.now(),
    );

    final success = await vehicleProvider.updateVehicle(updatedVehicle);

    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Véhicule mis à jour avec succès'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(vehicleProvider.error ?? 'Erreur lors de la mise à jour'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Modifier ${_vehicle.brand} ${_vehicle.model}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _brandController,
                        decoration: const InputDecoration(
                          labelText: 'Marque *',
                          prefixIcon: Icon(Icons.business),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer la marque';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _modelController,
                        decoration: const InputDecoration(
                          labelText: 'Modèle *',
                          prefixIcon: Icon(Icons.directions_car),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer le modèle';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _yearController,
                              decoration: const InputDecoration(
                                labelText: 'Année *',
                                prefixIcon: Icon(Icons.calendar_today),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Année requise';
                                }
                                if (value.length != 4) {
                                  return 'Année invalide';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _colorController,
                              decoration: const InputDecoration(
                                labelText: 'Couleur',
                                prefixIcon: Icon(Icons.color_lens),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _licensePlateController,
                        decoration: const InputDecoration(
                          labelText: 'Plaque d\'immatriculation *',
                          prefixIcon: Icon(Icons.confirmation_number),
                        ),
                        textCapitalization: TextCapitalization.characters,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Plaque requise';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _vinController,
                        decoration: const InputDecoration(
                          labelText: 'Numéro VIN',
                          prefixIcon: Icon(Icons.qr_code),
                        ),
                        textCapitalization: TextCapitalization.characters,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _mileageController,
                        decoration: const InputDecoration(
                          labelText: 'Kilométrage *',
                          prefixIcon: Icon(Icons.speed),
                          suffixText: 'km',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Kilométrage requis';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Nombre invalide';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.calendar_today,
                            color: Color(0xFF0A84FF)),
                        title: const Text('Date d\'achat'),
                        subtitle: Text(
                            DateFormat('dd/MM/yyyy').format(_purchaseDate)),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _selectDate(context, true),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.calendar_today,
                            color: Color(0xFF5AC8FA)),
                        title: const Text('Prochain entretien'),
                        subtitle: Text(
                          _nextMaintenanceDate != null
                              ? DateFormat('dd/MM/yyyy')
                                  .format(_nextMaintenanceDate!)
                              : 'Non défini',
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            _nextMaintenanceDate != null
                                ? Icons.clear
                                : Icons.add,
                            color: _nextMaintenanceDate != null
                                ? Colors.red
                                : Colors.green,
                          ),
                          onPressed: () {
                            setState(() {
                              if (_nextMaintenanceDate != null) {
                                _nextMaintenanceDate = null;
                              } else {
                                _selectDate(context, false);
                              }
                            });
                          },
                        ),
                        onTap: () => _selectDate(context, false),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _updateVehicle,
                child: const Text('METTRE À JOUR'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
