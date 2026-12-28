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
	"haddon": {liked = "Fairly printed. My maids shall read it every morning.", fair = "It will serve.", disliked = "I will not have such words in my house.", pale = "I paid for good black ink.", spoiled = "Take it away."},
}

static func verdict(p: Dictionary, who: String, tier: String, quality: String) -> String:
	var s: Dictionary = SAID[who]
	if quality == "spoiled": return s.spoiled
	var text: String = s.liked if tier in p.likes else (s.disliked if tier in p.dislikes else s.fair)
	return text + (" " + s.pale if quality == "pale" else "")

## The first job: the apprentice talks you through it, a step at a time.
const LESSON := {
	order = "People leave their orders with us, and you pick one a day. Today there’s only this, from Tobias Ward, who sells ballads in the street. Click it to take it.",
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

## What Mr Hale comes to say as the talk rises.
const HALE := ["",
	"News of your sheets is getting about. People ask at the stalls who printed them.",
	"Officers of the law are asking questions, and Mr Hale has been seen at the stalls in Paul’s Churchyard. From now on he can trace your inflammatory sheets, and fine you 3s for each.",
	""]
## How a game ends.
const END := {
	arrested = ["Arrested", "Mr Hale serves the warrant at first light. The forme is broken up, and you are to stand in the pillory at Charing Cross."],
	bailiffs = ["The bailiffs", "The rent has gone unpaid twice. The bailiffs take the press, the type, and every block on the shelf."],
	season = ["Four weeks out", "The rent is paid, the press is yours, and London still wants news."]}
