import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';

class MiniCalendar extends StatelessWidget {
  final DateTime currentMonth;
  final Set<String> datesWithEvents;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<int> onDaySelected;

  const MiniCalendar({
    super.key,
    required this.currentMonth,
    required this.datesWithEvents,
    required this.onMonthChanged,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(currentMonth.year, currentMonth.month, 1);
    final lastDay = DateTime(currentMonth.year, currentMonth.month + 1, 0);
    final startWeekday = firstDay.weekday % 7;
    final daysInMonth = lastDay.day;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => onMonthChanged(DateTime(currentMonth.year, currentMonth.month - 1, 1)),
                  child: Container(
                    height: 48,
                    width: 48,
                    child: Icon(Icons.chevron_left, color: AppColors.governmentBlue),
                  ),
                ),
                Text(
                  DateFormat('MMMM yyyy').format(currentMonth),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.governmentBlue,
                  ),
                ),
                GestureDetector(
                  onTap: () => onMonthChanged(DateTime(currentMonth.year, currentMonth.month + 1, 1)),
                  child: Container(
                    height: 48,
                    width: 48,
                    child: Icon(Icons.chevron_right, color: AppColors.governmentBlue),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                  .map((d) => SizedBox(
                        width: 36,
                        child: Text(
                          d,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 8),
            ...List.generate((startWeekday + daysInMonth + 6) ~/ 7, (rowIndex) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(7, (colIndex) {
                  final day = rowIndex * 7 + colIndex - startWeekday + 1;
                  if (day < 1 || day > daysInMonth) {
                    return const SizedBox(width: 36, height: 36);
                  }
                  final hasEvent = datesWithEvents.contains(day.toString());
                  return GestureDetector(
                    onTap: () => onDaySelected(day),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: hasEvent ? AppColors.governmentBlue.withOpacity(0.08) : null,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Center(
                        child: Text(
                          day.toString(),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: hasEvent ? FontWeight.w600 : null,
                            color: hasEvent ? AppColors.governmentBlue : null,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              );
            }),
          ],
        ),
      ),
    );
  }
}
