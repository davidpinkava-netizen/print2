class_name Talk
## What each customer says when the sheet is handed over. liked, disliked and fair are about the text chosen; pale and spoiled about the print.

const SAID := {
	"tobias": {liked = "That’ll stop them in the street. I’ll have it sung by supper.", fair = "It’ll sell. I’d have liked it hotter.", disliked = "Too tame. Who’d stop for that?", pale = "It’s a bit faint. I’ll sing louder.", spoiled = "I can’t sell that. I can’t even read it."},
	"crouch": {liked = "Good. Let London lie awake over it.", fair = "Sober enough for a sermon. The witchfinder wanted fire.", disliked = "The witchfinder will not be pleased.", pale = "Pale work for black deeds. It will have to do.", spoiled = "Is this the Devil’s hand, or only yours?"},
	"kral": {liked = "Exact! In Prague they would have paid you in gold.", fair = "The matter is there. The mystery is not.", disliked = "You shout. The Art is not for shouting.", pale = "Weak, like a first distillation. But one sees it.", spoiled = "This has gone to ash in the furnace."},
	"rowe": {liked = "Clean, sober work. Thank you.", fair = "It will do nicely for the shop.", disliked = "I asked for a decent sheet, not a scandal.", pale = "The ink is thin. My husband would have sent it back.", spoiled = "I cannot put that in my window."},
	"clerk": {liked = "In good order.", fair = "It is as the House commanded.", disliked = "The House did not order this tone.", pale = "Faint. The parishes will have to stand close.", spoiled = "Parliament cannot be seen with this."},
	"kit": {liked = "Ha! I’ll be shouting that all the way to the Exchange.", fair = "News is news. Give it here, I’m late.", disliked = "Slow stuff. I’ll cry it fast.", pale = "Bit grey. Who reads? I’ll cry it.", spoiled = "That’s not news, that’s a stain."},
	"sly": {liked = "Oh, that’s wicked. They’ll fight for it.", fair = "It’ll shift, from the right corner.", disliked = "Honest stuff. What am I to do with that?", pale = "In a dark alley nobody will know.", spoiled = "Even I can’t sell that."},
	"thorne": {liked = "Just so. As they are seen, as they are seen.", fair = "Fair. I had hoped to be frightened.", disliked = "Is that all? In Essex we tell it better.", pale = "Rather faint. I paid for black.", spoiled = "I shall not carry that home to Essex."},
	"crane": {liked = "Plain and good. I shall give them out on Sunday.", fair = "There is some heat in it. There is some truth too.", disliked = "This is not how I would lead souls.", pale = "A quiet print. The words will carry it.", spoiled = "We are all of us flawed. But this, less so, please."},
	"hobbes": {liked = "That will march. The regiment shall have it by noon.", fair = "It holds the line. I have seen it charge.", disliked = "You have sent out the baggage and left the horse behind.", pale = "Thin, like our rations. But it can be read.", spoiled = "I have seen better things pulled out of a ditch at Naseby."},
	"pye": {liked = "Splendid! It cures the eye merely to look on it.", fair = "It will do for Smithfield. I shall shout the rest.", disliked = "Too modest, sir. Modesty never sold a bottle.", pale = "A weak dose of ink. I know the practice.", spoiled = "Even I could not call that a remedy."},
	"fenner": {liked = "Very proper. The Company shall know who paid for it.", fair = "It will pass. I trust the giver’s name is large enough.", disliked = "The Court of Assistants will ask me what I meant by this.", pale = "I paid good silver for grey letters.", spoiled = "That cannot hang in Grocers’ Hall."},
	"ashby": {liked = "Plain sense, plainly set. It may save somebody’s neck.", fair = "It is truer than most of what is sold in the Churchyard.", disliked = "You have put a scream where I put an argument.", pale = "Faint, as reason generally is. But legible.", spoiled = "Not even a witch could read that."},
	"haddon": {liked = "Fairly printed. My maids shall read it every morning.", fair = "It will serve.", disliked = "I will not have such words in my house.", pale = "I paid for good black ink.", spoiled = "Take it away."},
}

static func verdict(p: Dictionary, who: String, tier: String, quality: String) -> String:
	var s: Dictionary = SAID[who]
	if quality == "spoiled": return s.spoiled
	var text: String = s.liked if tier in p.likes else (s.disliked if tier in p.dislikes else s.fair)
	return text + (" " + s.pale if quality == "pale" else "")

