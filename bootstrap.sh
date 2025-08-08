#!/usr/bin/env bash
set -euo pipefail

# ==== CONFIG ====
APP_NAME="template"
# ===============

SRC_DIR="src"
TESTS_DIR="tests"

mkdir -p "$SRC_DIR" "$TESTS_DIR"

# Create solution
dotnet new sln --name "$APP_NAME" --force

# Create projects
dotnet new mvc       -n "$APP_NAME.Web"            -o "$SRC_DIR/$APP_NAME.Web"
dotnet new classlib  -n "$APP_NAME.Application"    -o "$SRC_DIR/$APP_NAME.Application"
dotnet new classlib  -n "$APP_NAME.Domain"         -o "$SRC_DIR/$APP_NAME.Domain"
dotnet new classlib  -n "$APP_NAME.Infrastructure" -o "$SRC_DIR/$APP_NAME.Infrastructure"
dotnet new xunit     -n "$APP_NAME.UnitTests"      -o "$TESTS_DIR/$APP_NAME.UnitTests"

# Add projects to solution
dotnet sln add "$SRC_DIR/$APP_NAME.Web/$APP_NAME.Web.csproj"
dotnet sln add "$SRC_DIR/$APP_NAME.Application/$APP_NAME.Application.csproj"
dotnet sln add "$SRC_DIR/$APP_NAME.Domain/$APP_NAME.Domain.csproj"
dotnet sln add "$SRC_DIR/$APP_NAME.Infrastructure/$APP_NAME.Infrastructure.csproj"
dotnet sln add "$TESTS_DIR/$APP_NAME.UnitTests/$APP_NAME.UnitTests.csproj"

# References (enforce clean architecture)
dotnet add "$SRC_DIR/$APP_NAME.Web/$APP_NAME.Web.csproj" reference "$SRC_DIR/$APP_NAME.Application/$APP_NAME.Application.csproj"
dotnet add "$SRC_DIR/$APP_NAME.Application/$APP_NAME.Application.csproj" reference "$SRC_DIR/$APP_NAME.Domain/$APP_NAME.Domain.csproj"
dotnet add "$SRC_DIR/$APP_NAME.Infrastructure/$APP_NAME.Infrastructure.csproj" reference "$SRC_DIR/$APP_NAME.Application/$APP_NAME.Application.csproj"
dotnet add "$SRC_DIR/$APP_NAME.Infrastructure/$APP_NAME.Infrastructure.csproj" reference "$SRC_DIR/$APP_NAME.Domain/$APP_NAME.Domain.csproj"
dotnet add "$TESTS_DIR/$APP_NAME.UnitTests/$APP_NAME.UnitTests.csproj" reference "$SRC_DIR/$APP_NAME.Application/$APP_NAME.Application.csproj"
dotnet add "$TESTS_DIR/$APP_NAME.UnitTests/$APP_NAME.UnitTests.csproj" reference "$SRC_DIR/$APP_NAME.Domain/$APP_NAME.Domain.csproj"

# Create empty folders for structure
mkdir -p "$SRC_DIR/$APP_NAME.Web"/{Middlewares,Filters,Models,wwwroot/{css,js,images}}
mkdir -p "$SRC_DIR/$APP_NAME.Application"/{Interfaces,Services,DTOs,Validators,Exceptions}
mkdir -p "$SRC_DIR/$APP_NAME.Domain"/{Entities,ValueObjects,Events,Services,Specifications,Enums}
mkdir -p "$SRC_DIR/$APP_NAME.Infrastructure"/{Persistence,Migrations,Repositories,Services,Configurations}
mkdir -p "$TESTS_DIR/$APP_NAME.UnitTests"/{Domain,Application,Infrastructure,Web}

# Add .gitkeep so git tracks empty dirs
find "$SRC_DIR" -type d -exec touch "{}/.gitkeep" \;
find "$TESTS_DIR" -type d -exec touch "{}/.gitkeep" \;

echo "✅ $APP_NAME scaffold complete."
echo "   Layout: src/ + tests/"
