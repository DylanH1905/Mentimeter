using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace API.Migrations
{
    /// <inheritdoc />
    public partial class AddReportAnalyticsSupport : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<int>(
                name: "SlideId",
                table: "QnaQuestions",
                type: "int",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "ReportShareToken",
                table: "LiveSessions",
                type: "nvarchar(64)",
                maxLength: 64,
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_QnaQuestions_SlideId",
                table: "QnaQuestions",
                column: "SlideId");

            migrationBuilder.CreateIndex(
                name: "IX_LiveSessions_ReportShareToken",
                table: "LiveSessions",
                column: "ReportShareToken",
                unique: true,
                filter: "[ReportShareToken] IS NOT NULL");

            migrationBuilder.AddForeignKey(
                name: "FK_QnaQuestions_Slides_SlideId",
                table: "QnaQuestions",
                column: "SlideId",
                principalTable: "Slides",
                principalColumn: "Id");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_QnaQuestions_Slides_SlideId",
                table: "QnaQuestions");

            migrationBuilder.DropIndex(
                name: "IX_QnaQuestions_SlideId",
                table: "QnaQuestions");

            migrationBuilder.DropIndex(
                name: "IX_LiveSessions_ReportShareToken",
                table: "LiveSessions");

            migrationBuilder.DropColumn(
                name: "SlideId",
                table: "QnaQuestions");

            migrationBuilder.DropColumn(
                name: "ReportShareToken",
                table: "LiveSessions");
        }
    }
}
