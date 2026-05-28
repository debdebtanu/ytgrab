// lib/models/download_item.dart

enum DownloadStatus { idle, fetching, downloading, complete, error }

class VideoFormat {
  final String label;      // "1080p", "720p", "MP3"
  final String type;       // "video" | "audio"
  final String ext;        // "mp4", "webm", "mp3"
  final int? filesize;
  final int? bitrate;
  final dynamic streamInfo; // youtube_explode stream object

  VideoFormat({
    required this.label,
    required this.type,
    required this.ext,
    this.filesize,
    this.bitrate,
    this.streamInfo,
  });
}

class VideoInfo {
  final String title;
  final String author;
  final String thumbnailUrl;
  final Duration duration;
  final List<VideoFormat> formats;
  final String url;

  VideoInfo({
    required this.title,
    required this.author,
    required this.thumbnailUrl,
    required this.duration,
    required this.formats,
    required this.url,
  });
}

class DownloadRecord {
  final String title;
  final String format;
  final String filePath;
  final DateTime date;
  final int filesize;

  DownloadRecord({
    required this.title,
    required this.format,
    required this.filePath,
    required this.date,
    required this.filesize,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'format': format,
    'filePath': filePath,
    'date': date.toIso8601String(),
    'filesize': filesize,
  };

  factory DownloadRecord.fromJson(Map<String, dynamic> j) => DownloadRecord(
    title: j['title'],
    format: j['format'],
    filePath: j['filePath'],
    date: DateTime.parse(j['date']),
    filesize: j['filesize'] ?? 0,
  );
}
