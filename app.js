/* Wavelet — an original music streaming web app.
 * All music is synthesized live in the browser with the Web Audio API from a
 * per-track seed, so every artist, album and song here is fictional. */
'use strict';

/* ======================= icons ======================= */
const ICON = {
  home: '<svg viewBox="0 0 24 24"><path d="M12 3 2 11h3v9h5v-6h4v6h5v-9h3z"/></svg>',
  search: '<svg viewBox="0 0 24 24"><path d="M10.5 3a7.5 7.5 0 0 1 5.96 12.05l4.25 4.24-1.42 1.42-4.24-4.25A7.5 7.5 0 1 1 10.5 3zm0 2a5.5 5.5 0 1 0 0 11 5.5 5.5 0 0 0 0-11z"/></svg>',
  library: '<svg viewBox="0 0 24 24"><path d="M4 3h2v18H4zm5 0h2v18H9zm4.7.6 1.9-.6 5.6 17.1-1.9.6z"/></svg>',
  plus: '<svg viewBox="0 0 24 24"><path d="M11 4h2v7h7v2h-7v7h-2v-7H4v-2h7z"/></svg>',
  chevL: '<svg viewBox="0 0 24 24"><path d="m15.4 4.6 1.4 1.4-6 6 6 6-1.4 1.4L8 12z"/></svg>',
  chevR: '<svg viewBox="0 0 24 24"><path d="m8.6 4.6 7.4 7.4-7.4 7.4-1.4-1.4 6-6-6-6z"/></svg>',
  play: '<svg viewBox="0 0 24 24"><path d="M7 4.5v15a.8.8 0 0 0 1.2.7l12.3-7.5a.8.8 0 0 0 0-1.4L8.2 3.8A.8.8 0 0 0 7 4.5z"/></svg>',
  pause: '<svg viewBox="0 0 24 24"><rect x="6" y="4" width="4" height="16" rx="1"/><rect x="14" y="4" width="4" height="16" rx="1"/></svg>',
  next: '<svg viewBox="0 0 24 24"><path d="M5 5.2v13.6a.7.7 0 0 0 1.1.6L16 13v5.5h2.5v-13H16V11L6.1 4.6a.7.7 0 0 0-1.1.6z"/></svg>',
  prev: '<svg viewBox="0 0 24 24"><path d="M19 5.2v13.6a.7.7 0 0 1-1.1.6L8 13v5.5H5.5v-13H8V11l9.9-6.4a.7.7 0 0 1 1.1.6z"/></svg>',
  shuffle: '<svg viewBox="0 0 24 24"><path d="M17 3l4 4-4 4V8h-2.2l-3.1 4 3.1 4H17v-3l4 4-4 4v-3h-3.2l-3.4-4.4L7 18H3v-2h3l3.1-4L6 8H3V6h4l3.4 4.4L13.8 6H17z"/></svg>',
  repeat: '<svg viewBox="0 0 24 24"><path d="M17 1l4 4-4 4V6H7a2 2 0 0 0-2 2v3H3V8a4 4 0 0 1 4-4h10zM7 23l-4-4 4-4v3h10a2 2 0 0 0 2-2v-3h2v3a4 4 0 0 1-4 4H7z"/></svg>',
  heart: '<svg viewBox="0 0 24 24"><path d="M12 20.5 3.6 12.3a5.2 5.2 0 0 1 7.4-7.3l1 1 1-1a5.2 5.2 0 1 1 7.4 7.3zM7.3 5.5a3.2 3.2 0 0 0-2.3 5.4L12 17.7l7-6.8a3.2 3.2 0 1 0-4.6-4.5L12 8.8 9.6 6.4a3.2 3.2 0 0 0-2.3-.9z"/></svg>',
  heartFill: '<svg viewBox="0 0 24 24"><path d="M12 20.5 3.6 12.3a5.2 5.2 0 0 1 7.4-7.3l1 1 1-1a5.2 5.2 0 1 1 7.4 7.3z"/></svg>',
  more: '<svg viewBox="0 0 24 24"><circle cx="5" cy="12" r="2"/><circle cx="12" cy="12" r="2"/><circle cx="19" cy="12" r="2"/></svg>',
  vol: '<svg viewBox="0 0 24 24"><path d="M3 9h4l5-4v14l-5-4H3zm12.5-1.6a6 6 0 0 1 0 9.2l-1.3-1.5a4 4 0 0 0 0-6.2zM17.9 4.3a10 10 0 0 1 0 15.4l-1.3-1.5a8 8 0 0 0 0-12.4z"/></svg>',
  volLow: '<svg viewBox="0 0 24 24"><path d="M3 9h4l5-4v14l-5-4H3zm12.5-1.6a6 6 0 0 1 0 9.2l-1.3-1.5a4 4 0 0 0 0-6.2z"/></svg>',
  mute: '<svg viewBox="0 0 24 24"><path d="M3 9h4l5-4v14l-5-4H3zm13.3.3L18 11l1.7-1.7 1.4 1.4L19.4 12l1.7 1.7-1.4 1.4L18 13.4l-1.7 1.7-1.4-1.4 1.7-1.7-1.7-1.7z"/></svg>',
  panel: '<svg viewBox="0 0 24 24"><path d="M4 4h16a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1zm1 2v12h9V6zm11 0v12h3V6z"/></svg>',
  close: '<svg viewBox="0 0 24 24"><path d="m6.4 5 5.6 5.6L17.6 5 19 6.4 13.4 12l5.6 5.6-1.4 1.4-5.6-5.6L6.4 19 5 17.6l5.6-5.6L5 6.4z"/></svg>',
  queue: '<svg viewBox="0 0 24 24"><path d="M3 5h14v2H3zm0 6h14v2H3zm0 6h8v2H3zm12 0 6-3.5v7z"/></svg>',
  album: '<svg viewBox="0 0 24 24"><path d="M12 2a10 10 0 1 1 0 20 10 10 0 0 1 0-20zm0 2a8 8 0 1 0 0 16 8 8 0 0 0 0-16zm0 5a3 3 0 1 1 0 6 3 3 0 0 1 0-6z"/></svg>',
  user: '<svg viewBox="0 0 24 24"><path d="M12 3a4.5 4.5 0 1 1 0 9 4.5 4.5 0 0 1 0-9zm0 11c4.4 0 8 2.2 8 5v2H4v-2c0-2.8 3.6-5 8-5z"/></svg>',
  trash: '<svg viewBox="0 0 24 24"><path d="M9 3h6l1 2h4v2H4V5h4zM6 9h12l-1 12H7z"/></svg>',
  edit: '<svg viewBox="0 0 24 24"><path d="m15.2 4.2 4.6 4.6L9 19.6H4.4V15zm0 2.8L6.4 15.8v1.8h1.8L17 8.8z"/></svg>',
  music: '<svg viewBox="0 0 24 24"><path d="M9 4.5 20 2v13.5a3 3 0 1 1-2-2.8V6.6l-7 1.6v9.3a3 3 0 1 1-2-2.8z"/></svg>',
  clock: '<svg viewBox="0 0 24 24"><path d="M12 2a10 10 0 1 1 0 20 10 10 0 0 1 0-20zm0 2a8 8 0 1 0 0 16 8 8 0 0 0 0-16zm1 3v4.6l3.2 3.2-1.4 1.4L11 12.4V7z"/></svg>',
};
const ico = (n) => `<span class="ico">${ICON[n]}</span>`;
const EQ = '<span class="eq"><i></i><i></i><i></i></span>';

