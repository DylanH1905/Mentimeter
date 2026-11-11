import 'package:mentimeter/features/participant/domain/entities/participant_session_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/api/participant_api.dart';

part 'participant_provider.g.dart';

@Riverpod(keepAlive: true)
class ParticipantSession extends _$ParticipantSession {
  final ParticipantApi _api = ParticipantApi();

  @override
  ParticipantSessionState build() => const ParticipantSessionState();

  void updateProfile({String? nickname, String? avatar}) {
    state = ParticipantSessionState(
      participant: state.participant,
      session: state.session,
      nickname: nickname ?? state.nickname,
      avatar: avatar ?? state.avatar,
      isJoining: state.isJoining,
      error: state.error,
    );
  }

  Future<void> joinSession(String pin, String nickname, String avatar) async {
    updateProfile(nickname: nickname, avatar: avatar);
    state = ParticipantSessionState(
      nickname: state.nickname,
      avatar: state.avatar,
      isJoining: true,
    );
    try {
      final participant = await _api.joinSession(pin, nickname, avatar);
      state = ParticipantSessionState(
        participant: participant,
        nickname: state.nickname,
        avatar: state.avatar,
      );
      await refreshSession();
    } catch (error) {
      state = ParticipantSessionState(
        nickname: state.nickname,
        avatar: state.avatar,
        error: error.toString(),
      );
      rethrow;
    }
  }

  Future<void> refreshSession() async {
    final participant = state.participant;
    if (participant == null) return;

    try {
      final session = await _api.getSession(participant.id);
      state = ParticipantSessionState(
        participant: participant,
        session: session,
        nickname: state.nickname,
        avatar: state.avatar,
      );
    } catch (error) {
      state = ParticipantSessionState(
        participant: participant,
        session: state.session,
        nickname: state.nickname,
        avatar: state.avatar,
        error: error.toString(),
      );
    }
  }

  Future<void> sendMessage(String content) async {
    final participant = state.participant;
    if (participant == null) return;
    await _api.sendMessage(participant.id, content);
  }

  Future<void> sendReaction(String reaction) async {
    final participant = state.participant;
    if (participant == null) {
      throw StateError('Join a session before sending a reaction.');
    }
    await _api.sendReaction(participant.id, reaction);
  }

  Future<void> submitQnaQuestion(String content) async {
    final participant = state.participant;
    if (participant == null) {
      throw StateError('Join a session before asking a question.');
    }
    await _api.submitQnaQuestion(participant.id, content);
  }

  Future<bool> toggleQnaVote(int questionId) async {
    final participant = state.participant;
    if (participant == null) {
      throw StateError('Join a session before voting.');
    }
    return _api.toggleQnaVote(participant.id, questionId);
  }

  Future<void> submitAnswer(
    int slideId,
    List<int> selectedOptionIndices, {
    List<String> words = const [],
  }) async {
    final participant = state.participant;
    if (participant == null) {
      throw StateError('Join a session before submitting an answer.');
    }
    await _api.submitAnswer(
      participant.id,
      slideId,
      selectedOptionIndices,
      words: words,
    );
  }
}
