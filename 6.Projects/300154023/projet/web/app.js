/* Sentinelle 175 — tableau de bord
 * Lit status.json (produit chaque minute par sentinelle-collecte)
 * et met la page à jour toutes les 15 secondes.
 * Toutes les données sont insérées avec textContent (jamais innerHTML).
 */
'use strict';

const RAFRAICHISSEMENT_MS = 15000;
const RELEVE_EN_RETARD_S = 180;          // plus de 3 min sans relevé = anomalie
const NS = 'http://www.w3.org/2000/svg';
const LOCALE = 'fr-CA';

const ORDRE = { bon: 0, inconnu: 1, attention: 2, critique: 3 };
const ICONES = { bon: '✓', attention: '!', critique: '✕', inconnu: '?' };

let dernierEtat = null;

/* ---------- Outils ---------- */
const $ = (id) => document.getElementById(id);

function el(balise, attributs = {}, texte) {
  const n = document.createElement(balise);
  for (const [k, v] of Object.entries(attributs)) n.setAttribute(k, v);
  if (texte !== undefined) n.textContent = texte;
  return n;
}

function svg(balise, attributs = {}) {
  const n = document.createElementNS(NS, balise);
  for (const [k, v] of Object.entries(attributs)) n.setAttribute(k, v);
  return n;
}

const nombre = (v, dec = 2) =>
  v === null || v === undefined ? '—' : Number(v).toLocaleString(LOCALE, { maximumFractionDigits: dec });

function octets(v) {
  if (v === null || v === undefined) return '—';
  const unites = ['o', 'Ko', 'Mo', 'Go', 'To'];
  let i = 0;
  let x = Number(v);
  while (x >= 1024 && i < unites.length - 1) { x /= 1024; i++; }
  return `${x.toLocaleString(LOCALE, { maximumFractionDigits: x < 10 ? 1 : 0 })} ${unites[i]}`;
}

function duree(secondes) {
  const s = Math.max(0, Math.floor(secondes));
  const j = Math.floor(s / 86400);
  const h = Math.floor((s % 86400) / 3600);
  const m = Math.floor((s % 3600) / 60);
  if (j > 0) return `${j} j ${h} h`;
  if (h > 0) return `${h} h ${m} min`;
  if (m > 0) return `${m} min`;
  return `${s} s`;
}

const heure = (iso) => new Date(iso).toLocaleTimeString(LOCALE, { hour: '2-digit', minute: '2-digit' });
const dateHeure = (iso) => (iso ? new Date(iso).toLocaleString(LOCALE, { dateStyle: 'medium', timeStyle: 'short' }) : '—');

const seuil = (valeur, attention, critique) =>
  valeur >= critique ? 'critique' : valeur >= attention ? 'attention' : 'bon';

function indicateur(etat) {
  return el('span', { class: 'indic', 'data-etat': etat, 'aria-hidden': 'true' }, ICONES[etat]);
}

function paires(conteneur, lignes) {
  conteneur.replaceChildren();
  for (const [terme, valeur, etat] of lignes) {
    conteneur.append(el('dt', {}, terme));
    const dd = el('dd');
    if (etat) { dd.append(indicateur(etat), ' '); }
    dd.append(valeur);
    conteneur.append(dd);
  }
}

/* ---------- Analyse de l'état global ---------- */
function analyser(d) {
  const constats = [];   // [niveau, message]
  const age = (Date.now() - new Date(d.genere_le).getTime()) / 1000;
  if (age > RELEVE_EN_RETARD_S) constats.push(['attention', `Dernier relevé il y a ${duree(age)} : le timer de collecte ne tourne plus ?`]);

  const memPct = 100 * (d.memoire.total - d.memoire.disponible) / d.memoire.total;
  const memEtat = seuil(memPct, 75, 90);
  if (memEtat !== 'bon') constats.push([memEtat, `Mémoire utilisée à ${nombre(memPct, 0)} %`]);

  const parCoeur = d.charge['1min'] / d.systeme.coeurs;
  const chargeEtat = seuil(parCoeur, 1, 1.5);
  if (chargeEtat !== 'bon') constats.push([chargeEtat, `Charge CPU élevée (${nombre(d.charge['1min'])} pour ${d.systeme.coeurs} cœur(s))`]);

  for (const disque of d.disques) {
    const pct = 100 * disque.utilise / disque.taille;
    const e = seuil(pct, 80, 90);
    if (e !== 'bon') constats.push([e, `Disque ${disque.point} rempli à ${nombre(pct, 0)} %`]);
  }

  for (const s of d.services) {
    if (s.etat !== 'active') {
      const grave = s.nom === 'nginx' || s.nom === 'ssh';
      constats.push([grave ? 'critique' : 'attention', `Service ${s.nom} : ${s.etat || 'inconnu'}`]);
    }
  }

  if (!d.securite.pare_feu.actif) constats.push(['critique', 'Pare-feu UFW désactivé']);
  if (d.securite.mises_a_jour.securite > 0) constats.push(['attention', `${d.securite.mises_a_jour.securite} mise(s) à jour de sécurité en attente`]);
  if (d.securite.mises_a_jour.redemarrage_requis) constats.push(['attention', 'Redémarrage requis après mises à jour']);

  if (d.sauvegardes.nombre === 0) {
    constats.push(['attention', 'Aucune sauvegarde trouvée']);
  } else if ((Date.now() - new Date(d.sauvegardes.date).getTime()) / 3600000 > 36) {
    constats.push(['attention', 'Dernière sauvegarde de plus de 36 h']);
  }

  const niveau = constats.reduce((pire, [n]) => (ORDRE[n] > ORDRE[pire] ? n : pire), 'bon');
  return { niveau, constats, memPct, memEtat, parCoeur, chargeEtat };
}

