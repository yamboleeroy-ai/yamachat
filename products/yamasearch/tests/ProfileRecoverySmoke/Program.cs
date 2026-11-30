using System.Text.Json;
using YamaSearch;

var directory = Directory.CreateTempSubdirectory("YamaSearch-Recovery-");
var path = Path.Combine(directory.FullName, "settings.json");
var backup = path + ".bak";
var rules = new HashSet<string>(StringComparer.OrdinalIgnoreCase) { "example.test", "tracker.test", "ad.test" };
string[] hosts = ["example.test", "sub.EXAMPLE.TEST", "notexample.test", "example.test.invalid", "ad.test", "ordinary.test"];
bool Baseline(string host) => rules.Any(rule => host.Equals(rule, StringComparison.OrdinalIgnoreCase)
    || host.EndsWith("." + rule, StringComparison.OrdinalIgnoreCase));
bool Current(string host) => MainWindow.HostMatchesAny(host, rules);
long Measure(Func<string, bool> match)
{
    var initial = GC.GetAllocatedBytesForCurrentThread();
    var hits = 0;
    for (int n = 0; n < 60000; n++) if (match(hosts[n % hosts.Length])) hits++;
    if (hits != 30000) throw new Exception("Unexpected domain match count");
    return GC.GetAllocatedBytesForCurrentThread() - initial;
}
foreach (var host in hosts) if (Baseline(host) != Current(host)) throw new Exception("Domain matching changed");
Console.WriteLine($"60,000 domain checks: previous {Measure(Baseline)} allocated bytes, current {Measure(Current)}.");
try
{
    File.WriteAllText(path, "{");
    File.WriteAllText(backup, """{"Bookmarks":["https://example.test/"]}""");
    var original = File.ReadAllText(backup);
    var store = new SettingsStore(path);
    if (store.Data.Bookmarks.Single() != "https://example.test/") throw new Exception("Bookmark recovery failed");
    store.Save();
    if (File.ReadAllText(backup) != original) throw new Exception("Recovery destroyed backup");
    for (int n = 0; n < 2000; n++)
        store.Data.History.Add(new HistoryEntry { Url = $"https://example.test/{n}", Title = $"Page {n}" });
    for (int n = 0; n < 100; n++)
    {
        store.Save();
        if (JsonSerializer.Deserialize<AppData>(File.ReadAllBytes(path))?.History.Count != 2000)
            throw new Exception("History round trip failed");
    }
    var oldSize = JsonSerializer.SerializeToUtf8Bytes(store.Data, new JsonSerializerOptions { WriteIndented = true }).Length;
    Console.WriteLine($"Recovery and 100 save/read cycles passed. Previous format {oldSize} bytes, current {new FileInfo(path).Length} bytes.");
    var package = new byte[120000];
    var uri = new Uri("https://updates.yamachat.eu/yamasearch/YamaSearch-Portable-latest.zip");
    var target = Path.Combine(directory.FullName, "YamaSearch-Portable-1.0.0.zip");
    var digest = Convert.ToHexString(System.Security.Cryptography.SHA256.HashData(package));
    using var client = new HttpClient(new FixtureHandler(package, digest + "  " + Path.GetFileName(target)));
    try
    {
        await MainWindow.DownloadUpdateFileAsync(client, uri, target);
        package[0] = 1;
        try
        {
            await MainWindow.DownloadUpdateFileAsync(client, uri, target);
            throw new Exception("Modified update was accepted");
        }
        catch (InvalidDataException) { }
        if (File.ReadAllBytes(target)[0] != 0 || Directory.GetFiles(directory.FullName, "*.partial").Length != 0)
            throw new Exception("Failed update damaged existing package");
        Console.WriteLine("Verified valid and corrupted update handling.");
    }
    finally { File.Delete(target); }
}
finally
{
    File.Delete(path);
    File.Delete(backup);
    directory.Delete();
}

sealed class FixtureHandler(byte[] bytes, string checksums) : HttpMessageHandler
{
    protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken token)
        => Task.FromResult(new HttpResponseMessage(System.Net.HttpStatusCode.OK) {
            Content = request.RequestUri!.AbsolutePath.EndsWith("/SHA256SUMS.txt")
                ? new StringContent(checksums) : new ByteArrayContent(bytes)
        });
}
