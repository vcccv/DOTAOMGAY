function Y2O takes nothing returns nothing
	local integer a = S2I(SubString(GetEventPlayerChatString(), 6, StringLength(GetEventPlayerChatString())))
	local integer index = GetPlayerId(GetTriggerPlayer())
	local integer TTV
	if GetEventPlayerChatString() == "-rollon"or GetEventPlayerChatString() == "-rolloff"then
		return
	endif
	set Q3[index] = Q3[index] + 1
	if Q3[index]> 20 then
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n0DQ'))
		return
	endif
	if a == 0 then
		set a = 100 
	endif
	if a > 0 and a < 2001 then
		set TTV = GetRandomInt(1, a)
		if S3[LocalPlayerId] then
			call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 5, PlayerColorHex[index] + PlayersName[index] + "|r " + GetObjectName('n05I') + " " + I2S(TTV) + " " + GetObjectName('n05M') + " " + I2S(a))
		endif
	else
		call InterfaceErrorForPlayer(GetTriggerPlayer(), GetObjectName('n02Y'))
	endif
endfunction
function EER takes nothing returns nothing
	local integer a
	if GetRandomInt(1, 2) == 1 then
		set a = GetRandomInt(VYV, HeroTypeMaxCount)
	else
		set a = GetRandomInt(1, VWV)
	endif
	call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n0GS') + " " + GetHeroNameByIndex(a))
endfunction
function EXR takes nothing returns nothing
	set S3[GetPlayerId(GetTriggerPlayer())] = false
endfunction
function EOR takes nothing returns nothing
	set S3[GetPlayerId(GetTriggerPlayer())] = true
endfunction
