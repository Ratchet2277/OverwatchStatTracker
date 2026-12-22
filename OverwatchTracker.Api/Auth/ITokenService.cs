using Dto;
using DomainModel;

namespace OverwatchTracker.Api.Auth;

public interface ITokenService
{
    Task<TokenPairDto> IssueAsync(User user, CancellationToken cancellationToken = default);

    Task<TokenPairDto?> RefreshAsync(string refreshToken, CancellationToken cancellationToken = default);

    Task<bool> RevokeAsync(string refreshToken, CancellationToken cancellationToken = default);
}