using System.Resources;
using MyToolkit.Hosting;

namespace NAME;

public static class MauiProgram
{
    public static MauiApp CreateMauiApp()
    {
        var builder = MauiApp.CreateBuilder();
        builder.UseMauiApp<App>().ConfigureFonts(fonts =>
        {
            foreach (var weight in new[] { "Regular", "Medium", "Bold", "Black" })
                fonts.AddFont($"Roboto-{weight}.ttf", $"Roboto{weight}");
        });
        builder.UseMyToolkit(options =>
        {
            options.AppName = "APP_TITLE";
            options.Strings = new ResourceManager("NAME.Localization.AppStrings", typeof(MauiProgram).Assembly);
            options.ServiceAssemblies.Add(typeof(MauiProgram).Assembly);
            options.ServiceAssemblies.Add(typeof(ViewModels.AViewModel).Assembly);
            options.Popups = new PopupPalette { Background = "SurfaceContainer", Text = "OnSurface", Accent = "Primary" };
        });
        return builder.Build();
    }
}
