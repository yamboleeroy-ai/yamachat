const assert = require('node:assert/strict');
const fs = require('node:fs');

const source = fs.readFileSync('products/yamasearch/MainWindow.xaml.cs', 'utf8');
for (const assignment of source.matchAll(/\.IsPasswordAutosaveEnabled\s*=\s*([^;]+);/g)) {
  assert.match(assignment[1], /!_isPrivateWindow &&/, 'changing settings must keep password saving disabled in private windows');
}
const start = source.indexOf('public sealed class SettingsStore');
assert.ok(start >= 0, 'SettingsStore must exist');
const store = source.slice(start);

assert.match(store, /private static AppData\? SharedData/,
  'all windows in one process must share one settings model');
assert.match(store, /lock \(Sync\)/,
  'settings load and save must be serialized');
assert.match(store, /SharedData = TryLoad\(_path\);[\s\S]*SharedData \?\?= TryLoad\(BackupPath\)/,
  'a damaged primary settings file must recover from its backup');
assert.match(store, /new FileStream\(temporary, FileMode\.CreateNew/,
  'settings must be written to a temporary file first');
assert.match(store, /File\.Replace\(temporary, _path, preserveBackup \? null : BackupPath/,
  'an existing profile must be replaced atomically with a backup');
assert.doesNotMatch(store, /File\.WriteAllText\(_path/,
  'settings must never be truncated in place');

console.log('YamaSearch shared and atomic settings contracts verified.');
