// FormatSeconds — renders a duration in seconds as m:ss (the original
// 経過秒数表示 format, e.g. 0:17).
// %attributes = {"invisible": true, "lang": "ja"}
#DECLARE($sec : Integer) -> $result : Text

var $m; $s : Integer

$m:=$sec\60
$s:=Mod($sec; 60)
$result:=String($m)+":"+String($s; "00")
