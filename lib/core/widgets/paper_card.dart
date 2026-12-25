import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_stamp/core/paper/paper_texture.dart';
import 'package:qr_stamp/core/widgets/paper_background.dart';

/// The piece of paper that a dialog is written on.
class PaperCard extends StatelessWidget {
  const PaperCard({
    required this.radius,
    required this.shadow,
    required this.padding,
    required this.child,
    super.key,
  });

  final double radius;
  final BoxShadow shadow;
  final double padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: corners, boxShadow: [shadow]),
        child: ClipRRect(
          borderRadius: corners,
          child: PaperBackground(
            texture: context.read<PaperTexture>(),
            child: Material(
              type: MaterialType.transparency,
              child: Padding(padding: EdgeInsets.all(padding), child: child),
            ),
          ),
        ),
      ),
    );
  }
}
