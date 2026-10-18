import 'package:mentimeter/features/presentation/domain/entities/presentation_entity.dart';

class PresentationListState {
  final List<PresentationEntity> presentations;
  final bool isLoading;
  final String? error;

  const PresentationListState({
    this.presentations = const <PresentationEntity>[],
    this.isLoading = false,
    this.error,
  });

  PresentationListState copyWith({
    List<PresentationEntity>? presentations,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return PresentationListState(
      presentations: presentations ?? this.presentations,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}
