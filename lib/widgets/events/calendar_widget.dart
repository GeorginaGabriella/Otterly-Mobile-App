import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../models/event_model.dart';

class CalendarWidget extends StatefulWidget {
  final List<EventModel> events;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<DateTime> onMonthChanged;

  const CalendarWidget({
    super.key,
    required this.events,
    required this.selectedDate,
    required this.onDateSelected,
    required this.onMonthChanged,
  });

  @override
  State<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  late DateTime displayedMonth;

  final List<String> weekdays = const [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  final List<String> months = const [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  void initState() {
    super.initState();
    displayedMonth = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
    );
  }

  @override
  void didUpdateWidget(covariant CalendarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate.month != widget.selectedDate.month ||
        oldWidget.selectedDate.year != widget.selectedDate.year) {
      displayedMonth = DateTime(
        widget.selectedDate.year,
        widget.selectedDate.month,
      );
    }
  }

  void _changeMonth(int amount) {
    setState(() {
      displayedMonth = DateTime(
        displayedMonth.year,
        displayedMonth.month + amount,
      );
    });
    widget.onMonthChanged(displayedMonth);
  }

  bool _hasEvent(int day) {
    return widget.events.any((event) {
      final date = DateTime.tryParse(event.date);
      return date != null &&
          date.year == displayedMonth.year &&
          date.month == displayedMonth.month &&
          date.day == day;
    });
  }

  bool _isSelected(int day) {
    return widget.selectedDate.year == displayedMonth.year &&
        widget.selectedDate.month == displayedMonth.month &&
        widget.selectedDate.day == day;
  }

  bool _isToday(int day) {
    final now = DateTime.now();
    return now.year == displayedMonth.year &&
        now.month == displayedMonth.month &&
        now.day == day;
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(
      displayedMonth.year,
      displayedMonth.month,
    );
    final firstWeekday = DateTime(
      displayedMonth.year,
      displayedMonth.month,
      1,
    ).weekday;
    final totalCells = ((firstWeekday - 1 + daysInMonth) / 7).ceil() * 7;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => _changeMonth(-1),
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.burgundy,
                ),
              ),
              Text(
                '${months[displayedMonth.month - 1]} ${displayedMonth.year}',
                style: const TextStyle(
                  color: AppColors.burgundy,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => _changeMonth(1),
                icon: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.burgundy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: weekdays.map((day) {
              return Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 4,
              childAspectRatio: 0.9,
            ),
            itemBuilder: (context, index) {
              final day = index - firstWeekday + 2;
              if (day < 1 || day > daysInMonth) {
                return const SizedBox.shrink();
              }

              final selected = _isSelected(day);
              final today = _isToday(day);
              final hasEvent = _hasEvent(day);

              return InkWell(
                onTap: () {
                  widget.onDateSelected(
                    DateTime(
                      displayedMonth.year,
                      displayedMonth.month,
                      day,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: selected ? AppColors.pink : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: today && !selected
                        ? Border.all(color: AppColors.pink, width: 1.3)
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          color: selected
                              ? AppColors.white
                              : AppColors.textDark,
                          fontWeight: selected || today
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: hasEvent
                              ? selected
                                  ? AppColors.white
                                  : AppColors.coral
                              : Colors.transparent,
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
          const Row(
            children: [
              Icon(Icons.circle, color: AppColors.coral, size: 8),
              SizedBox(width: 6),
              Text(
                'Ada acara pada tanggal ini',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
