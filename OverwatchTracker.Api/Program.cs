using System.IdentityModel.Tokens.Jwt;
using System.Text;
using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using Business;
using Business.Contracts;
using Business.WinRate;
using DAL;
using DAL.Seed;
using DomainModel;
using Dto;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi;
using OverwatchTracker.Api.Auth;
using OverwatchTracker.Api.Infrastructure;
using Repository;
using Repository.Contracts;

if (TestGameCommand.IsCommand(args))
{
    Environment.ExitCode = await TestGameCommand.RunAsync(args[1..]);
    return;
}

var builder = WebApplication.CreateBuilder(args);
var connectionString = builder.Configuration.GetConnectionString("TrackerDB")
    ?? throw new InvalidOperationException("ConnectionStrings:TrackerDB must be configured.");
var jwtOptions = builder.Configuration.GetSection("Auth:Jwt").Get<JwtOptions>() ?? new JwtOptions();
var signingKey = Encoding.UTF8.GetBytes(jwtOptions.SigningKey);
if (signingKey.Length < 32)
{
    throw new InvalidOperationException("Auth:Jwt:SigningKey must contain at least 32 UTF-8 bytes.");
}

builder.Services.AddDbContext<TrackerContext>(options =>
    options.UseNpgsql(connectionString, postgres => postgres.EnableRetryOnFailure()));
builder.Services.AddIdentityCore<User>(options => options.SignIn.RequireConfirmedAccount = false)
    .AddRoles<IdentityRole>()
    .AddEntityFrameworkStores<TrackerContext>();
var dataProtectionPath = builder.Configuration["DataProtection:KeyRingPath"];
if (!string.IsNullOrWhiteSpace(dataProtectionPath))
{
    builder.Services.AddDataProtection()
        .SetApplicationName("OverwatchStatTracker")
        .PersistKeysToFileSystem(new DirectoryInfo(dataProtectionPath));
}

builder.Services.Configure<AuthOptions>(builder.Configuration.GetSection("Auth"));
builder.Services.Configure<JwtOptions>(builder.Configuration.GetSection("Auth:Jwt"));
var authenticationBuilder = builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.MapInboundClaims = false;
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = jwtOptions.Issuer,
            ValidateAudience = false,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(signingKey),
            NameClaimType = JwtRegisteredClaimNames.Sub,
            RoleClaimType = "role",
            ClockSkew = TimeSpan.FromSeconds(30)
        };
    });
authenticationBuilder.AddConfiguredOidc(builder.Configuration, builder.Environment);
builder.Services.AddAuthorization();
builder.Services.AddMemoryCache();
builder.Services.AddHttpContextAccessor();
builder.Services.AddControllers()
    .AddJsonOptions(options => options.JsonSerializerOptions.Converters.Add(new JsonStringEnumConverter()));
