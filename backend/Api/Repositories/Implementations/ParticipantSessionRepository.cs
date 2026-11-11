using API.Data;
using API.Repositories.Interfaces;
using BusinessObjects.Enums;
using BusinessObjects.Models;
using Microsoft.EntityFrameworkCore;

namespace API.Repositories.Implementations
{
	public class ParticipantSessionRepository : IParticipantSessionRepository
	{
		private readonly AppDbContext _context;

		public ParticipantSessionRepository(AppDbContext context) => _context = context;

		public Task<LiveSession?> GetJoinableSessionByPinAsync(string pin, CancellationToken cancellationToken = default) =>
			_context.LiveSessions.FirstOrDefaultAsync(
				s => s.Pin == pin && (s.Status == LiveSessionStatus.Active || s.Status == LiveSessionStatus.Waiting),
				cancellationToken);

		public Task<Participant?> GetParticipantSessionAsync(int participantId, CancellationToken cancellationToken = default) =>
			_context.Participants.AsTracking()
				.Include(p => p.Session).ThenInclude(s => s!.Presentation)
				.Include(p => p.Session).ThenInclude(s => s!.QnaQuestions).ThenInclude(q => q.Participant)
				.Include(p => p.Session).ThenInclude(s => s!.QnaQuestions).ThenInclude(q => q.Votes)
				.Include(p => p.Session).ThenInclude(s => s!.Participants)
				.Include(p => p.Session).ThenInclude(s => s!.Answers)
				.FirstOrDefaultAsync(p => p.Id == participantId, cancellationToken);

		public Task<Participant?> GetParticipantWithSessionAsync(int participantId, CancellationToken cancellationToken = default) =>
			_context.Participants.Include(p => p.Session)
				.ThenInclude(s => s!.QnaQuestions)
				.ThenInclude(question => question.Votes)
				.FirstOrDefaultAsync(p => p.Id == participantId, cancellationToken);

		public async Task AddParticipantAsync(Participant participant, CancellationToken cancellationToken = default) =>
			await _context.Participants.AddAsync(participant, cancellationToken);

		public async Task AddMessageAsync(QnaQuestion message, CancellationToken cancellationToken = default) =>
			await _context.QnaQuestions.AddAsync(message, cancellationToken);

		public async Task AddVoteAsync(QnaVote vote, CancellationToken cancellationToken = default) =>
			await _context.QnaVotes.AddAsync(vote, cancellationToken);

		public void RemoveVote(QnaVote vote) => _context.QnaVotes.Remove(vote);

		public async Task AddAnswerAsync(Answer answer, CancellationToken cancellationToken = default) =>
			await _context.Answers.AddAsync(answer, cancellationToken);

		public Task SaveChangesAsync(CancellationToken cancellationToken = default) => _context.SaveChangesAsync(cancellationToken);
	}
}
