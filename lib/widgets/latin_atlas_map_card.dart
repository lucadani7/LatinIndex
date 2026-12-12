import 'package:material_ui/material_ui.dart';

import '../models/subgenre.dart';
import '../theme/app_theme.dart';

/// Interactive vector/canvas map of the Americas, Caribbean, and Iberia
/// highlighting the geographic origin coordinates of the selected subgenre.
class LatinAtlasMapCard extends StatelessWidget {
  const LatinAtlasMapCard({
    super.key,
    required this.subgenres,
    required this.selectedSubgenre,
    required this.languageCode,
    required this.onSelectSubgenre,
  });

  final List<Subgenre> subgenres;
  final Subgenre selectedSubgenre;
  final String languageCode;
  final ValueChanged<String> onSelectSubgenre;

  static const double _minLng = -120.0;
  static const double _maxLng = 8.0;
  static const double _minLat = -56.0;
  static const double _maxLat = 48.0;

  static Offset _project(GeoCoordinates coords, Size size) {
    final x = ((coords.lng - _minLng) / (_maxLng - _minLng)) * size.width;
    final y = ((_maxLat - coords.lat) / (_maxLat - _minLat)) * size.height;
    return Offset(
      x.clamp(12.0, size.width - 12.0),
      y.clamp(12.0, size.height - 12.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? LatinIndexTheme.charcoalCard
            : LatinIndexTheme.paperCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.dividerTheme.color ?? Colors.grey,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxHeight);
                return Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _AtlasVectorMapPainter(
                          isDark: isDark,
                          project: (coords) => _project(coords, size),
                        ),
                      ),
                    ),
                    // Render unselected pins first, then selected pin on top
                    for (final item in subgenres)
                      if (item.id != selectedSubgenre.id)
                        _MapPinWidget(
                          subgenre: item,
                          position: _project(item.coordinates, size),
                          isSelected: false,
                          languageCode: languageCode,
                          onTap: () => onSelectSubgenre(item.id),
                        ),
                    _MapPinWidget(
                      subgenre: selectedSubgenre,
                      position: _project(selectedSubgenre.coordinates, size),
                      isSelected: true,
                      languageCode: languageCode,
                      onTap: () => onSelectSubgenre(selectedSubgenre.id),
                    ),
                  ],
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: theme.dividerTheme.color ?? Colors.grey,
                ),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.explore,
                  size: 15,
                  color: LatinIndexTheme.terracotta,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${selectedSubgenre.originCity} • '
                    '${selectedSubgenre.originCountry.resolve(languageCode)}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  selectedSubgenre.coordinates.formatMonospace(),
                  style: LatinIndexTheme.monoData(
                    context,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: LatinIndexTheme.terracotta,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPinWidget extends StatelessWidget {
  const _MapPinWidget({
    required this.subgenre,
    required this.position,
    required this.isSelected,
    required this.languageCode,
    required this.onTap,
  });

  final Subgenre subgenre;
  final Offset position;
  final bool isSelected;
  final String languageCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pinSize = isSelected ? 26.0 : 14.0;
    return Positioned(
      left: position.dx - pinSize / 2,
      top: position.dy - pinSize / 2,
      child: Tooltip(
        message:
            '${subgenre.name.resolve(languageCode)} (${subgenre.originCity})',
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: pinSize,
            height: pinSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? LatinIndexTheme.terracotta.withValues(alpha: 0.24)
                  : Colors.transparent,
              border: isSelected
                  ? Border.all(color: LatinIndexTheme.terracotta, width: 1.5)
                  : null,
            ),
            child: Container(
              width: isSelected ? 11 : 7,
              height: isSelected ? 11 : 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? LatinIndexTheme.terracotta
                    : LatinIndexTheme.warmOchre,
                border: Border.all(
                  color: LatinIndexTheme.archivalPaper,
                  width: 1.4,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AtlasVectorMapPainter extends CustomPainter {
  const _AtlasVectorMapPainter({
    required this.isDark,
    required this.project,
  });

  final bool isDark;
  final Offset Function(GeoCoordinates) project;

  @override
  void paint(Canvas canvas, Size size) {
    // Ocean / parchment background
    final oceanPaint = Paint()
      ..color = isDark
          ? const Color(0xFF1B1815)
          : const Color(0xFFF3EDE1);
    canvas.drawRect(Offset.zero & size, oceanPaint);

    // Subtle lat/lng graticule
    final gridPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06)
      ..strokeWidth = 1;

    for (final lat in [-40.0, -20.0, 0.0, 20.0, 40.0]) {
      final p1 = project(GeoCoordinates(lat: lat, lng: -120));
      final p2 = project(GeoCoordinates(lat: lat, lng: 8));
      canvas.drawLine(p1, p2, gridPaint);
    }
    for (final lng in [-100.0, -80.0, -60.0, -40.0, -20.0, 0.0]) {
      final p1 = project(GeoCoordinates(lat: 48, lng: lng));
      final p2 = project(GeoCoordinates(lat: -56, lng: lng));
      canvas.drawLine(p1, p2, gridPaint);
    }

    final landFill = Paint()
      ..color = isDark
          ? const Color(0xFF2D2721)
          : const Color(0xFFE1D6C3)
      ..style = PaintingStyle.fill;

    final landStroke = Paint()
      ..color = isDark
          ? const Color(0xFF473E35)
          : const Color(0xFFC7B9A1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    void drawPolygon(List<(double, double)> coords) {
      final path = Path();
      for (var i = 0; i < coords.length; i++) {
        final pt = project(GeoCoordinates(lat: coords[i].$1, lng: coords[i].$2));
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, landFill);
      canvas.drawPath(path, landStroke);
    }

    // North / Central America (US East Coast + Mexico + Isthmus)
    drawPolygon([
      (45, -118),
      (44, -67),
      (40.7, -74),
      (35, -75.5),
      (25.5, -80.2),
      (29, -89),
      (26, -97.2),
      (21, -97.3),
      (21.5, -87),
      (16, -88.5),
      (14, -83.5),
      (9, -79.5),
      (8.2, -77.5),
      (14.5, -92.2),
      (19, -104.5),
      (24, -107.5),
      (31.5, -114),
      (32.5, -117),
    ]);

    // Greater Antilles (Cuba, Hispaniola, Puerto Rico)
    drawPolygon([(22.2, -84.5), (23.1, -80), (20.2, -74.2), (19.9, -77.5)]);
    drawPolygon([(19.9, -73.2), (19.7, -69.5), (18.2, -68.4), (18.1, -72.5)]);
    drawPolygon([(18.5, -67.2), (18.5, -65.6), (18.0, -65.8), (18.0, -67.1)]);

    // South America
    drawPolygon([
      (11.5, -75),
      (12.2, -71),
      (10.5, -62),
      (6, -53),
      (0, -49),
      (-5, -35.2),
      (-13, -38.5),
      (-23, -43),
      (-33, -53),
      (-35, -57.5),
      (-42, -64),
      (-54, -67),
      (-53, -74),
      (-41, -74),
      (-18, -71),
      (-5, -81),
      (4, -77.5),
      (9, -77),
    ]);

    // Iberian Peninsula (Spain & Portugal)
    drawPolygon([
      (43.7, -9.2),
      (43.4, -1.8),
      (42.4, 3.2),
      (38.5, -0.4),
      (36.0, -5.6),
      (37.0, -8.9),
      (41.8, -8.9),
    ]);
  }

  @override
  bool shouldRepaint(covariant _AtlasVectorMapPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}
