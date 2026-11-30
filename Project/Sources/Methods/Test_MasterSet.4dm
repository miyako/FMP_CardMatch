// Test_MasterSet — comma list of the CardMaster masterNo values flagged for a
// difficulty (mirrors the original flg_easy/flg_normal/flg_hard check boxes).
// %attributes = {"invisible": true, "lang": "ja"}
#DECLARE($difficultyNo : Integer) -> $result : Text

var $masters : 4D.EntitySelection
var $master : 4D.Entity
var $flag : Text

Case of
	: ($difficultyNo=1)
		$flag:="flgEasy"
	: ($difficultyNo=2)
		$flag:="flgNormal"
	: ($difficultyNo=3)
		$flag:="flgHard"
End case

$masters:=ds.CardMaster.query($flag+" = :1"; True).orderBy("masterNo asc")
var $parts : Collection
$parts:=New collection
For each ($master; $masters)
	$parts.push(String($master.masterNo))
End for each
$result:=$parts.join(",")
