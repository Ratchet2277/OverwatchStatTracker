using Microsoft.Extensions.Caching.Memory;

namespace OverwatchTracker.Api.Auth;

public sealed class OidcCodeStore(IMemoryCache cache) : IOidcCodeStore
{
    private readonly object _sync = new();

    public void Store(string code, string userId)
    {
        cache.Set(code, userId, TimeSpan.FromSeconds(60));
    }

    public bool TryConsume(string code, out string? userId)
    {
        lock (_sync)
        {
            if (!cache.TryGetValue(code, out userId))
            {
                return false;
            }

            cache.Remove(code);
            return true;
        }
    }
}