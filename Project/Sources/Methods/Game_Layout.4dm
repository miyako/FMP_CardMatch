// Game_Layout — switches to the form page for the current difficulty, deals the
// cards face down, and preloads the card pictures.
// Each difficulty has its own form page (page 1=EASY 6 cards, 2=NORMAL 10,
// 3=HARD 18); the geometry is baked into the form by tools/gen_forms.py.
// Runtime OBJECT SET COORDINATES was removed deliberately: calling it during
// On Load corrupted the whole form render on 4D 21.2.
// %attributes = {"invisible": true, "lang": "ja"}
#DECLARE

var $difficultyNo; $cards; $i : Integer
var $choices : 4D.EntitySelection
var $choice : 4D.Entity

$difficultyNo:=Form.difficultyNo
Case of
	: ($difficultyNo=1)
		$cards:=6
	: ($difficultyNo=2)
		$cards:=10
	: ($difficultyNo=3)
		$cards:=18
	Else
		return
End case
Form.cards:=$cards

FORM GOTO PAGE($difficultyNo)
Form.gridCell:=0

// the board: Choice records ordered by sortNo (1..N = slot 1..N)
$choices:=ds.Choice.all().orderBy("sortNo asc")
Form.slotIDs:=New collection
Form.slotMaster:=New collection
Form.slotMatched:=New collection
Form.slotPushed:=New collection

For ($i; 1; $cards)
	$choice:=$choices[$i-1]
	Form.slotIDs.push($choice.ID)
	Form.slotMaster.push($choice.masterNo)
	Form.slotMatched.push(False)
	Form.slotPushed.push(False)
End for

// preload the artwork: the shared back from Resources, the faces from CardMaster
var $backPic : Picture
READ PICTURE FILE(File("/RESOURCES/Images/cardBack.png").platformPath; $backPic)
Form.backPic:=$backPic
Form.facePics:=New collection
var $master : 4D.Entity
For ($i; 1; 9)
	$master:=ds.CardMaster.query("masterNo = :1"; $i).first()
	Form.facePics.push($master.cardPicture)
End for

// reset the round state and deal the cards face down
Form.pushed:=New collection
Form.messageText:=""
Form.elapsedSec:=0
Form.timerText:="0:00"
Form.waitingFlip:=False
For ($i; 1; $cards)
	Form["card"+String($i)]:=Form.backPic
End for

SET TIMER(60)  // one tick per second (ticks = 1/60 s)
