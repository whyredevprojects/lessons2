// Google's fonts at our own address, /fonts/<family>/<version>/<file>, for the letters the app has no font of
// (web/flutter_bootstrap.js). Only what is not a file of the app gets here.
const FONT = /^\/fonts\/([a-z0-9]+\/v\d+\/[\w-]+\.(?:woff2|ttf|otf))$/;

export default {
  async fetch(request, env) {
    const font = FONT.exec(new URL(request.url).pathname)?.[1];
    if (!font) return env.ASSETS.fetch(request);
    if (request.method !== 'GET' && request.method !== 'HEAD') return new Response(null, { status: 405 });

    const answer = await fetch(`https://fonts.gstatic.com/s/${font}`, { cf: { cacheEverything: true } });
    if (!answer.ok) return new Response(null, { status: answer.status });
    return new Response(answer.body, {
      headers: {
        'Content-Type': answer.headers.get('Content-Type') ?? 'application/octet-stream',
        // A new version of a font has another address.
        'Cache-Control': 'public, max-age=31536000, immutable',
      },
    });
  },
};
