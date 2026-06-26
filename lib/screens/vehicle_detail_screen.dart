import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/vehicle_provider.dart';
import '../providers/intervention_provider.dart';
import '../models/vehicle_model.dart';
import '../models/intervention_model.dart';

class VehicleDetailScreen extends StatefulWidget {
  const VehicleDetailScreen({super.key});

  @override
  State<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends State<VehicleDetailScreen> {
  late String _vehicleId;
  bool _isLoading = true;
  VehicleModel? _vehicle;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isLoading) {
      final args = ModalRoute.of(context)?.settings.arguments as String?;
      if (args != null) {
        _vehicleId = args;
        _loadVehicle();
      }
    }
  }

  void _loadVehicle() {
    final vehicle = context.read<VehicleProvider>().getVehicleById(_vehicleId);
    setState(() {
      _vehicle = vehicle;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _vehicle == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final vehicle = _vehicle!;
    final interventionProvider = context.watch<InterventionProvider>();
    final interventions =
        interventionProvider.getInterventionsForVehicle(vehicle.id);
    final totalSpent = interventionProvider.getTotalSpentForVehicle(vehicle.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('${vehicle.brand} ${vehicle.model}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/edit-vehicle',
                arguments: vehicle.id,
              ).then((_) => _loadVehicle());
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0A84FF).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.directions_car,
                            color: Color(0xFF0A84FF),
                            size: 40,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${vehicle.brand} ${vehicle.model}',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${vehicle.year} • ${vehicle.licensePlate}',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                              if (vehicle.color != null)
                                Text(
                                  'Couleur: ${vehicle.color}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDetailItem(
                            Icons.speed,
                            'Kilométrage',
                            '${vehicle.mileage} km',
                          ),
                        ),
                        Expanded(
                          child: _buildDetailItem(
                            Icons.calendar_today,
                            'Date d\'achat',
                            DateFormat('dd/MM/yyyy')
                                .format(vehicle.purchaseDate),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (vehicle.fuelType != null)
                          Expanded(
                            child: _buildDetailItem(
                              Icons.local_gas_station,
                              'Carburant',
                              vehicle.fuelType!,
                            ),
                          ),
                        if (vehicle.transmission != null)
                          Expanded(
                            child: _buildDetailItem(
                              Icons.settings,
                              'Transmission',
                              vehicle.transmission!,
                            ),
                          ),
                        if (vehicle.vin.isNotEmpty)
                          Expanded(
                            child: _buildDetailItem(
                              Icons.qr_code,
                              'VIN',
                              vehicle.vin,
                            ),
                          ),
                      ],
                    ),
                    if (vehicle.nextMaintenanceDate != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: Colors.orange.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning, color: Colors.orange),
                            const SizedBox(width: 8),
                            Text(
                              'Prochain entretien: ${DateFormat('dd/MM/yyyy').format(vehicle.nextMaintenanceDate!)}',
                              style: const TextStyle(color: Colors.orange),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Statistiques',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatItem(
                            'Interventions',
                            interventions.length.toString(),
                            Colors.blue,
                          ),
                        ),
                        Expanded(
                          child: _buildStatItem(
                            'Total dépensé',
                            '${totalSpent.toStringAsFixed(2)} €',
                            Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/add-intervention',
                        arguments: vehicle.id,
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter intervention'),
                  ),
                ),
              ],
            ),
            if (interventions.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Historique des interventions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...interventions.take(5).map((intervention) {
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF0A84FF).withOpacity(0.2),
                      child: Icon(
                        intervention.type.icon,
                        color: const Color(0xFF0A84FF),
                      ),
                    ),
                    title: Text(intervention.type.label),
                    subtitle: Text(
                      '${DateFormat('dd/MM/yyyy').format(intervention.date)} • ${intervention.mileage} km',
                    ),
                    trailing: Text(
                      '${intervention.price.toStringAsFixed(2)} €',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0A84FF),
                      ),
                    ),
                    onTap: () {
                      // Navigate to intervention detail
                    },
                  ),
                );
              }),
              if (interventions.length > 5)
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/history');
                    },
                    child: const Text('Voir tout'),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade400),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }
}
