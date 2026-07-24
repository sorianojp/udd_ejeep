import 'package:flutter/material.dart';

import '../../core/app_ui.dart';

const Color adminThemeColor = Color(0xFF1A237E);
const Color driverThemeColor = Color(0xFF05056A);
const List<String> driverDayOptions = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String driverDayRangeLabel(String? fromDay, String? toDay) {
  final from = fromDay?.trim() ?? '';
  final to = toDay?.trim() ?? '';
  if (from.isEmpty || to.isEmpty) return '';
  return '$from - $to';
}

(String?, String?) parseDriverDayRange(String value) {
  final parts = value.split(' - ');
  if (parts.length == 2 &&
      driverDayOptions.contains(parts.first) &&
      driverDayOptions.contains(parts.last)) {
    return (parts.first, parts.last);
  }
  return (null, null);
}

InputDecoration driverInputDecoration({
  required String label,
  required IconData icon,
}) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: AppUi.formSurface,
    contentPadding: AppUi.fieldContentPadding,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppUi.fieldRadius),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppUi.fieldRadius),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppUi.fieldRadius),
      borderSide: const BorderSide(color: driverThemeColor, width: 1.4),
    ),
  );
}

class TimeSelectField extends StatelessWidget {
  const TimeSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppUi.fieldRadius),
        onTap: onTap,
        child: InputDecorator(
          decoration: driverInputDecoration(label: label, icon: Icons.schedule),
          child: Text(
            value.isEmpty ? 'Select' : value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: value.isEmpty ? Colors.grey.shade700 : AppUi.textPrimary,
              fontWeight: value.isEmpty ? FontWeight.w500 : FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
