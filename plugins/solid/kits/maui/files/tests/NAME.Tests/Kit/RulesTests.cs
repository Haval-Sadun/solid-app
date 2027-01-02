using System.Text.RegularExpressions;
using System.Xml.Linq;

namespace NAME.Tests.Kit;

/// <summary>The project rules a machine can check; exceptions go into ProjectRules.cs. Each rule is also shown a bad example, so it can never pass by accident. Kit file, replaced by updates.</summary>
public partial class RulesTests
{
    private static readonly string Root = FindRoot();

    [Theory]
    [InlineData("_store.Changed += OnChanged;", 1)]
    [InlineData("_store.Changed += (_, _) => Load();", 1)]
    [InlineData("_store.Changed += async (_, _) => await LoadAsync();", 1)]
    [InlineData("Loaded += OnLoaded;", 1)]
    [InlineData("_store.Changed += Refresh;\nprivate void Refresh(object? sender, EventArgs e) { }", 1)]
    [InlineData("_page.Loaded += Page_Loaded;", 1)]
    [InlineData("_timer.Tick += new EventHandler(OnTick);", 1)]
    [InlineData("_store.Changed += OnChanged;\n_store.Changed -= OnChanged;", 0)]
    [InlineData("_timer.Tick += new EventHandler(OnTick);\n_timer.Tick -= OnTick;", 0)]
    [InlineData("Count += step;\ntext += \"a\";\nTotal += item.Price;\nTotal += Price;\nTotal += _one;", 0)]
    public void Rule_EveryEventIsUnsubscribed(string source, int faults) => Assert.Equal(faults, EventErrors(source).Count());

    [Fact]
    public void Rule_EveryEventIsUnsubscribed_InTheProject() => Assert.Empty(Check("events", "*.cs", EventErrors));

    /// <summary>A handler needs a name, else nobody can take it away again.</summary>
    private static IEnumerable<string> EventErrors(string source)
    {
        foreach (Match match in Subscription().Matches(source))
        {
            var (target, handler) = (match.Groups["event"].Value, match.Groups["name"].Value);
            if (!match.Groups["name"].Success)
                yield return $"give the handler a name and unsubscribe: {match.Value.Trim()}";
            else if (!match.Value.Contains("new ", StringComparison.Ordinal) && !Regex.IsMatch(handler, @"^(On|Handle)[A-Z]|^[A-Za-z]\w*_[A-Z]") && !Regex.IsMatch(source, $@"\b(void|Task|ValueTask)\s+{handler}\s*\("))
                continue; // a number or text that is added
            else if (!Regex.IsMatch(source, $@"{Regex.Escape(target)}\s*-=\s*(new\s+[\w.<>?, ]+\(\s*)?(this\.)?{handler}\b"))
                yield return $"no \"{target} -= {handler}\"";
        }
    }

    [GeneratedRegex(@"(?<![\w.])(?<event>[\w.?!]*\b[A-Z]\w*)\s*\+=\s*(?<handler>(?:this\.)?(?<name>[A-Za-z_]\w*)(?=\s*;)|new\s+[\w.<>?, ]+\(\s*(?:this\.)?(?<name>\w+)\s*\)|(?:async\s*)?\([^)]*\)\s*=>|(?:async\s+)?\w+\s*=>|delegate\b)")]
    private static partial Regex Subscription();

    [Fact]
    public void Rule_EveryViewModelHasAMemoryTest()
    {
        var tests = string.Join("\n", Files("tests", "*.cs").Select(File.ReadAllText));
        var missing = Files("src", "*ViewModel.cs").Select(path => Path.GetFileNameWithoutExtension(path)).Where(name => name != "AViewModel" && !Regex.IsMatch(tests, $@"LeakCheck\.IsReleasedAsync\([^;]*\bnew {name}\("));
        Assert.Empty(missing);
    }

