namespace OverwatchTracker.Api.Auth;

public static class AllowedRedirectUriValidator
{
    public static bool IsAllowed(IConfiguration configuration, string? redirectUri)
    {
        if (!TryParse(redirectUri, out var candidate))
        {
            return false;
        }

        var allowedUris = configuration.GetSection("Auth:AllowedRedirectUris").Get<string[]>() ?? [];
        if (allowedUris.Length == 0 && configuration["Auth:AllowedRedirectUris"] is { } configuredUris)
        {
            allowedUris = configuredUris.Split([';', ','], StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        }

        return allowedUris.Any(allowedUri =>
            TryParse(allowedUri, out var allowed) &&
            string.Equals(candidate.Scheme, allowed.Scheme, StringComparison.OrdinalIgnoreCase) &&
            string.Equals(candidate.Host, allowed.Host, StringComparison.OrdinalIgnoreCase) &&
            candidate.Port == allowed.Port &&
            string.Equals(candidate.UserInfo, allowed.UserInfo, StringComparison.Ordinal) &&
            string.Equals(candidate.AbsolutePath, allowed.AbsolutePath, StringComparison.Ordinal) &&
            string.Equals(candidate.Query, allowed.Query, StringComparison.Ordinal));
    }

    private static bool TryParse(string? value, out Uri uri)
    {
        if (!Uri.TryCreate(value, UriKind.Absolute, out uri!))
        {
            return false;
        }

        return string.IsNullOrEmpty(uri.Fragment) && string.IsNullOrEmpty(uri.UserInfo);
    }
}