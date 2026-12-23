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
using Microsoft.AspNetCore.Hosting.Server;
using Microsoft.AspNetCore.Hosting.Server.Features;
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

var isOpenApiExport = args.Length > 0 && args[0] == "export-openapi";
if (isOpenApiExport && (args.Length != 2 || string.IsNullOrWhiteSpace(args[1])))
{
    Console.Error.WriteLine("Usage: OverwatchTracker.Api export-openapi <output-file>");
    Environment.ExitCode = 2;
    return;
}

var builder = WebApplication.CreateBuilder(isOpenApiExport ? [] : args);
if (isOpenApiExport)
{
    builder.Configuration.AddInMemoryCollection(new Dictionary<string, string?>
    {
        ["Auth:Jwt:SigningKey"] = "openapi-export-only-signing-key-not-for-runtime",
        ["Auth:Local:Enabled"] = "false",
        ["Auth:Oidc:Enabled"] = "false",
        ["Database:AutoMigrate"] = "false",
        ["Database:Seed"] = "false",
        ["OpenApi:Enabled"] = "true"
    });
    builder.WebHost.UseUrls("http://127.0.0.1:0");
}

var jwtOptions = builder.Configuration.GetSection("Auth:Jwt").Get<JwtOptions>() ?? new JwtOptions();
var signingKey = Encoding.UTF8.GetBytes(jwtOptions.SigningKey);
if (signingKey.Length < 32)
{
    throw new InvalidOperationException("Auth:Jwt:SigningKey must contain at least 32 UTF-8 bytes.");
}

if (!isOpenApiExport)
{
    var connectionString = builder.Configuration.GetConnectionString("TrackerDB")
        ?? throw new InvalidOperationException("ConnectionStrings:TrackerDB must be configured.");
    builder.Services.AddDbContext<TrackerContext>(options =>
        options.UseNpgsql(connectionString, postgres => postgres.EnableRetryOnFailure()));
    builder.Services.AddIdentityCore<User>(options => options.SignIn.RequireConfirmedAccount = false)
        .AddRoles<IdentityRole>()
        .AddEntityFrameworkStores<TrackerContext>();
}

var dataProtectionPath = isOpenApiExport
    ? Path.Combine(Path.GetTempPath(), $"overwatch-openapi-export-{Guid.NewGuid():N}")
    : builder.Configuration["DataProtection:KeyRingPath"];
if (!string.IsNullOrWhiteSpace(dataProtectionPath))
{
    builder.Services.AddDataProtection()
        .SetApplicationName(isOpenApiExport ? "OverwatchStatTracker.OpenApiExport" : "OverwatchStatTracker")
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

if (!isOpenApiExport)
{
    await DatabaseInitializer.InitializeAsync(app.Services, app.Configuration);
}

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

if (isOpenApiExport)
{
    try
    {
        await app.StartAsync();
        var address = app.Services.GetRequiredService<IServer>()
            .Features.Get<IServerAddressesFeature>()?.Addresses
            .SingleOrDefault(value => value.StartsWith("http://127.0.0.1:", StringComparison.Ordinal));
        if (address is null)
        {
            throw new InvalidOperationException("The API did not expose its temporary localhost address.");
        }

        using var httpClient = new HttpClient();
        using var response = await httpClient.GetAsync($"{address}/api/openapi/v1.json");
        response.EnsureSuccessStatusCode();

        var outputPath = Path.GetFullPath(args[1]);
        Directory.CreateDirectory(Path.GetDirectoryName(outputPath)!);
        await File.WriteAllTextAsync(outputPath, await response.Content.ReadAsStringAsync());
    }
    finally
    {
        try
        {
            await app.StopAsync();
        }
        finally
        {
            if (!string.IsNullOrWhiteSpace(dataProtectionPath) && Directory.Exists(dataProtectionPath))
            {
                Directory.Delete(dataProtectionPath, recursive: true);
            }
        }
    }

    return;
}

app.Run();

public partial class Program { }