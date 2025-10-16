import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum StickerAssetType { svg, png }

@immutable
class Sticker {
  const Sticker({
    required this.assetPath,
    required this.label,
    required this.semanticLabel,
    required this.type,
  });

  final String assetPath;
  final String label;
  final String semanticLabel;
  final StickerAssetType type;
}

@immutable
class StickerSet {
  const StickerSet({
    required this.id,
    required this.title,
    required this.type,
    required this.stickers,
  });

  final String id;
  final String title;
  final StickerAssetType type;
  final List<Sticker> stickers;
}

class StickerRepository {
  StickerRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  List<StickerSet>? _cache;

  Future<List<StickerSet>> loadStickerSets() async {
    if (_cache != null) {
      return _cache!;
    }

    final Map<String, List<String>> assetsBySet = <String, List<String>>{};
    final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(
      _bundle,
    );
    final List<String> assetPaths = manifest.listAssets();

    for (final String assetPath in assetPaths) {
      if (!assetPath.startsWith('assets/resources/')) {
        continue;
      }
      if (assetPath.endsWith('/metadata.json')) {
        continue;
      }
      final List<String> segments = assetPath.split('/');
      if (segments.length < 4) {
        continue;
      }
      final String setId = segments[2];
      assetsBySet.putIfAbsent(setId, () => <String>[]).add(assetPath);
    }

    final List<StickerSet> stickerSets = <StickerSet>[];
    for (final MapEntry<String, List<String>> entry in assetsBySet.entries) {
      final String setId = entry.key;
      final String metadataPath = 'assets/resources/$setId/metadata.json';
      String title = _titleFromSetId(setId);
      StickerAssetType type = StickerAssetType.png;

      try {
        final String metadataContent = await _bundle.loadString(metadataPath);
        final Map<String, dynamic> metadata =
            json.decode(metadataContent) as Map<String, dynamic>;
        final Object? titleValue = metadata['title'];
        if (titleValue != null) {
          title = titleValue.toString();
        }
        final Object? typeValue = metadata['type'];
        if (typeValue != null) {
          type = _parseType(typeValue.toString());
        }
      } on FlutterError {
        // Missing metadata file; rely on defaults.
      } on FormatException {
        // Malformed metadata; rely on defaults.
      }

      entry.value.sort();
      final List<Sticker> stickers = entry.value.map((String assetPath) {
        final String fileName = assetPath.split('/').last;
        final String label = _labelFromFileName(fileName);
        return Sticker(
          assetPath: assetPath,
          label: label,
          semanticLabel: '$label sticker',
          type: type,
        );
      }).toList();

      if (stickers.isEmpty) {
        continue;
      }

      stickerSets.add(
        StickerSet(
          id: setId,
          title: title,
          type: type,
          stickers: List<Sticker>.unmodifiable(stickers),
        ),
      );
    }

    stickerSets.sort((StickerSet a, StickerSet b) => a.id.compareTo(b.id));
    _cache = List<StickerSet>.unmodifiable(stickerSets);
    return _cache!;
  }

  Future<Sticker?> findByLabel(String label) async {
    final List<StickerSet> sets = await loadStickerSets();
    for (final StickerSet set in sets) {
      for (final Sticker sticker in set.stickers) {
        if (sticker.label == label) {
          return sticker;
        }
      }
    }
    return null;
  }

  StickerAssetType _parseType(String typeValue) {
    switch (typeValue.toLowerCase()) {
      case 'svg':
        return StickerAssetType.svg;
      default:
        return StickerAssetType.png;
    }
  }

  String _titleFromSetId(String setId) {
    final String cleaned = setId.replaceAll(RegExp(r'[_\-]+'), ' ').trim();
    if (cleaned.isEmpty) {
      return 'Stickers';
    }
    return cleaned[0].toUpperCase() + cleaned.substring(1);
  }

  static String _labelFromFileName(String fileName) {
    final String withoutExtension = fileName.replaceFirst(
      RegExp(r'\.[^.]+$'),
      '',
    );
    final String withoutSuffix = withoutExtension
        .replaceFirst(RegExp(r'(_|-)?svg.*$'), '')
        .replaceFirst(RegExp(r'_[0-9]{2,}$'), '');
    final Iterable<String> parts = withoutSuffix
        .split(RegExp(r'[_\-]+'))
        .where((String part) => part.isNotEmpty);
    final Iterable<String> capitalised = parts.map((String part) {
      if (part.length == 1) {
        return part.toUpperCase();
      }
      return part[0].toUpperCase() + part.substring(1);
    });
    final String label = capitalised.join(' ');
    return label.isEmpty ? fileName : label;
  }
}
