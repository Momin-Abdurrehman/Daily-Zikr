{{flutter_js}}
{{flutter_build_config}}

const buildVersion = {{flutter_service_worker_version}};
const debugBuild = _flutter.buildConfig.builds.some(build => build.compileTarget === 'dartdevc');
_flutter.loader.load({
  config: { canvasKitBaseUrl: new URL('canvaskit/', document.baseURI).href },
  serviceWorkerSettings: !debugBuild && buildVersion ? {
    serviceWorkerVersion: buildVersion,
    serviceWorkerUrl: new URL('offline-worker.js?v=' + buildVersion, document.baseURI).href
  } : undefined
});
