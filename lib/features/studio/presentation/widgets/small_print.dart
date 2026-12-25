import 'package:flutter/widgets.dart';
import 'package:qr_stamp/features/about/presentation/privacy_link.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/credit.dart';

/// Who made this, and what it does with what you put in.
class SmallPrint extends StatelessWidget {
  const SmallPrint({super.key});

  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: [
      Flexible(child: Credit()),
      PrivacyLink(),
    ],
  );
}
