function HideErrorTipText takes nothing returns nothing



endfunction

function InterfaceErrorForPlayer takes player p, string str returns nothing
	if (str != "") and (str != null) then
		if (LocalPlayer== p) then
			call MHUI_SendErrorMessage(str, 10., 0xFFFFCC00)
			//call ClearTextMessages()
			//call DisplayTimedTextToPlayer(p, .5,-1., 2., "|cffffcc00" + str + "|r")
		endif
	endif
	// debug call SingleDebug("ErrorTip" + "|cffffcc00" + str + "|r")
	if (LocalPlayer== p) then
		call MHUI_PlayErrorSound()
	endif
endfunction

function I9X takes nothing returns nothing
	call DisplayTimedTextToPlayer(GetEnumPlayer(), 0, 0, ZJ, HJ)
endfunction
function DisplayTimedTextToAllPlayer takes force AEX, real EHX, string AXX returns nothing
	if AEX == AllPlayerForce or AEX == bj_FORCE_ALL_PLAYERS then
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, EHX, AXX)
		return
	endif
	set HJ = AXX
	set ZJ = EHX
	call ForForce(AEX, function I9X)
endfunction
function Y68 takes nothing returns nothing
	if S3[GetPlayerId(GetEnumPlayer())] then
		call DisplayTimedTextToPlayer(GetEnumPlayer(), 0, 0, ZJ, HJ)
	endif
endfunction

function B4X takes player p returns nothing //esc清屏
	if LocalPlayer== p then
		call ClearTextMessages()
		//call DzFrameShow( UIFrame__Text[1], false )
	endif
endfunction

function P7X takes player whichPlayer, string AXX returns nothing
	if IsPlayerInForce(LocalPlayer, VNX(whichPlayer)) then
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 40, PlayerColorHex[GetPlayerId(whichPlayer)] +(PlayersName[GetPlayerId((whichPlayer))]) + "|r " + AXX)
	endif
endfunction
