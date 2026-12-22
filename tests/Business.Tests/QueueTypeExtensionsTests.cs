using DomainModel.Types;
using Xunit;

namespace Business.Tests;

public sealed class QueueTypeExtensionsTests
{
    [Fact]
    public void QueueTypes_ConvertToFlagsAndBack()
    {
        QueueType[] queues = [QueueType.Tank, QueueType.Support, QueueType.Open];

        var flags = queues.ToFlags();

        Assert.Equal(QueueFlags.Tank | QueueFlags.Support | QueueFlags.Open, flags);
        Assert.Equal(queues, flags.ToQueueTypes());
    }

    [Fact]
    public void ToFlags_RejectsUnknownQueueValues()
    {
        QueueType[] queues = [QueueType.Tank, (QueueType)99];

        Assert.Throws<System.ComponentModel.DataAnnotations.ValidationException>(() => queues.ToFlags());
    }
}