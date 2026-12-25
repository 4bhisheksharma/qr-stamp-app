import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/notice/presentation/bloc/notice_bloc.dart';
import 'package:qr_stamp/features/pictures/domain/repositories/own_picture_repository.dart';
import 'package:qr_stamp/features/pictures/presentation/bloc/pictures_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';

/// Puts a new picture in the design, takes a removed one out, and says what happened.
class OwnPicturesLink extends StatelessWidget {
  const OwnPicturesLink({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PicturesBloc, PicturesState>(
      listener: (context, state) {
        final news = state.news;
        if (news == null) return;
        final studio = context.read<StudioBloc>();
        if (news is PictureAdded) studio.add(StudioPictureAdded(news.id));
        studio.add(StudioPicturesKept({for (final picture in state.pictures) picture.id}));
        context.read<NoticeBloc>().add(NoticeShown(_describe(news)));
      },
      child: child,
    );
  }

  static String _describe(PictureNews news) => switch (news) {
    PictureAdded(isSaved: false) => 'Picture loaded, but there is no room to save it.',
    PictureAdded(isReplacing: true) =>
      'Picture loaded. Only your latest ${OwnPictureRepository.limit} are kept.',
    PictureAdded() => 'Picture loaded.',
    PictureDropped(isDeleted: true) => 'Picture removed.',
    PictureDropped() => 'That picture could not be deleted.',
    PictureUnreadable() => 'That picture could not be opened. Try a PNG or JPG.',
  };
}
