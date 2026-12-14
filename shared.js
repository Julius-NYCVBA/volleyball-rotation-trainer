/* Shared by the player trainer (index.html) and Coach mode (coach.html). */
(function () {
  'use strict';

  const first = n => String(n || '').trim().split(/\s+/)[0].replace(/[<>"]/g, '').slice(0, 12);

  /* Turn the Coach mode roster into trainer names (S1, OH1, MB1, S2, OH2, MB2, S, OPP, L).
     Uses the saved starters when all six are set, otherwise the roster order. */
  function rosterNames(rb) {
    if (!rb || !Array.isArray(rb.players) || !rb.players.length) return null;
    const byId = id => rb.players.find(p => p.id === id) || null;
    let order = [], lib = null;
    const sv = rb.saved;
    if (sv && Array.isArray(sv.slots)) {
      order = sv.slots.map(byId);
      if (sv.cover) {
        const i = sv.slots.indexOf(sv.cover.lib);
        if (i >= 0) { lib = byId(sv.cover.lib); order[i] = byId(sv.cover.out); }
      }
      order = order.map(p => { if (p && p.role === 'L') { lib = lib || p; return null; } return p; });
    }
    if (order.filter(Boolean).length < 6) {
      order = rb.players.filter(p => p.role !== 'L');
    } else {
      /* start the order at the first setter, so OH1 is the outside right after S1 */
      const i = order.findIndex(p => p && p.role === 'S');
      if (i > 0) order = order.slice(i).concat(order.slice(0, i));
    }
    const used = new Set();
    const pick = roles => {
      for (const r of roles) {
        const p = order.find(x => x && x.role === r && !used.has(x.id));
        if (p) { used.add(p.id); return p; }
      }
      return null;
    };
    const S1 = pick(['S']), OH1 = pick(['OH']), MB1 = pick(['MB']);
    const S2 = pick(['S', 'OPP']), OH2 = pick(['OH']), MB2 = pick(['MB']);
    const OPP = order.find(x => x && x.role === 'OPP') || S2;
    if (!lib) lib = rb.players.find(p => p.role === 'L') || null;
    const out = { S1, OH1, MB1, S2, OH2, MB2, S: S1, OPP, L: lib }, res = {};
    for (const k in out) if (out[k]) res[k] = first(out[k].name);
    return Object.keys(res).length ? res : null;
  }

  /* The link a coach sends to players: index.html#join=CODE&S1=Mia&... */
  function playerLink(team, names) {
    const u = new URL('index.html', location.href);
    const p = new URLSearchParams();
    p.set('join', team);
    if (names) for (const k of ['S1', 'OH1', 'MB1', 'S2', 'OH2', 'MB2', 'S', 'OPP', 'L']) if (names[k]) p.set(k, names[k]);
    u.search = '';
    u.hash = p.toString();
    return u.toString();
  }

  /* offline support once the app is served over http(s) */
  if ('serviceWorker' in navigator && /^https?:$/.test(location.protocol)) {
    addEventListener('load', () => { navigator.serviceWorker.register('sw.js').catch(() => {}); });
  }

  window.RT = { rosterNames, playerLink, first };
})();
