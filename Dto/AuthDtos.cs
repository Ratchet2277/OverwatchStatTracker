using System.ComponentModel.DataAnnotations;

namespace Dto;

public sealed record AuthConfigDto(
    bool LocalEnabled,
    bool RegistrationEnabled,
    bool OidcEnabled,
    string? OidcDisplayName);

public sealed record RegisterRequest(
    [param: Required, EmailAddress] string Email,
    [param: Required, MinLength(12)] string Password,
    string? DisplayName);

public sealed record LoginRequest(
    [param: Required, EmailAddress] string Email,
    [param: Required] string Password);

public sealed record RefreshRequest(
    [param: Required] string RefreshToken);

public sealed record LogoutRequest(
    [param: Required] string RefreshToken);

public sealed record ExchangeRequest(
    [param: Required] string Code);

public sealed record TokenPairDto(
    string AccessToken,
    string RefreshToken,
    DateTimeOffset ExpiresAt);

public sealed record CurrentUserDto(
    string Id,
    string Email,
    string? DisplayName,
    IReadOnlyList<string> Roles);