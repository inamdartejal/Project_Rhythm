import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class SpotifyTrackModel {
  final String id;
  final String title;
  final String artist;
  final String? previewUrl;
  final String? albumArtUrl;
  final String spotifyUrl;

  const SpotifyTrackModel({
    required this.id,
    required this.title,
    required this.artist,
    this.previewUrl,
    this.albumArtUrl,
    required this.spotifyUrl,
  });
}

class SpotifyService {
  static Future<List<SpotifyTrackModel>> searchSongs(String query) async {
    if (query.trim().isEmpty) return [];

    try {
      final uri = Uri.parse(
          'https://itunes.apple.com/search?term=${Uri.encodeComponent(query)}&media=music&limit=10');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = data['results'] as List<dynamic>?;

        if (results != null) {
          return results.map((item) {
            final trackName = item['trackName'] as String? ?? 'Song';
            final artistName = item['artistName'] as String? ?? 'Artist';
            final spotifySearchUrl =
                'https://open.spotify.com/search/${Uri.encodeComponent("$trackName $artistName")}';

            return SpotifyTrackModel(
              id: item['trackId'].toString(),
              title: trackName,
              artist: artistName,
              previewUrl: item['previewUrl'] as String?,
              albumArtUrl: item['artworkUrl100'] as String?,
              spotifyUrl: spotifySearchUrl,
            );
          }).toList();
        }
      }
    } catch (e) {
      debugPrint("Error searching song: $e");
    }
    return [];
  }

  static Future<void> openSpotifyTrackInBrowser(String spotifyUrl) async {
    try {
      final uri = Uri.parse(spotifyUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint("Error opening Spotify URL: $e");
    }
  }
}
