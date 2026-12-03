using System.IO;
using System.Text.Json;
namespace YamaSearch;

// An account-system preference contains no password or token. Both credential
// targets and profile caches remain separate; switching never signs out the other.
internal static class AccountModeStore
{
    private static string FilePath => Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "YamaSearch", "account-system.json");
    internal static bool Read()
    {
        try
        {
            // Honor every explicit choice and keep a pre-existing legacy session.
            if (File.Exists(FilePath))
                return JsonSerializer.Deserialize<bool>(File.ReadAllText(FilePath));
            var legacy = AccountBackendConfig.Load();
            var hasLegacyState = AccountProfileCache.Read(false) is not null ||
                (legacy.IsConfigured && !string.IsNullOrWhiteSpace(WindowsCredentialStore.Read(AccountService.CredentialTargetFor(legacy))));
            return ChooseDefault(hasLegacyState, AccountBackendConfig.LoadPortal().IsConfigured);
        }
        catch { return false; } // Never silently switch a damaged or unreadable older profile.
    }

    internal static bool ChooseDefault(bool hasLegacyState, bool portalConfigured)
    {
        return !hasLegacyState && portalConfigured;
    }
    internal static void Write(bool portal)
    {
        var directory = Path.GetDirectoryName(FilePath)!;
        Directory.CreateDirectory(directory);
        var temporary = FilePath + $".{Environment.ProcessId}.tmp";
        File.WriteAllText(temporary, JsonSerializer.Serialize(portal));
        File.Move(temporary, FilePath, true);
    }
}
