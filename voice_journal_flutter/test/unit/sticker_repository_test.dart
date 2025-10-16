import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voice_journal_flutter/sticker_repository.dart';

class _FakeAssetBundle extends CachingAssetBundle {
  _FakeAssetBundle({
    required Map<String, List<Map<String, Object?>>> manifest,
    required Map<String, String> assets,
  }) : _manifest = manifest,
       _assets = assets;

  final Map<String, List<Map<String, Object?>>> _manifest;
  final Map<String, String> _assets;

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final String? value = _assets[key];
    if (value == null) {
      throw FlutterError('Asset $key not found');
    }
    return value;
  }

  @override
  Future<ByteData> load(String key) {
    return Future<ByteData>.error(FlutterError('Unexpected load of $key'));
  }

  @override
  Future<T> loadStructuredBinaryData<T>(
    String key,
    FutureOr<T> Function(ByteData message) parser,
  ) {
    if (key != 'AssetManifest.bin') {
      return Future<T>.error(FlutterError('Unexpected binary asset: $key'));
    }
    final Map<Object?, Object?> encoded = _manifest.map<Object?, Object?>(
      (String asset, List<Map<String, Object?>> variants) =>
          MapEntry<Object?, Object?>(asset, variants),
    );
    final ByteData data = const StandardMessageCodec().encodeMessage(encoded)!;
    return Future<T>.value(parser(data));
  }
}

void main() {
  group('StickerRepository', () {
    late StickerRepository repository;

    setUp(() {
      final Map<String, List<Map<String, Object?>>> manifest =
          <String, List<Map<String, Object?>>>{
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
            'assets/resources/animals01/metadata.json': <Map<String, Object?>>[
              <String, Object?>{
                'asset': 'assets/resources/animals01/metadata.json',
                'dpr': null,
              },
            ],
          };
      final Map<String, String> assets = <String, String>{
        'assets/resources/animals01/metadata.json': jsonEncode(<String, Object>{
          'title': 'Animals',
          'type': 'png',
        }),
      };
      repository = StickerRepository(
        bundle: _FakeAssetBundle(manifest: manifest, assets: assets),
      );
    });

    test('loads sticker sets from manifest and metadata', () async {
      final List<StickerSet> sets = await repository.loadStickerSets();
      expect(sets, hasLength(1));

      final StickerSet animals = sets.first;
      expect(animals.id, 'animals01');
      expect(animals.title, 'Animals');
      expect(animals.type, StickerAssetType.png);
      expect(animals.stickers, hasLength(2));
      expect(
        animals.stickers.map((Sticker sticker) => sticker.label),
        containsAll(<String>['Parrot', 'Kitten']),
      );
      expect(
        () => animals.stickers.add(
          const Sticker(
            assetPath: 'fake',
            label: 'Injection',
            semanticLabel: 'Injection sticker',
            type: StickerAssetType.png,
          ),
        ),
        throwsUnsupportedError,
      );
    });

    test('findByLabel resolves stickers when present', () async {
      final Sticker? sticker = await repository.findByLabel('Kitten');
      expect(sticker, isNotNull);
      expect(sticker!.assetPath, 'assets/resources/animals01/kitten_512.png');
    });

    test('findByLabel returns null for missing labels', () async {
      final Sticker? sticker = await repository.findByLabel('Not Real');
      expect(sticker, isNull);
    });
  });
}
