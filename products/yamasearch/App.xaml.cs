using System.Windows;

namespace YamaSearch;

public partial class App : Application
{
    public static AccountService Accounts { get; } = new();

    private void Application_Startup(object sender, StartupEventArgs e)
    {
        // Closing the original window must not terminate other browser windows.
        ShutdownMode = ShutdownMode.OnLastWindowClose;
        if (e.Args.Contains("--portal-account-test", StringComparer.Ordinal))
        {
            var accountTest = new AccountWindow(new AccountService(usePortalAccount: true), new SettingsStore(), false);
            MainWindow = accountTest;
            accountTest.Show();
            return;
        }
        WindowsToastService.TryInitialize();
        string? startupUrl = null;
        string? siteAppId = null;
        string? manageAppId = null;
        var appMode = false;
        var privateWindow = false;

        foreach (var argument in e.Args)
        {
            if (argument.StartsWith("--app-id=", StringComparison.OrdinalIgnoreCase))
            {
                siteAppId = argument[9..].Trim().Trim('"');
                appMode = true;
            }
            else if (argument.StartsWith("--manage-app=", StringComparison.OrdinalIgnoreCase))
            {
                manageAppId = argument[13..].Trim().Trim('"');
            }
            else if (argument.StartsWith("--app=", StringComparison.OrdinalIgnoreCase))
            {
                startupUrl = argument[6..].Trim().Trim('"');
                appMode = true;
            }
            else if (argument.StartsWith("--url=", StringComparison.OrdinalIgnoreCase))
            {
                startupUrl = argument[6..].Trim().Trim('"');
            }
            else if (string.Equals(argument, "--private", StringComparison.OrdinalIgnoreCase))
            {
                privateWindow = true;
            }
        }

        startupUrl ??= WindowsToastService.TakePendingStartupUrl();

        if (!string.IsNullOrWhiteSpace(siteAppId))
        {
            var settings = new SettingsStore();
            var app = settings.Data.InstalledApps.FirstOrDefault(x => x.Id == siteAppId);
            if (app != null)
            {
                startupUrl = app.Url;
            }
            else
            {
                siteAppId = null;
                appMode = false;
            }
        }

        if (!privateWindow && !appMode)
            _ = InitializeAccountServiceAsync();

        var sessions = new List<WindowSession>();
        if (!privateWindow && !appMode && string.IsNullOrWhiteSpace(startupUrl) && string.IsNullOrWhiteSpace(manageAppId))
        {
            var data = new SettingsStore().Data;
            if (data.RestorePreviousSession)
            {
                sessions.AddRange((data.LastSessionWindows ?? []).Where(s => s?.Tabs?.Count > 0));
                if (sessions.Count == 0 && data.LastSessionTabs?.Count > 0)
                    sessions.Add(new(data.LastSessionTabs, data.LastSessionActiveIndex, data.LastSessionPinnedCount));
            }
        }
        var window = new MainWindow(startupUrl, appMode, siteAppId, manageAppId, privateWindow, startupSession: sessions.FirstOrDefault());
        MainWindow = window;
        window.Show();
        foreach (var session in sessions.Skip(1))
            new MainWindow(startupSession: session) { ShowActivated = false }.Show();
    }

    private static async Task InitializeAccountServiceAsync()
    {
        try { await Accounts.InitializeAsync(); }
        catch
        {
            // Account setup is optional. Browser startup must never be blocked by
            // a missing backend, unavailable network, or damaged local credential.
        }
    }
}