/* ---------- Rendu ---------- */
function rendre(d) {
  const a = analyser(d);

  // En-tête
  $('hote').textContent = d.systeme.nom;
  $('adresse').textContent = d.systeme.adresses.map((x) => x.adresse).join(', ') || 'aucune adresse';
  document.title = `Sentinelle 175 — ${d.systeme.nom}`;

  const pastille = $('etat-global');
  pastille.dataset.etat = a.niveau;
  pastille.querySelector('.icone').textContent = ICONES[a.niveau];
  pastille.querySelector('.libelle').textContent =
    a.niveau === 'bon' ? 'Tout est normal'
      : a.niveau === 'attention' ? `À surveiller (${a.constats.length})`
        : `Problème détecté (${a.constats.length})`;

  const alerte = $('alerte');
  if (a.constats.length) {
    alerte.replaceChildren(el('strong', {}, 'Points à vérifier : '));
    const ul = el('ul');
    for (const [n, msg] of a.constats) {
      const li = el('li');
      li.append(indicateur(n), ' ', msg);
      ul.append(li);
    }
    alerte.append(ul);
    alerte.style.borderColor = a.niveau === 'critique' ? 'var(--critique)' : 'var(--attention)';
    alerte.hidden = false;
  } else {
    alerte.hidden = true;
  }

  // Tuiles
  $('t-uptime').textContent = duree(d.systeme.uptime_s);
  $('t-charge').textContent = nombre(d.charge['1min']);
  $('t-charge-detail').textContent =
    `5 min : ${nombre(d.charge['5min'])} · 15 min : ${nombre(d.charge['15min'])} · ${d.systeme.coeurs} cœur(s)`;
  $('t-memoire').textContent = `${nombre(a.memPct, 0)} %`;
  $('t-memoire-detail').textContent =
    `${octets(d.memoire.total - d.memoire.disponible)} sur ${octets(d.memoire.total)}`;
  const racine = d.disques.find((x) => x.point === '/') || d.disques[0];
  if (racine) {
    $('t-disque').textContent = `${nombre(100 * racine.utilise / racine.taille, 0)} %`;
    $('t-disque-detail').textContent = `${octets(racine.libre)} libres sur ${octets(racine.taille)}`;
  }

  // Graphes (deux échelles différentes => deux graphes séparés)
  const h = d.historique || [];
  dessinerCourbe($('g-charge'), h.map((p) => ({ t: p.t, v: p.charge })), {
    max: Math.max(1, Math.ceil(Math.max(0, ...h.map((p) => p.charge)) * 1.25)),
    format: (v) => nombre(v),
  });
  dessinerCourbe($('g-memoire'), h.map((p) => ({ t: p.t, v: p.memoire })), {
    max: 100,
    format: (v) => `${nombre(v, 1)} %`,
  });
  const corps = $('tab-historique');
  corps.replaceChildren();
  for (const p of [...h].reverse()) {
    const tr = el('tr');
    tr.append(el('td', {}, heure(p.t)), el('td', { class: 'num' }, nombre(p.charge)), el('td', { class: 'num' }, nombre(p.memoire, 1)));
    corps.append(tr);
  }

  // Services
  const ul = $('services');
  ul.replaceChildren();
  for (const s of d.services) {
    const etat = s.etat === 'active' ? 'bon' : (s.nom === 'nginx' || s.nom === 'ssh') ? 'critique' : 'attention';
    const li = el('li');
    const nom = el('span', { class: 'nom' }, s.nom);
    nom.append(el('span', { class: 'role' }, s.role));
    li.append(indicateur(etat), nom, el('span', { class: 'etat' }, s.etat === 'active' ? 'actif' : (s.etat || 'inconnu')));
    ul.append(li);
  }

  // Stockage
  const ud = $('disques');
  ud.replaceChildren();
  for (const disque of d.disques) {
    const pct = 100 * disque.utilise / disque.taille;
    const li = el('li');
    const titre = el('div', { class: 'ligne-titre' });
    titre.append(el('span', {}, `${disque.point}  (${disque.peripherique})`),
      el('span', {}, `${octets(disque.utilise)} / ${octets(disque.taille)} · ${nombre(pct, 0)} %`));
    const jauge = el('div', { class: 'jauge', role: 'meter', 'aria-valuemin': '0', 'aria-valuemax': '100', 'aria-valuenow': pct.toFixed(0), 'aria-label': `Espace utilisé sur ${disque.point}` });
    const barre = el('div', { 'data-etat': seuil(pct, 80, 90) });
    barre.style.width = `${Math.min(100, pct).toFixed(1)}%`;
    jauge.append(barre);
    li.append(titre, jauge);
    ud.append(li);
  }

  // Sécurité
  const sec = d.securite;
  paires($('securite'), [
    ['Pare-feu UFW', sec.pare_feu.actif ? 'actif' : 'désactivé', sec.pare_feu.actif ? 'bon' : 'critique'],
    ['Fail2ban (SSH)', sec.fail2ban.bannis === null ? 'indisponible'
      : `${sec.fail2ban.bannis} adresse(s) bannie(s) · ${sec.fail2ban.bannis_total} au total`,
    sec.fail2ban.bannis === null ? 'attention' : 'bon'],
    ['Échecs SSH (24 h)', nombre(sec.ssh_echecs_24h, 0)],
    ['Administrateurs (sudo)', sec.administrateurs.join(', ') || 'aucun'],
    ['Sessions ouvertes', nombre(sec.sessions_ouvertes, 0)],
    ['Mises à jour', sec.mises_a_jour.total === null ? 'inconnu'
      : `${sec.mises_a_jour.total} disponible(s), dont ${sec.mises_a_jour.securite} de sécurité`,
    sec.mises_a_jour.securite > 0 ? 'attention' : 'bon'],
  ]);
  const regles = $('regles');
  regles.replaceChildren();
  for (const r of sec.pare_feu.regles) {
    const tr = el('tr');
    tr.append(el('td', {}, r.port), el('td', {}, r.action), el('td', {}, r.source), el('td', {}, r.role || ''));
    regles.append(tr);
  }
  if (!sec.pare_feu.regles.length) {
    const tr = el('tr');
    tr.append(el('td', { colspan: '4' }, 'Aucune règle'));
    regles.append(tr);
  }

  // Sauvegardes
  const sv = d.sauvegardes;
  paires($('sauvegardes'), [
    ['Dernière', sv.nombre ? sv.derniere : 'aucune', sv.nombre ? 'bon' : 'attention'],
    ['Date', dateHeure(sv.date)],
    ['Taille', octets(sv.taille)],
    ['Archives conservées', `${sv.nombre} (${octets(sv.total)})`],
    ['Prochaine', sv.prochaine || '—'],
  ]);

  // Système
  paires($('systeme'), [
    ['Nom d’hôte', d.systeme.nom],
    ['Système', d.systeme.os],
    ['Noyau', d.systeme.noyau],
    ['Processeur', `${d.systeme.cpu} (${d.systeme.coeurs} cœur(s))`],
    ['Adresse(s) IP', d.systeme.adresses.map((x) => `${x.adresse} (${x.interface})`).join(', ') || '—'],
    ['Passerelle', d.systeme.passerelle || '—'],
    ['Swap', d.memoire.swap_total ? `${octets(d.memoire.swap_total - d.memoire.swap_libre)} / ${octets(d.memoire.swap_total)}` : 'aucun'],
  ]);
}

