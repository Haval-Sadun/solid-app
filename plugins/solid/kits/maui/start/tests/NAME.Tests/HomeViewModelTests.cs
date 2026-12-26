using NAME.Tests.Kit;
using NAME.ViewModels.Home;

namespace NAME.Tests;

public class HomeViewModelTests
{
    [Fact]
    public Task Memory_HomeViewModel() => LeakCheck.IsReleasedAsync(() => new HomeViewModel());
}
