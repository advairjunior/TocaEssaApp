// Service worker do TocaEssa: guarda o app para ele abrir de novo sem
// internet (o do Flutter foi descontinuado e só se desinstala).
//
// - App (página, scripts, fontes, imagens do app): rede primeiro, como
//   sempre; sem rede, a última cópia guardada. Com internet nada muda.
// - CanvasKit e fontes do Google: o endereço já traz a versão, então a
//   cópia guardada vale para sempre.
// - API, fotos, stories e redirecionamentos ficam de fora: as leituras do
//   artista já são guardadas pelo ClienteHttpComReserva.
'use strict';

const GUARDADOS = 'tocaessa-app-v1';
const DE_FORA = ['/api/', '/arquivos/', '/a/', '/tv'];
const VERSIONADOS = [
  'https://www.gstatic.com/flutter-canvaskit/',
  'https://fonts.gstatic.com/',
];

self.addEventListener('install', () => self.skipWaiting());

self.addEventListener('activate', (evento) => {
  evento.waitUntil((async () => {
    const nomes = await caches.keys();
    await Promise.all(nomes
      .filter((nome) => nome.startsWith('tocaessa-app-') && nome !== GUARDADOS)
      .map((nome) => caches.delete(nome)));
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (evento) => {
  const pedido = evento.request;
  if (pedido.method !== 'GET' || pedido.headers.has('range')) return;
  const url = new URL(pedido.url);
  if (VERSIONADOS.some((inicio) => pedido.url.startsWith(inicio))) {
    evento.respondWith(guardadoPrimeiro(pedido));
  } else if (doApp(url)) {
    evento.respondWith(redePrimeiro(pedido));
  }
});

// Na primeira visita o app já foi baixado antes de o service worker
// assumir: a página manda o que carregou (flutter_bootstrap.js) e ele guarda.
self.addEventListener('message', (evento) => {
  const enderecos = evento.data && evento.data.guardar;
  if (Array.isArray(enderecos)) evento.waitUntil(guardarJaCarregados(enderecos));
});

async function guardarJaCarregados(enderecos) {
  const guardados = await caches.open(GUARDADOS);
  const pagina = new URL('./', self.registration.scope).href;
  const queFicam = [pagina, ...enderecos].filter((endereco) =>
    VERSIONADOS.some((inicio) => endereco.startsWith(inicio)) ||
    doApp(new URL(endereco)));
  await Promise.all(queFicam.map(async (endereco) => {
    if (await guardados.match(endereco, { ignoreSearch: true })) return;
    try {
      const resposta = await fetch(endereco);
      if (resposta.ok) await guardados.put(endereco, resposta);
    } catch (_) {
      // Sem rede agora: fica para a próxima visita.
    }
  }));
}

function doApp(url) {
  if (url.origin !== self.location.origin) return false;
  if (url.pathname.endsWith('/sw_toca_essa.js')) return false;
  return !DE_FORA.some((caminho) => url.pathname.startsWith(caminho));
}

async function redePrimeiro(pedido) {
  const guardados = await caches.open(GUARDADOS);
  // A página de qualquer rota do app é sempre o mesmo index.html.
  const chave = pedido.mode === 'navigate'
    ? new URL('./', self.registration.scope).href
    : pedido;
  try {
    const resposta = await fetch(pedido);
    if (resposta.ok && resposta.type === 'basic') {
      await guardados.put(chave, resposta.clone());
    }
    return resposta;
  } catch (erro) {
    const guardada = await guardados.match(chave, { ignoreSearch: true });
    if (guardada) return guardada;
    throw erro;
  }
}

async function guardadoPrimeiro(pedido) {
  const guardados = await caches.open(GUARDADOS);
  const guardada = await guardados.match(pedido);
  if (guardada) return guardada;
  const resposta = await fetch(pedido);
  if (resposta.ok) await guardados.put(pedido, resposta.clone());
  return resposta;
}
