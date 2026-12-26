namespace NAME;

public partial class App : Application
{
    public App() => InitializeComponent();

    protected override Window CreateWindow(IActivationState? activationState)
    {
#if WINDOWS && DEBUG
        if (Kit.PictureRun.IsWanted)
            return Kit.PictureRun.CreateWindow(Pictures.Screens);
#endif
        return new Window(new AppShell());
    }
}