/* ---------- Courbe SVG avec réticule et infobulle ---------- */
function dessinerCourbe(conteneur, points, { max, format }) {
  conteneur.replaceChildren();
  const L = conteneur.clientWidth || 600;
  const H = conteneur.clientHeight || 170;
  const m = { g: 40, d: 10, h: 8, b: 22 };
  const w = L - m.g - m.d;
  const hh = H - m.h - m.b;
  const racine = svg('svg', { viewBox: `0 0 ${L} ${H}`, role: 'img', 'aria-label': conteneur.previousElementSibling ? conteneur.previousElementSibling.textContent : '' });

  // Grille et graduations (0, moitié, max)
  for (const v of [0, max / 2, max]) {
    const y = m.h + hh - (v / max) * hh;
    racine.append(svg('line', { class: 'grille', x1: m.g, x2: L - m.d, y1: y, y2: y }));
    const t = svg('text', { class: 'axe-txt', x: m.g - 6, y: y + 4, 'text-anchor': 'end' });
    t.textContent = nombre(v, 1);
    racine.append(t);
  }

  if (points.length < 2) {
    const t = svg('text', { class: 'vide', x: m.g + w / 2, y: m.h + hh / 2, 'text-anchor': 'middle' });
    t.textContent = 'Historique en cours de constitution (1 point par minute)…';
    racine.append(t);
    conteneur.append(racine);
    return;
  }

  const x = (i) => m.g + (i / (points.length - 1)) * w;
  const y = (v) => m.h + hh - (Math.min(v, max) / max) * hh;

  racine.append(svg('path', {
    class: 'ligne',
    d: points.map((p, i) => `${i ? 'L' : 'M'}${x(i).toFixed(1)},${y(p.v).toFixed(1)}`).join(' '),
  }));

  // Heures de début et de fin sous l'axe
  for (const [i, ancre] of [[0, 'start'], [points.length - 1, 'end']]) {
    const t = svg('text', { class: 'axe-txt', x: x(i), y: H - 4, 'text-anchor': ancre });
    t.textContent = heure(points[i].t);
    racine.append(t);
  }

  // Réticule + point + infobulle au survol
  const curseur = svg('line', { class: 'curseur', y1: m.h, y2: m.h + hh, visibility: 'hidden' });
  const point = svg('circle', { class: 'point', r: 4.5, visibility: 'hidden' });
  const zone = svg('rect', { class: 'zone', x: m.g, y: 0, width: w, height: H });
  racine.append(curseur, point, zone);
  const bulle = $('infobulle');

  zone.addEventListener('pointermove', (ev) => {
    const r = racine.getBoundingClientRect();
    const px = ((ev.clientX - r.left) / r.width) * L;
    const i = Math.max(0, Math.min(points.length - 1, Math.round(((px - m.g) / w) * (points.length - 1))));
    const p = points[i];
    curseur.setAttribute('x1', x(i)); curseur.setAttribute('x2', x(i));
    point.setAttribute('cx', x(i)); point.setAttribute('cy', y(p.v));
    curseur.setAttribute('visibility', 'visible'); point.setAttribute('visibility', 'visible');
    bulle.textContent = `${heure(p.t)} · ${format(p.v)}`;
    bulle.hidden = false;
    bulle.style.left = `${ev.clientX + 12}px`;
    bulle.style.top = `${ev.clientY - 34}px`;
  });
  zone.addEventListener('pointerleave', () => {
    curseur.setAttribute('visibility', 'hidden'); point.setAttribute('visibility', 'hidden');
    bulle.hidden = true;
  });

  conteneur.append(racine);
}

/* ---------- Boucle de rafraîchissement ---------- */
function majFraicheur() {
  if (!dernierEtat) return;
  const age = Math.max(0, (Date.now() - new Date(dernierEtat.genere_le).getTime()) / 1000);
  $('fraicheur').textContent = `Relevé il y a ${duree(age)}`;
}

async function charger() {
  try {
    const rep = await fetch('status.json', { cache: 'no-store' });
    if (!rep.ok) throw new Error(`HTTP ${rep.status}`);
    dernierEtat = await rep.json();
    rendre(dernierEtat);
  } catch (e) {
    const alerte = $('alerte');
    alerte.replaceChildren(el('strong', {}, 'Impossible de lire status.json : '), `${e.message}. Nouvel essai dans ${RAFRAICHISSEMENT_MS / 1000} s.`);
    alerte.style.borderColor = 'var(--critique)';
    alerte.hidden = false;
  }
  majFraicheur();
}

charger();
setInterval(charger, RAFRAICHISSEMENT_MS);
setInterval(majFraicheur, 1000);
let attente;
window.addEventListener('resize', () => {
  clearTimeout(attente);
  attente = setTimeout(() => dernierEtat && rendre(dernierEtat), 150);
});
