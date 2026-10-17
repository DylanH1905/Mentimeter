# Add migrate: 
dotnet ef migrations add <MigrateName> -p API -s API
# Run migrate:
dotnet ef database update -p BussinessObjects -s API
# Drop data:
dotnet ef database drop -p BussinessObjects -s API

# Clean and build the solution (from the backend directory):
dotnet clean backend.sln
dotnet build backend.sln

# Run API (from the backend directory):
dotnet run --project Api

# Swagger UI:
# http://localhost:5180/swagger
# https://localhost:7194/swagger