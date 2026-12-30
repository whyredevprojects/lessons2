{{flutter_js}}
{{flutter_build_config}}

// The app has no Hebrew interface font on the web: the engine downloads one, and any other letters it
// lacks. On our own address it comes through the Worker (cloudflare/worker.js), because filtered
// connections may block Google's hosts, and the letters would be empty boxes.
const ours = location.hostname.endsWith('.torahlearningtools.com');

_flutter.loader.load({
  config: ours ? { fontFallbackBaseUrl: `${location.origin}/fonts/` } : {},
});
