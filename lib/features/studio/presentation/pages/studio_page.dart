import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/layout/window_scope.dart';
import 'package:qr_stamp/core/paper/paper_texture.dart';
import 'package:qr_stamp/core/platform/edge_drag_area.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/widgets/paper_background.dart';
import 'package:qr_stamp/features/app_update/presentation/widgets/update_banner.dart';
import 'package:qr_stamp/features/guide/domain/entities/guide_step.dart';
import 'package:qr_stamp/features/guide/presentation/widgets/guide_target.dart';
import 'package:qr_stamp/features/notice/presentation/widgets/notice_banner.dart';
import 'package:qr_stamp/features/print/presentation/widgets/print_bay.dart';
import 'package:qr_stamp/features/stamp/presentation/widgets/stamp_stage.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/small_print.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/section_deck.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/section_tabs.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/sections/dots_section.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/sections/frame_section.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/sections/link_section.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/sections/picture_section.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/studio_header.dart';
import 'package:qr_stamp/features/studio/presentation/widgets/studio_shortcuts.dart';

const _line = BorderSide(color: AppColors.line);

const _panels = <StudioSection, Widget>{
  StudioSection.link: LinkSection(),
  StudioSection.picture: PictureSection(),
  StudioSection.dots: DotsSection(),
  StudioSection.frame: FrameSection(),
  StudioSection.print: PrintBay(),
};

/// The editor. It fills the screen exactly, and arranges itself to suit the space there is.
class StudioPage extends StatelessWidget {
  const StudioPage({super.key});

  /// Just below the header.
  static const double _noticeTop = 68;

  @override
  Widget build(BuildContext context) {
    final covered = MediaQuery.viewPaddingOf(context);
    final screen = MediaQuery.sizeOf(context);
    // Has to be read here, because the scaffold makes room for the keyboard and then hides it.
    final isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;
    final scope = WindowScope(
      window: Size(screen.width - covered.horizontal, screen.height - covered.vertical),
      child: PaperBackground(
        texture: context.read<PaperTexture>(),
        child: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              StudioShortcuts(child: _Editor(isTyping: isTyping)),
              const Positioned(
                top: _noticeTop,
                left: 16,
                right: 16,
                child: Column(spacing: 8, children: [NoticeBanner(), UpdateBanner()]),
              ),
            ],
          ),
        ),
      ),
    );
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(body: scope),
    );
  }
}

class _Editor extends StatelessWidget {
  const _Editor({required this.isTyping});

  final bool isTyping;

  @override
  Widget build(BuildContext context) {
    final layout = WindowScope.of(context).layout;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StudioHeader(),
        Expanded(
          child: switch (layout) {
            WindowLayout.wide => const _WideWorkspace(),
            WindowLayout.compact => const _CompactWorkspace(),
            WindowLayout.sideways => const _SidewaysWorkspace(),
          },
        ),
        // On a phone on its side the header shows this, and a keyboard needs the room more.
        if (layout != WindowLayout.sideways && !isTyping) const _Footer(),
      ],
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage();

  @override
  Widget build(BuildContext context) =>
      const GuideTarget(steps: [GuideStep.preview], child: StampStage());
}

class _WideWorkspace extends StatelessWidget {
  const _WideWorkspace();

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SidePanel(
          border: Border(right: _line),
          sections: [StudioSection.link, StudioSection.picture],
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _Stage()),
              DecoratedBox(
                decoration: BoxDecoration(border: Border(top: _line)),
                child: GuideTarget(steps: [GuideStep.print], child: PrintBay()),
              ),
            ],
          ),
        ),
        _SidePanel(
          border: Border(left: _line),
          sections: [StudioSection.dots, StudioSection.frame],
        ),
      ],
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({required this.border, required this.sections});

  static const double _width = 296;

  final Border border;
  final List<StudioSection> sections;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _width,
      decoration: BoxDecoration(border: border),
      // Only scrolls as a last resort, such as when text is enlarged.
      child: SingleChildScrollView(
        primary: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, section) in sections.indexed)
              DecoratedBox(
                decoration: BoxDecoration(border: index > 0 ? const Border(top: _line) : null),
                child: GuideTarget(
                  steps: GuideStep.values.where((step) => step.section == section),
                  child: _panels[section]!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CompactWorkspace extends StatelessWidget {
  const _CompactWorkspace();

  /// The most of the screen that the controls may take.
  static const _largestShare = 0.6;

  @override
  Widget build(BuildContext context) {
    final window = WindowScope.of(context).window;
    return LayoutBuilder(
      builder: (context, space) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Expanded(child: _Stage()),
          SectionTabs(sections: _panels.keys.toList()),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: max(
                0,
                min(
                  window.height * _largestShare,
                  space.maxHeight - SectionTabs.heightOf(WindowLayout.compact),
                ),
              ),
            ),
            child: const _Deck(),
          ),
        ],
      ),
    );
  }
}

class _SidewaysWorkspace extends StatelessWidget {
  const _SidewaysWorkspace();

  /// The controls get nine tenths of the stamp's width, but never less than they need.
  static const _controlsShare = 0.9 / 1.9;
  static const double _leastControls = 320;

  @override
  Widget build(BuildContext context) {
    final width = WindowScope.of(context).window.width;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Expanded(child: _Stage()),
        Container(
          width: max(_leastControls, width * _controlsShare),
          decoration: const BoxDecoration(border: Border(left: _line)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTabs(sections: _panels.keys.toList()),
              const Expanded(child: _Deck()),
            ],
          ),
        ),
      ],
    );
  }
}

/// One section at a time, chosen by tab.
class _Deck extends StatelessWidget {
  const _Deck();

  @override
  Widget build(BuildContext context) {
    return GuideTarget(
      steps: GuideStep.values.where((step) => step.section != null),
      child: EdgeDragArea(
        child: SectionDeck(
          panels: _panels,
          leastHeights: {
            StudioSection.print: PrintBay.leastHeightOf(WindowScope.of(context).layout),
          },
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: const BoxDecoration(border: Border(top: _line)),
      child: const Center(heightFactor: 1, child: SmallPrint()),
    );
  }
}
