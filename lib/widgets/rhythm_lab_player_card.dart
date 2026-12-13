import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/rhythm_lab_controller.dart';

/// Interactive card displaying the step sequencer, BPM slider and presets,
/// tap tempo controls, practice toggles, and transport controls.
class RhythmLabPlayerCard extends StatefulWidget {
  const RhythmLabPlayerCard({super.key, required this.controller});

  final RhythmLabController controller;

  @override
  State<RhythmLabPlayerCard> createState() => _RhythmLabPlayerCardState();
}

class _RhythmLabPlayerCardState extends State<RhythmLabPlayerCard> {
  int _lastTapCount = 0;
  bool _tapPulseActive = false;
  Timer? _pulseTimer;

  RhythmLabController get controller => widget.controller;

  void _triggerTapPulse() {
    _pulseTimer?.cancel();
    setState(() {
      _tapPulseActive = true;
    });

    _pulseTimer = Timer(const Duration(milliseconds: 160), () {
      if (!mounted) return;
      setState(() {
        _tapPulseActive = false;
      });
    });
  }

  void _clearTaps() {
    _pulseTimer?.cancel();
    if (_tapPulseActive) {
      setState(() {
        _tapPulseActive = false;
      });
    }
    controller.clearTapHistory();
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final currentTapCount = controller.tapCount;
        if (currentTapCount != _lastTapCount) {
          final shouldPulse = currentTapCount > _lastTapCount;
          _lastTapCount = currentTapCount;
          if (shouldPulse) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _triggerTapPulse();
              }
            });
          }
        }

        final pattern = controller.pattern;
        final steps = pattern.steps <= 0 ? 8 : pattern.steps;
        final tapLabel = currentTapCount > 0
            ? 'Tap Tempo ($currentTapCount)'
            : 'Tap Tempo';

        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: metadata chips and practice toggles
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Chip(
                      label: Text(
                        '${controller.subgenre.timeSignature} • $steps steps',
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                    Chip(
                      label: Text(
                        pattern.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    FilterChip(
                      selected: controller.mutePauses,
                      onSelected: (_) => controller.toggleMutePauses(),
                      label: const Text('Mute pauses'),
                    ),
                    FilterChip(
                      selected: controller.accentOnly,
                      onSelected: (_) => controller.toggleAccentOnly(),
                      label: const Text('Accents only'),
                    ),
                    FilterChip(
                      selected: controller.swingEnabled,
                      onSelected: (_) => controller.toggleSwing(),
                      label: const Text('Swing'),
                    ),
                    FilterChip(
                      selected: controller.countInEnabled,
                      onSelected: (_) => controller.toggleCountIn(),
                      label: const Text('Count-in'),
                    ),
                  ],
                ),

                if (controller.isCountingIn) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Count-in beat ${controller.countInStep + 1}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                // Visual step sequencer grid
                LayoutBuilder(
                  builder: (context, constraints) {
                    const spacing = 8.0;
                    final columns = steps >= 12 ? 6 : (steps > 8 ? 6 : steps);
                    final itemWidth =
                        (constraints.maxWidth - spacing * (columns - 1)) /
                        columns;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: List.generate(steps, (index) {
                        final stepNum = index + 1;
                        final isActive =
                            controller.isPlaying &&
                            !controller.isCountingIn &&
                            controller.currentStepIndex == index;
                        final isAccent = controller.isAccentStep(index);
                        final isPause = controller.isPauseStep(index);

                        Color bgColor = colorScheme.surfaceContainerHighest;
                        Color borderColor = colorScheme.outlineVariant;
                        if (isPause) {
                          bgColor = colorScheme.surfaceContainerLow;
                        }
                        if (isAccent) {
                          borderColor = colorScheme.primary;
                        }
                        if (isActive) {
                          bgColor = isAccent
                              ? colorScheme.primary
                              : colorScheme.secondaryContainer;
                        }

                        final fgColor = isActive && isAccent
                            ? colorScheme.onPrimary
                            : colorScheme.onSurface;

                        return Container(
                          width: itemWidth,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: borderColor,
                              width: isActive ? 2.5 : (isAccent ? 1.5 : 1),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$stepNum',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: fgColor,
                                  fontWeight: isAccent
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              Text(
                                isAccent ? 'ACC' : (isPause ? 'REST' : 'BEAT'),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 9,
                                  color: fgColor.withValues(alpha: 0.75),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // BPM readout, Tap Tempo controls, and default reset control
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${controller.bpm} BPM',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (currentTapCount > 0) ...[
                          const SizedBox(width: 8),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _tapPulseActive
                                  ? colorScheme.primaryContainer
                                  : colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: _tapPulseActive
                                    ? colorScheme.primary
                                    : colorScheme.outlineVariant,
                              ),
                            ),
                            child: Text(
                              'Taps: $currentTapCount',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: _tapPulseActive
                                    ? colorScheme.onPrimaryContainer
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AnimatedScale(
                          scale: _tapPulseActive ? 1.05 : 1.0,
                          duration: const Duration(milliseconds: 120),
                          child: OutlinedButton.icon(
                            onPressed: controller.registerTap,
                            icon: const Icon(Icons.touch_app, size: 18),
                            label: Text(tapLabel),
                          ),
                        ),
                        if (currentTapCount > 0)
                          IconButton(
                            onPressed: _clearTaps,
                            tooltip: 'Clear taps',
                            icon: const Icon(Icons.close, size: 18),
                          ),
                        TextButton.icon(
                          onPressed: controller.resetBpm,
                          icon: const Icon(Icons.restore, size: 18),
                          label: Text(
                            'Default (${controller.subgenre.bpmDefault})',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Slider(
                  min: controller.subgenre.bpmMin.toDouble(),
                  max: controller.subgenre.bpmMax.toDouble(),
                  value: controller.bpm
                      .clamp(
                        controller.subgenre.bpmMin,
                        controller.subgenre.bpmMax,
                      )
                      .toDouble(),
                  onChanged: (v) => controller.setBpm(v.round()),
                ),

                // Quick BPM presets
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('Slow'),
                      onPressed: () => controller.applyBpmPreset(0.2),
                    ),
                    ActionChip(
                      label: const Text('Groove'),
                      onPressed: controller.resetBpm,
                    ),
                    ActionChip(
                      label: const Text('Fast'),
                      onPressed: () => controller.applyBpmPreset(0.85),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Transport controls: Play / Pause and Reset
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: controller.togglePlayPause,
                        icon: Icon(
                          controller.isPlaying ? Icons.pause : Icons.play_arrow,
                        ),
                        label: Text(controller.isPlaying ? 'Pause' : 'Play'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: controller.resetPosition,
                      icon: const Icon(Icons.skip_previous),
                      label: const Text('Reset'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
