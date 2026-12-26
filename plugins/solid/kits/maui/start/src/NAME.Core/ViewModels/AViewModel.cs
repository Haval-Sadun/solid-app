using CommunityToolkit.Mvvm.ComponentModel;
using MyToolkit.Services;

namespace NAME.ViewModels;

/// <summary>Base of every view-model: one place for "busy", errors and clean-up.</summary>
public abstract partial class AViewModel : ObservableObject, IDisposable
{
    private CancellationTokenSource? _leaving = new();

    [ObservableProperty]
    public partial bool IsBusy { get; set; }

    /// <summary>The sentence the user reads; empty = no error.</summary>
    [ObservableProperty]
    public partial string ErrorText { get; set; } = "";

    /// <summary>Ends when the screen is left for good.</summary>
    protected CancellationToken Leaving => _leaving?.Token ?? new CancellationToken(canceled: true);

    /// <summary>The page calls this every time it appears.</summary>
    public virtual Task AppearAsync() => Task.CompletedTask;

    /// <summary>Runs work with <see cref="IsBusy"/>; a failure becomes <paramref name="failedText"/> and a line in the log.</summary>
    protected async Task RunSafeAsync(Func<CancellationToken, Task> work, string failedText, AppLogger? logger = null)
    {
        if (IsBusy)
            return;
        IsBusy = true;
        ErrorText = "";
        try
        {
            await work(Leaving);
        }
        catch (OperationCanceledException) when (Leaving.IsCancellationRequested)
        {
            // The user has left the screen.
        }
        catch (Exception exception)
        {
            logger?.LogException(exception, GetType().Name);
            ErrorText = failedText;
        }
        finally
        {
            IsBusy = false;
        }
    }

    /// <summary>Unsubscribe from everything here, then call the base.</summary>
    protected virtual void Dispose(bool disposing)
    {
        if (!disposing || _leaving is null)
            return;
        _leaving.Cancel();
        _leaving.Dispose();
        _leaving = null;
    }

    public void Dispose()
    {
        Dispose(disposing: true);
        GC.SuppressFinalize(this);
    }
}
