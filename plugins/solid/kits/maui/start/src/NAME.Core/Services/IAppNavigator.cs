namespace NAME.Services;

/// <summary>What view-models may ask the app to show; <c>AppNavigator</c> in the app does it, tests use a fake. Each pushed page gets one method here, like <c>OpenOrderAsync(int id)</c>.</summary>
public interface IAppNavigator
{
    Task GoBackAsync();

    Task<bool> AskAsync(string title, string text, string yes, string no);
}