/* ======================= helpers ======================= */
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => [...r.querySelectorAll(s)];
const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const fmt = (s) => { s = Math.max(0, Math.floor(s || 0)); return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`; };
const fmtLong = (s) => { const m = Math.round(s / 60); return m >= 60 ? `${Math.floor(m / 60)} hr ${m % 60} min` : `${m} min`; };
const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
function hash(str) { let h = 2166136261; for (let i = 0; i < str.length; i++) { h ^= str.charCodeAt(i); h = Math.imul(h, 16777619); } return h >>> 0; }
function rng(seed) { let a = seed >>> 0; return () => { a = (a + 0x6d2b79f5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }
const pick = (r, a) => a[Math.floor(r() * a.length)];
function shuffled(arr, r = Math.random) { const a = arr.slice(); for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(r() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } return a; }
const store = {
  get(k, d) { try { const v = localStorage.getItem('wavelet:' + k); return v == null ? d : JSON.parse(v); } catch { return d; } },
  set(k, v) { try { localStorage.setItem('wavelet:' + k, JSON.stringify(v)); } catch {} },
};

/* ======================= cover art ======================= */
const coverCache = new Map();
function cover(seed, hueBase) {
  const key = seed + ':' + hueBase;
  if (coverCache.has(key)) return coverCache.get(key);
  const r = rng(seed);
  const h1 = hueBase != null ? (hueBase + r() * 40 - 20 + 360) % 360 : Math.floor(r() * 360);
  const h2 = (h1 + 30 + r() * 140) % 360;
  const h3 = (h2 + 60 + r() * 120) % 360;
  const c1 = `hsl(${h1} 70% ${30 + r() * 20}%)`, c2 = `hsl(${h2} 75% ${45 + r() * 20}%)`, c3 = `hsl(${h3} 85% ${60 + r() * 15}%)`;
  let shapes = '';
  const style = Math.floor(r() * 5);
  if (style === 0) { // concentric circles
    const cx = 20 + r() * 60, cy = 20 + r() * 60;
    for (let i = 6; i > 0; i--) shapes += `<circle cx="${cx}" cy="${cy}" r="${i * 13}" fill="${i % 2 ? c2 : c1}" opacity="${0.35 + i * 0.08}"/>`;
    shapes += `<circle cx="${cx}" cy="${cy}" r="7" fill="${c3}"/>`;
  } else if (style === 1) { // stripes
    const n = 5 + Math.floor(r() * 6), rot = Math.floor(r() * 180);
    let s = ''; for (let i = 0; i < n; i++) s += `<rect x="-50" y="${-50 + i * (200 / n)}" width="200" height="${100 / n}" fill="${i % 2 ? c3 : c2}" opacity=".75"/>`;
    shapes = `<g transform="rotate(${rot} 50 50)">${s}</g>`;
  } else if (style === 2) { // waves
    for (let i = 0; i < 7; i++) {
      const y = 12 + i * 13, a = 4 + r() * 10, f = 1 + Math.floor(r() * 3);
      let d = `M0 ${y}`; for (let x = 0; x <= 100; x += 5) d += ` L${x} ${(y + Math.sin((x / 100) * Math.PI * 2 * f + i) * a).toFixed(1)}`;
      shapes += `<path d="${d}" fill="none" stroke="${i % 2 ? c3 : c2}" stroke-width="${2 + r() * 3}" stroke-linecap="round" opacity=".85"/>`;
    }
  } else if (style === 3) { // sun + horizon
    shapes = `<circle cx="50" cy="${45 + r() * 10}" r="${22 + r() * 10}" fill="${c3}"/>`;
    for (let i = 0; i < 6; i++) shapes += `<rect x="0" y="${58 + i * 7}" width="100" height="${2 + i * 0.6}" fill="${c1}"/>`;
    shapes += `<rect x="0" y="62" width="100" height="40" fill="${c1}" opacity=".55"/>`;
  } else { // blobs grid
    for (let i = 0; i < 9; i++) {
      const x = 17 + (i % 3) * 33, y = 17 + Math.floor(i / 3) * 33;
      shapes += r() < 0.5 ? `<circle cx="${x}" cy="${y}" r="${8 + r() * 8}" fill="${r() < 0.5 ? c2 : c3}"/>` : `<rect x="${x - 11}" y="${y - 11}" width="22" height="22" rx="${r() * 11}" fill="${r() < 0.5 ? c2 : c3}" transform="rotate(${Math.floor(r() * 45)} ${x} ${y})"/>`;
    }
  }
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="${c1}"/><stop offset="1" stop-color="hsl(${h2} 60% 18%)"/></linearGradient><filter id="n"><feTurbulence type="fractalNoise" baseFrequency=".9" numOctaves="2" stitchTiles="stitch"/><feColorMatrix values="0 0 0 0 1  0 0 0 0 1  0 0 0 0 1  0 0 0 .08 0"/></filter></defs><rect width="100" height="100" fill="url(#g)"/>${shapes}<rect width="100" height="100" filter="url(#n)"/></svg>`;
  const url = 'data:image/svg+xml,' + encodeURIComponent(svg);
  coverCache.set(key, url);
  return url;
}

/* ======================= music theory / composition ======================= */
const SCALES = {
  major: [0, 2, 4, 5, 7, 9, 11],
  minor: [0, 2, 3, 5, 7, 8, 10],
  dorian: [0, 2, 3, 5, 7, 9, 10],
  mixolydian: [0, 2, 4, 5, 7, 9, 10],
  lydian: [0, 2, 4, 6, 7, 9, 11],
};
const PROGS = [[0, 5, 3, 4], [0, 3, 4, 3], [0, 5, 2, 6], [5, 3, 0, 4], [0, 4, 5, 3], [1, 4, 0, 0], [0, 2, 3, 4], [3, 4, 2, 5]];
const D = (s) => s.split('').map(Number); // drum pattern strings
const GENRES = {
  lofi:    { name: 'Lo-fi Beats', hue: 28,  bpm: [70, 86],   scales: ['dorian', 'minor', 'major'], sevenths: true,  pad: 'triangle', lead: 'triangle', bass: 'sine', padCut: 1400, leadCut: 2200, busCut: 3200, swing: 0.16, density: 0.3, leadLen: 1.8,
    drums: { kick: D('1000000010100000'), snare: D('0000100000001000'), hat: D('2010201020102011') }, bassPat: D('1000000100100000'), bassLen: 3 },
  synth:   { name: 'Synthwave', hue: 300, bpm: [96, 116],  scales: ['minor', 'dorian'], sevenths: false, pad: 'sawtooth', lead: 'sawtooth', bass: 'sawtooth', padCut: 1800, leadCut: 3200, busCut: 9000, swing: 0, density: 0.38, leadLen: 1.5,
    drums: { kick: D('1000100010001000'), snare: D('0000100000001000'), hat: D('0010001000100010') }, bassPat: D('1010101010101010'), bassLen: 1.6 },
  ambient: { name: 'Ambient', hue: 195, bpm: [60, 74],   scales: ['lydian', 'major', 'dorian'], sevenths: true, pad: 'sine', lead: 'sine', bass: 'sine', padCut: 900, leadCut: 2000, busCut: 6000, swing: 0, density: 0.12, leadLen: 5,
    drums: { kick: D('0000000000000000'), snare: D('0000000000000000'), hat: D('0000000000000000') }, bassPat: D('1000000000000000'), bassLen: 15 },
  house:   { name: 'Deep House', hue: 230, bpm: [118, 125], scales: ['minor', 'dorian'], sevenths: true, pad: 'square', lead: 'square', bass: 'sawtooth', padCut: 1100, leadCut: 2600, busCut: 10000, swing: 0.05, density: 0.28, leadLen: 1,
    drums: { kick: D('1000100010001000'), snare: D('0000100000001000'), hat: D('0020002000200020') }, bassPat: D('0010001000100011'), bassLen: 1.2 },
  chill:   { name: 'Chill Pop', hue: 340, bpm: [86, 100],  scales: ['major', 'mixolydian'], sevenths: false, pad: 'triangle', lead: 'square', bass: 'triangle', padCut: 1600, leadCut: 2400, busCut: 7000, swing: 0.08, density: 0.36, leadLen: 1.4,
    drums: { kick: D('1000000010100000'), snare: D('0000100000001000'), hat: D('1010101010101010') }, bassPat: D('1000002000001020'), bassLen: 2 },
  down:    { name: 'Downtempo', hue: 160, bpm: [88, 102],  scales: ['minor', 'dorian', 'mixolydian'], sevenths: true, pad: 'sawtooth', lead: 'triangle', bass: 'triangle', padCut: 1000, leadCut: 2600, busCut: 5000, swing: 0.1, density: 0.26, leadLen: 2,
    drums: { kick: D('1000001000100000'), snare: D('0000100000001001'), hat: D('1111111111111111') }, bassPat: D('1001001000100000'), bassLen: 2.5 },
};
const midiToFreq = (m) => 440 * Math.pow(2, (m - 69) / 12);

function compose(seed, genreKey) {
  const r = rng(seed ^ 0x9e3779b9);
  const g = GENRES[genreKey];
  const bpm = Math.round(g.bpm[0] + r() * (g.bpm[1] - g.bpm[0]));
  const step = 60 / bpm / 4;
  const root = 45 + Math.floor(r() * 9);
  const scaleName = pick(r, g.scales);
  const scale = SCALES[scaleName];
  const deg = (d) => root + 12 * Math.floor(d / 7) + scale[((d % 7) + 7) % 7];
  const prog = pick(r, PROGS);
  const chords = prog.map((d) => { const notes = [deg(d), deg(d + 2), deg(d + 4)]; if (g.sevenths) notes.push(deg(d + 6)); return notes; });
  const barDur = step * 16;
  const target = 75 + r() * 50;
  const N = Math.max(16, Math.round(target / barDur / 4) * 4);

  const melody = new Array(64).fill(null);
  let cur = 7 + Math.floor(r() * 5);
  for (let i = 0; i < 64; i++) {
    const strong = i % 4 === 0 ? 1.6 : i % 2 === 0 ? 1 : 0.55;
    if (r() < g.density * strong) {
      cur = clamp(cur + pick(r, [-3, -2, -1, -1, 0, 1, 1, 2, 3]), 3, 14);
      melody[i] = cur;
    }
  }
  for (let i = 0; i < 16; i++) melody[32 + i] = melody[i]; // B section echoes the start of A

  // copy drum patterns and add slight variation per track
  const kick = g.drums.kick.slice(), snare = g.drums.snare.slice(), hat = g.drums.hat.slice();
  if (genreKey !== 'ambient') {
    if (r() < 0.5) kick[pick(r, [6, 7, 11, 14])] = 1;
    if (r() < 0.3) snare[15] = 2;
  }

  const brk = Math.floor((N * 0.55) / 4) * 4;
  const arr = [];
  for (let b = 0; b < N; b++) {
    const s = { pad: 1, bass: 0, lead: 0, drums: 0, hats: 0, alt: 0, level: 1 };
    if (b < 4) { s.hats = b >= 2 ? 1 : 0; s.level = 0.55 + b * 0.12; }
    else if (b >= N - 4) { s.bass = 1; s.lead = b < N - 2 ? 1 : 0; s.alt = 1; s.level = 1 - (b - (N - 4)) * 0.22; }
    else if (b >= brk && b < brk + 4) { s.lead = 1; s.alt = 1; }
    else { s.bass = 1; s.drums = 1; s.lead = b >= 8 ? 1 : 0; s.alt = b > brk && b % 8 >= 4 ? 1 : 0; }
    arr.push(s);
  }
  const totalSteps = N * 16;
  return {
    bpm, step, root, scaleName, deg, chords, melody, kick, snare, hat, arr, totalSteps, genre: g,
    keyName: ['C', 'C♯', 'D', 'E♭', 'E', 'F', 'F♯', 'G', 'A♭', 'A', 'B♭', 'B'][root % 12] + ' ' + scaleName,
    duration: totalSteps * step + 2.5,
  };
}

