import 'package:flutter_test/flutter_test.dart';
import 'package:voice_journal_flutter/main.dart';
import 'package:voice_journal_flutter/sticker_gallery.dart';

void main() {
  testWidgets('VoiceJournalApp boots into sticker gallery', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const VoiceJournalApp());
    await tester.pumpAndSettle();

    expect(find.text('Voice Journal Stickers'), findsOneWidget);
    expect(find.byType(StickerGalleryPage), findsOneWidget);
  });
}
