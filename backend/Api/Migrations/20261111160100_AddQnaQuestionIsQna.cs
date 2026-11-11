using API.Data;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace API.Migrations
{
	[DbContext(typeof(AppDbContext))]
	[Migration("20261111160100_AddQnaQuestionIsQna")]
	public partial class AddQnaQuestionIsQna : Migration
	{
		protected override void Up(MigrationBuilder migrationBuilder)
		{
			migrationBuilder.AddColumn<bool>(
				name: "IsQna",
				table: "QnaQuestions",
				type: "bit",
				nullable: false,
				defaultValue: false);
		}

		protected override void Down(MigrationBuilder migrationBuilder)
		{
			migrationBuilder.DropColumn(
				name: "IsQna",
				table: "QnaQuestions");
		}
	}
}
