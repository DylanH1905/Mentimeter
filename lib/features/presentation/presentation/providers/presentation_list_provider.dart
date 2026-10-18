import 'package:mentimeter/features/authentication/presentation/providers/auth_provider.dart';
import 'package:mentimeter/features/presentation/domain/entities/presentation_list_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/api/presentation_api.dart';
import '../../data/repositories/presentation_repository_impl.dart';
import '../../domain/entities/presentation_entity.dart';

part 'presentation_list_provider.g.dart';

@Riverpod(keepAlive: true)

class PresentationListController extends _$PresentationListController {
  @override
  PresentationListState build() => const PresentationListState();

  Future<PresentationEntity> create(String name, String description) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final auth = ref.read(authControllerProvider).user;
      if (auth == null) throw StateError('No signed-in user.');

      final createdPresentation = await PresentationRepositoryImpl(
        PresentationApi(),
      ).createPresentation(name, description);
      
      state = state.copyWith(
        presentations: [...?state.presentations, createdPresentation],
        isLoading: false,
      );

      return createdPresentation;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to create presentation: $e',
      );
      rethrow;
    }
  }
}
