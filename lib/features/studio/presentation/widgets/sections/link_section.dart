import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/widgets/latch_keys.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/artwork_bloc.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_fields.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/section_panel.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/setting_text.dart';

class LinkSection extends StatelessWidget {
  const LinkSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isTooLong = context.select((ArtworkBloc bloc) => bloc.state.result is StampLinkTooLong);
    return SectionPanel(
      section: StudioSection.link,
      children: [
        SettingText(
          WordField.link,
          hint: 'https://',
          keyboardType: TextInputType.url,
          maxLines: SectionPanel.textLinesOf(context),
          error: isTooLong ? 'This is too long for one code. Shorten it.' : null,
        ),
        LatchKeys(
          label: 'Code detail',
          showLabel: true,
          options: CodeDetail.values,
          value: context.select((StudioBloc bloc) => bloc.state.settings.detail),
          onChanged: (detail) => context.changeStamp((stamp) => stamp.copyWith(detail: detail)),
        ),
      ],
    );
  }
}
