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

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final presentations = await PresentationRepositoryImpl(PresentationApi())
          .getPresentations();
      state = state.copyWith(presentations: presentations, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load presentations: $e',
      );
    }
  }

  Future<PresentationEntity> create(String name, String description) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final createdPresentation = await PresentationRepositoryImpl(
        PresentationApi(),
      ).createPresentation(name, description);

      state = state.copyWith(
        presentations: [...state.presentations, createdPresentation],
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
