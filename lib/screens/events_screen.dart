import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/constants/app_colors.dart';
import '../data/event_repository.dart';
import '../models/event.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen>
    with SingleTickerProviderStateMixin {
  final _eventRepository = EventRepository();
  late TabController _tabController;
  late Future<List<EsevEvent>> _upcomingFuture;
  late Future<List<EsevEvent>> _pastFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _upcomingFuture = _eventRepository.getUpcomingEvents();
    _pastFuture = _eventRepository.getPastEvents();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Etkinlikler'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryOrange,
          unselectedLabelColor: AppColors.textGrey,
          indicatorColor: AppColors.primaryOrange,
          tabs: const [
            Tab(text: 'Yaklaşan Etkinlikler'),
            Tab(text: 'Geçmiş Etkinlikler'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _EventList(future: _upcomingFuture, isUpcoming: true),
          _EventList(future: _pastFuture, isUpcoming: false),
        ],
      ),
    );
  }
}

class _EventList extends StatelessWidget {
  final Future<List<EsevEvent>> future;
  final bool isUpcoming;

  const _EventList({required this.future, required this.isUpcoming});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<EsevEvent>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text('Etkinlikler yüklenemedi: ${snapshot.error}'),
          );
        }

        final events = snapshot.data ?? [];
        if (events.isEmpty) {
          return Center(
            child: Text(
              isUpcoming
                  ? 'Yaklaşan etkinlik bulunmuyor.'
                  : 'Geçmiş etkinlik bulunmuyor.',
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: events.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return _EventCard(event: events[index], isUpcoming: isUpcoming);
          },
        );
      },
    );
  }
}

class _EventCard extends StatelessWidget {
  final EsevEvent event;
  final bool isUpcoming;

  const _EventCard({required this.event, required this.isUpcoming});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMMM yyyy', 'tr_TR');
    final timeFormat = DateFormat('HH:mm', 'tr_TR');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 7,
                child: Image.network(
                  event.image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.borderGrey,
                    child: const Icon(Icons.event, size: 48),
                  ),
                ),
              ),
              if (isUpcoming)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryOrange,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Yaklaşan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                _EventInfoRow(
                  icon: Icons.calendar_today_outlined,
                  text: dateFormat.format(event.date),
                ),
                const SizedBox(height: 6),
                _EventInfoRow(
                  icon: Icons.access_time,
                  text: timeFormat.format(event.date),
                ),
                const SizedBox(height: 6),
                _EventInfoRow(
                  icon: Icons.location_on_outlined,
                  text: event.location,
                ),
                const SizedBox(height: 12),
                Text(
                  event.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EventInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _EventInfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryOrange),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}
