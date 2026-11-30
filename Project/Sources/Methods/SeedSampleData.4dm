// SeedSampleData — fills Memory and CardMaster once from the extracted artwork.
// The card faces ship as /RESOURCES/Images/card1.png … card9.png (reassembled
// from the container data of fm/絵合わせ.fmp12 — see docs/EXTRACTION.md).
#DECLARE($params : Object)

var $i : Integer
var $memory : 4D.Entity
var $master : 4D.Entity
var $status : Object
var $file : 4D.File
var $pic : Picture
var $easy; $normal; $hard : Collection

$easy:=New collection(1; 2; 4)
$normal:=New collection(1; 2; 5; 6; 7)
$hard:=New collection(1; 2; 3; 4; 5; 6; 7; 8; 9)

For ($i; 1; 3)
	$memory:=ds.Memory.new()
	$memory.difficultyNo:=$i
	Case of
		: ($i=1)
			$memory.nameText:="EASY"
			$memory.pairCount:=3
		: ($i=2)
			$memory.nameText:="NORMAL"
			$memory.pairCount:=5
		: ($i=3)
			$memory.nameText:="HARD"
			$memory.pairCount:=9
	End case
	$memory.elapsedText:="0:00"
	$memory.startTime:=""
	$memory.bestSec:=0
	$memory.playCount:=0
	$memory.gameLog:=""
	$status:=$memory.save()
	If ($status.success)
		// record the seed in the log, mirroring the original Log field
		$memory.gameLog:=String(Current date)+" seeded"
		$memory.save()
	End if
End for

For ($i; 1; 9)
	$master:=ds.CardMaster.new()
	$master.masterNo:=$i
	$file:=File("/RESOURCES/Images/card"+String($i)+".png")
	If ($file.exists)
		READ PICTURE FILE($file.platformPath; $pic)
		$master.cardPicture:=$pic
	End if
	$master.flgEasy:=$easy.indexOf($i)>=0
	$master.flgNormal:=$normal.indexOf($i)>=0
	$master.flgHard:=$hard.indexOf($i)>=0
	$status:=$master.save()
	If (Not($status.success))
		ALERT("CardMaster seed failed: "+$status.statusText)
	End if
End for
