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
    gilby:  { name:'Old Mother Gilby', trade:'moneylender',
      sketch:'Lends to anyone. Collects from everyone.' }
  };

  /* ---------------- commission templates ----------------
   * from:     the CHARACTERS id who brings it
   * wants / accepts: the picture (see BLOCKS). Stand-ins pay a share.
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
      wants:'devil', accepts:{'*':0.8}, pay:36, paper:1, ink:1, due:2, weight:3, first:true,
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
      line:'A short catechism for the parish children. A preacher for the title, if you have one.',
      wants:'preacher', accepts:{ arms:0.6 }, pay:48, paper:1, ink:1, due:4, weight:2,
      texts:[
        { tier:'plain', headline:'A SHORT CATECHISME', gist:'The principles of religion, by question and answer, for the young.', mult:1, heat:-6, tone:'pious' },
        { tier:'sensational', headline:'A CATECHISME FOR THE LAST DAYES', gist:'For the end of the world is near, and children must be ready.', mult:1.3, heat:4, tone:'zealous' },
        { tier:'inflammatory', headline:'AGAINST THE BISHOPS', gist:'That every bishop is a limb of Antichrist, and to be cut off.', mult:2.4, heat:16, tone:'zealous' }
      ] },

    { id:'sermon', from:'crane', kind:'Sermon',
      line:'My sermon from Sunday, for my people. The preacher in his pulpit at the head.',
      wants:'preacher', accepts:{ arms:0.6 }, pay:48, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A SERMON OF CHARITY', gist:'Preached at St Antholin\'s: that we should bear one another\'s burdens.', mult:1, heat:-8, tone:'pious' },
        { tier:'sensational', headline:'A SERMON OF JUDGEMENT', gist:'That God\'s wrath is near, and London ripe for it.', mult:1.4, heat:8, tone:'zealous' },
        { tier:'inflammatory', headline:'DOWN WITH IDOLS', gist:'A call to cleanse every church of its popish windows and rails, by any hand.', mult:2.7, heat:20, tone:'zealous' }
      ] },

    { id:'warning', from:'crane', kind:'Godly ballad',
      line:'A warning to sing at the market cross. Any picture will do, so long as it\'s grave.',
      wants:'preacher', accepts:{'*':0.8}, pay:30, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A GODLY WARNING', gist:'To all young men, against drunkenness and swearing.', mult:1, heat:-4, tone:'pious' },
        { tier:'sensational', headline:'GODS JUDGEMENT ON A SWEARER', gist:'Struck dead in Smithfield with an oath in his mouth.', mult:1.5, heat:8, tone:'wonder' },
        { tier:'inflammatory', headline:'A WARNING AGAINST PAPISTS', gist:'Know your neighbours: the Papists among you mean to fire the City.', mult:2.8, heat:22, tone:'zealous' }
      ] },

    { id:'essex-witches', from:'thorne', kind:'Witch pamphlet',
      line:'An account of the women examined at Manningtree. They\'ll want to see her, and her imps — or the Devil she served, at a pinch.',
      wants:'witch', accepts:{ devil:0.8 }, pay:96, paper:2, ink:1, due:3, weight:1,
      texts:[
        { tier:'plain', headline:'A RELATION FROM ESSEX', gist:'Of certain women examined at Manningtree, and what was said.', mult:1, heat:8, tone:'witchcraft' },
        { tier:'sensational', headline:'ESSEX WITCHES', gist:'Their imps and familiars named, and how they suckled them.', mult:1.5, heat:18, tone:'witchcraft' },
        { tier:'inflammatory', headline:'WITCHES IN EVERY PARISH', gist:'The same craft is in Kent and London. Search your neighbours.', mult:2.9, heat:30, tone:'witchcraft' }
      ] },

    { id:'witch-condemned', from:'thorne', kind:'Witch pamphlet',
      line:'A witch condemned at the last assizes. Something to fright them on the cover.',
      wants:'witch', accepts:{ devil:0.8 }, pay:84, paper:1, ink:1, due:4, weight:1,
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
      wants:'comet', accepts:{ sun:0.7, devil:0.5 }, pay:60, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A COMET SEEN', gist:'Over Southwark on Tuesday, with its tail to the east.', mult:1, heat:2, tone:'wonder' },
        { tier:'sensational', headline:'A BLAZING STARRE', gist:'A sign of war and plague, as the learned all agree.', mult:1.5, heat:10, tone:'wonder' },
        { tier:'inflammatory', headline:'THE SKY BLEEDS FOR THE KING', gist:'Heaven itself cries out against his gaolers.', mult:2.9, heat:24, tone:'political' }
      ] },

    { id:'murder', from:'kit', kind:'News',
      line:'A murder in Southwark — the whole street\'s talking. Any picture, so it sells.',
      wants:'lovers', accepts:{'*':0.85}, pay:42, paper:1, ink:1, due:2, weight:2,
      texts:[
        { tier:'plain', headline:'A MURDER IN SOUTHWARKE', gist:'Of a quarrel at the Bear, and a man killed, and the coroner\'s finding.', mult:1, heat:2, tone:'plain' },
        { tier:'sensational', headline:'BLOODY NEWES FROM SOUTHWARKE', gist:'His throat cut ear to ear, and the blood would not wash from the floor.', mult:1.6, heat:9, tone:'scandal' },
        { tier:'inflammatory', headline:'MURDERED BY THE SOLDIERY', gist:'The army\'s men did it, and Parliament will hang no one for it.', mult:2.9, heat:24, tone:'political' }
      ] },
    // shady customers: only once your name is bad enough
    { id:'popish-plot', from:'sly', kind:'Pamphlet',
      line:'A plot. Papists. Powder under the Exchange. You know the sort. By tomorrow.',
      wants:'devil', accepts:{ preacher:0.7, comet:0.6 }, pay:48, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'plain', headline:'A DISCOVERY', gist:'Of certain suspicious persons lodging near the Exchange.', mult:1, heat:4, tone:'political' },
        { tier:'sensational', headline:'THE POPISH PLOT DISCOVERED', gist:'Barrels of powder found, and a Jesuit fled over the roofs.', mult:1.7, heat:14, tone:'zealous' },
        { tier:'inflammatory', headline:'ROME IN WESTMINSTER', gist:'The plot reaches into Parliament itself. Arm yourselves.', mult:3.2, heat:26, tone:'political' }
      ] },
    { id:'sly-witches', from:'sly', kind:'Witch pamphlet',
      line:'Witches. Any witches. Kent, Suffolk, I don\'t care where — so long as there\'s a hanging in it.',
      wants:'witch', accepts:{ devil:0.85 }, pay:54, paper:1, ink:1, due:3, weight:2,
      texts:[
        { tier:'sensational', headline:'MORE WITCHES TAKEN', gist:'Twelve women of Kent examined, and their marks found.', mult:1.6, heat:18, tone:'witchcraft' },
        { tier:'inflammatory', headline:'BURN THEM ALL', gist:'The magistrates are too slow. Good men must do it themselves.', mult:3.2, heat:32, tone:'witchcraft' }
      ] },
    { id:'grandees', from:'hobbes', kind:'Broadside',
      line:'The army\'s case, in plain words, with the arms of the Commonwealth at the head. Before the muster.',
      wants:'arms', accepts:{}, pay:60, paper:1, ink:1, due:3, weight:2,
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
    startShelf: ['devil'],
    startStock: { paper:4, ink:3 },
    offersPerDay: 3,          // new commissions at the counter each morning
    cutCost: 24,              // 2s of boxwood for a new block (cut at your own bench)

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

  window.TYPE_HIGH = { BLOCKS, CHARACTERS, COMMISSIONS, ECONOMY, PAPER };
})();
