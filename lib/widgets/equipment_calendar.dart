import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../controllers/availability_controller.dart';
import '../controllers/rental_store.dart';

class EquipmentCalendar extends StatefulWidget {
  const EquipmentCalendar({super.key, required this.equipmentId});
  final String equipmentId;
  @override
  State<EquipmentCalendar> createState() => _EquipmentCalendarState();
}

class _EquipmentCalendarState extends State<EquipmentCalendar> {
  late final AvailabilityController c;
  @override
  void initState() {
    super.initState();
    c = AvailabilityController(widget.equipmentId);
  }

  @override
  void dispose() {
    c.onClose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Obx(() {
    final month = c.month.value;
    final offset = month.weekday - 1;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final selected = c.selected.value;
    final status = c.status(selected);
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              onPressed: () => c.moveMonth(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                MaterialLocalizations.of(context).formatMonthYear(month),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              onPressed: () => c.moveMonth(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        Row(
          children: [
            for (final label in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemCount: offset + days,
          itemBuilder: (context, index) {
            if (index < offset) return const SizedBox.shrink();
            final date = DateTime(month.year, month.month, index - offset + 1);
            final state = c.status(date);
            final color = state == 'Booked'
                ? AppColors.active
                : state == 'Blocked'
                ? AppColors.error
                : AppColors.success;
            final past = date.isBefore(RentalStore.day(DateTime.now()));
            return InkWell(
              onTap: past ? null : () => c.selected.value = date,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                decoration: BoxDecoration(
                  color: selected == date
                      ? AppColors.orange.withAlpha(50)
                      : null,
                  borderRadius: BorderRadius.circular(8),
                  border: selected == date
                      ? Border.all(color: AppColors.orange)
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${date.day}',
                      style: TextStyle(
                        fontSize: 12,
                        color: past
                            ? Theme.of(context).colorScheme.onSurfaceVariant
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    if (!past)
                      Container(
                        width: 4,
                        height: 4,
                        margin: const EdgeInsets.only(top: 3),
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          children: [
            _legend('Available', AppColors.success),
            _legend('Booked', AppColors.active),
            _legend('Blocked', AppColors.error),
          ],
        ),
        const SizedBox(height: 12),
        Text('${RentalStore.dateKey(selected)} • $status'),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: status == 'Booked' ? null : c.toggleSelected,
          child: Text(
            status == 'Blocked'
                ? 'Unblock Selected Date'
                : 'Block Selected Date',
          ),
        ),
      ],
    );
  });
  Widget _legend(String text, Color color) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.circle, color: color, size: 8),
      const SizedBox(width: 4),
      Text(text, style: const TextStyle(fontSize: 10)),
    ],
  );
}