/* ======================= catalog ======================= */
const ARTISTS = [
  ['Cassette Garden', 'lofi'], ['Low Orbit Club', 'synth'], ['Mossfield', 'ambient'], ['Saltwater Radio', 'chill'],
  ['Neon Harbor Lights', 'synth'], ['Quiet Engines', 'down'], ['Paper Lanterns', 'lofi'], ['Velvet Circuit', 'house'],
  ['Tidepool', 'ambient'], ['Northbound Static', 'down'], ['Sunday Kites', 'chill'], ['Glasshouse Disco', 'house'],
];
const ADJ = ['Midnight', 'Paper', 'Golden', 'Hollow', 'Velvet', 'Distant', 'Neon', 'Quiet', 'Silver', 'Amber', 'Lunar', 'Faded', 'Electric', 'Slow', 'Crystal', 'Warm', 'Northern', 'Soft', 'Sleepy', 'Coastal', 'Violet', 'Endless', 'Summer', 'Paperback', 'Analog', 'Weightless'];
const NOUN = ['Rain', 'Avenue', 'Satellites', 'Windows', 'Tides', 'Signals', 'Gardens', 'Lights', 'Drive', 'Echoes', 'Postcards', 'Bloom', 'Harbor', 'Skyline', 'Dreams', 'Corridors', 'Fields', 'Orbit', 'Weather', 'Letters', 'Motel', 'Rooftops', 'Afternoon', 'Static', 'Mornings', 'Highway'];
const TITLE_FORMS = [(a, n) => `${a} ${n}`, (a, n) => n, (a, n) => `The ${a} ${n}`, (a, n) => `${n} (Interlude)`, (a, n) => `${a}`, (a, n) => `${n} at Dusk`, (a, n) => `Lost in ${n}`, (a, n) => `${a} Hours`];

const DB = { artists: [], albums: [], tracks: [], byId: new Map() };
(function buildCatalog() {
  ARTISTS.forEach(([name, genre], ai) => {
    const seed = hash(name);
    const r = rng(seed);
    const artist = { kind: 'artist', id: 'ar' + ai, name, genre, seed, albums: [], listeners: Math.floor(20000 + r() * 2400000) };
    DB.artists.push(artist); DB.byId.set(artist.id, artist);
    const nAlb = 1 + (r() < 0.65 ? 1 : 0);
    for (let k = 0; k < nAlb; k++) {
      const used = new Set();
      const alb = { kind: 'album', id: `al${ai}${String.fromCharCode(97 + k)}`, title: `${pick(r, ADJ)} ${pick(r, NOUN)}`, artistId: artist.id, genre, seed: hash(name + '#' + k), year: 2018 + Math.floor(r() * 8), tracks: [] };
      alb.type = r() < 0.2 ? 'EP' : 'Album';
      const n = alb.type === 'EP' ? 4 : 6 + Math.floor(r() * 4);
      for (let i = 0; i < n; i++) {
        let title; do { title = pick(r, TITLE_FORMS)(pick(r, ADJ), pick(r, NOUN)); } while (used.has(title)); used.add(title);
        const t = { kind: 'track', id: `t${ai}${String.fromCharCode(97 + k)}${i}`, title, artistId: artist.id, albumId: alb.id, genre, seed: hash(alb.id + ':' + i) };
        t.song = compose(t.seed, genre);
        t.duration = t.song.duration;
        t.plays = Math.floor(Math.pow(r(), 2) * 9e6) + 1000;
        DB.tracks.push(t); DB.byId.set(t.id, t); alb.tracks.push(t.id);
      }
      DB.albums.push(alb); DB.byId.set(alb.id, alb); artist.albums.push(alb.id);
    }
  });
  // genre mixes and editorial playlists
  DB.mixes = Object.entries(GENRES).map(([key, g]) => ({
    kind: 'mix', id: 'mix_' + key, title: g.name + ' Mix', genre: key, seed: hash('mix' + key), hue: g.hue,
    desc: `${DB.artists.filter((a) => a.genre === key).map((a) => a.name).join(', ')} and more`,
    tracks: shuffled(DB.tracks.filter((t) => t.genre === key).map((t) => t.id), rng(hash('mix' + key))),
  }));
  const r = rng(42);
  DB.mixes.push(
    { kind: 'mix', id: 'mix_focus', title: 'Deep Focus', seed: hash('focus'), hue: 200, desc: 'Keep calm and stay on task.', tracks: shuffled(DB.tracks.filter((t) => ['ambient', 'lofi', 'down'].includes(t.genre)).map((t) => t.id), r).slice(0, 18) },
    { kind: 'mix', id: 'mix_drive', title: 'Night Drive', seed: hash('drive'), hue: 280, desc: 'Neon, highways and long straight roads.', tracks: shuffled(DB.tracks.filter((t) => ['synth', 'house', 'down'].includes(t.genre)).map((t) => t.id), r).slice(0, 18) },
    { kind: 'mix', id: 'mix_fresh', title: 'Fresh Finds', seed: hash('fresh'), hue: 140, desc: 'New sounds picked for you every visit.', tracks: shuffled(DB.tracks.map((t) => t.id)).slice(0, 20) },
  );
  DB.mixes.forEach((m) => DB.byId.set(m.id, m));
})();
const T = (id) => DB.byId.get(id);
const artistOf = (t) => T(t.artistId);
const albumOf = (t) => T(t.albumId);
const trackCover = (t) => cover(albumOf(t).seed, GENRES[t.genre].hue);

