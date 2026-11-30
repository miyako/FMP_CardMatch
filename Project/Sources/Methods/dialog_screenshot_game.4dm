//%attributes = {"invisible":true}
// Like dialog_screenshot, but for the Game screen: builds the board for the
// difficulty in the user param and optionally flips one matching pair first.
// Usage: --startup-method dialog_screenshot_game
//        --user-param "Game:1:3:flip:/path/to/output.png"   (with a flipped pair)
//        --user-param "Game:1:3:/path/to/output.png"        (initial board)

var $userParamValue : Text
var $unused : Real
$unused:=Get database parameter(User param value; $userParamValue)

var $params : Collection
$params:=Split string($userParamValue; ":")

If ($params.length<4)
	QUIT 4D
	return
End if

var $formName : Text
$formName:=$params[0]

var $formPage : Integer
$formPage:=Num($params[1])
If ($formPage<1)
	$formPage:=1
End if

var $difficultyNo : Integer
$difficultyNo:=Num($params[2])

var $flip : Boolean
var $firstPath : Integer
If ($params[3]="flip")
	$flip:=True
	$firstPath:=4
Else
	$firstPath:=3
End if

var $screenshotPath : Text
$screenshotPath:=$params.slice($firstPath).join(":")

SeedIfNeeded()
Game_Build($difficultyNo)

var $form : Object
$form:=New object("__page"; $formPage; "__screenshotPath"; $screenshotPath; "difficultyNo"; $difficultyNo)

var $window : Integer
$window:=Open form window($formName)
DIALOG($formName; $form; *)

If ($flip)
	CALL FORM($window; Formula(Shot_FlipPair))
End if
CALL FORM($window; Formula(goto_page_then_screenshot))