builder.Services.AddOpenApi(options =>
{
    options.OpenApiVersion = OpenApiSpecVersion.OpenApi3_0;
    options.AddSchemaTransformer((schema, context, _) =>
    {
        var type = context.JsonTypeInfo.Type;
        var nullableType = Nullable.GetUnderlyingType(type);
        var schemaType = nullableType ?? type;
        var isNullable = nullableType is not null || schema.Type?.HasFlag(JsonSchemaType.Null) == true;

        if (schemaType.IsEnum)
        {
            schema.Type = isNullable
                ? JsonSchemaType.String | JsonSchemaType.Null
                : JsonSchemaType.String;
            schema.Enum = Enum.GetNames(schemaType)
                .Select(name => (JsonNode)JsonValue.Create(name)!)
                .ToList();
        }
        else if (schemaType == typeof(byte)
                 || schemaType == typeof(short)
                 || schemaType == typeof(int)
                 || schemaType == typeof(long)
                 || schemaType == typeof(sbyte)
                 || schemaType == typeof(ushort)
                 || schemaType == typeof(uint)
                 || schemaType == typeof(ulong))
        {
            schema.Type = isNullable
                ? JsonSchemaType.Integer | JsonSchemaType.Null
                : JsonSchemaType.Integer;
            schema.Format = schemaType == typeof(long) || schemaType == typeof(ulong) ? "int64" : "int32";
            schema.AnyOf = null;
            schema.Pattern = null;
        }
        else if (schemaType == typeof(float) || schemaType == typeof(double) || schemaType == typeof(decimal))
        {
            schema.Type = isNullable
                ? JsonSchemaType.Number | JsonSchemaType.Null
                : JsonSchemaType.Number;
            schema.Format = schemaType == typeof(float) ? "float" : "double";
            schema.AnyOf = null;
            schema.Pattern = null;
        }

        return Task.CompletedTask;
    });
    options.AddDocumentTransformer((document, _, _) =>
    {
        document.Components ??= new OpenApiComponents();
        document.Components.SecuritySchemes ??= new Dictionary<string, IOpenApiSecurityScheme>();
        document.Components.SecuritySchemes["Bearer"] = new OpenApiSecurityScheme
        {
            Type = SecuritySchemeType.Http,
            Scheme = "bearer",
            BearerFormat = "JWT",
            Description = "JWT access token."
        };
        return Task.CompletedTask;
    });
    options.AddOperationTransformer((operation, context, _) =>
    {
        var metadata = context.Description.ActionDescriptor.EndpointMetadata;
        if (!metadata.OfType<IAuthorizeData>().Any() || metadata.OfType<IAllowAnonymous>().Any())
        {
            return Task.CompletedTask;
        }
        operation.Security ??= [];
        operation.Security.Add(new OpenApiSecurityRequirement
        {
            [new OpenApiSecuritySchemeReference("Bearer", context.Document)] = []
        });

        return Task.CompletedTask;
    });
});
builder.Services.AddProblemDetails();
builder.Services.AddExceptionHandler<ApiExceptionHandler>();

var allowedCorsOrigins = builder.Configuration["Cors:AllowedOrigins"]?
    .Split(';', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries) ?? [];
if (allowedCorsOrigins.Length > 0)
{
    builder.Services.AddCors(options => options.AddDefaultPolicy(policy =>
        policy.WithOrigins(allowedCorsOrigins).AllowAnyHeader().AllowAnyMethod()));
}

builder.Services.AddScoped<ICurrentUser, CurrentUser>();
builder.Services.AddScoped<IGameRepository, GameRepository>();
builder.Services.AddScoped<IGameModeRepository, GameModeRepository>();
builder.Services.AddScoped<ISeasonGroupRepository, SeasonGroupRepository>();
builder.Services.AddScoped<ISquadMemberRepository, SquadMemberRepository>();
builder.Services.AddScoped<IGameBusiness, GamesBusiness>();
builder.Services.AddScoped<IAdminCatalogBusiness, AdminCatalogBusiness>();
builder.Services.AddScoped<IGameModeBusiness, GameModeBusiness>();
builder.Services.AddScoped<ISeasonBusiness, SeasonBusiness>();
builder.Services.AddScoped<ISeasonGroupBusiness, SeasonGroupBusiness>();
builder.Services.AddScoped<ISquadMemberBusiness, SquadMemberBusiness>();
builder.Services.AddScoped<IWinRateBusiness, WinRateBusiness>();
builder.Services.AddScoped<IRankEvolutionBusiness, RankEvolutionBusiness>();
builder.Services.AddScoped<ITokenService, TokenService>();
builder.Services.AddSingleton<IOidcCodeStore, OidcCodeStore>();
builder.Services.AddScoped<ITrackerSeeder, TrackerSeeder>();
builder.Services.AddScoped<TestGameGenerator>();

var app = builder.Build();

await DatabaseInitializer.InitializeAsync(app.Services, app.Configuration);

app.UseExceptionHandler();
if (allowedCorsOrigins.Length > 0)
{
    app.UseCors();
}

app.UseAuthentication();
app.UseAuthorization();
if (app.Configuration.GetValue("OpenApi:Enabled", false))
{
    app.MapOpenApi("/api/openapi/{documentName}.json");
    app.UseSwaggerUI(options =>
    {
        options.RoutePrefix = "api/swagger";
        options.SwaggerEndpoint("../openapi/v1.json", "OverwatchStatTracker API v1");
    });
}

app.MapControllers();
app.MapGet("/health", () => Results.Ok(new { status = "healthy" }));

app.Run();

public partial class Program { }