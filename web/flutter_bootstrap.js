{
  {
    flutter_js;
  }
}
{
  {
    flutter_build_config;
  }
}

_flutter.loader.load({
  serviceWorkerSettings: {
    policyParam: "sw",
  },
  onEntrypointLoaded: function (engineInitializer) {
    engineInitializer
      .initializeEngine({
        renderer: "html", // Принудительно HTML рендерер для iOS
        hostElement: document.querySelector("#app"),
      })
      .then(function (appRunner) {
        // Отправляем событие о готовности первого фрейма
        window.dispatchEvent(new Event("flutter-first-frame"));
        appRunner.runApp();
      });
  },
});
