namespace DomainModel.Types;

[Flags]
public enum QueueFlags
{
    None = 0,
    Tank = 1,
    Damage = 2,
    Support = 4,
    Open = 8
}