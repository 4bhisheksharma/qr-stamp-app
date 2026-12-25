import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/motion/entrance.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/section_bloc.dart';

/// Shows the active section. All of them share one spot, sized for the tallest, so the stamp never
/// changes size when another tab is opened.
class SectionDeck extends StatelessWidget {
  const SectionDeck({required this.panels, this.leastHeights = const {}, super.key});

  final Map<StudioSection, Widget> panels;

  /// Sections that stretch to the full height of the deck, and the least that each one needs.
  final Map<StudioSection, double> leastHeights;

  @override
  Widget build(BuildContext context) {
    final active = context.watch<SectionBloc>().state;
    return Stack(
      children: [
        for (final height in leastHeights.values) SizedBox(height: height),
        for (final MapEntry(key: section, value: panel) in panels.entries)
          if (leastHeights[section] case final least?)
            Positioned.fill(
              child: _Card(
                isActive: section == active,
                child: LayoutBuilder(
                  builder: (context, deck) => SingleChildScrollView(
                    primary: false,
                    child: SizedBox(height: max(least, deck.maxHeight), child: panel),
                  ),
                ),
              ),
            )
          else
            _Card(
              isActive: section == active,
              child: SingleChildScrollView(primary: false, child: panel),
            ),
      ],
    );
  }
}

/// Keeps its state and its size while another one is active.
class _Card extends StatelessWidget {
  const _Card({required this.isActive, required this.child});

  final bool isActive;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: isActive,
      maintainState: true,
      maintainAnimation: true,
      maintainSize: true,
      child: ExcludeFocus(
        excluding: !isActive,
        child: Entrance(
          active: isActive,
          duration: const Duration(milliseconds: 180),
          from: const Offset(0, 6),
          child: child,
        ),
      ),
    );
  }
}
