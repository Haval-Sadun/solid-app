namespace NAME;

public partial class AppShell : Shell
{
    public AppShell() => InitializeComponent();

    protected override void OnNavigated(ShellNavigatedEventArgs args)
    {
        base.OnNavigated(args);
        TransientPageNavigation.ReleasePopped(this); // pages that were left for good, with their view-models
    }
}
