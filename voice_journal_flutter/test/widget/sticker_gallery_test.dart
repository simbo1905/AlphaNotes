import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voice_journal_flutter/sticker_gallery.dart';
import 'package:voice_journal_flutter/sticker_repository.dart';

class _StubStickerRepository extends StickerRepository {
  _StubStickerRepository(this._sets);

  final List<StickerSet> _sets;

  @override
  Future<List<StickerSet>> loadStickerSets() async => _sets;
}

class _TestAssetBundle extends CachingAssetBundle {
  static final Uint8List _pngBytes = Uint8List.fromList(
    base64.decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR4nGNgYAAAAAMAASsJTYQAAAAASUVORK5CYII=',
    ),
  );
  static const String _svgStub =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1 1"><rect width="1" height="1" fill="#000"/></svg>';

  @override
  Future<ByteData> load(String key) async {
    if (key.endsWith('.png')) {
      return ByteData.sublistView(_pngBytes);
    }
    if (key.endsWith('.svg')) {
      return ByteData.sublistView(Uint8List.fromList(utf8.encode(_svgStub)));
    }
    throw FlutterError('Unexpected binary asset: $key');
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key.endsWith('.svg')) {
      return _svgStub;
    }
    throw FlutterError('Unexpected string asset: $key');
  }

  @override
  Future<T> loadStructuredBinaryData<T>(
    String key,
    FutureOr<T> Function(ByteData message) parser,
  ) {
    if (key == 'AssetManifest.bin') {
      final Map<Object?, Object?> manifest = <Object?, Object?>{
        'assets/resources/animals01/parrot_512.png': <Map<String, Object?>>[
          <String, Object?>{
            'asset': 'assets/resources/animals01/parrot_512.png',
            'dpr': null,
          },
        ],
        'assets/resources/animals01/kitten_512.png': <Map<String, Object?>>[
          <String, Object?>{
            'asset': 'assets/resources/animals01/kitten_512.png',
            'dpr': null,
          },
        ],
        'assets/resources/general01/apple-svgrepo-com.svg':
            <Map<String, Object?>>[
              <String, Object?>{
                'asset': 'assets/resources/general01/apple-svgrepo-com.svg',
                'dpr': null,
              },
            ],
      };
      final ByteData data = const StandardMessageCodec().encodeMessage(
        manifest,
      )!;
      return Future<T>.value(parser(data));
    }
    return super.loadStructuredBinaryData(key, parser);
  }
}

void main() {
  const Sticker parrot = Sticker(
    assetPath: 'assets/resources/animals01/parrot_512.png',
    label: 'Parrot',
    semanticLabel: 'Parrot sticker',
    type: StickerAssetType.png,
  );
  const Sticker kitten = Sticker(
    assetPath: 'assets/resources/animals01/kitten_512.png',
    label: 'Kitten',
    semanticLabel: 'Kitten sticker',
    type: StickerAssetType.png,
  );
  const Sticker apple = Sticker(
    assetPath: 'assets/resources/general01/apple-svgrepo-com.svg',
    label: 'Apple',
    semanticLabel: 'Apple sticker',
    type: StickerAssetType.svg,
  );

  final StickerSet animalsSet = StickerSet(
    id: 'animals01',
    title: 'Animals',
    type: StickerAssetType.png,
    stickers: <Sticker>[parrot, kitten],
  );
  final StickerSet generalSet = StickerSet(
    id: 'general01',
    title: 'General 1st',
    type: StickerAssetType.svg,
    stickers: <Sticker>[apple],
  );

  group('StickerGalleryPage', () {
    testWidgets('renders tabbed sticker sets', (WidgetTester tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(1200, 4000));

      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _TestAssetBundle(),
          child: MaterialApp(
            home: StickerGalleryPage(
              repository: _StubStickerRepository(<StickerSet>[
                animalsSet,
                generalSet,
              ]),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Animals'), findsOneWidget);
      expect(find.text('General 1st'), findsOneWidget);
      expect(find.text('Parrot'), findsOneWidget);

      await tester.tap(find.text('General 1st'));
      await tester.pumpAndSettle();

      expect(find.text('Apple'), findsOneWidget);
    });

    testWidgets('exposes semantic labels for stickers across tabs', (
      WidgetTester tester,
    ) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(1200, 4000));

      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _TestAssetBundle(),
          child: MaterialApp(
            home: StickerGalleryPage(
              repository: _StubStickerRepository(<StickerSet>[
                animalsSet,
                generalSet,
              ]),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Parrot sticker', skipOffstage: false),
        findsOneWidget,
      );

      await tester.tap(find.text('General 1st'));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Apple sticker', skipOffstage: false),
        findsOneWidget,
      );
    });
  });
}
