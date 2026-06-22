import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;
import 'package:html/dom.dart';

import 'esev_http_client.dart';

/// A course entry scraped from the ESEV website listing page.
class EsevScrapedCourse {
  final String title;
  final String imageUrl;
  final String category;
  final String courseId;

  const EsevScrapedCourse({
    required this.title,
    required this.imageUrl,
    required this.category,
    required this.courseId,
  });
}

/// Fetches and parses course cards from https://www.esev.org/kurslar.
class EsevScraperService {
  static const _coursesUrl = 'https://www.esev.org/kurslar';
  static const _baseUrl = 'https://www.esev.org';
  static const _requestHeaders = {
    'User-Agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    'Accept':
        'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,'
        'image/webp,*/*;q=0.8',
    'Accept-Language': 'tr-TR,tr;q=0.9,en-US;q=0.8,en;q=0.7',
  };

  final http.Client _client;

  EsevScraperService({http.Client? client})
      : _client = client ?? createEsevHttpClient();

  Future<List<EsevScrapedCourse>> fetchCourses() async {
    Object? lastError;

    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        return await _fetchCoursesOnce();
      } catch (error) {
        lastError = error;
        if (attempt == 0) {
          await Future<void>.delayed(const Duration(milliseconds: 800));
        }
      }
    }

    if (lastError is EsevScraperException) {
      throw lastError;
    }
    throw EsevScraperException('Kurslar yüklenemedi: $lastError');
  }

  Future<List<EsevScrapedCourse>> _fetchCoursesOnce() async {
    late final http.Response response;

    try {
      response = await _client
          .get(Uri.parse(_coursesUrl), headers: _requestHeaders)
          .timeout(const Duration(seconds: 30));
    } catch (error) {
      throw EsevScraperException(_networkErrorMessage(error));
    }

    if (response.statusCode != 200) {
      throw EsevScraperException(
        'Kurslar sayfası yüklenemedi (HTTP ${response.statusCode})',
      );
    }

    final html = utf8.decode(response.bodyBytes, allowMalformed: true);
    final document = parse(html);
    final items = document.querySelectorAll('.course-two__item');

    if (items.isEmpty) {
      throw EsevScraperException('Kurs kartları bulunamadı');
    }

    final courses = <EsevScrapedCourse>[];
    for (final item in items) {
      final course = _parseCourseItem(item);
      if (course != null) courses.add(course);
    }

    if (courses.isEmpty) {
      throw EsevScraperException('Kurs verisi çıkarılamadı');
    }

    return courses;
  }

  String _networkErrorMessage(Object error) {
    if (kIsWeb) {
      return 'Tarayıcı güvenlik kısıtlaması nedeniyle canlı veri alınamadı. '
          'Mobil veya masaüstü uygulamada tekrar deneyin.';
    }
    return 'Ağ bağlantısı kurulamadı: $error';
  }

  EsevScrapedCourse? _parseCourseItem(Element item) {
    final titleElement = item.querySelector('.course-two__title a');
    final title = titleElement?.text.trim();
    if (title == null || title.isEmpty) return null;

    final imageElement = item.querySelector('.course-two__thumb img');
    final rawImageUrl = imageElement?.attributes['src']?.trim();
    if (rawImageUrl == null || rawImageUrl.isEmpty) return null;

    final category = item.querySelector('.course-two__time')?.text.trim() ?? '';
    final detailHref = titleElement?.attributes['href'] ?? '';
    final courseId = _extractCourseId(detailHref) ?? title.hashCode.toString();

    return EsevScrapedCourse(
      title: title,
      imageUrl: _resolveUrl(rawImageUrl),
      category: _normalizeCategory(category),
      courseId: courseId,
    );
  }

  String? _extractCourseId(String href) {
    final match = RegExp(r'/kurs/(\d+)').firstMatch(href);
    return match?.group(1);
  }

  String _resolveUrl(String url) {
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    if (url.startsWith('//')) return 'https:$url';
    if (url.startsWith('/')) return '$_baseUrl$url';
    return '$_baseUrl/$url';
  }

  /// Maps site category labels to names used in the app filters.
  String _normalizeCategory(String raw) {
    if (raw.isEmpty) return 'Genel';

    const categoryMap = {
      'akademi ve okullar': 'Akademi ve Okullar',
      'atölyeler': 'Atölyeler',
      'atolyeler': 'Atölyeler',
      'el sanatları': 'El Sanatları',
      'el sanatlari': 'El Sanatları',
      'engelsiz sanat': 'Engelsiz Sanat',
      'gelenekli sanatlar': 'Geleneksel Sanatlar',
      'kişisel gelişim ve akademik eğitimler':
          'Kişisel Gelişim ve Akademik Eğitimler',
      'kisisel gelisim ve akademik egitimler':
          'Kişisel Gelişim ve Akademik Eğitimler',
      'korolar': 'Korolar',
      'müzik': 'Müzik',
      'muzik': 'Müzik',
      'sahne sanatları': 'Sahne Sanatları',
      'sahne sanatlari': 'Sahne Sanatları',
      'sanatatil yaz okulu': 'SanaTatil Yaz Okulu',
    };

    return categoryMap[raw.toLowerCase().trim()] ?? raw.trim();
  }
}

class EsevScraperException implements Exception {
  final String message;

  const EsevScraperException(this.message);

  @override
  String toString() => message;
}
