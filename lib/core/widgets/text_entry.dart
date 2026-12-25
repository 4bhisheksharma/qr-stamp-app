import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';

/// A text field with its name above it. It gets taller as its text gets longer, up to [maxLines].
class TextEntry extends StatefulWidget {
  const TextEntry({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.onDone,
    this.hint,
    this.hintStyle,
    this.error,
    this.action,
    this.maxLength,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    super.key,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  /// The person has moved on to something else.
  final VoidCallback onDone;
  final String? hint;
  final TextStyle? hintStyle;
  final String? error;

  /// A button at the end of the name's row.
  final Widget? action;
  final int? maxLength;
  final int maxLines;
  final TextInputType keyboardType;

  @override
  State<TextEntry> createState() => _TextEntryState();
}

class _TextEntryState extends State<TextEntry> {
  static final double _inset =
      (WindowMetrics.control - AppTextStyles.input.fontSize! * AppTextStyles.input.height!) / 2;

  late final _controller = TextEditingController(text: widget.value);
  late final _focus = FocusNode()..addListener(_onFocusChanged);
  var _hadFocus = false;

  void _onFocusChanged() {
    if (_hadFocus && !_focus.hasFocus) widget.onDone();
    _hadFocus = _focus.hasFocus;
  }

  @override
  void didUpdateWidget(TextEntry old) {
    super.didUpdateWidget(old);
    // Changed from outside, such as by undo. Typing arrives here with the same text.
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color color, {double width = 1}) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    final TextEntry(:error, :action) = widget;
    final name = ExcludeSemantics(
      child: Text(widget.label, style: AppTextStyles.label, maxLines: 1),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      // The button brings some space of its own.
      spacing: action == null ? 5 : 3,
      children: [
        if (action == null)
          name
        else
          Row(
            spacing: 8,
            children: [
              Expanded(child: name),
              action,
            ],
          ),
        Semantics(
          label: widget.label,
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            style: AppTextStyles.input,
            cursorColor: AppColors.ink,
            minLines: 1,
            maxLines: widget.maxLines,
            keyboardType: widget.keyboardType,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            inputFormatters: [
              if (widget.maxLength case final length?) LengthLimitingTextInputFormatter(length),
            ],
            onChanged: widget.onChanged,
            onTapOutside: (_) => _focus.unfocus(),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: AppColors.surface,
              hoverColor: AppColors.surface,
              hintText: widget.hint,
              hintStyle: widget.hintStyle ?? AppTextStyles.input.copyWith(color: AppColors.muted),
              // The outline adds 4 pixels of its own at each side.
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: _inset),
              constraints: const BoxConstraints(minHeight: WindowMetrics.control),
              enabledBorder: _border(error == null ? AppColors.lineStrong : AppColors.bad),
              focusedBorder: _border(error == null ? AppColors.ink : AppColors.bad, width: 2),
            ),
          ),
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(error, style: AppTextStyles.body.copyWith(color: AppColors.bad)),
          ),
      ],
    );
  }
}
