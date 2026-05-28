// lib/screens/history_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';
import '../services/downloader_service.dart';
import '../models/download_item.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _service = DownloaderService();
  List<DownloadRecord> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final h = await _service.loadHistory();
    setState(() { _history = h; _loading = false; });
  }

  String _fmtSize(int bytes) {
    if (bytes > 1e9) return '${(bytes / 1e9).toStringAsFixed(1)} GB';
    if (bytes > 1e6) return '${(bytes / 1e6).toStringAsFixed(0)} MB';
    return '${(bytes / 1e3).toStringAsFixed(0)} KB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0F),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
          color: Colors.white,
        ),
        title: Text('History',
          style: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.w700)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: const Color(0xFF2A2A3A)),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF3D3D), strokeWidth: 2))
          : _history.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.history_rounded, size: 48, color: const Color(0xFF2A2A3A)),
                      const SizedBox(height: 12),
                      Text('No downloads yet',
                        style: GoogleFonts.syne(
                          fontSize: 16, color: const Color(0xFF6B6B85),
                        )),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _history.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _HistoryTile(
                    record: _history[i],
                    sizeStr: _fmtSize(_history[i].filesize),
                  ),
                ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final DownloadRecord record;
  final String sizeStr;
  const _HistoryTile({required this.record, required this.sizeStr});

  @override
  Widget build(BuildContext context) {
    final exists = File(record.filePath).existsSync();
    return GestureDetector(
      onTap: exists ? () => OpenFile.open(record.filePath) : null,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF13131A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2A2A3A)),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: record.format.contains('Audio')
                    ? const Color(0xFFFF7043).withOpacity(0.12)
                    : const Color(0xFFFF3D3D).withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                record.format.contains('Audio')
                    ? Icons.music_note_rounded
                    : Icons.videocam_rounded,
                color: record.format.contains('Audio')
                    ? const Color(0xFFFF7043)
                    : const Color(0xFFFF3D3D),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(record.title,
                    style: GoogleFonts.syne(
                      fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white,
                    ),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${record.format}  •  $sizeStr  •  ${DateFormat('MMM d, y').format(record.date)}',
                    style: GoogleFonts.dmMono(
                      fontSize: 10, color: const Color(0xFF6B6B85),
                    ),
                  ),
                ],
              ),
            ),
            if (exists)
              const Icon(Icons.open_in_new_rounded,
                size: 16, color: Color(0xFF6B6B85)),
          ],
        ),
      ),
    );
  }
}
