import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/event.dart';

/// Event data service with local mock JSON.
/// Replace asset loading with API client when backend is ready.
class EventService {
  static const _assetPath = 'assets/data/events.json';

  List<EsevEvent>? _cache;

  Future<List<EsevEvent>> getEvents() async {
    if (_cache != null) return _cache!;

    try {
      final jsonString = await rootBundle.loadString(_assetPath);
      final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
      _cache = jsonList
          .map((item) => EsevEvent.fromJson(item as Map<String, dynamic>))
          .toList();
      return _cache!;
    } catch (e) {
      throw EventServiceException('Etkinlikler yüklenemedi: $e');
    }
  }

  Future<EsevEvent?> getEventById(String id) async {
    final events = await getEvents();
    try {
      return events.firstWhere((event) => event.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<EsevEvent>> getUpcomingEvents({int? limit}) async {
    final events = await getEvents();
    final upcoming = events.where((e) => e.isUpcoming).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (limit != null && upcoming.length > limit) {
      return upcoming.sublist(0, limit);
    }
    return upcoming;
  }

  Future<List<EsevEvent>> getPastEvents() async {
    final events = await getEvents();
    final past = events.where((e) => !e.isUpcoming).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return past;
  }

  void clearCache() => _cache = null;
}

class EventServiceException implements Exception {
  final String message;

  const EventServiceException(this.message);

  @override
  String toString() => message;
}
