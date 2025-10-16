import 'package:flutter/material.dart';
import 'package:voice_journal_flutter/sticker_gallery.dart';

void main() {
  runApp(const VoiceJournalApp());
}

class VoiceJournalApp extends StatelessWidget {
  const VoiceJournalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voice Journal Stickers',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff3b82f6)),
        useMaterial3: true,
      ),
      home: StickerGalleryPage(),
    );
  }
}
