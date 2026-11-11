using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace API.Migrations
{
    /// <inheritdoc />
    public partial class RemoveCurrentSlideForeignKey : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
        	migrationBuilder.Sql(
        		"""
        		IF EXISTS (
        			SELECT 1
        			FROM sys.foreign_keys
        			WHERE name = N'FK_LiveSessions_Slides_CurrentSlideId'
        				AND parent_object_id = OBJECT_ID(N'[dbo].[LiveSessions]')
        		)
        			ALTER TABLE [dbo].[LiveSessions]
        			DROP CONSTRAINT [FK_LiveSessions_Slides_CurrentSlideId];

        		IF EXISTS (
        			SELECT 1
        			FROM sys.indexes
        			WHERE name = N'IX_LiveSessions_CurrentSlideId'
        				AND object_id = OBJECT_ID(N'[dbo].[LiveSessions]')
        		)
        			DROP INDEX [IX_LiveSessions_CurrentSlideId]
        			ON [dbo].[LiveSessions];
        		""");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
        	migrationBuilder.CreateIndex(
        		name: "IX_LiveSessions_CurrentSlideId",
        		table: "LiveSessions",
        		column: "CurrentSlideId");

        	migrationBuilder.AddForeignKey(
        		name: "FK_LiveSessions_Slides_CurrentSlideId",
        		table: "LiveSessions",
        		column: "CurrentSlideId",
        		principalTable: "Slides",
        		principalColumn: "Id",
        		onDelete: ReferentialAction.NoAction);
        }
    }
}
