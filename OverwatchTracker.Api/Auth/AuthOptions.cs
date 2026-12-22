namespace OverwatchTracker.Api.Auth;

public sealed class AuthOptions
{
    public JwtOptions Jwt { get; set; } = new();
    public LocalAuthOptions Local { get; set; } = new();
    public OidcOptions Oidc { get; set; } = new();
    public string[] AllowedRedirectUris { get; set; } = [];
}

public sealed class LocalAuthOptions
{
    public bool Enabled { get; set; } = true;
    public bool AllowRegistration { get; set; }
}

public sealed class OidcOptions
{
    public bool Enabled { get; set; }
    public string Authority { get; set; } = string.Empty;
    public string ClientId { get; set; } = string.Empty;
    public string ClientSecret { get; set; } = string.Empty;
    public string Scopes { get; set; } = "openid profile email";
    public string GroupsClaim { get; set; } = "groups";
    public string AdminGroup { get; set; } = string.Empty;
    public string DisplayName { get; set; } = "OpenID Connect";
}