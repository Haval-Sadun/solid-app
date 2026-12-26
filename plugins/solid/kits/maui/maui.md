# How this app is built

> Part of the starter kit; `/solid:update` replaces this file, so project decisions belong in `PLAN.md`.
> **This file wins** over every other skill, plugin or website for structure and naming. All paths and commands are inside `app/`; `NAME` = the project's name.

## Base
- .NET 11, .NET MAUI: `net11.0-android`, `net11.0-ios` (on a Mac), `net11.0-windows10.0.19041.0` (also draws the pictures). C# with nullable; a warning is an error.
- MVVM with CommunityToolkit.Mvvm (`[ObservableProperty]` on partial properties, `[RelayCommand]`), Shell navigation.
- **Haval.MyToolkit** (nuget.org, its guide is `docs/mytoolkit.md`): `ToolkitPage`, `Navigator`, `IPopupPresenter`, `ErrorHandler`, `AppLogger`, `[Singleton]`/`[Transient]`, `{tk:Localize Key}`. Look there
  before writing anything generic. It needs `Microsoft.Maui.Controls` in the version it was built with.
- Every other package needs a `D..` row in `PLAN.md` (the check sees it). Only nuget.org is used (`nuget.config`).

## Structure
```
src/NAME.Core/         plain net11.0, no MAUI type: testable on every computer
  Models/              records, enums
  Services/            one per domain, storage and server calls; interfaces for what the app must supply (IAppNavigator)
  ViewModels/<Area>/   one per page: XxxViewModel : AViewModel
src/NAME/              what needs MAUI
  Views/<Area>/        XxxPage.xaml : APage, one per screen; Controls/ = parts of DESIGN.md section 4
  Services/            adapters: MyToolkit's Navigator and popups behind the Core interfaces, sensors, files
  Resources/Styles/    Theme.xaml = the values of DESIGN.md, Styles.xaml = its parts
  Pictures.cs          every drawn state with made-up data
tests/NAME.Tests/      mirrors Core; Kit/ belongs to the kit
```
`Views` → `ViewModels` → `Services` → `Models`, never upwards. Pages contain no logic; code-behind only for what XAML cannot do.

**Open a page:** a method in `IAppNavigator` (Core) and in `AppNavigator` (app). The value goes to the view-model before the page is shown; the page takes its view-model in the constructor.
```csharp
public Task OpenOrderAsync(int id)      // AppNavigator(IServiceProvider services, IPopupPresenter popups)
{
    var page = TransientPageNavigation.Create<OrderPage, OrderViewModel>(services);
    ((OrderViewModel)page.BindingContext).OrderId = id;
    return TransientPageNavigation.PushAsync(page);
}
```
Every way to another screen goes through `Navigator` or `TransientPageNavigation`, every dialog, sheet and form through `IPopupPresenter`; never build a popup of your own.
Back: `Navigator.PopAsync()`. A question: `popups.ConfirmAsync(title, text, yes, no)`, true = yes. `AppShell.OnNavigated` calls `TransientPageNavigation.ReleasePopped(this)`.
Texts in a view-model: `Localizer.Get("Key")`, with values `Localizer.Format("Key", value)`.

## Memory: the first rule of this kit
- Every `+=` on an event has a named handler and its `-=` in `Dispose` (or `OnDisappearing`); never a lambda. The check blocks it.
- Between view-models: `WeakReferenceMessenger`, not events.
- `CancellationTokenSource`, timers, streams, database connections: a field, disposed in `Dispose(bool)` (CA1001, CA2000 and CA2213 are errors). Work that must stop when the screen is left takes `Leaving`.
- Pushed pages and their view-models are `[Transient]`; `APage` disposes the view-model when the page is left. The first page of a tab and its view-model are `[Singleton]`, `DisposeViewModelOnPop => false`.
- **Every view-model has a memory test:** `LeakCheck.IsReleasedAsync(() => new XxxViewModel(store), viewModel => viewModel.AppearAsync())`, with the services in variables outside, because they live on. The check asks for it.
- `sh tool/look.sh` also reports a page that stays in memory after it was left.