    [Theory]
    [InlineData("""<Label TextColor="#FF0000" />""", 1)]
    [InlineData("""<Label FontSize="14" />""", 1)]
    [InlineData("""<Grid Padding="16,0" ColumnSpacing="8" />""", 2)]
    [InlineData("""<Label TextColor="Red" />""", 1)]
    [InlineData("""<Grid RowDefinitions="Auto,*" Margin="0" Grid.Row="1" MaxLines="2" FontSize="{StaticResource textBody}" />""", 0)]
    public void Rule_StylesLiveInTheTheme(string source, int faults) => Assert.Equal(faults, StyleErrors(source).Count());

    [Fact]
    public void Rule_StylesLiveInTheTheme_InTheProject()
    {
        Assert.Empty(Check("styles", "*.xaml", source => source.Contains("The colours and sizes of DESIGN.md", StringComparison.Ordinal) ? ThemeErrors(source) : StyleErrors(source)));
        Assert.Empty(Check("styles", "*.cs", CodeStyleErrors));
    }

    private static IEnumerable<string> StyleErrors(string source) => Style().Matches(source).Select(match => $"use Theme.xaml: {match.Value}");

    [GeneratedRegex("""\b[\w.]*Color="(?!\{|Transparent")[^"]+"|\b(FontSize|Margin|Padding|\w*Spacing|CornerRadius|(Minimum|Maximum)?(Width|Height)Request|StrokeThickness|BorderWidth|CharacterSpacing|LineHeight|StrokeShape)="(?=[^"{]*[1-9])[^"{]*"|Property="(\w*Color|FontSize|Margin|Padding|\w*Spacing|CornerRadius|\w*(Width|Height)Request|StrokeThickness|BorderWidth)" Value="(?!\{|0"|Transparent")[^"]*"|(Row|Column)Definitions="[^"]*\b[1-9]\d*(?![\d*])[^"]*"|\sColor="#[^"]*" """)]
    private static partial Regex Style();

    private static IEnumerable<string> CodeStyleErrors(string source) => Regex.Matches(source, @"\bColors\.(?!Transparent)\w+|Color\.From\w+\(|\b(FontSize|CornerRadius|\w+Request) = [1-9]").Select(match => $"use Theme.xaml: {match.Value}");

    /// <summary>Margins and corners in the theme are put together from its named sizes only.</summary>
    private static IEnumerable<string> ThemeErrors(string source)
    {
        var sizes = Regex.Matches(source, @"<x:Double [^>]*>(-?[\d.]+)<").Select(match => match.Groups[1].Value).Append("0").ToHashSet();
        return Regex.Matches(source, @"<(Thickness|CornerRadius|GridLength) [^>]*>([^<]+)<").SelectMany(match => match.Groups[2].Value.Split(',').Select(number => number.Trim()).Where(number => !sizes.Contains(number)).Select(number => $"{number} is no size of DESIGN.md: {match.Value}"));
    }

    [Fact]
    public void Rule_EveryPageHasCompiledBindings()
    {
        Assert.Single(BindingErrors("""<ContentPage x:Class="A.B"><DataTemplate x:DataType="vm:C" /></ContentPage>"""));
        Assert.Single(BindingErrors("""<ContentPage x:Class="A.B" x:DataType="vm:C"><DataTemplate><Label /></DataTemplate></ContentPage>"""));
        Assert.Single(BindingErrors("""<Page x:Class="A.B" x:DataType="vm:C"><DataTemplate x:DataType="vm:C"><Button Command="{Binding X, Source={RelativeSource AncestorType={x:Type vm:D}}}" /></DataTemplate></Page>"""));
        Assert.Empty(Check("bindings", "*.xaml", BindingErrors, "Views"));
    }

    private static IEnumerable<string> BindingErrors(string source)
    {
        if (!source.Contains("x:Class=", StringComparison.Ordinal))
            yield break;
        if (!Regex.Match(source, @"<(?![?!])[^>]*>").Value.Contains("x:DataType=", StringComparison.Ordinal))
            yield return "the page needs x:DataType";
        foreach (Match match in Regex.Matches(source, @"<DataTemplate(?![^>]*x:DataType)[^>]*>"))
            yield return $"needs x:DataType: {match.Value}";
        if (source.Contains("RelativeSource AncestorType", StringComparison.Ordinal))
            yield return "RelativeSource AncestorType is slow: give the row its own command";
    }

