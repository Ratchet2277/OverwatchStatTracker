using System.IdentityModel.Tokens.Jwt;
using System.Text;
using System.Text.Json.Serialization;
using Business;
using Business.Contracts;
using Business.WinRate;
using DAL;
using DAL.Seed;
using DomainModel;
using Dto;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using OverwatchTracker.Api.Auth;
using OverwatchTracker.Api.Infrastructure;
using Repository;
using Repository.Contracts;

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
builder.Services.AddOpenApi();
builder.Services.AddProblemDetails();
builder.Services.AddExceptionHandler<ApiExceptionHandler>();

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

var app = builder.Build();

await DatabaseInitializer.InitializeAsync(app.Services, app.Configuration);

app.UseExceptionHandler();
app.UseAuthentication();
app.UseAuthorization();
app.MapOpenApi();
app.MapControllers();
app.MapGet("/health", () => Results.Ok(new { status = "healthy" }));

app.Run();

public partial class Program { }