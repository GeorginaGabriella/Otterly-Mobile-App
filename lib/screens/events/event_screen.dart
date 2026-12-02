import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../models/event_data.dart';
import '../../models/event_model.dart';
import '../../widgets/events/calendar_widget.dart';
import '../../widgets/events/event_card_widget.dart';
import '../../widgets/events/event_category_widget.dart';
import '../../widgets/events/event_empty_widget.dart';
import '../../widgets/events/event_search_widget.dart';
import 'event_detail_screen.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  String searchQuery = '';
  String selectedCategory = 'All';
  DateTime selectedDate = DateTime.now();
  bool isDateFilterActive = false;

  final List<String> categories = const [
    'All',
    'Technology',
    'Workshop',
    'Entertainment',
    'Seminar',
    'Sports',
  ];

  late List<EventModel> events;

  @override
  void initState() {
    super.initState();
    events = List<EventModel>.from(EventData.events);
  }

  List<EventModel> get filteredEvents {
    final results = events.where((event) {
      final matchesCategory = selectedCategory == 'All' ||
          event.category == selectedCategory;
      final query = searchQuery.toLowerCase().trim();
      final matchesSearch = event.title.toLowerCase().contains(query) ||
          event.category.toLowerCase().contains(query) ||
          event.location.toLowerCase().contains(query) ||
          event.organizer.toLowerCase().contains(query);
      final eventDate = DateTime.tryParse(event.date);
      final matchesDate = !isDateFilterActive ||
          (eventDate != null &&
              eventDate.year == selectedDate.year &&
              eventDate.month == selectedDate.month &&
              eventDate.day == selectedDate.day);
      return matchesCategory && matchesSearch && matchesDate;
    }).toList();

    results.sort((a, b) => a.date.compareTo(b.date));
    return results;
  }

  void _toggleJoin(EventModel event) {
    setState(() {
      final index = events.indexWhere((item) => item.id == event.id);
      if (index == -1) return;
      final current = events[index];
      final joining = !current.isJoined;
      events[index] = current.copyWith(
        isJoined: joining,
        participants: current.participants + (joining ? 1 : -1),
      );
    });
  }

  Future<void> _openEvent(EventModel event) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EventDetailScreen(
          event: event,
          onJoin: () => _toggleJoin(event),
        ),
      ),
    );
    if (result == true && mounted) {
      setState(() {});
    }
  }

  String _formatDate(DateTime date) {
    const weekdays = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const months = [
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
    return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final results = filteredEvents;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Campus Event Calendar',
                      style: TextStyle(
                        color: AppColors.burgundy,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Temukan kegiatan dan acara seru di kampus UNTAR!',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 20),
                    CalendarWidget(
                      events: events,
                      selectedDate: selectedDate,
                      onDateSelected: (date) {
                        setState(() {
                          selectedDate = date;
                          isDateFilterActive = true;
                        });
                      },
                      onMonthChanged: (date) {
                        setState(() {
                          selectedDate = date;
                          isDateFilterActive = false;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    EventSearchWidget(
                      onChanged: (value) {
                        setState(() {
                          searchQuery = value;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    EventCategoryWidget(
                      categories: categories,
                      selectedCategory: selectedCategory,
                      onSelected: (value) {
                        setState(() {
                          selectedCategory = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        isDateFilterActive
                            ? 'Acara ${_formatDate(selectedDate)}'
                            : 'Upcoming Events',
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      '${results.length} acara',
                      style: const TextStyle(
                        color: AppColors.pink,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (isDateFilterActive)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () {
                        setState(() {
                          isDateFilterActive = false;
                        });
                      },
                      icon: const Icon(Icons.close_rounded, size: 16),
                      label: const Text('Tampilkan semua acara'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.pink,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ),
              if (results.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: EventEmptyWidget(),
                )
              else
                ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final event = results[index];
                    return EventCardWidget(
                      event: event,
                      onTap: () => _openEvent(event),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
