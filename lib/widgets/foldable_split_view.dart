import 'dart:ui' show DisplayFeature, DisplayFeatureType;

import 'package:material_ui/material_ui.dart';

/// A 2-column Master-Detail split view that respects foldable hinge
/// [DisplayFeature] bounds reported by [MediaQuery.displayFeaturesOf].
class FoldableSplitView extends StatelessWidget {
  const FoldableSplitView({
    super.key,
    required this.master,
    required this.detail,
    this.masterFlex = 5,
    this.detailFlex = 7,
  });

  final Widget master;
  final Widget detail;
  final int masterFlex;
  final int detailFlex;

  @override
  Widget build(BuildContext context) {
    final features = MediaQuery.displayFeaturesOf(context);
    final verticalHinge = _findVerticalHinge(features);

    if (verticalHinge != null) {
      final screenWidth = MediaQuery.sizeOf(context).width;
      final leftWidth = verticalHinge.bounds.left.clamp(240.0, screenWidth - 280.0);
      final hingeWidth = verticalHinge.bounds.width.clamp(12.0, 48.0);

      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: leftWidth, child: master),
          Container(
            width: hingeWidth,
            color: Theme.of(context).dividerTheme.color?.withValues(alpha: 0.25),
          ),
          Expanded(child: detail),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: masterFlex, child: master),
        VerticalDivider(
          width: 1,
          thickness: 1,
          color: Theme.of(context).dividerTheme.color,
        ),
        Expanded(flex: detailFlex, child: detail),
      ],
    );
  }

  DisplayFeature? _findVerticalHinge(List<DisplayFeature> features) {
    for (final feature in features) {
      final isHingeOrFold = feature.type == DisplayFeatureType.hinge ||
          feature.type == DisplayFeatureType.fold;
      if (isHingeOrFold && feature.bounds.height > feature.bounds.width) {
        return feature;
      }
    }
    return null;
  }
}
