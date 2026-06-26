import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/intervention_provider.dart';
import '../models/intervention_model.dart';

class EditInterventionScreen extends StatefulWidget {
  const EditInterventionScreen({super.key});

  @override
  State<EditInterventionScreen> createState() => _EditInterventionScreenState();
}

class _EditInterventionScreenState extends State<EditInterventionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _mileageController = TextEditingController();
  final _priceController = TextEditingController();
  final _notesController = TextEditingController();

  late InterventionModel _intervention;
  late DateTime _date;
  late InterventionType _selectedType;
  bool _isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isLoading) {
      final args = ModalRoute.of(context)?.settings.arguments as String?;
      if (args != null) {
        final intervention = context
            .read<InterventionProvider>()
            .interventions
            .firstWhere((i) => i.id == args);
        _intervention = intervention;
        _initializeControllers(intervention);
        _isLoading = false;
      }
    }
  }

  void _initializeControllers(InterventionModel intervention) {
    _descriptionController.text = intervention.description;
    _locationController.text = intervention.location;
    _mileageController.text = intervention.mileage.toString();
    _priceController.text = intervention.price.toString();
    _notesController.text = intervention.notes ?? '';
    _date = intervention.date;
    _selectedType = intervention.type;
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _locationController.dispose();
    _mileageController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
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
        _date = picked;
      });
    }
  }

  Future<void> _updateIntervention() async {
    if (!_formKey.currentState!.validate()) return;

    final interventionProvider = context.read<InterventionProvider>();

    final updatedIntervention = _intervention.copyWith(
      date: _date,
      mileage: int.parse(_mileageController.text.trim()),
      type: _selectedType,
      description: _descriptionController.text.trim(),
      location: _locationController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      updatedAt: DateTime.now(),
    );

    final success =
        await interventionProvider.updateIntervention(updatedIntervention);

    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Intervention mise à jour avec succès'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              interventionProvider.error ?? 'Erreur lors de la mise à jour'),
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
        title: const Text('Modifier l\'intervention'),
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
                      DropdownButtonFormField<InterventionType>(
                        value: _selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Type d\'intervention *',
                          prefixIcon: Icon(Icons.build),
                        ),
                        items: InterventionType.values.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Row(
                              children: [
                                Icon(type.icon, size: 20),
                                const SizedBox(width: 8),
                                Text(type.label),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedType = value!;
                          });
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
                        title: const Text('Date de l\'intervention'),
                        subtitle: Text(DateFormat('dd/MM/yyyy').format(_date)),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: _selectDate,
                      ),
                      const Divider(),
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
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _priceController,
                        decoration: const InputDecoration(
                          labelText: 'Prix *',
                          prefixIcon: Icon(Icons.attach_money),
                          suffixText: '€',
                        ),
                        keyboardType:
                            TextInputType.numberWithOptions(decimal: true),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Prix requis';
                          }
                          if (double.tryParse(value) == null) {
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
                      TextFormField(
                        controller: _locationController,
                        decoration: const InputDecoration(
                          labelText: 'Lieu *',
                          prefixIcon: Icon(Icons.location_on),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Lieu requis';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description *',
                          prefixIcon: Icon(Icons.description),
                        ),
                        maxLines: 2,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Description requise';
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
                  child: TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes supplémentaires',
                      prefixIcon: Icon(Icons.note),
                    ),
                    maxLines: 3,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _updateIntervention,
                child: const Text('METTRE À JOUR'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
