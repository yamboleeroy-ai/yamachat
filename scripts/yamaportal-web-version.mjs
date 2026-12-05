export function resolveYamaportalWebVersion(feed) {
  if (!feed || !Array.isArray(feed.releases)) {
    throw new Error('Yamaportal release feed is missing or invalid.');
  }

  const candidates = feed.releases
    .filter(release => release?.app === 'yamaportal'
      && Array.isArray(release.platforms)
      && release.platforms.includes('Web / PWA'))
    .sort((a, b) => Date.parse(b.releasedAt) - Date.parse(a.releasedAt));

  const latest = candidates[0];
  if (!latest || !Number.isFinite(Date.parse(latest.releasedAt))
    || typeof latest.version !== 'string'
    || !/^\\d+\\.\\d+\\.\\d+(?:[-+][0-9A-Za-z.-]+)?$/.test(latest.version)) {
    throw new Error('Latest Yamaportal Web/PWA release is missing a valid version.');
  }

  return latest.version;
}
