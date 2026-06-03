import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive/hive.dart';

class StoryRepository {
  final _supabase = Supabase.instance.client;
  Future<bool> testConnection() async {
    try {
      await _supabase.from('pointofu').select().limit(1);
      // print("✅ Supabase Connected Successfully!");
      return true;
    } catch (e) {
      // print("❌ Supabase Connection Error: $e");
      return false;
    }
  }

  Future<void> saveStory({
    required String recipient,
    required String message,
    required String emoji,
    required String placeName,
    String? locationTag,
    required double lat,
    required double lng,
  }) async {
    await _supabase.from('pointofu').insert({
      'recipient_name': recipient,
      'content': message,
      'emoji': emoji,
      'location_name': placeName,
      'location_tag': locationTag,
      'coordinate': {'lat': lat, 'lng': lng},
      'is_revealed': false,
    });
  }

  Future<List<Map<String, dynamic>>> fetchStories({
    int from = 0,
    int? to,
    String? searchQuery,
  }) async {
    final connectivityResult = await Connectivity().checkConnectivity();
    final box = Hive.box('stories_cache');

    // Helper to process and paginate cached data
    List<Map<String, dynamic>> getPaginatedCachedData() {
      final cachedData = box.get('all_stories');
      if (cachedData != null) {
        var list = (cachedData as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

        // Apply search query offline if present
        if (searchQuery != null && searchQuery.isNotEmpty) {
          final query = searchQuery.toLowerCase();
          list = list.where((item) {
            final recipient = item['recipient_name']?.toString().toLowerCase() ?? '';
            final location = item['location_name']?.toString().toLowerCase() ?? '';
            final content = item['content']?.toString().toLowerCase() ?? '';
            return recipient.contains(query) ||
                location.contains(query) ||
                content.contains(query);
          }).toList();
        }

        // Apply pagination offline
        if (to != null) {
          if (from >= list.length) {
            return [];
          }
          final end = to + 1;
          return list.sublist(from, end > list.length ? list.length : end);
        }
        return list;
      }
      return [];
    }

    if (connectivityResult.contains(ConnectivityResult.none)) {
      final offlineData = getPaginatedCachedData();
      if (offlineData.isNotEmpty || box.containsKey('all_stories')) {
        return offlineData;
      }
      throw Exception("No internet connection and no cached data.");
    }

    try {
      var query = _supabase.from('pointofu').select();

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('recipient_name', '%$searchQuery%');
      }

      var finalQuery = query.order('created_at', ascending: false);
      if (to != null) finalQuery = finalQuery.range(from, to);

      final data = await finalQuery;

      // Cache all stories ONLY if this is a generic full fetch
      if ((searchQuery == null || searchQuery.isEmpty) && from == 0 && to == null) {
        box.put('all_stories', data);
      }

      return data;
    } catch (e) {
      final offlineData = getPaginatedCachedData();
      if (offlineData.isNotEmpty || box.containsKey('all_stories')) {
        return offlineData;
      }
      throw Exception("Network error: Could not reach the server.");
    }
  }

  Future<List<Story>> fetchStoriesAsModels() async {
    final rawData = await fetchStories();
    return rawData.map((json) => Story.fromMap(json)).toList();
  }

  Future<Story?> getStoryById(String id) async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      throw Exception("No internet connection. Please check your network.");
    }

    try {
      final data = await _supabase
          .from('pointofu')
          .select()
          .eq('id', id)
          .maybeSingle();
      if (data == null) return null;
      return Story.fromMap(data);
    } catch (e) {
      throw Exception("Error fetching story: $e");
    }
  }
}
