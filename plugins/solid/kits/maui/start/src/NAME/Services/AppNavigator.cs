namespace NAME.Services;

/// <summary>Opens pages and asks questions for the view-models.</summary>
[Singleton(typeof(IAppNavigator))]
public sealed class AppNavigator(IPopupPresenter popups) : IAppNavigator
{
    public Task GoBackAsync() => Navigator.PopAsync();

    public Task<bool> AskAsync(string title, string text, string yes, string no) => popups.ConfirmAsync(title, text, yes, no);
}
