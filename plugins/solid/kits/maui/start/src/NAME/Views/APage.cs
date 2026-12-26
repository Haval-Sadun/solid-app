using NAME.ViewModels;

namespace NAME.Views;

/// <summary>Base of every page: tells the view-model when the page appears, and disposes it when the page is left for good.</summary>
public abstract partial class APage : ToolkitPage
{
    /// <summary>The first page of a tab lives as long as the app: it overrides this with false.</summary>
    protected override bool DisposeViewModelOnPop => true;

    protected override async void OnAppearing()
    {
        base.OnAppearing();
        if (BindingContext is AViewModel viewModel)
            await viewModel.AppearAsync();
    }
}
