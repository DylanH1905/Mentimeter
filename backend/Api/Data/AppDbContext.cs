using BusinessObjects.Models;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using System.Threading.Tasks;

namespace API.Data
{
	public class AppDbContext : DbContext
	{
		public AppDbContext(
			DbContextOptions<AppDbContext> options)
			: base(options)
		{
		}

		/// <summary>Host accounts.</summary>
		public DbSet<User> Users => Set<User>();
		/// <summary>Per-user account preferences.</summary>
		public DbSet<UserSettings> UserSettings => Set<UserSettings>();
		/// <summary>Saved presentations.</summary>
		public DbSet<Presentation> Presentations => Set<Presentation>();
		/// <summary>Presentation slides.</summary>
		public DbSet<Slide> Slides => Set<Slide>();
		/// <summary>Live presentation sessions.</summary>
		public DbSet<LiveSession> LiveSessions => Set<LiveSession>();
		/// <summary>Participants in live sessions.</summary>
		public DbSet<Participant> Participants => Set<Participant>();
		/// <summary>Answers submitted by participants.</summary>
		public DbSet<Answer> Answers => Set<Answer>();
		/// <summary>Audience questions submitted during sessions.</summary>
		public DbSet<QnaQuestion> QnaQuestions => Set<QnaQuestion>();
		/// <summary>Votes on audience questions.</summary>
		public DbSet<QnaVote> QnaVotes => Set<QnaVote>();

		/// <summary>Password reset tokens for users.</summary>
		public DbSet<PasswordResetToken> PasswordResetTokens => Set<PasswordResetToken>();

		/// <summary>Configures unique indexes and entity relationships.</summary>
		protected override void OnModelCreating(ModelBuilder modelBuilder)
		{
			base.OnModelCreating(modelBuilder);

			modelBuilder.Entity<User>()
				.HasIndex(user => user.Email)
				.IsUnique();

			modelBuilder.Entity<UserSettings>()
				.HasIndex(settings => settings.UserId)
				.IsUnique();

			modelBuilder.Entity<UserSettings>()
				.HasOne(settings => settings.User)
				.WithOne(user => user.Settings)
				.HasForeignKey<UserSettings>(settings => settings.UserId)
				.OnDelete(DeleteBehavior.Cascade);

			modelBuilder.Entity<LiveSession>()
				.HasIndex(session => session.Pin)
				.IsUnique();

			modelBuilder.Entity<LiveSession>()
				.HasIndex(session => session.ReportShareToken)
				.IsUnique()
				.HasFilter("[ReportShareToken] IS NOT NULL");

			modelBuilder.Entity<QnaVote>()
				.HasIndex(vote => new { vote.QnaQuestionId, vote.ParticipantId })
				.IsUnique();

			modelBuilder.Entity<QnaQuestion>()
				.HasOne(question => question.Slide)
				.WithMany()
				.HasForeignKey(question => question.SlideId)
				.OnDelete(DeleteBehavior.NoAction);

			modelBuilder.Entity<Presentation>()
				.HasOne(presentation => presentation.Owner)
				.WithMany(user => user.Presentations)
				.HasForeignKey(presentation => presentation.OwnerId)
				.OnDelete(DeleteBehavior.NoAction);

			modelBuilder.Entity<Presentation>()
				.HasMany(presentation => presentation.Slides)
				.WithOne(slide => slide.Presentation)
				.HasForeignKey(slide => slide.PresentationId)
				.OnDelete(DeleteBehavior.NoAction);

			modelBuilder.Entity<Presentation>()
				.HasMany(presentation => presentation.Sessions)
				.WithOne(session => session.Presentation)
				.HasForeignKey(session => session.PresentationId)
				.OnDelete(DeleteBehavior.NoAction);

			modelBuilder.Entity<Participant>()
				.HasOne(participant => participant.Session)
				.WithMany(session => session.Participants)
				.HasForeignKey(participant => participant.SessionId)
				.OnDelete(DeleteBehavior.NoAction);

			modelBuilder.Entity<Answer>()
				.HasOne(answer => answer.Session)
				.WithMany(session => session.Answers)
				.HasForeignKey(answer => answer.SessionId)
				.OnDelete(DeleteBehavior.NoAction);

			modelBuilder.Entity<Answer>()
				.HasOne(answer => answer.Slide)
				.WithMany(slide => slide.Answers)
				.HasForeignKey(answer => answer.SlideId)
				.OnDelete(DeleteBehavior.NoAction);

			modelBuilder.Entity<Answer>()
				.HasOne(answer => answer.Participant)
				.WithMany(participant => participant.Answers)
				.HasForeignKey(answer => answer.ParticipantId)
				.OnDelete(DeleteBehavior.NoAction);

			modelBuilder.Entity<QnaQuestion>()
				.HasOne(question => question.Session)
				.WithMany(session => session.QnaQuestions)
				.HasForeignKey(question => question.SessionId)
				.OnDelete(DeleteBehavior.NoAction);

			modelBuilder.Entity<QnaQuestion>()
				.HasOne(question => question.Participant)
				.WithMany(participant => participant.QnaQuestions)
				.HasForeignKey(question => question.ParticipantId)
				.OnDelete(DeleteBehavior.NoAction);

			modelBuilder.Entity<QnaVote>()
				.HasOne(vote => vote.QnaQuestion)
				.WithMany(question => question.Votes)
				.HasForeignKey(vote => vote.QnaQuestionId)
				.OnDelete(DeleteBehavior.NoAction);

			modelBuilder.Entity<QnaVote>()
				.HasOne(vote => vote.Participant)
				.WithMany(participant => participant.QnaVotes)
				.HasForeignKey(vote => vote.ParticipantId)
				.OnDelete(DeleteBehavior.NoAction);

			modelBuilder.Entity<PasswordResetToken>(entity =>
				{
					entity.HasKey(x => x.Id);

					entity.Property(x => x.TokenHash)
						.HasMaxLength(64)
						.IsRequired();

					entity.HasIndex(x => x.TokenHash)
						.IsUnique();

					entity.HasIndex(x => new
					{
						x.UserId,
						x.ExpiresAtUtc
					});

					entity.HasOne(x => x.User)
						.WithMany()
						.HasForeignKey(x => x.UserId)
						.OnDelete(DeleteBehavior.Cascade);
				});
		}
	}
}
