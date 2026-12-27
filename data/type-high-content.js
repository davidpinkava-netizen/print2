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

  const PAPER = '#ffffff';   // the white of the sheet behind a picture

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
   * Whole blocks for emblems. Figures are built from parts: see FIGURE.
   * Each is a real woodcut when data/woodcuts.js has a piece of kind 'block'
   * with the same id (edit it in cut-editor.html); the drawn regions below are
   * the fallback. */
  const BLOCKS = {
    sun: {
      name: 'The Sun and the Stars',
      short: 'sun and stars',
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
    },

    /* Scene blocks for the witchfinder (see the wf- jobs): whole woodcuts,
     * big and dear. `scene`: a picture of a whole scene; `wood`: the pieces of boxwood
     * it takes at your bench (3 to 5); `buy`: Hans Brandt's price, ready-cut. The
     * pictures are kind 'block' in data/woodcuts.js. */
    wfsabbath: { name:'The Witches\' Ring Dance', short:'witches\' dance', scene:true, wood:4, buy:288, regions:[] },
    wfimps:    { name:'The Devil Gives Out Imps', short:'Devil and his imps', scene:true, wood:4, buy:288, regions:[] },
    wffeast:   { name:'The Devils\' Feast', short:'devils\' feast', scene:true, wood:5, buy:312, regions:[] },
    wfstorm:   { name:'Witches Raising a Storm', short:'witches\' storm', scene:true, wood:5, buy:312, regions:[] },
    wfdevils:  { name:'Devils Fall upon a Household', short:'devils in a house', scene:true, wood:5, buy:360, regions:[] },
    wfbroom:   { name:'Witches Riding to the Meeting', short:'witches riding', scene:true, wood:4, buy:288, regions:[] },
    wffire:    { name:'Imps about the Witches\' Fire', short:'witches\' fire', scene:true, wood:4, buy:288, regions:[] },
    wfserpent: { name:'A Witch in the Serpent\'s Ring', short:'serpent\'s ring', scene:true, wood:4, buy:288, regions:[] },
    wfbeasts:  { name:'Witches in the Shape of Beasts', short:'witches as beasts', scene:true, wood:4, buy:288, regions:[] },
    // a wonder, not the witchfinder's: the Devil mowing a farmer's oats in a night
    mowdevil:  { name:'The Mowing-Devil', short:'mowing devil', scene:true, wood:3, buy:144, regions:[] },
    // a one-off: Mr Thorne's prospect of the King's palace (the 'nonsuch' job)
    nonsuch:   { name:'A Prospect of Nonsuch', short:'Nonsuch Palace', scene:true, wood:5, buy:336, regions:[] },
    // the alchemist from Prague (the 'alc-' jobs; his last sheet wants the witchfinder's imps block)
    alcfurnace: { name:'An Alchemist at His Furnace', short:'alchemist\'s furnace', scene:true, wood:4, buy:264, regions:[] },
    alcdee:     { name:'Doctor Dee with His Stone', short:'Doctor Dee', scene:true, wood:4, buy:264, regions:[] },
    // wonders and news from the Picture Store list
    toadrain:  { name:'A Rain of Toads', short:'rain of toads', scene:true, wood:3, buy:180, regions:[] },
    fairyblock:{ name:'Fairies Dancing in a Ring', short:'fairy ring', scene:true, wood:3, buy:180, regions:[] },
    newisland: { name:'News from a New-Found Island', short:'new-found island', scene:true, wood:4, buy:288, regions:[] },
    // the fifth bundle of sources
    robinblock: { name:'Robin Goodfellow', short:'Robin Goodfellow', scene:true, wood:3, buy:180, regions:[] },
    dogfight:   { name:'The Dogs of the Two Parties', short:'dog-fight', scene:true, wood:4, buy:252, regions:[] },
    stocksblock:{ name:'The Drunkard and his Wife', short:'drunkard and wife', scene:true, wood:3, buy:216, regions:[] },
    witchdevil: { name:'A Witch Greeting the Devil', short:'witch and Devil', scene:true, wood:3, buy:144, regions:[] },
    goatride:   { name:'The Wanton Wife on her Goat', short:'goat-riding', scene:true, wood:3, buy:180, regions:[] },
    agesofman:  { name:'The Ages of Man', short:'ages of man', scene:true, wood:4, buy:288, regions:[] },
    whale:      { name:'The Whale at Weymouth', short:'whale', scene:true, wood:3, buy:216, regions:[] },
    northampton:{ name:'The Witches of Northamptonshire', short:'Northampton witches', scene:true, wood:4, buy:252, regions:[] },
    devilcouple:{ name:'The Devil at the Wooing', short:'Devil and lovers', scene:true, wood:4, buy:252, regions:[] }
  };

  /* ---------------- the figure: a body and its plugs ----------------
   * Period shops kept composite woodcuts: a body block with holes cut for
   * plugs (a head, a creature) and a symbol set beside it that could
   * be knocked out and swapped. One body served for a witch, a murderess and
   * a godly matron.
   *
   * The pictures are real 17th- and early 18th-century cuts (see CREDITS in
   * README.md), cut apart into pieces. Where each piece sits comes from
   * data/woodcuts.js (window.TYPE_HIGH_CUTS), generated with the cut-outs:
   *   base   placed in the 200×300 viewBox; it says where the chin, the hand
   *          and the free ground for a creature are
   *          A `whole` body (the hanged) is one cut: no head plug.
   *   head   its chin set on the body's chin, sized to the body's face
   *   held   in the body's hand
   *   feet   standing on the free ground beside the body. Any picture can
   *          replace a creature's file: it's fitted to the height given.
   * A part with `art` instead of a cut is drawn (a stand-in until a real cut
   * is found).
   * tags:  what the picture shows, matched against a commission's `ask`
   * sex:   'm', 'f' or 'devil'. A head goes only on a figure of the same
   *        kind; it's worked out from the tags (man, clergy, woman, devil)
   *        unless given here.
   * onlyFor: a tag the job must ask for before this piece is offered (the
   *        Witch-finder General's body only for the witch-finder's jobs)
   * heat:  added to the sensation meter by any sheet printed with it
   * sell:  extra sales, as a share of the pay (0.1 = +10%)
   * tone:  the kind of talk it feeds
   * cost:  bought from the block-cutter; cut it yourself for ECONOMY.figure.cut
   */
  const FIGURE = {
    // The layouts a figure picture is set in, like the furniture of a forme:
    // columns from left to right, one of them the figure. A column of two
    // boxes ['side1', 'side3'] takes a symbol or a creature in each, one high
    // and one standing on the ground; a column of one ['decor'] takes a
    // decoration. Clicking a box chooses what goes in it.
    // The picture is set tight: each column is as wide as the widest piece in
    // it, set `gap` from its neighbours and from the figure's own outline, and
    // a column with nothing in it isn't printed. Every symbol, creature and
    // decoration is drawn at its own `size` (its height, in the same units as the
    // figure: about 140 to a yard and a half, the figure ~245 tall), so a broom
    // stands as high as a broom and a toad stays a toad; never wider than
    // `sideMaxW` (symbols `heldMaxW`) nor taller than the room in its column.
    // Decorations keep to `boxes.decor`. Empty boxes show `emptyW` wide while composing.
    // The first layout is the standard one.
    layouts: [
      { id:'centre', name:'Figure in the middle', columns:[ ['decor'], ['side2', 'side3'], 'figure', ['side1', 'side4'], ['decor2'] ] },
      { id:'left', name:'Figure on the left', columns:[ 'figure', ['side1', 'side3'], ['side2', 'side4'], ['decor'], ['decor2'] ] },
      { id:'right', name:'Figure on the right', columns:[ ['decor2'], ['decor'], ['side2', 'side4'], ['side1', 'side3'], 'figure' ] }
    ],
    boxes: { side:[100, 125], decor:[95, 246] }, sideMaxW: 220, heldMaxW: 140,
    // with a background beside it, a picture has only these boxes (one high,
    // one on the ground, one decoration), or it turns into a panorama
    sceneBoxes: ['side1', 'side3', 'decor'],
    gap: 4, emptyW: 60,
    slots: [
      { id:'scene', name:'Background' },   // drawn first, behind the figure
      { id:'base',  name:'Figure' },
      { id:'head',  name:'Head' },
      { id:'held',  name:'Symbol' },      // a small stock cut set beside the figure (the id is kept for old saves)
      { id:'feet',  name:'Creature' },    // a familiar or an imp: in the same boxes as the symbols, high or low
      { id:'decor', name:'Decoration' }    // a tree, a shrub: stands on the ground, means nothing, sells nothing
    ],
    // what an `ask` tag is called on the counter
    tagNames: { windmill:'a windmill', cat:'a cat', toad:'a toad', raven:'a raven', crow:'a crow', owl:'an owl', serpent:'a serpent', coney:'a coney', polecat:'a polecat', ram:'a ram', harvest:'a sickle', watch:'a watchman\'s lantern', ale:'a jug of ale', dragon:'a dragon', bear:'a bear', pigface:'the pig-faced lady', turkey:'a turkey', eagle:'an eagle', stag:'a stag', wolf:'a wolf', hare:'a hare', lion:'a lion', time:'Father Time', prayer:'a man at prayer', love:'Cupid', pig:'a pig', dog:'a dog', monster:'a monster', woman:'a woman', man:'a man', clergy:'a minister', devil:'the Devil',
      witch:'a witch', familiar:'a witch\'s familiar', book:'a book', death:'a token of death', hanging:'a hanging',
      dagger:'a knife', sword:'a sword', ship:'a ship',
      witchfinder:'the witch-finder', soldier:'a soldier', physician:'a physician', alderman:'an alderman', finery:'fine clothes', finehead:'a fine hat or head-dress', gallows:'a gallows', town:'houses behind', indoors:'a room', country:'open country',
      royal:'the King or his crown', penance:'a penance', elephant:'an elephant and castle', monkey:'a monkey', lamb:'a lamb', fish:'a great fish', milkmaid:'a milkmaid', flowers:'flowers', spinning:'a spinning wheel', vine:'a vine' },
    parts: {
      // ---- backgrounds: a scene behind the figure (cuts from The History of Witches) ----
      noscene:  { slot:'scene', name:'Plain paper', tags:[], cost:0, art:'' },
      gallows:  { slot:'scene', src:'assets/cuts/gallows.png', name:'A gallows', tags:['gallows'], cost:120, heat:1, tone:'scandal' },
      town:     { slot:'scene', src:'assets/cuts/town.png', name:'A street with a maypole', tags:['town'], cost:120 },
      room:     { slot:'scene', src:'assets/cuts/room.png', name:'A room with a tiled floor', tags:['indoors'], cost:120 },
      heath:    { slot:'scene', src:'assets/cuts/heath.png', name:'Country folk by a farmhouse', tags:['country'], cost:120 },
      spinning: { slot:'scene', src:'assets/cuts/spinning.png', name:'A cottage with a spinning wheel', tags:['country'], cost:120 },   // a woman spinning at her door
      beehive:  { slot:'scene', src:'assets/cuts/beehive.png', name:'A beehive in a garden', tags:['country'], cost:120 },   // from the Chymick bee satire
      streetscene: { slot:'scene', src:'assets/cuts/streetscene.png', name:'A street of houses', tags:['town'], cost:120 },
      hangscene:{ slot:'scene', src:'assets/cuts/hangscene.png', name:'A hanging, crowd and all', tags:['gallows'], cost:120, heat:1, tone:'scandal' },
      gallowsfield:{ slot:'scene', src:'assets/cuts/gallowsfield.png', name:'A field with a gallows and a church', tags:['gallows'], cost:120, heat:1, tone:'scandal' },
      alarmroom:   { slot:'scene', src:'assets/cuts/popalarm.png', name:'A company in alarm at table', tags:['indoors'], cost:120 },
      lovershill:  { slot:'scene', src:'assets/cuts/lovershill.png', name:'Lovers on a hillside, an angel above', tags:['country'], cost:120 },

      // ---- bodies ----
      man:     { slot:'base', name:'A gentleman in his cloak', tags:['man'], cost:192, natural:'hat' },
      woman:   { slot:'base', name:'A goodwife', tags:['woman'], cost:192, natural:'coif' },
      clergy:  { slot:'base', name:'A scholar in his gown', tags:['clergy','man'], cost:192, natural:'cap' },
      crone:   { slot:'base', name:'An old woman, hands raised', tags:['woman'], cost:192, natural:'hood2', heat:1, sell:0.03, tone:'witchcraft' },
      witch:   { slot:'base', name:'A witch riding her broom', tags:['witch','woman'], cost:192, natural:'witchhat', heat:2, sell:0.06, tone:'witchcraft' },
      devil:   { slot:'base', name:'The Devil, dancing', tags:['devil'], cost:192, natural:'devilhead', heat:2, sell:0.05, tone:'wonder' },
      // people from the ballads and news-sheets
      alderman:   { slot:'base', name:'An alderman in his furred gown', tags:['man','alderman'], cost:192, natural:'aldermanhat' },
      physician:  { slot:'base', name:'A physician with his roll', tags:['man','physician'], cost:192, natural:'physicianhat' },
      gallant:    { slot:'base', name:'A gallant with his cloak and sword', tags:['man','sword','finery'], cost:192, natural:'gallanthat', sell:0.02 },
      captain:    { slot:'base', name:'A captain with his cane', tags:['man','soldier'], cost:192, natural:'captainhat', tone:'political' },
      halberdier: { slot:'base', name:'A soldier with his halberd', tags:['man','soldier'], cost:192, natural:'helmet', heat:1, tone:'political' },
      lamberto:   { slot:'base', name:'A young officer, sword drawn', tags:['man','soldier','sword'], cost:192, natural:'broadhat', heat:1, tone:'political' },
      farthingale:{ slot:'base', name:'A lady in her farthingale', tags:['woman','finery'], cost:192, natural:'ruffhead', sell:0.03 },
      fanwoman:   { slot:'base', name:'A citizen\'s wife with her fan', tags:['woman'], cost:192, natural:'profilehead' },
      armsout:    { slot:'base', name:'A woman crying out, arms flung wide', tags:['woman'], cost:192, natural:'hood', heat:1, sell:0.03, tone:'scandal' },
      // whole cuts: the head can't be changed and the hands hold nothing
      hanged:  { slot:'base', name:'A man hanged', tags:['man','death','hanging'], cost:192, whole:true, heat:1, sell:0.04, tone:'scandal' },
      hopkins:    { slot:'base', name:'The Witch-finder General, staff in hand', tags:['man','witchfinder'], onlyFor:'witchfinder', cost:240, natural:'hopkinshat', heat:2, sell:0.06, tone:'witchcraft' },
      oldwitch:   { slot:'base', name:'A witch in a long gown', tags:['witch','woman'], cost:192, natural:'oldwitchhat', heat:2, sell:0.05, tone:'witchcraft' },
      chainwitch: { slot:'base', name:'A witch with her hand on a chain', tags:['witch','woman'], cost:192, natural:'chainwitchhat', heat:2, sell:0.06, tone:'witchcraft' },
      newbury:    { slot:'base', name:'The witch of Newbury, on her plank', tags:['witch','woman'], cost:216, natural:'newburyhat', heat:2, sell:0.07, tone:'witchcraft', headFace:24 },
      devilwings: { slot:'base', name:'The Devil, with bat\'s wings', tags:['devil'], cost:216, natural:'wingdevilhead', heat:3, sell:0.07, tone:'wonder' },
      broomdevil: { slot:'base', name:'The Devil riding a broomstick', tags:['devil','witch'], cost:216, whole:true, heat:3, sell:0.08, tone:'witchcraft' },
      drummer:    { slot:'base', name:'A drummer with his fife', tags:['man','soldier'], cost:192, natural:'drummerhat', tone:'political' },   // from the Brazen Head sheet
      preacher:   { slot:'base', name:'A preacher in his tall hat', tags:['man','clergy'], cost:192, natural:'preacherhat' },   // Heywood's upstart prophets (1636)
      forgedevil: { slot:'base', name:'The Devil at his forge, hammer raised', tags:['devil'], cost:216, natural:'forgedevilhead', heat:3, sell:0.07, tone:'wonder' },
      nosedevil:  { slot:'base', name:'The Devil with a great nose, claws raised', tags:['devil'], cost:216, natural:'nosedevilhead', heat:3, sell:0.07, tone:'wonder' },
      hangedwoman: { slot:'base', name:'A woman hanged', tags:['woman','death','hanging'], cost:192, whole:true, heat:2, sell:0.05, tone:'witchcraft' },
      // the Cries of London sheet: street sellers, each with his own head
      fiddler:    { slot:'base', name:'A fiddler', tags:['man'], cost:192, natural:'fiddlerhead', sell:0.02 },
      sweep:      { slot:'base', name:'A chimney sweep with his poles', tags:['man'], cost:192, natural:'sweephead' },
      matseller:  { slot:'base', name:'A man selling mats', tags:['man'], cost:192, natural:'matsellerhead' },
      broomman:   { slot:'base', name:'A man selling brooms', tags:['man'], cost:192, natural:'broommanhead' },
      bellman:    { slot:'base', name:'A bellman with lantern and halberd', tags:['man', 'watch'], cost:192, natural:'bellmanhead' },
      pieswoman:  { slot:'base', name:'A woman crying hot pudding pies', tags:['woman'], cost:192, natural:'pieswomanhead', sell:0.02 },
      orangewoman:{ slot:'base', name:'A woman selling oranges and lemons', tags:['woman'], cost:192, natural:'orangewomanhead' },
      goldsilver: { slot:'base', name:'A man in a cloak with a paper', tags:['man'], cost:192, natural:'goldsilverhead' },   // 'Ends of Gold or Silver'
      taylordevil:{ slot:'base', name:'A most terrifying devil, wings spread', tags:['devil'], cost:216, natural:'taylordevilhead', heat:3, sell:0.07, tone:'wonder' },   // Taylors Physicke has purged the Divel (1641)
      shadowdevil:{ slot:'base', name:'A black devil, claws raised', tags:['devil'], cost:216, natural:'shadowdevilhead', heat:3, sell:0.07, tone:'wonder' },
      disguisedevil:{ slot:'base', name:'The Devil in disguise, in a long gown', tags:['devil'], cost:240, natural:'disguisedevilhead', heat:2, sell:0.1, tone:'wonder', exclusive:true },   // horns on his cap, a tail at his feet
      milkmaid:   { slot:'base', name:'A milkmaid, pail on her head', tags:['woman','milkmaid'], cost:168, whole:true, sell:0.02 },   // Roxburghe ii
      pikeman:    { slot:'base', name:'A pikeman with his pike', tags:['man','soldier'], cost:192, natural:'pikemanhat', heat:1, tone:'political' },
      horndevil:  { slot:'base', name:'The Devil in a doublet, horned', tags:['devil'], cost:216, whole:true, heat:3, sell:0.07, tone:'wonder' },   // Bagford
      pigface:    { slot:'base', name:'The pig-faced lady', tags:['woman','monster','pigface'], cost:216, whole:true, heat:2, sell:0.08, tone:'wonder' },   // Roxburghe viii: Tannakin Skinker, 1639
      fathertime: { slot:'base', name:'Father Time with his scythe', tags:['time','death'], cost:216, whole:true, sell:0.05, tone:'pious' },   // Roxburghe ii
      kneeling:   { slot:'base', name:'A man kneeling at prayer', tags:['man','prayer'], cost:168, whole:true, sell:0.02, tone:'pious' },   // Roxburghe ii
      swordsman:  { slot:'base', name:'A swordsman with a buckler', tags:['man','soldier','sword'], cost:192, whole:true, heat:1, sell:0.03, tone:'political' },   // Roxburghe ii
      musketeer:  { slot:'base', name:'A musketeer with his musket', tags:['man','soldier','sword'], cost:192, natural:'musketeerhat', heat:1, tone:'political' },
      penitent:   { slot:'base', name:'A woman doing penance, candle in hand', tags:['woman','penance'], cost:192, natural:'penitenthead', heat:1, sell:0.03, tone:'scandal' },
      king:       { slot:'base', name:'A king with his sceptre', tags:['man','finery','royal'], cost:216, natural:'crownhead', heat:3, sell:0.06, tone:'political' },

      // ---- heads ----
      hat:      { slot:'head', name:'A hat and beard', tags:['man'], cost:72 },
      coif:     { slot:'head', name:'A goodwife\'s coif', tags:['woman'], cost:72 },
      cap:      { slot:'head', name:'A scholar\'s cap and beard', tags:['clergy', 'man'], cost:72 },
      lady:     { slot:'head', name:'A lady in her ruff', tags:['woman','finehead'], cost:96, sell:0.03 },
      hood2:    { slot:'head', name:'A crone\'s hood', tags:['woman'], cost:72, heat:1, sell:0.03, tone:'witchcraft' },
      witchhat: { slot:'head', name:'A witch\'s hat', tags:['witch','woman'], cost:72, heat:2, sell:0.06, tone:'witchcraft' },
      horned:   { slot:'head', name:'A horned head, grinning', tags:['devil'], cost:72, heat:3, sell:0.06, tone:'wonder' },
      devilhead:{ slot:'head', name:'A horned head, bearded', tags:['devil'], cost:72, heat:2, sell:0.05, tone:'wonder' },
      aldermanhat:   { slot:'head', name:'A flat cap and a grey beard', tags:['man','alderman'], cost:72 },
      physicianhat:  { slot:'head', name:'A soft cap and long curls', tags:['man','physician'], cost:72 },
      gallanthat:    { slot:'head', name:'A wide hat and a young face', tags:['man','finehead'], cost:72 },
      captainhat:    { slot:'head', name:'A plumed hat and a pointed beard', tags:['man','finehead'], cost:72 },
      helmet:        { slot:'head', name:'A plumed morion helmet', tags:[], sex:'m', cost:72, sell:0.02, tone:'political' },
      broadhat:      { slot:'head', name:'A broad hat and long hair', tags:['man'], cost:72 },
      ruffhead:      { slot:'head', name:'A plumed head-dress and ruff', tags:['woman','finehead'], cost:96, sell:0.03 },
      profilehead:   { slot:'head', name:'A young witch in profile, hair bound', tags:['witch','woman'], cost:72, heat:2, sell:0.05, tone:'witchcraft' },
      hood:          { slot:'head', name:'A woman\'s hood, mouth open', tags:['woman'], cost:72, sell:0.02 },
      wingdevilhead: { slot:'head', name:'A horned head, lyre-horned', tags:['devil'], cost:72, heat:3, sell:0.06, tone:'wonder' },
      drummerhat:    { slot:'head', name:'A drummer\'s fur cap', tags:['man'], cost:72 },
      preacherhat:   { slot:'head', name:'A tall hat, in profile', tags:['man'], cost:72 },
      forgedevilhead:{ slot:'head', name:'A horned head, ears pricked', tags:['devil'], cost:72, heat:3, sell:0.06, tone:'wonder' },
      nosedevilhead: { slot:'head', name:'A horned head with a great nose', tags:['devil'], cost:72, heat:3, sell:0.06, tone:'wonder' },
      hopkinshat:    { slot:'head', name:'A Puritan\'s broad hat', tags:['man','witchfinder'], cost:72 },
      oldwitchhat:   { slot:'head', name:'A tall hat over a witch\'s face', tags:['witch','woman'], cost:72, heat:2, sell:0.05, tone:'witchcraft' },
      chainwitchhat: { slot:'head', name:'A tall hat over a curled head', tags:['witch','woman'], cost:72, heat:2, sell:0.05, tone:'witchcraft' },
      newburyhat:    { slot:'head', name:'An old woman\'s hat and hood', tags:['woman'], cost:72, heat:1, sell:0.03, tone:'witchcraft' },
      fiddlerhead:     { slot:'head', name:'A young man in a soft hat', tags:['man'], cost:72 },
      sweephead:       { slot:'head', name:'A bearded head in a battered hat', tags:['man'], cost:72 },
      matsellerhead:   { slot:'head', name:'A bearded head in a tall hat', tags:['man'], cost:72 },
      broommanhead:    { slot:'head', name:'A young man\'s head', tags:['man'], cost:72 },
      bellmanhead:     { slot:'head', name:'A bearded head in a high hat', tags:['man'], cost:72 },
      pieswomanhead:   { slot:'head', name:'A basket of pies on a woman\'s head', tags:['woman'], cost:84, sell:0.02 },
      orangewomanhead: { slot:'head', name:'A woman\'s head in a high hat', tags:['woman'], cost:72 },
      goldsilverhead:  { slot:'head', name:'A bearded head in a hat and ruff', tags:['man','finehead'], cost:72 },
      taylordevilhead: { slot:'head', name:'A devil\'s spiky head', tags:['devil'], cost:72, heat:3, sell:0.06, tone:'wonder' },
      shadowdevilhead: { slot:'head', name:'A black horned head, mouth open', tags:['devil'], cost:72, heat:3, sell:0.06, tone:'wonder' },
      disguisedevilhead:{ slot:'head', name:'A bearded head in a horned cap', tags:['devil'], cost:84, heat:2, sell:0.07, tone:'wonder', exclusive:true },
      pikemanhat:    { slot:'head', name:'A plumed hat, swaggering', tags:['man'], cost:72 },
      musketeerhat:  { slot:'head', name:'A broad plumed hat and a beard', tags:['man','finehead'], cost:72 },
      penitenthead:  { slot:'head', name:'A woman\'s head under a white sheet', tags:['woman'], cost:72 },
      crownhead:     { slot:'head', name:'A crowned and bearded head', tags:['man','finehead','royal'], cost:96, heat:2, sell:0.04, tone:'political' },

      // ---- a symbol: a small separate cut set beside the figure, as ballad
      // printers set an emblem next to a stock figure. Nothing is held.
      noheld:   { slot:'held', name:'None', tags:[], cost:0, art:'' },
      book:     { slot:'held', name:'A book', tags:['book'], cost:48 },
      knife:    { slot:'held', name:'A bloody knife', tags:['dagger'], cost:48, heat:1, sell:0.04, tone:'scandal' },
      broom:    { slot:'held', name:'A witch\'s broom', tags:['witch'], cost:48, heat:1, sell:0.04, tone:'witchcraft' },
      poppet:   { slot:'held', name:'A wax poppet', tags:['witch'], cost:60, heat:2, sell:0.06, tone:'witchcraft' },
      sword:    { slot:'held', name:'A sword', tags:['sword'], cost:48, heat:1, sell:0.02, tone:'political',
        art: thick(0,0,0,-72,4) + '<polygon points="-2,-72 2,-72 0,-80"/>' + thick(-12,-2,12,-2,4) + thick(0,0,0,6,4) + '<circle cx="0" cy="9" r="4"/>' },
      skull:    { slot:'held', name:'A skull and crossbones', tags:['death'], cost:60, heat:1, sell:0.04, tone:'scandal' },   // 'Vive memor lethi', a German book ornament
      sickle:   { slot:'held', name:'A sickle', tags:['harvest'], cost:48, sell:0.02 },        // from the man among the familiars (wf-scythe)
      lantern:  { slot:'held', name:'A watchman\'s lantern', tags:['watch'], cost:48, sell:0.02 },   // the bellman's (pop-bellman)
      jug:      { slot:'held', name:'A jug of ale', tags:['ale'], cost:48, sell:0.02 },      // beside Amman's gentleman (pop-manglass)
      ship:     { slot:'held', name:'A ship under sail', tags:['ship'], cost:60, sell:0.03 },        // the Griffon
      skull2:   { slot:'held', name:'A small skull and crossbones', tags:['death'], cost:48, heat:1, sell:0.03, tone:'scandal' },
      hourglass:{ slot:'held', name:'An hourglass', tags:['death', 'time'], cost:48, sell:0.02 },
      crown:    { slot:'held', name:'A royal crown', tags:['royal'], cost:60, heat:2, sell:0.04, tone:'political' },   // held up by cherubs in 'A Loyal Song'
      cupid:    { slot:'held', name:'Cupid with his bow', tags:['love'], cost:72, sell:0.05 },   // Bagford
      candle:   { slot:'held', name:'A tall candle', tags:['penance'], cost:36, sell:0.01 },   // the penitent's

      // ---- creatures (familiars and imps): set in the same boxes as the symbols, high or low ----
      nofeet:     { slot:'feet', name:'Nothing', tags:[], cost:0, art:'' },
      // ---- decorations: trees, shrubs and the like. No tags, no talk, no sales;
      // they only make a picture handsomer. Cut from the user's own images
      // (data/woodcuts.js, kind 'decor', with a `size`: its height in units). ----
      // ---- borders: set round the whole sheet, or round the picture itself, as printers framed a broadside with rules or a row of flowers ----
      // (the art is one repeating tile in data/woodcuts.js, kind 'border', laid for the top edge; size: its thickness on the sheet)
      // fancy: how decorative, 0–3. Every bought border sells the same little more (Brandt's exclusive more), so the
      // choice is the customer's taste: one who likes show (borders:'fancy') is pleased by fancy 2 or more, a sober
      // one (borders:'plain') minds it. onShow: in the box of designs to buy or cut from the start;
      // the rest come out of Hans Brandt's Saturday bag, and an exclusive only from him.
      noborder:   { slot:'border', name:'A plain double rule', tags:[], cost:0, art:'', fancy:0 },
      ruleheavy:  { slot:'border', name:'A heavy black rule', tags:[], cost:24, sell:0.01, fancy:0, onShow:true },                // from the frame of the tavern cut (pop-tavern)
      rulethick:  { slot:'border', name:'A thick and thin rule', tags:[], cost:36, sell:0.01, fancy:1, onShow:true },  // from the Mowing-Devil's frame
      knots:      { slot:'border', name:'Printer\'s knots', tags:[], cost:60, sell:0.01, fancy:2 },                     // the flowers between a ballad's columns (block-lovers)
      fleurons:   { slot:'border', name:'A row of fleurons', tags:[], cost:108, sell:0.04, fancy:2, exclusive:true },      // printer's flowers from 'A Certain Relation' (newbury)
      scrolls:    { slot:'border', name:'Scrollwork panels', tags:[], cost:96, sell:0.01, fancy:3 },                    // the strip down the side of a ballad (newbroome)
      erfurt:     { slot:'border', name:'A German flower border, white on black', tags:[], cost:120, sell:0.05, fancy:3, exclusive:true },  // round the Quedlinburg sheet, printed at Erfurt
      gallowsborder:{ slot:'border', name:'A carved strip of ornament', tags:[], cost:72, sell:0.01, fancy:2 },   // down the side of the bargain at the gallows
      nodecor:    { slot:'decor', name:'None', tags:[], cost:0, art:'' },
      tree:       { slot:'decor', name:'A leafy tree', tags:[], cost:60, sell:0.01 },         // from the Devil and the old woman (pop-oldwoman)
      loppedtree: { slot:'decor', name:'A lopped tree', tags:[], cost:60, sell:0.01 },        // from the rider on the road (pop-riderroad)
      bush:       { slot:'decor', name:'A bush', tags:[], cost:48, sell:0.01 },               // from the flying woman (pop-flying)
      tuft:       { slot:'decor', name:'A tuft of plants', tags:[], cost:36, sell:0.01 },
      greenman:   { slot:'decor', name:'A tree with a green man\'s face', tags:[], cost:96, heat:1, sell:0.03, tone:'wonder', exclusive:true },   // sells, but people talk (the fairy-ring cut)
      endive:     { slot:'decor', name:'A flowering herb', tags:[], cost:60, sell:0.01 },     // Parkinson's endive (1656)
      posy:       { slot:'decor', name:'A spray of flowers', tags:['flowers'], cost:48, sell:0.01 },     // Bagford Ballads
      lily:       { slot:'decor', name:'A lily of the valley', tags:['flowers'], cost:60, sell:0.01 },   // Lilly's Collection
      pansy:      { slot:'decor', name:'A heartsease', tags:['flowers','love'], cost:48, sell:0.01 },   // Lilly's Collection
      violet:     { slot:'decor', name:'A violet', tags:['flowers'], cost:48, sell:0.01 },   // Lilly's Collection
      grapes:     { slot:'decor', name:'A bunch of grapes', tags:['vine'], cost:48, sell:0.01 },   // Lilly's Collection
      spinwheel:  { slot:'decor', name:'A spinning wheel', tags:['spinning'], cost:72, sell:0.01 },
      vine:       { slot:'decor', name:'A vine with grapes', tags:['vine'], cost:60, sell:0.01 },
      // buildings and country, for a picture that wants something besides plants (Ashton's chapbooks, Roxburghe)
      windmill:   { slot:'decor', name:'A windmill', tags:['windmill'], cost:72, sell:0.01 },
      cottage:    { slot:'decor', name:'A cottage', tags:[], cost:66, sell:0.01 },
      houseside:  { slot:'decor', name:'The end of a house', tags:[], cost:66, sell:0.01 },
      tower:      { slot:'decor', name:'A round tower', tags:[], cost:72, sell:0.01 },
      gatehouse:  { slot:'decor', name:'A castle gatehouse', tags:[], cost:72, sell:0.01 },
      fence:      { slot:'decor', name:'A fence and stile', tags:[], cost:48, sell:0.01 },
      hills:      { slot:'decor', name:'Hills in the distance, a house on them', tags:[], cost:60, sell:0.01 },
      // exclusive decorations: only out of Hans Brandt's Saturday bag, and they sell a little more
      sunflower:  { slot:'decor', name:'A sunflower', tags:['flowers'], cost:80, sell:0.02, exclusive:true },   // beside the woman with the fan (wf-witchfan)
      stump:      { slot:'decor', name:'A gnarled stump', tags:[], cost:88, sell:0.02, exclusive:true },   // the North Berwick sheet
      barrels:    { slot:'decor', name:'Barrels', tags:[], cost:80, sell:0.02, exclusive:true },
      hyacinth:   { slot:'decor', name:'A hyacinth', tags:['flowers'], cost:80, sell:0.02, exclusive:true },   // a Dutch flower cut of 1650
      tulip:      { slot:'decor', name:'A tulip', tags:['flowers'], cost:88, sell:0.02, exclusive:true },        // the North Berwick sheet     // from the Devil and the old woman (pop-oldwoman)
      cat:        { slot:'feet', name:'A striped cat', tags:['familiar', 'cat'], cost:72, heat:2, sell:0.06, tone:'witchcraft' },
      toad:       { slot:'feet', name:'A toad', tags:['familiar', 'toad'], cost:72, heat:2, sell:0.06, tone:'witchcraft' },
      morosecat:  { slot:'feet', name:'A morose cat', tags:['familiar', 'cat'], cost:72, heat:2, sell:0.06, tone:'witchcraft' },   // 'a cat may look upon a king'
      fairydance: { slot:'feet', name:'A ring of fairies', tags:['familiar'], cost:84, heat:2, sell:0.05, tone:'wonder' },
      toad2:      { slot:'feet', name:'A squatting toad', tags:['familiar', 'toad'], cost:72, heat:2, sell:0.06, tone:'witchcraft' },   // under the soldiers' fire (pop-pipe)
      snake:      { slot:'feet', name:'A serpent', tags:['familiar', 'serpent'], cost:72, heat:2, sell:0.06, tone:'witchcraft' },
      // Hopkins's own imps, named on his frontispiece. Jarmara, Vinegar Tom and
      // Newes are exclusive: only out of Hans Brandt's Saturday bag, never
      // brought into view by a job, and they sell better than any ordinary familiar.
      jarmara:    { slot:'feet', name:'Jarmara, a fat spaniel imp', tags:['familiar', 'dog'], cost:88, heat:1, sell:0.08, tone:'witchcraft', exclusive:true },
      holt:       { slot:'feet', name:'A kitten imp', tags:['familiar', 'cat'], cost:72, heat:2, sell:0.06, tone:'witchcraft' },
      sacke:      { slot:'feet', name:'A black coney imp', tags:['familiar', 'coney'], cost:72, heat:2, sell:0.06, tone:'witchcraft' },
      blackdog:   { slot:'feet', name:'A black dog, shot', tags:['familiar', 'dog'], cost:72, heat:2, sell:0.05, tone:'witchcraft' },
      hog:        { slot:'feet', name:'A black hog', tags:['familiar', 'pig'], cost:72, heat:1, sell:0.04, tone:'witchcraft' },
      vinegartom: { slot:'feet', name:'A horned imp called Vinegar Tom', tags:['familiar','devil'], cost:120, heat:3, sell:0.12, tone:'witchcraft', exclusive:true },
      newes:      { slot:'feet', name:'A polecat imp called Newes', tags:['familiar', 'polecat'], cost:88, heat:2, sell:0.09, tone:'witchcraft', exclusive:true },
      // more familiars and imps
      dancedog:   { slot:'feet', name:'A black dog, dancing', tags:['familiar', 'dog'], cost:72, heat:2, sell:0.05, tone:'witchcraft' },
      dogimps:    { slot:'feet', name:'Three imps riding a black dog', tags:['familiar', 'devil', 'dog'], cost:96, heat:3, sell:0.08, tone:'witchcraft' },
      beast:      { slot:'feet', name:'A horned beast, chained', tags:['familiar','devil'], cost:96, heat:3, sell:0.07, tone:'wonder' },
      crow:       { slot:'feet', name:'A crow', tags:['familiar', 'crow'], cost:60, heat:1, sell:0.03, tone:'witchcraft' },
      raven:      { slot:'feet', name:'A raven', tags:['familiar', 'raven'], cost:60, heat:1, sell:0.03, tone:'witchcraft' },
      owl:        { slot:'feet', name:'An owl with a cat\'s face', tags:['familiar', 'owl'], cost:72, heat:2, sell:0.05, tone:'witchcraft' },
      batraven:   { slot:'feet', name:'A raven with bat\'s wings', tags:['familiar', 'devil', 'raven'], cost:72, heat:2, sell:0.06, tone:'witchcraft' },
      impbird:    { slot:'feet', name:'A flying imp, beaked', tags:['familiar','devil'], cost:72, heat:2, sell:0.05, tone:'wonder' },
      impfly:     { slot:'feet', name:'A flying imp with four wings', tags:['familiar','devil'], cost:72, heat:2, sell:0.05, tone:'wonder' },
      impdragon:  { slot:'feet', name:'A flying imp, long-tailed', tags:['familiar','devil'], cost:72, heat:2, sell:0.05, tone:'wonder' },
      wingserpent:{ slot:'feet', name:'A winged serpent', tags:['familiar', 'devil', 'serpent'], cost:96, heat:3, sell:0.07, tone:'wonder' },
      badger:     { slot:'feet', name:'A badger', tags:[], cost:60, sell:0.03 },
      ram:        { slot:'feet', name:'A ram', tags:['ram'], cost:60, sell:0.03 },        // Jost Amman, 1569
      usurerdevil:{ slot:'feet', name:'A winged imp', tags:['familiar','devil'], cost:72, heat:2, sell:0.05, tone:'wonder' },   // over the English Usurer's shoulder
      hare:       { slot:'feet', name:'A hare playing pipe and tabor', tags:['hare'], cost:96, sell:0.08, tone:'wonder', exclusive:true },   // from the cony-catching sheet
      batsmoke:   { slot:'feet', name:'Bats in a plume of smoke', tags:['familiar','devil'], cost:108, heat:2, sell:0.09, tone:'witchcraft', exclusive:true },   // out of Grandier's fire at Loudun (1634)
      lion:       { slot:'feet', name:'A lion', tags:['lion'], cost:72, sell:0.03 },
      // the 2026-12-27 batch (Roxburghe, Ashton's chapbooks and humour)
      elephant:   { slot:'feet', name:'An elephant and castle', tags:['elephant'], cost:96, sell:0.05, tone:'wonder' },      // Roxburghe Ballads vi
      phoenix:    { slot:'feet', name:'A crowned phoenix in the flames', tags:['royal'], cost:96, heat:1, sell:0.05, tone:'political' },   // the King's hope rising (Roxburghe v)
      monkey:     { slot:'feet', name:'Prince Rupert\'s monkey', tags:['monkey'], cost:84, heat:2, sell:0.06, tone:'political' },   // the 1643 squib on the Prince's pets (Ashton)
      lamb:       { slot:'feet', name:'A lamb', tags:['lamb'], cost:48, sell:0.02, tone:'pious' },
      pig:        { slot:'feet', name:'A pig', tags:['pig'], cost:48, sell:0.02 },   // Pepys
      wolfdog:    { slot:'feet', name:'A lean dog', tags:['dog'], cost:48, sell:0.02 },   // Pepys
      seamonster: { slot:'feet', name:'A sea monster', tags:['fish','monster'], cost:96, heat:1, sell:0.07, tone:'wonder' },   // Pepys
      turkey:     { slot:'feet', name:'A turkey cock', tags:['turkey'], cost:60, sell:0.03 },   // Roxburghe vi
      eagle:      { slot:'feet', name:'A crowned eagle with orb and sceptre', tags:['eagle','royal'], cost:96, heat:2, sell:0.06, tone:'political' },   // Roxburghe vi
      stag:       { slot:'feet', name:'A stag lying down', tags:['stag'], cost:72, sell:0.03 },   // Roxburghe vii
      wolf:       { slot:'feet', name:'A wolf, leaping', tags:['wolf'], cost:72, heat:1, sell:0.04 },   // Roxburghe i
      hound:      { slot:'feet', name:'A hound in a collar', tags:['dog'], cost:60, sell:0.03 },   // Pepys
      hare2:      { slot:'feet', name:'A hare running', tags:['hare'], cost:60, sell:0.03 },   // Pepys
      lionpassant:{ slot:'feet', name:'A lion, his tongue out', tags:['lion'], cost:72, sell:0.04 },   // Bagford
      dragon:     { slot:'feet', name:'The Dragon of Wantley', tags:['dragon','monster'], cost:120, heat:2, sell:0.08, tone:'wonder' },   // Roxburghe viii: rough cut, to tidy in the editor
      bear:       { slot:'feet', name:'A dancing bear', tags:['bear'], cost:72, sell:0.04 },   // Roxburghe viii: rough cut, to tidy in the editor
      fish:       { slot:'feet', name:'A great fish', tags:['fish'], cost:60, sell:0.03, tone:'wonder' }
    }
  };

  /* ---------------- the people ----------------
   * Everyone you deal with. All fictional; real people appear only in the news.
   * likes / dislikes: text tiers that raise or lower this customer's goodwill
   *            on top of the usual +1 for work delivered.
   * standing:  'honest' customers stay away from a shop with a bad name;
   *            'shady' ones only come to one; 'godly' patrons only to a shop
   *            with a godly name (see ECONOMY.reputation). Honest and godly
   *            customers pay more the better your name.
   * payMult:   below 1 haggles, above 1 pays handsomely.
   * dueShift:  days added to (or taken off) every deadline they give.
   * patience:  days an offer waits at the counter before they give up on you.
   * picky:     minds a stand-in picture (goodwill −2 instead of nothing), and
   *            pieces nobody asked for, put in only to make talk or sell, and
   *            any symbol nobody asked for (−1).
   * likesDecor: likes a decoration in a figure picture (goodwill +1). Each
   *            decoration sells a very little more, so a picky customer counts
   *            it as padding, like any piece put in only to sell.
   * borders:   'fancy' likes a decorative border (fancy 2 or more), round the
   *            sheet or the picture (goodwill +1); 'plain' minds one (−1), and
   *            likes a plain double rule round the picture (+1).
   */
  const CHARACTERS = {
    tobias: { name:'Tobias Ward', trade:'ballad-monger',
      sketch:'Three unsold sheets curling under his arm, and always wanting it hotter.',
      likes:['sensational','inflammatory'], payMult:0.85, patience:1, likesDecor:true, borders:'fancy' },
    rowe:   { she:true, name:'Mistress Ann Rowe', trade:'stationer\'s widow', standing:'honest',
      sketch:'Runs her late husband\'s shop in St Paul\'s Churchyard. Steady work, prompt pay, and no patience for scandal.',
      dislikes:['inflammatory'], picky:true, patience:3, borders:'plain' },
    crane:  { name:'Master Josiah Crane', trade:'minister', standing:'honest',
      sketch:'Preaches at St Antholin\'s. Gentle one week, thunderous the next.',
      likes:['plain'], dislikes:['inflammatory'], patience:3, borders:'plain' },
    thorne: { name:'Mr Thorne', trade:'gentleman down from Essex',
      sketch:'Pays in good silver for news of witches, “as they are seen”.',
      likes:['sensational','inflammatory'], dislikes:['plain'], payMult:1.2, borders:'fancy' },
    clerk:  { name:'The Westminster clerk', trade:'clerk to the Commons', standing:'honest',
      sketch:'Official work, official pay, and an official frown for printers in trouble.',
      dislikes:['sensational','inflammatory'], picky:true, dueShift:-1, borders:'plain' },
    kit:    { name:'Kit Barlow', trade:'news-hawker', exact:'loose',
      sketch:'Cries the news from Fleet Street to the Exchange. Speed over scruple.',
      likes:['sensational'], payMult:0.9, patience:1 },
    // only come to a shop with a godly name, and pay handsomely
    haddon: { she:true, name:'The Lady Haddon', trade:'godly widow of Lothbury', standing:'godly',
      sketch:'Endows almshouses and lectures, and pays for every word to be printed fair. She will not set foot in a shop with a bad name.',
      likes:['plain'], dislikes:['sensational','inflammatory'], picky:true, payMult:1.3, patience:3, borders:'plain' },
    fenner: { name:'Alderman Fenner', trade:'of the Grocers\' Company', standing:'godly', exact:'strict',
      sketch:'Gives to every godly cause in the City, and likes his giving known.',
      likes:['plain'], dislikes:['sensational','inflammatory'], payMult:1.2, patience:2, likesDecor:true, borders:'fancy' },
    // only come to a shop with a bad name
    sly:    { name:'Nathaniel Sly', trade:'pamphlet-seller', standing:'shady', exact:'loose',
      sketch:'Sells from a barrow and never in the same street twice. Pays well, and asks for it yesterday.',
      likes:['inflammatory'], dislikes:['plain'], payMult:1.25, dueShift:-1, patience:1 },
    hobbes: { name:'Captain Hobbes', trade:'disbanded officer', standing:'shady',
      sketch:'Owed eight months\' pay by Parliament, and wants the town to know it.',
      likes:['sensational','inflammatory'], dislikes:['plain'], picky:true, payMult:1.1, dueShift:-1 },
    pye:    { name:'Dr Gideon Pye', trade:'mountebank',
      sketch:'Sells a cordial water from a stage in Smithfield. Every bill a little more learned than the last.',
      likes:['sensational'], dislikes:['plain'], payMult:1.1, patience:2, likesDecor:true, borders:'fancy' },
    // not customers
    pell:   { name:'Ezra Pell', trade:'paper merchant',
      sketch:'Paper from Normandy, ink from his own boiling-house.' },
    hale:   { name:'Mr Hale', trade:'constable',
      sketch:'Brings the law\'s news to your door himself.' },
    brandt: { name:'Hans Brandt', trade:'block-cutter',
      sketch:'A Fleming in Shoe Lane, with plugs for every body in his window.' },
    gilby:  { she:true, name:'Old Mother Gilby', trade:'moneylender',
      sketch:'Lends to anyone. Collects from everyone.' },
    // the story threads (see STORIES). `story`: listed with your customers only once met.
    sparrow:   { name:'Mr Silas Sparrow', trade:'of the Committee of Examinations', story:true,
      sketch:'Buys nothing. Remembers everything.' },
    tench:  { name:'Amos Tench', trade:'of Coleman Street', story:true,
      sketch:'A quiet man with ink under his nails and a paper in his coat that Parliament has not licensed.' },
    crouch: { name:'Master Obadiah Crouch', trade:'of the witchfinder\'s company', story:true,
      sketch:'Rides with the witchfinder through Essex and Suffolk, and pays well to have it known.',
      likes:['sensational','inflammatory'], payMult:1.3 },
    ashby:  { name:'Master Samuel Ashby', trade:'vicar of Kimbolton', story:true, standing:'honest',
      sketch:'A country parson who has watched the searchers at work, and does not like what he saw.',
      likes:['plain'], dislikes:['sensational','inflammatory'], patience:3 },
    harrow: { she:true, name:'Goody Harrow', trade:'of Southwark', story:true,
      sketch:'Old, poor, and named in one of your sheets.' },
    kral:   { name:'Doctor Tycho Vulcanus', trade:'alchemist, late of Prague', story:true,
      sketch:'Says he blew the bellows for the Emperor Rudolf\'s gold-makers as a boy. Pays in good coin so far, and smells of sulphur.',
      likes:['plain','sensational'], payMult:1.2, patience:3 }
  };

  /* Portraits: assets/portraits/<id>.jpg, cut from period engravings by
   * tools/portraits/crop.py (the crops are in data/portraits.js). The
   * sitters are real people, used only for their faces. Anyone not listed
   * shows their initials. */
  const PORTRAITS = ['tobias','rowe','crane','thorne','clerk','kit','sly','hobbes','pye','fenner',
    'pell','hale','brandt','gilby','sparrow','tench','crouch','ashby','harrow','kral'];
  PORTRAITS.forEach(id => { CHARACTERS[id].portrait = 'assets/portraits/' + id + '.jpg'; });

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
    /* Scenes: a figure in a setting. More cutting, more pay, and two days'
     * work: whoever prints one is busy tomorrow as well (`days`). */
    { id:'chelmsford', from:'thorne', kind:'Scene', days:2,
      line:'The hanging at Chelmsford: the gallows, and one of the witches brought to it, waiting her turn. A big picture, mind — I\'ll pay for the cutting.',
      ask:['witch','gallows'], pay:180, paper:2, ink:1, due:5, weight:1,
      texts:[
        { tier:'plain', headline:'THE EXECUTION AT CHELMSFORD', gist:'Of the women condemned at the assizes, and their end.', mult:1, heat:8, tone:'witchcraft' },
        { tier:'sensational', headline:'TEN WITCHES HANGED', gist:'Their last confessions on the ladder, and the imps that fled.', mult:1.5, heat:18, tone:'witchcraft' },
        { tier:'inflammatory', headline:'NOT THE LAST OF THEM', gist:'The gallows at Chelmsford is not big enough. Look to your own parish.', mult:2.8, heat:30, tone:'witchcraft' }
      ] },
    { id:'york-wonder', from:'kit', kind:'Scene', days:2,
      line:'The Devil seen walking under the walls of York. The town behind him, so they know it\'s true.',
      ask:['devil','town'], pay:150, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'A STRANGE SIGHT AT YORK', gist:'Of a dark figure seen by the watch under Micklegate Bar.', mult:1, heat:3, tone:'wonder' },
        { tier:'sensational', headline:'THE DEVIL AT YORK', gist:'Horned and tall, seen by twenty, and the dogs would not go near.', mult:1.5, heat:11, tone:'wonder' },
        { tier:'inflammatory', headline:'YORK GIVEN TO THE DEVIL', gist:'For harbouring the King\'s men. God\'s judgement on a malignant city.', mult:2.8, heat:24, tone:'political' }
      ] },
    { id:'wanton-wife', from:'tobias', kind:'Scene', days:2,
      line:'A wife at home, and what she gets up to while he\'s at the Exchange. Show the room — they like to see inside.',
      ask:['woman','indoors'], pay:132, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'THE GOOD WIFE\'S GARLAND', gist:'A merry song of a careful housewife and her thrifty ways.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'THE CUCKOLD\'S COMPLAINT', gist:'How a mercer came home early, and what was behind the door.', mult:1.6, heat:9, tone:'scandal' },
        { tier:'inflammatory', headline:'A TRUE SCANDAL IN CHEAPSIDE', gist:'The goldsmith\'s wife, her gallant, and the price she sets — with the street named.', mult:2.8, heat:20, tone:'scandal' }
      ] },
    /* ---- the 2026-12-27 batch: jobs that ask for the new pieces ---- */
    { id:'n-cutlers', from:'fenner', kind:'Broadside', once:true, minWeek:2,
      line:'The Cutlers\' Company keep their feast on Thursday. Their arms have an elephant with a castle on his back — put the beast at the head of the bill of fare, and a gentleman under it to carve.',
      ask:['elephant', 'man'], pay:84, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE CUTLERS\' FEAST', gist:'The bill of fare at their hall, the order of the toasts, and the wardens\' names.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'A BEAST THAT CARRIES A CASTLE', gist:'What the elephant is, how much he eats, and why the cutlers took him for their arms.', mult:1.5, heat:6, tone:'wonder' } ] },
    { id:'n-rupert', from:'hobbes', kind:'Satire', once:true, minWeek:2,
      line:'They\'re singing the old song about Prince Rupert\'s monkey again in the taverns by the Strand. The monkey, and a soldier gaping at her. The Prince is gone over the water and can\'t answer.',
      ask:['monkey', 'soldier'], pay:72, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A JEST OF THE LATE WARS', gist:'The old squib on the Prince\'s dog and his monkey, printed again for the merry.', mult:1, heat:4, tone:'political' },
        { tier:'sensational', headline:'PRINCE RUPERT\'S MONKEY TURNED WITCH', gist:'She wears a petticoat, rides upon his dog, and fetches him news out of the enemy\'s tents.', mult:1.7, heat:14, tone:'political' },
        { tier:'inflammatory', headline:'THE CAVALIERS KEEP FAMILIARS', gist:'Dogs, monkeys and worse: what the King\'s officers fed at table, and what it fetched them.', mult:2.6, heat:24, tone:'political' } ] },
    { id:'n-penance', from:'crane', kind:'Godly sheet', once:true,
      line:'A woman of St Giles is to stand in a white sheet in the church porch on Sunday, a candle in her hand, for what she did. Her penance, plainly set down, as a warning.',
      ask:['penance'], pay:48, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A PENANCE AT ST GILES', gist:'The order of the court, the words she must say, and a prayer for the parish.', mult:1, heat:-2, tone:'pious' },
        { tier:'sensational', headline:'IN A WHITE SHEET BEFORE THE WHOLE PARISH', gist:'Her fall, her neighbours\' talk, and her tears at the church door.', mult:1.5, heat:8, tone:'scandal' },
        { tier:'inflammatory', headline:'THE WOMAN AND THE CURATE', gist:'Who else should have stood beside her in a sheet — and why the curate kept his house that Sunday.', mult:2.6, heat:22, tone:'scandal' } ] },
    { id:'n-kingsong', from:'hobbes', kind:'Ballad', once:true, minWeek:3,
      line:'A loyal song for the King at Hampton Court. His Majesty with his crown on — a crowned head, mind — and no names. I\'ll sell them under my cloak.',
      ask:['royal', 'man'], pay:96, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A LOYAL SONG', gist:'A prayer for the King\'s health and a good peace between him and his Parliament.', mult:1, heat:6, tone:'political' },
        { tier:'sensational', headline:'THE KING SHALL ENJOY HIS OWN AGAIN', gist:'The old tune with new words: the crown restored and the Committee-men hanged.', mult:1.8, heat:20, tone:'political' },
        { tier:'inflammatory', headline:'A PRISONER IN HIS OWN HOUSE', gist:'How the Army keeps the King, what they mean to do with him, and who will answer for it.', mult:2.9, heat:32, tone:'political' } ] },
    { id:'n-phoenix', from:'sly', kind:'Pamphlet', once:true, minWeek:3,
      line:'A little thing for the King\'s friends: the phoenix with a crown, rising out of the fire. They\'ll know what it means. Nobody else need.',
      ask:['royal'], pay:66, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'THE PHOENIX OF THE AGE', gist:'A learned discourse on that bird, which dies in the fire and rises out of its own ashes.', mult:1, heat:3, tone:'wonder' },
        { tier:'sensational', headline:'OUT OF THE ASHES', gist:'A riddle in verse: what crown went into the fire, and what will rise out of it.', mult:1.7, heat:16, tone:'political' } ] },
    { id:'n-milkmaid', from:'tobias', kind:'Ballad', once:true,
      line:'The milkmaid\'s song — they want it every spring. The maid with her pail on her head, and flowers by her. Plenty of flowers.',
      ask:['milkmaid', 'flowers'], pay:42, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE MILKMAID\'S LIFE', gist:'A pleasant new song of the merry milkmaid, who sings at her pail morning and night.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'THE MILKMAID AND THE SQUIRE', gist:'How a squire met her at the stile, and what she spilled, and what he paid.', mult:1.6, heat:8, tone:'scandal' } ] },
    { id:'n-housewife', from:'crane', kind:'Godly ballad', once:true,
      line:'A ballad for good wives: a woman at her spinning wheel, as Solomon says, who seeketh wool and flax. Nothing silly.',
      ask:['woman', 'spinning'], pay:42, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE VIRTUOUS WIFE', gist:'A godly ballad on the last chapter of the Proverbs: her price is far above rubies.', mult:1, heat:-1, tone:'pious' },
        { tier:'sensational', headline:'THE IDLE WIFE AND THE BUSY ONE', gist:'Two neighbours: one spins, one gossips, and what became of each husband.', mult:1.4, heat:4, tone:'plain' } ] },
    { id:'n-sack', from:'tobias', kind:'Ballad', once:true,
      line:'A drinking song in praise of sack. A good fellow, and the vine over him. They sing it in the Mitre till the watch comes.',
      ask:['man', 'vine'], pay:40, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'IN PRAISE OF SACK', gist:'A merry new song of the grape, to be sung to the tune of the Spanish Lady.', mult:1, heat:1, tone:'plain' },
        { tier:'sensational', headline:'THE DRUNKARD\'S DELIGHT', gist:'How a cobbler drank his last and woke in the Counter with his wife at the grate.', mult:1.5, heat:6, tone:'scandal' } ] },
    { id:'n-lamb', from:'crane', kind:'Godly sheet', once:true,
      line:'For the children of the parish: the Lamb, and a verse under it. A plain picture, nothing else on the page.',
      ask:['lamb'], pay:36, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'BEHOLD THE LAMB', gist:'A short catechism for children, with the picture of the Lamb to learn it by.', mult:1, heat:-2, tone:'pious' } ] },
    { id:'n-fish', from:'kit', kind:'Wonder', once:true,
      line:'A great fish taken at Greenwich, twenty foot long, with a face like a man\'s. The fish on the page, and whatever else you\'ve got that\'s strange. Today\'s talk, mind.',
      ask:['fish'], pay:60, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A GREAT FISH AT GREENWICH', gist:'Its length, its weight, and the watermen who took it, set down truly.', mult:1, heat:2, tone:'wonder' },
        { tier:'sensational', headline:'A FISH WITH A MAN\'S FACE', gist:'It groaned when they cut it, and the river ran red at the turn of the tide.', mult:1.7, heat:12, tone:'wonder' },
        { tier:'inflammatory', headline:'A SIGN OVER THE CITY', gist:'Such a fish came before the plague of \'25: what this one foretells for London.', mult:2.6, heat:22, tone:'wonder' } ] },
    { id:'n-lilywater', from:'pye', kind:'Quack\'s bill', once:true,
      line:'My lily-water, for the complexion. A lily on the bill — flowers, flowers — and a lady who has used it. Ladies don\'t read; they look.',
      ask:['flowers', 'woman'], pay:54, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'DR PYE\'S LILY-WATER', gist:'For freckles, morphew and sunburn. Sold at his lodging by the Royal Exchange.', mult:1, heat:1, tone:'plain' },
        { tier:'sensational', headline:'A LADY OF FIFTY MADE FIFTEEN', gist:'The water that cleared a countess\'s face in a night — her name withheld, her husband amazed.', mult:1.6, heat:8, tone:'wonder' } ] },
    { id:'n-army', from:'kit', kind:'News', once:true, minWeek:3,
      line:'The Army\'s at Hounslow Heath and coming in. Pikes and muskets — a soldier with a sword at his side. Everyone wants to know which way they\'ll march.',
      ask:['soldier', 'sword'], pay:66, paper:1, ink:1, due:1, weight:2,
      texts:[
        { tier:'plain', headline:'NEWS FROM HOUNSLOW HEATH', gist:'The regiments, their colours, and the General\'s letter to the Lord Mayor.', mult:1, heat:4, tone:'political' },
        { tier:'sensational', headline:'THE ARMY AT THE GATES', gist:'Twenty thousand men by Thursday, and the trained bands told to stand down.', mult:1.7, heat:16, tone:'political' } ] },
    { id:'n-cupid', from:'tobias', kind:'Ballad', once:true,
      line:'A love song for the apprentices to buy their sweethearts. Cupid with his bow on it, and a heartsease if you\'ve one. Pretty, mind: they pay a penny for pretty.',
      ask:['love'], pay:38, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'THE CONSTANT LOVER', gist:'A young man swears by Cupid\'s bow to be true till Michaelmas, and longer.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'CUPID\'S CRUEL DART', gist:'A maid of Cheapside, shot through, pines in the window for a ship that never comes.', mult:1.5, heat:4, tone:'scandal' },
        { tier:'inflammatory', headline:'THE WANTON WOUND', gist:'What Cupid did in the hayloft, and who found them there in the morning.', mult:2.2, heat:12, tone:'scandal' } ] },
    { id:'n-pig', from:'kit', kind:'Wonder', once:true,
      line:'A learned pig at Bartholomew Fair: counts, spells, and knows a Papist by his smell. The pig, and the man who keeps it. Folk are queuing.',
      ask:['pig', 'man'], pay:46, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'THE LEARNED PIG', gist:'Where to see it, what it does, and what the keeper charges at the booth.', mult:1, heat:1, tone:'wonder' },
        { tier:'sensational', headline:'A PIG THAT READS', gist:'It spelt out the name of a lord, and the lord was dead by Sunday.', mult:1.6, heat:8, tone:'wonder' },
        { tier:'inflammatory', headline:'THE PIG THAT SMELLS OUT PAPISTS', gist:'Taken round the Strand on a string, it stopped and grunted at three doors.', mult:2.3, heat:18, tone:'political' } ] },
    { id:'n-dog', from:'rowe', kind:'Notice', once:true,
      line:'My dog is lost, lean and grey, answers to Captain: he was my late husband\'s. The dog on the bill, and the reward under it. Nothing fancy.',
      ask:['dog'], pay:24, paper:1, ink:1, due:2, weight:1,
      texts:[
        { tier:'plain', headline:'LOST, A GREY DOG', gist:'Lean, grey, a torn ear, answers to Captain. Five shillings to whoever brings him to Mistress Rowe in St Paul\'s Churchyard.', mult:1, heat:0, tone:'plain' } ] },
    { id:'n-time', from:'crane', kind:'Godly sheet', once:true,
      line:'For the New Year: Father Time with his scythe and his glass, and a verse to remember our ends by. No foolery about him.',
      ask:['time'], pay:44, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'TIME\'S GLASS RUNS OUT', gist:'A verse for the New Year: the hours fly, and the scythe spares no one.', mult:1, heat:-2, tone:'pious' },
        { tier:'sensational', headline:'THE LAST YEAR OF THE WORLD', gist:'The numbers of Daniel worked out: this is the year, and the scythe is sharpened.', mult:1.6, heat:8, tone:'zealous' } ] },
    { id:'n-prayer', from:'haddon', kind:'Godly sheet', once:true,
      line:'A prayer for those in prison, with a man on his knees at the head of it. Seemly. I shall give them away at Newgate myself.',
      ask:['prayer'], pay:40, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A PRAYER FOR PRISONERS', gist:'For debtors and the condemned: comfort, and the hope of mercy.', mult:1, heat:-3, tone:'pious' },
        { tier:'sensational', headline:'THE PRAYER OF A CONDEMNED MAN', gist:'His last words before the cart, set down by the ordinary of Newgate.', mult:1.5, heat:4, tone:'pious' } ] },
    { id:'n-seamonster', from:'kit', kind:'Wonder', once:true,
      line:'A sea monster seen off Harwich by the whole crew of a collier. The monster big on the page, and any strange beasts you\'ve got with it. They\'ll take three apiece.',
      ask:['monster'], pay:64, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A MONSTER OFF HARWICH', gist:'Its length and teeth, as the master of the collier swore to them before the mayor.', mult:1, heat:2, tone:'wonder' },
        { tier:'sensational', headline:'IT SWALLOWED A SHIP WHOLE', gist:'Eleven men and a dog went down its throat; the dog came back.', mult:1.7, heat:12, tone:'wonder' },
        { tier:'inflammatory', headline:'THE BEAST FROM THE SEA', gist:'As it is written in the Revelation: the beast rises, and London is its harbour.', mult:2.5, heat:22, tone:'zealous' } ] },
    { id:'n-devilfair', from:'sly', kind:'Wonder', once:true,
      line:'The Devil seen in a doublet at a tavern in Southwark, horns and all, drinking with the drapers. The Devil on it, and his company if you\'ve got them. Hot as you dare.',
      ask:['devil'], pay:58, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A STRANGE GUEST AT THE BEAR', gist:'A tall stranger, cloven-footed, paid in gold that turned to leaves by morning.', mult:1, heat:3, tone:'wonder' },
        { tier:'sensational', headline:'THE DEVIL DRINKS IN SOUTHWARK', gist:'He drank the drapers under the table and left with two of their souls in his hat.', mult:1.7, heat:12, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THE DEVIL KEEPS A TAVERN', gist:'He has taken the lease of the Bear: who pays his rent, and who drinks there yet.', mult:2.4, heat:20, tone:'witchcraft' } ] },
    { id:'n-pigface', from:'kit', kind:'Wonder', once:true,
      line:'The pig-faced lady is in town again — a Dutch gentlewoman, forty thousand pound to whoever marries her. Her on the page, snout and all. They\'ll laugh and buy two.',
      ask:['pigface'], pay:56, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A STRANGE GENTLEWOMAN', gist:'Her face, her fortune, and the trough she eats from in silver, as the servants tell it.', mult:1, heat:3, tone:'wonder' },
        { tier:'sensational', headline:'THE PIG-FACED LADY SEEKS A HUSBAND', gist:'Forty thousand pound and a snout: the suitors who came, and how fast they went.', mult:1.7, heat:10, tone:'wonder' },
        { tier:'inflammatory', headline:'A WITCH\'S CURSE ON A MOTHER', gist:'Her mother refused a beggar-woman, and the beggar answered: so shall your child be a pig.', mult:2.3, heat:18, tone:'witchcraft' } ] },
    { id:'n-hunt', from:'tobias', kind:'Ballad', once:true,
      line:'A hunting song for the country gentlemen in town for the law terms: the hound, the hare, a stag if you\'ve got one. Merry, mind; no politics.',
      ask:['dog', 'hare'], pay:44, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'THE MERRY HUNTSMAN', gist:'Up in the morning early, the hounds in full cry, and home to a pie by noon.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'THE HUNTSMAN AND THE MILLER\'S WIFE', gist:'He lost the hare and found something better in the mill.', mult:1.5, heat:5, tone:'scandal' } ] },
    { id:'n-eagle', from:'hobbes', kind:'Broadside', once:true,
      line:'News of the Emperor\'s armies on the Rhine. His eagle on it, crowned, orb and sceptre. The officers back from Germany will buy, if it looks like the real thing.',
      ask:['eagle'], pay:52, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'NEWS FROM THE RHINE', gist:'The Emperor\'s troops at Breisach, the Swedes across the river, and the price of bread in Strasbourg.', mult:1, heat:1, tone:'political' },
        { tier:'sensational', headline:'THE EAGLE STOOPS', gist:'A town sacked, the women in the river: as an English officer saw it.', mult:1.6, heat:8, tone:'political' },
        { tier:'inflammatory', headline:'THE POPISH EAGLE COMES FOR ENGLAND', gist:'The Emperor and the Pope have a fleet; the King has written to them both.', mult:2.4, heat:20, tone:'political' } ] },
    { id:'n-wolf', from:'crane', kind:'Godly sheet', once:true,
      line:'A sermon on false teachers: wolves in sheep\'s clothing. The wolf on it, leaping, and a lamb if you have one. Plainly done.',
      ask:['wolf'], pay:40, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'BEWARE OF WOLVES', gist:'Matthew vii: by their fruits ye shall know them. A sermon preached at St Antholin\'s.', mult:1, heat:-2, tone:'pious' },
        { tier:'sensational', headline:'THE WOLVES ARE IN THE PULPITS', gist:'Named: three preachers of the City who feed on their flocks.', mult:1.6, heat:9, tone:'zealous' } ] },
    { id:'n-lion', from:'kit', kind:'Wonder', once:true,
      line:'The lions at the Tower have whelped, and the keeper says it means a king will fall. The lion on the page; any other beasts you\'ve got. People queue at the Tower for this.',
      ask:['lion'], pay:50, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'LION WHELPS AT THE TOWER', gist:'Three whelps, born on a Tuesday, and the keeper\'s account of the birth.', mult:1, heat:1, tone:'wonder' },
        { tier:'sensational', headline:'THE LIONS ROARED ALL NIGHT', gist:'The old lion died the same hour: what the warders say it means.', mult:1.6, heat:9, tone:'wonder' },
        { tier:'inflammatory', headline:'WHEN THE TOWER LION DIES, A KING DIES', gist:'It was so with Elizabeth and with James: who is next, at Holmby House?', mult:2.5, heat:22, tone:'political' } ] },
    { id:'n-dragon', from:'tobias', kind:'Ballad', once:true,
      line:'The Dragon of Wantley: ate the children, the churches and the trees of Yorkshire, till More of More Hall kicked it in the backside. The dragon big on it. They sing it in every alehouse.',
      ask:['dragon'], pay:52, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'THE DRAGON OF WANTLEY', gist:'How More of More Hall, in spiked armour, slew the dragon with one kick.', mult:1, heat:2, tone:'wonder' },
        { tier:'sensational', headline:'THE DRAGON ATE THE CHURCH', gist:'Steeple, bells and the parson in his pulpit, and it picked its teeth with the weathercock.', mult:1.7, heat:10, tone:'wonder' },
        { tier:'inflammatory', headline:'THE DRAGON WEARS A MITRE', gist:'Everyone knows what dragon swallows the tithes of Yorkshire: More is coming for the bishops.', mult:2.4, heat:20, tone:'political' } ] },
    { id:'n-bear', from:'kit', kind:'Notice', once:true,
      line:'A dancing bear in a yard behind the Falcon, Bankside, now Parliament has shut the bear garden, and a boy who dances with him. The bear on the bill. Folk who\'ve never seen one will come.',
      ask:['bear'], pay:40, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A DANCING BEAR ON BANKSIDE', gist:'Behind the Falcon, every afternoon at three: the bear dances to the pipe, a penny to stand, twopence to sit.', mult:1, heat:1, tone:'plain' },
        { tier:'sensational', headline:'THE BEAR THAT KILLED ITS KEEPER', gist:'Danced like a Christian for nine years, and on the tenth it remembered it was a bear.', mult:1.6, heat:9, tone:'scandal' } ] },
    { id:'n-turkey', from:'sly', kind:'Pamphlet', once:true,
      line:'Christmas is abolished, so every honest man must eat his turkey with the shutters up. A turkey cock on it, fat as an alderman. The godly will choke.',
      ask:['turkey'], pay:46, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A CAROL FOR CHRISTMAS DAY IN THE MORNING', gist:'The old carol, with a bill of fare: a turkey, a chine of beef and plum-pottage, for those that keep it still.', mult:1, heat:3, tone:'plain' },
        { tier:'sensational', headline:'THE TURKEY TAKEN PRISONER', gist:'How the constable of Cornhill seized a Christmas turkey from the oven and carried it before the justices.', mult:1.6, heat:9, tone:'scandal' },
        { tier:'inflammatory', headline:'THE ROUNDHEADS\' FAST AND THE KING\'S FEAST', gist:'They have taken our Christmas as they took our King: let every man who keeps the feast keep the King too.', mult:2.3, heat:20, tone:'political' } ] },
    { id:'n-alehouse', from:'crane', kind:'Sermon', once:true,
      line:'My sermon on the alehouses of the parish, where the Sabbath is drunk away. A jug of ale on the front, that every man may know himself.',
      ask:['ale'], pay:40, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE DRUNKARD\'S LOOKING-GLASS', gist:'A sermon preached at St Antholin\'s against tippling on the Lord\'s day. Woe unto them that rise up early to follow strong drink.', mult:1, heat:0, tone:'pious' },
        { tier:'sensational', headline:'STRUCK DEAD WITH THE POT AT HIS LIPS', gist:'A drinker at the Three Tuns swore he would finish his jug though God came for him, and God came.', mult:1.5, heat:7, tone:'pious' } ] },
    { id:'n-watch', from:'fenner', kind:'Notice', once:true,
      line:'Houses broken in Bread Street ward three nights together. The watch is to be doubled, and every householder to hang out a light. A watchman\'s lantern at the head.',
      ask:['watch'], pay:44, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'ORDERS FOR THE WATCH OF BREAD STREET WARD', gist:'The watch doubled from nine till five, and a candle in every window on the street side, by order of the Alderman.', mult:1, heat:-1, tone:'plain' },
        { tier:'sensational', headline:'THE NIGHT-WALKER OF BREAD STREET', gist:'Three houses broken, a maid struck senseless, and the watch asleep in the porch of All Hallows.', mult:1.5, heat:6, tone:'scandal' } ] },
    { id:'n-maygames', from:'kit', kind:'Ballad', once:true,
      line:'The maypoles are down and the May games forbidden, and the country\'s sorry for it. A hare on it, the old sign of the May; the one that plays the pipe and tabor if Brandt has it. It\'ll sell at every fair that\'s left.',
      ask:['hare'], pay:42, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'THE MERRY MONTH OF MAY', gist:'A pleasant new song of the lads and lasses going a-Maying. To the tune of Sellenger\'s Round.', mult:1, heat:2, tone:'plain' },
        { tier:'sensational', headline:'THE MAYPOLE THAT WOULD NOT FALL', gist:'At Ewell the soldiers sawed it thrice, and thrice it stood again, and the hare piped from the top of it.', mult:1.6, heat:8, tone:'wonder' },
        { tier:'inflammatory', headline:'THE LAMENT OF THE MAYPOLE', gist:'Pulled down by Parliament, like the crosses and the King: when the maypoles stand again, the King will reign again.', mult:2.3, heat:18, tone:'political' } ] },
    { id:'n-reapers', from:'tobias', kind:'Ballad', once:true,
      line:'A harvest-home song, sweet and plain, for the country carriers to take out. The sickle on it, nothing more. The reapers buy them by the dozen.',
      ask:['harvest'], pay:32, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE HARVEST-HOME', gist:'How the last load came in with the maids upon it, and the master drank to every reaper. To the tune of The Painful Plough.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'THE REAPER\'S RECKONING', gist:'A farmer who cheated his reapers of their wage found his barn struck by lightning the same night, and the corn black.', mult:1.5, heat:6, tone:'wonder' } ] },
    { id:'n-cat', from:'rowe', kind:'Notice', once:true,
      line:'My late husband\'s cat has strayed from the shop: grey and striped, answers to Tybalt. A notice for the posts round Paul\'s, with a cat on it, plainly drawn. A shilling to whoever brings him home.',
      ask:['cat'], pay:30, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'STRAYED FROM PAUL\'S CHURCHYARD', gist:'A grey striped cat called Tybalt. Whoever brings him to the Sign of the Bible shall have a shilling for his pains.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'THE WIDOW\'S CAT STOLEN BY A WITCH', gist:'Seen going over the leads of Paternoster Row in the arms of an old woman, and never a mew out of him.', mult:1.5, heat:7, tone:'witchcraft' } ] },
    { id:'n-toadstone', from:'kit', kind:'Broadside', once:true,
      line:'The masons at Greenwich split a stone and found a live toad sat inside it, that had been there since the Flood. A toad on the sheet, big as you like. They\'ll queue to see it.',
      ask:['toad'], pay:38, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A TOAD FOUND ALIVE IN A STONE', gist:'Shut up in solid rock at Greenwich, no crack nor hole, and it hopped away when the stone was split.', mult:1, heat:2, tone:'wonder' },
        { tier:'sensational', headline:'THE TOAD THAT LIVED FIVE THOUSAND YEARS', gist:'Put in the stone at the Creation, the learned say, and it spat at the mason who let it out.', mult:1.6, heat:8, tone:'wonder' },
        { tier:'inflammatory', headline:'THE TOAD IN THE STONE WAS A WITCH\'S IMP', gist:'Walled up by a Greenwich witch to curse the house, and three of the masons dead of it within the month.', mult:2.3, heat:17, tone:'witchcraft' } ] },
    { id:'n-raven', from:'crane', kind:'Sermon', once:true,
      line:'A raven has sat three days upon the cross of St Antholin\'s, and the parish takes it for an omen. I will preach that God feeds the ravens, and they need fear nothing. A raven at the head.',
      ask:['raven'], pay:36, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'CONSIDER THE RAVENS', gist:'They sow not, neither reap, and God feedeth them: a sermon against vain omens, preached at St Antholin\'s.', mult:1, heat:-1, tone:'pious' },
        { tier:'sensational', headline:'THE RAVEN ON THE STEEPLE', gist:'Three days it sat, and on the fourth the sexton fell dead in the churchyard. Repent, for the sign is given.', mult:1.5, heat:6, tone:'pious' } ] },
    { id:'n-owl', from:'tobias', kind:'Ballad', once:true,
      line:'A ballad of the owl that cried at the sick man\'s window three nights together, and what came after. An owl on it, staring. Sad songs sell to the maids.',
      ask:['owl'], pay:34, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'THE OWL\'S WARNING', gist:'How a young man in Shoreditch heard the owl cry, and made his peace, and died in his bed. To the tune of Fortune My Foe.', mult:1, heat:1, tone:'plain' },
        { tier:'sensational', headline:'THE SCREECH-OWL OF SHOREDITCH', gist:'Three nights it cried at his window, and on the third his wife heard it call him by his name.', mult:1.5, heat:7, tone:'wonder' } ] },
    { id:'n-serpent', from:'kit', kind:'Pamphlet', once:true,
      line:'A great serpent in St Leonard\'s Forest in Sussex, nine feet long, that kills men and dogs with its breath. They printed it in my father\'s time and it\'s been seen again. A serpent on the front.',
      ask:['serpent'], pay:42, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A STRANGE SERPENT IN SUSSEX', gist:'Seen again in St Leonard\'s Forest, with the testimony of the carrier of Horsham and others.', mult:1, heat:2, tone:'wonder' },
        { tier:'sensational', headline:'THE SERPENT THAT KILLED TWO MEN WITH ITS BREATH', gist:'Nine feet long, with a white ring about its neck, and it leaves a slime upon the grass that smells most loathsome.', mult:1.6, heat:9, tone:'wonder' } ] },
    { id:'n-windmill', from:'tobias', kind:'Ballad', once:true,
      line:'The old song of the crafty miller and his golden thumb, that takes his toll twice over. A windmill on it, sails and all. Every country carrier knows the tune.',
      ask:['windmill'], pay:34, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE MILLER\'S GOLDEN THUMB', gist:'How the miller of Hampstead took his toll from every sack, and how the goodwives paid him out. To the tune of The Miller of Dee.', mult:1, heat:1, tone:'plain' },
        { tier:'sensational', headline:'THE MILL THAT GROUND ON THE SABBATH', gist:'No wind on the heath, and yet the sails went round all Sunday, and the flour came out black as soot.', mult:1.5, heat:7, tone:'wonder' } ] },
    /* ---- new work, written once each: every job asks for kinds of piece, so the box does the work ---- */
    // small sheets, any week
    { id:'n-seaman', from:'tobias', kind:'Ballad', once:true,
      line:'A sea ballad. A sailor and his ship, that\'s all it wants. They buy them by the dozen at Wapping stairs.',
      ask:['man', 'ship'], pay:36, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'THE SEAMAN\'S RETURN', gist:'Seven years at sea, and his true love waiting at Ratcliff.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'THE DROWNED MAN COME HOME', gist:'Given up for lost, he walked in on his own wedding feast.', mult:1.6, heat:8, tone:'wonder' },
        { tier:'inflammatory', headline:'PRESSED AND LEFT TO DIE', gist:'Parliament\'s navy takes our sons and pays them in ship\'s biscuit.', mult:2.8, heat:22, tone:'political' } ] },
    { id:'n-maid', from:'tobias', kind:'Ballad', once:true,
      line:'A love ballad for the maids — a young woman on it, nothing more. They sing these at the pump.',
      ask:['woman'], pay:30, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'THE CONSTANT MAID OF ISLINGTON', gist:'She would have none but her own true love, though he had not a penny.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'THE MAID THAT WAS STOLEN AWAY', gist:'Carried off from Islington fields, and found a lady in Kent.', mult:1.5, heat:7, tone:'scandal' } ] },
    { id:'n-goodfellow', from:'tobias', kind:'Ballad', once:true,
      line:'Robin Goodfellow and his merry pranks again: the old cut, him with his horns and broom and the elves in a ring round him. The old ones still sell.',
      wants:'robinblock', accepts:{ fairyblock:0.6 }, pay:72, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE MAD MERRY PRANKS OF ROBIN GOODFELLOW', gist:'How he led travellers into ditches, and churned the butter for good maids.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'A HOBGOBLIN AT HACKNEY', gist:'Seen by three honest men, dancing in the churchyard at midnight.', mult:1.6, heat:9, tone:'wonder' } ] },
    { id:'n-runaway', from:'fenner', kind:'Broadside', once:true,
      line:'One of our company\'s apprentices has run, with his master\'s silver. A notice for the posts: a young man, plainly drawn.',
      ask:['man'], pay:36, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'RUN AWAY FROM HIS MASTER', gist:'A youth of eighteen, brown hair, a grey coat. Whoever stays him shall be rewarded.', mult:1, heat:-1, tone:'plain' } ] },
    { id:'n-plague-orders', from:'clerk', kind:'Proclamation', once:true,
      line:'The plague is in St Giles again. The orders for shutting up infected houses, with some token of death at the head. Plainly, and at once.',
      ask:['death'], pay:54, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'ORDERS CONCERNING THE INFECTION', gist:'Houses to be shut up and marked with a red cross, and watchmen set at the doors.', mult:1, heat:-3, tone:'pious' },
        { tier:'sensational', headline:'THE PLAGUE IS COME AGAIN', gist:'Forty dead in St Giles this week, and the bills hide half of them.', mult:1.4, heat:10, tone:'wonder' } ] },
    { id:'n-no-christmas', from:'clerk', kind:'Proclamation', once:true, maxWeek:2,
      line:'The Ordinance for abolishing festivals. Christmas, Easter, Whitsun, all of it gone. A minister at the head, to show it is godly.',
      ask:['clergy'], pay:54, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'AN ORDINANCE FOR ABOLISHING OF FESTIVALS', gist:'No more feasts of Christmas and the like, but the second Tuesday of every month for recreation.', mult:1, heat:-2, tone:'pious' } ] },
    { id:'n-plum-pottage', from:'sly', kind:'Pamphlet', once:true,
      line:'They\'ve abolished Christmas, and the prentices are angry. A man with a sword drawn for plum-pottage. The more it stings, the better.',
      ask:['man', 'sword'], pay:48, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'sensational', headline:'THE PLUM-POTTAGE MEN', gist:'At Canterbury they broke the shop windows of every man that opened on Christmas Day.', mult:1.6, heat:12, tone:'zealous' },
        { tier:'inflammatory', headline:'GIVE US OUR CHRISTMAS', gist:'Holly on every door, and let the godly come and pull it down if they dare.', mult:3, heat:26, tone:'political' } ] },
    { id:'n-prentice-riot', from:'hobbes', kind:'Broadside', once:true,
      line:'The prentices broke into the House yesterday and held the Speaker in his chair. A soldier with his sword out — they\'ll know what it means.',
      ask:['soldier', 'sword'], pay:54, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'sensational', headline:'THE HOUSE INVADED', gist:'The Speaker held down, the members made to vote at the point of a sword.', mult:1.6, heat:14, tone:'political' },
        { tier:'inflammatory', headline:'THE ARMY MUST COME TO LONDON', gist:'The City has shown it cannot keep the peace. Let Fairfax keep it for them.', mult:3, heat:28, tone:'political' } ] },
    { id:'n-legacy', from:'haddon', kind:'Godly sheet', once:true,
      line:'A mother\'s legacy to her unborn child, written before she died in childbed. A woman with her Bible. I will have it done reverently.',
      ask:['woman', 'book'], pay:72, paper:1, ink:1, due:4, weight:2,
      texts:[
        { tier:'plain', headline:'A MOTHER\'S LEGACY TO HER UNBORN CHILD', gist:'Her counsel to the child she did not live to see: to fear God and keep the Sabbath.', mult:1, heat:-6, tone:'pious' } ] },
    { id:'n-drunkard', from:'crane', kind:'Godly ballad', once:true,
      line:'A warning to drunkards, for my parish. A man, and death beside him. Let them sing it in the alehouse and think on it.',
      ask:['man', 'death'], pay:36, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE DRUNKARD\'S DOOM', gist:'Of a maltster of Southwark that drank himself to death on the Lord\'s day.', mult:1, heat:-4, tone:'pious' },
        { tier:'sensational', headline:'STRUCK DEAD WITH THE CUP IN HIS HAND', gist:'He swore he would drink while he had breath, and he had none left by morning.', mult:1.4, heat:7, tone:'wonder' } ] },
    { id:'n-sabbath', from:'crane', kind:'Godly ballad', once:true,
      line:'Against Sabbath-breaking. The Devil with the Bible he would have us neglect. Sober, mind.',
      ask:['devil', 'book'], pay:36, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A WARNING TO SABBATH-BREAKERS', gist:'Of the young men who played at football on the Lord\'s day, and what befell them.', mult:1, heat:-4, tone:'pious' },
        { tier:'sensational', headline:'THE DEVIL AT THE FOOTBALL', gist:'A tall man in black joined the game, and the ball came down burning.', mult:1.5, heat:9, tone:'wonder' } ] },
    { id:'n-mermaid', from:'kit', kind:'Wonder', once:true,
      line:'The watermen swear there\'s a mermaid off Gravesend. A woman and a ship will do it — the hawkers will say the rest.',
      ask:['woman', 'ship'], pay:42, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A STRANGE FISH TAKEN AT GRAVESEND', gist:'What the fishermen brought up, and what the surgeons say of it.', mult:1, heat:2, tone:'wonder' },
        { tier:'sensational', headline:'A MERMAID IN THE THAMES', gist:'She sang to the crew of the Hopewell three nights together.', mult:1.7, heat:9, tone:'wonder' } ] },
    { id:'n-elixir', from:'pye', kind:'Quack\'s bill', once:true,
      line:'My Elixir of Life — the physician and his book of secrets on the bill. Hand them out at the Exchange.',
      ask:['physician', 'book'], pay:48, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'AN ELIXIR AGAINST ALL DISTEMPERS', gist:'Sold at the Golden Pestle, two shillings the bottle, with directions.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'THE ELIXIR THAT RAISED A DEAD MAN', gist:'Given over by the College, he took three drops and sat up asking for his dinner.', mult:1.6, heat:8, tone:'wonder' } ] },
    { id:'n-swum', from:'thorne', kind:'Witch pamphlet', once:true,
      line:'They swam a witch at Bury, and she floated. The witch and her imps on the cover. Fancy border, if you have one.',
      ask:['witch', 'familiar'], pay:90, paper:1, ink:1, due:3, weight:1,
      texts:[
        { tier:'plain', headline:'A RELATION OF A WOMAN SWUM AT BURY', gist:'How she was tried by water before the justices, and what was found.', mult:1, heat:6, tone:'witchcraft' },
        { tier:'sensational', headline:'SHE FLOATED LIKE A CORK', gist:'Bound thumb to toe, and the water would not take her.', mult:1.5, heat:16, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THE WATER WILL NOT LIE', gist:'Swim them all, every old woman in the hundred, and see.', mult:2.9, heat:30, tone:'witchcraft' } ] },
    { id:'n-duel', from:'kit', kind:'News', once:true,
      line:'Two gallants fought in Moorfields at dawn. One\'s dead. A fine gentleman with his sword — that\'s the picture.',
      ask:['finery', 'sword'], pay:42, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A DUEL IN MOORFIELDS', gist:'Of a quarrel at cards, and a meeting at sunrise, and the coroner\'s verdict.', mult:1, heat:2, tone:'scandal' },
        { tier:'sensational', headline:'KILLED FOR A LADY\'S GLOVE', gist:'She dropped it in Spring Garden, and two men died for picking it up.', mult:1.6, heat:9, tone:'scandal' } ] },
    { id:'n-arrears', from:'hobbes', kind:'Broadside', once:true,
      line:'The soldiers\' petition for their arrears. Eighteen weeks unpaid. A soldier on it, standing for all of us.',
      ask:['soldier'], pay:48, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'sensational', headline:'EIGHTEEN WEEKS UNPAID', gist:'The men who won the war are begging in the streets they saved.', mult:1.5, heat:12, tone:'political' },
        { tier:'inflammatory', headline:'PAY US OR WE MARCH', gist:'The army will not disband until the last penny is told out.', mult:3, heat:28, tone:'political' } ] },
    { id:'n-holy-death', from:'haddon', kind:'Godly sheet', once:true,
      line:'The holy life and death of my late sister. A woman, and a token of death. Nothing that would make a hawker cry it.',
      ask:['woman', 'death'], pay:84, paper:1, ink:1, due:4, weight:2,
      texts:[
        { tier:'plain', headline:'THE HOLY LIFE AND HAPPY DEATH OF MISTRESS JANE CORBET', gist:'Her charity to the poor, her patience in sickness, her last words.', mult:1, heat:-7, tone:'pious' } ] },
    { id:'n-holmby', from:'clerk', kind:'Relation', once:true, maxWeek:2,
      line:'An exact relation of the King\'s removal from Holmby by the army. A soldier, an officer\'s hat. The House wants it true and dull.',
      ask:['soldier', 'finehead'], pay:66, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE KING\'S REMOVAL FROM HOLMBY', gist:'How Cornet Joyce came with five hundred horse, and the King went with him.', mult:1, heat:0, tone:'political' } ] },
    { id:'n-virginia', from:'rowe', kind:'Broadside', once:true,
      line:'A broadside for the Virginia adventurers: a man and a ship. They want honest planters, not gaolbirds.',
      ask:['man', 'ship'], pay:48, paper:1, ink:1, due:4, weight:2,
      texts:[
        { tier:'plain', headline:'A DESCRIPTION OF VIRGINIA', gist:'Its rivers, its tobacco, and the terms for any that will go over.', mult:1, heat:0, tone:'plain' } ] },
    { id:'n-grocers', from:'fenner', kind:'Broadside', once:true,
      line:'The Grocers\' charity to the poor of Bread Street ward. An alderman with his Bible, please. Something handsome round it.',
      ask:['alderman', 'book'], pay:72, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE CHARITY OF THE GROCERS\' COMPANY', gist:'Coals, bread and a sermon, every Christmas — that was — and now every second Tuesday.', mult:1, heat:-3, tone:'pious' } ] },
    // three things asked, from the second week
    { id:'n-wife-murder', from:'tobias', kind:'Ballad', once:true, minWeek:2,
      line:'A murder ballad: the wife, the knife, and death waiting. Three things, but they\'ll sing it from Shoreditch to the Strand.',
      ask:['woman', 'dagger', 'death'], pay:54, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'THE LAMENTATION OF A WOMAN CONDEMNED', gist:'Her confession in Newgate, and her warning to wives.', mult:1, heat:3, tone:'scandal' },
        { tier:'sensational', headline:'A BLOODY WIFE OF SHOREDITCH', gist:'She did it with his own carving knife, and served the supper after.', mult:1.6, heat:11, tone:'scandal' },
        { tier:'inflammatory', headline:'BURNED FOR PETTY TREASON', gist:'They burn a wife that kills her husband. They hang a husband that kills his wife.', mult:2.8, heat:22, tone:'scandal' } ] },
    { id:'n-imps-fed', from:'thorne', kind:'Witch pamphlet', once:true, minWeek:2,
      line:'The examination of a witch of Manningtree: the witch, her imps, and death. Three things — I pay well for it.',
      ask:['witch', 'familiar', 'death'], pay:110, paper:2, ink:1, due:3, weight:1,
      texts:[
        { tier:'plain', headline:'THE EXAMINATION OF ELIZABETH GOODALE', gist:'Her answers before the justices, and the names of her imps.', mult:1, heat:7, tone:'witchcraft' },
        { tier:'sensational', headline:'SHE FED THEM WITH HER OWN BLOOD', gist:'Every night at the hour of twelve, and they killed her neighbour\'s cattle for it.', mult:1.5, heat:18, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THE IMPS ARE STILL LOOSE', gist:'She is hanged, but they are not. Watch your cattle.', mult:2.9, heat:30, tone:'witchcraft' } ] },
    { id:'n-shipwreck', from:'kit', kind:'News', once:true, minWeek:2,
      line:'A ship went down off the Goodwins, all hands. The ship, a drowned man, death — the river\'s talking of nothing else.',
      ask:['ship', 'man', 'death'], pay:54, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'THE LOSS OF THE GOOD HOPE', gist:'Her master, her lading, and the two boys that came ashore alive.', mult:1, heat:2, tone:'plain' },
        { tier:'sensational', headline:'SWALLOWED BY THE GOODWIN SANDS', gist:'The sea opened, they say, and shut again over her topmast.', mult:1.6, heat:9, tone:'wonder' } ] },
    { id:'n-plague-water', from:'pye', kind:'Quack\'s bill', once:true, minWeek:2,
      line:'My plague-water, now the infection\'s back. The physician, his book, and death being driven off. Three things, and quick.',
      ask:['physician', 'book', 'death'], pay:60, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A SOVEREIGN WATER AGAINST THE PLAGUE', gist:'Taken morning and night, it keeps the infection from the heart.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'NOT ONE OF MY PATIENTS HAS DIED', gist:'The College\'s men bury theirs by the cartload. Dr Pye\'s walk about.', mult:1.6, heat:8, tone:'wonder' },
        { tier:'inflammatory', headline:'THE COLLEGE WANTS YOU DEAD', gist:'They have the cure, and they hide it, for a dead man pays no fees.', mult:2.6, heat:18, tone:'scandal' } ] },
    { id:'n-cavaliers', from:'sly', kind:'Pamphlet', once:true, minWeek:2,
      line:'The Cavaliers are back in London in disguise. A gentleman with a sword and a fine hat. Three things — make him look dangerous.',
      ask:['man', 'sword', 'finehead'], pay:60, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'sensational', headline:'CAVALIERS IN DISGUISE', gist:'Two hundred of the King\'s officers lodged in Covent Garden under false names.', mult:1.7, heat:14, tone:'political' },
        { tier:'inflammatory', headline:'THEY WILL FIRE THE CITY', gist:'Barrels of powder in the cellars of the Strand, and the night already chosen.', mult:3.2, heat:30, tone:'political' } ] },
    { id:'n-repentant', from:'crane', kind:'Godly ballad', once:true, minWeek:2,
      line:'The repentance of a thief hanged at Tyburn, with the Bible he took up at the last. A warning, and a comfort.',
      ask:['hanging', 'book'], pay:40, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE PENITENT THIEF', gist:'His last prayer at Tyburn, and his counsel to young men.', mult:1, heat:-4, tone:'pious' },
        { tier:'sensational', headline:'HE PROPHESIED ON THE LADDER', gist:'He named the day of his judge\'s death, and it came to pass.', mult:1.5, heat:9, tone:'wonder' } ] },
    { id:'n-lady-charity', from:'haddon', kind:'Godly sheet', once:true, minWeek:2,
      line:'An account of the Lady Russell\'s charity. A gentlewoman in a fine head-dress, with her Bible. Plainly framed.',
      ask:['woman', 'finehead', 'book'], pay:96, paper:1, ink:1, due:4, weight:2,
      texts:[
        { tier:'plain', headline:'THE CHARITY OF A GODLY LADY', gist:'Her almshouses, her bread for the poor, and her daily hours of prayer.', mult:1, heat:-6, tone:'pious' } ] },
    { id:'n-agreement', from:'sly', kind:'Pamphlet', once:true, minWeek:3,
      line:'The Agreement of the People. A soldier with a book in his hand — the soldiers wrote it, and the grandees hate it.',
      ask:['soldier', 'book'], pay:54, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'sensational', headline:'AN AGREEMENT OF THE PEOPLE', gist:'Every man to have a voice, the soldiers say, and Parliament to answer for itself.', mult:1.6, heat:14, tone:'political' },
        { tier:'inflammatory', headline:'NO KING, NO LORDS', gist:'The people are the only judge. Let the grandees choke on it.', mult:3.2, heat:32, tone:'political' } ] },
    // scenes with three things asked, from the second week
    { id:'n-tavern', from:'tobias', kind:'Scene', days:2, once:true, minWeek:2,
      line:'A tavern brawl at the Mitre: inside, a man, a knife out. A big picture — I\'ll pay for the cutting.',
      ask:['indoors', 'man', 'dagger'], pay:150, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'A QUARREL AT THE MITRE', gist:'Of words over a reckoning, and a drawer wounded, and the constable fetched.', mult:1, heat:3, tone:'scandal' },
        { tier:'sensational', headline:'BLOOD ON THE MITRE FLOOR', gist:'Three men drew, and the landlord\'s wife took the knife from the last of them.', mult:1.6, heat:11, tone:'scandal' } ] },
    { id:'n-fire', from:'kit', kind:'Scene', days:2, once:true, minWeek:2,
      line:'Fire in Thames Street last night — a chandler\'s, then the whole row. The houses, a man, and death. Big picture, quick.',
      ask:['town', 'man', 'death'], pay:156, paper:2, ink:1, due:3, weight:1,
      texts:[
        { tier:'plain', headline:'A GREAT FIRE IN THAMES STREET', gist:'Seven houses burned, and two lives lost, before the engines came.', mult:1, heat:2, tone:'plain' },
        { tier:'sensational', headline:'THE FIRE THAT WALKED', gist:'It jumped the street and came back again, as if it were looking for someone.', mult:1.6, heat:10, tone:'wonder' },
        { tier:'inflammatory', headline:'PAPISTS FIRED IT', gist:'A Frenchman was seen with a link at midnight. Who paid him?', mult:2.8, heat:24, tone:'zealous' } ] },
    { id:'n-putney-camp', from:'clerk', kind:'Scene', days:2, once:true, minWeek:2,
      line:'The army\'s quarters about Putney, for the House. The country, a soldier, his sword. Exact, and nothing to alarm anybody.',
      ask:['country', 'soldier', 'sword'], pay:162, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'THE ARMY\'S QUARTERS ABOUT PUTNEY', gist:'Where each regiment lies, and the orders for their good behaviour.', mult:1, heat:0, tone:'political' } ] },
    { id:'n-witch-cottage', from:'thorne', kind:'Scene', days:2, once:true, minWeek:2,
      line:'Inside the witch\'s cottage, as the searchers found it: a room, the witch, her imps. Generous pay for a big picture.',
      ask:['indoors', 'witch', 'familiar'], pay:168, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'WHAT THE SEARCHERS FOUND', gist:'The pots, the poppets, and the marks on her body, as sworn before the justices.', mult:1, heat:8, tone:'witchcraft' },
        { tier:'sensational', headline:'THE WITCH AT HOME', gist:'Her imps at the hearth, sucking, and the cauldron still warm.', mult:1.5, heat:18, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THERE IS ONE IN YOUR STREET', gist:'Look in at your neighbour\'s window tonight. You may see the same.', mult:2.8, heat:30, tone:'witchcraft' } ] },
    { id:'n-field-preacher', from:'crane', kind:'Scene', days:2, once:true, minWeek:2,
      line:'A preaching in the fields at Islington, for my lecture. Open country, the minister, his Bible. Sober.',
      ask:['country', 'clergy', 'book'], pay:132, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'A SERMON PREACHED IN THE FIELDS', gist:'To three thousand people at Islington, on the text “Come out of her, my people”.', mult:1, heat:-8, tone:'pious' } ] },
    { id:'n-smithfield', from:'pye', kind:'Scene', days:2, once:true, minWeek:2,
      line:'Me on my stage at Bartholomew Fair: the town about, the physician, and a skull for gravity. A big one, to hang at the booth.',
      ask:['town', 'physician', 'death'], pay:156, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'DR PYE AT BARTHOLOMEW FAIR', gist:'His stage, his remedies, and the hours he may be consulted.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'HE CURED A DEAD MAN ON HIS STAGE', gist:'Before two hundred witnesses, at three in the afternoon.', mult:1.6, heat:9, tone:'wonder' } ] },
    // the biggest, late in the season
    { id:'big-putney', from:'clerk', kind:'Scene', days:2, once:true, minWeek:5, wait:1,
      line:'The General Council of the army in Putney church: a room, the soldiers, an officer\'s hat, the Bible on the table. Four things, by the day after tomorrow. The House will not wait.',
      ask:['indoors', 'soldier', 'finehead', 'book'], pay:300, paper:3, ink:2, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE DEBATES AT PUTNEY', gist:'The General Council\'s proceedings, set down by the secretary.', mult:1, heat:0, tone:'political' },
        { tier:'sensational', headline:'THE SOLDIERS WILL HAVE A VOICE', gist:'“The poorest he that is in England hath a life to live as the greatest he.”', mult:1.6, heat:16, tone:'political' } ] },
    { id:'big-plague', from:'crane', kind:'Scene', days:2, once:true, minWeek:5, wait:1,
      line:'The plague in St Giles, for a fast-day sermon: the houses shut up, death in the street, the minister with his Bible among them. Four things, and soon.',
      ask:['town', 'death', 'clergy', 'book'], pay:270, paper:3, ink:2, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'LORD, HAVE MERCY UPON US', gist:'A sermon for the fast-day, and the weekly bill of the dead.', mult:1, heat:-8, tone:'pious' },
        { tier:'sensational', headline:'THE ANGEL OF DEATH IN ST GILES', gist:'Seen at midnight in the street, marking the doors.', mult:1.5, heat:10, tone:'wonder' } ] },
    { id:'big-carisbrooke', from:'hobbes', kind:'Scene', days:2, once:true, minWeek:5, wait:1,
      line:'The King has slipped away from Hampton Court and taken ship for the Isle of Wight. Open country, a soldier, a fine hat, a sword, the ship. Five things — today, or it\'s stale.',
      ask:['country', 'soldier', 'finehead', 'sword', 'ship'], pay:330, paper:3, ink:2, due:3, weight:2,
      texts:[
        { tier:'sensational', headline:'THE KING IS FLED', gist:'By night from Hampton Court, three gentlemen with him, and a boat waiting at Lymington.', mult:1.7, heat:18, tone:'political' },
        { tier:'inflammatory', headline:'HE WILL COME BACK WITH THE SCOTS', gist:'The war is not over. It has only begun again.', mult:3, heat:32, tone:'political' } ] },
    /* ---- a second batch, weighted to the later weeks, when the first is wearing thin ---- */
    { id:'n-turks', from:'tobias', kind:'Ballad', once:true, minWeek:3,
      line:'A ballad of a seaman taken by the Turks of Sallee. A man, his ship, a sword. The wives at Wapping weep over these and buy two.',
      ask:['man', 'ship', 'sword'], pay:48, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'THE SEAMAN\'S SORROWFUL CAPTIVITY', gist:'Seven years a slave in Barbary, and redeemed at last by the parish collection.', mult:1, heat:2, tone:'plain' },
        { tier:'sensational', headline:'SOLD IN THE MARKET AT SALLEE', gist:'Stripped and sold for forty crowns, and made to row a pirate\'s galley.', mult:1.6, heat:9, tone:'scandal' },
        { tier:'inflammatory', headline:'PARLIAMENT LEAVES THEM IN CHAINS', gist:'Four hundred Englishmen in Algiers, and not a ship sent for them.', mult:2.8, heat:22, tone:'political' } ] },
    { id:'n-pirates', from:'kit', kind:'News', once:true, minWeek:3,
      line:'Pirates took a hoy off Leigh, in sight of the shore. The ship, a man, a sword. Quick, before it\'s old.',
      ask:['ship', 'man', 'sword'], pay:48, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A HOY TAKEN OFF LEIGH', gist:'Her lading of cheese and the crew set ashore at Shoebury.', mult:1, heat:2, tone:'plain' },
        { tier:'sensational', headline:'PIRATES IN THE MOUTH OF THE THAMES', gist:'Dunkirkers, with a captain in a red cloak who laughed as they rowed away.', mult:1.6, heat:9, tone:'scandal' } ] },
    { id:'n-almanac', from:'rowe', kind:'Almanac', once:true, minWeek:3,
      line:'An almanac for the coming year: the book of it, and a token of death for the eclipses. The country chapmen will want it soon.',
      ask:['book', 'death'], pay:54, paper:2, ink:1, due:4, weight:2,
      texts:[
        { tier:'plain', headline:'AN ALMANAC FOR THE YEAR 1648', gist:'The fairs, the tides at London Bridge, the eclipses, and the times for letting blood.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'WHAT THE STARS FORETELL FOR 1648', gist:'A great man shall fall, and a fire in a city by a river.', mult:1.4, heat:7, tone:'wonder' } ] },
    { id:'n-cunning-woman', from:'kit', kind:'News', once:true, minWeek:4,
      line:'A cunning woman in Westminster tells fortunes from a book — half the Court goes to her. The woman and her book.',
      ask:['woman', 'book'], pay:42, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A FORTUNE-TELLER TAKEN AT WESTMINSTER', gist:'Her examination before the justices, and the names she would not give.', mult:1, heat:3, tone:'scandal' },
        { tier:'sensational', headline:'SHE TOLD THE LORDS THEIR FORTUNES', gist:'Three members of the House among her customers, and one of them told to beware a Tuesday.', mult:1.6, heat:10, tone:'scandal' } ] },
    { id:'n-bread', from:'fenner', kind:'Broadside', once:true, minWeek:3,
      line:'The assize of bread for the quarter. The Lord Mayor in his hat at the head of it — handsomely done, mind.',
      ask:['alderman', 'finehead'], pay:72, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE ASSIZE OF BREAD', gist:'The weight of the penny loaf and the twopenny, and the penalty on bakers that cheat.', mult:1, heat:-2, tone:'plain' } ] },
    { id:'n-scots', from:'clerk', kind:'Proclamation', once:true, minWeek:4,
      line:'A declaration concerning the Scots commissioners. An officer with his sword, in his hat. The House wants it posted by Thursday.',
      ask:['soldier', 'finehead', 'sword'], pay:72, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A DECLARATION CONCERNING THE SCOTS', gist:'The Houses\' answer to the commissioners, and their care for the peace of both kingdoms.', mult:1, heat:0, tone:'political' } ] },
    { id:'n-engagement', from:'hobbes', kind:'Broadside', once:true, minWeek:4,
      line:'The Solemn Engagement of the Army, printed again for the regiments: they swore on Newmarket Heath in June that they would not disband, and the men mean to hold the officers to it. A soldier, his Bible and his sword.',
      ask:['soldier', 'book', 'sword'], pay:60, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'sensational', headline:'THE ARMY WILL NOT DISBAND', gist:'Sworn on Newmarket Heath: not a man goes home till justice is done.', mult:1.6, heat:16, tone:'political' },
        { tier:'inflammatory', headline:'THE SWORD WILL JUDGE', gist:'The Parliament has failed. The army is the people now.', mult:3, heat:32, tone:'political' } ] },
    { id:'n-proud-wife', from:'tobias', kind:'Satire', once:true, minWeek:4,
      line:'The proud wife of Cheapside, that spent her husband\'s shop on silks. A woman in her finery and a fine head-dress. Make her ridiculous.',
      ask:['woman', 'finery', 'finehead'], pay:42, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE PROUD WIFE\'S PATERNOSTER', gist:'She prays for a new gown every morning, and her husband for patience.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'THE WIFE THAT WORE THE SHOP', gist:'Silks on her back, and the bailiffs at the door for the rest of it.', mult:1.5, heat:7, tone:'scandal' } ] },
    { id:'n-holborn-spirit', from:'kit', kind:'Wonder', once:true, minWeek:4,
      line:'A spirit in a house in Holborn — knocks at night, the furniture moving. The Devil and a death\'s head, for the hawkers.',
      ask:['devil', 'death'], pay:42, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A STRANGE NOISE IN HOLBORN', gist:'What the neighbours heard, and what the minister said when he came.', mult:1, heat:2, tone:'wonder' },
        { tier:'sensational', headline:'THE DRUMMER OF HOLBORN', gist:'Every night at twelve, a drum beating under the floor where a soldier was buried.', mult:1.7, heat:10, tone:'wonder' } ] },
    { id:'n-teeth', from:'pye', kind:'Quack\'s bill', once:true, minWeek:4,
      line:'Teeth drawn without pain, at my lodging in the Strand. The physician with his instrument — a knife will look the part.',
      ask:['physician', 'dagger'], pay:42, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'TEETH DRAWN WITHOUT PAIN', gist:'By Dr Pye, at the sign of the Golden Pestle, every morning but the Lord\'s day.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'HE DREW A TOOTH FROM A LION', gist:'At the Tower, before the Keeper, and the beast licked his hand after.', mult:1.6, heat:7, tone:'wonder' } ] },
    { id:'n-barts', from:'haddon', kind:'Godly sheet', once:true, minWeek:4,
      line:'An appeal for the poor sick of St Bartholomew\'s. A woman, her Bible, and death that waits for all of us. Plainly.',
      ask:['woman', 'book', 'death'], pay:96, paper:1, ink:1, due:4, weight:2,
      texts:[
        { tier:'plain', headline:'FOR THE POOR SICK OF ST BARTHOLOMEW\'S', gist:'What the hospital wants, and what a Christian may give.', mult:1, heat:-6, tone:'pious' } ] },
    { id:'n-psalms', from:'rowe', kind:'Religious', once:true, minWeek:5,
      line:'The psalms in metre, for singing in the churches now the old service is gone. The minister and his book.',
      ask:['clergy', 'book'], pay:54, paper:2, ink:1, due:4, weight:2,
      texts:[
        { tier:'plain', headline:'THE PSALMS OF DAVID IN METRE', gist:'Newly allowed by the Assembly, with the tunes for every parish.', mult:1, heat:-5, tone:'pious' } ] },
    { id:'n-fast-sermon', from:'crane', kind:'Sermon', once:true, minWeek:5,
      line:'My sermon at the fast for the infection. The minister, his Bible, and death in the corner. It must be out by Wednesday.',
      ask:['clergy', 'book', 'death'], pay:60, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE ARROW THAT FLIETH BY DAY', gist:'A sermon preached at St Antholin\'s on the day of humiliation for the plague.', mult:1, heat:-8, tone:'pious' },
        { tier:'sensational', headline:'THE PLAGUE IS GOD\'S ARROW', gist:'And He aims it at the playgoers and the Sabbath-breakers first.', mult:1.4, heat:8, tone:'zealous' } ] },
    // scenes
    { id:'n-imps-gallows', from:'thorne', kind:'Scene', days:2, once:true, minWeek:4,
      line:'The witch hanged at Bury, and her imps fleeing from under the gallows. The gallows, the hanged woman, the imps. A big picture, well paid.',
      ask:['gallows', 'hanging', 'familiar'], pay:186, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'THE EXECUTION AT BURY', gist:'Her confession on the ladder, and the crowd that came to see it.', mult:1, heat:8, tone:'witchcraft' },
        { tier:'sensational', headline:'THE IMPS FLED FROM THE GALLOWS', gist:'A black dog and two toads, seen running from under her as she dropped.', mult:1.5, heat:18, tone:'witchcraft' },
        { tier:'inflammatory', headline:'WHERE DID THE IMPS GO?', gist:'Into whose house? Whose child is sickening now?', mult:2.9, heat:32, tone:'witchcraft' } ] },
    { id:'n-pulpit', from:'sly', kind:'Scene', days:2, once:true, minWeek:3,
      line:'Soldiers in a church at Lambeth, pulling the minister out of his pulpit. A room, the minister, a sword. Big and ugly.',
      ask:['indoors', 'clergy', 'sword'], pay:168, paper:2, ink:1, due:3, weight:1,
      texts:[
        { tier:'sensational', headline:'THE PULPIT TAKEN BY FORCE', gist:'A trooper preached in his place, in his boots, on the Book of Revelation.', mult:1.6, heat:16, tone:'zealous' },
        { tier:'inflammatory', headline:'NO CHURCH IS SAFE FROM THEM', gist:'Today Lambeth. Tomorrow they will stable their horses in Paul\'s.', mult:3, heat:30, tone:'zealous' } ] },
    { id:'n-bridge-shot', from:'kit', kind:'Scene', days:2, once:true, minWeek:4,
      line:'A barge shot the bridge at the ebb and went under, a man clinging to the starling. The houses, the boat, the man. Big picture.',
      ask:['town', 'ship', 'man'], pay:156, paper:2, ink:1, due:3, weight:1,
      texts:[
        { tier:'plain', headline:'A BARGE LOST AT LONDON BRIDGE', gist:'How the watermen shot the arches at the ebb, and who was saved.', mult:1, heat:2, tone:'plain' },
        { tier:'sensational', headline:'DRAWN UNDER BY THE BRIDGE', gist:'The water roared like a beast and took them, and gave back only one.', mult:1.6, heat:9, tone:'wonder' } ] },
    { id:'n-fast-proclaimed', from:'fenner', kind:'Scene', days:2, once:true, minWeek:5,
      line:'The Lord Mayor proclaiming the fast at the Standard in Cheapside. The street, the alderman, the Bible. The company will pay for it handsomely.',
      ask:['town', 'alderman', 'book'], pay:180, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'A FAST PROCLAIMED IN CHEAPSIDE', gist:'For the removing of the infection, every Wednesday till it please God to stay His hand.', mult:1, heat:-5, tone:'pious' } ] },
    { id:'n-hounslow', from:'tobias', kind:'Scene', days:2, once:true, minWeek:5,
      line:'Robbed on Hounslow Heath, a ballad with a big picture: open country, the man, his sword out. I\'ll pay for the cutting.',
      ask:['country', 'man', 'sword'], pay:138, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'THE ROBBERY ON HOUNSLOW HEATH', gist:'A grazier robbed of forty pounds, and the robber taken at Brentford.', mult:1, heat:3, tone:'scandal' },
        { tier:'sensational', headline:'STAND AND DELIVER', gist:'He robbed the Bristol coach and gave the ladies back their rings.', mult:1.6, heat:10, tone:'scandal' } ] },
    { id:'n-bedside', from:'pye', kind:'Scene', days:2, once:true, minWeek:5,
      line:'Me at a sick man\'s bedside, with death driven to the corner. A chamber, the physician, the skull or the glass. Big, for my stage.',
      ask:['indoors', 'physician', 'death'], pay:162, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'DR PYE\'S CURES', gist:'A list of his patients restored, with their names and parishes.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'DEATH SENT AWAY EMPTY-HANDED', gist:'He sat in the corner three nights waiting, and on the fourth he left.', mult:1.6, heat:9, tone:'wonder' } ] },
    { id:'n-harvest', from:'crane', kind:'Scene', days:2, once:true, minWeek:5,
      line:'A judgment on harvesters who worked on the Lord\'s day. Open country, death among them, the Bible they neglected. For my lecture.',
      ask:['country', 'death', 'book'], pay:138, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'A JUDGMENT ON SABBATH-BREAKERS', gist:'Of four men struck dead in a field at Enfield, reaping on the Lord\'s day.', mult:1, heat:-6, tone:'pious' },
        { tier:'sensational', headline:'THE REAPER IN THE CORNFIELD', gist:'A fifth man was seen among them, who was not there when the bodies were found.', mult:1.5, heat:9, tone:'wonder' } ] },
    { id:'big-army-london', from:'hobbes', kind:'Scene', days:2, once:true, minWeek:5, wait:1,
      line:'The army marches into the City — through the streets, the officers in their hats, swords drawn, the drums. The houses, a soldier, a fine hat, a sword. Four things, and today.',
      ask:['town', 'soldier', 'finehead', 'sword'], pay:310, paper:3, ink:2, due:3, weight:2,
      texts:[
        { tier:'sensational', headline:'THE ARMY IN THE CITY', gist:'Eighteen thousand men through Southwark and over the bridge, and the trained bands stood aside.', mult:1.6, heat:18, tone:'political' },
        { tier:'inflammatory', headline:'LONDON IS CONQUERED', gist:'We fought the King for our liberties, and the army has taken them instead.', mult:3, heat:34, tone:'political' } ] },
    /* ---- big pictures, later in the season: four or five things asked at once, little time to do it.
     * A new shop can't cut that much in time; a shop with a full box takes them the same day. Each comes once. ---- */
    { id:'big-highwayman', from:'kit', kind:'Scene', days:2, once:true, minWeek:3, wait:1,
      line:'Captain Ned Ashe swings at Tyburn Friday, and every hawker in town wants him. The gallows, the man hanged, the chaplain\'s Bible, and his sword broke under him. All of it — and by Friday.',
      ask:['gallows', 'hanging', 'book', 'sword'], pay:300, paper:3, ink:2, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE LAST WORDS OF EDWARD ASHE', gist:'His behaviour at Tyburn, and his speech to the people, taken down at the gallows.', mult:1, heat:4, tone:'scandal' },
        { tier:'sensational', headline:'THE GALLANT HIGHWAYMAN', gist:'Forty coaches robbed on Hounslow Heath, and the lady he spared for a kiss.', mult:1.6, heat:12, tone:'scandal' },
        { tier:'inflammatory', headline:'HANGED FOR A ROYALIST', gist:'He robbed none but Parliament men, and they have hanged him for it.', mult:2.8, heat:28, tone:'political' } ] },
    { id:'big-muster', from:'clerk', kind:'Scene', days:2, once:true, minWeek:3, wait:1,
      line:'The new regiment marches through Cheapside on Thursday. The House wants a print of it: the street, a soldier, an officer in his hat and plume, his sword drawn. In two days, if your box is up to it.',
      ask:['town', 'soldier', 'finehead', 'sword'], pay:280, paper:3, ink:2, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE REGIMENT IN CHEAPSIDE', gist:'The order of the march, the colours, and the names of the officers.', mult:1, heat:0, tone:'political' },
        { tier:'sensational', headline:'TEN THOUSAND MEN UNDER ARMS', gist:'What the army means to do, now the King is in their hands.', mult:1.6, heat:14, tone:'political' } ] },
    { id:'big-coven', from:'sly', kind:'Scene', days:2, once:true, minWeek:4, wait:1,
      line:'The whole coven, this time. Open country, a witch, her imps about her, something of the Devil\'s, and a skull or the like for death. I\'ll pay for it, but I want it before Crouch\'s man gets his own out.',
      ask:['country', 'witch', 'familiar', 'devil', 'death'], pay:340, paper:3, ink:2, due:3, weight:1,
      texts:[
        { tier:'sensational', headline:'THE COVEN AT ROMFORD', gist:'Thirteen of them at midnight, and the Devil in the shape of a black ram.', mult:1.6, heat:20, tone:'witchcraft' },
        { tier:'inflammatory', headline:'WITCHES IN EVERY PARISH', gist:'Romford today; your parish next. Search your neighbours.', mult:3, heat:34, tone:'witchcraft' } ] },
    { id:'big-deathbed', from:'rowe', kind:'Scene', days:2, once:true, minWeek:3, wait:1,
      line:'A godly death, for the sermon my husband\'s friends will sell at his funeral: a chamber, the minister by the bed, his Bible open, and an hourglass or a skull. Done properly, and soon — the funeral is Saturday.',
      ask:['indoors', 'clergy', 'book', 'death'], pay:250, paper:3, ink:2, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE GODLY END OF A STATIONER', gist:'His last sayings, his patience in sickness, and the minister\'s prayer.', mult:1, heat:-3, tone:'pious' },
        { tier:'sensational', headline:'HE SAW THE ANGELS COME', gist:'At the last he sat up in bed and named them, one by one.', mult:1.5, heat:8, tone:'wonder' } ] },
    { id:'big-poisoner', from:'tobias', kind:'Scene', days:2, once:true, minWeek:4, wait:1,
      line:'The goldsmith\'s wife who poisoned him in his own parlour. A room, the woman in her finery, a fine head-dress, and the knife she finished him with. Quick, before the trial\'s over.',
      ask:['indoors', 'woman', 'finery', 'finehead', 'dagger'], pay:330, paper:3, ink:2, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A TRUE RELATION OF A MURDER IN FOSTER LANE', gist:'Of the goldsmith\'s death, the inquest, and the evidence at the Old Bailey.', mult:1, heat:4, tone:'scandal' },
        { tier:'sensational', headline:'THE WICKED WIFE OF FOSTER LANE', gist:'Arsenic in his posset, a knife when that was slow, and her lover at the door.', mult:1.7, heat:14, tone:'scandal' },
        { tier:'inflammatory', headline:'NO HUSBAND IS SAFE', gist:'The wives of London have learned it from her. Look to your posset.', mult:2.8, heat:26, tone:'scandal' } ] },
    { id:'big-wapping', from:'kit', kind:'Scene', days:2, once:true, minWeek:4, wait:1,
      line:'A ship came into Wapping with the Devil on her deck, and some beast of his on the rail. The houses, the Devil, the ship and the beast — the river\'s full of it today, and stale tomorrow.',
      ask:['town', 'devil', 'ship', 'familiar'], pay:290, paper:3, ink:2, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A STRANGE SHIP AT WAPPING', gist:'What the watermen saw, and what the customs men found aboard.', mult:1, heat:3, tone:'wonder' },
        { tier:'sensational', headline:'THE DEVIL COME UP THE THAMES', gist:'He stood at the bow from Gravesend to Wapping, and no man would take a rope from him.', mult:1.7, heat:14, tone:'wonder' } ] },
    { id:'big-mayor', from:'fenner', kind:'Broadside', days:1, once:true, minWeek:2, wait:1,
      line:'For the Grocers\' feast: the Lord Mayor in his chain, a fine hat on him, the sword of the City and the Bible he swore on. Four things, mind. By the day after tomorrow.',
      ask:['alderman', 'finehead', 'sword', 'book'], pay:150, paper:2, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'THE LORD MAYOR\'S OATH', gist:'The order of his swearing at Guildhall, and the companies in their liveries.', mult:1, heat:-1, tone:'pious' } ] },
    { id:'heath-sabbath', from:'sly', kind:'Scene', days:2,
      line:'A witches\' meeting on the heath. Open country, the witch, and something horned if you have it. Quick.',
      ask:['witch','country'], pay:156, paper:2, ink:1, due:3, weight:1,
      texts:[
        { tier:'sensational', headline:'THE SABBATH ON THE HEATH', gist:'What the shepherd saw at midnight, and the names he gave.', mult:1.6, heat:18, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THEY MEET UNDER YOUR WINDOWS', gist:'The heaths about London are full of them, and the magistrates do nothing.', mult:3, heat:32, tone:'witchcraft' }
      ] },

    /* Story work: `needs` a flag set by a story (see STORIES), `once` comes only once. */
    { id:'wf-sheet', from:'crouch', kind:'Witch pamphlet', needs:'witchfinder',
      line:'The latest of the witchfinder\'s discoveries, from Suffolk. A woman and her imp, as always.',
      ask:['woman','familiar'], pay:108, paper:2, ink:1, due:3, weight:3,
      texts:[
        { tier:'plain', headline:'A TRUE RELATION FROM SUFFOLK', gist:'Of the examinations taken before the witchfinder, set down plainly.', mult:1, heat:10, tone:'witchcraft' },
        { tier:'sensational', headline:'MORE WITCHES DISCOVERED', gist:'Sixteen women of Suffolk watched and searched, and their imps named.', mult:1.5, heat:19, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THE WHOLE COUNTRY IS INFECTED', gist:'Every parish must send for the witchfinder, and pay him.', mult:2.8, heat:30, tone:'witchcraft' }
      ] },
    { id:'wf-portrait', from:'crouch', kind:'Witch pamphlet', needs:'witchfinder',
      line:'The Witch-finder General himself, at the head of his Discovery, and the imps he has named about his feet. As on his own frontispiece.',
      ask:['witchfinder','familiar'], pay:150, paper:2, ink:1, due:4, weight:2,
      texts:[
        { tier:'plain', headline:'THE DISCOVERY OF WITCHES', gist:'His answers to certain queries, and how he proceeds in the examination.', mult:1, heat:8, tone:'witchcraft' },
        { tier:'sensational', headline:'THE WITCH-FINDER GENERALL', gist:'Vinegar Tom, Jarmara and Sacke and Sugar: the imps he has seen with his own eyes.', mult:1.5, heat:18, tone:'witchcraft' },
        { tier:'inflammatory', headline:'SEND FOR HIM', gist:'Every town that has not sent for the witch-finder harbours witches still.', mult:2.8, heat:30, tone:'witchcraft' }
      ] },

    /* The witchfinder's scenes: a whole woodcut of witches at their work, for
     * a big sheet. Very well paid, very hot, and the trade thinks the worse
     * of you for each (`rep`). Crouch's offers wait a week (`wait`), so there
     * is time to buy or cut the block. Each one leads on to the next part of
     * the story (`flagDone`, see STORIES); the first five come in order, the
     * other four whenever Crouch has a mind to. */
    { id:'wf-sabbath', from:'crouch', kind:'Witch scene', needs:'wfScenes', once:true, days:2, wait:7, rep:6, flagDone:'wfSabbathOut',
      line:'The whole sabbath, as the Suffolk women confessed it: the ring, the dance, the Devil in the middle with his horns. Make London see it.',
      wants:'wfsabbath', accepts:{}, pay:288, paper:3, ink:2, due:5, weight:2,
      texts:[
        { tier:'plain', headline:'A RELATION OF THE SUFFOLK SABBATH', gist:'What the accused confessed of their meetings, set down from the examinations.', mult:1, heat:14, tone:'witchcraft' },
        { tier:'sensational', headline:'THE WITCHES\' DANCE DISCOVERED', gist:'How they meet by night, and dance back to back, and kiss the Devil where they should not.', mult:1.6, heat:26, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THEY DANCE WITHIN A DAY\'S RIDE OF LONDON', gist:'The sabbath is kept in Essex every month, and London harbours their kin.', mult:2.8, heat:38, tone:'witchcraft' }
      ] },
    { id:'wf-imps', from:'crouch', kind:'Witch scene', needs:'wfImps', once:true, days:2, wait:7, rep:6, flagDone:'wfImpsOut',
      line:'The Devil giving out the imps to his new-made witches, one to each, like a schoolmaster with his primers. The witchfinder says it is the meat of every confession.',
      wants:'wfimps', accepts:{}, pay:300, paper:3, ink:2, due:5, weight:2,
      texts:[
        { tier:'plain', headline:'OF IMPS AND FAMILIARS', gist:'What the examined women said of the creatures given them, and how they fed them.', mult:1, heat:14, tone:'witchcraft' },
        { tier:'sensational', headline:'THE DEVIL\'S GIFTS', gist:'A mole, a cat, a thing like a rat with horns: each woman was given her imp and suckled it.', mult:1.6, heat:26, tone:'witchcraft' },
        { tier:'inflammatory', headline:'YOUR NEIGHBOUR\'S CAT', gist:'Every old woman who keeps a beast keeps an imp. Look to your street.', mult:2.8, heat:40, tone:'witchcraft' }
      ] },
    { id:'wf-feast', from:'crouch', kind:'Witch scene', needs:'wfFeast', once:true, days:2, wait:7, rep:6, flagDone:'wfFeastOut',
      line:'The feast after the dance: the devils at table with the witches, and what they eat. And the names, if you have the stomach for them.',
      wants:'wffeast', accepts:{}, pay:324, paper:3, ink:2, due:5, weight:2,
      texts:[
        { tier:'plain', headline:'THE SUFFOLK CONFESSIONS', gist:'Their banquets as they told them, which the learned say were dreams.', mult:1, heat:14, tone:'witchcraft' },
        { tier:'sensational', headline:'THE DEVILS\' BANQUET', gist:'Wine that was no wine, meat that was no meat, and a black man at the head of the table.', mult:1.6, heat:28, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THEY SUP WITH THE DEVIL IN SOUTHWARK', gist:'The London coven named, and where they meet, and who has seen them.', mult:2.8, heat:42, tone:'witchcraft' }
      ] },
    { id:'wf-storm', from:'crouch', kind:'Witch scene', needs:'wfStorm', once:true, days:2, wait:7, rep:6, flagDone:'wfStormOut',
      line:'The Harwich collier, and the women who raised the wind that sank her. Show the sea and the storm and the women at their work, as at North Berwick.',
      wants:'wfstorm', accepts:{}, pay:336, paper:3, ink:2, due:5, weight:2,
      texts:[
        { tier:'plain', headline:'A SHIP LOST OFF HARWICH', gist:'The loss of the collier, and what was said of it at the quay.', mult:1, heat:14, tone:'witchcraft' },
        { tier:'sensational', headline:'A STORM RAISED BY WITCHCRAFT', gist:'Three women seen on the shore with a sieve, the night the collier went down.', mult:1.6, heat:28, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THEY WILL STARVE LONDON OF COAL', gist:'The coal ships are sunk by witches, and the city will freeze this winter for it.', mult:2.8, heat:44, tone:'witchcraft' }
      ] },
    { id:'wf-devils', from:'crouch', kind:'Witch scene', needs:'wfDevils', once:true, days:2, wait:7, rep:6, flagDone:'wfDevilsOut',
      line:'The great sheet. The witchfinder wants the Devil and all his company falling on an honest house, the bed, the children, all of it. His last word to London, he says.',
      wants:'wfdevils', accepts:{}, pay:420, paper:3, ink:2, due:6, weight:2,
      texts:[
        { tier:'plain', headline:'THE WITCH-FINDER\'S LAST RELATION', gist:'A sober account of the discoveries of this summer, with the numbers.', mult:1, heat:16, tone:'witchcraft' },
        { tier:'sensational', headline:'A HOUSE POSSESSED', gist:'Devils at the bedside, devils at the hearth: what was done to the family at Manningtree.', mult:1.6, heat:30, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THE DEVIL IS LET LOOSE IN ENGLAND', gist:'Two hundred witches found, and thousands more abroad. Every house is in danger.', mult:2.8, heat:46, tone:'witchcraft' }
      ] },
    { id:'wf-broom', from:'crouch', kind:'Witch scene', needs:'wfSabbathOut', once:true, days:2, wait:7, rep:6, flagDone:'wfBroomOut',
      line:'Witches riding to their meeting, on sticks and on the backs of devils. Something to make the apprentices look up at night.',
      wants:'wfbroom', accepts:{ wffire:0.7, wfserpent:0.7, wfbeasts:0.7, wfsabbath:0.7 }, pay:240, paper:3, ink:2, due:5, weight:1,
      texts:[
        { tier:'plain', headline:'OF THE NIGHT RIDING OF WITCHES', gist:'What the examined women said of how they came to their meetings.', mult:1, heat:12, tone:'witchcraft' },
        { tier:'sensational', headline:'WITCHES SEEN IN THE AIR', gist:'Riding over Essex by moonlight, to the great terror of the shepherds.', mult:1.6, heat:24, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THEY RIDE OVER LONDON', gist:'Seen over Moorfields by the watch. Bar your windows.', mult:2.8, heat:34, tone:'witchcraft' }
      ] },
    { id:'wf-fire', from:'crouch', kind:'Witch scene', needs:'wfSabbathOut', once:true, days:2, wait:7, rep:6, flagDone:'wfFireOut',
      line:'The ring of fire at the meeting, and the imps capering about it. The witchfinder wants it hot.',
      wants:'wffire', accepts:{ wfbroom:0.7, wfserpent:0.7, wfbeasts:0.7, wfsabbath:0.7 }, pay:240, paper:3, ink:2, due:5, weight:1,
      texts:[
        { tier:'plain', headline:'A STRANGE FIRE IN A FIELD', gist:'A burnt ring found in a field at Brightlingsea, and what was said of it.', mult:1, heat:12, tone:'witchcraft' },
        { tier:'sensational', headline:'THE WITCHES\' FIRE', gist:'The imps dance about it and the witches feed it with what they have stolen.', mult:1.6, heat:24, tone:'witchcraft' },
        { tier:'inflammatory', headline:'SHE BURNED HER NEIGHBOUR\'S BARN', gist:'A woman of Shoreditch named, and the fire she made with the Devil\'s help.', mult:2.8, heat:36, tone:'witchcraft' }
      ] },
    { id:'wf-serpent', from:'crouch', kind:'Witch scene', needs:'wfSabbathOut', once:true, days:2, wait:7, rep:6, flagDone:'wfSerpentOut',
      line:'A witch at her conjuring in the serpent\'s ring, with her imps about her. The cunning women in the suburbs will not like it. Good.',
      wants:'wfserpent', accepts:{ wfbroom:0.7, wffire:0.7, wfbeasts:0.7, wfsabbath:0.7 }, pay:240, paper:3, ink:2, due:5, weight:1,
      texts:[
        { tier:'plain', headline:'OF CHARMS AND CONJURING', gist:'What the law says of cunning folk, and of those who go to them.', mult:1, heat:12, tone:'witchcraft' },
        { tier:'sensational', headline:'THE CONJURING WITCH', gist:'In her circle with the serpent round her, calling up what should stay down.', mult:1.6, heat:24, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THE CUNNING WOMEN ARE WITCHES ALL', gist:'Every wise woman in Lambeth and Southwark is in the Devil\'s pay.', mult:2.8, heat:36, tone:'witchcraft' }
      ] },
    { id:'wf-beasts', from:'crouch', kind:'Witch scene', needs:'wfSabbathOut', once:true, days:2, wait:7, rep:6, flagDone:'wfBeastsOut',
      line:'Witches turned into hares and cats and dogs, as they all confess. Show the change half made.',
      wants:'wfbeasts', accepts:{ wfbroom:0.7, wffire:0.7, wfserpent:0.7, wfsabbath:0.7 }, pay:240, paper:3, ink:2, due:5, weight:1,
      texts:[
        { tier:'plain', headline:'OF WITCHES IN THE SHAPE OF BEASTS', gist:'What the examined say of it, and what the learned answer.', mult:1, heat:12, tone:'witchcraft' },
        { tier:'sensational', headline:'THE HARE WAS A WOMAN', gist:'Shot in the leg at Mistley, and next day an old woman limping.', mult:1.6, heat:24, tone:'witchcraft' },
        { tier:'inflammatory', headline:'KILL EVERY STRAY CAT', gist:'The witches go about the town in the shape of beasts. Spare none.', mult:2.8, heat:34, tone:'witchcraft' }
      ] },

    /* The alchemist from Prague: three sheets, one after another (see STORIES, thread 'The alchemist').
     * Each waits a week for its block. The last one asks for little men, and the only
     * little men cut in London are the Devil's, on the witchfinder's imps block. */
    { id:'alc-furnace', from:'kral', kind:'Alchemy sheet', needs:'alcFurnace', once:true, days:2, wait:7, flagDone:'alcFurnaceOut',
      line:'My furnace, as we built them in the Golden Lane at Prague: the athanor, the vessels, the artist at his work. Cut it true, every pot. The apothecaries will know if you do not.',
      wants:'alcfurnace', accepts:{}, pay:240, paper:3, ink:2, due:5, weight:3,
      texts:[
        { tier:'plain', headline:'THE FURNACE OF THE PHILOSOPHERS', gist:'The true form of the athanor and its vessels, and their uses, from the practice of Prague.', mult:1, heat:2, tone:'wonder' },
        { tier:'sensational', headline:'GOLD MADE IN PETTY FRANCE', gist:'An old man from the Emperor\'s court will make gold in Westminster, and has shown it to two gentlemen.', mult:1.6, heat:10, tone:'wonder' }
      ] },
    { id:'alc-dee', from:'kral', kind:'Alchemy sheet', needs:'alcDee', once:true, days:2, wait:7, flagDone:'alcDeeOut',
      line:'Doctor Dee, with his globe and his compasses, and the Stone the angels gave him. I saw it at Prague when I was a boy. London has forgotten him. Remind them.',
      wants:'alcdee', accepts:{}, pay:264, paper:3, ink:2, due:5, weight:3,
      texts:[
        { tier:'plain', headline:'DOCTOR DEE HIS STONE', gist:'Of the learned Doctor Dee, mathematician to Queen Elizabeth, and the black stone he showed the Emperor at Prague.', mult:1, heat:4, tone:'wonder' },
        { tier:'sensational', headline:'THE ANGELS\' STONE', gist:'Brought to Doctor Dee by angels at Mortlake, and spirits in it that tell what is to come.', mult:1.6, heat:14, tone:'wonder' },
        { tier:'inflammatory', headline:'THE QUEEN\'S CONJURER', gist:'Doctor Dee called up spirits for Queen Elizabeth, and his Stone is in London still, in a house that is named.', mult:2.6, heat:26, tone:'witchcraft' }
      ] },
    { id:'alc-homunculus', from:'kral', kind:'Alchemy sheet', needs:'alcHom', once:true, days:2, wait:7, rep:4, flagDone:'alcHomOut',
      line:'My little man, grown in the glass. A span high, and he moves. Show him as you can: you have no cut of him, I know, only the Devil\'s, with his poppets. It will have to serve.',
      wants:'wfimps', accepts:{}, pay:300, paper:3, ink:2, due:5, weight:3,
      texts:[
        { tier:'plain', headline:'OF THE HOMUNCULUS', gist:'How Paracelsus taught that a little man may be grown in a sealed glass, set down for the learned.', mult:1, heat:8, tone:'wonder' },
        { tier:'sensational', headline:'A LITTLE MAN MADE IN PETTY FRANCE', gist:'Grown forty days in a glass in warm horse dung, a span high, and he speaks.', mult:1.6, heat:20, tone:'wonder' },
        { tier:'inflammatory', headline:'THE DEVIL\'S POPPETS', gist:'The Bohemian makes men without God, as the witches have their imps of the Devil.', mult:2.8, heat:34, tone:'witchcraft' }
      ] },
    { id:'sceptic-sermon', from:'ashby', kind:'Sermon', needs:'sceptic', once:true,
      line:'My sermon. Plain, please, and a minister at the head with his Book. It should be read in London.',
      ask:['clergy','book'], pay:60, paper:1, ink:1, due:4, weight:3,
      texts:[
        { tier:'plain', headline:'CASES OF CONSCIENCE TOUCHING WITCHES', gist:'That most of the accused are poor, old and wronged, and the searchers paid by the head.', mult:1, heat:-10, tone:'pious' }
      ] },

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
      line:'The almanac for the coming year. The sun and the stars on the title, as every year.',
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
      line:'My sermon from Sunday, for my people. Myself, if you can — a minister, and the Book beside him.',
      ask:['clergy','book'], pay:48, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A SERMON OF CHARITY', gist:'Preached at St Antholin\'s: that we should bear one another\'s burdens.', mult:1, heat:-8, tone:'pious' },
        { tier:'sensational', headline:'A SERMON OF JUDGEMENT', gist:'That God\'s wrath is near, and London ripe for it.', mult:1.4, heat:8, tone:'zealous' },
        { tier:'inflammatory', headline:'DOWN WITH IDOLS', gist:'A call to cleanse every church of its popish windows and rails, by any hand.', mult:2.7, heat:20, tone:'zealous' }
      ] },

    // the godly patrons: only for a shop with a godly name (ECONOMY.reputation.godlyFrom)
    { id:'funeral-sermon', from:'haddon', kind:'Sermon',
      line:'The sermon preached at my husband\'s burial. The minister in his pulpit, and the Book beside him. Print it fair.',
      ask:['clergy','book'], pay:96, paper:1, ink:1, due:4, weight:2,
      texts:[
        { tier:'plain', headline:'A SERMON PREACHED AT THE FUNERAL OF SIR EDWARD HADDON', gist:'Of the end of the righteous, and the hope of the widow.', mult:1, heat:-8, tone:'pious' }
      ] },
    { id:'almshouses', from:'haddon', kind:'Broadside',
      line:'The orders of my almshouses: twelve poor widows, and how they may be admitted. A goodwife at the head of it.',
      ask:['woman'], pay:72, paper:1, ink:1, due:4, weight:2,
      texts:[
        { tier:'plain', headline:'THE ORDERS OF THE LADY HADDONS ALMSHOUSES', gist:'For twelve poor widows of the parish, their prayers, their coals, and their gowns.', mult:1, heat:-6, tone:'pious' }
      ] },
    { id:'coals', from:'fenner', kind:'Broadside',
      line:'The Company\'s gift of coals to the poor of the ward this winter. Myself in my gown at the head of it, if you please.',
      ask:['alderman'], pay:84, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A CHARITABLE GIFT OF COALS', gist:'By the Worshipful Company of Grocers, to the poor of Cheap Ward, and how to claim it.', mult:1, heat:-4, tone:'pious' }
      ] },
    { id:'against-swearing', from:'fenner', kind:'Godly ballad',
      line:'A ballad against swearing, to be sung in every ward. A gentleman, and the Book he swears by.',
      ask:['man','book'], pay:60, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A CHRISTIAN ADMONITION AGAINST SWEARING', gist:'To a godly tune: that every oath is a nail in our Saviour\'s hands.', mult:1, heat:-5, tone:'pious' }
      ] },

    { id:'warning', from:'crane', kind:'Godly ballad',
      line:'A warning to sing at the market cross. A young man, and the rope that waits for him.',
      ask:['hanging'], pay:30, paper:1, ink:1, due:3, weight:2,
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

    /* Jobs for the scene blocks of the fifth bundle */
    { id:'robin-goodfellow', from:'tobias', kind:'Ballad', wait:4,
      line:'Robin Goodfellow: his mad pranks and merry jests. The old cut with him in the middle, horns and broom, and the elves dancing round. It sold forty years and it\'ll sell forty more.',
      wants:'robinblock', accepts:{ fairyblock:0.6 }, pay:96, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'ROBIN GOOD-FELLOW, HIS MAD PRANKES', gist:'And merry jests, full of honest mirth, and fit for the time. To the tune of Dulcina.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'ROBIN GOODFELLOW SEEN IN KENT', gist:'He led a carrier\'s team into a pond and laughed ho ho ho, and three men will swear to it.', mult:1.5, heat:6, tone:'wonder' },
        { tier:'inflammatory', headline:'THE PUCK IS THE DEVIL\'S OWN SERVANT', gist:'His horns and broom are the witches\' livery, and the old women who leave him cream are his.', mult:2.5, heat:16, tone:'witchcraft' }
      ] },
    { id:'dog-fight', from:'sly', kind:'Satire', wait:3,
      line:'The Cavaliers and the Roundheads setting their curs on each other: “To him Pudel”, “Bite him Peper”. There\'s a cut of it going, words and all. Every alehouse will have one on the wall.',
      wants:'dogfight', accepts:{}, pay:120, paper:2, ink:1, due:3, weight:1,
      texts:[
        { tier:'plain', headline:'A DIALOGUE OF TWO DOGS', gist:'Pudel the Cavalier and Peper the Roundhead, and how they fell out in the street. A merry jest.', mult:1, heat:3, tone:'plain' },
        { tier:'sensational', headline:'THE CAVALIER\'S CUR AND THE ROUNDHEAD\'S DOG', gist:'Their masters set them on in Cheapside, and the dogs had more sense than either.', mult:1.6, heat:10, tone:'scandal' },
        { tier:'inflammatory', headline:'PRINCE RUPERT\'S DOG IS A WITCH\'S FAMILIAR', gist:'It cannot be shot nor drowned, and it led the King\'s horse to every slaughter.', mult:2.7, heat:22, tone:'political' }
      ] },
    { id:'drunkard-stocks', from:'tobias', kind:'Ballad', wait:4,
      line:'“Husband, beware the Stocks”: the goodwife with her ladle and the sot at his pots. Sung outside every alehouse in Southwark. I\'ll want a good stack.',
      wants:'stocksblock', accepts:{}, pay:84, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'THE DRUNKARD\'S WARNING', gist:'A pleasant new ballad of a good wife and a bad husband, and how she cured him of the pot. To the tune of Packington\'s Pound.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'A HUSBAND SET IN THE STOCKS BY HIS OWN WIFE', gist:'She fetched the constable herself, and the whole parish came out to throw his ale at him.', mult:1.5, heat:6, tone:'scandal' }
      ] },
    { id:'witch-greets', from:'thorne', kind:'Relation', wait:4,
      line:'Another one from Essex, at the assizes: she met the Devil at the lane\'s end, she says, and gave him her hand. The small cut, the hat and the broom and him with his tail. Small sheet, plain type.',
      wants:'witchdevil', accepts:{ wfimps:0.5 }, pay:96, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'THE EXAMINATION OF ELIZABETH CLARKE', gist:'Taken at Manningtree before the justices, as she confessed it of her own free will.', mult:1, heat:4, tone:'witchcraft' },
        { tier:'sensational', headline:'SHE GAVE THE DEVIL HER HAND', gist:'He came to her at the lane\'s end like a tall black man, and his hand was cold as clay.', mult:1.6, heat:12, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THE WITCHES OF ESSEX ARE A HUNDRED STRONG', gist:'They meet by night in every parish, and the justices are afraid to name them.', mult:2.7, heat:24, tone:'witchcraft' }
      ] },
    { id:'goat-ride', from:'tobias', kind:'Ballad', wait:4,
      line:'The wanton wife of Wapping, that rode down to the ships on a billy-goat while her husband sat at home. The cut with her on the goat and the ship beside. They laugh till they cry.',
      wants:'goatride', accepts:{}, pay:84, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'THE WANTON WIFE OF WAPPING', gist:'A merry ballad of a sailor\'s wife and her goat. To the tune of The Hunt is Up.', mult:1, heat:1, tone:'plain' },
        { tier:'sensational', headline:'A WIFE RIDES TO THE SHIPS ON A GOAT', gist:'Her husband found her gone and the goat too, and the whole of Wapping knows where.', mult:1.6, heat:9, tone:'scandal' }
      ] },
    { id:'ages-of-man', from:'crane', kind:'Godly sheet', days:2, wait:5,
      line:'The ages of man, step by step from the cradle to the grave, with a verse for each. A sheet to hang by the bed and think on. The whole cut, the steps and the verses under.',
      wants:'agesofman', accepts:{}, pay:168, paper:3, ink:1, due:6, weight:0.8,
      texts:[
        { tier:'plain', headline:'THE AGES OF MAN', gist:'From seven to threescore and ten: a glass for every one to see himself in, and amend.', mult:1, heat:0, tone:'pious' },
        { tier:'sensational', headline:'AT THREESCORE AND TEN, THE GRAVE', gist:'Every step a year nearer it, and the most of us never look down to see where we tread.', mult:1.4, heat:2, tone:'pious' }
      ] },
    { id:'weymouth-whale', from:'kit', kind:'Wonder', wait:4,
      line:'A whale come ashore at Weymouth, and when they cut it open there was a Romish priest inside, with his pardons. So the sailors say. The cut\'s the whale with the ship behind and the fishes. It\'ll go like hot pies.',
      wants:'whale', accepts:{ toadrain:0.4 }, pay:120, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'A WHALE CAST UP AT WEYMOUTH', gist:'Pursued by many fishes, and come ashore within three miles of the town, as the mariners of the Bonaventure saw.', mult:1, heat:1, tone:'wonder' },
        { tier:'sensational', headline:'A PRIEST FOUND IN THE BELLY OF A WHALE', gist:'With his beads and his pardons about him, like a second Jonah sent back by the Pope.', mult:1.6, heat:10, tone:'wonder' },
        { tier:'inflammatory', headline:'THE POPE SENDS HIS PRIESTS BY WHALE', gist:'They come ashore by night all along the coast, and the King\'s friends take them in.', mult:2.7, heat:22, tone:'political' }
      ] },
    { id:'northampton-witches', from:'thorne', kind:'Relation', days:2, wait:5,
      line:'The witches of Northamptonshire: an old book, thirty years old, but they\'re asking for it again with all this business in Essex. Three of them riding a sow. I\'ll have it set as it was.',
      wants:'northampton', accepts:{ wfbroom:0.5 }, pay:156, paper:3, ink:2, due:6, weight:0.8,
      texts:[
        { tier:'plain', headline:'THE WITCHES OF NORTHAMPTONSHIRE', gist:'Agnes Browne, Joan Vaughan, Arthur Bill, Helen Jenkinson and Mary Barber, who were all executed at Northampton.', mult:1, heat:4, tone:'witchcraft' },
        { tier:'sensational', headline:'THREE WITCHES RIDING ON A SOW', gist:'To bewitch a gentlewoman to death, and they were seen at it by honest men on the road.', mult:1.6, heat:12, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THE NORTHAMPTON WITCHES WERE NEVER ALL TAKEN', gist:'Their daughters are grown now, and live in the same villages, and their cattle never die.', mult:2.7, heat:24, tone:'witchcraft' }
      ] },
    { id:'devil-wooing', from:'haddon', kind:'Godly sheet', wait:5,
      line:'A warning to young people. The couple and the Devil black at their backs. My maids are all of an age to be courted, and I mean them to look at it every morning.',
      wants:'devilcouple', accepts:{ wfimps:0.4 }, pay:108, paper:2, ink:1, due:5, weight:0.8,
      texts:[
        { tier:'plain', headline:'A WARNING TO ALL LOVERS', gist:'How the Devil stands at the elbow of those that court without their parents\' blessing.', mult:1, heat:1, tone:'pious' },
        { tier:'sensational', headline:'THE DEVIL CAME TO THE WOOING', gist:'At a farm in Kent he stood behind the young man all the evening, and none saw him but the dog.', mult:1.6, heat:9, tone:'wonder' }
      ] },

    /* A one-off, and rare: the King is held at Hampton Court, a few miles off,
     * and Parliament has its eye on his houses. Plain, it is a fine picture;
     * printed loud, it is a royalist sheet. */
    { id:'nonsuch', from:'thorne', kind:'Prospect', once:true, days:2, wait:6, minWeek:3, maxWeek:5,
      line:'Nonsuch, in Surrey: old King Henry\'s pleasure-house, and the Queen\'s now, while she is in France. They say Parliament will have it surveyed and sold for the lead off the roof. I want it drawn while it stands, every tower and every plaster god on the walls. A big block, I know. I\'ll pay for it.',
      wants:'nonsuch', accepts:{}, pay:300, paper:3, ink:2, due:6, weight:0.5,
      texts:[
        { tier:'plain', headline:'A PROSPECT OF NONSUCH', gist:'The palace of Nonsuch in Surrey, its towers, gardens and fountains, as it now stands.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'THE HOUSE THAT HATH NONE SUCH', gist:'The wonder of England, that King Henry built to shame the French: gods and emperors on every wall, and a clock that strikes the hours over the gate.', mult:1.4, heat:4, tone:'wonder' },
        { tier:'inflammatory', headline:'THE KING\'S HOUSE, AND WHO WOULD SELL IT', gist:'His Majesty a prisoner at Hampton Court, and his palaces measured for sale by the men who keep him there.', mult:2.6, heat:24, tone:'political' }
      ] },
    { id:'toad-rain', from:'kit', kind:'Wonder', wait:4,
      line:'It rained toads at Acle in Norfolk: the fields black with them, and the church roof too. A carrier swears to it. There\'s a cut of it to be had, clouds and all.',
      wants:'toadrain', accepts:{ comet:0.5, mowdevil:0.5 }, pay:108, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'A STRANGE SHOWER OF TOADS', gist:'That fell at Acle in Norfolk upon the third of this month, as many honest witnesses can tell.', mult:1, heat:2, tone:'wonder' },
        { tier:'sensational', headline:'IT RAINED TOADS IN NORFOLK', gist:'The fields black with them for a mile, and the parson says it is a sign.', mult:1.5, heat:9, tone:'wonder' },
        { tier:'inflammatory', headline:'A PLAGUE OF TOADS, AS ON PHARAOH', gist:'Sent upon a land that has cast down its bishops and imprisoned its King, as on Egypt of old.', mult:2.6, heat:20, tone:'political' }
      ] },
    { id:'fairy-ring', from:'tobias', kind:'Ballad', wait:4,
      line:'A ballad of the fairies dancing on Hampstead Heath. The whole ring of them, the toadstool, the old tree with a face in it. Country people buy it by the dozen.',
      wants:'fairyblock', accepts:{ wfsabbath:0.6 }, pay:96, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'A PLEASANT BALLAD OF THE FAIRIES', gist:'How Robin Goodfellow and his elves dance their rings by moonlight. To the tune of Watton Town\'s End.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'THE FAIRIES SEEN AT HAMPSTEAD', gist:'They danced in a ring on the heath by night, and the shepherd that watched them was struck dumb.', mult:1.5, heat:7, tone:'wonder' },
        { tier:'inflammatory', headline:'THE FAIRIES ARE THE DEVIL\'S DANCERS', gist:'Their rings are the witches\' meeting-places, and every toadstool marks a grave of the damned.', mult:2.6, heat:18, tone:'witchcraft' }
      ] },
    /* A voyage relation: the Hopewell's master writes home from an island in
     * the South Sea that no chart has. Mistress Rowe will not have it loud. */
    { id:'new-island', from:'rowe', kind:'Relation', days:2, wait:5,
      line:'A letter from the master of the Hopewell, out of Plymouth: they wintered at an island in the South Sea that no chart has, with a harbour, timber and fowl enough for a fleet. My husband always said a voyage sells. The whole picture, mind: the ship, the huts, the men at work.',
      wants:'newisland', accepts:{}, pay:252, paper:3, ink:2, due:6, weight:0.7,
      texts:[
        { tier:'plain', headline:'NEWES FROM A NEW-FOUND LAND', gist:'A true relation of an island lately discovered in the South Sea, its harbour, woods and fowl, as the master of the Hopewell set it down.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'AN ISLAND OF WONDERS IN THE SOUTH SEA', gist:'Where the fowl walk up to be taken, the trees bear bread, and the people live two hundred years.', mult:1.5, heat:6, tone:'wonder' }
      ] },
    { id:'mowing-devil', from:'kit', kind:'Wonder', wait:4, flagDone:'mowerOut',
      line:'A farmer in Hertfordshire wouldn\'t pay the mower his price, and swore the Devil should mow his oats first. That night the field was all on fire, and in the morning it was mown, in rings. The whole county\'s talking. Get me the picture.',
      wants:'mowdevil', accepts:{ comet:0.5 }, pay:96, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'A STRANGE THING IN HERTFORDSHIRE', gist:'Of an oat field found mown in the night, and no mower seen.', mult:1, heat:2, tone:'wonder' },
        { tier:'sensational', headline:'THE MOWING-DEVIL', gist:'The field seen all in flames at midnight, and mown by morning in rounds no man could make.', mult:1.6, heat:10, tone:'wonder' },
        { tier:'inflammatory', headline:'THE DEVIL TAKES HIS WAGES', gist:'A warning to every hard master: he that will not pay the labourer shall pay the Devil.', mult:2.8, heat:22, tone:'political' }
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
      line:'Witches. Any witches. Kent, Suffolk, I don\'t care where — so long as there\'s a hanging in it. Her on the rope, and her imp below.',
      ask:['hanging','familiar'], pay:54, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'sensational', headline:'MORE WITCHES TAKEN', gist:'Twelve women of Kent examined, and their marks found.', mult:1.6, heat:18, tone:'witchcraft' },
        { tier:'inflammatory', headline:'BURN THEM ALL', gist:'The magistrates are too slow. Good men must do it themselves.', mult:3.2, heat:32, tone:'witchcraft' }
      ] },
    { id:'grandees', from:'hobbes', kind:'Broadside',
      line:'The army\'s case, in plain words. A man with his sword drawn at the head. Before the muster.',
      ask:['man','sword'], pay:60, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A DECLARATION OF THE ARMY', gist:'Their arrears of pay, set down soberly.', mult:1, heat:6, tone:'political' },
        { tier:'sensational', headline:'THE SOLDIERS\' GRIEVANCES', gist:'Starved and unpaid while the Members grow fat.', mult:1.6, heat:14, tone:'political' },
        { tier:'inflammatory', headline:'AGAINST THE GRANDEES', gist:'The officers and the Members are one tyranny. The soldiers must take what is theirs.', mult:3, heat:26, tone:'political' }
      ] },

    /* jobs for the figures from the ballads and news-sheets */
    { id:'cordial', from:'pye', kind:'Quack\'s bill',
      line:'A bill for my cordial water. A physician at the head of it, looking learned — they trust a gown.',
      ask:['physician'], pay:42, paper:1, ink:1, due:2, weight:3,
      texts:[
        { tier:'plain', headline:'AN EXCELLENT CORDIALL WATER', gist:'Good against the wind, the stone and the falling sickness. Sold at the sign of the Pestle.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'A CURE FOR THE PLAGUE', gist:'Proved on forty persons in Southwark, given up by the College of Physicians.', mult:1.5, heat:7, tone:'wonder' },
        { tier:'inflammatory', headline:'THE COLLEGE KILLS YOU', gist:'The physicians of London poison their patients for the fees. Only Dr Pye tells the truth.', mult:2.6, heat:15, tone:'scandal' }
      ] },
    { id:'pye-wonder', from:'pye', kind:'Wonder',
      line:'A beast taken in the Fens, horned and chained, and shown at my stage for a penny. Put it on the bill.',
      ask:['devil','familiar'], pay:54, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A STRANGE BEAST', gist:'Taken near Ely, and to be seen at Smithfield this week only.', mult:1, heat:2, tone:'wonder' },
        { tier:'sensational', headline:'A MONSTER FROM THE FENNES', gist:'Horned like the Devil, and it speaks in the night.', mult:1.6, heat:11, tone:'wonder' },
        { tier:'inflammatory', headline:'THE DEVIL\'S OWN BEAST', gist:'Sent among the Fen-men for their sins, and more of them coming.', mult:2.7, heat:20, tone:'witchcraft' }
      ] },
    { id:'lord-mayor', from:'rowe', kind:'Scene', days:2, once:true, minWeek:5,
      line:'A ballad for the Lord Mayor\'s day. An alderman in his gown, and the City behind him.',
      ask:['alderman','town'], pay:144, paper:2, ink:1, due:5, weight:1,
      texts:[
        { tier:'plain', headline:'LONDONS TRIUMPH', gist:'In honour of the new Lord Mayor, and the worshipful Company that brings him in.', mult:1, heat:-2, tone:'plain' },
        { tier:'sensational', headline:'THE MAYOR AND THE MOB', gist:'How the apprentices pelted the Lord Mayor\'s barge from the bridge.', mult:1.4, heat:8, tone:'scandal' }
      ] },
    { id:'pride', from:'tobias', kind:'Ballad',
      line:'A ballad on the pride of the age. A gallant or a lady in all their frippery, from the hat down — feathers, ruff, the lot.',
      ask:['finery','finehead'], pay:36, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'THE LOOKING-GLASSE OF PRIDE', gist:'A merry warning against costly apparel, to a pleasant new tune.', mult:1, heat:0, tone:'plain' },
        { tier:'sensational', headline:'THE PROUD LADY OF HOLBORN', gist:'Who sold her husband\'s plate for a farthingale, and came to a bad end.', mult:1.5, heat:7, tone:'scandal' },
        { tier:'inflammatory', headline:'THE WHORE OF THE COURT', gist:'The King\'s ladies in their silks while the soldiers starve — with names.', mult:2.8, heat:20, tone:'political' }
      ] },
    { id:'trained-bands', from:'clerk', kind:'Proclamation',
      line:'A notice for the trained bands to muster at Finsbury Fields. A soldier at the head, armed.',
      ask:['soldier'], pay:60, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A MUSTER OF THE TRAINED BANDS', gist:'Every man to appear in Finsbury Fields with his arms, on pain of the fine.', mult:1, heat:-4, tone:'pious' },
        { tier:'sensational', headline:'THE CITY TO ARMS', gist:'For the King\'s friends are stirring again in Kent.', mult:1.3, heat:6, tone:'political' }
      ] },
    { id:'newbury-witch', from:'kit', kind:'Scene', days:2,
      line:'The witch the soldiers found near Newbury, walking on the water. In open country, as she was.',
      ask:['witch','country'], pay:144, paper:2, ink:1, due:4, weight:1,
      texts:[
        { tier:'plain', headline:'A RELATION FROM NEWBURY', gist:'Of a woman seen by the soldiers crossing the river upon a plank.', mult:1, heat:6, tone:'witchcraft' },
        { tier:'sensational', headline:'A WITCH SHOT BY THE SOLDIERS', gist:'The bullets bounced from her, till they found the vein behind her ear.', mult:1.6, heat:16, tone:'witchcraft' },
        { tier:'inflammatory', headline:'THE KING\'S ARMY RIDES WITH WITCHES', gist:'She was in the Cavaliers\' pay, and there are more in their camp.', mult:2.9, heat:28, tone:'political' }
      ] },
    { id:'news-army', from:'hobbes', kind:'Scene', days:2,
      line:'The army on the march. A soldier in open country, so they see we\'re coming.',
      ask:['soldier','country'], pay:150, paper:2, ink:1, due:3, weight:1,
      texts:[
        { tier:'sensational', headline:'THE ARMY MARCHES ON LONDON', gist:'From Saffron Walden, and the City had best open its gates.', mult:1.6, heat:16, tone:'political' },
        { tier:'inflammatory', headline:'NO PAY, NO PARLIAMENT', gist:'The soldiers will collect their arrears from the Members themselves.', mult:3, heat:30, tone:'political' }
      ] },
  ];

  /* ---------------- books, for the second press ----------------
   * A book is a long job: `days` of one hand (yours or the journeyman's) at
   * the book press, and paid when it's done. No woodcut. One text.
   * `needs`: only once a story has set that flag (see STORIES). */
  const BOOKS = [
    { id:'herbal', from:'rowe', kind:'Book', days:5, pay:480, paper:6, ink:3,
      line:'A little herbal for the country trade. Plain, mind, and every plant spelled right.',
      texts:[{ tier:'plain', headline:'THE ENGLISH HUSBANDMAN\'S HERBAL', gist:'Simples and their virtues, for every month of the year.', mult:1, heat:0, tone:'plain' }] },
    { id:'sermons', from:'crane', kind:'Book', days:5, pay:420, paper:6, ink:3,
      line:'My sermons on the Epistle to the Romans, all twelve. The congregation has paid for them.',
      texts:[{ tier:'plain', headline:'TWELVE SERMONS UPON ROMANS', gist:'Preached at St Antholin\'s, and now printed at the request of the hearers.', mult:1, heat:-8, tone:'pious' }] },
    { id:'meditations', from:'haddon', kind:'Book', days:4, pay:540, paper:5, ink:2,
      line:'My late husband\'s meditations, from his own hand. I would have them in every godly house in London.',
      texts:[{ tier:'plain', headline:'DEVOUT MEDITATIONS', gist:'Upon death, judgement, and the life to come, by Sir Edward Haddon, knight.', mult:1, heat:-8, tone:'pious' }] },
    { id:'ordinances', from:'clerk', kind:'Book', days:6, pay:600, paper:7, ink:3,
      line:'The year\'s ordinances of Parliament, collected. Every word, and no mistakes.',
      texts:[{ tier:'plain', headline:'A COLLECTION OF ALL THE ORDINANCES', gist:'Of the Lords and Commons, from January last.', mult:1, heat:-6, tone:'plain' }] },
    { id:'discourse', from:'thorne', kind:'Book', days:5, pay:540, paper:6, ink:3,
      line:'A whole book of the Essex witches. Every examination, every imp. It will sell for years.',
      texts:[{ tier:'sensational', headline:'A DISCOURSE OF THE DAMNED ART', gist:'Every confession of the Essex witches, with the names of their imps.', mult:1, heat:16, tone:'witchcraft' }] },
    { id:'garland', from:'tobias', kind:'Book', days:4, pay:420, paper:5, ink:2,
      line:'A garland of all my best ballads, bound up together. The chapmen will carry it everywhere.',
      texts:[{ tier:'sensational', headline:'THE CROWN GARLAND OF MERRY SONGS', gist:'Forty ballads of love, murder and cuckoldry.', mult:1, heat:8, tone:'scandal' }] },
    { id:'witchfinder-book', from:'crouch', kind:'Book', days:5, pay:720, paper:6, ink:3, needs:'witchfinder', story:true,
      line:'The witchfinder has written his own account, to answer the parsons who call him a cheat. Print it, and fast.',
      texts:[{ tier:'inflammatory', headline:'THE DISCOVERY OF WITCHES', gist:'The witchfinder\'s answer to his accusers, and his methods set down.', mult:1, heat:24, tone:'witchcraft' }] },
    { id:'discoverie', from:'ashby', kind:'Book', days:6, pay:480, paper:7, ink:3, needs:'sceptic', story:true,
      line:'Reginald Scot\'s old book, that the King\'s father had burned. It says what I would say, and better.',
      texts:[{ tier:'plain', headline:'THE DISCOVERIE OF WITCHCRAFT', gist:'Wherein the lewd dealing of witches and witchmongers is deciphered.', mult:1, heat:-12, tone:'pious' }] }
  ];

  /* ---------------- stories ----------------
   * Steps of four threads, each happening at most once, at most one a morning.
   * The first step in this list whose `when` holds is the one that comes.
   *   when: dayFrom (on or after this day), flags (all set), notFlags (none set),
   *         after { flag, days } (that many days since the flag was set),
   *         met (all met at the counter), own (equipment), heatFrom, chance.
   *   choices: label, note, `if` (purse: can spend this without passing the debt
   *         limit; flags; notFlags; own), and an effect:
   *         purse, heat, rep (+ worse, − better), flag / unflag (names),
   *         goodwill { who:n }, gone (who), meet (who), offer (a commission id),
   *         book (a book id, offered at the counter), shield (one warrant quashed),
   *         risk (chance of arrest there and then), then (text shown after),
   *         print { paper, ink } (a sheet of your own: takes the stock and a free
   *         pair of hands for the day, the apprentice's first; the choice is only
   *         offered when both are there), unless { chance, effect }.
   * Flags set by the game itself: namedWoman (you printed a hot witch sheet),
   * raidNow (the secret press was found out in the night). */
  const STORIES = [
    // ---- The secret press: the raid comes first, whatever else is happening ----
    { id:'raid', thread:'Secret press', who:'hale', when:{ flags:['raidNow'] },
      title:'Men at the Cellar Door', art:'Constables with lanterns at the cellar steps',
      text:'Before dawn: boots in the yard, and lanterns. Mr Hale and two men of the Committee want to see your cellar. Tench\'s forme is still in the press down there, wet.',
      choices:[
        { label:'Show Them the Cellar', if:{ flags:['dug'] }, note:'The false wall holds. They find coal and rats.',
          effect:{ heat:8, flag:'secretDone', unflag:['secret','raidNow'], then:'They tap the walls, find nothing, and go. Tench will not come back: it is too hot now.' } },
        { label:'Bluff It Out', note:'Talk fast. Even odds, and the Gatehouse if you lose.',
          effect:{ risk:0.5, heat:15, flag:'secretDone', unflag:['secret','raidNow'], then:'You swear the press down there is broken, the type is old, the sheets are waste. Mr Hale looks at you for a long time, and goes.' } },
        { label:'Give Them Tench', note:'Safe for you. Not for him.',
          effect:{ heat:5, rep:4, gone:'tench', flag:['secretDone','betrayedTench'], unflag:['secret','raidNow'], then:'You name Amos Tench and Coleman Street. They take the forme as evidence and thank you for your help. By noon the street knows who talked.' } }
      ] },

    // ---- The curse ----
    { id:'curse', thread:'The curse', who:'harrow', when:{ dayFrom:13, after:{ flag:'namedWoman', days:1 } },   // not before week 3
      title:'An Old Woman at the Door', art:'An old woman pointing at the shop',
      text:'An old woman stands in the street with one of your sheets in her hand. She says the woman in it is her, that her neighbours have turned on her, and that you did it. Then she says what she will do to you.',
      choices:[
        { label:'Shut the Door on Her',
          effect:{ meet:'harrow', flag:'cursed', then:'You bar the door. She stands outside a long while, saying things the apprentice won\'t repeat. He has been white as a sheet since.' } },
        // money may quiet her: `unless` is the chance it works; if not, its effect follows.
        // No notes: the player isn't told what each choice will do.
        { label:'Give Her a Shilling', if:{ purse:12 },
          effect:{ purse:-12, meet:'harrow', flag:'pacified', then:'She takes it, bites it, and goes. Whether she has forgiven you, she doesn\'t say.',
            unless:{ chance:0.5, effect:{ flag:'cursed', unflag:'pacified', then:'She takes it, bites it, and spits. Then she curses the house anyway, the press and everything in it, and walks off with your money.' } } } },
        { label:'Give Her Two Shillings', if:{ purse:24 },
          effect:{ purse:-24, meet:'harrow', flag:'pacified', then:'She counts the two shillings twice, and goes without a word.',
            unless:{ chance:0.75, effect:{ flag:'cursed', unflag:'pacified', then:'She takes it, bites it, and spits. Then she curses the house anyway, the press and everything in it, and walks off with your money.' } } } },
        { label:'Give Her Three Shillings', if:{ purse:36 },
          effect:{ purse:-36, meet:'harrow', flag:'pacified', then:'Three shillings is more than she has seen in a month. She looks at you a long time, and goes.',
            unless:{ chance:0.95, effect:{ flag:'cursed', unflag:'pacified', then:'She takes it, bites it, and spits. Then she curses the house anyway, the press and everything in it, and walks off with your money.' } } } }
      ] },
    { id:'curse-lift', thread:'The curse', who:'harrow', when:{ after:{ flag:'cursed', days:3 }, flags:['cursed'] },
      title:'The House Is Unlucky', art:'The apprentice nailing a horseshoe over the door',
      text:'Since Goody Harrow came, nothing in the shop has gone right. The apprentice is sure of the reason. You are not, quite.',
      choices:[
        { label:'Pay the Parson to Pray', note:'5s. Prayers said for the house at St Bride\'s.', if:{ purse:60 },
          effect:{ purse:-60, unflag:'cursed', then:'The parson prays over the press and the doorstep, and takes his five shillings. Things are calmer after. Perhaps they would have been anyway.' } },
        { label:'Bury a Witch Bottle', note:'2s, and people will talk.', if:{ purse:24 },
          effect:{ purse:-24, heat:4, unflag:'cursed', then:'A cunning-woman in Southwark fills a stone bottle with pins and worse, and you bury it under the hearth. The neighbours saw you dig.' } },
        { label:'Print a Sheet Clearing Her Name', note:'A ream and a pot of your own, a day\'s work for one pair of hands, and 1s for a boy to cry it. Your name a little better.', if:{ purse:12 },
          effect:{ print:{ paper:1, ink:1 }, purse:-12, rep:-4, unflag:'cursed', goodwill:{ harrow:3 }, then:'You print that the woman of Southwark was falsely named, and pay a boy to cry it. Goody Harrow says nothing about it. But she nods to you in the street.' } },
        { label:'Pay It No Heed', note:'There are no such things. Probably.',
          effect:{ then:'You tell the apprentice not to be a fool. He hangs a horseshoe over the door anyway.' } }
      ] },
    { id:'curse-again', thread:'The curse', who:'harrow', when:{ after:{ flag:'cursed', days:10 }, flags:['cursed'] },
      title:'Still Unlucky', art:'A black cat on the shop step',
      text:'A black cat sits on your step every morning now. The apprentice won\'t step over it.',
      choices:[
        { label:'Pay the Parson After All', note:'5s.', if:{ purse:60 },
          effect:{ purse:-60, unflag:'cursed', then:'Prayers are said. The cat stops coming. You don\'t ask why.' } },
        { label:'Feed the Cat', note:'Whatever happens, happens.',
          effect:{ then:'The cat eats, and stays. Things go on going wrong, or seem to.' } }
      ] },

    // ---- The informer ----
    { id:'sparrow', thread:'The informer', who:'sparrow', when:{ dayFrom:5, known:['sly'], chance:0.5 },   // once you have printed for Sly
      title:'A Gentleman from the Committee', art:'A thin man in black at the counter',
      text:'Mr Silas Sparrow of the Committee of Examinations buys nothing. He wants to know who brings you copy, and in particular what Nathaniel Sly brings you. He would pay to be told, regularly.',
      choices:[
        { label:'Agree', note:'5s now, and more for what you tell him.',
          effect:{ purse:60, meet:'sparrow', flag:'informer', then:'He puts five shillings on the counter and leaves without saying goodbye.' } },
        { label:'Agree, and Warn Sly', note:'Take his money, and tell Sly to watch himself.',
          effect:{ purse:60, meet:'sparrow', flag:['informer','double'], then:'You take Sparrow\'s money. That night you tell Sly a man is asking about him. Sly doesn\'t thank you; he just looks at you differently.' } },
        { label:'Refuse', note:'You print. You don\'t inform.',
          effect:{ meet:'sparrow', heat:6, flag:'refusedSparrow', then:'“As you like,” he says. “I shall remember your shop.” He writes something in a little book.' } }
      ] },
    { id:'sparrow-report', thread:'The informer', who:'sparrow', when:{ after:{ flag:'informer', days:4 }, notFlags:['secretDone'] },
      title:'Mr Sparrow Wants His Report', art:'Mr Sparrow with his little book',
      text:'Mr Sparrow is back. What has Nathaniel Sly been printing, and for whom?',
      choices:[
        { label:'Tell Him the Truth', note:'4s. Sly is finished, and Sparrow owes you a favour.',
          effect:{ purse:48, gone:'sly', flag:'toldSparrow', shield:true, then:'You tell him everything: the copy, the names, the hours Sly keeps. Sparrow writes it all down. “If ever Mr Hale troubles you,” he says, “send to me.”' } },
        { label:'Feed Him Lies', note:'4s, and Sly goes on as before. If Sparrow finds out…',
          effect:{ purse:48, flag:'lied', then:'You tell him Sly prints almanacks and ballads, nothing worse. Sparrow writes that down too.' } }
      ] },
    { id:'sly-thanks', thread:'The informer', who:'sly', when:{ after:{ flag:'double', days:2 } },
      title:'Sly Pays His Debts', art:'A purse left on the counter',
      text:'Nathaniel Sly leaves a purse on your counter without a word. Inside, six shillings, and a note: “For the warning.”',
      choices:[{ label:'Keep It', effect:{ purse:72, goodwill:{ sly:2 } } }] },
    { id:'brick', thread:'The informer', who:'sly', when:{ after:{ flag:'toldSparrow', days:2 } },
      title:'A Brick Through the Window', art:'Broken glass on the shop floor',
      text:'In the night a brick comes through your shop window, with a paper tied round it: one word, INFORMER. Everyone in the street has read it.',
      choices:[{ label:'Sweep Up the Glass', note:'3s for the glazier.', effect:{ purse:-36, rep:4 } }] },
    { id:'found-out', thread:'The informer', who:'sparrow', when:{ after:{ flag:'informer', days:9 }, flags:['lied'], chance:0.5 },
      title:'Mr Sparrow Has Been Asking Elsewhere', art:'Mr Sparrow, not smiling',
      text:'Mr Sparrow has had another report on Nathaniel Sly, from someone who told the truth. He would like his money back, and he would like you to know he is angry.',
      choices:[
        { label:'Pay Him Back, and More', note:'10s to make it go away.', if:{ purse:120 },
          effect:{ purse:-120, heat:4, flag:'sparrowAngry', then:'He counts it twice. “We\'ll say no more about it,” he says. He doesn\'t mean it.' } },
        { label:'Brazen It Out', note:'He can\'t prove a thing. The talk will rise.',
          effect:{ heat:18, flag:'sparrowAngry', then:'You tell him your informant must have been mistaken. Within a day, three people have asked you what you\'ve done to annoy the Committee.' } }
      ] },
    { id:'sparrow-tench', thread:'The informer', who:'sparrow', when:{ flags:['informer','secret'], after:{ flag:'secret', days:4 }, notFlags:['sparrowAngry'] },
      title:'Mr Sparrow Asks About Coleman Street', art:'Mr Sparrow at the cellar steps',
      text:'Mr Sparrow has heard of a press that prints by night for the Coleman Street brethren. He wonders if you know anything of it. He is looking at your cellar door.',
      choices:[
        { label:'Give Him Tench', note:'6s, his favour, and the cellar shut.',
          effect:{ purse:72, shield:true, gone:'tench', flag:['secretDone','betrayedTench'], unflag:'secret', then:'You give him Amos Tench\'s name and his hours. The press in the cellar is carried off as evidence, against Tench, not you.' } },
        { label:'Know Nothing', note:'He doesn\'t believe you. The cellar is riskier now.',
          effect:{ flag:'sparrowSuspects', then:'“Of course not,” says Mr Sparrow, and smiles for the first time.' } }
      ] },

    // ---- The secret press ----
    { id:'tench', thread:'Secret press', who:'tench', when:{ dayFrom:4, chance:0.4 },
      title:'A Visitor from Coleman Street', art:'A quiet man with inky hands',
      text:'Amos Tench belongs to a gathered church in Coleman Street that answers to no bishop and no Parliament. Their papers are not licensed. He would like to use your press at night, in your cellar, and pay you for the key.',
      choices:[
        { label:'Give Him the Key', note:'2s a night, every night. If he is found, so are you.',
          effect:{ meet:'tench', flag:'secret', then:'He comes after dark with two young men and a forme of type wrapped in a blanket. By morning there is money on the press and no other sign.' } },
        { label:'Turn Him Away', note:'Nothing gained. Nothing risked.',
          effect:{ meet:'tench', flag:'refusedTench', then:'He nods as if he expected it, and goes.' } }
      ] },
    { id:'wall', thread:'Secret press', who:'tench', when:{ after:{ flag:'secret', days:2 }, flags:['secret'] },
      title:'A False Wall', art:'Bricks stacked in the cellar',
      text:'Tench\'s young men offer to build a false wall across the cellar, to hide the press if anyone comes looking. They want the bricks paid for.',
      choices:[
        { label:'Pay for the Bricks', note:'4s. Safer if there is a raid.', if:{ purse:48 },
          effect:{ purse:-48, flag:'dug', then:'Two nights of quiet bricklaying. The cellar is a yard shorter now.' } },
        { label:'Not Worth It', effect:{} }
      ] },
    { id:'appr-knows', thread:'Secret press', who:null, when:{ after:{ flag:'secret', days:3 }, flags:['secret'] },
      title:'The Apprentice Has Noticed', art:'The apprentice holding a strange sheet',
      text:'The apprentice found a sheet of Tench\'s in the type case this morning. He has read it. He would like to know what is going on in the cellar, and what it is worth to him not to know.',
      choices:[
        { label:'Pay Him to Forget', note:'2s.', if:{ purse:24 },
          effect:{ purse:-24, then:'He pockets it and says he saw nothing. He is a good boy, mostly.' } },
        { label:'Trust Him', note:'He might talk at the alehouse.',
          effect:{ flag:'apprTalks', then:'You tell him it is none of his business. He looks hurt.' } }
      ] },
    { id:'putney', thread:'Secret press', who:'tench', when:{ after:{ flag:'secret', days:7 }, flags:['secret'], dayFrom:25 },
      title:'The Army Debates at Putney', art:'Soldiers and officers in a church',
      text:'The army\'s officers and the soldiers\' agents are arguing at Putney about who should rule England. Tench\'s brethren want to print the soldiers\' side, a great deal of it. They will pay double. It will be twice as dangerous.',
      choices:[
        { label:'Print It', note:'4s a night, and twice the risk.',
          effect:{ flag:'hotSecret', then:'Tench shakes your hand. That night the cellar press runs until dawn.' } },
        { label:'Carry On as Before', note:'The usual work, at the usual pay.', effect:{} },
        { label:'Shut the Cellar', note:'It is getting too hot. Tench goes.',
          effect:{ unflag:'secret', flag:'secretDone', then:'Tench takes his type away without complaint. He leaves a blessing on the house.' } }
      ] },

    // ---- The witchfinder and the sceptic ----
    { id:'crouch', thread:'Witchfinder', who:'crouch', when:{ dayFrom:13, chance:0.5 },   // not before week 3
      title:'The Witchfinder\'s Man', art:'A man in riding boots, mud to the knee',
      text:'Master Obadiah Crouch rides with the witchfinder through Essex and Suffolk. The witchfinder wants a London printer for his relations: every discovery, every hanging, sent up fast. He pays well, and he pays on time.',
      choices:[
        { label:'Take His Work', note:'Witch pamphlets, often, at a good price. Your name will suffer for it.',
          effect:{ meet:'crouch', flag:'witchfinder', offer:'wf-sheet', rep:5, then:'He leaves the first relation on your counter. Sixteen women in a Suffolk village, watched and searched.' } },
        { label:'Decline', note:'Thorne\'s witch work is enough.',
          effect:{ meet:'crouch', flag:'refusedCrouch', then:'Crouch shrugs. There are other printers.' } }
      ] },
    { id:'ashby', thread:'Sceptic', who:'ashby', when:{ dayFrom:7, chance:0.5 },
      title:'A Letter from Kimbolton', art:'A country parson\'s letter',
      text:'Master Samuel Ashby, vicar of Kimbolton, has watched the searchers at work in Huntingdonshire. He has written a sermon saying the accused are poor, old and wronged, and the witchfinder paid by the head. No one else will print it.',
      choices:[
        { label:'Print His Sermon', note:'It pays little, and calms the talk.',
          effect:{ meet:'ashby', flag:'sceptic', offer:'sceptic-sermon', then:'His manuscript arrives by the carrier, closely written and very angry.' } },
        { label:'Not My Business', effect:{ meet:'ashby' } }
      ] },
    { id:'clash', thread:'Witchfinder', who:'crouch', when:{ flags:['witchfinder','sceptic'], after:{ flag:'sceptic', days:2 } },
      title:'Crouch Has Read the Sermon', art:'Master Crouch with Ashby\'s sermon, torn',
      text:'Master Crouch throws Ashby\'s sermon on your counter. You cannot print the witchfinder\'s work and this as well. Choose.',
      choices:[
        { label:'Keep Crouch', note:'Ashby is told you won\'t print for him again.',
          effect:{ unflag:'sceptic', gone:'ashby', goodwill:{ crouch:2 }, then:'Crouch nods. You write to Kimbolton. Ashby does not write back.' } },
        { label:'Keep Ashby', note:'Crouch goes. The talk cools, and your name mends.',
          effect:{ unflag:'witchfinder', gone:'crouch', heat:-8, rep:-5, then:'Crouch says the witchfinder will hear of this, and spits on your step.' } },
        { label:'Print for Both', note:'Crouch is angry, and people will talk about your shop.',
          effect:{ heat:10, goodwill:{ crouch:-3 }, then:'“A printer with no conscience,” says Crouch. “Well. You\'re not the first.”' } }
      ] },
    { id:'wf-book', thread:'Witchfinder', who:'crouch', when:{ flags:['witchfinder'], own:'bookpress' },
      title:'The Witchfinder\'s Own Book', art:'A manuscript tied with tape',
      text:'The parsons are calling the witchfinder a cheat. He has written a book to answer them, and Crouch knows you have a book press now.',
      choices:[
        { label:'Hear Him Out', note:'He\'ll offer it at the counter.', effect:{ book:'witchfinder-book' } },
        { label:'Not That', effect:{} }
      ] },
    { id:'scot', thread:'Sceptic', who:'ashby', when:{ flags:['sceptic'], own:'bookpress' },
      title:'An Old Book Against the Witchmongers', art:'An old book with a burned edge',
      text:'Ashby has found a copy of Reginald Scot\'s Discoverie of Witchcraft, which King James had burned. He wants it printed again, now, while it might do some good.',
      choices:[
        { label:'Hear Him Out', note:'He\'ll offer it at the counter.', effect:{ book:'discoverie' } },
        { label:'Not That', effect:{} }
      ] },
    { id:'wf-dead', thread:'Witchfinder', who:'crouch', when:{ dayFrom:33, flags:['witchfinder'], notFlags:['wfBusy'] },   // at the very end, and not while his scenes are under way
      title:'News from Manningtree', art:'The witch-finder and his imps, from his own book',
      text:'The witchfinder is dead at Manningtree, of a consumption, in his bed. Crouch brings the news himself and settles what he owes. There will be no more relations from Suffolk.',
      choices:[{ label:'Close the Account', effect:{ purse:36, unflag:'witchfinder', gone:'crouch' } }] },

    // ---- The witchfinder's scenes: each sheet leads on to the next ----
    { id:'wf-pictures', thread:'Witchfinder', who:'crouch', when:{ flags:['witchfinder'], after:{ flag:'witchfinder', days:2 } },
      title:'The Witchfinder Wants Pictures', art:'The witches\' ring dance, in Crouch\'s saddlebag',
      text:'Words don\'t sell in London, Crouch says. The witchfinder wants pictures: the whole sabbath, the dance, the Devil in the ring, cut big across the sheet. He will pay three times over for it, and wait a week while you get the block. But a shop that prints such things gets a name for it.',
      choices:[
        { label:'Accept', note:'His first scene, the witches\' sabbath, comes to the counter and waits a week. Very well paid, very hot; your name will suffer.',
          effect:{ flag:['wfScenes', 'wfBusy'], offer:'wf-sabbath', rep:3, then:'Crouch puts the order for the sabbath scene on your counter. You will need the block: cut it at your bench, or buy it from Hans Brandt.' } },
        { label:'Refuse', note:'No pictures. He still brings his relations to print, as before.', effect:{ goodwill:{ crouch:-1 }, then:'Crouch shrugs. “Somebody will print them.” His relations still come to you; the pictures go elsewhere.' } }
      ] },
    { id:'wf-sold', thread:'Witchfinder', who:'crouch', when:{ flags:['wfSabbathOut'], after:{ flag:'wfSabbathOut', days:1 } },
      title:'Sold Out on the Bridge', art:'Crowds round the sabbath sheet on London Bridge',
      text:'The sabbath sheet was gone from the stalls on the Bridge by noon. Kit Barlow says men were reading it aloud in the taverns, and a crowd in Southwark went looking for a woman who keeps goats. Crouch wants another: the Devil giving out the imps.',
      choices:[
        { label:'Accept', note:'The imps scene comes to the counter and waits a week.', effect:{ flag:'wfImps', offer:'wf-imps', then:'Crouch puts the order for the imps scene on your counter.' } },
        { label:'Refuse', note:'No more of his scenes.', effect:{ unflag:'wfBusy', goodwill:{ crouch:-2 }, then:'Crouch says you have lost your nerve. There will be no more scenes from him.' } }
      ] },
    { id:'wf-list', thread:'Witchfinder', who:'crouch', when:{ flags:['wfImpsOut'], after:{ flag:'wfImpsOut', days:1 } },
      title:'Crouch\'s List of Names', art:'A woman and the Devil, from Crouch\'s list',
      text:'Crouch has a list. Seven women of Southwark and Bermondsey, he says, who meet and feast with the Devil, and he wants their names printed under the devils\' feast. “Let London do the rest.”',
      choices:[
        { label:'Accept, with the Names', note:'The feast scene, names and all, comes to the counter. Your name will be worse for it.', effect:{ flag:['wfFeast', 'wfNames'], offer:'wf-feast', rep:4, goodwill:{ crouch:1 }, then:'You set the seven names in the biggest letter you have. One of them, the apprentice says quietly, sells eggs at the Borough market.' } },
        { label:'Accept, without the Names', note:'The feast scene comes to the counter, but no names. Crouch won\'t like it.', effect:{ flag:'wfFeast', offer:'wf-feast', goodwill:{ crouch:-2 }, then:'Crouch folds the list away. “Then it will go to someone who will.”' } },
        { label:'Refuse', note:'No more of his scenes.', effect:{ unflag:'wfBusy', goodwill:{ crouch:-3 }, then:'Crouch looks at you a long time, and goes.' } }
      ] },
    { id:'wf-swim-named', thread:'Witchfinder', when:{ flags:['wfFeastOut', 'wfNames'], after:{ flag:'wfFeastOut', days:1 } },
      title:'A Swimming at Mile End', art:'A woman swum in the pond at Mile End',
      text:'A crowd took one of the seven women from her house and swam her in the pond at Mile End, with your sheet nailed to the post. She floated, as they always do with their skirts about them, and they have taken her to Newgate. Her name was on your sheet. Everyone in Fleet Street knows it.',
      choices:[
        { label:'Pay for Her Defence', note:'A lawyer for the sessions. It will mend your name a little.', effect:{ purse:-72, rep:-4, flag:'wfDefended', then:'The lawyer takes your money and her part. Nobody thanks you, but the beadle nods to you at church.' } },
        { label:'Keep Out of It', note:'People will talk about your shop.', effect:{ heat:8, rep:3, then:'You keep the shutters up all day. Somebody chalks a gallows on them anyway.' } }
      ] },
    { id:'wf-swim', thread:'Witchfinder', when:{ flags:['wfFeastOut'], notFlags:['wfNames'], after:{ flag:'wfFeastOut', days:1 } },
      title:'A Swimming at Mile End', art:'A woman swum in the pond at Mile End',
      text:'A crowd swam an old woman in the pond at Mile End, with a copy of the feast sheet nailed to the post. She floated, and they have taken her to Newgate. Your sheet named nobody. Somebody else named her.',
      choices:[{ label:'A Bad Business', effect:{ heat:5, then:'The talk is all of witches this week. The stalls want more.' } }] },
    { id:'wf-harwich', thread:'Witchfinder', who:'crouch', when:{ flags:['wfFeastOut'], after:{ flag:'wfFeastOut', days:1 } },
      title:'The Ship at Harwich', art:'A ship foundering off Harwich',
      text:'A collier went down off Harwich in a calm sea, and three women were seen on the shore that night with a sieve. The witchfinder is riding there now. Crouch wants the storm and the women raising it, and he wants it before the coal price goes up.',
      choices:[
        { label:'Accept', note:'The storm scene comes to the counter and waits a week.', effect:{ flag:'wfStorm', offer:'wf-storm', then:'Crouch puts the order for the storm scene on your counter.' } },
        { label:'Refuse', note:'No more of his scenes.', effect:{ unflag:'wfBusy', goodwill:{ crouch:-2 }, then:'Crouch takes his storm elsewhere. There will be no more scenes from him.' } }
      ] },
    { id:'wf-raid', thread:'Witchfinder', when:{ flags:['wfStormOut'], after:{ flag:'wfStormOut', days:1 } },
      title:'A House Broken Open in Southwark', art:'A house broken open in Southwark',
      text:'The coal sheet had them out in the street. A crowd broke into a house in Southwark where three widows lodge together, and dragged them out, and beat the one who answered back. The constable came late. They had your sheet with them.',
      choices:[
        { label:'Burn What\'s Left', note:'The unsold sheets go in the fire.', effect:{ heat:-10, purse:-36, then:'The sheets go up the chimney in a black smoke. The apprentice watches every one.' } },
        { label:'Sell the Rest', note:'They\'re selling well.', effect:{ heat:8, purse:60, rep:3, then:'Kit Barlow takes the lot and comes back for more.' } }
      ] },
    { id:'wf-great', thread:'Witchfinder', who:'crouch', when:{ flags:['wfStormOut'], after:{ flag:'wfStormOut', days:1 } },
      title:'The Great Sheet', art:'Devils at a sick man\'s bed',
      text:'The parsons are preaching against the witchfinder, and the judges at the assizes have started asking questions. He wants one great sheet to answer them all: the Devil and his company falling on an honest house. The biggest block you have ever cut, and the best price.',
      choices:[
        { label:'Accept', note:'The great sheet comes to the counter and waits a week.', effect:{ flag:'wfDevils', offer:'wf-devils', then:'Crouch puts the order for the great sheet on your counter.' } },
        { label:'Refuse', note:'No more of his scenes.', effect:{ unflag:'wfBusy', goodwill:{ crouch:-2 }, then:'Crouch says the witchfinder will hear of it. There will be no more scenes from him.' } }
      ] },
    { id:'wf-inquiry', thread:'Witchfinder', who:'sparrow', when:{ flags:['wfDevilsOut'], after:{ flag:'wfDevilsOut', days:1 } },
      title:'Questions in the House', art:'Gentlemen of the Committee in conference',
      text:'Mr Silas Sparrow, of the Committee of Examinations, has a copy of the great sheet, and the Committee has heard about Southwark and Mile End. Parliament is minded to send its own men into Suffolk to see what the witchfinder is about. He would like to know what the printer knows.',
      choices:[
        { label:'Tell Him Everything', note:'Crouch\'s letters, the names, the money. Crouch goes; the talk cools, your name mends.', effect:{ meet:'sparrow', unflag:['witchfinder', 'wfBusy'], gone:'crouch', heat:-15, rep:-8, then:'Mr Sparrow writes it all in his little book and thanks you. Crouch does not come back. They say he rode for Suffolk that night.' } },
        { label:'A Printer Prints', note:'You say nothing. Sparrow will remember.', effect:{ meet:'sparrow', unflag:'wfBusy', heat:15, goodwill:{ crouch:3 }, then:'“Just so,” says Mr Sparrow, and writes something down.' } }
      ] },
    { id:'mowers', thread:'Wonders', who:'kit', when:{ flags:['mowerOut'], after:{ flag:'mowerOut', days:2 } },
      title:'The Mowers\' Price', art:'An oat field mown in rings',
      text:'Your Mowing-Devil is pinned up in every alehouse from Barnet to St Albans. Half London has walked out to look at fields, and the mowers of Middlesex have put up their price, saying a farmer can pay them or the Devil. Kit wants a second run.',
      choices:[
        { label:'Print a Second Run', note:'It sells, and gets talked about.', effect:{ purse:42, heat:3, then:'Kit takes the lot. A farmer from Enfield comes in to ask who drew it, and whether the artist saw it himself.' } },
        { label:'Let It Lie', effect:{} }
      ] },
    { id:'wf-moorfields', thread:'Witchfinder', when:{ flags:['wfBroomOut'], after:{ flag:'wfBroomOut', days:1 } },
      title:'Seen over Moorfields', art:'Witches seen riding over Moorfields',
      text:'The watch at Moorgate swear they saw three witches ride over the fields on Tuesday night, just as on your sheet. Half London was out looking up last night, and the stalls want more.',
      choices:[
        { label:'Print a Second Run', note:'It sells, and gets talked about.', effect:{ purse:48, heat:6 } },
        { label:'Let It Die Down', effect:{} }
      ] },
    { id:'wf-shoreditch', thread:'Witchfinder', when:{ flags:['wfFireOut'], after:{ flag:'wfFireOut', days:1 } },
      title:'A Cottage Burned at Shoreditch', art:'A cottage burning at Shoreditch',
      text:'Somebody fired a cottage at Shoreditch in the night. The woman who lived there kept bees and sold charms for the toothache, and the neighbours had your sheet. She got out. Her bees did not.',
      choices:[{ label:'A Bad Business', effect:{ rep:3, heat:4, then:'The vestry at St Leonard\'s has asked who printed it.' } }] },
    { id:'wf-lambeth', thread:'Witchfinder', when:{ flags:['wfSerpentOut'], after:{ flag:'wfSerpentOut', days:1 } },
      title:'The Cunning Woman of Lambeth', art:'A cunning woman with her herbs',
      text:'A woman from Lambeth comes to the counter with a sprig of rue in her hand. She cures warts and finds lost spoons, and since your sheet nobody will come to her door. She wants you to print that she is no witch.',
      choices:[
        { label:'Print Her Notice', note:'A little sheet at your own cost: a ream and a pot, and a day\'s work for one pair of hands. It calms the talk.', effect:{ print:{ paper:1, ink:1 }, rep:-3, heat:-4, then:'She reads it slowly, nods, and leaves you the rue.' } },
        { label:'Turn Her Away', note:'She goes away muttering.', effect:{ rep:2, flag:'namedWoman', then:'She says something under her breath at the door. The apprentice crosses himself, which is popish, and you tell him so.' } }
      ] },
    { id:'wf-hares', thread:'Witchfinder', when:{ flags:['wfBeastsOut'], after:{ flag:'wfBeastsOut', days:1 } },
      title:'Every Hare a Witch', art:'The fox in the hen-yard',
      text:'Since your sheet, the apprentices have been killing cats in Cheapside, and an Islington man shot his neighbour\'s dog for a witch. A fox got into a hen-yard at Clerkenwell, and they blamed the old woman next door. With the cats gone, the rats are in your paper store.',
      choices:[{ label:'Set a Trap', effect:{ purse:-24, then:'The rats have had a ream. You set traps, and get a cat from Southwark where they still have some.' } }] },

    // ---- The alchemist from Prague: each sheet leads on to the next ----
    { id:'alc-arrive', thread:'The alchemist', who:'kral', when:{ dayFrom:8, chance:0.35 },
      title:'A Stranger from Prague', art:'An alchemist at his furnace',
      text:'An old man in a furred gown, smelling of sulphur, with a bundle of drawings under his arm. Doctor Tycho Vulcanus, of Prague. He blew the bellows for the Emperor Rudolf\'s gold-makers as a boy, he says, and now the Swedes are at the gates of Prague and he has come to London with his books. He wants his furnace printed, big, for the apothecaries and the curious. He will pay well, and wait a week while you get the block.',
      choices:[
        { label:'Accept', note:'His furnace comes to the counter and waits a week.',
          effect:{ meet:'kral', flag:'alcFurnace', offer:'alc-furnace', then:'Doctor Vulcanus unrolls his drawing on your counter and weighs the corners down with crucibles. You will need the block: cut it at your bench, or buy it from Hans Brandt.' } },
        { label:'Refuse', note:'Gold-makers are cheats, or worse.', effect:{ then:'He bows, very low, and goes. The shop smells of sulphur till noon.' } }
      ] },
    { id:'alc-dee-story', thread:'The alchemist', who:'kral', when:{ flags:['alcFurnaceOut'], after:{ flag:'alcFurnaceOut', days:1 } },
      title:'Doctor Dee\'s Stone', art:'Doctor Dee with his Stone',
      text:'The furnace sheet sold to the apothecaries of Bucklersbury, and one of them has already blown up his kitchen. Doctor Vulcanus is back with an old picture: Doctor John Dee, Queen Elizabeth\'s mathematician, who came to Prague sixty years since and showed the Emperor a black stone the angels had given him. Vulcanus says he held it in his hands. He wants Dee printed, Stone and all. Some will call it conjuring.',
      choices:[
        { label:'Accept', note:'Doctor Dee comes to the counter and waits a week.', effect:{ flag:'alcDee', offer:'alc-dee', then:'Vulcanus puts the order for Doctor Dee on your counter, and a little gold coin on top of it, “for luck”.' } },
        { label:'Refuse', note:'No more of his sheets.', effect:{ gone:'kral', then:'Vulcanus sighs. “In Prague they would have paid you to print it.” He does not come back.' } }
      ] },
    { id:'alc-little-man', thread:'The alchemist', who:'kral', when:{ flags:['alcDeeOut'], after:{ flag:'alcDeeOut', days:1 } },
      title:'The Little Man in the Glass', art:'The Devil handing out little men',
      text:'Doctor Vulcanus comes in after dark and shuts the door behind him. He has done it, he whispers: a little man, grown forty days in a sealed glass in warm horse dung, as Paracelsus taught, a span high, and he moves. He wants a sheet, so the gentlemen will pay to see it. Nobody in London has cut a little man but the witches\' block, the Devil handing out his poppets. Put that on a sheet with his name, and the godly will say the old man is a witch.',
      choices:[
        { label:'Accept', note:'The little man comes to the counter and waits a week. It wants the witchfinder\'s imps block. Your name will suffer.', effect:{ flag:'alcHom', offer:'alc-homunculus', rep:2, then:'Vulcanus leaves the order on the counter. He will not show you the glass. “He does not like the light.”' } },
        { label:'Refuse', note:'No more of his sheets.', effect:{ gone:'kral', then:'Vulcanus says you are like all the English, afraid of what you cannot see. He goes, and takes his glass with him.' } }
      ] },
    { id:'alc-gold', thread:'The alchemist', who:'kral', when:{ flags:['alcHomOut'], after:{ flag:'alcHomOut', days:1 } },
      title:'The Philosophers\' Gold', art:'Doctor Vulcanus\'s gold on the counter',
      text:'Half Westminster queued at Doctor Vulcanus\'s lodging in Petty France to see the little man, at a penny a look. Then the beadle came, and after him a crowd calling him witch. Vulcanus is gone, by the night boat to Flushing. He has left you a little bar of yellow metal, wrapped in one of your sheets, with a note: “Philosophers\' gold, for all your trouble.”',
      choices:[
        { label:'Take It to a Goldsmith', note:'It may be gold.',
          effect:{ gone:'kral', purse:120, then:'The goldsmith in Cheapside weighs it twice, tries it on his stone, and pays you ten shillings. He asks where you had it. You say Prague.',
            unless:{ chance:0.4, effect:{ gone:'kral', then:'Brass, gilded. The goldsmith in Cheapside laughs, and so does everyone he tells.' } } } },
        { label:'Keep It by the Press', note:'For luck.', effect:{ gone:'kral', then:'You put it on the shelf by the press. The apprentice swears it is warm in the mornings.' } }
      ] }
  ];

  /* ---------------- the shop's economy ---------------- */
  const ECONOMY = {
    weeks: 6,
    daysPerWeek: 6,           // Monday–Saturday; shut on the Sabbath
    rent: 288,                // £1 4s, every Saturday night
    startPurse: 120,          // 10s
    startShelf: [],           // emblem blocks owned at the start
    // figure parts owned at the start
    startDecor: ['tree','bush','tuft'],   // three decorations in your box, yours, when you take the shop; any other is in Hans Brandt's stock
    startParts: ['noscene','woman','man','clergy','devil','coif','hat','cap','devilhead','noheld','book','nofeet','nodecor','noborder'],
    startStock: { paper:4, ink:3 },   // boxwood offcuts are endless: only the day limits the bench
    // Ezra Pell's standing order: each morning he brings what tops your paper and ink up to these levels,
    // at the single price, and only what your purse can pay for (never on credit). The player sets the levels.
    standing: { paper:4, ink:3, max:12 },
    offersPerDay: 3,          // new commissions at the counter each morning
    /* Boxwood, bought from Ezra Pell by the piece like paper and ink, and used up at your bench:
     * a small piece (a head, a symbol, a creature, a border) takes one, a figure or an emblem block two,
     * a whole scene from three to five, by its size (BLOCKS[id].wood). */
    wood: { part:1, base:2, block:2, scene:3 },
    /* The week's two colours: every screen, sheet and picture is printed in this ink on this
     * paper, and nothing else. One entry a week; a week past the list keeps the last. */
    colours: [
      // name: shown under the masthead all week. inkName and paperName: what Ezra Pell brings on the Monday.
      { name:'Lampe-Blacke upon Creame paper', inkName:'Lampe-Blacke', paperName:'Creame', ink:'#33302c', paper:'#f0ebe1' },
      { name:'Cochineal Redde upon Vinegar Buff paper', inkName:'Cochineal Redde', paperName:'Vinegar Buff', ink:'#9a1020', paper:'#b5a572' },
      { name:'Burnt Umbre upon Suspicious Verditer paper', inkName:'Burnt Umbre', paperName:'Suspicious Verditer', ink:'#4f3917', paper:'#7cb0bc' },
      { name:'Acidick Archil upon Purest Sap Greene paper', inkName:'Acidick Archil', paperName:'Purest Sap Greene', ink:'#352f54', paper:'#8bd389' },
      { name:'Grave Woad upon a Most Curiose Oranj paper', inkName:'Grave Woad', paperName:'a Most Curiose Oranj', ink:'#424159', paper:'#f4c38a' },
      { name:'Deepe Blewe upon Pewter Gray paper', inkName:'Deepe Blewe', paperName:'Pewter Gray', ink:'#2015ff', paper:'#cdc4c4' }
    ],
    /* Cuts wear out: every sheet printed wears the woodcuts on it (figure, head, symbols, creatures, decorations,
     * backgrounds, emblem blocks; not the borders, which are cast metal). At `wearing` runs the box warns you; at `worn`
     * the piece prints broken and the sheet sells `cut` less for each worn piece. Recut it (at your bench, or ordered
     * from Hans Brandt at its price) and it is fresh again. */
    wear: { wearing:6, worn:8, cut:0.04 },
    brandtPerDay: 1,          // Hans Brandt cuts this many pieces or blocks to order each day, ready that evening (his Saturday designs aside)
    blockCost: 144,           // 12s for an emblem block bought ready-cut from Hans Brandt (cutting it yourself: 2s)
    // You cut one block or plug a day at your own bench; anything more is bought.

    /* Figures from parts. missFactor: pay multiplied by this for each thing
     * asked for that the picture doesn't show. A piece you cut yourself at the
     * bench takes a day (ECONOMY.wood: its size in pieces of boxwood, which are free); buying it from the block-cutter costs its `cost`. */
    // offerMarkup: Hans Brandt's Saturday pieces, the ones no job asks for, cost this many times his usual price
    // strongHeat / strongFromWeek: pieces this sensational (talk +3 and up) aren't shown by jobs
    // before that week; jobs show the plainest pieces first. Brandt may offer them on a Saturday.
    // matchBonus: extra sales, in the hundred, for a figure wearing its own head (an alderman's body with the
    // alderman's head); a customer fussy about pictures minds any other head (goodwill.padded). setDiscount: the
    // figure's own head comes with its body (cut or bought as one piece) and adds its price at this much less.
    /* Accuracy, figure jobs: each thing asked for and missing multiplies the pay. The subject (the first thing
     * asked that isn't a setting, or the job's `subject`) costs more than the rest; how much each costs depends on
     * how exact the customer is (a character's `exact`: 'loose' or 'strict'; a picky one is strict, the rest usual).
     * near: a thing that will pass for one asked for (a wolf for a dog): it counts as half a miss. */
    accuracy: { subject:{ loose:0.6, usual:0.45, strict:0.35 }, other:{ loose:0.9, usual:0.8, strict:0.65 },
      settings:['town', 'country', 'indoors', 'gallows'],
      near:{ serpent:['dragon'], dog:['wolf'], wolf:['dog'], witch:['woman'], dragon:['monster'], lamb:['ram'], witchfinder:['clergy'] } },
    figure: { missFactor:0.7, luridDislike:-1, offerMarkup:1.5, strongHeat:3, strongFromWeek:3, matchBonus:0.1, setDiscount:0.5 },

    /* Improving the shop: bought once, kept for the season. */
    gear: {
      screw:  { name:'An iron screw for the press', cost:96, who:'the smith',
        note:'No more slipped friskets: your own runs never blot by mischance, and the screw can\'t split.' },
      type:   { name:'A new fount of type', cost:144, who:'the typefounder',
        note:'Sharp new letters: the apprentice and the journeyman botch and print pale less often.' },
      loft:   { name:'A drying loft over the yard', cost:120, who:'the joiner',
        note:'Room to hang more sheets: one more commission comes to the counter each morning.' },
      bookpress: { name:'A second press, for books', cost:600, who:'the joiner',
        note:'A book takes a hand off the floor for most of a week, and pays as much as a week of sheets.' }
    },
    // the hired hands' odds with the new fount of type
    gearOdds: {
      apprentice: { good:0.72, pale:0.25, botched:0.03 },
      journeyman: { good:0.88, pale:0.11, botched:0.01 }
    },
    /* Books, on the second press: one at a time, by you or the journeyman.
     * offerChance: each morning, of a bookseller coming when the press is free.
     * Late: paid this much, and the customer's goodwill falls. */
    books: { offerChance:0.4, latePay:0.8, lateGoodwill:-2, due:3 },
    /* Tench's press in your cellar: paid each night, and each night a chance of a raid. */
    secret: { pay:24, raid:0.04, raidPerHeat:0.002, hot:2, hotRaid:0.04, suspect:0.05, talk:0.02 },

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
    // A picture the town has seen too often sells less: a piece (not the body, nor the border)
    // that was on more than `free` of the sheets you printed in the last `days` days takes off
    // `per` for each sheet over, up to `max`. Bodies are the printer's stock-in-trade and never tire.
    seen: { days:6, free:1, per:0.1, max:0.3 },
    // When the town is hungry for a kind of news, an old sheet of that kind can be printed again
    // for the hawkers: no customer, no cutting, a day's work for one hand, part of the first pay.
    reprint: { pay:0.6, heat:0.5, after:2, show:2 },

    /* Goodwill, 0–10 per customer. At 0 they take their trade elsewhere. */
    // the picture judged as a whole (prototype2.html judgePic): just right adds `right` to sales; overblown past `most`
    // extras; lurid at `luridHeat` heat of extras nobody asked for; each piece out of place takes `outCut` off sales
    judge: { right:0.03, most:3, overCut:0.05, luridHeat:4, outCut:0.06,
      // combos: on a sheet about it (asks for one of `asks`, or a text in one of `tones`), `min` pieces of the kind
      // (tagged one of `tags`, or a creature in one of `tones`) are a show of their own: more sale, much more talk
      combos:[ { name:'witchery', asks:['witch', 'familiar', 'devil'], tones:[], tags:['witch', 'familiar', 'devil'], min:4, sell:0.10, heat:8 },
               { name:'a menagerie', asks:['elephant', 'fish', 'monkey'], tones:['wonder'], tags:['elephant', 'fish', 'monkey'], min:3, sell:0.08, heat:3 } ],
      // combos to discover: pieces that belong together, on any sheet. `needs` lists tags, one piece for each (a tag twice
      // means two pieces). Not shown anywhere until you first put one together; then it's written in your commonplace
      // book (the Box). Its pieces are never out of place. `hint` is the riddle on its blank page until then.
      secret:[
        { name:'a last dying speech', needs:['hanging', 'gallows', 'book'], sell:0.08, heat:4, says:'the hanged man\'s last words, as the hawkers cry them', hint:'The condemned have a few words to say, and want something to read them from.' },
        { name:'the witch-finder\'s triumph', needs:['witchfinder', 'witch', 'gallows'], sell:0.10, heat:5, says:'the finder, the found, and the end of it', hint:'The hunter, the hunted, and where it ends.' },
        { name:'a memento mori', needs:['death', 'finery'], sell:0.07, heat:0, says:'fine clothes and Death beside them: the preachers approve', hint:'Silks and lace, and a reminder of where they go.' },
        { name:'a loyal sheet', needs:['royal', 'royal'], sell:0.08, heat:4, says:'the King\'s things, more than once: his friends buy it, Parliament\'s men take note', hint:'Show the King\'s things twice over, and his friends will buy.' },
        { name:'the drunkard\'s ruin', needs:['ale', 'devil'], sell:0.07, heat:2, says:'the jug and the one who fills it', hint:'Who pours the second jug?' },
        { name:'a sea wonder', needs:['ship', 'fish'], sell:0.08, heat:2, says:'a ship, and what the sailors saw beside it', hint:'What the sailors swore they saw.' },
        { name:'a soldier\'s farewell', needs:['soldier', 'woman', 'love'], sell:0.06, heat:0, says:'the soldier, his sweetheart, and Cupid between them', hint:'He goes to the wars; she stays; a little god stands between them.' },
        { name:'the harvest home', needs:['harvest', 'ale', 'country'], sell:0.06, heat:-1, says:'the sickle, the jug and the fields: it calms the town', hint:'The fields cut, and the jug passed round.' },
        { name:'the night watch', needs:['watch', 'watch', 'town'], sell:0.05, heat:-1, says:'the bellman and his lantern in the streets', hint:'Who walks the streets at night, and what lights his way?' },
        { name:'the hag and her imps', needs:['witch', 'familiar', 'familiar'], sell:0.06, heat:3, says:'a witch and two of her imps: the godly shudder', hint:'She never goes out without two of them.' } ] },
    goodwill: { start:5, max:10, delivered:1, liked:1, disliked:-2, refused:-1, ignored:-1, missed:-2, wrongPicture:-1, pickyPicture:-2, padded:-1, poorFit:0.75, payPerPoint:0.04,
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
      perTier: { pious:-4, plain:0, sensational:5, inflammatory:10 },   // a bad name comes easier than a good one
      cleanDays: 6,            // pious work mends your name only once this many days have passed since your last sensational or inflammatory sheet
      honestFull: 30, honestGone: 70,
      honestBonus: 0.4,        // honest and godly customers pay up to 40 in the hundred more to a good name (0), nothing from honestFull
      godlyFrom: 15, godlyFull: 5,   // godly patrons only come below godlyFrom, at full strength by godlyFull
      witchfinderWork: 4,      // the trade thinks the worse of you for each sheet done for the witchfinder (books twice)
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
     * paperHalf (lose half the paper), heat, rest:['you','appr','jm'] (idle today;
     * with mainPress, only the great press is down: whoever is on the book press works on).
     * A choice event offers buttons, each with its own effect. `art` is the
     * placeholder caption until the illustration is found. */
    /* Fortune and misfortune. `needs` limits when an event can happen:
     * gear / notGear (equipment), book (a book on the press), jm (a journeyman hired).
     * While you are cursed (see STORIES) only misfortunes come, twice as often. */
    events: {
      chance: 0.25,
      cursedChance: 0.5,
      list: [
        { id:'fire', kind:'misfortune', weight:2, title:'Fire in the Drying Loft', art:'Fire in the drying loft',
          text:'A spark from the stove catches the hanging sheets. The neighbours\' buckets save the house, but not the paper stacked beneath.',
          effect:{ paperHalf:true } },
        { id:'press', kind:'misfortune', weight:3, needs:{ notGear:'screw' }, title:'The Screw Has Split', art:'The broken press',
          text:'The great wooden screw of the press cracks on the first pull of the morning. Nothing can be printed on it as it is.',
          choices:[
            { label:'Send for the Joiner', note:'15s, and the press is mended by noon.', effect:{ purse:-180 } },
            { label:'Bind It Yourself', note:'Free, but nothing can be printed on the great press today. Work on the book press goes on.', effect:{ rest:['you','appr','jm'], mainPress:true } }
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
          effect:{ purse:60 } },
        { id:'stationers', kind:'misfortune', weight:1, title:'The Stationers\' Beadle', art:'The beadle of the Stationers\' Company',
          text:'The beadle of the Stationers\' Company finds a sheet of yours not entered in the Register, and the Company fines you for it.',
          effect:{ purse:-48 } },
        { id:'leak', kind:'misfortune', weight:2, title:'The Roof Leaks', art:'Rain through the roof',
          text:'A night of rain, and the roof over the paper store gives way at last. One ream is pulp; the tiler wants paying.',
          effect:{ paper:-1, purse:-24 } },
        { id:'billet', kind:'misfortune', weight:1, title:'Soldiers Billeted', art:'Soldiers at the kitchen fire',
          text:'Two troopers of the New Model are quartered on you for the night. They eat like four and pay in promises.',
          effect:{ purse:-30 } },
        { id:'tyburn', kind:'misfortune', weight:1, title:'A Hanging at Tyburn', art:'The crowd going to Tyburn',
          text:'There is a hanging at Tyburn, and the apprentice slips away to see it. He won\'t be back before dark.',
          effect:{ rest:['appr'], why:'gone to the hanging at Tyburn' } },
        { id:'pied', kind:'misfortune', weight:2, needs:{ book:true }, title:'The Forme Is Pied', art:'Type spilled on the floor',
          text:'A whole forme of the book slides off the stone and the type spills across the floor. It must be set again: a day lost.',
          effect:{ bookDelay:1 } },
        { id:'damp', kind:'misfortune', weight:1, needs:{ book:true }, title:'Damp Paper', art:'Sheets spotted with mould',
          text:'The paper for the book has taken the damp and spotted. Two reams must be bought again.',
          effect:{ paper:-2 } },
        { id:'jmdrunk', kind:'misfortune', weight:1, needs:{ jm:true }, title:'The Journeyman Is Drunk', art:'The journeyman asleep in the gutter',
          text:'The journeyman drank his wages early at the Mitre, and is in no state to stand at a press.',
          effect:{ rest:['jm'], why:'sleeping it off' } },
        { id:'reprint', kind:'fortune', weight:2, title:'A Reprint Bought', art:'A bookseller counting coins',
          text:'A bookseller in Little Britain buys leave to reprint one of your old sheets with his own name on it.',
          effect:{ purse:36 } },
        { id:'fair', kind:'fortune', weight:1, title:'Bartholomew Fair', art:'The crowds at Smithfield',
          text:'The fair at Smithfield is full of country people with money, and every one wants a wonder to carry home.',
          effect:{ demand:'wonder' } },
        { id:'goodink', kind:'fortune', weight:1, title:'A Barrel of Good Ink', art:'An ink-maker with his barrel',
          text:'An ink-maker giving up the trade sells off his last barrel for almost nothing.',
          effect:{ ink:3, purse:-6 } },
        { id:'king', kind:'fortune', weight:1, title:'The King Is Moved', art:'The King under guard',
          text:'The army has moved the King again, and the whole town talks of nothing else. Your sheets are forgotten for a while.',
          effect:{ heat:-8 } },
        { id:'comet', kind:'fortune', weight:1, title:'A Blazing Star', art:'A blazing star over the City',
          text:'A comet hangs over the City three nights together, and every apprentice wants to know what it portends.',
          effect:{ demand:'wonder' } },
        { id:'seafight', kind:'fortune', weight:1, title:'News of a Sea-Fight', art:'Ships firing on a harbour town',
          text:'News comes of ships firing on a town on the coast, and the whole Exchange wants it in print.',
          effect:{ demand:'political' } },
        { id:'mitre', kind:'fortune', weight:1, title:'Talk at the Mitre', art:'Men arguing over your sheet at the Mitre',
          text:'The men at the Mitre quarrel over one of your sheets all evening, and send the potboy out for more copies.',
          effect:{ purse:24 } },
        { id:'post', kind:'fortune', weight:1, title:'A Post from the North', art:'A post rider from the North',
          text:'A post rider comes in from the army in the North, and his news is in every mouth by noon. Your own sheets are forgotten for a day or two.',
          effect:{ heat:-6 } },
        { id:'tubpreacher', kind:'fortune', weight:1, title:'A Tub-Preacher', art:'A weaver preaching in Coleman Street',
          text:'A weaver has taken to preaching from a tub in Coleman Street, and his hearers want godly sheets to carry home.',
          effect:{ demand:'pious' } },
        // with the pictures of the fifth bundle
        { id:'takenup', kind:'misfortune', weight:0.7, title:'A Man Taken Up', art:'Halberdiers taking a man in the street',
          text:'The trained bands take a man up in Fleet Street for selling a libel. Not one of yours, but every printer in the street is looked at.',
          effect:{ heat:4 } },
        { id:'revel', kind:'fortune', weight:0.7, title:'Shrove Tuesday', art:'Apprentices revelling in an alehouse',
          text:'The apprentices have their holiday. The alehouses are full, and every one of them wants a merry sheet to sing.',
          effect:{ purse:18 } },
        { id:'cookshop', kind:'fortune', weight:0.7, title:'The Cookshop Next Door', art:'A cookshop window',
          text:'The cook next door buys your spoiled sheets to wrap his pies in.',
          effect:{ purse:8 } },
        { id:'maypole', kind:'fortune', weight:0.7, title:'A Maypole in the Strand', art:'A maypole set up in a square',
          text:'Apprentices set up a maypole in defiance of the ordinance, and the soldiers pull it down. The whole town argues about it.',
          effect:{ demand:'political' } },
        { id:'wedding', kind:'fortune', weight:0.7, title:'A Wedding Dinner', art:'A wedding dinner',
          text:'A neighbour marries his daughter, and orders a sheet of verses to give out at the dinner.',
          effect:{ purse:18 } },
        { id:'moorfields', kind:'misfortune', weight:0.7, title:'A Fine Day at Moorfields', art:'Games in Moorfields',
          text:'The weather is fine, the town is out at Moorfields playing games, and nobody comes into a printer\'s shop.',
          effect:{ purse:-8 } },
        { id:'highwayman', kind:'fortune', weight:0.7, title:'A Highwayman Hanged', art:'A hanging from a ladder',
          text:'A highwayman is hanged at Tyburn, and every one wants his last dying speech.',
          effect:{ demand:'scandal' } },
        { id:'stallquarrel', kind:'misfortune', weight:0.7, title:'A Quarrel at a Stall', art:'A quarrel at a chapman\'s stall',
          text:'A chapman swears you sold him short, and shouts it up and down the street until you pay him to stop.',
          effect:{ purse:-6 } },
        { id:'mob', kind:'misfortune', weight:0.7, title:'A Crowd at the Door', art:'An angry crowd in the street',
          text:'An angry crowd comes up Fleet Street over a sheet sold in Cheapside, and stops at your door before they decide it was somebody else\'s.',
          effect:{ heat:5 } },
        { id:'skimmington', kind:'fortune', weight:0.7, title:'A Skimmington', art:'A wife sawing off her husband\'s horns',
          text:'The street rides a henpecked husband on a pole with pans and horns, and the whole parish wants a ballad of it.',
          effect:{ demand:'scandal' } },
        { id:'bargain', kind:'fortune', weight:0.7, title:'A Bargain Struck', art:'Two men striking a bargain',
          text:'A country chapman shakes hands on your old stock of sheets, and pays on the nail.',
          effect:{ purse:30 } },
        { id:'spirit', kind:'fortune', weight:0.7, title:'A Spirit in Shoe Lane', art:'A household in alarm',
          text:'A household in Shoe Lane swear a spirit threw their pots about at supper. Everyone wants to read about it.',
          effect:{ demand:'witchcraft' } },
        { id:'watch', kind:'fortune', weight:0.7, title:'The Watch Doubled', art:'The watch going round with a lantern',
          text:'After a fire in Thames Street the watch is doubled, and the constables have no time to bother printers.',
          effect:{ heat:-5 } },
        { id:'fled', kind:'fortune', weight:0.7, title:'A Printer Fled', art:'A man rowed across the river by night',
          text:'A printer of libels has been rowed across the river by night, and Mr Sparrow\'s men are hunting him, not you.',
          effect:{ heat:-5 } },
        { id:'pedlar', kind:'fortune', weight:0.7, title:'A Pedlar Calls', art:'A pedlar on the road',
          text:'A pedlar on his way to the country buys a bundle of old sheets for his pack.',
          effect:{ purse:16 } },
        { id:'physician', kind:'misfortune', weight:0.7, title:'A Fever', art:'A physician at a sickbed',
          text:'You take a fever, and the physician takes his fee whether you mend or no.',
          effect:{ purse:-18 } },
        { id:'haytime', kind:'misfortune', weight:0.7, title:'Haytime', art:'Haymaking in the fields',
          text:'It is haytime, and the country chapmen are all in the fields, not buying.',
          effect:{ purse:-10 } },
        { id:'mitredinner', kind:'fortune', weight:0.7, title:'A Dinner at the Mitre', art:'Three men drinking at a tavern table',
          text:'Three stationers stand you a dinner at the Mitre, and one of them pays a debt he had forgotten.',
          effect:{ purse:12 } },
        { id:'gallant', kind:'fortune', weight:0.7, title:'A Gallant at the Counter', art:'A gallant and two ladies',
          text:'A young gallant buys a dozen ballads for the two ladies on his arm, and pays in gold.',
          effect:{ purse:20 } },
        { id:'housewarming', kind:'fortune', weight:0.7, title:'A House in the Country', art:'A country house and garden',
          text:'A gentleman\'s steward orders a sheet of verses for his master\'s new house in Essex.',
          effect:{ purse:24 } },
        { id:'oldcuts', kind:'fortune', weight:1, title:'A Box of Old Cuts', art:'A box of old woodcuts',
          text:'A dead printer\'s widow sells off his shop. In the box you buy for sixpence is a plug you didn\'t have.',
          effect:{ part:true, purse:-6 } }
      ]
    }
  };

  /* ---------------- pictures for the pop-ups ----------------
   * Which woodcut heads each pop-up, keyed by its caption (`art`). The
   * pictures are whole cuts in data/woodcuts.js (kind 'popup'), editable in
   * cut-editor.html. A caption with no picture shows the caption instead. */
  const PICTURES = {
    'The shop front in Fleet Street':'poplondon', 'The printer at his ledger by candlelight':'popcounting',
    'The printing house emblem':'assets/printing-office-1619.png', 'The shop at dusk, the press standing idle':'popprintshop', 'Sheets hung up to dry over the press':'popprintshop', 'The broken press':'popbrokenpress', 'Type spilled on the floor':'popbrokenpress',
    'A journeyman printer at the door':'popcountryman', 'The journeyman leaving':'popcountryman',
    'Sheets on the kitchen fire':'popbonfire', 'Fire in the drying loft':'popbonfire',
    'The apprentice in bed':'poppuppetbed', 'A chapman on the Bristol road':'popbpedlar2', 'Ezra Pell with his cart':'popwagon',
    'The collection at St Antholin\'s':'popsectaries', 'A congregation at prayer':'popbsermon',
    'The beadle of the Stationers\' Company':'popbeadle', 'The Gatehouse prison':'popprisonrider', 'The magistrate\'s warrant':'poplibel',
    'Soldiers at the kitchen fire':'popsoldiersfire', 'The crowd going to Tyburn':'popgallowswoman', 'The King under guard':'poproyalentry',
    'Men at the Cellar Door':'popsoldiers', 'Constables with lanterns at the cellar steps':'popwatchman', 'Mr Hale, the constable, at the door':'assets/portraits/hale.jpg',
    'An old woman pointing at the shop':'popshipton', 'The apprentice nailing a horseshoe over the door':'popcrowhouse',
    'A black cat on the shop step':'popsweeping', 'A thin man in black at the counter':'popmaninblack',
    'A quiet man with inky hands':'assets/portraits/tench.jpg', 'Soldiers and officers in a church':'popkingstrial', 'Soldiers at a muster':'popmuster',
    'A man in riding boots, mud to the knee':'pophorseman', 'An old book with a burned edge':'popbdevilbook',
    'The witch-finder and his imps, from his own book':'pophopkins', 'A witch trial':'pophanging', 'Crowds on London Bridge':'popcrowd',
    // added with the emblem blocks
    'Rats in the paper store':'poprats',
    'Frost on the shop window':'popgreatfrost',
    'The crowds at Smithfield':'popfrostfair',
    'The journeyman asleep in the gutter':'poprevel',
    'A manuscript tied with tape':'popwriter',
    'The apprentice holding a strange sheet':'popprintoffice',
    'A customer waiting at a shut door':'drstreet',
    // from the Picture Store list
    'The City from the river':'poprivertowns', 'The town from the fields':'popoxford', 'A crowd by the bridge':'popfrostcrowd',
    'A blazing star over the City':'popcomet', 'Ships firing on a harbour town':'poptownscape',
    'Men arguing over your sheet at the Mitre':'popbtalk', 'A weaver preaching in Coleman Street':'poppreacher', 'A post rider from the North':'poppostrider',
    // the fifth bundle
    'Halberdiers taking a man in the street':'pophalberd', 'Apprentices revelling in an alehouse':'poprevel', 'A cookshop window':'popshop',
    'A maypole set up in a square':'popmaypole', 'A wedding dinner':'popfeastkiss', 'Games in Moorfields':'popgames',
    'A hanging from a ladder':'pophangladder', 'Fleet Street on a market morning':'popstreetcart', 'A quarrel at a chapman\'s stall':'poppatient',
    'An angry crowd in the street':'popmob', 'A wife sawing off her husband\'s horns':'popsaw', 'Two men striking a bargain':'popbbargain',
    'A household in alarm':'popalarm', 'The watch going round with a lantern':'poplantern', 'A man rowed across the river by night':'poprowing',
    'A pedlar on the road':'poppedlar', 'A physician at a sickbed':'popsickbed', 'Haymaking in the fields':'pophaymaking',
    'Three men drinking at a tavern table':'popbdrinkers', 'A gallant and two ladies':'popgallant', 'A country house and garden':'pophouse',
    // from the second bundle of sources (Amman's trades, the Cries, the 1607 flood, Moll Cut-Purse...)
    'Morning in Fleet Street':'popcries', 'A bookseller counting coins':'popcounting', 'A box of old woodcuts':'popornament',
    'A cutpurse at the counter':'popmoll', 'A duel at dawn':'popbduel', 'A purse left on the counter':'assets/portraits/sly.jpg',
    'An ink-maker with his barrel':'popbarrelale', 'Bricks stacked in the cellar':'popcellarbarrels', 'Broken glass on the shop floor':'popbrokenpress',
    'Rain through the roof':'popflood', 'Sheets spotted with mould':'poppapermaker',
    // the witchfinder's scenes
    'The witches\' ring dance, in Crouch\'s saddlebag':'popdance',
    'Crowds round the sabbath sheet on London Bridge':'popdevilcity',
    'A woman and the Devil, from Crouch\'s list':'popcompact',
    'A woman swum in the pond at Mile End':'popducking',
    'A ship foundering off Harwich':'popbwreck',
    'A house broken open in Southwark':'popraid',
    'Devils at a sick man\'s bed':'popbedside',
    'Gentlemen of the Committee in conference':'popglobe',
    'Witches seen riding over Moorfields':'popbroomdevil',
    'A cottage burning at Shoreditch':'popwitchflames',
    'A cunning woman with her herbs':'popwitchfan',
    'The fox in the hen-yard':'popfoxhens',
    'An oat field mown in rings':'popflamemaze',
    // the two consequences that had none
    'A mob in the street':'popcrossdown',
    'A brawl at an alehouse':'poptavernfight',
    // a person's portrait stands in where the picture is of them
    'Mr Sparrow with his little book':'assets/portraits/sparrow.jpg',
    'Mr Sparrow, not smiling':'assets/portraits/sparrow.jpg',
    'Mr Sparrow at the cellar steps':'assets/portraits/sparrow.jpg',
    'Old Mother Gilby and her ledger':'assets/portraits/gilby.jpg',
    'Master Crouch with Ashby\'s sermon, torn':'assets/portraits/crouch.jpg',
    'A country parson\'s letter':'assets/portraits/ashby.jpg',
    // the alchemist from Prague
    'An alchemist at his furnace':'popalcfurnace', 'Doctor Dee with his Stone':'popalcdee',
    'The Devil handing out little men':'pophomunculus', 'Doctor Vulcanus\'s gold on the counter':'popmiser'
  };

  /* Pop-ups the game puts up itself (not from the stories, events and
   * consequences above): caption → when it shows. Lets cut-editor.html say
   * where each picture is used. */
  const GAME_POPUPS = {
    'The shop front in Fleet Street':'The first morning, then the morning news in turn with the others',
    'Morning in Fleet Street':'The morning news, on an ordinary day (in turn with the shop front, London Bridge, the City from the river, the town from the fields, the crowd by the bridge and Fleet Street on a market morning)',
    'Fleet Street on a market morning':'The morning news, on an ordinary day',
    'The City from the river':'The morning news, on an ordinary day', 'The town from the fields':'The morning news, on an ordinary day', 'A crowd by the bridge':'The morning news, on an ordinary day',
    'Crowds on London Bridge':'The morning news, on an ordinary day; also wonders talked of',
    'Constables with lanterns at the cellar steps':'The morning news, when the town is talking of your sheets',
    'Mr Hale, the constable, at the door':'The morning news, when the law is asking about you',
    'The magistrate\'s warrant':'The morning news, under a warrant',
    'The printer at his ledger by candlelight':'Saturday night: the week\'s books',
    'The printing house emblem':'The first morning, second page (the emblem from the main page)',
    'The shop at dusk, the press standing idle':'End of the day: nobody can print any more',
    'A customer waiting at a shut door':'Before you close: work still due; and the morning news, when customers gave up waiting',
    'Sheets on the kitchen fire':'Burn the unsold sheets?',
    'Sheets hung up to dry over the press':'Still on the press (a two-day job)',
    'A journeyman printer at the door':'Hire a journeyman?',
    'The journeyman leaving':'Let the journeyman go?',
    'Old Mother Gilby and her ledger':'Borrow from Mother Gilby?; and the morning news, when you owe her money',
    'The Gatehouse prison':'Taken: hiding Tench\'s forme fails'
  };

  /* Pop-up pictures that also serve as backgrounds for scene jobs, each looked at and given the
   * settings it really shows (indoors, town, country, gallows). A trailing u marks witchcraft or the
   * Devil (offered only to a job that asks for a witch, the Devil or a familiar); g marks death or
   * punishment (only to a job that asks for death, a hanging or a gallows). A pop-up picture not
   * listed is no background: single figures, ornaments, fragments, engravings in another style
   * (left out: popornament, popcountryman, popbeadle, popwatchman, popmaninblack, popkingstrial, popalcfurnace, popalcdee, pophomunculus, poprats, popbosse, pophaarlem, popmoll, popprovost, popkramer, popmanglass, poptrial, popbduel, popbbargain, popbquarrel, popbmob, popbrowing, popbimps, popbwreck, popbstars, popbupside, popupsidedown, popcries, popdragons, pophopkins, popcrossdown, popshipton, popcatking, popcrier, popdecretall, popbonfire, popsoldiersfire, popfrostcrowd, poptavernfight, gearscrew, geartype, gearloft, gearbookpress, popworkshop, popringdance, popcoach, poptownscape, poptalk, popsoldiers, popcrowd, popfire, poppreacher, popstormship, popseadevil, popthreewomen, popglobe, popscythe, popwitchfan, popmob, popsaw, popgallant, popmuster). */
  const BACKGROUNDS = {
    poppuppetbed:'indoors', popsickroom:'indoors', popcounting:'indoors', popprinters:'indoors',
    popprisonrider:'town', popgallowswoman:'gallows town', popsweeping:'indoors', popbarrelale:'indoors',
    popcellarbarrels:'indoors', popbroomdevil:'country u', popprintshop:'indoors', popchurch:'indoors',
    poproom:'indoors', pophearthfire:'indoors', poppipe:'indoors', popwagon:'country',
    popriderdoor:'country town', popoldwoman:'country u', pophanging:'gallows', popriver:'country g',
    popbedchamber:'indoors', popflying:'town u', popcrowhouse:'town', popriderled:'town g',
    popdevilcity:'town u', popconjurer:'indoors u', popbundle:'town', popdoorway:'town', popcompany:'indoors',
    popwitchmeet:'country u', poppillory:'town g', popplague:'town g', popprintoffice:'indoors',
    popbrokenpress:'indoors', popflood:'country', popcounter:'indoors', popsectaries:'town',
    popgoldsmith:'indoors', poppapermaker:'indoors', popbrickmaker:'country', popbookbinder:'indoors',
    poptypesetters:'indoors', popbrawl:'town', popbellman:'town', popcoopers:'indoors', popduel:'indoors',
    popbdrinkers:'indoors', popbtalk:'indoors', popbrevel:'indoors', popbbrawl:'indoors',
    popbwedding:'indoors', popbpedlar:'country', popbhanging:'gallows town', popballarm:'indoors',
    popbsickbed:'indoors', popbdance:'country u', popbring:'country', popbflying:'country u',
    popbwitchbeast:'country u', popbcircle:'indoors u', popbscholar:'indoors u', popbdevilbook:'indoors u',
    popbgallows:'gallows country', popbcunning:'country u', popbsmoke:'indoors', popbfamily:'indoors',
    popbsermon:'indoors', popbyork:'country u', popbpedlar2:'country', popbringdance:'country u',
    popfrost:'town', popfair:'town', poptavern:'indoors', popwriter:'indoors', popwitchbeast:'country u',
    popdevilgift:'country u', popbroomride:'country u', popfeast:'country u', popdance:'country u',
    popducking:'country u', popcircle:'indoors u', pophangwitches:'gallows town', popyork:'country u',
    popfamily:'indoors', popnewbury:'country u', popblockcutter:'indoors', poptypesetting:'indoors',
    popswordbrawl:'town g', popgreatfrost:'town', popgunner:'town', popfrostfair:'town', popcomet:'town',
    popforge:'indoors u', poppitchfork:'country u', popwitchflames:'country u', popfielddevil:'country u',
    popchurchdragon:'indoors u', pophalldragon:'indoors u', popscholar:'indoors u', popbedside:'indoors u',
    popfoxhens:'country', poptwopanels:'indoors u', popcompact:'indoors u', popfairyring:'country',
    popflamemaze:'country u', popfaustus:'indoors u', popgoodfellow:'country u', popbier:'indoors u',
    popraid:'town', pophalberd:'town', poprevel:'indoors', popshop:'town', popmaypole:'town',
    popfeastkiss:'indoors', popgames:'country', pophangladder:'gallows town', popstreetcart:'town',
    poppatient:'town', popbargain:'gallows country', popalarm:'indoors', poplantern:'town',
    poprowing:'country', poppedlar:'country', popsickbed:'indoors', pophaymaking:'country',
    popdrinkers:'indoors', pophouse:'country town', poplondon:'town', poplibel:'town g', poproyalentry:'town',
    pophorseman:'country', poprivertowns:'town', popoxford:'town', poppostrider:'country', popmiser:'town u'
  };
  (function(){
    const cuts = window.TYPE_HIGH_CUTS || {}, P = FIGURE.parts;
    Object.keys(BACKGROUNDS).forEach(id => { const c = cuts[id]; if(!c || P[id]) return;
      const w = BACKGROUNDS[id].split(' '), mood = w.includes('u') ? 'uncanny' : w.includes('g') ? 'grim' : null;
      const tags = w.filter(x => x !== 'u' && x !== 'g');
      P[id] = Object.assign({ slot:'scene', src:c.src, name:c.name || id, tags, cost:120, popup:true }, mood ? { mood } : {},
        tags.includes('gallows') ? { heat:1, tone:'scandal' } : {}); });
    // retired: kept so old sheets still draw, never offered. popstreetcart is the same street print as streetscene.
    const RETIRED = { popstreetcart:'streetscene' };
    Object.keys(RETIRED).forEach(id => { if(P[id]) Object.assign(P[id], { retired:true, replacedBy:RETIRED[id] }); });
  })();

  /* The words of the ballads: two verses each, the first part and the second, in ballad metre
   * (eight and six), keyed job/tier. The sheet sets them as verse under the cut; the job's gist
   * goes up under the title as the ballad's argument. */
  const BALLAD_WORDS = {
    'n-seaman/plain':[
      "Seven years upon the salt sea foam", "Went Thomas out of Wapping,", "And seven years at Ratcliff stair", "His Nan sat there a-hoping.",
      "She would not wed the baker's son,", "Nor yet the vintner's heir,", "And home he came with a purse of gold", "And found her waiting there."],
    'n-seaman/sensational':[
      "They rang the bell for Tom, drown'd,", "His name was read in church;", "His widow wept a year and more,", "Then left her weeds in the lurch.",
      "But as the wedding meat was carved", "There came a knock at the door,", "And in walked Thomas, wet and lean,", "And sat him down at the board."],
    'n-seaman/inflammatory':[
      "They pressed our Will at his ale", "With a shilling and a blow,", "To serve the State on a rotten ship", "Where the biscuit crawls below.",
      "Now Will lies sick at Chatham dock,", "His wages never paid;", "Good masters all at Westminster,", "Is this the price you've weighed?"],
    'n-maid/plain':[
      "There dwelt a maid at Islington", "Was courted by a squire,", "With velvet coats and silver spurs", "And all that maids desire.",
      "But she would have her own true love,", "A prentice poor and plain;", "Though he had never a penny piece,", "She would not change again."],
    'n-maid/sensational':[
      "As Kate went milking in the fields", "Where Islington doth lie,", "A coach came rattling down the lane", "And never passed her by.",
      "They searched the ditches and the ponds,", "They cried her in the street,", "And found her lady of a hall in Kent,", "With a carpet at her feet."],
    'n-goodfellow/plain':[
      "From Oberon in fairy land", "Comes Robin, merry wight,", "Who leads the travellers in the bog", "With his lantern late at night.",
      "But if a maid be good and clean", "And set him out his bowl,", "He'll churn her butter ere the cock,", "And never take a toll."],
    'n-goodfellow/sensational':[
      "At Hackney church at midnight's stroke", "Three honest men came by,", "And saw a goblin on the graves", "Go dancing, light and high.",
      "He had a face like a bramble bush", "And a tail like a cat's,", "And he laughed at them, ho, ho, ho,", "Till they fled and lost their hats."],
    'n-drunkard/plain':[
      "In Southwark dwelt a maltster bold", "Who loved the can too well;", "The Lord's day bell might ring and ring,", "He'd sit and drink his fill.",
      "But mark, good folk, the end of him", "That scorned the Sabbath day:", "Before the evening psalm was sung", "His soul was called away."],
    'n-drunkard/sensational':[
      "He swore while he had any breath", "He'd drink and never cease;", "He called for wine, he called for ale,", "He called the Devil his peace.",
      "The cup was full within his hand", "When his last oath was said;", "And when the drawer came at morn", "He found the drinker dead."],
    'n-sabbath/plain':[
      "Six young men of the parish", "Upon the Lord's own day", "Went out with ball into the field", "When they should kneel and pray.",
      "Then mark what God in judgement sent:", "One broke his neck that hour,", "And five were sick a twelvemonth after,", "And never played no more."],
    'n-sabbath/sensational':[
      "A tall man came in a coat of black", "And asked to join the play;", "He kicked the ball above the spire,", "And it would not come their way.",
      "It came down burning like a coal", "And set the field afire,", "And where he stood the grass is dead,", "And smells of brimstone dire."],
    'n-wife-murder/plain':[
      "Good wives, give ear to my lament,", "From Newgate where I lie;", "I was a wife as you are now,", "And now I am to die.",
      "My husband was a hasty man,", "And I was hasty too;", "Then bridle tongue and bridle hand,", "Lest you come where I go."],
    'n-wife-murder/sensational':[
      "In Shoreditch dwelt a cutler's wife", "Whose husband used her ill;", "She took his own good carving knife", "And did her bloody will.",
      "Then she sat down and served the meat", "As calm as calm might be,", "And asked the neighbours in to sup:", "O monstrous cruelty!"],
    'n-wife-murder/inflammatory':[
      "If a husband kill his wife,", "They hang him, and that's all;", "But if a wife do kill her lord,", "She burns at Smithfield wall.",
      "Is one man's blood more red than hers,", "Or one soul more than twain?", "Ask of the judges in their furs", "Why law is weighed so plain."],
    'n-repentant/plain':[
      "Young men that see me on this cart", "With halter at my throat,", "I was a prentice once like you,", "And wore a decent coat.",
      "But cards and dice and evil mates", "Have brought me to this tree:", "Keep to your masters and your prayers,", "And take this warning from me."],
    'n-repentant/sensational':[
      "Upon the ladder at Tyburn tree", "He turned and raised his hand:", "Within a month the judge shall die", "That sent me from this land.",
      "The crowd they laughed, the hangman swore,", "The cart was drawn away;", "But ere the month was out, the judge", "Lay dead on the very day."],
    'n-turks/plain':[
      "Seven years in Barbary", "I pulled the Turkish oar,", "With chains upon my aching legs,", "And never saw the shore.",
      "Till godly folk of my own parish", "Did each a penny give,", "And brought me home to England's shore:", "God bless them while I live."],
    'n-turks/sensational':[
      "At Sallee in the market place", "They stripped us to the skin,", "And sold us there for forty crowns", "To a pirate and his kin.",
      "He set us at the galley oar", "With the lash upon our backs,", "And many a Christian there lies dead", "Beneath the Moorish tracks."],
    'n-turks/inflammatory':[
      "Four hundred men of England", "Lie chained in Algiers town,", "And not a ship is sent for them", "Though the money's long laid down.",
      "The Parliament has ships enough", "To fight their wars at home;", "Then send one ship to Barbary,", "And bring our seamen home."],
    'devil-ballad/plain':[
      "At Islington by the ponds one night", "A beast was seen to go,", "With eyes like fire and a lashing tail,", "And whence, no man could know.",
      "The godly said it was a sign", "To call the town to prayer;", "The wicked said it was a dog,", "But none would go and see there."],
    'devil-ballad/sensational':[
      "The Devil walked at Islington,", "As tall as any steeple;", "Three honest men did see him plain,", "And sober, honest people.",
      "His feet were cloven like a goat,", "His breath was burning sulphur,", "And where he trod the ground is scorched,", "And all the ponds are fouler."],
    'devil-ballad/inflammatory':[
      "Old Satan walks in London streets", "At the Papists' own invite,", "And some that sit at Westminster", "Do sup with him by night.",
      "Look to your doors, good Protestants,", "And to your powder see,", "For he that lets the Devil in", "Lets Rome in presently."],
    'love-ballad/plain':[
      "A faithful maid had a true love", "That went to the wars away;", "She gave to him a broken ring", "Upon their parting day.",
      "Through frost and fair she kept her troth,", "Till home her soldier came,", "And when he showed the other half,", "She wed him in God's name."],
    'love-ballad/sensational':[
      "A young man dwelt in Cheapside", "And courted a maiden fair;", "She smiled on him and took his gifts,", "And then she took his care.",
      "She gave him poison in a cup", "Of sweet and spiced wine,", "And all for a richer suitor's sake:", "Young men, take heed in time."],
    'love-ballad/inflammatory':[
      "In Bread Street dwells a citizen's wife", "Whose husband's often out;", "And who goes in at her back door", "The neighbours all can tout.",
      "Her name I'll print, though she be fine,", "And go to church in silk:", "Her husband sells the town his cloth,", "And she the town her milk."],
    'against-swearing/plain':[
      "O you that swear by wounds and blood,", "Bethink you what you say;", "For every oath's a nail anew", "In Christ's own hands today.",
      "Then set a watch before your lips,", "And keep your tongues from stain,", "For God will not hold guiltless him", "That takes his name in vain."],
    'warning/plain':[
      "Give ear, young men, mark me well,", "And shun the alehouse door,", "For drink and swearing lead to hell,", "As many have before.",
      "Rise early to your honest trade,", "On Sunday go to prayer,", "And when your dying hour is come", "You'll find a welcome there."],
    'warning/sensational':[
      "In Smithfield at the cattle fair", "A drover swore an oath;", "God strike me dead, he cried aloud,", "If I be not as good as both.",
      "And there and then he fell down dead,", "His tongue black in his head;", "Take heed, take heed, you swearing men,", "Of what that drover said."],
    'warning/inflammatory':[
      "Mark, Protestants, your neighbours", "That keep their windows dark;", "The Papists mean to fire the town,", "And wait but for a spark.",
      "Remember Gunpowder treason,", "Remember Ireland's woe,", "And watch the house that hears no sermon,", "For there the matches go."],
    'robin-goodfellow/plain':[
      "From Oberon in fairy land,", "The king of ghosts and shadows there,", "Mad Robin I, at his command,", "Am sent to view the night-sports here.",
      "What revel rout is kept about,", "In every corner where I go,", "I will o'ersee, and merry be,", "And make good sport with ho, ho, ho!"],
    'robin-goodfellow/sensational':[
      "A carrier came from Maidstone town", "With six good horses and a wain;", "A light went bobbing on before,", "And led them off the road again.",
      "He led them into Dimchurch pond,", "The horses, wain, and all the load,", "And three men heard him laughing loud,", "Ho, ho, ho, along the road."],
    'robin-goodfellow/inflammatory':[
      "You think the Puck a merry sprite", "That sweeps the hearth for cream;", "He is the Devil's serving man,", "Whatever old wives dream.",
      "His horns, his broom, his shaggy coat", "The witches' livery be;", "And she that leaves him out a bowl", "Is Satan's own, as he."],
    'drunkard-stocks/plain':[
      "There was a man of Shoreditch", "Would drink both night and day,", "And all the money that he got", "He swilled it all away.",
      "His wife she hid the ale-house key,", "And locked the cellar door,", "Till he was sober for a week,", "And swore he'd drink no more."],
    'drunkard-stocks/sensational':[
      "She fetched the constable herself", "And had him in the stocks;", "The parish came to see the sport", "With ale and eggs and rocks.",
      "They poured his own ale on his head,", "The boys they pulled his nose,", "And all the while his loving wife", "Sat knitting him new hose."],
    'goat-ride/plain':[
      "A sailor's wife at Wapping", "Had a goat both white and gay,", "And when her husband went to sea", "She'd ride it every day.",
      "She rode it down to Shadwell", "And she rode it up to Bow,", "And what the goat and she were at", "The neighbours long to know."],
    'goat-ride/sensational':[
      "Her man came home from Greenland", "And found his cottage bare;", "The goat was gone, the wife was gone,", "And nobody was there.",
      "But all of Wapping knows the road", "She took down to the ships,", "With the goat beneath her petticoat", "And a song upon her lips."],
    'fairy-ring/plain':[
      "By moonlight on the dewy green", "The fairies dance their round,", "And Robin pipes upon a reed", "With a merry, merry sound.",
      "And in the morning, there's the ring", "Where all their feet have been;", "Then let the cattle never graze", "Upon the fairy green."],
    'fairy-ring/sensational':[
      "On Hampstead heath at middle night", "A shepherd saw them play,", "A ring of little folk in green", "That danced till break of day.",
      "He watched them from behind a thorn", "And would not say his prayers,", "And now he cannot speak a word,", "But only sits and stares."],
    'fairy-ring/inflammatory':[
      "Those rings upon the meadow grass", "Are not where fairies trip,", "But where the hags their master meet", "And to his music skip.",
      "Each toadstool marks a damned grave,", "Each ring a hellish dance;", "Then dig them up and burn the turf,", "And give the Devil no chance."],
    'pride/plain':[
      "Come, look you in this glass of pride,", "You gallants of the town,", "With feathers here and ruffs beside", "And slashes up and down.",
      "The worm that spun your silken coat", "Will one day spin no more,", "And in the grave the finest lady", "Is no finer than the poor."],
    'pride/sensational':[
      "A lady proud in Holborn dwelt", "Who sold her husband's plate", "To buy a gown and farthingale", "As fine as any great.",
      "But as she walked to Paul's to show", "Her silks and her array,", "A cart came round by Ludgate hill", "And she was killed that day."],
    'pride/inflammatory':[
      "The ladies of the court go fine", "In satin and in lace,", "While soldiers starve in Windsor camp", "With hunger in their face.",
      "One gown would feed a regiment", "A twelvemonth and a day;", "We'll print their names another time,", "And what their gowns did weigh."],
  };
  COMMISSIONS.forEach(t => (t.texts || []).forEach(x => { const w = BALLAD_WORDS[t.id + '/' + x.tier]; if(w) x.verse = w; }));

  /* The news under a newsbook's cut: a paragraph for each text of the news jobs, keyed job/tier, in the
   * manner of the weekly books (the place first, then the day, then what befell). The gist goes up under
   * the title as the argument. */
  const NEWS_WORDS = {
    'murder/plain':"From Southwark it is certified, that upon Thursday last, about nine of the clock at night, two watermen fell out over a reckoning at the Bear at the Bridge-foot, and from words came to blows; the one, named Richard Pew, struck the other with a quart pot, so that he died within the hour. The Coroner's quest sat upon the body on Saturday, and found it manslaughter, and Pew is committed to the Clink.",
    'murder/sensational':"From Southwark comes a most bloody and lamentable report: a lodger at the sign of the Bear was found upon Thursday morning in his chamber with his throat cut from ear to ear, and his purse gone. The goodwife of the house hath scrubbed the boards these three days with sand and lye, yet the blood will not out of them, which many take for a sign that the murderer is not far off, and will be found.",
    'murder/inflammatory':"From Southwark it is certainly reported, that a poor waterman was set upon on Thursday night by three soldiers of the Army, quartered thereabouts, who beat him to death for refusing them his boat without pay. The neighbours know their faces and their colonel; yet not one of them is taken, nor like to be, for who shall hang a soldier while the soldiers keep the gallows?",
    'n-cunning-woman/plain':"From Westminster we hear, that one Margery Dunn, a widow dwelling in the Almonry, who took money of maidservants to tell them of their sweethearts and of stolen spoons, was brought on Tuesday before two Justices of the Peace. She confessed she had used a sieve and shears, and a glass, but denied any dealing with spirits; and being asked who came to her, she would name none, and is sent to the Gatehouse till the Sessions.",
    'n-cunning-woman/sensational':"From Westminster it is whispered abroad, that the fortune-teller lately taken in the Almonry had among her customers no fewer than three Members of the House, who came to her by the back stair with their hats over their faces. To one of them she said that he should beware a Tuesday, and that gentleman, they say, now keeps his chamber every Tuesday, and will not sit in the House upon that day for any business.",
    'n-duel/plain':"From Moorfields it is certified, that upon Monday last, at the rising of the sun, two gentlemen of the Inns of Court, who had fallen out at cards on Saturday night at an ordinary in Fleet Street, met with their seconds behind the windmills, and there fought with rapiers. The one was run through the body and died upon the place; the other is fled. The Coroner's quest found it wilful murder.",
    'n-duel/sensational':"From Spring Garden comes a strange and sorrowful relation: a lady walking there on Wednesday let fall her glove, and two young gentlemen stooped for it together. Words passed, and on Friday morning they met in Moorfields, and both were killed, the one by the other's sword and the other of his wounds before night. The lady, it is said, hath not asked for her glove again.",
    'n-pirates/plain':"From Leigh in Essex it is advertised, that upon Tuesday last the hoy called the Mary of Colchester, laden with cheese and butter for London, was taken off the Nore by a small frigate of Dunkirk. The pirates took out her lading, and set the master and four men ashore at Shoebury in their shirts, and carried away the hoy. It is hoped the ships in the Downs will look better to the river's mouth.",
    'n-pirates/sensational':"From the mouth of the Thames comes a bold and insolent piece of news: Dunkirkers came within sight of Gravesend on Thursday in two shallops, boarded a hoy, and stripped her to the timbers in an hour. Their captain wore a red cloak and a great feather, and laughed aloud as they rowed away, calling to the shore that he would come again for the Lord Mayor's barge.",
    'n-shipwreck/plain':"From Deal it is certified, that the ship called the Good Hope of London, Master John Tench, coming from Rochelle with wines and salt, was cast away upon the Goodwin Sands in the great wind of Saturday night. The men of Deal put off to her in the morning, but found nothing but her mast above the water; two ship-boys only came ashore alive upon a hatch, and are cared for in the town.",
    'n-shipwreck/sensational':"From Deal comes a most fearful relation: the Good Hope, a tall ship of London, struck upon the Goodwin Sands on Saturday night, and the watch upon the shore saw the very sea open beneath her, as it were a mouth, and close again over her topmast in less time than a man may say the Lord's Prayer. Two boys came ashore alive, and will tell no more than that they heard the sands sing.",
  };
  COMMISSIONS.forEach(t => (t.texts || []).forEach(x => { const w = NEWS_WORDS[t.id + '/' + x.tier]; if(w) x.news = w; }));

  window.TYPE_HIGH = { BLOCKS, FIGURE, CHARACTERS, COMMISSIONS, BOOKS, STORIES, ECONOMY, PAPER, PICTURES, GAME_POPUPS };
})();
