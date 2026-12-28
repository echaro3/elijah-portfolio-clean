export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const p = url.pathname;
    if ((p === '/transitionplanner' || p.startsWith('/transitionplanner/')) && !/\.[^/]+$/.test(p)) {
      return env.ASSETS.fetch(new Request(new URL('/transitionplanner/', url), request));
    }
    if ((p === '/charostudios' || p.startsWith('/charostudios/')) && !/\.[^/]+$/.test(p)) {
      return env.ASSETS.fetch(new Request(new URL('/', url), request));
    }
    return new Response('Not found', { status: 404 });
  },
};
