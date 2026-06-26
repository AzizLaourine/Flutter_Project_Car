import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/intervention_provider.dart';
import '../providers/vehicle_provider.dart';
import '../models/intervention_model.dart';

class InterventionListScreen extends StatefulWidget {
  const InterventionListScreen({super.key});

  @override
  State<InterventionListScreen> createState() => _InterventionListScreenState();
}

class _InterventionListScreenState extends State<InterventionListScreen> {
  String? _selectedVehicleId;
  InterventionType? _selectedType;

  @override
  Widget build(BuildContext context) {
    final interventionProvider = context.watch<InterventionProvider>();
    final vehicleProvider = context.watch<VehicleProvider>();

    List<InterventionModel> interventions = interventionProvider.interventions;

    // Apply filters
    if (_selectedVehicleId != null) {
      interventions = interventions
          .where((i) => i.vehicleId == _selectedVehicleId)
          .toList();
    }
    if (_selectedType != null) {
      interventions =
          interventions.where((i) => i.type == _selectedType).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Interventions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(context),
          ),
          if (_selectedVehicleId != null || _selectedType != null)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                setState(() {
                  _selectedVehicleId = null;
                  _selectedType = null;
                });
              },
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => interventionProvider.refreshInterventions(),
          ),
        ],
      ),
      body: interventionProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : interventions.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: interventions.length,
                  itemBuilder: (context, index) {
                    final intervention = interventions[index];
                    final vehicle =
                        vehicleProvider.getVehicleById(intervention.vehicleId);
                    return _buildInterventionCard(
                      context,
                      intervention,
                      vehicle?.brand ?? '',
                      vehicle?.model ?? '',
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (vehicleProvider.vehicles.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Veuillez d\'abord ajouter un véhicule'),
                backgroundColor: Colors.orange,
              ),
            );
            return;
          }
          Navigator.pushNamed(context, '/add-intervention');
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.build, // Fixed icon
            size: 80,
            color: Colors.grey.shade600,
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucune intervention enregistrée',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ajoutez votre première intervention',
            style: TextStyle(color: Colors.white54),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/add-intervention');
            },
            child: const Text('AJOUTER UNE INTERVENTION'),
          ),
        ],
      ),
    );
  }

  Widget _buildInterventionCard(
    BuildContext context,
    InterventionModel intervention,
    String brand,
    String model,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          // Navigate to intervention detail
        },
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF0A84FF).withOpacity(0.2),
                child: Icon(
                  intervention.type.icon,
                  color: const Color(0xFF0A84FF),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      intervention.type.label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$brand $model • ${DateFormat('dd/MM/yyyy').format(intervention.date)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade400,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${intervention.mileage} km • ${intervention.location}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${intervention.price.toStringAsFixed(2)} €',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0A84FF),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                    onPressed: () => _confirmDelete(context, intervention),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    final vehicleProvider = context.read<VehicleProvider>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtrer les interventions'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedVehicleId,
                decoration: const InputDecoration(
                  labelText: 'Véhicule',
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Tous les véhicules'),
                  ),
                  ...vehicleProvider.vehicles.map((vehicle) {
                    return DropdownMenuItem(
                      value: vehicle.id,
                      child: Text('${vehicle.brand} ${vehicle.model}'),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedVehicleId = value;
                  });
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<InterventionType>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Type d\'intervention',
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Tous les types'),
                  ),
                  ...InterventionType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type.label),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedType = value;
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedVehicleId = null;
                _selectedType = null;
              });
              Navigator.pop(context);
            },
            child: const Text('Effacer les filtres'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, InterventionModel intervention) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer l\'intervention'),
        content: Text(
          'Voulez-vous vraiment supprimer cette intervention de type ${intervention.type.label} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await context
                  .read<InterventionProvider>()
                  .deleteIntervention(intervention.id);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Intervention supprimée avec succès'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}
