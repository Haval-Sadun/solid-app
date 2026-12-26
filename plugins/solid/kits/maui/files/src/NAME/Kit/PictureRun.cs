#if WINDOWS && DEBUG
namespace NAME.Kit;

/// <summary>Opens every screen of <c>Pictures.cs</c> as on a small phone, saves its picture and looks for faults. Only started by tool/look.sh. Kit file, replaced by updates.</summary>
public sealed class PictureRun
{
    private const double PhoneWidth = 360, PhoneHeight = 640, SmallestTap = 48;

    private readonly List<(string Name, Func<ContentPage> Open)> _screens = [];

    public static bool IsWanted => Folder is not null;

    private static string? Folder => Environment.GetEnvironmentVariable("SOLID_PICTURES");

    /// <summary><paramref name="name"/>: the one in design/preview.html without light/dark, e.g. s01_empty.</summary>
    public void CheckPage(string name, Func<ContentPage> open) => _screens.Add((name, open));

    public static Window CreateWindow(Action<PictureRun> screens)
    {
        var run = new PictureRun();
        screens(run);
        var window = new Window(new ContentPage()) { Width = PhoneWidth, Height = PhoneHeight };
        window.Dispatcher.DispatchDelayed(TimeSpan.FromSeconds(1), async () => Environment.Exit(await run.TakeAllAsync(window)));
        return window;
    }

    private async Task<int> TakeAllAsync(Window window)
    {
        var faults = new List<string>();
        try
        {
            var wanted = (Environment.GetEnvironmentVariable("SOLID_SCREENS") ?? "").Split(' ', StringSplitOptions.RemoveEmptyEntries);
            Directory.CreateDirectory(Folder!);
            foreach (var (name, open) in _screens.Where(screen => wanted.Length == 0 || wanted.Any(prefix => $"{screen.Name}_".StartsWith($"{prefix}_", StringComparison.OrdinalIgnoreCase))))
            {
                foreach (var look in new[] { AppTheme.Light, AppTheme.Dark })
                {
                    Application.Current!.UserAppTheme = look;
                    var released = await TakeAsync(window, open, $"{name}_{(look == AppTheme.Dark ? "dark" : "light")}", faults);
                    if (look == AppTheme.Light && !await IsReleasedAsync(released))
                        faults.Add($"{name}: the page stays in memory after it was left: something still holds it (an event without unsubscribe?)");
                }
            }
            await File.WriteAllTextAsync(Path.Combine(Folder!, "scale"), DeviceDisplay.MainDisplayInfo.Density.ToString(System.Globalization.CultureInfo.InvariantCulture));
        }
        catch (Exception exception)
        {
            faults.Add(exception.ToString());
        }
        if (faults.Count > 0)
            await File.WriteAllLinesAsync(Path.Combine(Folder!, "faults.txt"), faults.Distinct());
        return faults.Count > 0 ? 1 : 0;
    }

    private static async Task<WeakReference> TakeAsync(Window window, Func<ContentPage> open, string name, List<string> faults)
    {
        var page = open();
        window.Page = page;
        await Task.Delay(400);
        // The window has a frame; the page itself gets the size of the phone.
        for (var i = 0; i < 3 && (Math.Abs(page.Width - PhoneWidth) > 0.5 || Math.Abs(page.Height - PhoneHeight) > 0.5); i++)
        {
            window.Width += PhoneWidth - page.Width;
            window.Height += PhoneHeight - page.Height;
            await Task.Delay(300);
        }
        await Task.Delay(300);
        faults.AddRange(Faults(page).Select(fault => $"{name}: {fault}"));
        if (await page.CaptureAsync() is { } picture)
        {
            await using var file = File.Create(Path.Combine(Folder!, $"{name}.png"));
            await picture.CopyToAsync(file);
        }
        else
            faults.Add($"{name}: no picture");
        window.Page = new ContentPage();
        page.DisconnectHandlers();
        (page.BindingContext as IDisposable)?.Dispose();
        page.BindingContext = null;
        return new WeakReference(page);
    }

    private static async Task<bool> IsReleasedAsync(WeakReference page)
    {
        for (var i = 0; i < 20 && page.IsAlive; i++)
        {
            await Task.Delay(100);
            GC.Collect();
            GC.WaitForPendingFinalizers();
        }
        return !page.IsAlive;
    }

    /// <summary>What a user would trip over on a small phone.</summary>
    private static IEnumerable<string> Faults(ContentPage page)
    {
        foreach (var view in page.GetVisualTreeDescendants().OfType<View>().Where(IsShown))
        {
            var (x, y, scrolls) = Place(view, page);
            var name = view is Label label ? $"\"{label.Text}\"" : view is Button button ? $"\"{button.Text}\"" : view.GetType().Name;
            if (!scrolls && (x < -0.5 || y < -0.5 || x + view.Width > PhoneWidth + 0.5 || y + view.Height > PhoneHeight + 0.5))
                yield return $"{name} sticks out of the screen";
            if ((view is Button or ImageButton || view.GestureRecognizers.OfType<TapGestureRecognizer>().Any()) && (view.Width < SmallestTap || view.Height < SmallestTap))
                yield return $"{name} is too small to tap: {view.Width:0}×{view.Height:0}, at least {SmallestTap}×{SmallestTap}";
            if (view is Label { Text.Length: > 0 } text && text.Measure(text.Width, double.PositiveInfinity).Height > text.Height + 1)
                yield return $"{name} is cut off";
        }
    }

    private static bool IsShown(View view)
    {
        for (Element? element = view; element is VisualElement visual; element = element.Parent)
            if (!visual.IsVisible || visual.Opacity == 0)
                return false;
        return view.Width > 0 && view.Height > 0;
    }

    private static (double X, double Y, bool Scrolls) Place(View view, ContentPage page)
    {
        var (x, y, scrolls) = (0.0, 0.0, false);
        for (Element? element = view; element is VisualElement visual && element != page; element = element.Parent)
        {
            x += visual.X;
            y += visual.Y;
            scrolls |= element.Parent is ScrollView or ItemsView;
        }
        return (x, y, scrolls);
    }
}
#endif
