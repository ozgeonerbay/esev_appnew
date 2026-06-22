import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/event.dart';

class EventRepository {
  static const _assetPath = 'assets/data/events.json';

  List<EsevEvent>? _cache;

  Future<List<EsevEvent>> getEvents() async {
    if (_cache != null) return _cache!;

    final jsonString = await rootBundle.loadString(_assetPath);
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
    _cache = jsonList
        .map((item) => EsevEvent.fromJson(item as Map<String, dynamic>))
        .toList();
    return _cache!;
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
}
