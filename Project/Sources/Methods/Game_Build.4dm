// Game_Build — (re)builds the Choice board for a difficulty: one record per
// card, masterNo drawn in random order, sortNo = the shuffled board position.
// Split from Game_Start so headless tests can exercise the logic without a
// window.
// %attributes = {"invisible": true, "lang": "ja"}
#DECLARE($difficultyNo : Integer) -> $status : Object

var $memory : 4D.Entity
var $masters : 4D.EntitySelection
var $flag : Text
var $numbers : Collection
var $i; $k; $temp : Integer
var $choice : 4D.Entity

$status:=New object("success"; False)

$memory:=ds.Memory.query("difficultyNo = :1"; $difficultyNo).first()
If ($memory=Null)
	$status.errors:=["unknown difficultyNo"]
	return $status
End if

Case of
	: ($difficultyNo=1)
		$flag:="flgEasy"
	: ($difficultyNo=2)
		$flag:="flgNormal"
	: ($difficultyNo=3)
		$flag:="flgHard"
	Else
		$status.errors:=["unknown difficultyNo"]
		return $status
End case

$masters:=ds.CardMaster.query($flag+" = :1"; True).orderBy("masterNo asc")

// fresh board: drop the previous Choice records
ds.Choice.all().drop()

// Fisher-Yates shuffle: deal the positions 1..N in random order
$numbers:=New collection
For ($i; 1; $masters.length*2)
	$numbers.push($i)
End for
$i:=$numbers.length
While ($i>1)
	$k:=Mod(Random; $i)  // 0-based index into the remaining tail (Random: 0..32767)
	$temp:=$numbers[$i-1]
	$numbers[$i-1]:=$numbers[$k]
	$numbers[$k]:=$temp
	$i-=1
End while

For ($i; 0; $masters.length-1)
	For ($k; 1; 2)
		$choice:=ds.Choice.new()
		$choice.masterNo:=$masters[$i].masterNo
		$choice.sortNo:=$numbers.shift()
		$choice.isMatched:=False
		$choice.isPushed:=False
		$choice.save()
	End for
End for

$memory.playCount:=$memory.playCount+1
$memory.save()

$status.success:=True
$status.pairs:=$masters.length
