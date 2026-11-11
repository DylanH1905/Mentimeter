using BusinessObjects.Models;

namespace API.Repositories.Interfaces
{
	public interface IParticipantSessionRepository
	{
		Task<LiveSession?> GetJoinableSessionByPinAsync(string pin, CancellationToken cancellationToken = default);
		Task<Participant?> GetParticipantSessionAsync(int participantId, CancellationToken cancellationToken = default);
		Task<Participant?> GetParticipantWithSessionAsync(int participantId, CancellationToken cancellationToken = default);
		Task AddParticipantAsync(Participant participant, CancellationToken cancellationToken = default);
		Task AddMessageAsync(QnaQuestion message, CancellationToken cancellationToken = default);
		Task AddVoteAsync(QnaVote vote, CancellationToken cancellationToken = default);
		void RemoveVote(QnaVote vote);
		Task AddAnswerAsync(Answer answer, CancellationToken cancellationToken = default);
		Task SaveChangesAsync(CancellationToken cancellationToken = default);
	}
}
