# Add migrate: 
dotnet ef migrations add <MigrateName> -p BussinessObjects -s Api
# Run migrate:
dotnet ef database update -p BussinessObjects -s Api
# Drop data:
dotnet ef database drop -p BussinessObjects -s Api

# Clean and build the solution (from the backend directory):
dotnet clean backend.sln
dotnet build backend.sln

# Run API (from the backend directory):
dotnet run --project Api

# Swagger UI:
# http://localhost:5180/swagger
# https://localhost:7194/swagger