/* ======================= audio engine ======================= */
class Engine {
  constructor() { this.ctx = null; this.song = null; this.playing = false; this.offset = 0; this.vol = 0.8; this.muted = false; }
  init() {
    if (this.ctx) return;
    const C = window.AudioContext || window.webkitAudioContext;
    const ctx = (this.ctx = new C());
    this.master = ctx.createGain();
    this.master.gain.value = this.gainFor();
    const comp = ctx.createDynamicsCompressor();
    comp.threshold.value = -16; comp.ratio.value = 3; comp.attack.value = 0.01; comp.release.value = 0.2;
    this.analyser = ctx.createAnalyser(); this.analyser.fftSize = 128; this.analyser.smoothingTimeConstant = 0.8;
    this.master.connect(comp); comp.connect(this.analyser); this.analyser.connect(ctx.destination);
    this.verb = ctx.createConvolver(); this.verb.buffer = this.impulse(3);
    const vg = ctx.createGain(); vg.gain.value = 0.5;
    this.verb.connect(vg); vg.connect(this.master);
    const len = ctx.sampleRate;
    this.noise = ctx.createBuffer(1, len, ctx.sampleRate);
    const d = this.noise.getChannelData(0); for (let i = 0; i < len; i++) d[i] = Math.random() * 2 - 1;
  }
  impulse(sec) {
    const ctx = this.ctx, len = Math.floor(ctx.sampleRate * sec), buf = ctx.createBuffer(2, len, ctx.sampleRate);
    for (let c = 0; c < 2; c++) { const d = buf.getChannelData(c); for (let i = 0; i < len; i++) d[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / len, 2.6); }
    return buf;
  }
  gainFor() { return this.muted ? 0 : this.vol * this.vol; }
  load(song) { this.pause(); this.song = song; this.offset = 0; }
  get time() { if (!this.song) return 0; return this.playing ? clamp(this.ctx.currentTime - this.t0, 0, this.song.duration) : this.offset; }
  play() {
    if (!this.song || this.playing) return;
    this.init();
    if (this.ctx.state === 'suspended') this.ctx.resume();
    const ctx = this.ctx, s = this.song;
    // per-session bus so pause can cut every scheduled voice at once
    this.bus = ctx.createGain();
    this.tone_ = ctx.createBiquadFilter(); this.tone_.type = 'lowpass'; this.tone_.frequency.value = s.genre.busCut;
    this.bus.connect(this.tone_); this.tone_.connect(this.master);
    this.wet = ctx.createGain(); this.wet.connect(this.verb);
    this.dly = ctx.createDelay(2); this.dly.delayTime.value = s.step * 3;
    const fb = ctx.createGain(); fb.gain.value = 0.32;
    this.dly.connect(fb); fb.connect(this.dly); this.dly.connect(this.bus);
    this.t0 = ctx.currentTime + 0.06 - this.offset;
    this.nextStep = Math.ceil(this.offset / s.step - 1e-6);
    this.playing = true;
    this.tick();
    this.timer = setInterval(() => this.tick(), 25);
  }
  pause() {
    if (!this.playing) return;
    this.offset = this.time;
    this.playing = false;
    clearInterval(this.timer);
    const now = this.ctx.currentTime;
    for (const n of [this.bus, this.wet]) { n.gain.setTargetAtTime(0, now, 0.012); }
    const old = [this.bus, this.wet, this.dly, this.tone_];
    setTimeout(() => old.forEach((n) => n.disconnect()), 250);
  }
  seek(t) { const was = this.playing; this.pause(); this.offset = clamp(t, 0, this.song ? this.song.duration : 0); if (was) this.play(); }
  setVolume(v) { this.vol = v; this.apply(); }
  setMuted(m) { this.muted = m; this.apply(); }
  apply() { if (this.master) this.master.gain.setTargetAtTime(this.gainFor(), this.ctx.currentTime, 0.02); }
  tick() {
    const s = this.song, ctx = this.ctx, ahead = ctx.currentTime + 0.15;
    while (this.nextStep < s.totalSteps) {
      const st = this.nextStep;
      let t = this.t0 + st * s.step;
      if (st % 2) t += s.genre.swing * s.step;
      if (t > ahead) break;
      if (t >= ctx.currentTime - 0.02) this.playStep(st, Math.max(t, ctx.currentTime));
      this.nextStep++;
    }
  }
  playStep(st, t) {
    const s = this.song, g = s.genre, sd = s.step;
    const bar = Math.floor(st / 16), i = st % 16, sec = s.arr[bar], lv = sec.level;
    const chord = s.chords[bar % s.chords.length];
    if (sec.pad && i === 0) {
      chord.forEach((n) => this.tone(midiToFreq(n + 12), t, sd * 15, { type: g.pad, gain: 0.035, attack: sd * 5, release: sd * 8, cut: g.padCut, detunes: [-8, 8], wet: 0.7, level: lv }));
    }
    if (sec.bass && s.genre.bassPat[i]) {
      const n = chord[0] - 12 + (s.genre.bassPat[i] === 2 ? 7 : 0);
      this.tone(midiToFreq(n), t, sd * g.bassLen, { type: g.bass, gain: g.bass === 'sine' ? 0.32 : 0.16, attack: 0.008, release: 0.08, cut: 600, q: 4, level: lv });
    }
    if (sec.lead) {
      const m = s.melody[(sec.alt ? 32 : 0) + (bar % 2) * 16 + i];
      if (m != null) this.tone(midiToFreq(s.deg(m) + 12), t, sd * g.leadLen, { type: g.lead, gain: g.lead === 'sine' ? 0.09 : 0.05, attack: 0.012, release: sd * 3, cut: g.leadCut, wet: 0.35, delay: 0.25, level: lv });
    }
    if (sec.drums) {
      if (s.kick[i]) this.kick(t, lv);
      if (s.snare[i]) this.snare(t, lv * (s.snare[i] === 2 ? 0.4 : 1));
    }
    if ((sec.drums || sec.hats) && s.hat[i]) this.hat(t, lv * (i % 4 === 0 ? 1 : 0.65), s.hat[i] === 2);
  }
  tone(f, t, dur, o) {
    const ctx = this.ctx;
    const g = ctx.createGain(), flt = ctx.createBiquadFilter();
    flt.type = 'lowpass'; flt.frequency.value = o.cut || 4000; flt.Q.value = o.q || 0.7;
    const a = Math.min(o.attack || 0.01, dur * 0.9), peak = Math.max(0.0002, (o.gain || 0.1) * (o.level ?? 1)), end = t + dur + (o.release || 0.1);
    g.gain.setValueAtTime(0.0001, t);
    g.gain.linearRampToValueAtTime(peak, t + a);
    g.gain.setValueAtTime(peak, t + dur);
    g.gain.exponentialRampToValueAtTime(0.0001, end);
    flt.connect(g); g.connect(this.bus);
    if (o.wet) { const w = ctx.createGain(); w.gain.value = o.wet; g.connect(w); w.connect(this.wet); }
    if (o.delay) { const d = ctx.createGain(); d.gain.value = o.delay; g.connect(d); d.connect(this.dly); }
    for (const dt of o.detunes || [0]) {
      const osc = ctx.createOscillator(); osc.type = o.type || 'sine'; osc.frequency.value = f; osc.detune.value = dt;
      osc.connect(flt); osc.start(t); osc.stop(end + 0.05);
    }
  }
  kick(t, lv) {
    const ctx = this.ctx, o = ctx.createOscillator(), g = ctx.createGain();
    o.frequency.setValueAtTime(150, t); o.frequency.exponentialRampToValueAtTime(42, t + 0.13);
    g.gain.setValueAtTime(0.9 * lv, t); g.gain.exponentialRampToValueAtTime(0.001, t + 0.42);
    o.connect(g); g.connect(this.bus); o.start(t); o.stop(t + 0.45);
  }
  noiseHit(t, dur, type, freq, gain, wet) {
    const ctx = this.ctx, src = ctx.createBufferSource(), f = ctx.createBiquadFilter(), g = ctx.createGain();
    src.buffer = this.noise; f.type = type; f.frequency.value = freq;
    g.gain.setValueAtTime(gain, t); g.gain.exponentialRampToValueAtTime(0.0008, t + dur);
    src.connect(f); f.connect(g); g.connect(this.bus);
    if (wet) { const w = ctx.createGain(); w.gain.value = wet; g.connect(w); w.connect(this.wet); }
    src.start(t, Math.random() * 0.5); src.stop(t + dur + 0.02);
  }
  snare(t, lv) {
    this.noiseHit(t, 0.2, 'highpass', 1500, 0.28 * lv, 0.25);
    const ctx = this.ctx, o = ctx.createOscillator(), g = ctx.createGain();
    o.type = 'triangle'; o.frequency.setValueAtTime(220, t); o.frequency.exponentialRampToValueAtTime(140, t + 0.08);
    g.gain.setValueAtTime(0.25 * lv, t); g.gain.exponentialRampToValueAtTime(0.001, t + 0.12);
    o.connect(g); g.connect(this.bus); o.start(t); o.stop(t + 0.14);
  }
  hat(t, lv, open) { this.noiseHit(t, open ? 0.22 : 0.045, 'highpass', 7500, (open ? 0.07 : 0.09) * lv, 0); }
}
const engine = new Engine();

/* ======================= state ======================= */
const state = {
  queue: [], original: [], qi: -1, ctxKey: null, ctxLabel: '',
  shuffle: store.get('shuffle', false), repeat: store.get('repeat', 'off'),
  liked: new Set(store.get('liked', [])),
  playlists: store.get('playlists', []),
  recent: store.get('recent', []),
  nowOpen: store.get('nowOpen', window.innerWidth > 1100),
};
engine.vol = store.get('vol', 0.8);
const saveLiked = () => store.set('liked', [...state.liked]);
const savePlaylists = () => store.set('playlists', state.playlists);
const currentTrack = () => (state.qi >= 0 ? T(state.queue[state.qi]) : null);
const listRegistry = new Map(); // ctxKey -> track ids shown in current view

function collection(key) {
  const [kind, id] = key.split(':');
  if (kind === 'album') {
    const a = T(id); if (!a) return null; const ar = T(a.artistId);
    return { key, kind, label: a.type, title: a.title, img: cover(a.seed, GENRES[a.genre].hue), hue: GENRES[a.genre].hue, tracks: a.tracks, sub: ar.name, ref: a };
  }
  if (kind === 'mix') { const m = T(id); if (!m) return null; return { key, kind, label: 'Playlist', title: m.title, img: cover(m.seed, m.hue), hue: m.hue, tracks: m.tracks, sub: m.desc, ref: m }; }
  if (kind === 'liked') return { key, kind, label: 'Playlist', title: 'Liked Songs', liked: true, hue: 262, tracks: [...state.liked].reverse(), sub: `${state.liked.size} songs` };
  if (kind === 'playlist') {
    const p = state.playlists.find((x) => x.id === id); if (!p) return null;
    const first = p.tracks[0] && T(p.tracks[0]);
    return { key, kind, label: 'Playlist', title: p.name, img: first ? trackCover(first) : cover(hash(p.id), 262), hue: first ? GENRES[first.genre].hue : 262, tracks: p.tracks, sub: `${p.tracks.length} songs`, ref: p };
  }
  if (kind === 'artist') {
    const a = T(id); if (!a) return null;
    const top = a.albums.flatMap((x) => T(x).tracks).map(T).sort((x, y) => y.plays - x.plays).map((t) => t.id);
    return { key, kind, label: 'Artist', title: a.name, img: cover(a.seed, GENRES[a.genre].hue), round: true, hue: GENRES[a.genre].hue, tracks: top, sub: 'Artist', ref: a };
  }
  if (kind === 'list') return { key, kind, label: 'Search', title: 'Search results', tracks: listRegistry.get(key) || [] };
  return null;
}

