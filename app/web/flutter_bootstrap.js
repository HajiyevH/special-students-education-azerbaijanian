{{flutter_js}}
{{flutter_build_config}}

const config = { canvasKitBaseUrl: 'canvaskit/' };
const startup = _flutter.loader.load({
  config,
  onEntrypointLoaded: async (initializer) => {
    try {
      const runner = await initializer.initializeEngine(config);
      await runner.runApp();
      document.getElementById('startup')?.remove();
    } catch (error) {
      console.error(error);
      window.sesimStartupFailure();
    }
  },
});
startup?.catch?.(window.sesimStartupFailure);
