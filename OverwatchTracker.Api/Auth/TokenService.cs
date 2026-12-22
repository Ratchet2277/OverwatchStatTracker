using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using DAL;
using DomainModel;
using Dto;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;

namespace OverwatchTracker.Api.Auth;

public sealed class TokenService(
    TrackerContext context,
    UserManager<User> userManager,
    IOptions<JwtOptions> jwtOptions) : ITokenService
{
    private JwtOptions Options => jwtOptions.Value;

    public async Task<TokenPairDto> IssueAsync(User user, CancellationToken cancellationToken = default)
    {
        var options = Options;
        var now = DateTimeOffset.UtcNow;
        var expiresAt = now.AddMinutes(options.AccessTokenMinutes);
        var claims = new List<Claim>
        {
            new(JwtRegisteredClaimNames.Sub, user.Id),
            new(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
        };

        if (!string.IsNullOrWhiteSpace(user.Email))
        {
            claims.Add(new Claim(JwtRegisteredClaimNames.Email, user.Email));
        }

        var roles = await userManager.GetRolesAsync(user);
        claims.AddRange(roles.Select(role => new Claim("role", role)));

        var jwt = new JwtSecurityToken(
            issuer: options.Issuer,
            claims: claims,
            notBefore: now.UtcDateTime,
            expires: expiresAt.UtcDateTime,
            signingCredentials: new SigningCredentials(GetSigningKey(options.SigningKey), SecurityAlgorithms.HmacSha256));
        var accessToken = new JwtSecurityTokenHandler().WriteToken(jwt);
        var refreshToken = CreateRefreshToken();
        var refreshExpiresAt = now.AddDays(options.RefreshTokenDays);

        context.RefreshTokens.Add(new RefreshToken
        {
            UserId = user.Id,
            TokenHash = HashRefreshToken(refreshToken),
            CreatedAt = now,
            ExpiresAt = refreshExpiresAt
        });
        await context.SaveChangesAsync(cancellationToken);

        return new TokenPairDto(accessToken, refreshToken, expiresAt);
    }

    public async Task<TokenPairDto?> RefreshAsync(
        string refreshToken,
        CancellationToken cancellationToken = default)
    {
        var tokenHash = HashRefreshToken(refreshToken);
        var storedToken = await context.RefreshTokens
            .SingleOrDefaultAsync(token => token.TokenHash == tokenHash, cancellationToken);
        var now = DateTimeOffset.UtcNow;

        if (storedToken is null || storedToken.RevokedAt is not null || storedToken.ExpiresAt <= now)
        {
            return null;
        }

        storedToken.RevokedAt = now;
        var user = await userManager.FindByIdAsync(storedToken.UserId);
        if (user is null)
        {
            await context.SaveChangesAsync(cancellationToken);
            return null;
        }

        return await IssueAsync(user, cancellationToken);
    }

    public async Task<bool> RevokeAsync(string refreshToken, CancellationToken cancellationToken = default)
    {
        var tokenHash = HashRefreshToken(refreshToken);
        var storedToken = await context.RefreshTokens
            .SingleOrDefaultAsync(token => token.TokenHash == tokenHash, cancellationToken);
        if (storedToken is null)
        {
            return false;
        }

        if (storedToken.RevokedAt is null)
        {
            storedToken.RevokedAt = DateTimeOffset.UtcNow;
            await context.SaveChangesAsync(cancellationToken);
        }

        return true;
    }

    private static SymmetricSecurityKey GetSigningKey(string signingKey)
    {
        var keyBytes = Encoding.UTF8.GetBytes(signingKey);
        if (keyBytes.Length < 32)
        {
            throw new InvalidOperationException("Auth:Jwt:SigningKey must contain at least 32 UTF-8 bytes.");
        }

        return new SymmetricSecurityKey(keyBytes);
    }

    private static string CreateRefreshToken()
    {
        return Convert.ToBase64String(RandomNumberGenerator.GetBytes(64))
            .TrimEnd('=')
            .Replace('+', '-')
            .Replace('/', '_');
    }

    private static string HashRefreshToken(string token)
    {
        return Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(token)));
    }
}