// lib/widgets/format_selector.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/download_item.dart';

class FormatSelector extends StatelessWidget {
  final List<VideoFormat> formats;
  final VideoFormat? selected;
  final void Function(VideoFormat) onSelect;

  const FormatSelector({
    super.key,
    required this.formats,
    required this.selected,
    required this.onSelect,
  });

  String _fmtSize(int? bytes) {
    if (bytes == null) return '';
    if (bytes > 1e9) return '${(bytes / 1e9).toStringAsFixed(1)} GB';
    if (bytes > 1e6) return '${(bytes / 1e6).toStringAsFixed(0)} MB';
    return '${(bytes / 1e3).toStringAsFixed(0)} KB';
  }

  @override
  Widget build(BuildContext context) {
    final videoFmts = formats.where((f) => f.type == 'video').toList();
    final audioFmts = formats.where((f) => f.type == 'audio').toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section label
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 12),
            child: Text('SELECT FORMAT',
              style: GoogleFonts.dmMono(
                fontSize: 10, letterSpacing: 2.5,
                color: const Color(0xFF6B6B85),
              )),
          ),

          // Video formats
          if (videoFmts.isNotEmpty) ...[
            _groupLabel('▶  VIDEO', const Color(0xFFFF3D3D)),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 2.4,
              ),
              itemCount: videoFmts.length,
              itemBuilder: (_, i) => _FormatChip(
                format: videoFmts[i],
                isSelected: selected?.label == videoFmts[i].label,
                sizeStr: _fmtSize(videoFmts[i].filesize),
                onTap: () => onSelect(videoFmts[i]),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Audio formats
          if (audioFmts.isNotEmpty) ...[
            _groupLabel('♫  AUDIO ONLY', const Color(0xFFFF7043)),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 2.4,
              ),
              itemCount: audioFmts.length,
              itemBuilder: (_, i) => _FormatChip(
                format: audioFmts[i],
                isSelected: selected?.label == audioFmts[i].label,
                sizeStr: audioFmts[i].bitrate != null
                    ? '${audioFmts[i].bitrate} kbps'
                    : _fmtSize(audioFmts[i].filesize),
                onTap: () => onSelect(audioFmts[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _groupLabel(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(text,
        style: GoogleFonts.dmMono(
          fontSize: 10, letterSpacing: 2,
          color: color, fontWeight: FontWeight.w500,
        )),
    );
  }
}

class _FormatChip extends StatelessWidget {
  final VideoFormat format;
  final bool isSelected;
  final String sizeStr;
  final VoidCallback onTap;

  const _FormatChip({
    required this.format,
    required this.isSelected,
    required this.sizeStr,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFFF3D3D).withOpacity(0.08)
              : const Color(0xFF13131A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF3D3D) : const Color(0xFF2A2A3A),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(
                  color: const Color(0xFFFF3D3D).withOpacity(0.15),
                  blurRadius: 12,
                )]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(format.label,
              style: GoogleFonts.syne(
                fontSize: 15, fontWeight: FontWeight.w700,
                color: isSelected ? const Color(0xFFFF3D3D) : Colors.white,
              )),
            if (sizeStr.isNotEmpty)
              Text(sizeStr,
                style: GoogleFonts.dmMono(
                  fontSize: 10,
                  color: isSelected
                      ? const Color(0xFFFF3D3D).withOpacity(0.7)
                      : const Color(0xFF6B6B85),
                )),
          ],
        ),
      ),
    );
  }
}
