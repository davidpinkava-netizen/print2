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
    { id:'n-dragon', from:'tobias', kind:'Ballad', once:true, minWeek:3,   // the dragon waits for the later weeks (the designer, 2026-12-27)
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
      // stock: the paper's make, fine or coarse; the delivered sheet shows it (PAPERLOOK).
      { name:'Lampe-Blacke upon Creame paper', inkName:'Lampe-Blacke', paperName:'Creame', stock:'fine', ink:'#33302c', paper:'#f0ebe1' },
      { name:'Cochineal Redde upon Vinegar Buff paper', inkName:'Cochineal Redde', paperName:'Vinegar Buff', stock:'coarse', ink:'#9a1020', paper:'#b5a572' },
      { name:'Burnt Umbre upon Suspicious Verditer paper', inkName:'Burnt Umbre', paperName:'Suspicious Verditer', stock:'coarse', ink:'#4f3917', paper:'#7cb0bc' },
      { name:'Acidick Archil upon Purest Sap Greene paper', inkName:'Acidick Archil', paperName:'Purest Sap Greene', stock:'fine', ink:'#352f54', paper:'#8bd389' },
      { name:'Grave Woad upon a Most Curiose Oranj paper', inkName:'Grave Woad', paperName:'a Most Curiose Oranj', stock:'fine', ink:'#424159', paper:'#f4c38a' },
      { name:'Deepe Blewe upon Pewter Gray paper', inkName:'Deepe Blewe', paperName:'Pewter Gray', stock:'coarse', ink:'#2015ff', paper:'#cdc4c4' }
    ],
    /* Cuts wear out: every sheet printed wears the woodcuts on it (figure, head, symbols, creatures, decorations,
     * backgrounds, emblem blocks; not the borders, which are cast metal). At `wearing` runs the box warns you; at `worn`
     * the piece prints broken and the sheet sells `cut` less for each worn piece. Recut it (at your bench, or ordered
     * from Hans Brandt at its price) and it is fresh again. */
    wear: { wearing:6, worn:8, cut:0.04 },
    /* Early-week balance (2026-12-27): in the first `weeks`, a job your box can already show comes `covered` times as often
     * (the honest first week paid about the rent and no more, and two jobs in three asked for what you didn't have); and
     * Hans Brandt cuts a new customer's first order at brandtFirstOrder of his price. */
    early: { weeks:1, covered:3 },
    brandtFirstOrder: 0.5,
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
        note:'The press pulls sweeter, and an iron screw can\'t split.' },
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
    mishap: { chance:0, retired:true, quality:'blotted' },   // the slipped frisket: retired by the designer, 2026-12-27 (was chance 0.05)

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

  /* PAPERLOOK: the real sources of the delivered sheet (tools/paper/make_paperlook.py). fine: a blank leaf of Philaster (1634),
   * Boston Public Library; coarse: the endpaper of A Necessary Warning (1643), Princeton; both on archive.org. thumb: Francis
   * Galton's right forefinger, Finger Prints (1892), Wellcome Collection L0032696 (CC BY). Greyscale: white is clean paper. */
  const PAPERLOOK = {"fine": "data:image/jpeg;base64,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", "coarse": "data:image/jpeg;base64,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", "thumb": "data:image/png;base64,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"};
  /* /PAPERLOOK */
  window.TYPE_HIGH = { BLOCKS, FIGURE, CHARACTERS, COMMISSIONS, BOOKS, STORIES, ECONOMY, PAPER, PICTURES, GAME_POPUPS, PAPERLOOK };
})();