/* ======================= playback control ======================= */
function playCollection(key, startId) {
  const c = collection(key); if (!c || !c.tracks.length) { toast('Nothing to play here yet'); return; }
  state.original = c.tracks.slice();
  state.ctxKey = key; state.ctxLabel = c.title;
  const startIdx = startId ? Math.max(0, state.original.indexOf(startId)) : (state.shuffle ? Math.floor(Math.random() * state.original.length) : 0);
  const first = state.original[startIdx];
  if (state.shuffle) { state.queue = [first, ...shuffled(state.original.filter((_, i) => i !== startIdx))]; state.qi = 0; }
  else { state.queue = state.original.slice(); state.qi = startIdx; }
  if (c.kind !== 'list') { state.recent = [key, ...state.recent.filter((k) => k !== key)].slice(0, 12); store.set('recent', state.recent); }
  loadCurrent(true);
}
function loadCurrent(autoplay) {
  const t = currentTrack(); if (!t) return;
  engine.load(t.song);
  if (autoplay) engine.play();
  onTrackChange();
}
function togglePlay() {
  if (!currentTrack()) { const last = state.recent[0] || 'mix:mix_fresh'; playCollection(collection(last) ? last : 'mix:mix_fresh'); return; }
  if (engine.playing) engine.pause(); else { if (engine.time >= engine.song.duration - 0.05) engine.seek(0); engine.play(); }
  refreshPlayState();
}
function next(auto) {
  if (!currentTrack()) return;
  if (auto && state.repeat === 'one') { engine.seek(0); engine.play(); refreshPlayState(); return; }
  if (state.qi < state.queue.length - 1) state.qi++;
  else if (state.repeat !== 'off' || !auto) {
    if (state.shuffle) { const cur = state.queue[state.qi]; state.queue = shuffled(state.original); if (state.queue[0] === cur && state.queue.length > 1) state.queue.push(state.queue.shift()); }
    state.qi = 0;
    if (state.repeat === 'off') { loadCurrent(false); refreshPlayState(); return; }
  } else { engine.pause(); engine.seek(0); refreshPlayState(); return; }
  loadCurrent(true);
}
function prev() {
  if (!currentTrack()) return;
  if (engine.time > 3 || state.qi === 0) { engine.seek(0); if (!engine.playing) engine.play(); refreshPlayState(); return; }
  state.qi--; loadCurrent(true);
}
function setShuffle(on) {
  state.shuffle = on; store.set('shuffle', on);
  const cur = state.queue[state.qi];
  if (cur) {
    if (on) { state.queue = [cur, ...shuffled(state.original.filter((id) => id !== cur))]; state.qi = 0; }
    else { state.queue = state.original.slice(); state.qi = Math.max(0, state.queue.indexOf(cur)); }
  }
  renderPlayerButtons(); renderNow();
  toast(on ? 'Shuffle on' : 'Shuffle off');
}
function cycleRepeat() {
  state.repeat = { off: 'all', all: 'one', one: 'off' }[state.repeat]; store.set('repeat', state.repeat);
  renderPlayerButtons();
  toast({ off: 'Repeat off', all: 'Repeat all', one: 'Repeat one' }[state.repeat]);
}
function addToQueue(id) {
  if (!currentTrack()) { state.original = [id]; state.queue = [id]; state.qi = 0; state.ctxKey = null; state.ctxLabel = 'Queue'; loadCurrent(false); toast('Added to queue'); return; }
  state.queue.splice(state.qi + 1, 0, id); state.original.push(id);
  renderNow(); toast('Added to queue');
}
function toggleLike(id) {
  if (state.liked.has(id)) { state.liked.delete(id); toast('Removed from Liked Songs'); }
  else { state.liked.add(id); toast('Added to Liked Songs'); }
  saveLiked();
  $$(`[data-act="like"][data-id="${id}"]`).forEach(setLikeBtn);
  renderLibrary();
  if (route.name === 'collection' && route.key === 'liked:') render();
}
function setLikeBtn(btn) {
  const on = state.liked.has(btn.dataset.id);
  btn.classList.toggle('liked', on); btn.innerHTML = ico(on ? 'heartFill' : 'heart');
  btn.title = on ? 'Remove from Liked Songs' : 'Save to Liked Songs';
}
const likeBtn = (id) => `<button class="icon-btn ${state.liked.has(id) ? 'liked' : ''}" data-act="like" data-id="${id}" title="${state.liked.has(id) ? 'Remove from Liked Songs' : 'Save to Liked Songs'}">${ico(state.liked.has(id) ? 'heartFill' : 'heart')}</button>`;

/* ======================= playlists ======================= */
function createPlaylist(withTrack) {
  const n = state.playlists.length + 1;
  const p = { id: 'p' + Date.now().toString(36), name: `My Playlist #${n}`, tracks: withTrack ? [withTrack] : [], created: Date.now() };
  state.playlists.unshift(p); savePlaylists(); renderLibrary();
  if (!withTrack) location.hash = `#/playlist/${p.id}`;
  else toast(`Added to ${p.name}`);
  return p;
}
function addToPlaylist(pid, tid) {
  const p = state.playlists.find((x) => x.id === pid); if (!p) return;
  if (p.tracks.includes(tid)) { toast(`Already in ${p.name}`); return; }
  p.tracks.push(tid); savePlaylists(); renderLibrary(); toast(`Added to ${p.name}`);
  if (route.key === 'playlist:' + pid) render();
}
function removeFromPlaylist(pid, tid) {
  const p = state.playlists.find((x) => x.id === pid); if (!p) return;
  p.tracks = p.tracks.filter((x) => x !== tid); savePlaylists(); renderLibrary(); render(); toast(`Removed from ${p.name}`);
}
function renamePlaylist(pid) {
  const p = state.playlists.find((x) => x.id === pid); if (!p) return;
  const name = prompt('Playlist name', p.name);
  if (name && name.trim()) { p.name = name.trim().slice(0, 100); savePlaylists(); renderLibrary(); render(); }
}
function deletePlaylist(pid) {
  const p = state.playlists.find((x) => x.id === pid); if (!p) return;
  if (!confirm(`Delete "${p.name}"?`)) return;
  state.playlists = state.playlists.filter((x) => x !== p); savePlaylists(); renderLibrary();
  toast('Playlist deleted'); location.hash = '#/library';
}

/* ======================= rendering: shared bits ======================= */
const view = $('#view'), main = $('#main');
function artFor(c, cls = '') { return c.liked ? `<div class="liked-art ${cls}">${ico('heartFill')}</div>` : `<img class="${cls}" src="${c.img}" alt="" loading="lazy">`; }
function fab(key, big) { return `<button class="play-fab ${big ? 'big' : ''}" data-act="play-collection" data-key="${key}" aria-label="Play">${ico('play')}</button>`; }
function tile(c) {
  const href = c.kind === 'liked' ? '#/liked' : `#/${c.kind}/${c.key.split(':')[1]}`;
  return `<a class="tile ${c.round ? 'round' : ''}" href="${href}"><div class="art">${artFor(c)}${fab(c.key)}</div><div class="t-name">${esc(c.title)}</div><div class="t-sub">${esc(c.round ? 'Artist' : c.kind === 'album' ? `${c.ref.year} • ${c.sub}` : c.sub)}</div></a>`;
}
function shelf(title, items, sub) { return `<section class="section"><div class="section-head"><h2>${title}</h2>${sub ? `<span class="sub">${sub}</span>` : ''}</div><div class="shelf">${items.join('')}</div></section>`; }
function trackRows(ids, ctxKey, opts = {}) {
  listRegistry.set(ctxKey, ids);
  const rows = ids.map((id, i) => {
    const t = T(id); if (!t) return ''; const ar = artistOf(t), al = albumOf(t);
    return `<div class="row" data-act="play-track" data-id="${t.id}" data-ctx="${ctxKey}">
      <div class="c-num"><span class="n">${i + 1}</span><span class="pi">${ico('play')}</span>${EQ}</div>
      <div class="c-title">${opts.cover !== false ? `<img src="${trackCover(t)}" alt="" loading="lazy">` : ''}<div><div class="tt">${esc(t.title)}</div>${opts.artist !== false ? `<a class="sub" href="#/artist/${ar.id}">${esc(ar.name)}</a>` : opts.plays ? `<span class="sub">${t.plays.toLocaleString()} plays</span>` : ''}</div></div>
      <div class="c-album"><a href="#/album/${al.id}">${esc(al.title)}</a></div>
      <div class="c-like">${likeBtn(t.id)}</div>
      <div class="c-dur">${fmt(t.duration)}</div>
      <div class="c-more"><button class="icon-btn" data-act="more" data-id="${t.id}" data-ctx="${ctxKey}" aria-label="More options">${ico('more')}</button></div>
    </div>`;
  }).join('');
  return `<div class="tracks ${opts.album === false ? 'no-album' : ''}">${opts.head !== false ? `<div class="thead"><div class="c-num">#</div><div>Title</div><div class="c-album">Album</div><div></div><div class="c-dur">${ico('clock')}</div><div></div></div>` : ''}${rows}</div>`;
}

