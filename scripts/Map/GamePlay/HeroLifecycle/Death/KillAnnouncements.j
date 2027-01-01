function TTX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local integer TUX =(LoadInteger(HY, h, 88))
	local integer i = 1
	local player p
	local string TWX
	loop
	exitwhen i > 5
		if TUX == 0 then
			set p = SentinelPlayers[i]
			set TWX = PlayerColorHex[GetPlayerId(SentinelPlayers[0])] + GetObjectName('n03N') + "|r " + GetObjectName('n03P') + " " + PlayerColorHex[GetPlayerId(SentinelPlayers[0])] + GetObjectName('n03Q') + "|r"
		else
			set p = ScourgePlayers[i]
			set TWX = PlayerColorHex[GetPlayerId(ScourgePlayers[0])] + GetObjectName('n03O') + "|r " + GetObjectName('n03P') + " " + PlayerColorHex[GetPlayerId(ScourgePlayers[0])] + GetObjectName('n03Q') + "|r"
		endif
		call DisplayTimedTextToPlayer(p, 0, 0, 10, TWX)
		call BYX(snd_Ownage, p)
		set i = i + 1
	endloop
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set p = null
	return false
endfunction
function TYX takes integer TUX returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, 1.5, false)
	call TriggerAddCondition(t, Condition(function TTX))
	call SaveInteger(HY, h, 88,(TUX))
	set t = null
endfunction
function TZX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local integer T_X =(LoadInteger(HY, h, 89))
	local string TWX =(LoadStr(HY, h, 90))
	local integer playerIndex = LoadInteger(HY,'0SND','0PID')
	if T_X == 1 then
		call BWX(snd_DoubleKill)
	elseif T_X == 2 then
		call BWX(snd_TripleKill)
	elseif T_X == 3 then
		call BWX(snd_UltraKill)
	elseif T_X == 4 then
		call BWX(snd_Rampage)
	endif
	call SetTopMessageText(TWX, 8.)
	//call DisplayTimedTextToAllPlayer(AllPlayerForce, DisplayTextDuration[LocalPlayerId], TWX)
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	return false
endfunction
function T0X takes string TWX, integer T_X returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, 1.5, false)
	call TriggerAddCondition(t, Condition(function TZX))
	call SaveStr(HY, h, 90,(TWX))
	call SaveInteger(HY, h, 89,(T_X))
	set t = null
endfunction
