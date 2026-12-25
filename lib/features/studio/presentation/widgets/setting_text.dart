import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/widgets/text_entry.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_fields.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';

/// One setting that is typed in.
class SettingText extends StatelessWidget {
  const SettingText(
    this.field, {
    this.hint,
    this.hintStyle,
    this.error,
    this.action,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    super.key,
  });

  final WordField field;
  final String? hint;
  final TextStyle? hintStyle;
  final String? error;
  final Widget? action;
  final int maxLines;
  final TextInputType keyboardType;

  @override
  Widget build(BuildContext context) {
    final studio = context.read<StudioBloc>();
    return TextEntry(
      label: field.label,
      value: context.select((StudioBloc bloc) => bloc.state.settings.words(field)),
      onChanged: (text) => studio.add(StudioWordsEdited(field, text)),
      onDone: () => studio.add(const StudioEditSettled()),
      hint: hint,
      hintStyle: hintStyle,
      error: error,
      action: action,
      maxLength: field.maxLength,
      maxLines: maxLines,
      keyboardType: keyboardType,
    );
  }
}