/* ======================= views ======================= */
let route = { name: 'home' };
function parseRoute() {
  const parts = location.hash.replace(/^#\/?/, '').split('/').map(decodeURIComponent);
  const [a, b] = parts;
  if (a === 'search') return { name: 'search', q: b || '' };
  if (a === 'library') return { name: 'library' };
  if (a === 'liked') return { name: 'collection', key: 'liked:' };
  if (['album', 'artist', 'mix', 'playlist'].includes(a) && b) return { name: 'collection', key: `${a}:${b}` };
  if (a === 'genre' && GENRES[b]) return { name: 'genre', genre: b };
  return { name: 'home' };
}
function render() {
  closeMenu();
  route = parseRoute();
  listRegistry.clear();
  const fn = { home: renderHome, search: renderSearch, collection: renderCollection, library: renderLibraryPage, genre: renderGenre }[route.name];
  fn();
  $$('[data-route]').forEach((a) => a.classList.toggle('active', a.dataset.route === route.name));
  $$('.lib-item').forEach((a) => a.classList.toggle('active', a.dataset.key === route.key));
  renderIcons(view);
  refreshPlayState();
}
function setHue(h) { main.style.setProperty('--hue', h); }

function renderHome() {
  setHue(262);
  const hr = new Date().getHours();
  const greet = hr < 5 ? 'Good night' : hr < 12 ? 'Good morning' : hr < 18 ? 'Good afternoon' : 'Good evening';
  const quickKeys = [...new Set([...(state.liked.size ? ['liked:'] : []), ...state.recent, ...state.playlists.map((p) => 'playlist:' + p.id), 'mix:mix_focus', 'mix:mix_drive', 'mix:mix_lofi', 'album:' + DB.albums[0].id, 'mix:mix_synth', 'mix:mix_fresh'])].map(collection).filter(Boolean).slice(0, 8);
  const quick = quickKeys.map((c) => `<a class="quick-tile" href="${c.kind === 'liked' ? '#/liked' : `#/${c.kind}/${c.key.split(':')[1]}`}">${artFor(c)}<span class="qt-name">${esc(c.title)}</span>${fab(c.key)}</a>`).join('');
  const recent = state.recent.map(collection).filter(Boolean);
  const albumsNew = DB.albums.slice().sort((a, b) => b.year - a.year || a.seed - b.seed).slice(0, 10).map((a) => collection('album:' + a.id));
  const genreMixes = DB.mixes.filter((m) => m.genre).map((m) => collection('mix:' + m.id));
  const editorial = DB.mixes.filter((m) => !m.genre).map((m) => collection('mix:' + m.id));
  const artists = DB.artists.slice().sort((a, b) => b.listeners - a.listeners).map((a) => collection('artist:' + a.id));
  view.innerHTML = `<div class="page">
    <h1 class="greet">${greet}</h1>
    <div class="quick">${quick}</div>
    ${recent.length ? shelf('Recently played', recent.slice(0, 8).map(tile)) : ''}
    ${shelf('Made for you', genreMixes.map(tile))}
    ${shelf('Popular artists', artists.map(tile))}
    ${shelf('New releases', albumsNew.map(tile))}
    ${shelf('Moods &amp; moments', editorial.map(tile))}
  </div>`;
}

function renderSearch() {
  setHue(220);
  view.innerHTML = `<div class="page flat">
    <label class="search-bar">${ico('search')}<input id="q" type="search" placeholder="What do you want to listen to?" value="${esc(route.q)}" autocomplete="off" spellcheck="false"></label>
    <div id="sres"></div></div>`;
  const input = $('#q');
  input.addEventListener('input', () => { history.replaceState(null, '', '#/search' + (input.value ? '/' + encodeURIComponent(input.value) : '')); route.q = input.value; renderResults(); });
  renderResults();
  if (window.innerWidth > 760 || !route.q) input.focus({ preventScroll: true });
}
function renderResults() {
  const box = $('#sres'); const q = route.q.trim().toLowerCase();
  listRegistry.clear();
  if (!q) {
    box.innerHTML = `<h2 style="margin:8px 0 16px">Browse all</h2><div class="genres">${Object.entries(GENRES).map(([k, g]) => {
      const sample = DB.albums.find((a) => a.genre === k);
      return `<a class="genre" href="#/genre/${k}" style="background:hsl(${g.hue} 60% 42%)">${g.name}<img src="${cover(sample.seed, g.hue)}" alt=""></a>`;
    }).join('')}${DB.mixes.filter((m) => !m.genre).map((m) => `<a class="genre" href="#/mix/${m.id}" style="background:hsl(${m.hue} 55% 38%)">${m.title}<img src="${cover(m.seed, m.hue)}" alt=""></a>`).join('')}</div>`;
    return;
  }
  const match = (s) => s.toLowerCase().includes(q);
  const tracks = DB.tracks.filter((t) => match(t.title) || match(artistOf(t).name) || match(albumOf(t).title) || match(GENRES[t.genre].name)).sort((a, b) => (match(b.title) - match(a.title)) || b.plays - a.plays);
  const artists = DB.artists.filter((a) => match(a.name) || match(GENRES[a.genre].name));
  const albums = DB.albums.filter((a) => match(a.title) || match(T(a.artistId).name));
  const mixes = DB.mixes.filter((m) => match(m.title) || match(m.desc));
  if (!tracks.length && !artists.length && !albums.length && !mixes.length) {
    box.innerHTML = `<div class="empty">${ico('search')}<h3>No results found for “${esc(route.q)}”</h3><p>Check your spelling, or try a genre like “ambient” or “house”.</p></div>`;
    renderIcons(box); return;
  }
  let top;
  if (artists.length && (match(artists[0].name))) top = collection('artist:' + artists[0].id);
  else if (albums.length && match(albums[0].title)) top = collection('album:' + albums[0].id);
  else if (tracks.length) { const t = tracks[0]; top = { key: 'track:' + t.id, title: t.title, img: trackCover(t), sub: artistOf(t).name, label: 'Song', track: t }; }
  else if (mixes.length) top = collection('mix:' + mixes[0].id);
  else top = collection('artist:' + artists[0].id);
  const topHref = top.track ? `#/album/${top.track.albumId}` : `#/${top.kind}/${top.key.split(':')[1]}`;
  const topFab = top.track ? `<button class="play-fab" data-act="play-track" data-id="${top.track.id}" data-ctx="list:songs" aria-label="Play">${ico('play')}</button>` : fab(top.key);
  const songIds = tracks.slice(0, 50).map((t) => t.id);
  if (top.track && !songIds.includes(top.track.id)) songIds.unshift(top.track.id);
  box.innerHTML = `<div class="results">
      <section><div class="section-head"><h2>Top result</h2></div>
        <a class="top-result ${top.round ? 'round' : ''}" href="${topHref}"><img src="${top.img}" alt=""><div class="tr-name">${esc(top.title)}</div><div class="tr-sub">${esc(top.round ? '' : top.sub)}<span class="tag">${top.label}</span></div>${topFab}</a></section>
      <section><div class="section-head"><h2>Songs</h2></div>${trackRows(songIds.slice(0, 4), 'list:top4', { album: false, head: false })}</section>
    </div>
    ${tracks.length > 4 ? `<section class="section"><div class="section-head"><h2>All songs</h2><span class="sub">${tracks.length}</span></div>${trackRows(songIds, 'list:songs')}</section>` : ''}
    ${artists.length ? shelf('Artists', artists.map((a) => tile(collection('artist:' + a.id)))) : ''}
    ${albums.length ? shelf('Albums', albums.map((a) => tile(collection('album:' + a.id)))) : ''}
    ${mixes.length ? shelf('Playlists', mixes.map((m) => tile(collection('mix:' + m.id)))) : ''}`;
  listRegistry.set('list:top4', songIds);
  renderIcons(box); refreshPlayState();
}

function renderGenre() {
  const g = GENRES[route.genre]; setHue(g.hue);
  const artists = DB.artists.filter((a) => a.genre === route.genre);
  const albums = DB.albums.filter((a) => a.genre === route.genre);
  view.innerHTML = `<div class="page"><h1 class="greet" style="font-size:56px;letter-spacing:-.03em">${g.name}</h1>
    ${shelf('Start here', [tile(collection('mix:mix_' + route.genre))])}
    ${shelf('Artists', artists.map((a) => tile(collection('artist:' + a.id))))}
    ${shelf('Albums', albums.map((a) => tile(collection('album:' + a.id))))}</div>`;
}

function renderCollection() {
  const c = collection(route.key);
  if (!c) { view.innerHTML = `<div class="page"><div class="empty">${ico('music')}<h3>Not found</h3><p>This page doesn’t exist or was deleted.</p><p><a class="pill-btn" href="#/home">Go home</a></p></div></div>`; return; }
  setHue(c.hue);
  const total = c.tracks.reduce((s, id) => s + (T(id)?.duration || 0), 0);
  let meta = '', desc = '', extra = '', actions = '', body = '';
  const own = c.kind === 'playlist';
  if (c.kind === 'album') {
    const ar = T(c.ref.artistId);
    meta = `<img src="${cover(ar.seed, GENRES[ar.genre].hue)}" alt="" style="width:24px;height:24px;border-radius:50%;display:inline-block;vertical-align:middle;margin-right:6px"><a href="#/artist/${ar.id}"><b>${esc(ar.name)}</b></a> • ${c.ref.year} • ${c.tracks.length} songs, ${fmtLong(total)}`;
    body = trackRows(c.tracks, c.key, { cover: false, album: false });
    const more = ar.albums.filter((id) => id !== c.ref.id).map((id) => tile(collection('album:' + id)));
    extra = `<div class="muted" style="font-size:13px;margin:28px 0 0">© ${c.ref.year} ${esc(ar.name)} • Generated live with Web Audio</div>${more.length ? shelf(`More by ${esc(ar.name)}`, more) : ''}`;
  } else if (c.kind === 'artist') {
    const a = c.ref;
    meta = `${a.listeners.toLocaleString()} monthly listeners`;
    body = `<div class="section-head"><h2>Popular</h2></div>${trackRows(c.tracks.slice(0, 5), c.key, { artist: false, plays: true })}`;
    extra = shelf('Discography', a.albums.map((id) => tile(collection('album:' + id))))
      + shelf('Fans also like', DB.artists.filter((x) => x.genre === a.genre && x !== a).concat(DB.artists.filter((x) => x.genre !== a.genre).slice(0, 4)).slice(0, 5).map((x) => tile(collection('artist:' + x.id))))
      + `<section class="section"><div class="section-head"><h2>About</h2></div><div class="np-card" style="max-width:640px"><div class="facts">${esc(a.name)} makes ${GENRES[a.genre].name.toLowerCase()} — every note you hear is composed and synthesized in your browser the moment you press play.</div></div></section>`;
  } else {
    if (c.kind === 'mix') desc = `<div class="desc">${esc(c.sub)}</div>`;
    meta = `<b>Wavelet</b> • ${c.tracks.length} songs${c.tracks.length ? ', ' + fmtLong(total) : ''}`;
    if (own || c.kind === 'liked') meta = `<b>You</b> • ${c.tracks.length} songs${c.tracks.length ? ', ' + fmtLong(total) : ''}`;
    body = c.tracks.length ? trackRows(c.tracks, c.key) : `<div class="empty">${ico(c.kind === 'liked' ? 'heart' : 'music')}<h3>${c.kind === 'liked' ? 'Songs you like will appear here' : 'Let’s find something for your playlist'}</h3><p>${c.kind === 'liked' ? 'Save songs by tapping the heart icon.' : 'Use the ••• menu on any song to add it here.'}</p><p><a class="pill-btn" href="#/search">Find songs</a></p></div>`;
    if (own) {
      const inP = new Set(c.tracks);
      const recs = shuffled(DB.tracks.filter((t) => !inP.has(t.id)), rng(hash(c.ref.id + c.tracks.length))).slice(0, 5);
      extra = `<section class="section"><div class="section-head"><h2>Recommended</h2><span class="sub">Based on what’s in this playlist</span></div>
        ${recs.map((t) => `<div class="row" style="grid-template-columns:minmax(0,1fr) auto" data-act="play-track" data-id="${t.id}" data-ctx="list:recs"><div class="c-title"><img src="${trackCover(t)}" alt=""><div><div class="tt">${esc(t.title)}</div><span class="sub">${esc(artistOf(t).name)}</span></div></div><button class="pill-btn" data-act="add-rec" data-pid="${c.ref.id}" data-id="${t.id}">Add</button></div>`).join('')}</section>`;
      listRegistry.set('list:recs', recs.map((t) => t.id));
    }
  }
  if (own) actions = `<button class="icon-btn" data-act="rename-pl" data-pid="${c.ref.id}" title="Rename">${ico('edit')}</button><button class="icon-btn" data-act="delete-pl" data-pid="${c.ref.id}" title="Delete playlist">${ico('trash')}</button>`;
  else if (c.kind === 'album') actions = `<button class="icon-btn" data-act="like-all" data-key="${c.key}" title="Save all to Liked Songs">${ico('heart')}</button>`;
  view.innerHTML = `
    <header class="hero">${artFor(c, 'cover' + (c.round ? ' round' : ''))}<div><div class="kind">${c.kind === 'playlist' || c.kind === 'liked' ? 'Playlist' : c.label}</div>
      <h1 class="${own ? 'editable' : ''}" ${own ? `data-act="rename-pl" data-pid="${c.ref.id}" title="Click to rename"` : ''}>${esc(c.title)}</h1>${desc}<div class="meta">${meta}</div></div></header>
    <div class="actions">${c.tracks.length ? fab(c.key, true) : ''}<button class="icon-btn ${state.shuffle ? 'on' : ''}" data-act="shuffle-toggle" title="Shuffle">${ico('shuffle')}</button>${actions}</div>
    <div class="body">${body}${extra}</div>`;
}

function renderLibraryPage() {
  setHue(262);
  const items = libraryItems();
  view.innerHTML = `<div class="page flat"><div class="section-head"><h2 style="font-size:28px">Your Library</h2><button class="pill-btn" data-act="create-pl">${'+ New playlist'}</button></div>
    <div style="margin-top:10px">${items.map(libItemHTML).join('')}</div></div>`;
}

/* ======================= sidebar library ======================= */
function libraryItems() {
  const items = [collection('liked:')];
  state.playlists.forEach((p) => items.push(collection('playlist:' + p.id)));
  const seen = new Set(items.map((c) => c.key));
  state.recent.forEach((k) => { if (!seen.has(k)) { const c = collection(k); if (c) { items.push(c); seen.add(k); } } });
  return items;
}
function libItemHTML(c) {
  const href = c.kind === 'liked' ? '#/liked' : `#/${c.kind}/${c.key.split(':')[1]}`;
  const sub = c.kind === 'liked' ? `Playlist • ${state.liked.size} songs` : c.kind === 'playlist' ? `Playlist • You` : c.kind === 'artist' ? 'Artist' : c.kind === 'album' ? `${c.label} • ${c.sub}` : 'Playlist • Wavelet';
  return `<a class="lib-item ${c.round ? 'round' : ''} ${state.ctxKey === c.key ? 'now' : ''}" data-key="${c.key}" href="${href}">${artFor(c)}<div class="li-text"><div class="li-name">${esc(c.title)}</div><div class="li-sub">${esc(sub)}</div></div></a>`;
}
function renderLibrary() {
  $('#libList').innerHTML = libraryItems().map(libItemHTML).join('');
  $$('.lib-item').forEach((a) => a.classList.toggle('active', a.dataset.key === route.key));
  if (route.name === 'library') renderLibraryPage();
}

/* ======================= player bar & now playing ======================= */
const seekEl = $('#seek'), volEl = $('#vol');
let seeking = false;
function onTrackChange() {
  const t = currentTrack();
  const left = $('#plLeft');
  $('#app').classList.toggle('has-track', !!t);
  if (!t) { left.innerHTML = ''; return; }
  const ar = artistOf(t);
  left.innerHTML = `<a href="#/album/${t.albumId}"><img src="${trackCover(t)}" alt=""></a><div class="text"><div class="np-t"><a href="#/album/${t.albumId}">${esc(t.title)}</a></div><div class="np-a"><a href="#/artist/${ar.id}">${esc(ar.name)}</a></div></div>${likeBtn(t.id)}<button class="play-btn mobile-play" data-act="toggle-play" aria-label="Play/pause" style="margin-left:auto">${ico(engine.playing ? 'pause' : 'play')}</button>`;
  $('#tDur').textContent = fmt(t.duration);
  document.title = `${t.title} • ${ar.name} — Wavelet`;
  if ('mediaSession' in navigator) {
    navigator.mediaSession.metadata = new MediaMetadata({ title: t.title, artist: ar.name, album: albumOf(t).title });
  }
  renderNow(); renderLibrary(); refreshPlayState();
}
function refreshPlayState() {
  const t = currentTrack(), playing = engine.playing;
  $('#btnPlay').innerHTML = ico(playing ? 'pause' : 'play');
  $('#btnPlay').setAttribute('aria-label', playing ? 'Pause' : 'Play');
  $$('.mobile-play').forEach((b) => (b.innerHTML = ico(playing ? 'pause' : 'play')));
  $$('.row').forEach((r) => { const on = t && r.dataset.id === t.id && (r.dataset.ctx === state.ctxKey || r.dataset.ctx?.startsWith('list:') || !state.ctxKey || state.ctxKey.startsWith('list:')); r.classList.toggle('playing', !!on); r.classList.toggle('live', !!on && playing); });
  $$('.play-fab').forEach((b) => {
    const on = b.dataset.key && b.dataset.key === state.ctxKey && playing;
    b.classList.toggle('is-playing', !!on); b.innerHTML = ico(on ? 'pause' : 'play');
  });
  if ('mediaSession' in navigator) navigator.mediaSession.playbackState = t ? (playing ? 'playing' : 'paused') : 'none';
  if (!playing) document.title = t ? `${t.title} • ${artistOf(t).name} — Wavelet` : 'Wavelet — music, made live';
}
function renderPlayerButtons() {
  $('#btnShuffle').classList.toggle('on', state.shuffle);
  $$('[data-act="shuffle-toggle"]').forEach((b) => b.classList.toggle('on', state.shuffle));
  const rb = $('#btnRepeat');
  rb.classList.toggle('on', state.repeat !== 'off');
  rb.innerHTML = ico('repeat') + (state.repeat === 'one' ? '<span class="badge">1</span>' : '');
  rb.title = { off: 'Enable repeat', all: 'Enable repeat one', one: 'Disable repeat' }[state.repeat];
  const v = engine.muted ? 0 : engine.vol;
  $('#btnMute').innerHTML = ico(v === 0 ? 'mute' : v < 0.5 ? 'volLow' : 'vol');
  volEl.value = Math.round(v * 100); volEl.style.setProperty('--p', v * 100 + '%');
  $('#btnNow').classList.toggle('on', state.nowOpen);
}
function renderNow() {
  const panel = $('#nowPanel');
  panel.hidden = !state.nowOpen;
  if (!state.nowOpen) return;
  const t = currentTrack(), body = $('#npBody');
  $('#npSource').textContent = t ? (state.ctxLabel || 'Now playing') : 'Now playing';
  if (!t) { body.innerHTML = `<div class="empty">${ico('music')}<h3>Nothing playing</h3><p>Pick something from Home or Search.</p></div>`; renderIcons(body); return; }
  const ar = artistOf(t), s = t.song;
  const upcoming = state.queue.slice(state.qi + 1, state.qi + 31);
  body.innerHTML = `
    <div class="np-art"><img src="${trackCover(t)}" alt=""><canvas id="viz"></canvas></div>
    <div class="np-title"><div style="min-width:0"><h3><a href="#/album/${t.albumId}">${esc(t.title)}</a></h3><a class="muted" href="#/artist/${ar.id}">${esc(ar.name)}</a></div>${likeBtn(t.id)}</div>
    <div class="np-card"><h4>About this track</h4><div class="facts">${GENRES[t.genre].name} • ${s.bpm} BPM • ${s.keyName}<br>${t.plays.toLocaleString()} plays • from <a href="#/album/${t.albumId}">${esc(albumOf(t).title)}</a></div></div>
    <div class="np-card"><h4>Next in queue</h4>${upcoming.length ? upcoming.map((id, i) => { const q = T(id); return `<div class="q-item" data-act="jump" data-i="${state.qi + 1 + i}"><img src="${trackCover(q)}" alt=""><div style="min-width:0"><div class="tt">${esc(q.title)}</div><div class="sub">${esc(artistOf(q).name)}</div></div></div>`; }).join('') : `<div class="facts">${state.repeat === 'all' ? 'Repeating from the top.' : 'End of queue.'}</div>`}</div>`;
}
function tickUI() {
  const t = currentTrack();
  if (t) {
    const cur = engine.time;
    if (!seeking) { seekEl.value = Math.round((cur / t.duration) * 1000); seekEl.style.setProperty('--p', (cur / t.duration) * 100 + '%'); $('#tCur').textContent = fmt(cur); }
    if (engine.playing && cur >= t.duration - 0.01) next(true);
    drawViz();
  }
  requestAnimationFrame(tickUI);
}
const vizData = new Uint8Array(64);
function drawViz() {
  const c = document.getElementById('viz');
  if (!c || !engine.analyser) return;
  const w = (c.width = c.clientWidth * devicePixelRatio), h = (c.height = c.clientHeight * devicePixelRatio);
  const g = c.getContext('2d');
  engine.analyser.getByteFrequencyData(vizData);
  const n = 40, bw = w / n;
  const grad = g.createLinearGradient(0, h, 0, 0);
  grad.addColorStop(0, 'rgba(167,139,250,.0)'); grad.addColorStop(1, 'rgba(255,255,255,.85)');
  g.fillStyle = grad;
  for (let i = 0; i < n; i++) {
    const v = engine.playing ? vizData[Math.floor((i / n) * 48)] / 255 : 0;
    const bh = Math.max(2, v * v * h);
    g.fillRect(i * bw + bw * 0.2, h - bh, bw * 0.6, bh);
  }
}

/* ======================= menu & toast ======================= */
const menu = $('#menu');
function openMenu(btn) {
  const id = btn.dataset.id, ctx = btn.dataset.ctx || '', t = T(id);
  const inPl = ctx.startsWith('playlist:') ? ctx.split(':')[1] : null;
  menu.innerHTML = `
    <button data-act="m-queue" data-id="${id}">${ico('queue')}Add to queue</button>
    <button data-act="like" data-id="${id}">${ico(state.liked.has(id) ? 'heartFill' : 'heart')}${state.liked.has(id) ? 'Remove from Liked Songs' : 'Save to Liked Songs'}</button>
    ${inPl ? `<button data-act="m-remove" data-id="${id}" data-pid="${inPl}">${ico('trash')}Remove from this playlist</button>` : ''}
    <hr><div class="label">Add to playlist</div>
    <button data-act="m-newpl" data-id="${id}">${ico('plus')}New playlist</button>
    ${state.playlists.map((p) => `<button data-act="m-addpl" data-id="${id}" data-pid="${p.id}">${ico('music')}${esc(p.name)}</button>`).join('')}
    <hr>
    <a href="#/artist/${t.artistId}">${ico('user')}Go to artist</a>
    <a href="#/album/${t.albumId}">${ico('album')}Go to album</a>`;
  menu.hidden = false;
  const r = btn.getBoundingClientRect(), mw = menu.offsetWidth, mh = menu.offsetHeight;
  menu.style.left = clamp(r.right - mw, 8, innerWidth - mw - 8) + 'px';
  menu.style.top = (r.bottom + mh + 8 > innerHeight ? Math.max(8, r.top - mh - 4) : r.bottom + 4) + 'px';
}
function closeMenu() { menu.hidden = true; }
let toastTimer;
function toast(msg) { const el = $('#toast'); el.textContent = msg; el.classList.add('show'); clearTimeout(toastTimer); toastTimer = setTimeout(() => el.classList.remove('show'), 1800); }
function renderIcons(root = document) { $$('[data-icon]', root).forEach((el) => { el.innerHTML = ICON[el.dataset.icon]; el.removeAttribute('data-icon'); }); }

/* ======================= events ======================= */
document.addEventListener('click', (e) => {
  const el = e.target.closest('[data-act]');
  if (!el) { if (!e.target.closest('#menu')) closeMenu(); return; }
  // links inside a clickable row navigate instead of playing
  if (e.target.closest('a') && el.contains(e.target.closest('a')) && el.dataset.act === 'play-track') return;
  const act = el.dataset.act, id = el.dataset.id;
  if (!el.closest('#menu') && act !== 'more') closeMenu();
  switch (act) {
    case 'play-collection': {
      e.preventDefault(); e.stopPropagation();
      const key = el.dataset.key;
      if (state.ctxKey === key && currentTrack()) togglePlay(); else playCollection(key);
      break;
    }
    case 'play-track': {
      e.preventDefault();
      const ctx = el.dataset.ctx, t = currentTrack();
      if (t && t.id === id && (state.ctxKey === ctx || ctx.startsWith('list:'))) { togglePlay(); break; }
      if (ctx.startsWith('list:')) {
        const ids = listRegistry.get(ctx) || [id];
        state.original = ids.slice(); state.ctxKey = ctx; state.ctxLabel = route.name === 'search' ? 'Search' : 'Recommended';
        const idx = Math.max(0, ids.indexOf(id));
        if (state.shuffle) { state.queue = [id, ...shuffled(ids.filter((x) => x !== id))]; state.qi = 0; } else { state.queue = ids.slice(); state.qi = idx; }
        loadCurrent(true);
      } else playCollection(ctx, id);
      break;
    }
    case 'toggle-play': togglePlay(); break;
    case 'like': e.preventDefault(); e.stopPropagation(); toggleLike(id); if (el.closest('#menu')) closeMenu(); break;
    case 'like-all': { const c = collection(el.dataset.key); c.tracks.forEach((x) => state.liked.add(x)); saveLiked(); render(); renderLibrary(); toast(`Saved ${c.tracks.length} songs to Liked Songs`); break; }
    case 'more': e.stopPropagation(); if (!menu.hidden && menu.dataset.for === id) { closeMenu(); break; } menu.dataset.for = id; openMenu(el); break;
    case 'm-queue': addToQueue(id); closeMenu(); break;
    case 'm-newpl': createPlaylist(id); closeMenu(); break;
    case 'm-addpl': addToPlaylist(el.dataset.pid, id); closeMenu(); break;
    case 'm-remove': removeFromPlaylist(el.dataset.pid, id); closeMenu(); break;
    case 'add-rec': e.stopPropagation(); addToPlaylist(el.dataset.pid, id); break;
    case 'create-pl': createPlaylist(); break;
    case 'rename-pl': renamePlaylist(el.dataset.pid); break;
    case 'delete-pl': deletePlaylist(el.dataset.pid); break;
    case 'shuffle-toggle': setShuffle(!state.shuffle); break;
    case 'toggle-now': state.nowOpen = !state.nowOpen; store.set('nowOpen', state.nowOpen); renderNow(); renderPlayerButtons(); break;
    case 'jump': state.qi = +el.dataset.i; loadCurrent(true); break;
  }
});
$('#btnPlay').onclick = togglePlay;
$('#btnNext').onclick = () => next(false);
$('#btnPrev').onclick = prev;
$('#btnShuffle').onclick = () => setShuffle(!state.shuffle);
$('#btnRepeat').onclick = cycleRepeat;
$('#btnMute').onclick = () => { if (engine.vol === 0) { engine.setVolume(0.5); engine.setMuted(false); } else engine.setMuted(!engine.muted); renderPlayerButtons(); };
volEl.oninput = () => { engine.setMuted(false); engine.setVolume(volEl.value / 100); store.set('vol', engine.vol); renderPlayerButtons(); };
seekEl.oninput = () => { seeking = true; const t = currentTrack(); if (!t) return; const v = (seekEl.value / 1000) * t.duration; $('#tCur').textContent = fmt(v); seekEl.style.setProperty('--p', seekEl.value / 10 + '%'); };
seekEl.onchange = () => { const t = currentTrack(); seeking = false; if (!t) return; engine.seek((seekEl.value / 1000) * t.duration); };
// tap on mini player (mobile) opens the full now-playing view
$('#plLeft').addEventListener('click', (e) => { if (window.innerWidth <= 760 && !e.target.closest('button') && !e.target.closest('a')) { state.nowOpen = true; renderNow(); } });
main.addEventListener('scroll', () => main.classList.toggle('scrolled', main.scrollTop > 40), { passive: true });
window.addEventListener('hashchange', () => { render(); main.scrollTop = 0; if (window.innerWidth <= 760 && state.nowOpen) { state.nowOpen = false; renderNow(); } });
window.addEventListener('resize', closeMenu);
main.addEventListener('scroll', closeMenu, { passive: true });
document.addEventListener('keydown', (e) => {
  if (e.target.matches('input[type="search"], input[type="text"], textarea')) return;
  if (e.code === 'Space') { e.preventDefault(); togglePlay(); }
  else if (e.key === 'ArrowRight' && e.shiftKey) next(false);
  else if (e.key === 'ArrowLeft' && e.shiftKey) prev();
  else if (e.key === 'ArrowRight' && currentTrack()) engine.seek(engine.time + 5);
  else if (e.key === 'ArrowLeft' && currentTrack()) engine.seek(engine.time - 5);
  else if (e.key.toLowerCase() === 'm') { engine.setMuted(!engine.muted); renderPlayerButtons(); }
  else if (e.key.toLowerCase() === 's' && !e.metaKey && !e.ctrlKey) setShuffle(!state.shuffle);
  else if (e.key === '/') { e.preventDefault(); location.hash = '#/search'; }
  else if (e.key === 'Escape') closeMenu();
});
if ('mediaSession' in navigator) {
  const ms = navigator.mediaSession;
  ms.setActionHandler('play', () => { if (!engine.playing) togglePlay(); });
  ms.setActionHandler('pause', () => { if (engine.playing) togglePlay(); });
  ms.setActionHandler('nexttrack', () => next(false));
  ms.setActionHandler('previoustrack', prev);
}

/* ======================= boot ======================= */
renderIcons();
renderLibrary();
renderPlayerButtons();
render();
// restore the last thing played (paused) so the player bar isn't empty
(() => {
  const last = state.recent.map(collection).find(Boolean);
  if (last && last.tracks.length) {
    state.original = last.tracks.slice(); state.queue = last.tracks.slice(); state.qi = 0; state.ctxKey = last.key; state.ctxLabel = last.title;
    loadCurrent(false);
  } else renderNow();
})();
requestAnimationFrame(tickUI);
