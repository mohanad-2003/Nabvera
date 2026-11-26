{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: { canvasKitBaseUrl: "canvaskit/" },
});

// Updating the worker must never hold up the first frame on a slow connection.
if ('serviceWorker' in navigator && _flutter.buildConfig.useLocalCanvasKit) {
  navigator.serviceWorker
    .register('flutter_service_worker.js', { updateViaCache: 'none' })
    .catch((error) => console.warn('Could not update the Nabvera service worker.', error));
}
