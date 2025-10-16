import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:voice_journal_flutter/sticker_repository.dart';

class StickerGalleryPage extends StatelessWidget {
  StickerGalleryPage({super.key, StickerRepository? repository})
    : repository = repository ?? StickerRepository();

  final StickerRepository repository;

  int _calculateCrossAxisCount(double maxWidth) {
    if (maxWidth >= 960) {
      return 4;
    }
    if (maxWidth >= 640) {
      return 3;
    }
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return FutureBuilder<List<StickerSet>>(
      future: repository.loadStickerSets(),
      builder:
          (BuildContext context, AsyncSnapshot<List<StickerSet>> snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return _buildScaffold(
                theme: theme,
                body: const Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError) {
              return _buildScaffold(
                theme: theme,
                body: Center(
                  child: Text(
                    'Unable to load stickers.',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              );
            }

            final List<StickerSet> sets = snapshot.data ?? <StickerSet>[];
            if (sets.isEmpty) {
              return _buildScaffold(
                theme: theme,
                body: Center(
                  child: Text(
                    'No sticker packs available yet.',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              );
            }

            return DefaultTabController(
              length: sets.length,
              child: _buildScaffold(
                theme: theme,
                tabBar: TabBar(
                  indicatorColor: theme.colorScheme.primary,
                  labelColor: theme.colorScheme.primary,
                  unselectedLabelColor: const Color(0xff6b7280),
                  tabs: sets
                      .map((StickerSet set) => Tab(text: set.title))
                      .toList(),
                ),
                body: TabBarView(
                  children: sets.map(_buildStickerGrid).toList(),
                ),
              ),
            );
          },
    );
  }

  Widget _buildStickerGrid(StickerSet set) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int crossAxisCount = _calculateCrossAxisCount(
          constraints.maxWidth,
        );
        return GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          itemCount: set.stickers.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 24,
            mainAxisSpacing: 24,
            childAspectRatio: 0.9,
          ),
          itemBuilder: (BuildContext context, int index) {
            final Sticker sticker = set.stickers[index];
            return _StickerTile(sticker: sticker);
          },
        );
      },
    );
  }

  Widget _buildScaffold({
    required ThemeData theme,
    TabBar? tabBar,
    required Widget body,
  }) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        bottom: tabBar,
        title: Text(
          'Voice Journal Stickers',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: const Color(0xff1f2937),
          ),
        ),
      ),
      body: body,
    );
  }
}

class _StickerTile extends StatelessWidget {
  const _StickerTile({required this.sticker});

  final Sticker sticker;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Semantics(
      label: sticker.semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Expanded(child: _StickerImage(sticker: sticker)),
              const SizedBox(height: 16),
              Text(
                sticker.label,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xff1f2937),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StickerImage extends StatelessWidget {
  const _StickerImage({required this.sticker});

  final Sticker sticker;

  @override
  Widget build(BuildContext context) {
    switch (sticker.type) {
      case StickerAssetType.svg:
        return SvgPicture.asset(
          sticker.assetPath,
          semanticsLabel: sticker.semanticLabel,
          fit: BoxFit.contain,
        );
      case StickerAssetType.png:
        return Image.asset(
          sticker.assetPath,
          semanticLabel: sticker.semanticLabel,
          fit: BoxFit.contain,
        );
    }
  }
}
