{{flutter_js}}
{{flutter_build_config}}

// Sem o service worker do Flutter: ele foi descontinuado e, no mesmo
// escopo, substituiria o do TocaEssa e se desinstalaria.
_flutter.loader.load();

// Guarda o app para ele abrir de novo sem internet (sw_toca_essa.js).
if ('serviceWorker' in navigator) {
  navigator.serviceWorker.register('sw_toca_essa.js').catch(function (erro) {
    console.warn('Service worker do TocaEssa não registrado:', erro);
  });
  // Na primeira visita, o app chegou antes do service worker: no primeiro
  // quadro, manda para ele guardar o que a página já carregou.
  window.addEventListener('flutter-first-frame', function () {
    navigator.serviceWorker.ready.then(function (registro) {
      var enderecos = performance.getEntriesByType('resource')
        .map(function (entrada) { return entrada.name; });
      registro.active.postMessage({ guardar: enderecos });
    });
  });
}
