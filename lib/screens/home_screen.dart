import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/vehicle_provider.dart';
import '../providers/intervention_provider.dart';
import 'vehicle_list_screen.dart';
import 'intervention_list_screen.dart';
import 'planning_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const VehicleListScreen(),
    const InterventionListScreen(),
    const PlanningScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car),
            label: 'Véhicules',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build),
            label: 'Interventions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Planning',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final vehicleProvider = context.watch<VehicleProvider>();
    final interventionProvider = context.watch<InterventionProvider>();

    final totalVehicles = vehicleProvider.vehicles.length;
    final totalInterventions = interventionProvider.interventions.length;
    final totalSpent = interventionProvider.getTotalSpent();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CarCare Pro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await vehicleProvider.refreshVehicles();
          await interventionProvider.refreshInterventions();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bonjour ${authProvider.user?.displayName ?? ''} 👋',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Voici un aperçu de vos véhicules',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      context,
                      Icons.directions_car,
                      'Véhicules',
                      totalVehicles.toString(),
                      const Color(0xFF0A84FF),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      context,
                      Icons.build,
                      'Interventions',
                      totalInterventions.toString(),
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
                      context,
                      Icons.attach_money,
                      'Total dépensé',
                      '${totalSpent.toStringAsFixed(2)} €',
                      const Color(0xFFFF9500),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      context,
                      Icons.calendar_today,
                      'Prochain entretien',
                      _getNextMaintenance(vehicleProvider),
                      const Color(0xFFAF52DE),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (vehicleProvider.vehicles.isNotEmpty) ...[
                const Text(
                  'Vos véhicules',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: vehicleProvider.vehicles.take(5).length,
                    itemBuilder: (context, index) {
                      final vehicle = vehicleProvider.vehicles[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/vehicle-detail',
                              arguments: vehicle.id,
                            );
                          },
                          child: Card(
                            child: Container(
                              width: 200,
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${vehicle.brand} ${vehicle.model}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${vehicle.year} - ${vehicle.licensePlate}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${vehicle.mileage} km',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (interventionProvider.interventions.isNotEmpty) ...[
                const Text(
                  'Dernières interventions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...interventionProvider.interventions
                    .take(3)
                    .map((intervention) {
                  final vehicle = vehicleProvider.getVehicleById(
                    intervention.vehicleId,
                  );
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            const Color(0xFF0A84FF).withOpacity(0.2),
                        child: Icon(
                          intervention.type.icon,
                          color: const Color(0xFF0A84FF),
                        ),
                      ),
                      title: Text(intervention.type.label),
                      subtitle: Text(
                        '${vehicle?.brand ?? ''} ${vehicle?.model ?? ''} • ${intervention.mileage} km',
                      ),
                      trailing: Text(
                        '${intervention.price.toStringAsFixed(2)} €',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0A84FF),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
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

  String _getNextMaintenance(VehicleProvider provider) {
    if (provider.vehicles.isEmpty) return 'Aucun véhicule';

    DateTime? nextDate;
    for (final vehicle in provider.vehicles) {
      if (vehicle.nextMaintenanceDate != null) {
        if (nextDate == null ||
            vehicle.nextMaintenanceDate!.isBefore(nextDate)) {
          nextDate = vehicle.nextMaintenanceDate;
        }
      }
    }

    if (nextDate == null) return 'Non défini';

    final days = nextDate.difference(DateTime.now()).inDays;
    if (days < 0) return '⚠️ Date dépassée';
    if (days == 0) return "Aujourd'hui";
    if (days == 1) return 'Demain';
    return 'Dans $days jours';
  }
}
