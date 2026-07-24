import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../core/app_ui.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/firebase_tracking_service.dart';
import 'driver_form_controls.dart';

class AdminEditDriverScreen extends StatefulWidget {
  const AdminEditDriverScreen({super.key});

  @override
  State<AdminEditDriverScreen> createState() => _AdminEditDriverScreenState();
}

class _AdminEditDriverScreenState extends State<AdminEditDriverScreen> {
  String? _selectedDriverId;
  final TextEditingController _driverNameController = TextEditingController();
  final TextEditingController _ejeepNameController = TextEditingController();
  final TextEditingController _ejeepRouteController = TextEditingController();
  final TextEditingController _ejeepStartTimeController =
      TextEditingController();
  final TextEditingController _ejeepEndTimeController = TextEditingController();
  String? _selectedFromDay;
  String? _selectedToDay;
  bool _isSaving = false;
  String? _message;

  @override
  void dispose() {
    _driverNameController.dispose();
    _ejeepNameController.dispose();
    _ejeepRouteController.dispose();
    _ejeepStartTimeController.dispose();
    _ejeepEndTimeController.dispose();
    super.dispose();
  }

  void _selectDriver(String driverId, FirebaseTrackingService trackingService) {
    final parsedRange = parseDriverDayRange(
      trackingService.driverEJeepDayRangeFor(driverId),
    );

    setState(() {
      _selectedDriverId = driverId;
      _driverNameController.text = trackingService.displayNameFor(driverId);
      _ejeepNameController.text = trackingService.driverEJeepNameFor(driverId);
      _ejeepRouteController.text = trackingService.driverEJeepRouteFor(
        driverId,
      );
      _ejeepStartTimeController.text = trackingService.driverEJeepStartTimeFor(
        driverId,
      );
      _ejeepEndTimeController.text = trackingService.driverEJeepEndTimeFor(
        driverId,
      );
      _selectedFromDay = parsedRange.$1;
      _selectedToDay = parsedRange.$2;
      _message = null;
    });
  }

  Future<void> _pickTime(TextEditingController controller) async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (selectedTime == null || !mounted) return;

    setState(() {
      controller.text = selectedTime.format(context);
    });
  }

  Future<void> _saveDriver(FirebaseAuthService authService) async {
    final driverId = _selectedDriverId;
    if (driverId == null) return;

    final name = _driverNameController.text.trim();
    final ejeepName = _ejeepNameController.text.trim();
    final ejeepRoute = _ejeepRouteController.text.trim();
    final ejeepDayRange = driverDayRangeLabel(_selectedFromDay, _selectedToDay);
    final ejeepStartTime = _ejeepStartTimeController.text.trim();
    final ejeepEndTime = _ejeepEndTimeController.text.trim();

    if (name.isEmpty ||
        ejeepName.isEmpty ||
        ejeepRoute.isEmpty ||
        ejeepDayRange.isEmpty ||
        ejeepStartTime.isEmpty ||
        ejeepEndTime.isEmpty) {
      setState(() {
        _message =
            'Driver name, eJeep details, day range, and time range are required.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _message = null;
    });

    final success = await authService.updateDriverProfile(
      driverId: driverId,
      name: name,
      ejeepName: ejeepName,
      ejeepRoute: ejeepRoute,
      ejeepDayRange: ejeepDayRange,
      ejeepStartTime: ejeepStartTime,
      ejeepEndTime: ejeepEndTime,
    );

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _message = success
          ? 'Driver updated.'
          : authService.lastError ?? 'Could not update driver.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.read<FirebaseAuthService>();
    final trackingService = context.watch<FirebaseTrackingService>();
    final driverIds = List<String>.of(trackingService.getDriverIds())
      ..sort(
        (a, b) => trackingService
            .displayNameFor(a)
            .compareTo(trackingService.displayNameFor(b)),
      );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Driver'),
        backgroundColor: adminThemeColor,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.admin),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: adminThemeColor.withValues(alpha: 0.16)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.edit, color: adminThemeColor),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Select Driver',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (driverIds.isEmpty)
                    Text(
                      'No driver accounts yet.',
                      style: TextStyle(color: Colors.grey.shade700),
                    )
                  else
                    ...driverIds.map(
                      (driverId) => _DriverSelectTile(
                        driverName: trackingService.displayNameFor(driverId),
                        ejeepName: trackingService.driverEJeepNameFor(driverId),
                        route: trackingService.driverEJeepRouteFor(driverId),
                        schedule: trackingService.driverEJeepScheduleLabelFor(
                          driverId,
                        ),
                        isSelected: driverId == _selectedDriverId,
                        onTap: () => _selectDriver(driverId, trackingService),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_selectedDriverId != null)
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: driverThemeColor.withValues(alpha: 0.18),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Driver Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _driverNameController,
                      decoration: driverInputDecoration(
                        label: 'Driver full name',
                        icon: Icons.badge_outlined,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _ejeepNameController,
                      decoration: driverInputDecoration(
                        label: 'EJeep name',
                        icon: Icons.directions_bus,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _ejeepRouteController,
                      decoration: driverInputDecoration(
                        label: 'Route',
                        icon: Icons.route,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedFromDay,
                      decoration: driverInputDecoration(
                        label: 'From',
                        icon: Icons.calendar_today,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      items: driverDayOptions
                          .map(
                            (day) => DropdownMenuItem<String>(
                              value: day,
                              child: Text(day),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedFromDay = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedToDay,
                      decoration: driverInputDecoration(
                        label: 'To',
                        icon: Icons.calendar_today,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      items: driverDayOptions
                          .map(
                            (day) => DropdownMenuItem<String>(
                              value: day,
                              child: Text(day),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedToDay = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TimeSelectField(
                      label: 'Start time',
                      value: _ejeepStartTimeController.text,
                      onTap: () => _pickTime(_ejeepStartTimeController),
                    ),
                    const SizedBox(height: 12),
                    TimeSelectField(
                      label: 'End time',
                      value: _ejeepEndTimeController.text,
                      onTap: () => _pickTime(_ejeepEndTimeController),
                    ),
                    const SizedBox(height: 12),
                    if (_message != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          _message!,
                          style: TextStyle(
                            color: _message == 'Driver updated.'
                                ? driverThemeColor
                                : Colors.red,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    SizedBox(
                      width: double.infinity,
                      height: AppUi.buttonHeight,
                      child: FilledButton.icon(
                        onPressed: _isSaving
                            ? null
                            : () => _saveDriver(authService),
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save),
                        label: Text(_isSaving ? 'Saving...' : 'Save changes'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DriverSelectTile extends StatelessWidget {
  const _DriverSelectTile({
    required this.driverName,
    required this.ejeepName,
    required this.route,
    required this.schedule,
    required this.isSelected,
    required this.onTap,
  });

  final String driverName;
  final String ejeepName;
  final String route;
  final String schedule;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: isSelected
            ? driverThemeColor
            : driverThemeColor.withValues(alpha: 0.1),
        foregroundColor: isSelected ? Colors.white : driverThemeColor,
        child: const Icon(Icons.directions_bus),
      ),
      title: Text(
        ejeepName.isEmpty ? driverName : '$driverName • $ejeepName',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        [
          if (route.isNotEmpty) route,
          if (schedule.isNotEmpty) schedule,
        ].join(' • '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Icon(isSelected ? Icons.check_circle : Icons.edit),
      onTap: onTap,
    );
  }
}
