/* Type High — game content.
 *
 * Everything a designer would want to tune lives here, not in the engine:
 * the woodblocks (art + carve order), the people, the commissions they bring
 * (each with texts from plain to inflammatory), and the shop's economy.
 *
 * Money is counted in pence (12d = 1s, 20s = £1).
 * Block art is drawn in a 200×300 viewBox. Each block is a list of carve
 * regions, cut in order at the bench; `cx`/`cy` is where its carve mark sits.
 * Shapes filled with PAPER are the white the cutter takes away.
 */
(function(){
  "use strict";

  const PAPER = '#ececec';

  function star(cx, cy, ro, ri, n){
    const pts = [];
    for(let i = 0; i < n * 2; i++){
      const r = i % 2 ? ri : ro;
      const a = -Math.PI / 2 + i * Math.PI / n;
      pts.push((cx + r * Math.cos(a)).toFixed(1) + ',' + (cy + r * Math.sin(a)).toFixed(1));
    }
    return '<polygon points="' + pts.join(' ') + '"/>';
  }
  function rays(cx, cy, r1, r2, n, halfWidth){
    let s = '';
    for(let i = 0; i < n; i++){
      const a = i * 2 * Math.PI / n;
      const p = (r, t) => (cx + r * Math.cos(t)).toFixed(1) + ',' + (cy + r * Math.sin(t)).toFixed(1);
      s += '<polygon points="' + p(r1, a - halfWidth) + ' ' + p(r2, a) + ' ' + p(r1, a + halfWidth) + '"/>';
    }
    return s;
  }
  function leaves(points){
    return points.map(([x, y, rot]) =>
      '<ellipse cx="' + x + '" cy="' + y + '" rx="8" ry="3.5" transform="rotate(' + rot + ' ' + x + ' ' + y + ')"/>'
    ).join('');
  }
  const thick = (x1, y1, x2, y2, w) =>
    '<line x1="' + x1 + '" y1="' + y1 + '" x2="' + x2 + '" y2="' + y2 + '" stroke="currentColor" stroke-width="' + w + '" stroke-linecap="round"/>';

  /* ---------------- the woodblocks ----------------
   * Whole blocks for emblems and scenes. Figures are built from parts: see FIGURE. */
  const BLOCKS = {
    sun: {
      name: 'Sun, Moon & Stars',
      short: 'sun and moon',
      regions: [
        { cx:100, cy:100, art:'<circle cx="100" cy="100" r="38"/><circle cx="88" cy="92" r="5" fill="' + PAPER + '"/><circle cx="112" cy="92" r="5" fill="' + PAPER + '"/><path d="M86,114 Q100,124 114,114" fill="none" stroke="' + PAPER + '" stroke-width="3"/>' },
        { cx:100, cy:46,  art:rays(100, 100, 44, 68, 12, 0.12) },
        { cx:72,  cy:236, art:'<circle cx="100" cy="226" r="36"/><circle cx="116" cy="216" r="30" fill="' + PAPER + '"/>' },
        { cx:160, cy:184, art:star(40,190,11,4,5) + star(160,184,11,4,5) + star(152,270,8,3,5) + star(36,270,8,3,5) }
      ]
    },

    arms: {
      name: 'The Arms of Authority',
      short: 'coat of arms',
      regions: [
        { cx:100, cy:38,  art:'<polygon points="62,54 62,22 80,38 100,12 120,38 138,22 138,54"/>' },
        { cx:70,  cy:96,  art:'<path d="M52,62 L148,62 L148,150 Q148,214 100,244 Q52,214 52,150 Z"/>' },
        { cx:100, cy:120, art:'<rect x="92" y="62" width="16" height="174" fill="' + PAPER + '"/><rect x="52" y="112" width="96" height="16" fill="' + PAPER + '"/>' },
        { cx:30,  cy:150, art:'<path d="M44,70 Q18,150 70,250" fill="none" stroke="currentColor" stroke-width="4"/><path d="M156,70 Q182,150 130,250" fill="none" stroke="currentColor" stroke-width="4"/>' +
            leaves([[34,104,-70],[29,144,-90],[36,186,-115],[52,222,-135],[166,104,70],[171,144,90],[164,186,115],[148,222,135]]) },
        { cx:100, cy:272, art:'<polygon points="40,262 160,262 168,286 150,279 50,279 32,286"/>' }
      ]
    },

    lovers: {
      name: 'A Pair of Lovers',
      short: 'lovers',
      regions: [
        { cx:66,  cy:128, art:'<circle cx="66" cy="66" r="14"/><polygon points="48,58 84,58 80,48 72,34 58,34 52,48"/><polygon points="52,82 82,82 88,170 46,170"/><polygon points="52,170 64,170 62,260 54,260"/><polygon points="70,170 82,170 82,260 74,260"/>' },
        { cx:134, cy:176, art:'<circle cx="134" cy="66" r="13"/><polygon points="122,82 146,82 172,260 96,260"/>' },
        { cx:104, cy:100, art:thick(84,110,110,122,6) + thick(128,100,112,122,6) },
        { cx:100, cy:282, art:'<rect x="14" y="260" width="172" height="10"/><polygon points="24,260 28,248 32,260"/><polygon points="160,260 166,246 170,260"/>' + star(178,240,6,2.5,6) + thick(178,246,178,260,2) }
      ]
    },

    comet: {
      name: 'A Blazing Star',
      short: 'comet',
      regions: [
        { cx:148, cy:64,  art:'<circle cx="148" cy="64" r="14"/>' + star(148,64,30,12,8) },
        { cx:90,  cy:150, art:'<polygon points="134,56 156,78 54,240 16,208"/><line x1="140" y1="66" x2="38" y2="222" stroke="' + PAPER + '" stroke-width="2"/><line x1="148" y1="72" x2="58" y2="232" stroke="' + PAPER + '" stroke-width="2"/>' },
        { cx:132, cy:282, art:'<polygon points="0,300 0,266 18,266 18,250 30,238 42,250 42,266 62,266 62,256 76,256 76,266 96,266 96,232 102,190 108,232 108,266 128,266 128,248 150,248 150,266 170,266 170,254 186,240 200,254 200,300"/><rect x="99" y="240" width="6" height="10" fill="' + PAPER + '"/>' },
        { cx:40,  cy:60,  art:star(40,60,8,3,5) + star(84,30,6,2.5,5) + star(182,142,6,2.5,5) + star(172,204,5,2,5) }
      ]
    }
  };

  /* ---------------- the figure: a base with plugged parts ----------------
   * Period shops kept composite woodcuts: a body block with holes cut for
   * plugs (a head, the hands, what they hold, a creature at the feet) that
   * could be knocked out and swapped. One body served for a witch, a
   * murderess and a godly matron.
   *
   * Every part is drawn relative to its socket:
   *   base   absolute, in the 200×300 viewBox
   *   head   centred on sockets.head
   *   hands  from sockets.hands (the shoulders); `grip` is where the hand that
   *          holds things ends up, relative to the shoulders
   *   held   centred on the hands' grip
   *   feet   standing on sockets.feet (the ground, to the figure's left as you look)
   * tags:  what the picture shows, matched against a commission's `ask`
   * heat:  added to the sensation meter by any sheet printed with it
   * sell:  extra sales, as a share of the pay (0.1 = +10%)
   * tone:  the kind of talk it feeds (phase 3)
   * cost:  bought from the block-cutter; cut it yourself for ECONOMY.figure.cut
   */
  const neck = '<rect x="94" y="76" width="12" height="16"/>';
  const ground = '<rect x="18" y="284" width="164" height="5"/>';
  const eyes = '<circle cx="-5" cy="-2" r="1.8" fill="' + PAPER + '"/><circle cx="5" cy="-2" r="1.8" fill="' + PAPER + '"/>';
  const face = '<circle r="14"/>' + eyes;
  // Arms and hands are cut with a thin white edge, so they read against a black body.
  const hand = (x, y) => '<circle cx="' + x + '" cy="' + y + '" r="5" stroke="' + PAPER + '" stroke-width="1.5"/>';
  const arm = (x1, y1, x2, y2, w) =>
    '<line x1="' + x1 + '" y1="' + y1 + '" x2="' + x2 + '" y2="' + y2 + '" stroke="' + PAPER + '" stroke-width="' + (w + 3) + '" stroke-linecap="round"/>' + thick(x1, y1, x2, y2, w);
  const hatch = (pts) => pts.map(([x, y]) => '<line x1="' + x + '" y1="' + y + '" x2="' + (x + 5) + '" y2="' + (y + 7) + '" stroke="' + PAPER + '" stroke-width="1.5"/>').join('');

  const FIGURE = {
    sockets: { head:[100,62], hands:[100,96], feet:[160,284] },
    slots: [
      { id:'base',  name:'Figure' },
      { id:'head',  name:'Head' },
      { id:'hands', name:'Hands' },
      { id:'held',  name:'Holds' },
      { id:'feet',  name:'At the feet' }
    ],
    // what an `ask` tag is called on the counter
    tagNames: { woman:'a woman', man:'a man', clergy:'a minister', soldier:'a soldier', devil:'the Devil',
      witch:'a witch', familiar:'a familiar', book:'a Bible', raised:'raised hands', death:'Death',
      dagger:'a knife', sword:'a sword', king:'a crown', official:'a proclamation', pious:'praying hands', pointing:'a pointing hand' },
    parts: {
      // ---- bodies ----
      woman:   { slot:'base', name:'A woman', tags:['woman'], cost:96, natural:'coif',
        art: neck + '<path d="M84,90 L116,90 L124,150 L150,284 L50,284 L76,150 Z"/><polygon points="89,152 111,152 117,262 83,262" fill="' + PAPER + '"/><line x1="100" y1="96" x2="100" y2="146" stroke="' + PAPER + '" stroke-width="2"/>' + ground },
      man:     { slot:'base', name:'A citizen', tags:['man'], cost:96, natural:'hat',
        art: neck + '<polygon points="80,90 120,90 118,172 82,172"/><polygon points="86,90 114,90 108,102 92,102" fill="' + PAPER + '"/>' +
          [112,126,140,154].map(y => '<circle cx="100" cy="' + y + '" r="2" fill="' + PAPER + '"/>').join('') +
          '<polygon points="80,170 120,170 126,212 74,212"/><rect x="84" y="212" width="11" height="60"/><rect x="105" y="212" width="11" height="60"/><polygon points="80,272 97,272 98,284 72,284"/><polygon points="103,272 120,272 128,284 102,284"/>' + ground },
      clergy:  { slot:'base', name:'A minister in his gown', tags:['clergy','man'], cost:96, natural:'cap',
        art: neck + '<path d="M80,90 L120,90 L136,284 L64,284 Z"/><rect x="93" y="92" width="6" height="16" fill="' + PAPER + '"/><rect x="101" y="92" width="6" height="16" fill="' + PAPER + '"/><line x1="100" y1="114" x2="100" y2="282" stroke="' + PAPER + '" stroke-width="2"/>' + ground },
      soldier: { slot:'base', name:'A soldier in his buff coat', tags:['soldier','man'], cost:96, natural:'helmet', heat:1, tone:'political',
        art: neck + '<polygon points="78,90 122,90 126,196 74,196"/><line x1="82" y1="96" x2="124" y2="166" stroke="' + PAPER + '" stroke-width="6"/><rect x="74" y="176" width="52" height="5" fill="' + PAPER + '"/>' +
          '<rect x="84" y="196" width="12" height="44"/><rect x="104" y="196" width="12" height="44"/><polygon points="80,236 98,236 98,284 72,284"/><polygon points="102,236 120,236 128,284 102,284"/><line x1="80" y1="244" x2="98" y2="244" stroke="' + PAPER + '" stroke-width="2"/><line x1="102" y1="244" x2="120" y2="244" stroke="' + PAPER + '" stroke-width="2"/>' + ground },
      devilbody: { slot:'base', name:'The Devil, winged', tags:['devil'], cost:96, natural:'horned', heat:2, sell:0.05, tone:'wonder',
        art: '<polygon points="80,100 30,58 40,88 18,94 40,114 26,130 76,136"/><polygon points="120,100 170,58 160,88 182,94 160,114 174,130 124,136"/>' + neck +
          '<polygon points="76,90 124,90 130,196 70,196"/>' + hatch([[84,108],[100,112],[112,106],[82,134],[98,140],[114,132],[86,162],[102,168],[116,160],[90,184],[108,186]]) +
          '<path d="M126,186 Q170,200 162,238 Q154,262 176,262" fill="none" stroke="currentColor" stroke-width="5"/><polygon points="172,254 188,262 172,270"/>' +
          '<polygon points="76,196 96,196 94,234 86,250 90,276 80,276 74,248 82,232"/><polygon points="104,196 124,196 118,232 126,248 120,276 110,276 114,250 106,234"/>' +
          '<polygon points="78,276 84,276 84,284 74,284"/><polygon points="86,276 92,276 94,284 86,284"/><polygon points="108,276 114,276 114,284 106,284"/><polygon points="116,276 122,276 126,284 118,284"/>' + ground },

      // ---- heads ----
      coif:     { slot:'head', name:'A goodwife\'s coif', tags:['woman'], cost:36,
        art:'<path d="M-19,14 Q-21,-20 0,-22 Q21,-20 19,14 Z"/><path d="M-13,10 Q-14,-14 0,-15 Q14,-14 13,10" fill="none" stroke="' + PAPER + '" stroke-width="2"/>' + eyes },
      hat:      { slot:'head', name:'A tall hat', tags:['man'], cost:36,
        art: face + '<rect x="-24" y="-15" width="48" height="5"/><polygon points="-12,-13 12,-13 10,-40 -10,-40"/><rect x="-11" y="-20" width="22" height="3" fill="' + PAPER + '"/>' },
      cap:      { slot:'head', name:'A minister\'s cap and beard', tags:['clergy'], cost:36,
        art: face + '<path d="M-15,-6 Q-15,-22 0,-22 Q15,-22 15,-6 Z"/><line x1="-15" y1="-6" x2="15" y2="-6" stroke="' + PAPER + '" stroke-width="2"/><polygon points="-8,8 8,8 0,26"/>' },
      witchhat: { slot:'head', name:'A witch\'s hat', tags:['witch','woman'], cost:36, heat:2, sell:0.06, tone:'witchcraft',
        art: face + '<polygon points="-12,-1 -24,8 -12,6"/><polygon points="-6,12 -14,20 -2,14"/><rect x="-26" y="-15" width="52" height="4"/><polygon points="-12,-13 14,-13 10,-38 24,-54 2,-40"/>' },
      horned:   { slot:'head', name:'A horned head', tags:['devil'], cost:36, heat:3, sell:0.06, tone:'wonder',
        art:'<polygon points="-16,20 -18,-8 -6,-20 6,-20 18,-8 16,20 6,10 0,16 -6,10"/><polygon points="-18,-10 -30,-22 -16,-16"/><polygon points="18,-10 30,-22 16,-16"/>' +
          '<path d="M-10,-18 Q-30,-28 -24,-52" fill="none" stroke="currentColor" stroke-width="6" stroke-linecap="round"/><path d="M10,-18 Q30,-28 24,-52" fill="none" stroke="currentColor" stroke-width="6" stroke-linecap="round"/>' +
          '<polygon points="-11,-4 -3,-1 -10,1" fill="' + PAPER + '"/><polygon points="11,-4 3,-1 10,1" fill="' + PAPER + '"/>' },
      helmet:   { slot:'head', name:'A soldier\'s morion', tags:['soldier'], cost:36,
        art: face + '<path d="M-16,-8 Q-16,-30 0,-30 Q16,-30 16,-8 Z"/><path d="M-28,-14 Q0,-2 28,-14 L28,-8 Q0,4 -28,-8 Z"/><path d="M-6,-30 Q0,-44 6,-30 Z"/><line x1="-16" y1="-11" x2="16" y2="-11" stroke="' + PAPER + '" stroke-width="1.5"/>' },
      crown:    { slot:'head', name:'A crowned head', tags:['king','man'], cost:48, heat:2, sell:0.05, tone:'political',
        art: face + '<polygon points="-16,-10 -16,-32 -8,-20 0,-36 8,-20 16,-32 16,-10"/><circle cx="-8" cy="-14" r="1.8" fill="' + PAPER + '"/><circle cx="0" cy="-14" r="1.8" fill="' + PAPER + '"/><circle cx="8" cy="-14" r="1.8" fill="' + PAPER + '"/><polygon points="-6,10 6,10 0,22"/>' },
      skull:    { slot:'head', name:'A death\'s head', tags:['death'], cost:36, heat:1, sell:0.04, tone:'wonder',
        art:'<path d="M-15,2 Q-16,-18 0,-18 Q16,-18 15,2 L10,8 L10,16 L-10,16 L-10,8 Z" fill="' + PAPER + '" stroke="currentColor" stroke-width="3"/><circle cx="-6" cy="-3" r="4"/><circle cx="6" cy="-3" r="4"/><polygon points="0,2 -3,8 3,8"/>' +
          [-6,-2,2,6].map(x => '<line x1="' + x + '" y1="10" x2="' + x + '" y2="16" stroke="currentColor" stroke-width="1.5"/>').join('') },

      // ---- hands (and arms) ----
      praying:  { slot:'hands', name:'Hands at prayer', tags:['pious'], cost:24, heat:-1, tone:'pious', grip:[0,44],
        art: arm(-20,2,-18,36,9) + arm(-18,36,-3,26,8) + arm(20,2,18,36,9) + arm(18,36,3,26,8) + '<polygon points="-4,28 4,28 0,10" stroke="' + PAPER + '" stroke-width="1.2"/>' },
      pointing: { slot:'hands', name:'A pointing hand', tags:['pointing'], cost:24, grip:[-26,66],
        art: arm(20,2,52,-24,9) + arm(52,-24,66,-36,4) + hand(52,-24) + arm(-20,2,-26,62,9) + hand(-26,64) },
      raised:   { slot:'hands', name:'Hands raised', tags:['raised'], cost:24, grip:[43,-40],
        art: arm(-20,2,-42,-34,9) + hand(-43,-37) + arm(20,2,42,-34,9) + hand(43,-37) },
      holding:  { slot:'hands', name:'A hand held out', tags:[], cost:24, grip:[48,31],
        art: arm(20,2,30,40,9) + arm(30,40,46,32,8) + hand(48,31) + arm(-20,2,-26,62,9) + hand(-26,64) },
      clawed:   { slot:'hands', name:'Clawed hands', tags:['devil'], cost:24, heat:1, sell:0.04, tone:'witchcraft', grip:[52,34],
        art: arm(-20,2,-50,32,9) + arm(-50,32,-62,30,2) + arm(-50,32,-60,40,2) + arm(-50,32,-54,44,2) +
             arm(20,2,50,32,9) + arm(50,32,62,30,2) + arm(50,32,60,40,2) + arm(50,32,54,44,2) },

      // ---- what the hands hold ----
      noheld:   { slot:'held', name:'Nothing', tags:[], cost:0, art:'' },
      book:     { slot:'held', name:'A Bible', tags:['book','pious'], cost:24, heat:-1, tone:'pious',
        art:'<rect x="-11" y="-8" width="22" height="16"/><line x1="0" y1="-8" x2="0" y2="8" stroke="' + PAPER + '" stroke-width="1.5"/><line x1="5" y1="-5" x2="5" y2="3" stroke="' + PAPER + '" stroke-width="1.2"/><line x1="2" y1="-2" x2="8" y2="-2" stroke="' + PAPER + '" stroke-width="1.2"/>' },
      scroll:   { slot:'held', name:'A proclamation', tags:['official'], cost:24,
        art:'<rect x="-14" y="-10" width="28" height="20"/><rect x="-17" y="-12" width="4" height="24"/><rect x="13" y="-12" width="4" height="24"/>' +
          [-5,0,5].map(y => '<line x1="-9" y1="' + y + '" x2="9" y2="' + y + '" stroke="' + PAPER + '" stroke-width="1.2"/>').join('') },
      sword:    { slot:'held', name:'A sword', tags:['sword'], cost:24, heat:1, tone:'political',
        art: thick(0,0,0,-72,4) + '<polygon points="-2,-72 2,-72 0,-80"/>' + thick(-12,-2,12,-2,4) + thick(0,0,0,6,4) + '<circle cx="0" cy="9" r="4"/>' },
      dagger:   { slot:'held', name:'A bloody knife', tags:['dagger'], cost:24, heat:1, sell:0.04, tone:'scandal',
        art:'<polygon points="-3,-2 3,-2 0,-30"/>' + thick(-8,-2,8,-2,3) + thick(0,0,0,8,4) + '<circle cx="2" cy="-34" r="1.6"/><circle cx="-1" cy="-38" r="1.2"/>' },
      broom:    { slot:'held', name:'A broom', tags:['witch'], cost:24, heat:1, sell:0.04, tone:'witchcraft',
        art: thick(-24,70,20,-56,4) + '<polygon points="-30,62 -16,72 -34,100 -48,90"/>' },
      poppet:   { slot:'held', name:'A poppet stuck with pins', tags:['witch'], cost:24, heat:3, sell:0.08, tone:'witchcraft',
        art:'<circle cx="0" cy="-14" r="5"/><polygon points="-6,-9 6,-9 8,10 -8,10"/>' + thick(-9,-4,9,-4,3) + thick(-14,-2,2,2,1) + thick(12,6,-2,0,1) + thick(-4,-20,2,-12,1) },
      fork:     { slot:'held', name:'A pitchfork', tags:['devil'], cost:24, heat:1, sell:0.03, tone:'wonder',
        art: thick(0,46,0,-44,4) + thick(-10,-44,10,-44,3) + thick(-10,-44,-10,-60,3) + thick(0,-44,0,-62,3) + thick(10,-44,10,-60,3) },

      // ---- at the feet ----
      nofeet:   { slot:'feet', name:'Nothing', tags:[], cost:0, art:'' },
      dog:      { slot:'feet', name:'A dog', tags:[], cost:36,
        art:'<ellipse cx="0" cy="-16" rx="18" ry="8"/><circle cx="20" cy="-26" r="7"/><polygon points="24,-24 32,-20 24,-18"/><polygon points="16,-32 14,-24 20,-28"/>' +
          thick(-12,-10,-12,0,3) + thick(-4,-10,-4,0,3) + thick(8,-10,8,0,3) + thick(14,-10,14,0,3) + '<path d="M-18,-18 Q-28,-28 -24,-34" fill="none" stroke="currentColor" stroke-width="3"/>' },
      cat:      { slot:'feet', name:'A black cat', tags:['familiar','witch'], cost:36, heat:2, sell:0.06, tone:'witchcraft',
        art:'<ellipse cx="0" cy="-14" rx="10" ry="14"/><circle cx="0" cy="-32" r="8"/><polygon points="-8,-36 -6,-46 -2,-38"/><polygon points="8,-36 6,-46 2,-38"/><circle cx="-3" cy="-33" r="1.5" fill="' + PAPER + '"/><circle cx="3" cy="-33" r="1.5" fill="' + PAPER + '"/><path d="M8,-4 Q24,-2 22,-22" fill="none" stroke="currentColor" stroke-width="3"/>' },
      toad:     { slot:'feet', name:'A toad', tags:['familiar','witch'], cost:36, heat:2, sell:0.06, tone:'witchcraft',
        art:'<ellipse cx="0" cy="-9" rx="17" ry="9"/><circle cx="-8" cy="-17" r="4"/><circle cx="8" cy="-17" r="4"/><circle cx="-8" cy="-17" r="1.5" fill="' + PAPER + '"/><circle cx="8" cy="-17" r="1.5" fill="' + PAPER + '"/>' +
          '<circle cx="-6" cy="-8" r="1.5" fill="' + PAPER + '"/><circle cx="4" cy="-6" r="1.5" fill="' + PAPER + '"/><circle cx="10" cy="-11" r="1.2" fill="' + PAPER + '"/><polygon points="-16,-4 -26,0 -14,0"/><polygon points="16,-4 26,0 14,0"/>' },
      serpent:  { slot:'feet', name:'A serpent', tags:['devil'], cost:36, heat:2, sell:0.05, tone:'wonder',
        art:'<path d="M-36,-4 Q-24,-22 -12,-6 Q0,10 12,-10 Q20,-24 28,-20" fill="none" stroke="currentColor" stroke-width="6" stroke-linecap="round"/><polygon points="26,-26 40,-20 26,-14"/>' + thick(40,-20,46,-23,1) },
      bones:    { slot:'feet', name:'A skull and bones', tags:['death'], cost:36, heat:1, sell:0.04, tone:'wonder',
        art: thick(-20,-4,20,0,3) + thick(-20,0,20,-4,3) + '<circle cx="0" cy="-14" r="9" fill="' + PAPER + '" stroke="currentColor" stroke-width="2.5"/><circle cx="-3.5" cy="-15" r="2.5"/><circle cx="3.5" cy="-15" r="2.5"/>' }
    }
  };

  /* ---------------- the people ----------------
   * Everyone you deal with. All fictional; real people appear only in the news.
   * likes / dislikes: text tiers that raise or lower this customer's goodwill
   *            on top of the usual +1 for work delivered.
   * standing:  'honest' customers stay away from a shop with a bad name;
   *            'shady' ones only come to one (see ECONOMY.reputation).
   * payMult:   below 1 haggles, above 1 pays handsomely.
   * dueShift:  days added to (or taken off) every deadline they give.
   * patience:  days an offer waits at the counter before they give up on you.
   * picky:     minds a stand-in picture (goodwill −2 instead of nothing).
   */
  const CHARACTERS = {
    tobias: { name:'Tobias Ward', trade:'ballad-monger',
      sketch:'Three unsold sheets curling under his arm, and always wanting it hotter.',
      likes:['sensational','inflammatory'], payMult:0.85, patience:1 },
    rowe:   { name:'Mistress Ann Rowe', trade:'stationer\'s widow', standing:'honest',
      sketch:'Runs her late husband\'s shop in St Paul\'s Churchyard. Steady work, prompt pay, and no patience for scandal.',
      dislikes:['inflammatory'], picky:true, patience:3 },
    crane:  { name:'Master Josiah Crane', trade:'minister', standing:'honest',
      sketch:'Preaches at St Antholin\'s. Gentle one week, thunderous the next.',
      likes:['plain'], dislikes:['inflammatory'], patience:3 },
    thorne: { name:'Mr Thorne', trade:'gentleman down from Essex',
      sketch:'Pays in good silver for news of witches, "as they are seen".',
      likes:['sensational','inflammatory'], dislikes:['plain'], payMult:1.2 },
    clerk:  { name:'The Westminster clerk', trade:'clerk to the Commons', standing:'honest',
      sketch:'Official work, official pay, and an official frown for printers in trouble.',
      dislikes:['sensational','inflammatory'], picky:true, dueShift:-1 },
    kit:    { name:'Kit Barlow', trade:'news-hawker',
      sketch:'Cries the news from Fleet Street to the Exchange. Speed over scruple.',
      likes:['sensational'], payMult:0.9, patience:1 },
    // only come to a shop with a bad name
    sly:    { name:'Nathaniel Sly', trade:'pamphlet-seller', standing:'shady',
      sketch:'Sells from a barrow and never in the same street twice. Pays well, and asks for it yesterday.',
      likes:['inflammatory'], dislikes:['plain'], payMult:1.25, dueShift:-1, patience:1 },
    hobbes: { name:'Captain Hobbes', trade:'disbanded officer', standing:'shady',
      sketch:'Owed eight months\' pay by Parliament, and wants the town to know it.',
      likes:['sensational','inflammatory'], dislikes:['plain'], picky:true, payMult:1.1, dueShift:-1 },
    // not customers
    pell:   { name:'Ezra Pell', trade:'paper merchant',
      sketch:'Paper from Normandy, ink from his own boiling-house.' },
    hale:   { name:'Mr Hale', trade:'constable',
      sketch:'Brings the law\'s news to your door himself.' },
    brandt: { name:'Hans Brandt', trade:'block-cutter',
      sketch:'A Fleming in Shoe Lane, with plugs for every body in his window.' },
    gilby:  { name:'Old Mother Gilby', trade:'moneylender',
      sketch:'Lends to anyone. Collects from everyone.' }
  };

  /* ---------------- commission templates ----------------
   * from:     the CHARACTERS id who brings it
   * ask:      a figure job: what the picture must show, as FIGURE tags. You
   *           build it from a body and plugs; each thing missing cuts the pay
   *           (ECONOMY.figure.missFactor).
   * wants / accepts: an emblem job: the whole block wanted (see BLOCKS), and
   *           the stand-ins taken at a share of the pay.
   * pay:      base pay in pence for a plain, well-printed run
   * paper / ink: reams and pots used by the run
   * due:      days they'll wait once you accept (1 = today)
   * texts:    the versions you may print, plain → sensational → inflammatory
   *           (some customers offer fewer). Each text:
   *   tier      plain | sensational | inflammatory
   *   headline  set at the head of the sheet
   *   gist      what the sheet says
   *   mult      multiplies the pay (more sensational sells more copies)
   *   heat      added to the sensation meter (negative calms it)
   *   tone      what kind of talk it starts: plain, pious, zealous, wonder,
   *             witchcraft, political, scandal (drives the town's reactions
   *             in a later phase)
   * weight:   how often it turns up (multiplied by the customer's goodwill)
   */
  const COMMISSIONS = [
    { id:'devil-ballad', from:'tobias', kind:'Ballad',
      line:'Something with the Devil in it — they always buy the Devil. Quick, mind, the fair\'s on Thursday.',
      ask:['devil'], pay:36, paper:1, ink:1, due:2, weight:3, first:true,
      texts:[
        { tier:'plain', headline:'A WONDER AT ISLINGTON', gist:'Of a strange beast seen by night near the ponds, and what the godly made of it.', mult:1, heat:2, tone:'wonder' },
        { tier:'sensational', headline:'STRANGE NEWES', gist:'The Devil seen again at Islington, tall as a steeple, by three honest witnesses.', mult:1.5, heat:10, tone:'wonder' },
        { tier:'inflammatory', headline:'THE DEVIL IN LONDON', gist:'Satan walks our streets at the Papists\' invitation — and some at Westminster know it.', mult:3.1, heat:24, tone:'political' }
      ] },

    { id:'love-ballad', from:'tobias', kind:'Ballad',
      line:'A love-song for the street. Two sweethearts on the top of it — or any picture, truly.',
      wants:'lovers', accepts:{'*':0.85}, pay:30, paper:1, ink:1, due:3, weight:3,
      texts:[
        { tier:'plain', headline:'A NEW BALLAD', gist:'Of a faithful maid and her true love, to the tune of Fortune My Foe.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'THE FALSE LOVER', gist:'How a young man of Cheapside was murdered by his sweetheart\'s hand.', mult:1.5, heat:7, tone:'scandal' },
        { tier:'inflammatory', headline:'THE WANTON WIFE', gist:'A lewd and true account of a citizen\'s wife in Bread Street, and her doings, with her name.', mult:2.8, heat:16, tone:'scandal' }
      ] },

    { id:'almanac', from:'rowe', kind:'Almanac',
      line:'The almanac for the coming year. Sun and moon on the title, as every year.',
      wants:'sun', accepts:{ comet:0.7 }, pay:120, paper:3, ink:2, due:5, weight:1,
      texts:[
        { tier:'plain', headline:'ALMANACK 1648', gist:'The motions of the planets, the fairs and the tides, and the eclipses of the year.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'ALMANACK WITH PROGNOSTICATIONS', gist:'Wherein the stars foretell great troubles in the summer.', mult:1.3, heat:6, tone:'wonder' },
        { tier:'inflammatory', headline:'THE STARRES AGAINST THE KING', gist:'The heavens show plainly the fall of a great man within the year.', mult:2.5, heat:20, tone:'political' }
      ] },

    { id:'catechism', from:'rowe', kind:'Religious',
      line:'A short catechism for the parish children. A minister with his Bible at the head, if you please.',
      ask:['clergy','book'], pay:48, paper:1, ink:1, due:4, weight:2,
      texts:[
        { tier:'plain', headline:'A SHORT CATECHISME', gist:'The principles of religion, by question and answer, for the young.', mult:1, heat:-6, tone:'pious' },
        { tier:'sensational', headline:'A CATECHISME FOR THE LAST DAYES', gist:'For the end of the world is near, and children must be ready.', mult:1.3, heat:4, tone:'zealous' },
        { tier:'inflammatory', headline:'AGAINST THE BISHOPS', gist:'That every bishop is a limb of Antichrist, and to be cut off.', mult:2.4, heat:16, tone:'zealous' }
      ] },

    { id:'sermon', from:'crane', kind:'Sermon',
      line:'My sermon from Sunday, for my people. Myself, if you can — a minister with his hands raised.',
      ask:['clergy','raised'], pay:48, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A SERMON OF CHARITY', gist:'Preached at St Antholin\'s: that we should bear one another\'s burdens.', mult:1, heat:-8, tone:'pious' },
        { tier:'sensational', headline:'A SERMON OF JUDGEMENT', gist:'That God\'s wrath is near, and London ripe for it.', mult:1.4, heat:8, tone:'zealous' },
        { tier:'inflammatory', headline:'DOWN WITH IDOLS', gist:'A call to cleanse every church of its popish windows and rails, by any hand.', mult:2.7, heat:20, tone:'zealous' }
      ] },

    { id:'warning', from:'crane', kind:'Godly ballad',
      line:'A warning to sing at the market cross. A young man, and Death at his elbow.',
      ask:['man','death'], pay:30, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A GODLY WARNING', gist:'To all young men, against drunkenness and swearing.', mult:1, heat:-4, tone:'pious' },
        { tier:'sensational', headline:'GODS JUDGEMENT ON A SWEARER', gist:'Struck dead in Smithfield with an oath in his mouth.', mult:1.5, heat:8, tone:'wonder' },
        { tier:'inflammatory', headline:'A WARNING AGAINST PAPISTS', gist:'Know your neighbours: the Papists among you mean to fire the City.', mult:2.8, heat:22, tone:'zealous' }
      ] },

    { id:'essex-witches', from:'thorne', kind:'Witch pamphlet',
      line:'An account of the women examined at Manningtree. They\'ll want to see her, and her imp at her feet.',
      ask:['woman','familiar'], pay:96, paper:2, ink:1, due:3, weight:1,
      texts:[
        { tier:'plain', headline:'A RELATION FROM ESSEX', gist:'Of certain women examined at Manningtree, and what was said.', mult:1, heat:8, tone:'witchcraft' },
        { tier:'sensational', headline:'ESSEX WITCHES', gist:'Their imps and familiars named, and how they suckled them.', mult:1.5, heat:18, tone:'witchcraft' },
        { tier:'inflammatory', headline:'WITCHES IN EVERY PARISH', gist:'The same craft is in Kent and London. Search your neighbours.', mult:2.9, heat:30, tone:'witchcraft' }
      ] },

    { id:'witch-condemned', from:'thorne', kind:'Witch pamphlet',
      line:'A witch condemned at the last assizes. Show them the witch.',
      ask:['woman','witch'], pay:84, paper:1, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'THE ARRAIGNMENT OF A WITCH', gist:'Her examination and trial, as it was taken down.', mult:1, heat:6, tone:'witchcraft' },
        { tier:'sensational', headline:'A WITCH CONDEMNED', gist:'Her confession of the Devil\'s mark, and her last words on the ladder.', mult:1.5, heat:16, tone:'witchcraft' },
        { tier:'inflammatory', headline:'SHE CURSED THE TOWN', gist:'And the town did right to hang her. More of her sort remain.', mult:2.9, heat:28, tone:'witchcraft' }
      ] },

    { id:'ordinance', from:'clerk', kind:'Proclamation',
      line:'An Ordinance of the Lords and Commons, to be posted in every parish. The arms at the head, as is proper.',
      wants:'arms', accepts:{}, pay:72, paper:2, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'AN ORDINANCE', gist:'Of the Lords and Commons, for the keeping of the peace in the City.', mult:1, heat:-10, tone:'pious' },
        { tier:'sensational', headline:'AN ORDINANCE AGAINST TUMULTS', gist:'With the names of those lately taken up for rioting.', mult:1.2, heat:4, tone:'political' }
      ] },

    { id:'fast-day', from:'clerk', kind:'Proclamation',
      line:'Notice of a public fast, for the church doors. Under the arms, mind.',
      wants:'arms', accepts:{}, pay:48, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A PUBLICK FAST', gist:'To be kept by all, that God may turn away His judgements.', mult:1, heat:-8, tone:'pious' }
      ] },

    { id:'comet', from:'kit', kind:'Wonder',
      line:'They saw a blazing star over Southwark Tuesday night. Print it before the next fellow does.',
      wants:'comet', accepts:{ sun:0.7 }, pay:60, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A COMET SEEN', gist:'Over Southwark on Tuesday, with its tail to the east.', mult:1, heat:2, tone:'wonder' },
        { tier:'sensational', headline:'A BLAZING STARRE', gist:'A sign of war and plague, as the learned all agree.', mult:1.5, heat:10, tone:'wonder' },
        { tier:'inflammatory', headline:'THE SKY BLEEDS FOR THE KING', gist:'Heaven itself cries out against his gaolers.', mult:2.9, heat:24, tone:'political' }
      ] },

    { id:'murder', from:'kit', kind:'News',
      line:'A murder in Southwark — the whole street\'s talking. Show the villain with his knife.',
      ask:['man','dagger'], pay:42, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A MURDER IN SOUTHWARKE', gist:'Of a quarrel at the Bear, and a man killed, and the coroner\'s finding.', mult:1, heat:2, tone:'plain' },
        { tier:'sensational', headline:'BLOODY NEWES FROM SOUTHWARKE', gist:'His throat cut ear to ear, and the blood would not wash from the floor.', mult:1.6, heat:9, tone:'scandal' },
        { tier:'inflammatory', headline:'MURDERED BY THE SOLDIERY', gist:'The army\'s men did it, and Parliament will hang no one for it.', mult:2.9, heat:24, tone:'political' }
      ] },
    // shady customers: only once your name is bad enough
    { id:'popish-plot', from:'sly', kind:'Pamphlet',
      line:'A plot. Papists. Powder under the Exchange. A Jesuit with a knife on the front. By tomorrow.',
      ask:['clergy','dagger'], pay:48, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A DISCOVERY', gist:'Of certain suspicious persons lodging near the Exchange.', mult:1, heat:4, tone:'political' },
        { tier:'sensational', headline:'THE POPISH PLOT DISCOVERED', gist:'Barrels of powder found, and a Jesuit fled over the roofs.', mult:1.7, heat:14, tone:'zealous' },
        { tier:'inflammatory', headline:'ROME IN WESTMINSTER', gist:'The plot reaches into Parliament itself. Arm yourselves.', mult:3.2, heat:26, tone:'political' }
      ] },
    { id:'sly-witches', from:'sly', kind:'Witch pamphlet',
      line:'Witches. Any witches. Kent, Suffolk, I don\'t care where — so long as there\'s a hanging in it. A woman and her imp.',
      ask:['woman','familiar'], pay:54, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'sensational', headline:'MORE WITCHES TAKEN', gist:'Twelve women of Kent examined, and their marks found.', mult:1.6, heat:18, tone:'witchcraft' },
        { tier:'inflammatory', headline:'BURN THEM ALL', gist:'The magistrates are too slow. Good men must do it themselves.', mult:3.2, heat:32, tone:'witchcraft' }
      ] },
    { id:'grandees', from:'hobbes', kind:'Broadside',
      line:'The army\'s case, in plain words. A soldier with his sword drawn at the head. Before the muster.',
      ask:['soldier','sword'], pay:60, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A DECLARATION OF THE ARMY', gist:'Their arrears of pay, set down soberly.', mult:1, heat:6, tone:'political' },
        { tier:'sensational', headline:'THE SOLDIERS\' GRIEVANCES', gist:'Starved and unpaid while the Members grow fat.', mult:1.6, heat:14, tone:'political' },
        { tier:'inflammatory', headline:'AGAINST THE GRANDEES', gist:'The officers and the Members are one tyranny. The soldiers must take what is theirs.', mult:3, heat:26, tone:'political' }
      ] },
  ];

  /* ---------------- the shop's economy ---------------- */
  const ECONOMY = {
    weeks: 6,
    daysPerWeek: 6,           // Monday–Saturday; shut on the Sabbath
    rent: 288,                // £1 4s, every Saturday night
    startPurse: 120,          // 10s
    startShelf: [],           // emblem blocks owned at the start
    // figure parts owned at the start
    startParts: ['woman','man','clergy','devilbody','coif','hat','cap','horned','praying','pointing','holding','noheld','book','nofeet'],
    startStock: { paper:4, ink:3 },
    offersPerDay: 3,          // new commissions at the counter each morning
    cutCost: 24,              // 2s of boxwood for a new block (cut at your own bench)

    /* Figures from parts. missFactor: pay multiplied by this for each thing
     * asked for that the picture doesn't show. cut: boxwood to cut a part
     * yourself at the bench (buying it from the block-cutter costs its `cost`). */
    figure: { missFactor:0.7, cut:{ base:24, part:12 }, luridDislike:-1 },

    /* Supplies from Ezra Pell. Cheaper by the bundle. */
    supplies: [
      { id:'ream',   item:'paper', qty:1, cost:12, label:'A ream of paper' },
      { id:'reams',  item:'paper', qty:6, cost:60, label:'Six reams' },
      { id:'pot',    item:'ink',   qty:1, cost:8,  label:'A pot of ink' },
      { id:'pots',   item:'ink',   qty:4, cost:28, label:'Four pots' }
    ],

    /* How the run comes out. Your own hand: from the inking at the press.
     * The apprentice: by chance, and his rough work pays less overall. */
    inkFactor: { good:1, pale:0.85, blotted:0.9, botched:0.5 },
    apprentice: { payFactor:0.85, odds:{ good:0.6, pale:0.33, botched:0.07 } },
    /* Your own run can go wrong too, now and then, however well you inked. */
    mishap: { chance:0.05, quality:'blotted' },

    /* A journeyman: hired at the counter, paid by the day (settled on Saturday).
     * He prints one more job a day, nearly as well as you, and with three
     * pairs of hands the shop can take one more commission a day. */
    journeyman: { wage:24, payFactor:0.95, odds:{ good:0.8, pale:0.17, botched:0.03 }, extraOffers:1 },

    /* Orders due within this many days are flagged in the order book. */
    dueWarnDays: 1,

    /* Goodwill, 0–10 per customer. At 0 they take their trade elsewhere. */
    goodwill: { start:5, max:10, delivered:1, liked:1, disliked:-2, refused:-1, ignored:-1, missed:-2, wrongPicture:-1, pickyPicture:-2, poorFit:0.75, payPerPoint:0.04,
      // goodwill words, from the top
      moods: [ { at:8, word:'Loyal' }, { at:6, word:'Friendly' }, { at:4, word:'Content' }, { at:2, word:'Cool' }, { at:1, word:'Angry' } ] },

    /* Offers wait at the counter this many days (unless the customer says
     * otherwise), then the customer gives up on you: goodwill ignored. */
    offerWait: 2,

    /* The shop's name, 0 (godly) – 100 (notorious), from what you print.
     * Honest customers come less as it rises and not at all at honestGone;
     * shady ones start coming at shadyFrom and are at full strength by shadyFull. */
    reputation: {
      start: 25,
      perTier: { pious:-5, plain:-2, sensational:4, inflammatory:8 },
      honestFull: 30, honestGone: 70,
      shadyFrom: 40, shadyFull: 70,
      stages: [ { at:0, word:'Godly' }, { at:20, word:'Respectable' }, { at:40, word:'Talked about' }, { at:60, word:'Disreputable' }, { at:80, word:'Notorious' } ]
    },

    /* Debt: the purse may go below zero; Old Mother Gilby holds the debt. */
    debt: { interest:0.1, limit:240 },   // 10% a week; past £1 owed, the bailiffs come

    /* The sensation meter, 0–100. Deterministic: no hidden dice. */
    sensation: {
      decay: 6,                 // falls each morning
      stages: [                 // the messages Mr Hale brings as it climbs
        { at:40, name:'Talked of',  news:'News of inflammatory prints is getting about. People ask at the stalls who printed them.' },
        { at:60, name:'Enquiries',  news:'Officers of the law are making enquiries. Mr Hale has been seen at the stalls in Paul\'s Churchyard.' },
        { at:80, name:'Warrant',    news:'The magistrate has issued a warrant. Mr Hale has it in his coat, and he means to use it.' }
      ],
      traceDays: 3,             // at Enquiries, inflammatory sheets this recent are traced to you…
      traceFine: 36,            // …and fined, 3s each
      warrantDays: 3,           // under a warrant you have this long to get below…
      clearBelow: 60,           // …this, or be raided
      arrestAt: 100,
      layLow: 4,                // extra cooling the next morning if you printed nothing sensational or inflammatory that day
      burn: { heat:-15, cost:48 }   // burning your unsold sheets: once a day, 4s in lost sales
    },

    /* What your sheets do out in the world. Every sheet adds to a tally for
     * its tone (the text's tone, weighted by tier, plus one for each picture
     * part with a tone). Tallies fade each morning. When a tally passes a
     * stage, there is a chance that morning of the stage's event, naming the
     * last sheet of that tone you printed: {sheet} is its headline, {who} the
     * customer. Effects: heat, rep, purse (pence), demand (that tone's
     * commissions come twice as often for `demandDays`), honest (goodwill to
     * every honest customer). Witches in England were hanged, not burned:
     * burning was the Scottish and continental way. */
    consequences: {
      weights: { plain:1, sensational:2, inflammatory:3 },
      fade: 0.85,
      chance: 0.5,
      cooldown: 3,
      demandDays: 5,
      art: { witchcraft:'A witch trial', zealous:'A mob in the street', political:'Soldiers at a muster', scandal:'A brawl at an alehouse', wonder:'Crowds on London Bridge', pious:'A congregation at prayer' },
      stages: {
        witchcraft: [
          { at:4,  title:'Talk at Manningtree', text:'Your sheet {sheet} is read aloud in an alehouse at Manningtree. By morning a widow there is being watched by her neighbours.', effect:{ heat:3 } },
          { at:8,  title:'Searchers Sent For', text:'As a result of {sheet}, the pamphlet you printed for {who}, searchers of witches are sent for in Colchester. Four women are taken up and their bodies searched for the Devil\'s mark.', effect:{ heat:5, demand:'witchcraft' } },
          { at:12, title:'Hanged at Chelmsford', text:'As a result of {sheet}, the pamphlet you printed for {who}, a coven is said to be uncovered at Colchester. Five women are tried at the Chelmsford assizes and hanged.', effect:{ heat:8, rep:4, demand:'witchcraft' } },
          { at:18, title:'Swum in the Millpond', text:'The panic your sheets have spread outruns the courts. At Hadleigh an old woman is swum in the millpond as a witch, and drowns before she can be tried. They had a copy of {sheet}.', effect:{ heat:10, rep:6 } }
        ],
        zealous: [
          { at:4,  title:'Windows Broken', text:'Apprentices sing {sheet} in Cheapside, and break the windows of a house said to shelter a priest.', effect:{ heat:3 } },
          { at:8,  title:'A Priest Beaten', text:'As a result of {sheet}, the sheet you printed for {who}, a Protestant mob drags a Catholic priest from his lodging in Drury Lane and beats him in the street.', effect:{ heat:6, rep:3 } },
          { at:12, title:'A Church Stripped', text:'A crowd with {sheet} in their hands strips St Saviour\'s in Southwark: the windows smashed, the altar rails burned in the churchyard.', effect:{ heat:8, rep:4 } }
        ],
        political: [
          { at:5,  title:'Trouble at the Muster', text:'Soldiers read {sheet} aloud at their muster in Saffron Walden, and refuse to march until they are paid.', effect:{ heat:5 } },
          { at:10, title:'Blood at Westminster', text:'As a result of {sheet}, the sheet you printed for {who}, a crowd storms the doors at Westminster. Two men are killed before the trained bands clear the yard.', effect:{ heat:9, rep:4 } }
        ],
        scandal: [
          { at:4,  title:'A Husband Swears Revenge', text:'The woman named in {sheet} is hooted in the street, and her husband swears to find the printer. You pay a lawyer to keep him off.', effect:{ heat:2, purse:-24 } },
          { at:8,  title:'A Brawl at the Bear', text:'{sheet} starts a brawl at the Bear in Southwark. A man loses an eye, and the alehouse-keeper blames the ballad.', effect:{ heat:4, rep:2 } }
        ],
        wonder: [
          { at:5,  title:'Crowds on the Bridge', text:'After {sheet}, crowds gather on London Bridge at night to look for signs in the sky. Every wonder sheet in town sells out.', effect:{ heat:2, demand:'wonder', purse:24 } }
        ],
        pious: [
          { at:3,  title:'Read in the Churches', text:'{sheet} is read from the pulpit in three City parishes. The town is a little quieter for it.', effect:{ heat:-4, rep:-2 } },
          { at:6,  title:'A Collection for the Poor', text:'As a result of {sheet}, the sheet you printed for {who}, a collection is taken at St Antholin\'s for the poor, and the vestry sends a gift to your shop for your pains.', effect:{ heat:-3, rep:-3, purse:36 } },
          { at:9,  title:'A Drunkard Reformed', text:'A drunkard of Smithfield who heard {sheet} read gives up the bottle and tells the story everywhere. Honest people speak well of your shop.', effect:{ heat:-5, rep:-4, honest:1 } }
        ]
      }
    },

    /* Fortune and misfortune: on any morning after the first, a chance of one
     * of these. effect: purse (pence), paper, ink (losses clamp at zero),
     * paperHalf (lose half the paper), heat, rest:['you','appr','jm'] (idle today).
     * A choice event offers buttons, each with its own effect. `art` is the
     * placeholder caption until the illustration is found. */
    events: {
      chance: 0.12,
      list: [
        { id:'fire', kind:'misfortune', weight:2, title:'Fire in the Drying Loft', art:'Fire in the drying loft',
          text:'A spark from the stove catches the hanging sheets. The neighbours\' buckets save the house, but not the paper stacked beneath.',
          effect:{ paperHalf:true } },
        { id:'press', kind:'misfortune', weight:3, title:'The Screw Has Split', art:'The broken press',
          text:'The great wooden screw of the press cracks on the first pull of the morning. Nothing can be printed on it as it is.',
          choices:[
            { label:'Send for the Joiner', note:'15s, and the press is mended by noon.', effect:{ purse:-180 } },
            { label:'Bind It Yourself', note:'Free, but nobody prints today.', effect:{ rest:['you','appr','jm'] } }
          ] },
        { id:'rats', kind:'misfortune', weight:2, title:'Rats in the Paper', art:'Rats in the paper store',
          text:'Rats have been at the paper store in the night. Two reams are fit only for wrapping fish.',
          effect:{ paper:-2 } },
        { id:'frost', kind:'misfortune', weight:1, title:'A Hard Frost', art:'Frost on the shop window',
          text:'A hard frost in the night: two pots of ink have frozen and split.',
          effect:{ ink:-2 } },
        { id:'cutpurse', kind:'misfortune', weight:1, title:'A Cutpurse', art:'A cutpurse at the counter',
          text:'A well-dressed stranger asks after almanacks, and leaves with the coins from the till.',
          effect:{ purse:-36 } },
        { id:'fever', kind:'misfortune', weight:2, title:'The Apprentice Is Ill', art:'The apprentice in bed',
          text:'The apprentice is down with a fever and can\'t stand at the press today.',
          effect:{ rest:['appr'] } },
        { id:'bristol', kind:'fortune', weight:2, title:'Sold in Bristol', art:'A chapman on the Bristol road',
          text:'A country chapman pays for leave to reprint one of your ballads in Bristol.',
          effect:{ purse:48 } },
        { id:'overstock', kind:'fortune', weight:2, title:'Ezra Pell Overstocked', art:'Ezra Pell with his cart',
          text:'Ezra Pell has bought more Normandy paper than he can store, and leaves three reams at your door for nothing.',
          effect:{ paper:3 } },
        { id:'duel', kind:'fortune', weight:2, title:'A Bigger Scandal', art:'A duel at dawn',
          text:'Two lords fight a duel in Hyde Park and one of them dies. The whole town talks of nothing else, and forgets your sheets.',
          effect:{ heat:-12 } },
        { id:'collection', kind:'fortune', weight:1, title:'A Godly Gift', art:'The collection at St Antholin\'s',
          text:'Master Crane\'s congregation takes up a collection for the printing of good books, and some of it comes to you.',
          effect:{ purse:60 } }
      ]
    }
  };

  window.TYPE_HIGH = { BLOCKS, FIGURE, CHARACTERS, COMMISSIONS, ECONOMY, PAPER };
})();
