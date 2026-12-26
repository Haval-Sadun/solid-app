using NAME.ViewModels.Home;

namespace NAME.Views.Home;

[Singleton]
public partial class HomePage : APage
{
    public HomePage(HomeViewModel viewModel)
    {
        InitializeComponent();
        BindingContext = viewModel;
    }

    protected override bool DisposeViewModelOnPop => false;
}
