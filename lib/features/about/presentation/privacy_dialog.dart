import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:qr_stamp/core/constants/app_info.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/paper_dialog.dart';
import 'package:qr_stamp/core/widgets/push_key.dart';
import 'package:qr_stamp/features/about/domain/privacy_policy.dart';

void showPrivacyDialog(BuildContext context) =>
    unawaited(showPaperDialog<void>(context, (_) => const PrivacyDialog()));

/// The privacy policy, and the way to the licences of the fonts and code in the app.
class PrivacyDialog extends StatelessWidget {
  const PrivacyDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return PaperDialog(
      maxWidth: 460,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text('Your privacy', style: AppTextStyles.heading.copyWith(fontSize: 20)),
          ),
          const SizedBox(height: 14),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  for (final (:title, :text) in privacyPolicy)
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '$title\n', style: AppTextStyles.button),
                          TextSpan(text: text),
                        ],
                      ),
                    ),
                  const Text(
                    'Questions? You can reach ${AppInfo.authorName} at ${AppInfo.authorUrl}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: 10,
            children: [
              PushKey(
                label: 'Licences',
                text: 'Licences',
                onPressed: () => showLicensePage(context: context, applicationName: AppInfo.name),
              ),
              PushKey(
                label: 'Close',
                text: 'Close',
                style: PushKeyStyle.primary,
                autofocus: true,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
