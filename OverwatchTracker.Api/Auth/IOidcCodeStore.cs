namespace OverwatchTracker.Api.Auth;

public interface IOidcCodeStore
{
    void Store(string code, string userId);

    bool TryConsume(string code, out string? userId);
}