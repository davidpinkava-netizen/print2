/* Type High — game content.
 *
 * Everything a designer would want to tune lives here, not in the engine:
 * the woodblocks (art + carve order), the commission templates customers
 * bring to the counter, and the shop's economy.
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

  /* ---------------- the woodblocks ---------------- */
  const BLOCKS = {
    devil: {
      name: 'The Devil',
      short: 'devil',
      regions: [
        { cx:100, cy:165, art:'<polygon points="72,118 128,118 142,208 58,208"/><polygon points="72,122 60,122 50,202 64,200"/><polygon points="128,122 140,122 150,202 136,200"/><line x1="85" y1="148" x2="85" y2="190" stroke="' + PAPER + '" stroke-width="3"/><line x1="115" y1="148" x2="115" y2="190" stroke="' + PAPER + '" stroke-width="3"/>' },
        { cx:100, cy:78,  art:'<polygon points="70,108 68,65 90,40 110,40 132,65 130,108 115,90 105,100 95,100 85,90"/><polygon points="68,60 55,40 75,55"/><polygon points="132,60 145,40 125,55"/>' },
        { cx:100, cy:30,  art:'<path d="M78,52 Q48,42 56,14" fill="none" stroke="currentColor" stroke-width="8" stroke-linecap="round"/><path d="M122,52 Q152,42 144,14" fill="none" stroke="currentColor" stroke-width="8" stroke-linecap="round"/>' },
        { cx:100, cy:255, art:'<polygon points="78,208 95,208 90,280 80,280"/><polygon points="105,208 122,208 120,280 110,280"/><polygon points="76,280 86,280 81,298"/><polygon points="84,280 94,280 89,298"/><polygon points="106,280 116,280 111,298"/><polygon points="114,280 124,280 119,298"/>' },
        { cx:151, cy:135, art:thick(154,202,150,80,5) + thick(150,80,140,56,5) + thick(150,80,150,52,5) + thick(150,80,160,56,5) }
      ]
    },

    witch: {
      name: 'A Witch & Her Familiar',
      short: 'witch',
      regions: [
        { cx:140, cy:160, art:'<line x1="22" y1="262" x2="176" y2="128" stroke="currentColor" stroke-width="6"/><polygon points="40,250 6,262 10,286 52,262"/>' },
        { cx:100, cy:160, art:'<polygon points="84,112 122,112 138,196 70,196"/><polygon points="118,130 128,124 150,150 142,156"/>' },
        { cx:103, cy:98,  art:'<circle cx="103" cy="98" r="15"/><polygon points="90,96 78,106 92,104"/>' },
        { cx:105, cy:62,  art:'<polygon points="82,86 126,86 106,24"/><polygon points="70,84 138,84 134,92 74,92"/>' },
        { cx:146, cy:262, art:'<ellipse cx="146" cy="262" rx="22" ry="11"/><circle cx="170" cy="250" r="9"/><polygon points="164,244 166,232 172,242"/><polygon points="172,242 178,232 178,246"/><path d="M124,260 Q108,244 116,232" fill="none" stroke="currentColor" stroke-width="4"/>' + thick(134,270,132,286,4) + thick(158,270,160,286,4) }
      ]
    },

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

    preacher: {
      name: 'A Preacher in His Pulpit',
      short: 'preacher',
      regions: [
        { cx:100, cy:27,  art:'<polygon points="36,18 164,18 152,36 48,36"/>' + thick(52,36,52,46,3) + thick(100,36,100,46,3) + thick(148,36,148,46,3) },
        { cx:96,  cy:70,  art:'<circle cx="96" cy="70" r="16"/><rect x="88" y="84" width="16" height="6" fill="' + PAPER + '"/>' },
        { cx:92,  cy:122, art:'<polygon points="72,90 120,90 130,150 62,150"/>' + thick(118,100,158,58,9) },
        { cx:100, cy:192, art:'<polygon points="50,150 150,150 138,226 62,226"/><rect x="70" y="166" width="60" height="3" fill="' + PAPER + '"/><rect x="72" y="200" width="56" height="3" fill="' + PAPER + '"/><polygon points="118,140 154,136 152,150 116,150"/>' },
        { cx:100, cy:250, art:'<rect x="90" y="226" width="20" height="46"/><polygon points="64,272 136,272 144,288 56,288"/>' }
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

  /* ---------------- commission templates ----------------
   * wants:    the block the customer is picturing
   * accepts:  stand-ins they'll take, with the share of the pay they'll give.
   *           '*' means any block at all (ballad cuts famously rarely matched
   *           the song — sellers bought whatever picture was to hand).
   * pay:      full price for the run, in pence, with the right block and good ink
   * paper:    cost of the paper for the run, in pence
   * due:      days the customer will wait (1 = must be done today)
   * licensed: false = no licence from the Stationers' Company / Parliament's
   *           licensers. Pays better; the risk layer will hang off this flag.
   * weight:   how often this job turns up at the counter
   * risk:     (unlicensed jobs) how much notice printing it draws at
   *           Stationers' Hall — see ECONOMY.risk
   * licensable: (unlicensed jobs) whether you could still enter it at the
   *           Hall and get a licence first; scandal no licenser would pass
   *           is false
   * needs:    an UPGRADES id the shop must own before this job is offered
   */
  const COMMISSIONS = [
    { id:'devil-ballad', kind:'Ballad', customer:'A ballad-monger',
      line:'Print me STRANGE NEWES — the Devil seen again, so the title goes — and make it quick, the fair\'s Thursday.',
      heading:'STRANGE NEWES', wants:'devil', accepts:{'*':0.8},
      pay:36, paper:10, due:2, licensed:false, risk:10, licensable:true, weight:3, first:true },

    { id:'love-ballad', kind:'Ballad', customer:'A ballad-singer from Pye Corner',
      line:'A new love-song, sir, for the street. Two sweethearts on the top of it — or any picture, truly, so long as it\'s a picture.',
      heading:'A NEW BALLAD', wants:'lovers', accepts:{'*':0.85},
      pay:30, paper:10, due:3, licensed:true, weight:3 },

    { id:'godly-ballad', kind:'Ballad', customer:'A chapman with a pack of sheets',
      line:'A godly warning to sinners, to sing at the market cross. Put a preacher on it if you have one.',
      heading:'A WARNING', wants:'preacher', accepts:{'*':0.8},
      pay:30, paper:10, due:3, licensed:true, weight:2 },

    { id:'ordinance', kind:'Proclamation', customer:'A clerk from Westminster',
      line:'An Ordinance of the Lords and Commons, to be posted in every parish by Friday. The arms at the head, as is proper.',
      heading:'AN ORDINANCE', wants:'arms', accepts:{},
      pay:72, paper:18, due:2, licensed:true, weight:2 },

    { id:'fast-day', kind:'Proclamation', customer:'The vestry clerk of St Bride\'s',
      line:'Notice of a public fast, for the church doors. Under the arms, mind — nothing else will serve.',
      heading:'A FAST DAY', wants:'arms', accepts:{},
      pay:48, paper:14, due:3, licensed:true, weight:2 },

    { id:'sermon', kind:'Religious', customer:'A Presbyterian divine',
      line:'My sermon at Paul\'s Cross, printed for my congregation. The preacher in his pulpit for the title, if you please.',
      heading:'A SERMON', wants:'preacher', accepts:{ arms:0.6 },
      pay:48, paper:14, due:4, licensed:true, weight:2 },

    { id:'almanac', kind:'Almanac', customer:'A stationer of St Paul\'s Churchyard',
      line:'The almanac for the coming year, for the Company\'s English Stock. Sun and moon on the title, as every year.',
      heading:'ALMANACK 1648', wants:'sun', accepts:{ comet:0.7 },
      pay:120, paper:30, due:5, licensed:true, weight:1 },

    { id:'comet', kind:'Wonder', customer:'A news-hawker from Fleet Street',
      line:'They saw a blazing star over Southwark Tuesday night — a sign, sure. Print it before the next fellow does.',
      heading:'A COMET SEEN', wants:'comet', accepts:{ sun:0.7, devil:0.5 },
      pay:96, paper:14, due:2, licensed:false, risk:25, licensable:true, weight:1 },

    { id:'essex-witches', kind:'Witch pamphlet', customer:'A gentleman down from Essex',
      line:'A true account of the witches found out at Manningtree. They\'ll want to see her, and her imps — or the Devil she served, at a pinch.',
      heading:'ESSEX WITCHES', wants:'witch', accepts:{ devil:0.8 },
      pay:180, paper:18, due:3, licensed:false, risk:35, licensable:true, weight:1 },

    { id:'true-relation', kind:'Witch pamphlet', customer:'A bookseller\'s man, hat low',
      line:'A relation of a witch condemned at the last assizes. No name on the imprint, mind. Something to fright them on the cover.',
      heading:'A TRUE RELATION', wants:'witch', accepts:{ devil:0.8 },
      pay:150, paper:18, due:4, licensed:false, risk:40, licensable:false, weight:1 },

    /* ---- work that needs a fuller type case ---- */
    { id:'diurnall', kind:'Newsbook', customer:'A newsbook man from the Royal Exchange',
      line:'This week\'s Diurnall — the proceedings in Parliament, the news from the army. Every week, if you\'ll have it. Any cut will do for the head.',
      heading:'A PERFECT DIURNALL', wants:'arms', accepts:{'*':0.9},
      pay:108, paper:20, due:2, licensed:true, weight:3, needs:'case' },

    { id:'treatise', kind:'Book', customer:'A bookseller of Little Britain',
      line:'A learned treatise on witchcraft — the title page and first sheet. Something grave for the title: the witch and her imp.',
      heading:'A TREATISE', wants:'witch', accepts:{ devil:0.85 },
      pay:168, paper:30, due:5, licensed:true, weight:1, needs:'case' },

    { id:'royalist', kind:'Royalist pamphlet', customer:'A quiet gentleman, a Cavalier by his boots',
      line:'The King\'s case, put plainly, for the people of London. You will understand there can be no imprint — and no licence.',
      heading:'THE KINGS CASE', wants:'arms', accepts:{'*':0.9},
      pay:240, paper:20, due:3, licensed:false, risk:45, licensable:false, weight:1, needs:'case' }
  ];

  /* ---------------- improvements to the shop ----------------
   * kind 'buy':  a one-off purchase (cost, in pence)
   * kind 'hire': a man on wages (wage, in pence a week, paid with the rent);
   *              he can be let go again
   * requires:    another improvement the shop must already have
   */
  const UPGRADES = [
    { id:'journeyman', kind:'hire', wage:60, name:'A Journeyman Compositor',
      desc:'Sets your type for you, and sets a second job of his own each day, pulled on your press between yours. Composing was the slow part of the trade: more hands, more work. One more customer comes in.' },
    { id:'case', kind:'buy', cost:144, name:'A Fuller Type Case',
      desc:'More sorts, and larger: newsbooks, learned books and long titles start coming to the counter.' },
    { id:'cutter', kind:'hire', wage:36, name:'A Block-Cutter',
      desc:'A Formschneider from Little Britain cuts new blocks in the back while you print: no day lost at the bench. You can still cut your own.' },
    { id:'press2', kind:'buy', cost:288, requires:'journeyman', name:'A Second Press',
      desc:'A press of his own for your journeyman: no more rushed pulls between yours, so his ink comes out clean. One more customer comes in.' },
    { id:'freedom', kind:'buy', cost:240, name:'Freedom of the Company',
      desc:'Pay your admission to the Stationers\' Company. Licences are granted the same day, and the Hall is slower to suspect one of its own.' }
  ];

  /* ---------------- the shop's economy ---------------- */
  const ECONOMY = {
    startPurse: 120,        // 10s in hand on the first Monday
    startShelf: ['devil'],  // one old stock block, inherited with the press
    rent: 168,              // 14s, due every Saturday night
    daysPerWeek: 6,         // Monday–Saturday; the shop is shut on the Sabbath
    weeks: 6,               // length of this prototype season
    boardSize: 3,           // commissions waiting at the counter
    cutCost: 24,            // 2s for a fresh boxwood block
    cutDays: 1,             // extra day at the bench to cut it
    inkFactor: { good:1, pale:0.85, blotted:0.9 },
    /* Standing type: a heading you've set stays locked up, ready to print
     * again. A small case can only spare the sorts for a few. */
    standing: { slots:3, caseSlots:5 },
    /* A routine run (standing heading, no bench work) is inked by habit:
     * the chance of good ink is your own record at the ink balls,
     * (good + 1) / (runs + 2), kept between these bounds. */
    routineInk: { min:0.45, max:0.95 },
    // the journeyman's own jobs: rushed on your press, or steady on his own
    journeymanInk: { shared:{ good:0.55, pale:0.3, blotted:0.15 }, ownPress:{ good:0.8, pale:0.15, blotted:0.05 } },

    /* The Stationers' Company and Parliament's 1643 Printing Ordinance.
     * "Notice" (0–100) is how much the Hall has heard of your shop. Each
     * unlicensed job adds its `risk`; it fades a little every day, and
     * official work for Westminster or the parish puts you in good standing.
     * Every morning there's a chance of a search, rising with notice.
     * Searchers find you out only if unlicensed sheets of yours are still
     * about (printed within `evidenceDays`). */
    risk: {
      levels: [15, 35, 60],     // notice at which you're Talked of / Watched / Marked
      decay: 6,                 // notice lost each new day
      standing: 6,              // notice lost per licensed Proclamation delivered
      threshold: 15,            // below this, no searches at all
      scale: 0.008,             // search chance per point of notice above threshold
      maxChance: 0.6,
      evidenceDays: 6,
      fines: [120, 240],        // 1st offence 10s, 2nd and after £1
      sealAt: 2,                // offence at which the press is sealed…
      sealDays: 2,              // …for this many days (the day of the search included)
      breakAt: 3,               // offence at which the press is broken up: game over
      afterRaid: 30,            // notice is reset to this after you've been caught
      cleanDrop: 25,            // notice lost when a search finds nothing
      bribe: 60,                // 5s to a searcher…
      bribeChance: 0.6,         // …works this often
      bribeDrop: 10,            // notice lost when it works
      bribeFailHeat: 10,        // notice gained when it fails and nothing is found
      bribeFineMult: 1.5,       // fine multiplier when it fails and something is found
      licenceFee: 6,            // entering a job at Stationers' Hall: 6d…
      licenceDays: 1,           // …a day's wait…
      licenceCut: 0.75,         // …and the licenser's pen leaves it worth 3/4
      freedomThreshold: 15      // with the Company's freedom, searches start this much later
    }
  };

  window.TYPE_HIGH = { BLOCKS, COMMISSIONS, UPGRADES, ECONOMY, PAPER };
})();