## The first job: the apprentice talks you through it, a step at a time.
const LESSON := {
	order = "People leave their orders with us, and we print what we have hands for. Today there’s only this, from Tobias Ward, who sells ballads in the street. Click it to take it.",
	words = "First the words. Three songs for the one picture, each hotter than the last. Every customer has a taste, and this one likes it hot.",
	page = "Now the page. Try the picture in a different place and watch the sheet change.",
	round = "Last, what goes round it: a border, or nothing at all.",
	set = "That’s a sheet. Change anything you like. When you’re happy, we cut the block.",
	cut = "The picture’s drawn on the wood back to front, so that it prints the right way. Click mark 1, then the others in order.",
	cut1 = "See? The waste goes and the lines stay standing. It’s the lines that take the ink. Now mark 2.",
	kept = "Cut once, and it’s ours to keep. If anybody wants the lovers again, the block comes down off the shelf.",
	ink = "Now the press. You give the word three times: ink it, pull it, hang it up.",
	pull = "Now the pull. Two of them, really: the press only covers half the sheet at a time.",
	read = "Clean! They won’t all be, and it’s luck, nothing you did. Of a hundred sheets, 80 come out clean, 17 pale and 3 spoiled.",
	hung = "He’s paid, and every sheet uses a ream and a pot. The rent is 24s, every Saturday night. Hot words pay best, but they set the town talking, and Mr Hale the constable listens. That’s the meter at the top.",
}

## The first words of the morning, after a night of one kind or another.
const MORNING := {
	none = "You slept, and dreamt of nothing.",
	quiet = "You dreamt of a lane, and of somebody standing in it.",
	home = "You wake with your heart going. You reached the door.",
	caught = "You wake shouting. The apprentice heard it downstairs."}

## The first morning.
const INTRO := [["London, 1647", "poplondon", "The sun rises on London, in the year 1647. The war is won and the King is beaten, a prisoner of the Army, while Parliament and the soldiers quarrel over what is to be done with him. Preachers and prophets shout at every corner, bread costs more each week, and every tavern argues religion and liberty. Parliament’s licensers watch the presses, and the whole town wants something to read: news, ballads and wonders, the stranger the better…"],
	["Fleet Street", "popprintoffice", "The shutters come down on your little printing house in Fleet Street. You have ten shillings in the purse, four reams of paper, three pots of ink, and a stack of boxwood for cutting. The rent is 24s, due every Saturday night. Keep the press busy for six weeks, keep the rent paid, and keep out of the magistrate’s way."]]

## What is to be thought of a sheet, once it is out.
static func thesis(t: Dictionary, is_book: bool, taken: bool, seen := "", untrue := false) -> String:
	if taken: return "The ink is hardly dry before the talk reaches the magistrate. There is a knock at the door that is not a customer."
	if seen != "": return "The same body served %s for someone else entirely. Knock out a plug, knock in another, and the woodcut tells a new story." % seen
	if untrue: return "Nobody buying it will know the picture was cut for another sheet. That is how a stock picture becomes the picture."
	if t.tier == "inflammatory": return "It will sell by the hundred, and every copy is a voice in the street. Some of them will say your name."
	if t.tier == "sensational": return "Stranger than the truth, and better paid. The town reads it, believes half, and repeats all of it."
	if is_book: return "A sheet is read and thrown away by Sunday. A book sits on a stall in Paul’s Churchyard for years, with your name in the imprint."
	if t.heat < 0: return "A sober sheet for sober people. It pays little, and it makes the town a little quieter."
	return "Plain work, plainly done. Most of a printer’s year was this."

const TAKEN := {warrant = "The warrant runs out, and Mr Hale serves it at first light. The press is broken up, the type carried off, and you are taken to the Gatehouse prison.",
	raid = "They find Amos Tench’s forme in your cellar, still wet. It was not your own sheets that undid you, but the forme you let in at night. The press is broken up, and you are taken to the Gatehouse prison.",
	meter = "Mr Hale does not wait for a warrant to run. The press is broken up, the type carried off, and you are taken to the Gatehouse prison."}
## How a game ends: heading, words, picture.
const END := {
	arrested = ["Arrested", "", "poppillory"],
	bailiffs = ["The bailiffs", "Saturday night, and you owe Old Mother Gilby more than she will bear. Her bailiffs carry the type cases out by lamplight. The shop is done.", "popwagon"],
	season = ["The books closed", "Six weeks at the press. You are free, and the shop is still yours.", "popcounting"]}
