import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../services/firebase_auth_service.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/app_text_field.dart';
import 'driver_form_controls.dart';

const Color _adminThemeColor = adminThemeColor;
const Color _driverThemeColor = driverThemeColor;

class AdminCreateDriverScreen extends StatefulWidget {
  const AdminCreateDriverScreen({super.key});

  @override
  State<AdminCreateDriverScreen> createState() =>
      _AdminCreateDriverScreenState();
}

class _AdminCreateDriverScreenState extends State<AdminCreateDriverScreen> {
  final TextEditingController _driverNameController = TextEditingController();
  final TextEditingController _driverEmailController = TextEditingController();
  final TextEditingController _driverPasswordController =
      TextEditingController();
  final TextEditingController _ejeepNameController = TextEditingController();
  final TextEditingController _ejeepRouteController = TextEditingController();
  final TextEditingController _ejeepStartTimeController =
      TextEditingController();
  final TextEditingController _ejeepEndTimeController = TextEditingController();
  String? _selectedFromDay;
  String? _selectedToDay;
  bool _isCreatingDriver = false;
  String? _driverFormMessage;

  @override
  void dispose() {
    _driverNameController.dispose();
    _driverEmailController.dispose();
    _driverPasswordController.dispose();
    _ejeepNameController.dispose();
    _ejeepRouteController.dispose();
    _ejeepStartTimeController.dispose();
    _ejeepEndTimeController.dispose();
    super.dispose();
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

  Future<void> _createDriver(FirebaseAuthService authService) async {
    final name = _driverNameController.text.trim();
    final email = _driverEmailController.text.trim();
    final password = _driverPasswordController.text;
    final ejeepName = _ejeepNameController.text.trim();
    final ejeepRoute = _ejeepRouteController.text.trim();
    final ejeepDayRange = driverDayRangeLabel(_selectedFromDay, _selectedToDay);
    final ejeepStartTime = _ejeepStartTimeController.text.trim();
    final ejeepEndTime = _ejeepEndTimeController.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        ejeepName.isEmpty ||
        ejeepRoute.isEmpty ||
        ejeepDayRange.isEmpty ||
        ejeepStartTime.isEmpty ||
        ejeepEndTime.isEmpty) {
      setState(() {
        _driverFormMessage =
            'Driver account, eJeep, route, day range, and time range are required.';
      });
      return;
    }

    setState(() {
      _isCreatingDriver = true;
      _driverFormMessage = null;
    });

    final success = await authService.createDriverAccount(
      email: email,
      password: password,
      name: name,
      ejeepName: ejeepName,
      ejeepRoute: ejeepRoute,
      ejeepDayRange: ejeepDayRange,
      ejeepStartTime: ejeepStartTime,
      ejeepEndTime: ejeepEndTime,
    );

    if (!mounted) return;

    setState(() {
      _isCreatingDriver = false;
      _driverFormMessage = success
          ? 'Driver account created.'
          : authService.lastError ?? 'Could not create driver account.';
    });

    if (success) {
      _driverNameController.clear();
      _driverEmailController.clear();
      _driverPasswordController.clear();
      _ejeepNameController.clear();
      _ejeepRouteController.clear();
      _ejeepStartTimeController.clear();
      _ejeepEndTimeController.clear();
      setState(() {
        _selectedFromDay = null;
        _selectedToDay = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<FirebaseAuthService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Driver'),
        backgroundColor: _adminThemeColor,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.admin),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: _driverThemeColor.withValues(alpha: 0.18)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: _driverThemeColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(10),
                        child: Icon(
                          Icons.directions_bus,
                          color: _driverThemeColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Create Driver Account',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text('Driver can log in after account creation.'),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _driverNameController,
                  label: 'Driver full name',
                  hint: 'Enter full name',
                  icon: Icons.badge_outlined,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _driverEmailController,
                  keyboardType: TextInputType.emailAddress,
                  label: 'Driver email',
                  hint: 'driver@example.com',
                  icon: Icons.alternate_email_rounded,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _driverPasswordController,
                  obscureText: true,
                  label: 'Temporary password',
                  hint: 'Enter temporary password',
                  icon: Icons.lock_outline_rounded,
                ),
                const SizedBox(height: 18),
                const Text(
                  'EJeep Details',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _ejeepNameController,
                  label: 'EJeep name',
                  hint: 'EJeep 01',
                  icon: Icons.directions_bus,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _ejeepRouteController,
                  label: 'Route',
                  hint: 'Campus to Downtown',
                  icon: Icons.route,
                  textInputAction: TextInputAction.next,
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
                if (_driverFormMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _driverFormMessage!,
                      style: TextStyle(
                        color: _driverFormMessage == 'Driver account created.'
                            ? _driverThemeColor
                            : Colors.red,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                AppPrimaryButton(
                  label: _isCreatingDriver ? 'Creating...' : 'Create driver',
                  onPressed: () => _createDriver(authService),
                  isLoading: _isCreatingDriver,
                  icon: Icons.person_add,
                  backgroundColor: _driverThemeColor,
                  foregroundColor: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
