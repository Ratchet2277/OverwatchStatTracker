using System.ComponentModel.DataAnnotations;

namespace DomainModel.Types;

public static class QueueTypeExtensions
{
    public static QueueFlags ToFlag(this QueueType queue) => queue switch
    {
        QueueType.Tank => QueueFlags.Tank,
        QueueType.Damage => QueueFlags.Damage,
        QueueType.Support => QueueFlags.Support,
        QueueType.Open => QueueFlags.Open,
        _ => throw new ValidationException($"Unknown queue type: {queue}.")
    };

    public static QueueFlags ToFlags(this IEnumerable<QueueType> queues) =>
        queues.Aggregate(QueueFlags.None, (flags, queue) => flags | queue.ToFlag());

    public static IReadOnlyList<QueueType> ToQueueTypes(this QueueFlags flags) =>
        Enum.GetValues<QueueType>()
            .Where(queue => (flags & queue.ToFlag()) != 0)
            .ToArray();
}