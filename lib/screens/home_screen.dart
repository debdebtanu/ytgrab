// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/download_item.dart';
import '../services/downloader_service.dart';
import '../widgets/video_info_card.dart';
import '../widgets/format_selector.dart';
import '../widgets/download_progress.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _urlController = TextEditingController();
  final _service = DownloaderService();
  final _scrollController = ScrollController();

  DownloadStatus _status = DownloadStatus.idle;
  VideoInfo? _videoInfo;
  VideoFormat? _selectedFormat;
  String? _errorMsg;
  double _progress = 0;
  String _speed = '';
  String? _completedPath;

  @override
  void dispose() {
    _urlController.dispose();
    _service.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchInfo() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    setState(() {
      _status = DownloadStatus.fetching;
      _videoInfo = null;
      _selectedFormat = null;
      _errorMsg = null;
      _completedPath = null;
      _progress = 0;
    });

    try {
      final info = await _service.fetchVideoInfo(url);
      setState(() {
        _videoInfo = info;
        _status = DownloadStatus.idle;
      });
      // Scroll down to show results
      await Future.delayed(const Duration(milliseconds: 300));
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    } catch (e) {
      setState(() {
        _status = DownloadStatus.error;
        _errorMsg = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  Future<void> _startDownload() async {
    if (_videoInfo == null || _selectedFormat == null) return;

    setState(() {
      _status = DownloadStatus.downloading;
      _progress = 0;
      _speed = '';
      _completedPath = null;
    });

    try {
      final path = await _service.downloadFormat(
        video: _videoInfo!,
        format: _selectedFormat!,
        onProgress: (p, s) {
          setState(() {
            _progress = p.clamp(0.0, 1.0);
            _speed = s;
          });
        },
      );
      setState(() {
        _status = DownloadStatus.complete;
        _completedPath = path;
        _progress = 1.0;
      });
    } catch (e) {
      setState(() {
        _status = DownloadStatus.error;
        _errorMsg = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _urlController.text = data!.text!;
    }
  }

  void _reset() {
    setState(() {
      _urlController.clear();
      _status = DownloadStatus.idle;
      _videoInfo = null;
      _selectedFormat = null;
      _errorMsg = null;
      _progress = 0;
      _speed = '';
      _completedPath = null;
    });
    _scrollController.animateTo(0,
      duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.8, -0.6),
            radius: 1.2,
            colors: [Color(0x14FF3D3D), Color(0xFF0A0A0F)],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              // App Bar
              SliverToBoxAdapter(child: _buildAppBar()),

              // URL Input
              SliverToBoxAdapter(
                child: _buildUrlInput()
                  .animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),
              ),

              // Error
              if (_errorMsg != null)
                SliverToBoxAdapter(child: _buildError()),

              // Fetching loader
              if (_status == DownloadStatus.fetching)
                SliverToBoxAdapter(child: _buildFetching()),

              // Video Info
              if (_videoInfo != null) ...[
                SliverToBoxAdapter(
                  child: VideoInfoCard(info: _videoInfo!)
                    .animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),
                ),
                SliverToBoxAdapter(
                  child: FormatSelector(
                    formats: _videoInfo!.formats,
                    selected: _selectedFormat,
                    onSelect: (fmt) => setState(() => _selectedFormat = fmt),
                  ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.2),
                ),
              ],

              // Download button
              if (_selectedFormat != null &&
                  _status != DownloadStatus.downloading &&
                  _status != DownloadStatus.complete)
                SliverToBoxAdapter(
                  child: _buildDownloadButton()
                    .animate().fadeIn(duration: 300.ms).slideY(begin: 0.3),
                ),

              // Progress
              if (_status == DownloadStatus.downloading)
                SliverToBoxAdapter(
                  child: DownloadProgressWidget(
                    progress: _progress,
                    speed: _speed,
                    title: _videoInfo?.title ?? '',
                    format: _selectedFormat?.label ?? '',
                  ).animate().fadeIn(duration: 300.ms),
                ),

              // Complete
              if (_status == DownloadStatus.complete)
                SliverToBoxAdapter(
                  child: _buildComplete()
                    .animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.9, 0.9)),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF3D3D), Color(0xFFFF7043)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(11),
              boxShadow: [BoxShadow(
                color: const Color(0xFFFF3D3D).withOpacity(0.4),
                blurRadius: 12, offset: const Offset(0, 4),
              )],
            ),
            child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          Text('YTGrab',
            style: GoogleFonts.syne(
              fontSize: 24, fontWeight: FontWeight.w800,
              color: Colors.white, letterSpacing: -0.5,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
            icon: const Icon(Icons.history_rounded, color: Color(0xFF6B6B85)),
            tooltip: 'History',
          ),
        ],
      ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.3),
    );
  }

  Widget _buildUrlInput() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF13131A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF2A2A3A)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('YOUTUBE URL',
              style: GoogleFonts.dmMono(
                fontSize: 10, letterSpacing: 2,
                color: const Color(0xFFFF3D3D), fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _urlController,
                    style: GoogleFonts.dmMono(fontSize: 13, color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'https://youtube.com/watch?v=...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      fillColor: Colors.transparent,
                      filled: false,
                    ),
                    onSubmitted: (_) => _fetchInfo(),
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.go,
                  ),
                ),
                _buildSmallBtn('PASTE', _pasteFromClipboard),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _status == DownloadStatus.fetching ? null : _fetchInfo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF3D3D),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                ),
                child: _status == DownloadStatus.fetching
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white,
                        ),
                      )
                    : Text('FETCH VIDEO',
                        style: GoogleFonts.syne(
                          fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.5,
                        )),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C27),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF2A2A3A)),
        ),
        child: Text(label,
          style: GoogleFonts.dmMono(
            fontSize: 11, color: const Color(0xFF6B6B85),
          )),
      ),
    );
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFF3D3D).withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFF3D3D).withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Color(0xFFFF3D3D), size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(_errorMsg ?? 'Unknown error',
                style: GoogleFonts.dmMono(fontSize: 12, color: const Color(0xFFFF3D3D)),
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 300.ms).shakeX(),
    );
  }

  Widget _buildFetching() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          children: [
            const CircularProgressIndicator(
              color: Color(0xFFFF3D3D), strokeWidth: 2,
            ),
            const SizedBox(height: 14),
            Text('Fetching video info...',
              style: GoogleFonts.dmMono(
                fontSize: 12, color: const Color(0xFF6B6B85), letterSpacing: 1,
              )),
          ],
        ),
      ),
    );
  }

  Widget _buildDownloadButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _startDownload,
          icon: const Icon(Icons.download_rounded, size: 20),
          label: Text(
            'DOWNLOAD ${_selectedFormat?.label ?? ''}',
            style: GoogleFonts.syne(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF3D3D),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            shadowColor: const Color(0xFFFF3D3D).withOpacity(0.5),
            elevation: 8,
          ),
        ),
      ),
    );
  }

  Widget _buildComplete() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF13131A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF00E676).withOpacity(0.3)),
        ),
        child: Column(
          children: [
            const Icon(Icons.check_circle_rounded,
              color: Color(0xFF00E676), size: 48),
            const SizedBox(height: 12),
            Text('Download Complete!',
              style: GoogleFonts.syne(
                fontSize: 20, fontWeight: FontWeight.w800,
                color: const Color(0xFF00E676),
              )),
            const SizedBox(height: 6),
            Text('Saved to Downloads/YTGrab/',
              style: GoogleFonts.dmMono(
                fontSize: 12, color: const Color(0xFF6B6B85),
              )),
            if (_completedPath != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C27),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _completedPath!.split('/').last,
                  style: GoogleFonts.dmMono(
                    fontSize: 11, color: const Color(0xFF00E676),
                  ),
                  maxLines: 2, overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text('Download Another',
                  style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.w700)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF2A2A3A)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