    [Theory]
    [InlineData("<ScrollView><Grid><CollectionView /></Grid></ScrollView>", 1)]
    [InlineData("<VerticalStackLayout><Label /><CollectionView /></VerticalStackLayout>", 1)]
    [InlineData("<Grid><CollectionView><CollectionView.Header><VerticalStackLayout /></CollectionView.Header></CollectionView></Grid>", 0)]
    [InlineData("""<ScrollView><CollectionView HeightRequest="{StaticResource rowHeight}" /></ScrollView>""", 0)]
    public void Rule_ListsHaveAFixedPlace(string source, int faults) => Assert.Equal(faults, ListErrors(source).Count());

    [Fact]
    public void Rule_ListsHaveAFixedPlace_InTheProject() => Assert.Empty(Check("lists", "*.xaml", ListErrors, "Views"));

    /// <summary>Without a limited height a list builds all its rows at once.</summary>
    private static IEnumerable<string> ListErrors(string source) =>
        from list in XDocument.Parse(source).Descendants()
        where list.Name.LocalName == "CollectionView" && list.Attribute("HeightRequest") is null
        let parent = list.Ancestors().FirstOrDefault(element => element.Name.LocalName is "ScrollView" or "StackLayout" or "VerticalStackLayout")
        where parent is not null
        select $"CollectionView inside {parent.Name.LocalName}: put it into a * row of a Grid";

    [Fact]
    public void Rule_LayersAndNames()
    {
        Assert.Empty(Files("src/NAME.Core", "*.cs").Where(path => Regex.IsMatch(File.ReadAllText(path), @"\busing Microsoft\.Maui|Application\.Current|Shell\.Current")).ToList());
        // Views talk to view-models, never to a service.
        Assert.Empty(Files("src/NAME/Views", "*.xaml.cs").Where(path => Regex.IsMatch(File.ReadAllText(path), @"\b\w+(Service|Store|Repository|Client)\b")).Select(path => $"{path} uses a service"));
        Assert.Empty(Files("src/NAME/Views", "*Page.xaml").Where(path => !Files("src/NAME.Core/ViewModels", $"{Path.GetFileNameWithoutExtension(path)[..^4]}ViewModel.cs").Any()).Select(path => $"{path} has no view-model of the same name"));
        Assert.Empty(Files("src", "*.cs").Where(path => File.ReadAllText(path).Contains("Shell.Current.GoToAsync", StringComparison.Ordinal)).Select(path => $"{path}: use MyToolkit's Navigator"));
    }

    private static IEnumerable<string> Check(string rule, string pattern, Func<string, IEnumerable<string>> errors, string folder = "") =>
        from path in Files($"src/NAME/{folder}", pattern).Concat(folder.Length == 0 ? Files("src/NAME.Core", pattern) : [])
        where !path.Contains("/Kit/", StringComparison.Ordinal) && !path.Contains("/Platforms/", StringComparison.Ordinal) && !ProjectRules.Accepted.ContainsKey($"{rule} {path}")
        from error in errors(File.ReadAllText(Path.Combine(Root, path)))
        select $"{path}: {error}";

    private static IEnumerable<string> Files(string folder, string pattern)
    {
        var start = Path.Combine(Root, folder);
        if (!Directory.Exists(start))
            return [];
        Environment.CurrentDirectory = Root;
        return Directory.EnumerateFiles(start, pattern, SearchOption.AllDirectories).Select(path => Path.GetRelativePath(Root, path).Replace('\\', '/')).Where(path => !Regex.IsMatch(path, "(^|/)(bin|obj)/"));
    }

    private static string FindRoot()
    {
        var folder = new DirectoryInfo(AppContext.BaseDirectory);
        while (!File.Exists(Path.Combine(folder!.FullName, "kit.sh")))
            folder = folder.Parent;
        return folder.FullName;
    }
}
