import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/motion/entrance.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/section_bloc.dart';

/// Shows the active section. All of them share one spot, sized for the tallest, so the stamp never
/// changes size when another tab is opened.
class SectionDeck extends StatelessWidget {
  const SectionDeck({required this.panels, super.key});

  final Map<StudioSection, Widget> panels;

  @override
  Widget build(BuildContext context) {
    final active = context.watch<SectionBloc>().state;
    return IndexedStack(
      index: panels.keys.toList().indexOf(active),
      children: [
        for (final MapEntry(key: section, value: panel) in panels.entries)
          ExcludeFocus(
            excluding: section != active,
            child: Entrance(
              active: section == active,
              duration: const Duration(milliseconds: 180),
              from: const Offset(0, 6),
              child: SingleChildScrollView(primary: false, child: panel),
            ),
          ),
      ],
    );
  }
}
