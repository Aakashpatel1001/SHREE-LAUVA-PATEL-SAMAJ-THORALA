{{flutter_js}}
{{flutter_build_config}}

// Use CPU-only CanvasKit rendering on Web to avoid Windows GPU/WebGL2 shader
// compilation errors during Chrome debugging and hot restarts.
_flutter.loader.load({
  serviceWorkerSettings: {
    serviceWorkerVersion: {{flutter_service_worker_version}},
  },
  config: {
    canvasKitForceCpuOnly: true,
  },
});
