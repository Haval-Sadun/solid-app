#if WINDOWS && DEBUG
using NAME.Kit;

namespace NAME;

/// <summary>Every drawn state of design/preview.html, with made-up data: tool/look.sh takes the pictures. The name is the one in the preview, without light/dark.</summary>
public static class Pictures
{
    public static void Screens(PictureRun run)
    {
        run.CheckPage("s01", () => new Views.Home.HomePage(new ViewModels.Home.HomeViewModel()));
    }
}
#endif
