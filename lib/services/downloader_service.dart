// lib/services/downloader_service.dart

import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/download_item.dart';

class DownloaderService {
  final YoutubeExplode _yt = YoutubeExplode();

  /// Fetch video metadata and available streams
  Future<VideoInfo> fetchVideoInfo(String url) async {
    final video = await _yt.videos.get(url);
    final manifest = await _yt.videos.streamsClient.getManifest(url);

    final List<VideoFormat> formats = [];

    // Muxed streams (video + audio in one file) — easiest to download
    final muxed = manifest.muxed.sortByVideoQuality();
    final seenQualities = <String>{};
    for (final s in muxed) {
      final label = s.videoQuality.name.replaceAll('videoQuality', '');
      final qualityLabel = _qualityLabel(s.videoResolution.height);
      if (seenQualities.contains(qualityLabel)) continue;
      seenQualities.add(qualityLabel);
      formats.add(VideoFormat(
        label: qualityLabel,
        type: 'video',
        ext: s.container.name,
        filesize: s.size.totalBytes,
        streamInfo: s,
      ));
    }

    // Audio-only streams
    final audioStreams = manifest.audioOnly.sortByBitrate();
    if (audioStreams.isNotEmpty) {
      // Best quality audio (M4A)
      final best = audioStreams.last;
      formats.add(VideoFormat(
        label: 'Audio (Best)',
        type: 'audio',
        ext: best.container.name,
        filesize: best.size.totalBytes,
        bitrate: best.bitrate.kiloBitsPerSecond.round(),
        streamInfo: best,
      ));
      // Lower quality audio
      if (audioStreams.length > 1) {
        final low = audioStreams.first;
        formats.add(VideoFormat(
          label: 'Audio (Low)',
          type: 'audio',
          ext: low.container.name,
          filesize: low.size.totalBytes,
          bitrate: low.bitrate.kiloBitsPerSecond.round(),
          streamInfo: low,
        ));
      }
    }

    return VideoInfo(
      title: video.title,
      author: video.author,
      thumbnailUrl: video.thumbnails.highResUrl,
      duration: video.duration ?? Duration.zero,
      formats: formats,
      url: url,
    );
  }

  String _qualityLabel(int height) {
    if (height >= 2160) return '4K';
    if (height >= 1440) return '1440p';
    if (height >= 1080) return '1080p';
    if (height >= 720)  return '720p';
    if (height >= 480)  return '480p';
    if (height >= 360)  return '360p';
    return '${height}p';
  }

  /// Download a stream with progress callback
  Future<String> downloadFormat({
    required VideoInfo video,
    required VideoFormat format,
    required void Function(double progress, String speed) onProgress,
  }) async {
    await _requestPermissions();

    final dir = await _getDownloadDir();
    final safeTitle = video.title.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    final fileName = '${safeTitle}_${format.label}.${format.ext}';
    final filePath = '${dir.path}/$fileName';
    final file = File(filePath);

    final stream = _yt.videos.streamsClient.get(format.streamInfo);
    final sink = file.openWrite();

    int received = 0;
    final total = format.filesize ?? 1;
    final stopwatch = Stopwatch()..start();
    int lastReceived = 0;

    await for (final chunk in stream) {
      sink.add(chunk);
      received += chunk.length;

      final elapsed = stopwatch.elapsedMilliseconds;
      if (elapsed > 0) {
        final bytesPerSec = ((received - lastReceived) / (elapsed / 1000));
        lastReceived = received;
        stopwatch.reset();
        final speedStr = _formatSpeed(bytesPerSec.toInt());
        onProgress(received / total, speedStr);
      }
    }

    await sink.flush();
    await sink.close();

    // Save to history
    await _saveToHistory(DownloadRecord(
      title: video.title,
      format: format.label,
      filePath: filePath,
      date: DateTime.now(),
      filesize: received,
    ));

    return filePath;
  }

  String _formatSpeed(int bytesPerSec) {
    if (bytesPerSec > 1024 * 1024) return '${(bytesPerSec / 1024 / 1024).toStringAsFixed(1)} MB/s';
    if (bytesPerSec > 1024) return '${(bytesPerSec / 1024).toStringAsFixed(0)} KB/s';
    return '$bytesPerSec B/s';
  }

  Future<Directory> _getDownloadDir() async {
    Directory? dir;
    if (Platform.isAndroid) {
      dir = Directory('/storage/emulated/0/Download/YTGrab');
    } else {
      final docs = await getApplicationDocumentsDirectory();
      dir = Directory('${docs.path}/YTGrab');
    }
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<void> _requestPermissions() async {
    if (Platform.isAndroid) {
      final sdk = await _getAndroidSdk();
      if (sdk >= 33) {
        await Permission.videos.request();
        await Permission.audio.request();
      } else {
        await Permission.storage.request();
      }
    }
  }

  Future<int> _getAndroidSdk() async {
    try {
      final result = await Process.run('getprop', ['ro.build.version.sdk']);
      return int.tryParse(result.stdout.toString().trim()) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> _saveToHistory(DownloadRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('history') ?? [];
    list.insert(0, jsonEncode(record.toJson()));
    if (list.length > 30) list.removeLast();
    await prefs.setStringList('history', list);
  }

  Future<List<DownloadRecord>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('history') ?? [];
    return list.map((e) => DownloadRecord.fromJson(jsonDecode(e))).toList();
  }

  void dispose() => _yt.close();
}
