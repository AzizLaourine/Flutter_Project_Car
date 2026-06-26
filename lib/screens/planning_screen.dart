import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../providers/vehicle_provider.dart';
import '../providers/intervention_provider.dart';
import '../models/vehicle_model.dart';
import '../models/intervention_model.dart';

class PlanningScreen extends StatefulWidget {
  const PlanningScreen({super.key});

  @override
  State<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends State<PlanningScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<dynamic>> _events = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _loadEvents();
  }

  void _loadEvents() {
    final vehicleProvider = context.read<VehicleProvider>();
    final interventionProvider = context.read<InterventionProvider>();

    _events.clear();

    // Add maintenance reminders
    for (final vehicle in vehicleProvider.vehicles) {
      if (vehicle.nextMaintenanceDate != null) {
        final date = DateTime(
          vehicle.nextMaintenanceDate!.year,
          vehicle.nextMaintenanceDate!.month,
          vehicle.nextMaintenanceDate!.day,
        );
        _events[date] = _events[date] ?? [];
        _events[date]!.add({
          'type': 'reminder',
          'vehicle': vehicle,
          'title': '🔧 Entretien ${vehicle.brand} ${vehicle.model}',
        });
      }
    }

    // Add interventions
    for (final intervention in interventionProvider.interventions) {
      final date = DateTime(
        intervention.date.year,
        intervention.date.month,
        intervention.date.day,
      );
      _events[date] = _events[date] ?? [];
      _events[date]!.add({
        'type': 'intervention',
        'intervention': intervention,
        'title': intervention.type.label,
      });
    }
  }

  List<dynamic> _getEventsForDay(DateTime day) {
    return _events[DateTime(day.year, day.month, day.day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final vehicleProvider = context.watch<VehicleProvider>();
    final interventionProvider = context.watch<InterventionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Planning'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _loadEvents();
              setState(() {});
            },
          ),
        ],
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day);
            },
            calendarFormat: CalendarFormat.month,
            eventLoader: _getEventsForDay,
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            calendarStyle: CalendarStyle(
              selectedDecoration: const BoxDecoration(
                color: Color(0xFF0A84FF),
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: const Color(0xFF0A84FF).withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              markerDecoration: const BoxDecoration(
                color: Color(0xFF0A84FF),
                shape: BoxShape.circle,
              ),
              weekendTextStyle: const TextStyle(color: Colors.red),
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _selectedDay != null
                ? _buildEventsList(
                    context,
                    _selectedDay!,
                    vehicleProvider,
                    interventionProvider,
                  )
                : const Center(
                    child: Text('Sélectionnez une date'),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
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
        icon: const Icon(Icons.add),
        label: const Text('Ajouter intervention'),
      ),
    );
  }

  Widget _buildEventsList(
    BuildContext context,
    DateTime day,
    VehicleProvider vehicleProvider,
    InterventionProvider interventionProvider,
  ) {
    final events = _getEventsForDay(day);

    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_busy,
              size: 60,
              color: Colors.grey.shade600,
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun événement pour ce jour',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        if (event['type'] == 'reminder') {
          final vehicle = event['vehicle'] as VehicleModel;
          return _buildReminderCard(context, vehicle);
        } else if (event['type'] == 'intervention') {
          final intervention = event['intervention'] as InterventionModel;
          final vehicle =
              vehicleProvider.getVehicleById(intervention.vehicleId);
          return _buildInterventionCard(context, intervention, vehicle);
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildReminderCard(
    BuildContext context,
    VehicleModel vehicle,
  ) {
    final daysUntil =
        vehicle.nextMaintenanceDate!.difference(DateTime.now()).inDays;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: daysUntil < 0
                    ? Colors.red.withOpacity(0.2)
                    : daysUntil < 7
                        ? Colors.orange.withOpacity(0.2)
                        : Colors.green.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                daysUntil < 0
                    ? Icons.warning
                    : daysUntil < 7
                        ? Icons.alarm
                        : Icons.calendar_today,
                color: daysUntil < 0
                    ? Colors.red
                    : daysUntil < 7
                        ? Colors.orange
                        : Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🔧 Entretien prévu',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${vehicle.brand} ${vehicle.model}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  DateFormat('dd/MM/yyyy').format(vehicle.nextMaintenanceDate!),
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  daysUntil < 0
                      ? '⚠️ Dépassé'
                      : daysUntil == 0
                          ? "Aujourd'hui"
                          : daysUntil == 1
                              ? 'Demain'
                              : 'Dans $daysUntil jours',
                  style: TextStyle(
                    color: daysUntil < 0
                        ? Colors.red
                        : daysUntil < 7
                            ? Colors.orange
                            : Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInterventionCard(
    BuildContext context,
    InterventionModel intervention,
    VehicleModel? vehicle,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
          '${vehicle?.brand ?? ''} ${vehicle?.model ?? ''} • ${intervention.mileage} km',
        ),
        trailing: Text(
          '${intervention.price.toStringAsFixed(2)} €',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF0A84FF),
          ),
        ),
        isThreeLine: false,
      ),
    );
  }
}
