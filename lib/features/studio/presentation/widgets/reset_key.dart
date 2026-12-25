import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/widgets/app_icon.dart';
import 'package:qr_stamp/core/widgets/icon_motion.dart';
import 'package:qr_stamp/core/widgets/push_key.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';

/// Puts one section back to its defaults. Undo brings the changes back.
class ResetKey extends StatelessWidget {
  const ResetKey(this.section, {this.iconOnly = false, super.key});

  final StudioSection section;

  /// Shows only the icon, for tight spaces.
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final isChanged = context.select((StudioBloc bloc) => section.isChanged(bloc.state.settings));
    final label = 'Reset ${section.label.toLowerCase()}';
    final onPressed = isChanged
        ? () => context.read<StudioBloc>().add(StudioSectionReset(section))
        : null;
    return iconOnly
        ? PushKey(
            label: label,
            icon: AppIcons.reset,
            iconMotion: IconMotion.spin,
            height: 36,
            onPressed: onPressed,
          )
        : PushKey.small(label: label, text: 'Reset', onPressed: onPressed);
  }
}
