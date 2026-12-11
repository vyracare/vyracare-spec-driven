#!/usr/bin/env node
'use strict';

// Somente leitura. Snapshot dos endereços no shell main e distribuições CloudFront
// em 11/12/2026; reconfira a configuração publicada antes de reutilizar.
const snapshot = {
  dev: { shell: 'dnhcnj7sdnfel', remotes: ['d2injcyipyvtvj','d1qmra1m75dpb9','dof426tafo2g9','d2k3jf7r93hruy','d3o6c5c7jpe5f0'] },
  hml: { shell: 'd2ukbrzje889m2', remotes: ['d35rxv8ljd0ck6','d3nh52q3cqgnr4','d35wbckhaythdp','d2d4tgin9gsc7m','dfbztyfkhd77y'] },
  prod: { shell: 'd13ugmrrfi5a31', remotes: ['d3dtvolcohpeqn','d2r6ze9ogurvf9','d3ko4u9he32ku6','d358sdfw6lk7th','d13ueuillnqp0s'] }
};
const names = ['dashboard','user','profile','proceedings','finance'];

async function inspect(domain, origin, resource) {
  const url = `https://${domain}.cloudfront.net/${resource}`;
  const response = await fetch(url, { method: 'HEAD', headers: { origin: `https://${origin}.cloudfront.net` }, redirect: 'error', signal: AbortSignal.timeout(15000) });
  return {
    status: response.status,
    type: response.headers.get('content-type') || '',
    cors: response.headers.get('access-control-allow-origin') || '',
    cache: response.headers.get('cache-control') || '',
    cloudfront: response.headers.get('x-cache') || ''
  };
}

(async () => {
  let legacyFailures = 0;
  for (const [environment, config] of Object.entries(snapshot)) {
    const results = await Promise.all(config.remotes.map(async (remote, index) => {
      try {
        const [legacy, unversionedNative] = await Promise.all([
          inspect(remote, config.shell, 'remoteEntry.js'),
          inspect(remote, config.shell, 'remoteEntry.json')
        ]);
        const corsAllowed = legacy.cors === '*' || legacy.cors === `https://${config.shell}.cloudfront.net`;
        const legacyOk = legacy.status === 200 && /^(?:text|application)\/javascript\b/i.test(legacy.type) && corsAllowed;
        if (!legacyOk) legacyFailures++;
        return { remote: names[index], legacy, legacyOk, unversionedNative };
      } catch (error) {
        legacyFailures++;
        return { remote: names[index], error: error.message, legacyOk: false };
      }
    }));
    console.log(JSON.stringify({ environment, results }));
  }
  if (legacyFailures) process.exitCode = 1;
})().catch(error => { console.error(error.message); process.exitCode = 1; });
