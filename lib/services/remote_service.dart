import 'dart:convert';
import 'package:http/http.dart' as http;

class AppConfig {
  final String announcementTa;
  final String announcementEn;
  final String featuredTipTa;
  final String bloggerFeedUrl;
  final String privacyPolicyUrl;

  const AppConfig({
    required this.announcementTa,
    required this.announcementEn,
    required this.featuredTipTa,
    required this.bloggerFeedUrl,
    required this.privacyPolicyUrl,
  });

  static const AppConfig fallback = AppConfig(
    announcementTa:
        'தினசரி தமிழ் செய்திகள், அரசு வேலைவாய்ப்பு & பயனுள்ள கணக்கீட்டு கருவிகள் அனைத்தும் ஒரே செயலியில்!',
    announcementEn:
        'Daily Tamil calculators, unit converter & live Tamil updates in one app.',
    featuredTipTa:
        'EMI கணக்கிடும் முன் வட்டி விகிதம் மற்றும் கால அளவை ஒப்பிட்டுப் பாருங்கள்.',
    bloggerFeedUrl:
        'https://tamilbosstoday.blogspot.com/feeds/posts/default?alt=json&max-results=15',
    privacyPolicyUrl:
        'https://tamilbosstoday.blogspot.com/p/privacy-policy-namma-hub.html',
  );

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    return AppConfig(
      announcementTa:
          (json['announcement_ta'] as String?) ?? fallback.announcementTa,
      announcementEn:
          (json['announcement_en'] as String?) ?? fallback.announcementEn,
      featuredTipTa:
          (json['featured_tip_ta'] as String?) ?? fallback.featuredTipTa,
      bloggerFeedUrl:
          (json['blogger_feed_url'] as String?) ?? fallback.bloggerFeedUrl,
      privacyPolicyUrl:
          (json['privacy_policy_url'] as String?) ?? fallback.privacyPolicyUrl,
    );
  }
}

class BlogPost {
  final String title;
  final String published;
  final String plainContent;
  final String url;

  const BlogPost({
    required this.title,
    required this.published,
    required this.plainContent,
    required this.url,
  });
}

class RemoteService {
  static const String githubConfigUrl =
      'https://raw.githubusercontent.com/ytamilboys-code/tamil-utility-hub/main/data/config.json';

  static Future<AppConfig> fetchConfig() async {
    try {
      final response = await http
          .get(Uri.parse(githubConfigUrl))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        if (data is Map<String, dynamic>) {
          return AppConfig.fromJson(data);
        }
      }
    } catch (_) {
      // Return fallback config if offline or unreachable
    }
    return AppConfig.fallback;
  }

  static Future<List<BlogPost>> fetchBloggerPosts(String feedUrl) async {
    final response = await http
        .get(Uri.parse(feedUrl))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    final decoded = json.decode(utf8.decode(response.bodyBytes));
    final feed = decoded['feed'] as Map<String, dynamic>?;
    final entries = feed?['entry'] as List<dynamic>? ?? const [];

    return entries.map((raw) {
      final entry = raw as Map<String, dynamic>;
      final title = ((entry['title'] as Map?)?['\$t'] as String?) ?? 'Untitled';
      final publishedRaw =
          ((entry['published'] as Map?)?['\$t'] as String?) ?? '';
      final contentHtml =
          ((entry['content'] as Map?)?['\$t'] as String?) ??
          ((entry['summary'] as Map?)?['\$t'] as String?) ??
          '';
      final links = (entry['link'] as List<dynamic>?) ?? const [];
      String articleUrl = 'https://tamilbosstoday.blogspot.com/';
      for (final l in links) {
        if (l is Map && l['rel'] == 'alternate' && l['href'] is String) {
          articleUrl = l['href'] as String;
          break;
        }
      }
      return BlogPost(
        title: title.trim(),
        published: publishedRaw.length >= 10
            ? publishedRaw.substring(0, 10)
            : publishedRaw,
        plainContent: _stripHtml(contentHtml),
        url: articleUrl,
      );
    }).toList();
  }

  static String _stripHtml(String html) {
    final withoutTags = html
        .replaceAll(RegExp(r'<style[^>]*>.*?</style>', dotAll: true), ' ')
        .replaceAll(RegExp(r'<script[^>]*>.*?</script>', dotAll: true), ' ')
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<[^>]+>'), ' ');
    return withoutTags
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }
}
