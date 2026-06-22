import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../core/constants/app_colors.dart';
import '../core/widgets/app_error_view.dart';
import '../core/widgets/app_loading_indicator.dart';
import '../core/widgets/modern_card.dart';
import '../models/event.dart';
import '../services/event_service.dart';
import '../viewmodels/app_viewmodels.dart';

class EventDetailScreen extends StatefulWidget {
  final String eventId;
  final EventService eventService;

  const EventDetailScreen({
    super.key,
    required this.eventId,
    required this.eventService,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late final EventDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EventDetailViewModel(widget.eventService, widget.eventId);
    _viewModel.addListener(_onChanged);
    _viewModel.loadEvent();
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onChanged);
    _viewModel.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    if (_viewModel.isLoading) {
      return const Scaffold(
        body: AppLoadingIndicator(message: 'Etkinlik yükleniyor...'),
      );
    }

    if (_viewModel.hasError) {
      return Scaffold(
        appBar: AppBar(),
        body: AppErrorView(
          message: _viewModel.errorMessage!,
          onRetry: _viewModel.loadEvent,
        ),
      );
    }

    final event = _viewModel.event;
    if (event == null) {
      return Scaffold(
        appBar: AppBar(),
        body: AppErrorView(
          message: 'Etkinlik bulunamadı',
          onRetry: () => context.pop(),
        ),
      );
    }

    return _EventDetailBody(event: event);
  }
}

class _EventDetailBody extends StatelessWidget {
  final EsevEvent event;

  const _EventDetailBody({required this.event});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMMM yyyy, EEEE', 'tr_TR');
    final timeFormat = DateFormat('HH:mm', 'tr_TR');

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => context.pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    event.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.borderGrey,
                      child: const Icon(Icons.event, size: 64),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.65),
                        ],
                      ),
                    ),
                  ),
                  if (event.isUpcoming)
                    Positioned(
                      top: 100,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryOrange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Yaklaşan',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 24,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ModernCard(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _InfoTile(
                            icon: Icons.calendar_today_outlined,
                            label: 'Tarih',
                            value: dateFormat.format(event.date),
                          ),
                          const Divider(height: 24),
                          _InfoTile(
                            icon: Icons.access_time,
                            label: 'Saat',
                            value: timeFormat.format(event.date),
                          ),
                          const Divider(height: 24),
                          _InfoTile(
                            icon: Icons.location_on_outlined,
                            label: 'Konum',
                            value: event.location,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Etkinlik Hakkında',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    event.description,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      height: 1.6,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primaryOrange.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primaryOrange, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textGrey,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
