using Business.Contracts;

namespace Business;

public abstract class BaseBusiness(ICurrentUser currentUser)
{
    protected string CurrentUserId => currentUser.Id
        ?? throw new UnauthorizedAccessException("An authenticated user is required for this operation.");
}