## Speed
- `x:DataType` on every page and `DataTemplate`; no `RelativeSource AncestorType` (checked).
- A `CollectionView` sits in a `*` row of a `Grid`, never in a `StackLayout` or `ScrollView`: there it builds every row at once (checked); rows of one height: `ItemSizingStrategy="MeasureFirstItem"`; more than 50 items: load in parts (`RemainingItemsThreshold`).
- One `Grid` instead of nested stacks. Resources that only one page uses stand in that page's `Resources`, with values from `Theme.xaml`, not in the app-wide files.
- Pictures from the internet never go straight into `Image.Source`: MyToolkit's `ImageDiskCache` with `ImageShrinker` and `CachedImageConverter` loads them once and in the size in which they are shown.
- `ConfigureAwait(false)` on every `await` in `Services/` of Core (checked). Work that keeps the processor busy (large JSON, files, native calls) in `Task.Run`, never on the way to the first screen; expensive singletons `Lazy<T>`.

## Look
- `Theme.xaml`: `<Color x:Key="PrimaryLight">#1565C0</Color>` and `PrimaryDark` (the same value without a dark mode), sizes with exactly the name of DESIGN.md: `<x:Double x:Key="radiusCard">16</x:Double>`. Margins and corners
  are put together from these values: `<Thickness x:Key="pagePadding">16,0</Thickness>`.
- MyToolkit's names for its dialogs: `Primary, OnPrimary, PrimaryContainer, OnPrimaryContainer, SecondaryContainer, OnSecondaryContainer, Surface, SurfaceContainer, SurfaceContainerHigh, OnSurface, OnSurfaceVariant,
  Outline, OutlineVariant, Error`. Set all that a dialog shows to colours of the design, else it is blue.
- Everywhere else `{StaticResource …}` and `{AppThemeBinding …}`; no colour, no number in a page (checked).
- `FontFamily`: `RobotoRegular`, `RobotoMedium`, `RobotoBold`, `RobotoBlack` (from `design/fonts/`); another font of the design: its file there and a line in `MauiProgram`. Icons: a `Label` or `FontImageSource` with
  `MaterialIcons`. `Button` and `Entry` bring their own heights and borders: set them in `Styles.xaml` so that they are those of the design.

## Data
- On the phone: a `D..` row (`Preferences` for settings; SQLite for lists). Changes of the table shape are numbered steps that never delete data.
- Server: one service per area, `HttpClient` from `ResilientHttp.Create()`. An answer with an `error_code` becomes a sentence from the spec. Keys inside an app can be read by anybody; real secrets stay on the server.
- Login tokens: `SecureStorage`. Never log personal data, full addresses or tokens.

## Testing
- xUnit in `tests/NAME.Tests`: one test per acceptance row, on the view-model with hand-written fakes, named `F02_Row3_…`.
- Time comes in as `TimeProvider`, never `DateTime.Now` inside logic.
- Every page and every drawn state stands in `Pictures.cs`: `run.CheckPage("s01_empty", () => new HomePage(new HomeViewModel(emptyStore)));` with the name of the preview without light/dark.
  `sh tool/look.sh` opens them in the Windows version of the app, 360×640, saves the pictures and reports texts that are cut off, parts outside the screen, small buttons and pages that stay in memory.
- **What these pictures cannot show:** Android's and iOS's own controls (switch, date picker, entry), keyboard, status bar, gestures. One line per screen in PLAN.md "Manual checks": compare on the phone. On a Mac or Linux
  there are no pictures: every screen is compared by hand, and the report says so.
- An accepted exception is a `D..` row plus a line in `ProjectRules.cs`.

## Commands
```bash
dotnet build src/NAME -f net11.0-android -t:Run           # try it on the connected phone
dotnet build src/NAME -f net11.0-android                  # after a new package or platform files: must work too (slow the first time)
dotnet build src/NAME -f net11.0-windows10.0.19041.0 -t:Run   # try it on Windows
```
Icon: the drawing of `design/icon.html` as `Resources/AppIcon/appicon.svg` (ground) and `appiconfg.svg` (sign), its ground colour also in `Color="…"` of the project file.
