import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../screens/artists_screen.dart';
import '../screens/atlas_screen.dart';
import '../screens/compare_screen.dart';
import '../screens/rhythm_lab_screen.dart';
import '../services/audio_preview_controller.dart';
import '../services/catalog_repository.dart';
import '../services/rhythm_engine_controller.dart';
import '../theme/app_theme.dart';
import 'persistent_mini_player.dart';

/// Top-level adaptive shell implementing breakpoints:
/// - < 600px: Bottom NavigationBar + modal sheets
/// - 600px–1024px: NavigationRail + 2-column foldable-aware split view
/// - > 1024px: Expanded NavigationRail + desktop/web split-screen workspace
class LatinIndexShell extends StatefulWidget {
  const LatinIndexShell({
    super.key,
    required this.catalog,
    required this.audioController,
    required this.rhythmEngine,
    required this.currentLocale,
    required this.onLocaleChanged,
    required this.themeMode,
    required this.onToggleTheme,
  });

  final CatalogData catalog;
  final AudioPreviewController audioController;
  final RhythmEngineController rhythmEngine;
  final Locale currentLocale;
  final ValueChanged<Locale> onLocaleChanged;
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  @override
  State<LatinIndexShell> createState() => _LatinIndexShellState();
}

class _LatinIndexShellState extends State<LatinIndexShell> {
  static const List<({String code, String nativeName})> _languageOptions = [
    (code: 'en', nativeName: 'English'),
    (code: 'es', nativeName: 'Español'),
    (code: 'pt', nativeName: 'Português'),
    (code: 'ro', nativeName: 'Română'),
    (code: 'fr', nativeName: 'Français'),
    (code: 'de', nativeName: 'Deutsch'),
    (code: 'it', nativeName: 'Italiano'),
    (code: 'ru', nativeName: 'Русский'),
    (code: 'uk', nativeName: 'Українська'),
    (code: 'tr', nativeName: 'Türkçe'),
    (code: 'hu', nativeName: 'Magyar'),
    (code: 'nb', nativeName: 'Norsk Bokmål'),
  ];

  int _tabIndex = 0;
  late String _selectedSubgenreId;
  late String _selectedArtistId;

  @override
  void initState() {
    super.initState();
    _selectedSubgenreId = widget.catalog.subgenres.isNotEmpty
        ? widget.catalog.subgenres.first.id
        : '';
    _selectedArtistId = widget.catalog.artists.isNotEmpty
        ? widget.catalog.artists.first.id
        : '';
  }

  void _openSubgenreInRhythmLab(String subgenreId) {
    setState(() {
      _selectedSubgenreId = subgenreId;
      _tabIndex = 1;
    });
  }

  void _openArtistProfile(String artistId) {
    setState(() {
      _selectedArtistId = artistId;
      _tabIndex = 3;
    });
  }

  void _showLanguagePicker(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currentCode = widget.currentLocale.languageCode;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 12),
                  child: Text(
                    l10n.languageLabel,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _languageOptions.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 3.2,
                  ),
                  itemBuilder: (ctx, index) {
                    final lang = _languageOptions[index];
                    final isSelected = lang.code == currentCode;

                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        widget.onLocaleChanged(Locale(lang.code));
                        Navigator.of(sheetContext).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? theme.colorScheme.primary.withValues(alpha: 0.14)
                              : theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : (theme.dividerTheme.color ?? Colors.grey)
                                .withValues(alpha: 0.5),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              lang.code.toUpperCase(),
                              style: LatinIndexTheme.monoData(
                                ctx,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ).copyWith(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                lang.nativeName,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check_circle,
                                size: 16,
                                color: theme.colorScheme.primary,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final destinations = [
      (
      icon: Icons.public_outlined,
      activeIcon: Icons.public,
      label: l10n.navAtlas,
      ),
      (
      icon: Icons.graphic_eq_outlined,
      activeIcon: Icons.graphic_eq,
      label: l10n.navRhythmLab,
      ),
      (
      icon: Icons.compare_arrows_outlined,
      activeIcon: Icons.compare_arrows,
      label: l10n.navCompare,
      ),
      (
      icon: Icons.record_voice_over_outlined,
      activeIcon: Icons.record_voice_over,
      label: l10n.navArtists,
      ),
    ];

    final activeScreen = IndexedStack(
      index: _tabIndex,
      children: [
        AtlasScreen(
          catalog: widget.catalog,
          selectedSubgenreId: _selectedSubgenreId,
          onSelectSubgenre: (id) => setState(() => _selectedSubgenreId = id),
          onOpenInRhythmLab: _openSubgenreInRhythmLab,
          onOpenArtist: _openArtistProfile,
        ),
        RhythmLabScreen(
          catalog: widget.catalog,
          selectedSubgenreId: _selectedSubgenreId,
          rhythmEngine: widget.rhythmEngine,
          onSelectSubgenre: (id) => setState(() => _selectedSubgenreId = id),
        ),
        CompareScreen(
          catalog: widget.catalog,
          rhythmEngine: widget.rhythmEngine,
          onOpenInRhythmLab: _openSubgenreInRhythmLab,
        ),
        ArtistsScreen(
          catalog: widget.catalog,
          selectedArtistId: _selectedArtistId,
          audioController: widget.audioController,
          onSelectArtist: (id) => setState(() => _selectedArtistId = id),
          onJumpToSubgenreLab: _openSubgenreInRhythmLab,
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 10,
              height: 24,
              decoration: BoxDecoration(
                color: LatinIndexTheme.terracotta,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.appTitle,
                    style: theme.textTheme.titleLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    l10n.appSubtitle,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.toggleThemeTooltip,
            icon: Icon(
              widget.themeMode == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: widget.onToggleTheme,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _showLanguagePicker(context),
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: theme.dividerTheme.color ?? Colors.grey,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.translate, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      widget.currentLocale.languageCode.toUpperCase(),
                      style: LatinIndexTheme.monoData(
                        context,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: theme.dividerTheme.color),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isMobile = width < 600;
          final isDesktop = width > 1024;

          if (isMobile) {
            return Column(
              children: [
                Expanded(child: activeScreen),
                PersistentMiniPlayer(controller: widget.audioController),
              ],
            );
          }

          return Row(
            children: [
              NavigationRail(
                extended: isDesktop,
                selectedIndex: _tabIndex,
                onDestinationSelected: (i) => setState(() => _tabIndex = i),
                labelType: isDesktop
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                destinations: destinations
                    .map(
                      (d) => NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.activeIcon),
                    label: Text(d.label),
                  ),
                )
                    .toList(),
              ),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: theme.dividerTheme.color,
              ),
              Expanded(
                child: Column(
                  children: [
                    Expanded(child: activeScreen),
                    PersistentMiniPlayer(controller: widget.audioController),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: MediaQuery.sizeOf(context).width < 600
          ? NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: destinations
            .map(
              (d) => NavigationDestination(
            icon: Icon(d.icon),
            selectedIcon: Icon(d.activeIcon),
            label: d.label,
          ),
        )
            .toList(),
      )
          : null,
    );
  }
}