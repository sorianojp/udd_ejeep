import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/firebase_tracking_service.dart';

const Color _studentThemeColor = Color(0xFF212121);
const Color _driverThemeColor = Color(0xFF05056A);

class StudentDriverListScreen extends StatelessWidget {
  const StudentDriverListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final trackingService = context.watch<FirebaseTrackingService>();
    final driverIds = trackingService.getDriverIds().toList()
      ..sort((a, b) {
        final aRoute = trackingService.driverEJeepRouteFor(a);
        final bRoute = trackingService.driverEJeepRouteFor(b);
        final routeCompare = aRoute.compareTo(bRoute);
        if (routeCompare != 0) return routeCompare;
        return trackingService
            .displayNameFor(a)
            .compareTo(trackingService.displayNameFor(b));
      });
    final statusMessage = trackingService.liveDataStatusMessage;

    return Scaffold(
      appBar: AppBar(
        title: const Text('EJeep Schedules'),
        backgroundColor: _studentThemeColor,
        foregroundColor: Colors.white,
      ),
      body: driverIds.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.directions_bus_filled_outlined,
                      color: Colors.grey.shade400,
                      size: 48,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      statusMessage ?? 'No drivers available yet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: driverIds.length + 1,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _DriverListSummary(
                    count: driverIds.length,
                    statusMessage: statusMessage,
                  );
                }

                final driverId = driverIds[index - 1];
                return _DriverScheduleCard(
                  driverName: trackingService.displayNameFor(driverId),
                  ejeepName: trackingService.driverEJeepNameFor(driverId),
                  route: trackingService.driverEJeepRouteFor(driverId),
                  schedule: trackingService.driverEJeepScheduleLabelFor(
                    driverId,
                  ),
                  isOnline: trackingService.getLocation(driverId) != null,
                  isFull: trackingService.isDriverFull(driverId),
                );
              },
            ),
    );
  }
}

class _DriverListSummary extends StatelessWidget {
  const _DriverListSummary({required this.count, required this.statusMessage});

  final int count;
  final String? statusMessage;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _driverThemeColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _driverThemeColor.withValues(alpha: 0.14)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _driverThemeColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.route, color: _driverThemeColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    count == 1 ? '1 driver' : '$count drivers',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (statusMessage != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      statusMessage!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DriverScheduleCard extends StatelessWidget {
  const _DriverScheduleCard({
    required this.driverName,
    required this.ejeepName,
    required this.route,
    required this.schedule,
    required this.isOnline,
    required this.isFull,
  });

  final String driverName;
  final String ejeepName;
  final String route;
  final String schedule;
  final bool isOnline;
  final bool isFull;

  @override
  Widget build(BuildContext context) {
    final statusColor = isFull
        ? Colors.red
        : isOnline
        ? _driverThemeColor
        : Colors.grey;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isOnline
            ? _driverThemeColor.withValues(alpha: 0.035)
            : Colors.grey.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                isFull ? Icons.event_seat : Icons.directions_bus,
                color: statusColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              driverName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _valueOrFallback(ejeepName, 'EJeep not set'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _ScheduleStatusBadge(
                        label: isFull
                            ? 'Full'
                            : isOnline
                            ? 'Online'
                            : 'Offline',
                        color: statusColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _ScheduleInfoRow(
                    icon: Icons.route,
                    label: 'Route',
                    value: _valueOrFallback(route, 'Route not set'),
                  ),
                  const SizedBox(height: 8),
                  _ScheduleInfoRow(
                    icon: Icons.schedule,
                    label: 'Schedule',
                    value: _valueOrFallback(schedule, 'Schedule not set'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _valueOrFallback(String value, String fallback) {
    return value.trim().isEmpty ? fallback : value.trim();
  }
}

class _ScheduleStatusBadge extends StatelessWidget {
  const _ScheduleStatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _ScheduleInfoRow extends StatelessWidget {
  const _ScheduleInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: _driverThemeColor),
        const SizedBox(width: 7),
        SizedBox(
          width: 62,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
