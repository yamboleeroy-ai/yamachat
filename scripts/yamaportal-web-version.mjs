function parseVersion(value) {
  const match = /^(\\d+)\\.(\\d+)\\.(\\d+)(?:-([0-9A-Za-z.-]+))?(?:\\+([0-9A-Za-z.-]+))?$/.exec(value);
  if (!match) return null;
  return {major:Number(match[1]), minor:Number(match[2]), patch:Number(match[3]), prerelease:match[4] || null};
}

function compareVersions(left, right) {
  const a = parseVersion(left);
  const b = parseVersion(right);
  if (!a || !b) return a ? 1 : b ? -1 : 0;
  for (const key of ['major','minor','patch']) {
    if (a[key] !== b[key]) return a[key] - b[key];
  }
  if (a.prerelease === b.prerelease) return 0;
  if (a.prerelease === null) return 1;
  if (b.prerelease === null) return -1;
  const aa = a.prerelease.split('.');
  const bb = b.prerelease.split('.');
  for (let i=0;i<Math.max(aa.length,bb.length);i++) {
    if (aa[i] === undefined) return -1;
    if (bb[i] === undefined) return 1;
    if (aa[i] === bb[i]) continue;
    const an=/^\\d+$/.test(aa[i]), bn=/^\\d+$/.test(bb[i]);
    if (an && bn) return Number(aa[i])-Number(bb[i]);
    if (an !== bn) return an ? -1 : 1;
    return aa[i] < bb[i] ? -1 : 1;
  }
  return 0;
}

export function resolveYamaportalWebVersion(feed) {
  if (!feed || !Array.isArray(feed.releases)) {
    throw new Error('Yamaportal release feed is missing or invalid.');
  }

  const candidates = feed.releases
    .filter(release => release?.app === 'yamaportal'
      && Array.isArray(release.platforms)
      && release.platforms.includes('Web / PWA')
      && typeof release.version === 'string'
      && parseVersion(release.version))
    .sort((a, b) => compareVersions(b.version, a.version)
      || Date.parse(b.releasedAt)-Date.parse(a.releasedAt));

  const latest = candidates[0];
  if (!latest || !Number.isFinite(Date.parse(latest.releasedAt))) {
    throw new Error('Latest Yamaportal Web/PWA release is missing a valid version.');
  }

  return latest.version;
}
