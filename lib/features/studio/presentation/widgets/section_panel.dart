import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/layout/window_scope.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/reset_key.dart';

/// One group of controls. Beside the stamp it has a heading; elsewhere the tabs name it.
class SectionPanel extends StatelessWidget {
  const SectionPanel({required this.section, required this.children, super.key});

  final StudioSection section;
  final List<Widget> children;

  /// How tall a text field may grow. Short windows have less room to give.
  static int textLinesOf(BuildContext context) =>
      WindowScope.of(context).window.height > 780 ? 5 : 3;

  @override
  Widget build(BuildContext context) {
    final WindowScope(:layout, :metrics) = WindowScope.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: section.label,
      child: Padding(
        padding: switch (layout) {
          WindowLayout.wide => EdgeInsets.all(metrics.padding),
          WindowLayout.compact => const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          WindowLayout.sideways => const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: metrics.gap,
          children: [
            if (layout == WindowLayout.wide)
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(section.label, style: AppTextStyles.heading),
                    ),
                  ),
                  ResetKey(section),
                ],
              ),
            ...children,
          ],
        ),
      ),
    );
  }
}

extension ChangeStamp on BuildContext {
  /// Makes a one-off choice, such as pressing a key.
  void changeStamp(StampSettings Function(StampSettings stamp) change) {
    final studio = read<StudioBloc>();
    studio.add(StudioSettingsChanged(change(studio.state.settings)));
  }
}
