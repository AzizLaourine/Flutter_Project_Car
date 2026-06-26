import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/intervention_provider.dart';
import '../providers/vehicle_provider.dart';
import '../models/intervention_model.dart';

class InterventionHistoryScreen extends StatefulWidget {
  const InterventionHistoryScreen({super.key});

  @override
  State<InterventionHistoryScreen> createState() =>
      _InterventionHistoryScreenState();
}

class _InterventionHistoryScreenState extends State<InterventionHistoryScreen> {
  String? _selectedVehicleId;
  DateTime? _startDate;
  DateTime? _endDate;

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
    if (_startDate != null) {
      interventions =
          interventions.where((i) => i.date.isAfter(_startDate!)).toList();
    }
    if (_endDate != null) {
      interventions =
          interventions.where((i) => i.date.isBefore(_endDate!)).toList();
    }

    final totalSpent = interventions.fold(0.0, (sum, i) => sum + i.price);
    final avgPrice =
        interventions.isEmpty ? 0.0 : totalSpent / interventions.length;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Historique des interventions'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Liste'),
              Tab(text: 'Statistiques'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () => _showFilterDialog(context),
            ),
          ],
        ),
        body: TabBarView(
          children: [
            // Liste des interventions
            interventionProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : interventions.isEmpty
                    ? _buildEmptyState(context)
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: interventions.length,
                        itemBuilder: (context, index) {
                          final intervention = interventions[index];
                          final vehicle = vehicleProvider
                              .getVehicleById(intervention.vehicleId);
                          return _buildHistoryCard(
                            context,
                            intervention,
                            vehicle?.brand ?? '',
                            vehicle?.model ?? '',
                          );
                        },
                      ),
            // Statistiques
            interventionProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : interventions.isEmpty
                    ? _buildEmptyState(context)
                    : _buildStatistics(
                        context, interventions, totalSpent, avgPrice),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_outlined,
            size: 80,
            color: Colors.grey.shade600,
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucune intervention trouvée',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(
    BuildContext context,
    InterventionModel intervention,
    String brand,
    String model,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF0A84FF).withOpacity(0.2),
                  child: Icon(
                    intervention.type.icon,
                    color: const Color(0xFF0A84FF),
                  ),
                ),
                const SizedBox(width: 12),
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
                      Text(
                        '$brand $model',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${intervention.price.toStringAsFixed(2)} €',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0A84FF),
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _buildInfoChip(Icons.calendar_today,
                    DateFormat('dd/MM/yyyy').format(intervention.date)),
                _buildInfoChip(Icons.speed, '${intervention.mileage} km'),
                _buildInfoChip(Icons.location_on, intervention.location),
              ],
            ),
            if (intervention.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                intervention.description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade400,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white70),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(
    BuildContext context,
    List<InterventionModel> interventions,
    double totalSpent,
    double avgPrice,
  ) {
    final byType = <InterventionType, int>{};
    for (final intervention in interventions) {
      byType[intervention.type] = (byType[intervention.type] ?? 0) + 1;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total dépensé',
                  '${totalSpent.toStringAsFixed(2)} €',
                  Icons.attach_money,
                  const Color(0xFF0A84FF),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  'Moyenne',
                  '${avgPrice.toStringAsFixed(2)} €',
                  Icons.trending_up,
                  const Color(0xFF5AC8FA),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total interventions',
                  interventions.length.toString(),
                  Icons.build,
                  const Color(0xFFFF9500),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  'Types',
                  byType.length.toString(),
                  Icons.category,
                  const Color(0xFFAF52DE),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Répartition par type',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sections: byType.entries.map((entry) {
                          final percentage = entry.value / interventions.length;
                          return PieChartSectionData(
                            value: percentage,
                            title: '${(percentage * 100).round()}%',
                            color: _getColorForType(entry.key),
                            radius: 50,
                            titleStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );
                        }).toList(),
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: byType.entries.map((entry) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: _getColorForType(entry.key),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${entry.key.label} (${entry.value})',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColorForType(InterventionType type) {
    switch (type) {
      case InterventionType.oilChange:
        return Colors.blue;
      case InterventionType.chainReplacement:
        return Colors.green;
      case InterventionType.battery:
        return Colors.orange;
      case InterventionType.tires:
        return Colors.purple;
      case InterventionType.wipers:
        return Colors.cyan;
      case InterventionType.filters:
        return Colors.red;
      case InterventionType.lights:
        return Colors.yellow;
      case InterventionType.suspension:
        return Colors.teal;
      case InterventionType.steering:
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  void _showFilterDialog(BuildContext context) {
    final vehicleProvider = context.read<VehicleProvider>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtrer l\'historique'),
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
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(
                  _startDate != null
                      ? 'Du: ${DateFormat('dd/MM/yyyy').format(_startDate!)}'
                      : 'Date de début',
                ),
                trailing: _startDate != null
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.red),
                        onPressed: () => setState(() => _startDate = null),
                      )
                    : null,
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() => _startDate = date);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(
                  _endDate != null
                      ? 'Au: ${DateFormat('dd/MM/yyyy').format(_endDate!)}'
                      : 'Date de fin',
                ),
                trailing: _endDate != null
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.red),
                        onPressed: () => setState(() => _endDate = null),
                      )
                    : null,
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() => _endDate = date);
                  }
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
                _startDate = null;
                _endDate = null;
              });
              Navigator.pop(context);
            },
            child: const Text('Effacer les filtres'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Appliquer'),
          ),
        ],
      ),
    );
  }
}
