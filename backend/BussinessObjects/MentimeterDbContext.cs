using BussinessObjects.Models;
using Microsoft.EntityFrameworkCore;

namespace BussinessObjects
{
    /// <summary>EF Core database context for Mentimeter data.</summary>
    public class MentimeterDbContext : DbContext
    {
        /// <summary>Creates the context with configured database options.</summary>
        public MentimeterDbContext(DbContextOptions<MentimeterDbContext> options)
            : base(options)
        {
        }

        /// <summary>Host accounts.</summary>
        public DbSet<User> Users => Set<User>();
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

        /// <summary>Configures unique indexes and entity relationships.</summary>
        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            modelBuilder.Entity<User>()
                .HasIndex(user => user.Email)
                .IsUnique();

            modelBuilder.Entity<LiveSession>()
                .HasIndex(session => session.Pin)
                .IsUnique();

            modelBuilder.Entity<QnaVote>()
                .HasIndex(vote => new { vote.QnaQuestionId, vote.ParticipantId })
                .IsUnique();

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

            modelBuilder.Entity<LiveSession>()
                .HasOne(session => session.CurrentSlide)
                .WithMany()
                .HasForeignKey(session => session.CurrentSlideId)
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
        }
    }
}