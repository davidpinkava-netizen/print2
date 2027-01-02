/* Put by 2027-01-02, because their cuts are too late for 1647: the History of Witches and Wizards (1720) and the chapbooks of the eighteenth
 * century. Nothing reads this file. To have one back, move its lines into block_jobs.js and run make.js and pictures.py blocks. */
const P = 'plain', S = 'sensational', I = 'inflammatory', v = s => s.split(' / ');
module.exports = [
['pophearthfire', 'Two Gossips by the Fire', 'tobias', 'Ballad', 78, "Two gossips and a fire: one sits and hears, the other stands and tells. The old cut, with the great blaze in the chimney. Every goodwife will swear it's her neighbour.", [
  [P, 0, 'plain', "THE GOSSIPS' MEETING", 'How two neighbours sat down to mend a stocking, and mended the whole parish.', v("Good morrow, gossip, sit you down, / The fire is burning bright; / I have a thing to tell you of / That chanced but yesternight. / They talked until the log was ash, / They talked the candle down, / And ere the cock had crowed for day / They had undone the town.")],
  [S, 7, 'scandal', "WHAT THE BAKER'S WIFE TOLD BY THE FIRE", 'And who it was went over the wall, and whose breeches he left behind him.', v("The baker's wife came in at eight / And would not take a chair: / O gossip, who went o'er the wall, / And left his breeches there? / The one she cried, the other laughed, / The maid she dropped the pan; / And by the morning all Cheapside / Could tell you of the man.")]], {}],
['poppipe', 'A Man and Wife at Their Pipes', 'sly', 'Satire', 90, "Man and wife at the fire, each with a pipe, and smoke enough for a house alight. Tobacco pays more excise than beef does now. There's the jest.", [
  [P, 1, 'plain', 'THE WOMEN ARE ALL TURNED TOBACCONISTS', 'A merry discourse of a man and his wife, who smoked their dinner because they could not buy it.'],
  [S, 9, 'scandal', 'SHE SMOKED AWAY HER HUSBAND’S SHOP', 'First the stock, then the counter, and last the sign from over the door.'],
  [I, 21, 'political', 'THE EXCISE IS IN EVERY PIPE YOU LIGHT', 'Parliament takes its penny of the poor man’s smoke, and warms its hands at his fire.']], {}],
['popbedchamber', 'A Thief at the Chamber Door', 'kit', 'News', 84, "A widow of Holborn kept her money in a tub under the bed, and there's a fellow at the chamber door watching her count it. You can see him and she can't. They'll love that.", [
  [P, 1, 'plain', 'A ROBBERY IN HOLBORN', 'Of the widow who hid her money in a tub, and how it was known where she hid it.'],
  [S, 8, 'scandal', 'HE WATCHED HER COUNT IT', 'Three nights he stood behind the door, and on the fourth he came in.']], {}],
['popflying', 'A Witch Flying over a House', 'thorne', 'Witch pamphlet', 96, "She was seen going over a farmhouse at Stisted, chimney-high, and the cows gave blood next morning. The cut of her in the air, and the house under her. A plain sheet.", [
  [P, 5, 'witchcraft', 'THE INFORMATION OF A FARMER OF STISTED', 'Who saw a woman of his parish pass over his own roof, and has sworn to it.'],
  [S, 13, 'witchcraft', 'SHE WENT OVER THE CHIMNEY AT MIDNIGHT', 'With her hair loose and her arms spread, and the dogs crept under the cart.'],
  [I, 25, 'witchcraft', 'LOOK UP, FOR THEY ARE OVER YOUR HOUSES', 'No bolt will keep them out. Ask who in your street was not in her bed last night.']], { accepts:{ wfbroom:.5 } }],
['popconjurer', 'A Face in the Glass', 'rowe', 'Broadside', 84, "A maid goes to a wise woman to know whom she'll marry, and there's his face in the glass behind her. It is only a bit of sport for the chapmen, so keep it clean.", [
  [P, 1, 'plain', 'THE MAID WHO WOULD SEE HER HUSBAND', 'A pleasant history, showing how she paid sixpence to see him, and would have paid a pound to be rid of him.'],
  [S, 8, 'wonder', 'A FACE SEEN IN A GLASS AT SOUTHWARK', 'The maid cried out that she knew him, and he had been three years drowned.']], {}],
['popbundle', 'The Man with the Great Pompions', 'kit', 'Wonder', 72, "A gardener at Lambeth has grown two pompions the size of cartwheels, and carries them about to show. He'll be at the Bear Garden on Thursday. The cut's the man himself with one on each arm.", [
  [P, 0, 'wonder', 'TWO MONSTROUS POMPIONS GROWN AT LAMBETH', 'The like not seen in England. To be viewed for a penny, and not to be handled.'],
  [S, 6, 'wonder', 'A POMPION THAT CRIED OUT WHEN IT WAS CUT', 'So the gardener’s wife will swear, and none in the house would eat of it.']], {}],
['popbsickbed', 'Women at a Childbed', 'haddon', 'Godly sheet', 108, "For the relief of poor women in childbed: linen, a midwife, a fire. The cut of the good women about the bed. Let it be done plainly, and let nobody be named.", [
  [P, -6, 'pious', 'FOR POOR WOMEN IN CHILDBED', 'What is wanted, who will bring it, and where a charitable person may send a shilling.']], {}],
['popbring', 'A Dance under the Sun', 'tobias', 'Ballad', 84, "Dancers in a ring, two rings of them, and the sun looking down with a fat face. Midsummer as it was. They've forbidden the half of it, so the other half will buy.", [
  [P, 1, 'plain', 'THE MIDSUMMER DANCE', 'As it was kept in our fathers’ time, with the steps. To the tune of Sellenger’s Round.', v("Come lads and lasses, make a ring, / The sun is up and round; / He never saw a merrier thing / Since first he shone on ground. / In and out and round about, / And take her by the hand, / For so our fathers footed it / When mirth was in the land.")],
  [S, 8, 'political', 'THE SUN MAY DANCE AND WE MAY NOT', 'A lamentation for Midsummer, which is put down by order, though nobody has told the sun.', v("They've sent an order to the green / That none shall foot it there; / They've sent no order to the sun, / Who dances in the air. / O master sun, take heed, take heed, / Lest they should look on high, / And fine you forty shillings down / For dancing in the sky.")]], { accepts:{ fairyblock:.6 } }],
['popbwitchbeast', 'Two Witches and Their Beast', 'thorne', 'Witch pamphlet', 102, "Two of them in their tall hats, hand in hand, and the beast they keep between them on a chain. Striped like nothing in Noah's ark. From Suffolk, this one.", [
  [P, 5, 'witchcraft', 'THE TWO WITCHES OF FRAMLINGHAM', 'Their examination before the justices, and what was said of the thing in the barn.'],
  [S, 13, 'witchcraft', 'THEY KEPT IT ON A CHAIN', 'It was neither dog nor cat nor wolf, and it knew both of them by their names.'],
  [I, 25, 'witchcraft', 'WHO FEEDS THE BEASTS WHEN THE WITCH IS HANGED?', 'They are loose in Suffolk now, and they will look for new mistresses. Watch who buys more milk than she needs.']], { accepts:{ witchdevil:.5 } }],
['popbcircle', 'A Conjurer in His Circle', 'sly', 'Pamphlet', 120, "The old doctor in his circle with his book and his staff, and the other gentleman come up through the floor to see what he wants. They all know whose history it is. They all buy it again.", [
  [P, 4, 'wonder', 'THE HISTORY OF THE DAMNABLE DOCTOR', 'How he drew the circle, what he called, and what the bargain was.'],
  [S, 13, 'wonder', 'HE CALLED IT AND IT CAME', 'In a house near Lambeth Marsh, this very month, and the boards are burnt to be seen.'],
  [I, 24, 'political', 'THERE ARE CONJURERS IN THE COUNCIL', 'Ask by what art they have prospered, and who stood outside the circle and gave them their orders.']], { paper:3, accepts:{ alcdee:.6 } }],
['popbcunning', 'The Reaper and the Little Riders', 'kit', 'Wonder', 90, "A reaper in Herefordshire lent his sickle to a little old woman, and all her folk came out of the corn to thank him, riding on a dog. Owls and ravens too. I don't make them up, I only carry them.", [
  [P, 1, 'wonder', 'THE REAPER AND THE LITTLE PEOPLE', 'How he lent them his sickle at noon, and had it back at night as sharp as a razor.'],
  [S, 8, 'wonder', 'THREE OF THEM RODE UPON ONE DOG', 'They offered him bread, and he had the wit not to eat it. His brother ate.']], { accepts:{ fairyblock:.6, popbring:.5 } }],
['popbstars', 'An Astrologer and the Stars', 'rowe', 'Almanac', 102, "Mr Lilly's figure for the year, or one as good as his. The astrologer at his window with the globe by him, and the stars out. People don't believe it, and they won't sow a bean without it.", [
  [P, 2, 'plain', 'A PROGNOSTICATION FOR THE YEAR', 'With the eclipses, the good days and the evil, and when to let blood or cut timber.'],
  [S, 10, 'wonder', 'THE STARS ARE AGAINST US', 'Saturn and Mars meet in the Bull in the spring, and the like was last seen in the year of the great plague.'],
  [I, 23, 'political', 'A CROWN SHALL FALL BEFORE THE YEAR IS OUT', 'The figure is drawn and there is no mistaking it. Let those who have wronged the people count their days.']], { accepts:{ sun:.7, comet:.6 } }],
['popbupside', 'The Sun and Moon Fallen into the Sea', 'sly', 'Satire', 96, "The sun and the moon in the sea, and the stars with them, and the town standing dry up top. No politics, only the heavens fallen down. Let them make of it what they like.", [
  [P, 2, 'wonder', 'THE SKY IS FALLEN INTO THE SEA', 'A jest of a traveller, who rowed home by sunlight with the sun beneath his boat.'],
  [S, 11, 'wonder', 'THE SUN SEEN UNDER THE WATER AT DOVER', 'Three fishermen let down their nets and drew them up scorched.'],
  [I, 23, 'political', 'THEY HAVE PULLED DOWN THE SUN HIMSELF', 'First the bishops, then the King, and now who shall give us any light to see by?']], { accepts:{ popupsidedown:.7, sun:.5 } }],
['popforge', 'The Devil at the Forge', 'tobias', 'Ballad', 84, "A smith's wife at the anvil with the Devil working opposite, and she's the better hand. He came for her soul and she kept him at the bellows a twelvemonth. They always cheer at the end.", [
  [P, 2, 'plain', "THE SMITH'S WIFE AND THE DEVIL", 'How he came to fetch her, and was set to work. To the tune of Old Sir Simon the King.', v("The Devil came into the forge: / Good wife, I've come for thee. / Good sir, she said, take up that sledge / And strike along with me. / She worked him up, she worked him down, / She worked him night and noon; / And never was a devil yet / So glad to see the moon.")],
  [S, 9, 'wonder', 'THE DEVIL SHOD A HORSE AT DEPTFORD', 'The shoe is nailed up in the porch, and no man can hold it in his hand.', v("The horse was black, the night was black, / The smith was in his bed; / His wife she held the lantern up / And saw the horns on's head. / He drove the nails, he dropped the shoe, / He left upon the wind; / And they that lift the shoe today / Leave skin of theirs behind.")]], {}],
['poppitchfork', 'The Devil Forks the Gossips', 'crane', 'Godly sheet', 84, "He has his fork, and the fire is lit, and there are three women who would be talking in sermon time. I have three such in my own church. They will see it there on Sunday.", [
  [P, -2, 'pious', 'A WARNING TO IDLE TONGUES', 'For every idle word that men shall speak, they shall give account; and women also.'],
  [S, 9, 'pious', 'THREE WHO WHISPERED IN THE SERMON', 'The one fell sick, the second dumb, and the third has seen what waits for them.']], {}],
['popchurchdragon', 'The Fiend in the Church', 'kit', 'Wonder', 114, "He came into a church in Devon in the middle of the sermon, through the roof, and perched up above the door with his wings out. The people are all running. You'll have to cut a good deal of black.", [
  [P, 3, 'wonder', 'A GREAT TERROR AT A CHURCH IN DEVON', 'Of the storm that broke upon the people at prayer, and the shape that was seen in it.'],
  [S, 12, 'wonder', 'THE DEVIL CAME TO CHURCH ON SUNDAY', 'He sat above the door till the psalm was done, and there is a beam burnt where he sat.'],
  [I, 23, 'political', 'HE KNOWS HIS OWN HOUSE WHEN HE SEES IT', 'They took out the altar, the glass and the prayer book. Who did they think would come in?']], { due:5 }],
['pophalldragon', 'The Black Beast in the Hall', 'kit', 'Wonder', 96, "A black beast ran through the hall at Lyme with its tail on fire, and the company climbed up the walls. It put out the fire with one look. There's a cut. There is always a cut, if you know who to ask.", [
  [P, 2, 'wonder', 'A STRANGE BEAST SEEN AT SUPPER', 'In a gentleman’s hall in Dorset, by eleven persons of good credit, two of them sober.'],
  [S, 10, 'wonder', 'IT RAN THROUGH THE HALL BURNING', 'It went in at the one door and out at the other, and the other was shut.']], { accepts:{ popchurchdragon:.6 } }],
['popstormship', 'A Ship in a Storm', 'rowe', 'News', 90, "The ships lost on the Goodwins in the great wind. Wives come to my stall and ask for the names, so print the names. The cut's the sea as it was, black, and the boat going over.", [
  [P, 0, 'plain', 'SHIPS LOST IN THE GREAT WIND', 'With the names of the masters, so far as they are known, and the ports they sailed from.'],
  [S, 7, 'wonder', 'THE SEA GAVE BACK ONE OF THEM', 'He came ashore at Deal on a hatch, and he will not say who it was that held him up.']], { accepts:{ popseadevil:.6 } }],
['popseadevil', 'The Devil upon the Sea', 'kit', 'Wonder', 96, "The Devil standing on the sea like a man in a field, and a sailor in the water swimming to him by mistake. The ship stands off. The crew of the Hopewell will swear to it for a pint, and have.", [
  [P, 3, 'wonder', 'WHAT THE CREW OF THE HOPEWELL SAW', 'Ten leagues off the Lizard, upon a calm day, and set down by the master.'],
  [S, 11, 'wonder', 'HE SWAM TO THE WRONG ONE', 'There was a hand held out to him in the water, and he took it, and it was not the boat.']], { accepts:{ popstormship:.6, whale:.4 } }],
['poproom', 'Something at the Door', 'thorne', 'Relation', 90, "A maid in service at Braintree, marking up her wall, and something with horns looking in at the door behind her. She never saw it, she says. She says so a great deal. That cut, with the chequered floor.", [
  [P, 4, 'witchcraft', 'THE CONFESSION OF A MAID OF BRAINTREE', 'What she drew upon the wall, and what she says she did not see behind her.'],
  [S, 12, 'witchcraft', 'IT STOOD AT THE DOOR AND WATCHED HER', 'Every night for a month, and the door was barred, and the master kept the key.'],
  [I, 23, 'witchcraft', 'LOOK TO YOUR SERVANTS', 'They are young, they are idle and they are alone with him. Search the walls behind their beds.']], { accepts:{ witchdevil:.5 } }],
['popchurch', 'A Minister and His People', 'clerk', 'Proclamation', 78, "The Directory, for the ordering of worship now the old prayer book is put away. The minister up in his pulpit and the people under him, attending. All of them, attending.", [
  [P, -7, 'pious', 'FOR THE ORDER OF PUBLICK WORSHIP', 'What is to be read, what is to be sung, and what is no more to be used in any church.'],
  [S, 8, 'zealous', 'BRING OUT YOUR PRAYER BOOKS', 'Five pounds for the first found, ten for the second, and for the third a year in gaol.']], { paper:3 }],
];
