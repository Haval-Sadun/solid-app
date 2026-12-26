using System.Runtime.CompilerServices;

namespace NAME.Tests.Kit;

/// <summary>Proves that nothing holds an object after it was disposed, for example an event it forgot to unsubscribe from. Kit file, replaced by updates.</summary>
public static class LeakCheck
{
    /// <summary><paramref name="open"/> creates a view-model with services that live on (keep them in a variable outside). <paramref name="use"/> does what a user does.</summary>
    public static async Task IsReleasedAsync<T>(Func<T> open, Func<T, Task>? use = null) where T : class, IDisposable
    {
        var left = await OpenAndLeaveAsync(open, use);
        for (var i = 0; i < 10 && left.IsAlive; i++)
        {
            await Task.Delay(20);
            GC.Collect();
            GC.WaitForPendingFinalizers();
        }
        Assert.False(left.IsAlive, $"{typeof(T).Name} stays in memory after Dispose: an event, timer or messenger still holds it.");
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static async Task<WeakReference> OpenAndLeaveAsync<T>(Func<T> open, Func<T, Task>? use) where T : class, IDisposable
    {
        var opened = open();
        if (use is not null)
            await use(opened);
        opened.Dispose();
        return new WeakReference(opened);
    }
}
