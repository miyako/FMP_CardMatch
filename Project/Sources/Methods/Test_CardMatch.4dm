// Test_CardMatch — headless smoke test (tool4d).
// Seeds the data on a scratch data file, then checks the board logic:
// difficulty → card set, Choice build, shuffle integrity, timer format.
// Helpers live in Test_MasterSet / Test_IsPermutation / Test_CountPairs.
// %attributes = {"invisible": true, "lang": "ja"}
#DECLARE($params : Object) -> $report : Text

var $failures : Integer
var $lines : Collection
var $status : Object

$lines:=New collection

SeedIfNeeded()

If (ds.Memory.all().length=3)
	$lines.push("ok   seed: 3 Memory rows")
Else
	$failures+=1
	$lines.push("FAIL seed: 3 Memory rows")
End if

If (ds.CardMaster.all().length=9)
	$lines.push("ok   seed: 9 CardMaster rows")
Else
	$failures+=1
	$lines.push("FAIL seed: 9 CardMaster rows")
End if

If (Test_MasterSet(1)="1,2,4")
	$lines.push("ok   EASY set = {1,2,4}")
Else
	$failures+=1
	$lines.push("FAIL EASY set: "+Test_MasterSet(1))
End if

If (Test_MasterSet(2)="1,2,5,6,7")
	$lines.push("ok   NORMAL set = {1,2,5,6,7}")
Else
	$failures+=1
	$lines.push("FAIL NORMAL set: "+Test_MasterSet(2))
End if

If (Test_MasterSet(3)="1,2,3,4,5,6,7,8,9")
	$lines.push("ok   HARD set = {1..9}")
Else
	$failures+=1
	$lines.push("FAIL HARD set: "+Test_MasterSet(3))
End if

$status:=Game_Build(3)
If ($status.success)
	$lines.push("ok   Game_Build(3) succeeds")
Else
	$failures+=1
	$lines.push("FAIL Game_Build(3): "+JSON Stringify($status))
End if

If (ds.Choice.all().length=18)
	$lines.push("ok   HARD board: 18 Choice rows")
Else
	$failures+=1
	$lines.push("FAIL HARD board rows: "+String(ds.Choice.all().length))
End if

If (Test_IsPermutation(18))
	$lines.push("ok   HARD board: sortNo is a permutation of 1..18")
Else
	$failures+=1
	$lines.push("FAIL HARD board: sortNo is not a permutation")
End if

If (Test_CountPairs()=9)
	$lines.push("ok   HARD board: 9 masterNo pairs")
Else
	$failures+=1
	$lines.push("FAIL HARD board pairs: "+String(Test_CountPairs()))
End if

If (ds.Choice.query("isMatched = :1 or isPushed = :2"; True; True).length=0)
	$lines.push("ok   HARD board: no pushed/matched flags")
Else
	$failures+=1
	$lines.push("FAIL HARD board: flags not cleared")
End if

$status:=Game_Build(1)
If ($status.success) && (ds.Choice.all().length=6)
	$lines.push("ok   Game_Build(1) rebuilds to 6 rows")
Else
	$failures+=1
	$lines.push("FAIL Game_Build(1) rebuild")
End if

If (Test_CountPairs()=3)
	$lines.push("ok   EASY board: 3 masterNo pairs")
Else
	$failures+=1
	$lines.push("FAIL EASY board pairs: "+String(Test_CountPairs()))
End if

If (FormatSeconds(0)="0:00")
	$lines.push("ok   FormatSeconds(0)=0:00")
Else
	$failures+=1
	$lines.push("FAIL FormatSeconds(0)="+FormatSeconds(0))
End if

If (FormatSeconds(17)="0:17")
	$lines.push("ok   FormatSeconds(17)=0:17")
Else
	$failures+=1
	$lines.push("FAIL FormatSeconds(17)="+FormatSeconds(17))
End if

If (FormatSeconds(95)="1:35")
	$lines.push("ok   FormatSeconds(95)=1:35")
Else
	$failures+=1
	$lines.push("FAIL FormatSeconds(95)="+FormatSeconds(95))
End if

$lines.unshift(String($failures)+" failure(s)")
$report:=$lines.join(Char(Carriage return))

// optional sink for headless runs: --user-param='{"report":"/tmp/test.txt"}'
var $text : Text
If (Get database parameter(User param value; $text)=0)
	If ($text#"")
		File(JSON Parse($text).report).setText($report)
	End if
End if
