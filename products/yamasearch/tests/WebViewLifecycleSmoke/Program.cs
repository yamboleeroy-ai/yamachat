using System.Diagnostics;
using System.IO;
using System.Windows;
using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.Wpf;

internal static class Program
{
    [STAThread]
    static int Main(string[] args)
    {
        var profile = Directory.CreateTempSubdirectory("YamaSearch-WebView-");
        var window = new Window { Width = 400, Height = 240, ShowActivated = false, ShowInTaskbar = false, Opacity = 0 };
        var app = new Application();
        var exit = 1;
        window.Loaded += async (_, _) =>
        {
            var views = new List<WebView2>();
            Process browser = null;
            try
            {
                var env = await CoreWebView2Environment.CreateAsync(null, profile.FullName);
                for (int i = 0; i < 20; i++)
                {
                    var view = new WebView2();
                    views.Add(view);
                    window.Content = view;
                    await view.EnsureCoreWebView2Async(env).WaitAsync(TimeSpan.FromSeconds(20));
                    browser ??= Process.GetProcessById((int)view.CoreWebView2.BrowserProcessId);
                    var ready = new TaskCompletionSource<bool>();
                    view.NavigationCompleted += (_, e) => ready.TrySetResult(e.IsSuccess);
                    view.NavigateToString("<input id='draft'>");
                    if (!await ready.Task.WaitAsync(TimeSpan.FromSeconds(10))) throw new Exception("Navigation failed");
                    await view.ExecuteScriptAsync($"document.querySelector('input').value='draft-{i}'");
                    view.CoreWebView2.MemoryUsageTargetLevel = CoreWebView2MemoryUsageTargetLevel.Low;
                }
                for (int i = views.Count - 1; i >= 0; i--)
                {
                    var view = views[i];
                    window.Content = view;
                    view.CoreWebView2.MemoryUsageTargetLevel = CoreWebView2MemoryUsageTargetLevel.Normal;
                    if (await view.ExecuteScriptAsync("document.querySelector('input').value") != $"\"draft-{i}\"")
                        throw new Exception("Draft lost after reactivation");
                }
                Console.WriteLine($"Runtime {env.BrowserVersionString}, 20 WebViews retained 20 drafts.");
                if (args.Contains("--soak"))
                {
                    var duration = Stopwatch.StartNew();
                    int passes = 0;
                    long peakBytes = 0;
                    while (duration.Elapsed < TimeSpan.FromMinutes(3))
                    {
                        var index = passes % views.Count;
                        window.Content = views[index];
                        var draft = await views[index].ExecuteScriptAsync("document.querySelector('input').value");
                        if (draft != $"\"draft-{index}\"") throw new Exception("Draft lost during repeated switches");
                        browser.Refresh();
                        peakBytes = Math.Max(peakBytes, browser.WorkingSet64);
                        passes++;
                        await Task.Delay(50);
                    }
                    Console.WriteLine($"{passes} switches in {duration.Elapsed.TotalSeconds:F0}s. Peak browser-process working set {peakBytes} bytes.");
                }
                exit = 0;
            }
            catch (Exception e) { Console.Error.WriteLine(e); }
            finally
            {
                window.Content = null;
                foreach (var view in views) view.Dispose();
                if (browser != null && !await Task.Run(() => browser.WaitForExit(15000)))
                {
                    Console.Error.WriteLine("Browser process remained after disposal.");
                    exit = 1;
                }
                browser?.Dispose();
                window.Close();
            }
        };
        app.Run(window);
        if (profile.Parent?.FullName == Path.TrimEndingDirectorySeparator(Path.GetTempPath())
            && profile.Name.StartsWith("YamaSearch-WebView-", StringComparison.Ordinal))
            profile.Delete(recursive: true);
        return exit;
    }
}
